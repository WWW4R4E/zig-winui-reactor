const std = @import("std");

pub const WindowId = struct {
    value: u64 = 0,

    pub fn isNull(self: WindowId) bool {
        return self.value == 0;
    }
};

pub const TearOutEvent = struct {
    source_window: []const u8 = "",
    tab_keys: []const []const u8 = &.{},
    new_window_id: u64 = 0,
};

pub const DropTarget = enum { same_window, other_window, outside, invalid };

pub const Move = struct {
    tab_key: []const u8,
    from_window: []const u8,
    to_window: []const u8,
    is_outside: bool = false,
};

fn dup(a: std.mem.Allocator, s: []const u8) ![]const u8 {
    return try a.dupe(u8, s);
}

fn freeSlice(a: std.mem.Allocator, s: []const u8) void {
    if (s.len != 0) a.free(s);
}

fn freeTabKeys(a: std.mem.Allocator, keys: []const []const u8) void {
    for (keys) |k| freeSlice(a, k);
    if (keys.len != 0) a.free(keys);
}

pub const TearOutState = struct {
    allocator: std.mem.Allocator,
    windows: std.StringHashMap(*WindowTabs),
    pending: ?Pending = null,
    moves: std.ArrayListUnmanaged(Move) = .empty,

    const WindowTabs = struct {
        allocator: std.mem.Allocator,
        keys: std.ArrayListUnmanaged([]const u8) = .empty,

        fn init(a: std.mem.Allocator) WindowTabs {
            return .{ .allocator = a };
        }
        fn deinit(self: *WindowTabs) void {
            for (self.keys.items) |k| freeSlice(self.allocator, k);
            self.keys.deinit(self.allocator);
        }
        fn contains(self: *const WindowTabs, key: []const u8) bool {
            for (self.keys.items) |k| if (std.mem.eql(u8, k, key)) return true;
            return false;
        }
    };

    const Pending = struct {
        source: []const u8,
        tabs: []const []const u8,
        new_window_id: u64,

        fn deinit(self: Pending, a: std.mem.Allocator) void {
            freeSlice(a, self.source);
            for (self.tabs) |k| freeSlice(a, k);
            if (self.tabs.len != 0) a.free(self.tabs);
        }
    };

    pub fn init(a: std.mem.Allocator) TearOutState {
        return .{ .allocator = a, .windows = std.StringHashMap(*WindowTabs).init(a) };
    }

    pub fn deinit(self: *TearOutState) void {
        if (self.pending) |p| p.deinit(self.allocator);
        var it = self.windows.iterator();
        while (it.next()) |e| {
            self.allocator.free(e.key_ptr.*);
            e.value_ptr.*.deinit();
            self.allocator.destroy(e.value_ptr.*);
        }
        self.windows.deinit();
        for (self.moves.items) |m| {
            freeSlice(self.allocator, m.tab_key);
            freeSlice(self.allocator, m.from_window);
            freeSlice(self.allocator, m.to_window);
        }
        self.moves.deinit(self.allocator);
    }

    pub fn registerWindow(self: *TearOutState, key: []const u8) !void {
        if (self.windows.contains(key)) return error.DuplicateWindow;
        const owned = try dup(self.allocator, key);
        errdefer self.allocator.free(owned);
        const wt = try self.allocator.create(WindowTabs);
        errdefer self.allocator.destroy(wt);
        wt.* = WindowTabs.init(self.allocator);
        try self.windows.put(owned, wt);
    }

    pub fn unregisterWindow(self: *TearOutState, key: []const u8) void {
        if (self.pending) |p| {
            if (std.mem.eql(u8, p.source, key)) self.cancelTearOut();
        }
        const got = self.windows.fetchRemove(key) orelse return;
        self.allocator.free(got.key);
        got.value.deinit();
        self.allocator.destroy(got.value);
    }

    pub fn setTabs(self: *TearOutState, window: []const u8, keys: []const []const u8) !void {
        const wt = self.windows.get(window) orelse return error.UnknownWindow;
        var next: std.ArrayListUnmanaged([]const u8) = .empty;
        errdefer {
            for (next.items) |k| freeSlice(self.allocator, k);
            next.deinit(self.allocator);
        }
        for (keys) |k| try next.append(self.allocator, try dup(self.allocator, k));
        wt.keys.deinit();
        wt.keys = next;
    }

    pub fn tabCount(self: *const TearOutState, window: []const u8) usize {
        const wt = self.windows.get(window) orelse return 0;
        return wt.keys.items.len;
    }

    pub fn whereIs(self: *const TearOutState, tab_key: []const u8) ?[]const u8 {
        var it = self.windows.iterator();
        while (it.next()) |e| {
            if (e.value_ptr.*.contains(tab_key)) return e.key_ptr.*;
        }
        return null;
    }

    pub fn beginTearOut(
        self: *TearOutState,
        source: []const u8,
        keys: []const []const u8,
        new_window_id: u64,
    ) !void {
        if (self.pending != null) return error.PendingExists;
        const wt = self.windows.get(source) orelse return error.UnknownWindow;
        if (keys.len == 0) return error.EmptyTabs;
        for (keys) |k| if (!wt.contains(k)) return error.TabNotInSource;

        const owned_source = try dup(self.allocator, source);
        errdefer self.allocator.free(owned_source);
        const owned_tabs = try self.allocator.alloc([]const u8, keys.len);
        errdefer freeTabKeys(self.allocator, owned_tabs);
        for (keys, 0..) |k, i| owned_tabs[i] = try dup(self.allocator, k);
        self.pending = .{ .source = owned_source, .tabs = owned_tabs, .new_window_id = new_window_id };
    }

    pub fn pendingEvent(self: *const TearOutState) ?TearOutEvent {
        const p = self.pending orelse return null;
        return .{ .source_window = p.source, .tab_keys = p.tabs, .new_window_id = p.new_window_id };
    }

    pub fn validateDrop(self: *const TearOutState, target: ?[]const u8) DropTarget {
        const p = self.pending orelse return .invalid;
        if (target == null) return .outside;
        const t = target.?;
        if (!self.windows.contains(t)) return .invalid;
        if (std.mem.eql(u8, t, p.source)) return .same_window;
        return .other_window;
    }

    pub fn commitDrop(self: *TearOutState, target: ?[]const u8) ![]const Move {
        const verdict = self.validateDrop(target);
        if (verdict == .invalid) return error.InvalidDrop;
        const p = self.pending.?;
        const start = self.moves.items.len;

        if (verdict == .other_window or verdict == .outside) {
            const from = self.windows.get(p.source).?;
            for (p.tabs) |tab_key| {
                const idx = blk: {
                    var i: usize = 0;
                    while (i < from.keys.items.len) : (i += 1) {
                        if (std.mem.eql(u8, from.keys.items[i], tab_key)) break :blk i;
                    }
                    continue;
                };
                const owned_from = try dup(self.allocator, p.source);
                const owned_to = if (verdict == .other_window)
                    try dup(self.allocator, target.?)
                else
                    "";
                const removed = from.keys.orderedRemove(idx);
                try self.moves.append(self.allocator, .{
                    .tab_key = removed,
                    .from_window = owned_from,
                    .to_window = owned_to,
                    .is_outside = verdict == .outside,
                });
            }
            if (verdict == .other_window) {
                const to = self.windows.get(target.?).?;
                for (p.tabs) |tab_key| try to.keys.append(self.allocator, try dup(self.allocator, tab_key));
            }
        }

        self.cancelTearOut();
        return self.moves.items[start..];
    }

    pub fn cancelTearOut(self: *TearOutState) void {
        if (self.pending) |p| p.deinit(self.allocator);
        self.pending = null;
    }
};

test "TearOutState registers windows, publishes tabs and locates a tab" {
    const a = std.testing.allocator;
    var st = TearOutState.init(a);
    defer st.deinit();
    try st.registerWindow("main");
    try st.registerWindow("float");
    const main_tabs = [_][]const u8{ "inbox", "sent", "drafts" };
    try st.setTabs("main", &main_tabs);
    try std.testing.expectEqual(@as(usize, 3), st.tabCount("main"));
    try std.testing.expectEqualStrings("main", st.whereIs("sent").?);
    try std.testing.expect(st.whereIs("missing") == null);
    try std.testing.expectEqual(@as(usize, 0), st.tabCount("float"));
}

test "TearOutState commits a cross-window move and records which tab went where" {
    const a = std.testing.allocator;
    var st = TearOutState.init(a);
    defer st.deinit();
    try st.registerWindow("main");
    try st.registerWindow("float");
    const main_tabs = [_][]const u8{ "inbox", "sent" };
    try st.setTabs("main", &main_tabs);
    const torn = [_][]const u8{"sent"};

    try st.beginTearOut("main", &torn, 42);
    try std.testing.expectEqual(@as(u64, 42), st.pendingEvent().?.new_window_id);
    try std.testing.expectEqual(DropTarget.other_window, st.validateDrop("float"));
    const moves = try st.commitDrop("float");
    try std.testing.expectEqual(@as(usize, 1), moves.len);
    try std.testing.expectEqualStrings("sent", moves[0].tab_key);
    try std.testing.expectEqualStrings("main", moves[0].from_window);
    try std.testing.expectEqualStrings("float", moves[0].to_window);
    try std.testing.expectEqualStrings("float", st.whereIs("sent").?);
    try std.testing.expect(st.pendingEvent() == null);
    try std.testing.expectEqual(@as(usize, 1), st.tabCount("main"));
    try std.testing.expectEqual(@as(usize, 1), st.tabCount("float"));
}

test "TearOutState validates same-window, outside and no-op drops" {
    const a = std.testing.allocator;
    var st = TearOutState.init(a);
    defer st.deinit();
    try st.registerWindow("main");
    const tabs = [_][]const u8{"inbox"};
    try st.setTabs("main", &tabs);
    const torn = [_][]const u8{"inbox"};

    try st.beginTearOut("main", &torn, 7);
    try std.testing.expectEqual(DropTarget.same_window, st.validateDrop("main"));
    const none = try st.commitDrop("main");
    try std.testing.expectEqual(@as(usize, 0), none.len);
    try std.testing.expectEqual(@as(usize, 1), st.tabCount("main"));

    try st.beginTearOut("main", &torn, 8);
    try std.testing.expectEqual(DropTarget.outside, st.validateDrop(null));
    const outside = try st.commitDrop(null);
    try std.testing.expectEqual(@as(usize, 1), outside.len);
    try std.testing.expect(outside[0].is_outside);
    try std.testing.expectEqual(@as(usize, 0), st.tabCount("main"));
}

test "TearOutState cancelTearOut leaves both windows untouched" {
    const a = std.testing.allocator;
    var st = TearOutState.init(a);
    defer st.deinit();
    try st.registerWindow("main");
    try st.registerWindow("float");
    const tabs = [_][]const u8{ "a", "b" };
    try st.setTabs("main", &tabs);
    const torn = [_][]const u8{"a"};
    try st.beginTearOut("main", &torn, 9);
    st.cancelTearOut();
    try std.testing.expect(st.pendingEvent() == null);
    try std.testing.expectEqual(DropTarget.invalid, st.validateDrop("float"));
    try std.testing.expectEqual(@as(usize, 2), st.tabCount("main"));
}

test "TearOutState rejects invalid transitions (negative cases)" {
    const a = std.testing.allocator;
    var st = TearOutState.init(a);
    defer st.deinit();
    try st.registerWindow("main");
    const tabs = [_][]const u8{"inbox"};
    try st.setTabs("main", &tabs);
    const torn = [_][]const u8{"inbox"};
    const ghost = [_][]const u8{"not-mounted"};

    try std.testing.expectError(error.DuplicateWindow, st.registerWindow("main"));
    try std.testing.expectError(error.UnknownWindow, st.setTabs("nope", &tabs));
    try std.testing.expectError(error.UnknownWindow, st.beginTearOut("nope", &torn, 1));
    try std.testing.expectError(error.EmptyTabs, st.beginTearOut("main", &.{}, 1));
    try std.testing.expectError(error.TabNotInSource, st.beginTearOut("main", &ghost, 1));
    try std.testing.expectError(error.InvalidDrop, st.commitDrop("main"));
    try st.beginTearOut("main", &torn, 1);
    try std.testing.expectError(error.PendingExists, st.beginTearOut("main", &torn, 2));
    try std.testing.expectEqual(DropTarget.invalid, st.validateDrop("unknown-window"));
    try std.testing.expectError(error.InvalidDrop, st.commitDrop("unknown-window"));
    try std.testing.expect(st.pendingEvent() != null);
    try std.testing.expectEqual(@as(usize, 1), st.tabCount("main"));
}

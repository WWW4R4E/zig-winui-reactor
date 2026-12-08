const std = @import("std");

const dispatcher = @import("../runtime/dispatcher.zig");
const read_mod = @import("read.zig");

extern "kernel32" fn GetTickCount64() callconv(.winapi) u64;
fn nowMs() u64 {
    return GetTickCount64();
}

pub const default_window_ms: u32 = 150;

pub const Debounce = struct {
    window_ms: u32 = default_window_ms,
    generation: u64 = 0,
    pending_since_ms: ?u64 = null,
    published_generation: u64 = 0,
    fire_count: usize = 0,

    pub fn trigger(self: *Debounce, now_ms: u64) u64 {
        self.generation +%= 1;
        self.pending_since_ms = now_ms;
        return self.generation;
    }

    pub fn poll(self: *Debounce, now_ms: u64) ?u64 {
        const since = self.pending_since_ms orelse return null;
        if (now_ms -| since < self.window_ms) return null;
        self.pending_since_ms = null;
        self.published_generation = self.generation;
        self.fire_count += 1;
        return self.generation;
    }

    pub fn isCurrent(self: *const Debounce, gen: u64) bool {
        return gen == self.generation and self.pending_since_ms == null;
    }

    pub fn dispose(self: *Debounce) void {
        self.pending_since_ms = null;
        self.generation +%= 1;
    }
};

pub const TextSnapshot = struct {
    text: read_mod.Text = .{},
    generation: u64 = 0,

    pub fn slice(self: *const TextSnapshot) []const u8 {
        return self.text.slice();
    }
};

pub const TimerDebounce = struct {
    allocator: std.mem.Allocator,
    state: Debounce,
    on_fire_ctx: *anyopaque,
    on_fire: *const fn (*anyopaque, u64) callconv(.c) void,
    dispatcher: ?dispatcher.Dispatcher = null,
    timer: ?dispatcher.Timer = null,

    pub fn init(
        allocator: std.mem.Allocator,
        window_ms: u32,
        on_fire_ctx: *anyopaque,
        on_fire: *const fn (*anyopaque, u64) callconv(.c) void,
    ) TimerDebounce {
        return .{
            .allocator = allocator,
            .state = .{ .window_ms = if (window_ms == 0) default_window_ms else window_ms },
            .on_fire_ctx = on_fire_ctx,
            .on_fire = on_fire,
        };
    }

    pub fn trigger(self: *TimerDebounce) !void {
        const now = nowMs();
        _ = self.state.trigger(now);
        try self.ensureTimer();
        try self.timer.?.stop();
        try self.timer.?.start();
    }

    fn ensureTimer(self: *TimerDebounce) !void {
        if (self.timer != null) return;
        if (self.dispatcher == null) {
            self.dispatcher = try dispatcher.Dispatcher.current(self.allocator);
        }
        self.timer = try dispatcher.Timer.create(
            self.allocator,
            &self.dispatcher.?,
            self.state.window_ms,
            false,
            @ptrCast(self),
            tickThunk,
        );
    }

    fn tickThunk(user: *anyopaque) callconv(.c) void {
        const self: *TimerDebounce = @ptrCast(@alignCast(user));
        const now = nowMs();
        if (self.state.poll(now)) |gen| {
            self.on_fire(self.on_fire_ctx, gen);
        } else if (self.state.pending_since_ms != null) {
            self.timer.?.start() catch {};
        }
    }

    pub fn dispose(self: *TimerDebounce) void {
        if (self.timer) |*t| t.stop() catch {};
        self.state.dispose();
    }

    pub fn deinit(self: *TimerDebounce) void {
        self.dispose();
        if (self.timer) |*t| {
            t.deinit();
            self.timer = null;
        }
    }
};

pub fn destroyThunk(raw: *anyopaque) void {
    const d: *TimerDebounce = @ptrCast(@alignCast(raw));
    d.deinit();
}

test "trailing edge: rapid triggers inside the window produce exactly ONE fire" {
    var d = Debounce{ .window_ms = 150 };
    _ = d.trigger(0);
    _ = d.trigger(10);
    _ = d.trigger(20);
    const last = d.trigger(30);
    try std.testing.expectEqual(last, d.poll(180).?);
    try std.testing.expectEqual(@as(usize, 1), d.fire_count);
    try std.testing.expect(d.poll(500) == null);
}

test "negative: no fire before the window elapses" {
    var d = Debounce{ .window_ms = 150 };
    const gen = d.trigger(1000);
    try std.testing.expect(d.poll(1000) == null);
    try std.testing.expect(d.poll(1149) == null);
    try std.testing.expectEqual(gen, d.poll(1150).?);
}

test "dispose cancels a pending window: zero fires" {
    var d = Debounce{ .window_ms = 150 };
    _ = d.trigger(0);
    const stale = d.generation;
    d.dispose();
    try std.testing.expect(d.poll(1000) == null);
    try std.testing.expectEqual(@as(usize, 0), d.fire_count);
    try std.testing.expect(!d.isCurrent(stale));
}

test "stale generation dropped after a reset" {
    var d = Debounce{ .window_ms = 150 };
    const gen1 = d.trigger(0);
    const gen2 = d.trigger(20);
    try std.testing.expectEqual(gen2, d.poll(200).?);
    try std.testing.expect(!d.isCurrent(gen1));
    try std.testing.expect(d.isCurrent(gen2));
    try std.testing.expect(!d.isCurrent(gen1));
}

test "TextSnapshot is an inline value snapshot (no borrowed pointers)" {
    const snap = TextSnapshot{ .text = read_mod.Text.fromSlice("hello"), .generation = 7 };
    try std.testing.expectEqualStrings("hello", snap.slice());
    try std.testing.expectEqual(@as(u64, 7), snap.generation);
}

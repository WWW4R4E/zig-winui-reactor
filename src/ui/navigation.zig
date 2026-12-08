const std = @import("std");

const component_instance = @import("component_instance.zig");
const factories = @import("factories.zig");
const ir = @import("ir.zig");
const view_mod = @import("view.zig");
const View = view_mod.View;

pub const Mode = enum { push, pop, replace, reset, forward };

pub const CacheMode = enum { disabled, enabled, required };

pub const Transition = enum { none, fade, slide_from_right, drill_in };

pub const Options = struct {
    transition: Transition = .none,
    push_to_back_stack: bool = true,
    connected_key: ?[]const u8 = null,
};

pub const Lifecycle = enum { navigating_to, navigated_to, navigating_from, navigated_from };

pub const LifecycleHook = struct {
    ctx: *anyopaque,
    invoke: *const fn (ctx: *anyopaque, event: Lifecycle, mode: Mode) void,
};

pub fn Snapshot(comptime Route: type) type {
    return struct {
        back: []const Route,
        current: Route,
        forward: []const Route,
    };
}

pub fn Navigator(comptime Route: type) type {
    return struct {
        const Self = @This();

        pub const Config = struct {
            allocator: std.mem.Allocator,
            initial: Route,
            equal: *const fn (a: Route, b: Route) bool,
            changed: ?*const fn (ctx: *anyopaque) void = null,
            changed_ctx: ?*anyopaque = null,
            guard: ?*const fn (ctx: *anyopaque, from: Route, to: Route, mode: Mode) bool = null,
            guard_ctx: ?*anyopaque = null,
            lifecycle: ?LifecycleHook = null,
        };

        allocator: std.mem.Allocator,
        back: std.ArrayListUnmanaged(Route) = .empty,
        current: Route,
        forward: std.ArrayListUnmanaged(Route) = .empty,
        cfg: Config,
        last_mode: Mode = .reset,
        last_transition: Transition = .none,
        pane_open: bool = true,

        pub fn init(cfg: Config) Self {
            return .{
                .allocator = cfg.allocator,
                .current = cfg.initial,
                .cfg = cfg,
            };
        }

        pub fn deinit(self: *Self) void {
            self.back.deinit(self.allocator);
            self.forward.deinit(self.allocator);
        }

        pub fn navigate(self: *Self, route: Route, options: Options) bool {
            if (!self.allowed(.push, route)) return false;
            self.fire(.navigating_from, .push);
            if (options.push_to_back_stack) {
                self.back.append(self.allocator, self.current) catch return false;
                self.forward.clearRetainingCapacity();
            } else {
                self.forward.clearRetainingCapacity();
            }
            const old = self.current;
            self.current = route;
            self.last_mode = .push;
            self.last_transition = options.transition;
            self.fire(.navigated_to, .push);
            self.fire(.navigated_from, .push);
            _ = old;
            self.notify();
            return true;
        }

        pub fn goBack(self: *Self) bool {
            if (self.back.items.len == 0) return false;
            const to = self.back.items[self.back.items.len - 1];
            if (!self.allowed(.pop, to)) return false;
            self.fire(.navigating_from, .pop);
            _ = self.back.pop();
            self.forward.append(self.allocator, self.current) catch return false;
            self.current = to;
            self.last_mode = .pop;
            self.last_transition = .none;
            self.fire(.navigated_to, .pop);
            self.fire(.navigated_from, .pop);
            self.notify();
            return true;
        }

        pub fn goForward(self: *Self) bool {
            if (self.forward.items.len == 0) return false;
            const to = self.forward.items[self.forward.items.len - 1];
            if (!self.allowed(.forward, to)) return false;
            self.fire(.navigating_from, .forward);
            _ = self.forward.pop();
            self.back.append(self.allocator, self.current) catch return false;
            self.current = to;
            self.last_mode = .forward;
            self.last_transition = .none;
            self.fire(.navigated_to, .forward);
            self.fire(.navigated_from, .forward);
            self.notify();
            return true;
        }

        pub fn replace(self: *Self, route: Route) bool {
            if (!self.allowed(.replace, route)) return false;
            self.fire(.navigating_from, .replace);
            self.current = route;
            self.last_mode = .replace;
            self.last_transition = .none;
            self.fire(.navigated_to, .replace);
            self.fire(.navigated_from, .replace);
            self.notify();
            return true;
        }

        pub fn reset(self: *Self, route: Route) void {
            if (!self.allowed(.reset, route)) return;
            self.fire(.navigating_from, .reset);
            self.back.clearRetainingCapacity();
            self.forward.clearRetainingCapacity();
            self.current = route;
            self.last_mode = .reset;
            self.last_transition = .none;
            self.fire(.navigated_to, .reset);
            self.fire(.navigated_from, .reset);
            self.notify();
        }

        pub fn popTo(self: *Self, predicate: *const fn (route: Route) bool) bool {
            if (predicate(self.current)) return true;
            var match: ?usize = null;
            for (self.back.items, 0..) |r, i| {
                if (predicate(r)) {
                    match = i;
                    break;
                }
            }
            const idx = match orelse return false;
            if (!self.allowed(.pop, self.back.items[idx])) return false;
            self.fire(.navigating_from, .pop);
            var i = self.back.items.len;
            while (i > idx + 1) {
                i -= 1;
                self.forward.append(self.allocator, self.back.items[i]) catch return false;
            }
            self.current = self.back.items[idx];
            self.back.shrinkRetainingCapacity(idx);
            self.last_mode = .pop;
            self.last_transition = .none;
            self.fire(.navigated_to, .pop);
            self.fire(.navigated_from, .pop);
            self.notify();
            return true;
        }

        pub fn canGoBack(self: *const Self) bool {
            return self.back.items.len != 0;
        }

        pub fn canGoForward(self: *const Self) bool {
            return self.forward.items.len != 0;
        }

        pub fn depth(self: *const Self) usize {
            return self.back.items.len + 1;
        }

        pub fn snapshot(self: *const Self, allocator: std.mem.Allocator) !Snapshot(Route) {
            return .{
                .back = try allocator.dupe(Route, self.back.items),
                .current = self.current,
                .forward = try allocator.dupe(Route, self.forward.items),
            };
        }

        pub fn restore(self: *Self, state: Snapshot(Route)) void {
            self.back.clearRetainingCapacity();
            self.forward.clearRetainingCapacity();
            self.back.appendSlice(self.allocator, state.back) catch return;
            self.forward.appendSlice(self.allocator, state.forward) catch return;
            self.current = state.current;
            self.last_mode = .reset;
            self.last_transition = .none;
            self.notify();
        }

        fn allowed(self: *Self, mode: Mode, to: Route) bool {
            if (self.cfg.guard) |g| {
                return g(self.cfg.guard_ctx orelse @ptrCast(&self.cfg), self.current, to, mode);
            }
            return true;
        }

        fn fire(self: *Self, event: Lifecycle, mode: Mode) void {
            if (self.cfg.lifecycle) |h| h.invoke(h.ctx, event, mode);
        }

        fn notify(self: *Self) void {
            if (self.cfg.changed) |c| c(self.cfg.changed_ctx orelse @ptrCast(&self.cfg));
        }
    };
}

pub fn Handle(comptime Route: type) type {
    return struct {
        const Self = @This();

        pub const Config = struct {
            allocator: std.mem.Allocator,
            initial: Route,
            equal: *const fn (a: Route, b: Route) bool,
            key: *const fn (route: Route) []const u8,
            from_tag: ?*const fn (tag: []const u8) ?Route = null,
            guard: ?*const fn (ctx: *anyopaque, from: Route, to: Route, mode: Mode) bool = null,
            guard_ctx: ?*anyopaque = null,
            lifecycle: ?LifecycleHook = null,
        };

        nav: Navigator(Route),
        cfg: Config,

        pub fn init(cfg: Config) Self {
            return .{
                .nav = Navigator(Route).init(.{
                    .allocator = cfg.allocator,
                    .initial = cfg.initial,
                    .equal = cfg.equal,
                    .guard = cfg.guard,
                    .guard_ctx = cfg.guard_ctx,
                    .lifecycle = cfg.lifecycle,
                }),
                .cfg = cfg,
            };
        }

        pub fn deinit(self: *Self) void {
            self.nav.deinit();
        }

        pub fn current(self: *const Self) Route {
            return self.nav.current;
        }
        pub fn navigate(self: *Self, route: Route, options: Options) bool {
            return self.nav.navigate(route, options);
        }
        pub fn goBack(self: *Self) bool {
            return self.nav.goBack();
        }
        pub fn goForward(self: *Self) bool {
            return self.nav.goForward();
        }
        pub fn reset(self: *Self, route: Route) void {
            self.nav.reset(route);
        }
        pub fn replace(self: *Self, route: Route) bool {
            return self.nav.replace(route);
        }
        pub fn canGoBack(self: *const Self) bool {
            return self.nav.canGoBack();
        }
        pub fn depth(self: *const Self) usize {
            return self.nav.depth();
        }

        pub fn isPaneOpen(self: *const Self) bool {
            return self.nav.pane_open;
        }
        pub fn setPaneOpen(self: *Self, open: bool) bool {
            if (self.nav.pane_open == open) return false;
            self.nav.pane_open = open;
            return true;
        }
        pub fn togglePane(self: *Self) bool {
            return self.setPaneOpen(!self.nav.pane_open);
        }

        pub fn lastTransition(self: *const Self) Transition {
            return self.nav.last_transition;
        }

        pub fn key(self: *const Self) []const u8 {
            return self.cfg.key(self.nav.current);
        }

        pub fn selectedIndex(self: *const Self) i32 {
            const d = self.nav.depth();
            return if (d == 0) 0 else @intCast(d - 1);
        }

        pub fn chrome(self: *const Self) ir.NavChrome {
            return .{
                .ctx = @constCast(self),
                .can_go_back = canGoBackThunk,
                .go_back = goBackThunk,
                .navigate_tag = if (self.cfg.from_tag != null) navigateTagThunk else null,
                .is_pane_open = isPaneOpenThunk,
                .toggle_pane = togglePaneThunk,
            };
        }

        fn canGoBackThunk(ctx: *anyopaque) bool {
            const self: *Self = @ptrCast(@alignCast(ctx));
            return self.canGoBack();
        }
        fn goBackThunk(ctx: *anyopaque) bool {
            const self: *Self = @ptrCast(@alignCast(ctx));
            return self.goBack();
        }
        fn isPaneOpenThunk(ctx: *anyopaque) bool {
            const self: *Self = @ptrCast(@alignCast(ctx));
            return self.isPaneOpen();
        }
        fn togglePaneThunk(ctx: *anyopaque) bool {
            const self: *Self = @ptrCast(@alignCast(ctx));
            return self.togglePane();
        }
        fn navigateTagThunk(ctx: *anyopaque, tag: []const u8) bool {
            const self: *Self = @ptrCast(@alignCast(ctx));
            const from_tag = self.cfg.from_tag orelse return false;
            const route = from_tag(tag) orelse return false;
            if (self.cfg.equal(route, self.nav.current)) return false;
            return self.navigate(route, .{});
        }
    };
}

pub fn PageCache(comptime State: type) type {
    return struct {
        const Self = @This();
        const Entry = struct {
            key: u64,
            state: State,
            last_accessed: u64,
            mode: CacheMode,
        };

        allocator: std.mem.Allocator,
        entries: std.ArrayListUnmanaged(Entry) = .empty,
        max_size: usize,
        tick: u64 = 0,
        on_evict: ?*const fn (ctx: *anyopaque, state: *State) void = null,
        evict_ctx: ?*anyopaque = null,

        pub fn init(allocator: std.mem.Allocator, max_size: usize) Self {
            return .{ .allocator = allocator, .max_size = max_size };
        }

        pub fn deinit(self: *Self) void {
            for (self.entries.items) |*e| self.evictOne(e);
            self.entries.deinit(self.allocator);
        }

        pub fn get(self: *Self, key: u64) ?*State {
            for (self.entries.items) |*e| {
                if (e.key == key) {
                    self.tick +%= 1;
                    e.last_accessed = self.tick;
                    return &e.state;
                }
            }
            return null;
        }

        pub fn put(self: *Self, key: u64, state: State, mode: CacheMode) !void {
            if (self.get(key)) |value| {
                value.* = state;
                for (self.entries.items) |*e| {
                    if (e.key == key) {
                        e.mode = mode;
                        break;
                    }
                }
                return;
            }
            self.tick +%= 1;
            try self.entries.append(self.allocator, .{
                .key = key,
                .state = state,
                .last_accessed = self.tick,
                .mode = mode,
            });
            while (self.entries.items.len > self.max_size) self.evictLru();
        }

        fn evictLru(self: *Self) void {
            var oldest: ?usize = null;
            for (self.entries.items, 0..) |e, i| {
                if (e.mode == .required) continue;
                if (oldest == null or e.last_accessed < self.entries.items[oldest.?].last_accessed)
                    oldest = i;
            }
            const idx = oldest orelse return;
            const removed = self.entries.orderedRemove(idx);
            var s = removed;
            self.evictOne(&s);
        }

        fn evictOne(self: *Self, e: *Entry) void {
            if (self.on_evict) |cb|
                cb(self.evict_ctx orelse @ptrCast(&self.allocator), &e.state);
        }

        pub fn bindInstanceUnmount(self: *Self) void {
            self.on_evict = evictInstanceUnmount;
            self.evict_ctx = null;
        }

        fn evictInstanceUnmount(_: *anyopaque, state: *State) void {
            if (State != *component_instance.ComponentInstance) {
                @compileError("bindInstanceUnmount requires PageCache(*ComponentInstance)");
            }
            state.*.unmount();
        }
    };
}

pub fn hostView(
    container: *const fn (child: *const View, key: view_mod.Key, style: view_mod.Style) View,
    key: view_mod.Key,
    style: view_mod.Style,
    page: *const View,
) View {
    return container(page, key, style);
}

pub fn PageBuilder(comptime Route: type) type {
    return struct {
        pub const BuildFn = *const fn (ctx: *anyopaque, route: Route, arena: std.mem.Allocator) anyerror!View;
    };
}

const TestRoute = enum { home, list, detail, settings };

fn routeEqual(a: TestRoute, b: TestRoute) bool {
    return a == b;
}

test "navigator push / back / forward preserves stack identity" {
    const a = std.testing.allocator;
    var nav = Navigator(TestRoute).init(.{ .allocator = a, .initial = .home, .equal = routeEqual });
    defer nav.deinit();

    try std.testing.expectEqual(TestRoute.home, nav.current);
    try std.testing.expect(!nav.canGoBack());

    try std.testing.expect(nav.navigate(.list, .{}));
    try std.testing.expectEqual(TestRoute.list, nav.current);
    try std.testing.expect(nav.canGoBack());
    try std.testing.expectEqual(@as(usize, 2), nav.depth());

    try std.testing.expect(nav.navigate(.detail, .{}));
    try std.testing.expectEqual(@as(usize, 3), nav.depth());

    try std.testing.expect(nav.goBack());
    try std.testing.expectEqual(TestRoute.list, nav.current);
    try std.testing.expect(nav.canGoForward());

    try std.testing.expect(nav.goForward());
    try std.testing.expectEqual(TestRoute.detail, nav.current);
    try std.testing.expect(!nav.canGoForward());
}

test "navigator replace and reset" {
    const a = std.testing.allocator;
    var nav = Navigator(TestRoute).init(.{ .allocator = a, .initial = .home, .equal = routeEqual });
    defer nav.deinit();

    try std.testing.expect(nav.navigate(.list, .{}));
    try std.testing.expect(nav.replace(.settings));
    try std.testing.expectEqual(TestRoute.settings, nav.current);
    try std.testing.expectEqual(@as(usize, 2), nav.depth());
    nav.reset(.home);
    try std.testing.expectEqual(TestRoute.home, nav.current);
    try std.testing.expect(!nav.canGoBack());
    try std.testing.expect(!nav.canGoForward());
}

test "navigator navigate with push_to_back_stack=false replaces" {
    const a = std.testing.allocator;
    var nav = Navigator(TestRoute).init(.{ .allocator = a, .initial = .home, .equal = routeEqual });
    defer nav.deinit();

    try std.testing.expect(nav.navigate(.list, .{ .push_to_back_stack = false }));
    try std.testing.expectEqual(TestRoute.list, nav.current);
    try std.testing.expect(!nav.canGoBack());
}

test "navigator guard cancels navigation before mutation" {
    const a = std.testing.allocator;
    const Guard = struct {
        fn block(_: *anyopaque, _: TestRoute, to: TestRoute, _: Mode) bool {
            return to != .settings;
        }
    };
    var nav = Navigator(TestRoute).init(.{
        .allocator = a,
        .initial = .home,
        .equal = routeEqual,
        .guard = Guard.block,
    });
    defer nav.deinit();

    try std.testing.expect(!nav.navigate(.settings, .{}));
    try std.testing.expectEqual(TestRoute.home, nav.current);
    try std.testing.expect(nav.navigate(.list, .{}));
    try std.testing.expectEqual(TestRoute.list, nav.current);
}

test "navigator lifecycle fires on route change" {
    const a = std.testing.allocator;
    const Events = struct {
        count: usize = 0,
        last: Lifecycle = .navigated_to,
    };
    var events = Events{};
    const Hook = struct {
        fn invoke(ctx: *anyopaque, event: Lifecycle, _: Mode) void {
            const e: *Events = @ptrCast(@alignCast(ctx));
            e.count += 1;
            e.last = event;
        }
    };
    var nav = Navigator(TestRoute).init(.{
        .allocator = a,
        .initial = .home,
        .equal = routeEqual,
        .lifecycle = .{ .ctx = &events, .invoke = Hook.invoke },
    });
    defer nav.deinit();

    try std.testing.expect(nav.navigate(.list, .{}));
    try std.testing.expectEqual(@as(usize, 3), events.count);
}

test "navigator snapshot / restore" {
    const a = std.testing.allocator;
    var nav = Navigator(TestRoute).init(.{ .allocator = a, .initial = .home, .equal = routeEqual });
    defer nav.deinit();
    try std.testing.expect(nav.navigate(.list, .{}));
    try std.testing.expect(nav.navigate(.detail, .{}));

    const snap = try nav.snapshot(a);
    defer a.free(snap.back);
    defer a.free(snap.forward);

    nav.reset(.settings);
    try std.testing.expectEqual(TestRoute.settings, nav.current);

    nav.restore(snap);
    try std.testing.expectEqual(TestRoute.detail, nav.current);
    try std.testing.expectEqual(@as(usize, 3), nav.depth());
}

test "page cache LRU eviction and required pinning" {
    const a = std.testing.allocator;
    const CacheState = usize;
    const Tracker = struct {
        evicted: [4]u64 = undefined,
        n: usize = 0,
        fn cb(ctx: *anyopaque, state: *CacheState) void {
            const self: *@This() = @ptrCast(@alignCast(ctx));
            self.evicted[self.n] = state.*;
            self.n += 1;
        }
    };
    var tracker = Tracker{};

    var cache = PageCache(CacheState).init(a, 2);
    defer cache.deinit();
    cache.on_evict = Tracker.cb;
    cache.evict_ctx = &tracker;

    try cache.put(1, 100, .enabled);
    try cache.put(2, 200, .enabled);
    _ = cache.get(1);
    try cache.put(3, 300, .enabled);
    try std.testing.expect(cache.get(2) == null);
    try std.testing.expect(cache.get(1) != null);
    try std.testing.expect(cache.get(3) != null);
}

test "WP13: PageCache eviction goes through first-class instance unmount" {
    const a = std.testing.allocator;
    const CI = component_instance.ComponentInstance;
    const Tracker = struct { unmounts: usize = 0 };
    var tracker = Tracker{};
    const Ops = struct {
        fn render(_: *CI, _: *anyopaque) void {}
        fn update(_: *CI, _: component_instance.Envelope) void {}
        fn shouldUpdate(_: *CI, _: *const anyopaque) bool {
            return false;
        }
        fn unmount(inst: *CI) void {
            const t: *Tracker = @ptrCast(@alignCast(inst.state));
            t.unmounts += 1;
        }
    };
    var vt = component_instance.ComponentVTable{
        .render = Ops.render,
        .update = Ops.update,
        .should_update = Ops.shouldUpdate,
        .unmount = Ops.unmount,
    };
    var first = CI{
        .id = 1,
        .scope = 1,
        .key_hash = 1,
        .component_type = 7,
        .state = @ptrCast(&tracker),
        .props = @ptrCast(&tracker),
        .hooks = @ptrCast(&tracker),
        .arena = std.heap.ArenaAllocator.init(a),
        .vtable = &vt,
    };
    defer first.arena.deinit();
    var second = first;
    second.id = 2;
    second.scope = 2;
    second.key_hash = 2;
    second.arena = std.heap.ArenaAllocator.init(a);
    defer second.arena.deinit();

    var cache = PageCache(*CI).init(a, 1);
    cache.bindInstanceUnmount();
    try cache.put(1, &first, .enabled);
    try cache.put(2, &second, .enabled);
    try std.testing.expectEqual(@as(usize, 1), tracker.unmounts);
    try std.testing.expect(first.unmounted);
    try std.testing.expect(!second.unmounted);

    cache.deinit();
    try std.testing.expectEqual(@as(usize, 2), tracker.unmounts);
    try std.testing.expect(second.unmounted);
}

fn tagOf(r: TestRoute) []const u8 {
    return @tagName(r);
}

fn routeFromTag(tag: []const u8) ?TestRoute {
    const info = @typeInfo(TestRoute).@"enum";
    inline for (info.field_names, info.field_values) |name, value| {
        if (std.mem.eql(u8, tag, name)) return @fromBackingInt(@intCast(value));
    }
    return null;
}

test "Handle chrome: can_go_back / go_back / navigate_tag thunks" {
    const a = std.testing.allocator;
    var h = Handle(TestRoute).init(.{
        .allocator = a,
        .initial = .home,
        .equal = routeEqual,
        .key = tagOf,
        .from_tag = routeFromTag,
    });
    defer h.deinit();

    const c = h.chrome();
    try std.testing.expect(!c.can_go_back(c.ctx));
    try std.testing.expect(!c.go_back(c.ctx));
    try std.testing.expect(c.navigate_tag.?(c.ctx, "list"));
    try std.testing.expectEqual(TestRoute.list, h.current());
    try std.testing.expect(c.can_go_back(c.ctx));

    try std.testing.expect(c.go_back(c.ctx));
    try std.testing.expectEqual(TestRoute.home, h.current());
    try std.testing.expect(!c.can_go_back(c.ctx));

    try std.testing.expect(!c.navigate_tag.?(c.ctx, "no-such-page"));
    try std.testing.expectEqual(TestRoute.home, h.current());
}

test "Handle chrome: is_pane_open / toggle_pane share one pane state" {
    const a = std.testing.allocator;
    var h = Handle(TestRoute).init(.{
        .allocator = a,
        .initial = .home,
        .equal = routeEqual,
        .key = tagOf,
        .from_tag = routeFromTag,
    });
    defer h.deinit();

    const c = h.chrome();
    try std.testing.expect(c.is_pane_open != null);
    try std.testing.expect(c.toggle_pane != null);
    try std.testing.expect(c.is_pane_open.?(c.ctx));
    const before_depth = h.depth();
    try std.testing.expect(c.toggle_pane.?(c.ctx));
    try std.testing.expect(!c.is_pane_open.?(c.ctx));
    try std.testing.expectEqual(before_depth, h.depth());
    try std.testing.expectEqual(TestRoute.home, h.current());

    try std.testing.expect(!h.setPaneOpen(false));
    try std.testing.expect(h.setPaneOpen(true));
    try std.testing.expect(c.is_pane_open.?(c.ctx));
}

test "Handle key / selectedIndex track the stack" {
    const a = std.testing.allocator;
    var h = Handle(TestRoute).init(.{
        .allocator = a,
        .initial = .home,
        .equal = routeEqual,
        .key = tagOf,
    });
    defer h.deinit();

    try std.testing.expectEqualStrings("home", h.key());
    try std.testing.expectEqual(@as(i32, 0), h.selectedIndex());

    _ = h.navigate(.list, .{});
    try std.testing.expectEqualStrings("list", h.key());
    try std.testing.expectEqual(@as(i32, 1), h.selectedIndex());

    _ = h.navigate(.detail, .{});
    try std.testing.expectEqual(@as(i32, 2), h.selectedIndex());
}

test "#181: Handle.lastTransition reads the recorded navigation hint" {
    const a = std.testing.allocator;
    var h = Handle(TestRoute).init(.{
        .allocator = a,
        .initial = .home,
        .equal = routeEqual,
        .key = tagOf,
    });
    defer h.deinit();

    try std.testing.expectEqual(Transition.none, h.lastTransition());
    _ = h.navigate(.list, .{ .transition = .fade });
    try std.testing.expectEqual(Transition.fade, h.lastTransition());
    _ = h.goBack();
    try std.testing.expectEqual(Transition.none, h.lastTransition());
}

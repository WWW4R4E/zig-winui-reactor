const std = @import("std");

const async_mod = @import("async.zig");
const command_mod = @import("command.zig");
const infinite_mod = @import("infinite.zig");
const validation_mod = @import("validation.zig");

const Key = ?[]const u8;

pub const ALWAYS: u64 = ~@as(u64, 0);

pub fn fingerprintBytes(bytes: []const u8) u64 {
    var h: u64 = 0xcbf29ce484222325;
    for (bytes) |b| {
        h ^= b;
        h *%= 0x100000001b3;
    }
    return h;
}

pub fn mixFingerprint(seed: u64, next: u64) u64 {
    return (seed ^ next) *% 0x9E3779B97F4A7C15;
}

pub fn fingerprint(deps: []const u64) u64 {
    var h: u64 = 0xcbf29ce484222325;
    for (deps) |d| h = mixFingerprint(h, d);
    return h;
}

pub fn Ref(comptime T: type) type {
    return struct { value: T };
}

const MemoSlot = struct {
    fingerprint: u64,
    value: *anyopaque,
};

const EffectSlot = struct {
    fingerprint: u64,
    touched_frame: usize,
    cleanup: ?*anyopaque = null,
    cleanup_fn: ?*const fn (*anyopaque) void = null,
    pending: bool = true,
};

const PendingEffect = struct {
    ctx: *anyopaque,
    run: *const fn (*anyopaque) ?*anyopaque,
};

pub const CloseGuardSlot = struct {
    key: []const u8,
    can_close: *const fn (*anyopaque) bool,
    ctx: *anyopaque,
};

pub const InfiniteSlot = struct {
    ptr: *anyopaque,
    destroy: *const fn (*anyopaque) void,
};

pub const NavigationSlot = struct {
    ptr: *anyopaque,
    destroy: *const fn (*anyopaque) void,
};

pub const FocusRequest = struct {
    ref: *@import("ir.zig").RefSlot,
    state: @import("ir.zig").FocusState,
};

pub const HookState = struct {
    allocator: std.mem.Allocator,
    arena: std.heap.ArenaAllocator,
    refresh_ctx: ?*anyopaque = null,
    refresh_fn: ?*const fn (*anyopaque) void = null,
    memos: std.StringHashMap(MemoSlot),
    refs: std.StringHashMap(*anyopaque),
    effects: std.StringHashMap(EffectSlot),
    pending_effects: std.StringHashMap(PendingEffect),
    focus_requests: std.array_list.Managed(FocusRequest),
    title_bar_slot: ?*@import("ir.zig").RefSlot = null,
    title_bar_height: ?i32 = null,
    close_guard_slot: ?CloseGuardSlot = null,
    frame: usize = 0,
    flushing: bool = false,
    auto_key: usize = 0,
    active_scope: u64 = 0,

    resources: std.StringHashMap(*async_mod.ResourceSlot),
    mutations: std.StringHashMap(*async_mod.MutationSlot),
    query_cache: async_mod.QueryCache,
    async_bridge: ?async_mod.Bridge = null,
    pending_count: usize = 0,
    async_sync: bool = false,

    commands: std.StringHashMap(*command_mod.CommandSlot),
    validations: std.StringHashMap(*validation_mod.ValidationContext),
    persisteds: std.StringHashMap(*anyopaque),
    infinites: std.StringHashMap(InfiniteSlot),
    navigations: std.StringHashMap(NavigationSlot),

    touched: std.AutoHashMap(u64, usize),

    pub fn init(backing: std.mem.Allocator) HookState {
        return .{
            .allocator = backing,
            .arena = std.heap.ArenaAllocator.init(backing),
            .memos = std.StringHashMap(MemoSlot).init(backing),
            .refs = std.StringHashMap(*anyopaque).init(backing),
            .effects = std.StringHashMap(EffectSlot).init(backing),
            .pending_effects = std.StringHashMap(PendingEffect).init(backing),
            .focus_requests = std.array_list.Managed(FocusRequest).init(backing),
            .resources = std.StringHashMap(*async_mod.ResourceSlot).init(backing),
            .mutations = std.StringHashMap(*async_mod.MutationSlot).init(backing),
            .query_cache = async_mod.QueryCache.init(backing),
            .commands = std.StringHashMap(*command_mod.CommandSlot).init(backing),
            .validations = std.StringHashMap(*validation_mod.ValidationContext).init(backing),
            .persisteds = std.StringHashMap(*anyopaque).init(backing),
            .infinites = std.StringHashMap(InfiniteSlot).init(backing),
            .navigations = std.StringHashMap(NavigationSlot).init(backing),
            .touched = std.AutoHashMap(u64, usize).init(backing),
        };
    }

    pub fn deinit(self: *HookState) void {
        var eit = self.effects.iterator();
        while (eit.next()) |e| {
            if (e.value_ptr.cleanup) |c| {
                if (e.value_ptr.cleanup_fn) |f| f(c);
            }
        }
        self.effects.deinit();
        self.pending_effects.deinit();
        self.focus_requests.deinit();
        var rit = self.resources.iterator();
        while (rit.next()) |e| e.value_ptr.*.deinit();
        self.resources.deinit();
        var mit = self.mutations.iterator();
        while (mit.next()) |e| e.value_ptr.*.deinit();
        self.mutations.deinit();
        self.query_cache.deinit();
        var cit = self.commands.iterator();
        while (cit.next()) |e| e.value_ptr.*.deinit();
        self.commands.deinit();
        var vit = self.validations.iterator();
        while (vit.next()) |e| e.value_ptr.*.deinit();
        self.validations.deinit();
        self.persisteds.deinit();
        var iit = self.infinites.iterator();
        while (iit.next()) |e| e.value_ptr.destroy(e.value_ptr.ptr);
        self.infinites.deinit();
        var nit = self.navigations.iterator();
        while (nit.next()) |e| e.value_ptr.destroy(e.value_ptr.ptr);
        self.navigations.deinit();
        self.memos.deinit();
        self.refs.deinit();
        self.touched.deinit();
        self.arena.deinit();
    }

    pub fn beginFrame(self: *HookState) void {
        self.auto_key = 0;
        self.active_scope = 0;
        self.pending_count = 0;
        self.frame += 1;
    }

    pub fn setRefreshBridge(self: *HookState, ctx: *anyopaque, comptime f: *const fn (*anyopaque) void) void {
        self.refresh_ctx = ctx;
        self.refresh_fn = f;
    }

    pub fn requestRefresh(self: *HookState) void {
        if (self.refresh_fn) |f| f(self.refresh_ctx.?);
    }

    pub fn setDispatcherBridge(self: *HookState, bridge: async_mod.Bridge, sync: bool) void {
        self.async_bridge = bridge;
        self.async_sync = sync;
    }

    pub fn resolveKey(self: *HookState, key: Key, prefix: []const u8, buf: []u8) []const u8 {
        const scope = self.active_scope;
        const resolved: []const u8 = if (key) |k| blk: {
            break :blk if (scope == 0) k else scopedKey(prefix, scope, k, buf);
        } else blk: {
            self.auto_key += 1;
            const n = self.auto_key;
            if (scope == 0) break :blk std.fmt.bufPrint(buf, "{s}-auto-{d}", .{ prefix, n }) catch "";
            var num_buf: [24]u8 = undefined;
            const auto = std.fmt.bufPrint(&num_buf, "{d}", .{n}) catch "";
            break :blk scopedKey(prefix, scope, auto, buf);
        };
        self.touched.put(hashKey(resolved), self.frame) catch {};
        return resolved;
    }

    fn hashKey(k: []const u8) u64 {
        var h: u64 = 0xcbf29ce484222325;
        for (k) |b| {
            h ^= b;
            h *%= 0x100000001b3;
        }
        return h;
    }

    fn scopedKey(prefix: []const u8, scope: u64, key: []const u8, buf: []u8) []const u8 {
        return std.fmt.bufPrint(buf, "{s}@{x}:{s}", .{ prefix, scope, key }) catch blk: {
            var h: u64 = 0xcbf29ce484222325;
            for (key) |b| {
                h ^= b;
                h *%= 0x100000001b3;
            }
            break :blk std.fmt.bufPrint(buf, "{s}@{x}#{x}", .{ prefix, scope, h }) catch "";
        };
    }

    pub fn dupeKey(self: *HookState, k: []const u8) []const u8 {
        return self.arena.allocator().dupe(u8, k) catch k;
    }

    pub fn commandSlot(self: *HookState, key: Key) *command_mod.CommandSlot {
        var buf: [64]u8 = undefined;
        const k = self.resolveKey(key, "command", &buf);
        if (self.commands.get(k)) |p| return p;
        const slot = self.arena.allocator().create(command_mod.CommandSlot) catch
            return @ptrCast(@alignCast(&self.auto_key));
        slot.* = .{};
        self.commands.put(self.dupeKey(k), slot) catch {};
        return slot;
    }

    pub fn infiniteKey(self: *HookState, buf: []u8) []const u8 {
        return self.resolveKey(null, "infinite", buf);
    }

    pub fn infiniteGet(self: *HookState, k: []const u8) ?*anyopaque {
        if (self.infinites.get(k)) |slot| return slot.ptr;
        return null;
    }

    pub fn infinitePut(self: *HookState, k: []const u8, ptr: *anyopaque, destroy: *const fn (*anyopaque) void) void {
        self.infinites.put(self.dupeKey(k), .{ .ptr = ptr, .destroy = destroy }) catch {};
    }

    pub fn navigationKey(self: *HookState, buf: []u8) []const u8 {
        return self.resolveKey(null, "navigation", buf);
    }
    pub fn navigationGet(self: *HookState, k: []const u8) ?*anyopaque {
        if (self.navigations.get(k)) |slot| return slot.ptr;
        return null;
    }
    pub fn navigationPut(self: *HookState, k: []const u8, ptr: *anyopaque, destroy: *const fn (*anyopaque) void) void {
        self.navigations.put(self.dupeKey(k), .{ .ptr = ptr, .destroy = destroy }) catch {};
    }

    pub fn memo(
        self: *HookState,
        comptime T: type,
        key: Key,
        fp: u64,
        compute_ctx: *anyopaque,
        compute: *const fn (*anyopaque) T,
    ) T {
        var buf: [64]u8 = undefined;
        const k = self.resolveKey(key, "memo", &buf);

        if (self.memos.getPtr(k)) |slot| {
            if (fp != ALWAYS and slot.fingerprint == fp) {
                return @as(*T, @ptrCast(@alignCast(slot.value))).*;
            }
            const fresh = compute(compute_ctx);
            const cell: *T = @ptrCast(@alignCast(slot.value));
            cell.* = fresh;
            slot.fingerprint = fp;
            return fresh;
        }

        const fresh = compute(compute_ctx);
        const cell = self.arena.allocator().create(T) catch return fresh;
        cell.* = fresh;
        self.memos.put(self.dupeKey(k), .{ .fingerprint = fp, .value = cell }) catch {};
        return fresh;
    }

    pub fn elementRef(self: *HookState) *@import("ir.zig").RefSlot {
        const slot = self.arena.allocator().create(@import("ir.zig").RefSlot) catch
            return @ptrCast(@alignCast(&self.auto_key));
        slot.* = .{};
        return slot;
    }

    pub fn ref(self: *HookState, comptime T: type, key: Key, initial: T) *Ref(T) {
        var buf: [64]u8 = undefined;
        const k = self.resolveKey(key, "ref", &buf);

        if (self.refs.get(k)) |p| return @ptrCast(@alignCast(p));

        const cell = self.arena.allocator().create(Ref(T)) catch {
            const fallback = self.arena.allocator().create(Ref(T)) catch return @ptrCast(@alignCast(&self.auto_key));
            fallback.* = .{ .value = initial };
            return fallback;
        };
        cell.* = .{ .value = initial };
        self.refs.put(self.dupeKey(k), @ptrCast(cell)) catch {};
        return cell;
    }

    pub fn effect(
        self: *HookState,
        key: Key,
        fp: u64,
        effect_ctx: *anyopaque,
        run: *const fn (*anyopaque) ?*anyopaque,
        cleanup_fn: ?*const fn (*anyopaque) void,
    ) void {
        var buf: [64]u8 = undefined;
        const k = self.resolveKey(key, "effect", &buf);
        if (self.effects.getPtr(k)) |slot| {
            slot.touched_frame = self.frame;
            slot.cleanup_fn = cleanup_fn;
            if (slot.fingerprint == fp) return;
            slot.fingerprint = fp;
            slot.pending = true;
            self.pending_effects.put(self.dupeKey(k), .{ .ctx = effect_ctx, .run = run }) catch {};
            return;
        }
        self.effects.put(self.dupeKey(k), .{
            .fingerprint = fp,
            .touched_frame = self.frame,
            .cleanup_fn = cleanup_fn,
        }) catch return;
        self.pending_effects.put(self.dupeKey(k), .{ .ctx = effect_ctx, .run = run }) catch {};
    }

    pub fn flushEffects(self: *HookState) void {
        var remove = std.array_list.Managed([]const u8).init(self.allocator);
        defer remove.deinit();
        var it = self.effects.iterator();
        while (it.next()) |e| {
            if (e.value_ptr.touched_frame != self.frame) {
                if (e.value_ptr.cleanup) |c| {
                    if (e.value_ptr.cleanup_fn) |f| f(c);
                }
                remove.append(e.key_ptr.*) catch {};
            }
        }
        for (remove.items) |k| _ = self.effects.remove(k);

        var pit = self.pending_effects.iterator();
        while (pit.next()) |e| {
            const slot = self.effects.getPtr(e.key_ptr.*) orelse continue;
            if (!slot.pending) continue;
            if (slot.cleanup) |c| {
                if (slot.cleanup_fn) |f| f(c);
                slot.cleanup = null;
            }
            slot.cleanup = e.value_ptr.run(e.value_ptr.ctx);
            slot.pending = false;
        }
        self.pending_effects.clearRetainingCapacity();
    }

    fn wasTouched(self: *HookState, k: []const u8) bool {
        return (self.touched.get(hashKey(k)) orelse 0) == self.frame;
    }

    pub fn flushStale(self: *HookState) void {
        var stale = std.array_list.Managed([]const u8).init(self.allocator);
        defer stale.deinit();

        stale.clearRetainingCapacity();
        var mit = self.memos.iterator();
        while (mit.next()) |e| if (!self.wasTouched(e.key_ptr.*)) stale.append(e.key_ptr.*) catch {};
        for (stale.items) |k| _ = self.memos.remove(k);

        stale.clearRetainingCapacity();
        var rit = self.refs.iterator();
        while (rit.next()) |e| if (!self.wasTouched(e.key_ptr.*)) stale.append(e.key_ptr.*) catch {};
        for (stale.items) |k| _ = self.refs.remove(k);

        stale.clearRetainingCapacity();
        var cit = self.commands.iterator();
        while (cit.next()) |e| if (!self.wasTouched(e.key_ptr.*)) stale.append(e.key_ptr.*) catch {};
        for (stale.items) |k| {
            if (self.commands.fetchRemove(k)) |e| e.value.deinit();
        }

        stale.clearRetainingCapacity();
        var vit = self.validations.iterator();
        while (vit.next()) |e| if (!self.wasTouched(e.key_ptr.*)) stale.append(e.key_ptr.*) catch {};
        for (stale.items) |k| {
            if (self.validations.fetchRemove(k)) |e| e.value.deinit();
        }

        stale.clearRetainingCapacity();
        var iit = self.infinites.iterator();
        while (iit.next()) |e| if (!self.wasTouched(e.key_ptr.*)) stale.append(e.key_ptr.*) catch {};
        for (stale.items) |k| {
            if (self.infinites.fetchRemove(k)) |e| e.value.destroy(e.value.ptr);
        }

        stale.clearRetainingCapacity();
        var nit = self.navigations.iterator();
        while (nit.next()) |e| if (!self.wasTouched(e.key_ptr.*)) stale.append(e.key_ptr.*) catch {};
        for (stale.items) |k| {
            if (self.navigations.fetchRemove(k)) |e| e.value.destroy(e.value.ptr);
        }

        stale.clearRetainingCapacity();
        var resit = self.resources.iterator();
        while (resit.next()) |e| if (!self.wasTouched(e.key_ptr.*)) stale.append(e.key_ptr.*) catch {};
        for (stale.items) |k| {
            if (self.resources.fetchRemove(k)) |e| e.value.deinit();
        }

        stale.clearRetainingCapacity();
        var mutit = self.mutations.iterator();
        while (mutit.next()) |e| if (!self.wasTouched(e.key_ptr.*)) stale.append(e.key_ptr.*) catch {};
        for (stale.items) |k| {
            if (self.mutations.fetchRemove(k)) |e| e.value.deinit();
        }

        self.touched.clearRetainingCapacity();
    }

    pub fn requestFocus(self: *HookState, slot: *@import("ir.zig").RefSlot, state: @import("ir.zig").FocusState) void {
        self.focus_requests.append(.{ .ref = slot, .state = state }) catch {};
    }

    pub fn requestTitleBar(self: *HookState, slot: *@import("ir.zig").RefSlot, height_option: ?i32) void {
        self.title_bar_slot = slot;
        self.title_bar_height = height_option;
    }

    pub fn focusScope(self: *HookState) *FocusScope {
        const s = self.arena.allocator().create(FocusScope) catch
            return @ptrCast(@alignCast(&self.auto_key));
        s.* = .{ .allocator = self.arena.allocator() };
        return s;
    }

    fn resourceSlot(self: *HookState, k: []const u8) *async_mod.ResourceSlot {
        if (self.resources.get(k)) |p| return p;
        const slot = self.arena.allocator().create(async_mod.ResourceSlot) catch
            return @ptrCast(@alignCast(&self.auto_key));
        slot.* = .{};
        self.resources.put(self.dupeKey(k), slot) catch {};
        return slot;
    }

    fn mutationSlot(self: *HookState, k: []const u8) *async_mod.MutationSlot {
        if (self.mutations.get(k)) |p| return p;
        const slot = self.arena.allocator().create(async_mod.MutationSlot) catch
            return @ptrCast(@alignCast(&self.auto_key));
        slot.* = .{};
        self.mutations.put(self.dupeKey(k), slot) catch {};
        return slot;
    }

    pub fn resource(
        self: *HookState,
        comptime T: type,
        key: Key,
        fp: u64,
        ctx: anytype,
        fetch: *const fn (*anyopaque) anyerror!T,
    ) async_mod.AsyncValue(T) {
        var buf: [64]u8 = undefined;
        const k = self.resolveKey(key, "resource", &buf);
        const slot = self.resourceSlot(k);

        if (!slot.ever_fetched or slot.fp != fp) {
            slot.markPending(fp);
            if (slot.cache_key.len == 0) slot.cache_key = self.dupeKey(k);
            const cache_key = slot.cache_key;
            if (self.query_cache.get(T, cache_key, fp)) |cached| {
                slot.putReady(T, cached);
            } else if (self.async_bridge) |base| {
                const C = @TypeOf(ctx);
                const cell = std.heap.page_allocator.create(C) catch {
                    slot.putFailed(error.FetchStartFailed);
                    return slot.read(T);
                };
                cell.* = ctx;
                var bridge = base;
                bridge.sync = self.async_sync;
                async_mod.spawnFetch(T, bridge, &self.query_cache, slot, cache_key, @ptrCast(cell), fetch, async_mod.destroyValueFn(C)) catch {
                    std.heap.page_allocator.destroy(cell);
                    slot.putFailed(error.FetchStartFailed);
                };
            } else {
                slot.putFailed(error.NoDispatcher);
            }
        }

        const value = slot.read(T);
        if (value.isPending()) self.pending_count += 1;
        return value;
    }

    pub fn mutation(
        self: *HookState,
        comptime I: type,
        comptime R: type,
        key: Key,
        args: async_mod.MutationArgs(I, R),
    ) async_mod.Mutation(I, R) {
        var buf: [64]u8 = undefined;
        const k = self.resolveKey(key, "mutation", &buf);
        const slot = self.mutationSlot(k);
        const bridge: ?async_mod.Bridge = if (self.async_bridge) |base| blk: {
            var b = base;
            b.sync = self.async_sync;
            break :blk b;
        } else null;
        return .{
            .slot = slot,
            .args = args,
            .bridge = bridge,
            .cache = &self.query_cache,
        };
    }

    pub fn anyPending(self: *const HookState) bool {
        return self.pending_count > 0;
    }
};

pub const FocusScope = struct {
    refs: std.ArrayListUnmanaged(*@import("ir.zig").RefSlot) = .empty,
    allocator: std.mem.Allocator = undefined,
    active: bool = false,
    current: ?*@import("ir.zig").RefSlot = null,

    pub fn activate(self: *FocusScope) void {
        self.active = true;
    }

    pub fn deactivate(self: *FocusScope) void {
        self.active = false;
        self.current = null;
    }

    pub fn currentFocus(self: *const FocusScope) ?*@import("ir.zig").RefSlot {
        return self.current;
    }

    pub fn handleKey(self: *FocusScope, key_i32: i32) bool {
        if (!self.active) return false;
        const forward = key_i32 == 9;
        const backward = key_i32 == -9;
        if (!forward and !backward) return false;
        const target = if (forward)
            (if (self.current) |c| self.next(c) else self.first())
        else
            (if (self.current) |c| self.prev(c) else self.last());
        const ref = target orelse return false;
        self.current = ref;
        return true;
    }

    pub fn add(self: *FocusScope, ref: *@import("ir.zig").RefSlot) usize {
        const idx = self.refs.items.len;
        self.refs.append(self.allocator, ref) catch return idx;
        return idx;
    }

    pub fn clear(self: *FocusScope) void {
        self.refs.clearRetainingCapacity();
    }

    pub fn count(self: *const FocusScope) usize {
        return self.refs.items.len;
    }

    pub fn next(self: *const FocusScope, current: *@import("ir.zig").RefSlot) ?*@import("ir.zig").RefSlot {
        if (self.refs.items.len == 0) return null;
        for (self.refs.items, 0..) |r, i| {
            if (r == current) return self.refs.items[(i + 1) % self.refs.items.len];
        }
        return self.refs.items[0];
    }

    pub fn prev(self: *const FocusScope, current: *@import("ir.zig").RefSlot) ?*@import("ir.zig").RefSlot {
        if (self.refs.items.len == 0) return null;
        for (self.refs.items, 0..) |r, i| {
            if (r == current) return self.refs.items[(i + self.refs.items.len - 1) % self.refs.items.len];
        }
        return self.refs.items[self.refs.items.len - 1];
    }

    pub fn first(self: *const FocusScope) ?*@import("ir.zig").RefSlot {
        return if (self.refs.items.len == 0) null else self.refs.items[0];
    }

    pub fn last(self: *const FocusScope) ?*@import("ir.zig").RefSlot {
        return if (self.refs.items.len == 0) null else self.refs.items[self.refs.items.len - 1];
    }
};

test "useMemo caches while the fingerprint is unchanged and recomputes on change" {
    const gpa = std.testing.allocator;
    var hs = HookState.init(gpa);
    defer hs.deinit();

    const Ctx = struct { calls: usize = 0, base: u32 = 0 };
    var c = Ctx{ .base = 1 };
    const compute = struct {
        fn f(p: *anyopaque) u32 {
            const ctx: *Ctx = @ptrCast(@alignCast(p));
            ctx.calls += 1;
            return ctx.base * 2;
        }
    }.f;

    const fp1 = fingerprint(&.{@as(u64, 1)});
    try std.testing.expectEqual(@as(u32, 2), hs.memo(u32, "m", fp1, @ptrCast(&c), compute));
    try std.testing.expectEqual(@as(u32, 2), hs.memo(u32, "m", fp1, @ptrCast(&c), compute));
    try std.testing.expectEqual(@as(usize, 1), c.calls);

    const fp2 = fingerprint(&.{@as(u64, 2)});
    c.base = 5;
    try std.testing.expectEqual(@as(u32, 10), hs.memo(u32, "m", fp2, @ptrCast(&c), compute));
    try std.testing.expectEqual(@as(usize, 2), c.calls);
}

test "useMemo ALWAYS recomputes every call" {
    const gpa = std.testing.allocator;
    var hs = HookState.init(gpa);
    defer hs.deinit();

    const Ctx = struct { calls: usize = 0 };
    var c = Ctx{};
    const compute = struct {
        fn f(p: *anyopaque) u32 {
            const ctx: *Ctx = @ptrCast(@alignCast(p));
            ctx.calls += 1;
            return @intCast(ctx.calls);
        }
    }.f;

    _ = hs.memo(u32, "m", ALWAYS, @ptrCast(&c), compute);
    _ = hs.memo(u32, "m", ALWAYS, @ptrCast(&c), compute);
    try std.testing.expectEqual(@as(usize, 2), c.calls);
}

test "useRef keeps a stable address and value across begins" {
    const gpa = std.testing.allocator;
    var hs = HookState.init(gpa);
    defer hs.deinit();

    const r1 = hs.ref(u32, "r", 7);
    try std.testing.expectEqual(@as(u32, 7), r1.value);
    r1.value = 42;
    hs.beginFrame();
    const r2 = hs.ref(u32, "r", 7);
    try std.testing.expectEqual(r1, r2);
    try std.testing.expectEqual(@as(u32, 42), r2.value);
}

test "memo and ref keys are independent; auto keys follow call order" {
    const gpa = std.testing.allocator;
    var hs = HookState.init(gpa);
    defer hs.deinit();

    const r = hs.ref(u32, "same", 1);
    const one = struct {
        fn f(_: *anyopaque) u32 {
            return 9;
        }
    }.f;
    const m = hs.memo(u32, "same", 0, @ptrCast(&hs), one);
    try std.testing.expectEqual(@as(u32, 1), r.value);
    try std.testing.expectEqual(@as(u32, 9), m);

    hs.beginFrame();
    const a1 = hs.ref(u32, null, 1);
    const a2 = hs.ref(u32, null, 2);
    hs.beginFrame();
    const b1 = hs.ref(u32, null, 100);
    const b2 = hs.ref(u32, null, 200);
    try std.testing.expectEqual(a1, b1);
    try std.testing.expectEqual(a2, b2);
    try std.testing.expectEqual(@as(u32, 1), b1.value);
    try std.testing.expectEqual(@as(u32, 2), b2.value);
}

test "WP4: hook slots not declared in the current frame are cleaned" {
    const gpa = std.testing.allocator;
    var hs = HookState.init(gpa);
    defer hs.deinit();

    const Ctx = struct { calls: usize = 0 };
    var c = Ctx{};
    const compute = struct {
        fn f(p: *anyopaque) u32 {
            const ctx: *Ctx = @ptrCast(@alignCast(p));
            ctx.calls += 1;
            return @intCast(ctx.calls);
        }
    }.f;

    _ = hs.memo(u32, "m", 0, @ptrCast(&c), compute);
    _ = hs.ref(u32, "r", 7);
    try std.testing.expectEqual(@as(usize, 1), hs.memos.count());
    try std.testing.expectEqual(@as(usize, 1), hs.refs.count());

    hs.beginFrame();
    hs.flushStale();
    try std.testing.expectEqual(@as(usize, 0), hs.memos.count());
    try std.testing.expectEqual(@as(usize, 0), hs.refs.count());

    _ = hs.memo(u32, "m", 0, @ptrCast(&c), compute);
    _ = hs.ref(u32, "r", 9);
    try std.testing.expectEqual(@as(usize, 1), hs.memos.count());
    hs.flushStale();
    try std.testing.expectEqual(@as(usize, 1), hs.memos.count());
    try std.testing.expectEqual(@as(u32, 9), hs.ref(u32, "r", 0).value);
}

test "scoped hook keys: same explicit key in two scopes resolves to distinct keys" {
    const gpa = std.testing.allocator;
    var hs = HookState.init(gpa);
    defer hs.deinit();

    var buf_root: [64]u8 = undefined;
    var buf_a: [64]u8 = undefined;
    var buf_b: [64]u8 = undefined;

    const root = hs.resolveKey("shared", "memo", &buf_root);
    hs.active_scope = 0x1234;
    const scoped_a = hs.resolveKey("shared", "memo", &buf_a);
    try std.testing.expect(!std.mem.eql(u8, root, scoped_a));
    try std.testing.expect(std.mem.indexOf(u8, scoped_a, "@1234:") != null);

    hs.active_scope = 0x5678;
    const scoped_b = hs.resolveKey("shared", "memo", &buf_b);
    try std.testing.expect(!std.mem.eql(u8, scoped_a, scoped_b));

    hs.beginFrame();
    const after_reset = hs.resolveKey("shared", "memo", &buf_root);
    try std.testing.expectEqualStrings(root, after_reset);
    hs.active_scope = 0x1234;
    const scoped_again = hs.resolveKey("shared", "memo", &buf_a);
    try std.testing.expectEqualStrings(scoped_a, scoped_again);
}

test "useEffect runs on mount and deps change, skips unchanged, cleans up on unmount" {
    const gpa = std.testing.allocator;
    var hs = HookState.init(gpa);
    defer hs.deinit();

    const Ctx = struct {
        runs: usize = 0,
        cleanups: usize = 0,
    };
    var c = Ctx{};
    const run = struct {
        fn f(p: *anyopaque) ?*anyopaque {
            const ctx: *Ctx = @ptrCast(@alignCast(p));
            ctx.runs += 1;
            return @ptrCast(ctx);
        }
    }.f;
    const cleanup = struct {
        fn f(p: *anyopaque) void {
            const ctx: *Ctx = @ptrCast(@alignCast(p));
            ctx.cleanups += 1;
        }
    }.f;

    hs.beginFrame();
    hs.effect("e", fingerprint(&.{@as(u64, 1)}), @ptrCast(&c), run, cleanup);
    hs.flushEffects();
    try std.testing.expectEqual(@as(usize, 1), c.runs);
    try std.testing.expectEqual(@as(usize, 0), c.cleanups);

    hs.beginFrame();
    hs.effect("e", fingerprint(&.{@as(u64, 1)}), @ptrCast(&c), run, cleanup);
    hs.flushEffects();
    try std.testing.expectEqual(@as(usize, 1), c.runs);

    hs.beginFrame();
    hs.effect("e", fingerprint(&.{@as(u64, 2)}), @ptrCast(&c), run, cleanup);
    hs.flushEffects();
    try std.testing.expectEqual(@as(usize, 2), c.runs);
    try std.testing.expectEqual(@as(usize, 1), c.cleanups);

    hs.beginFrame();
    hs.flushEffects();
    try std.testing.expectEqual(@as(usize, 0), hs.effects.count());
    try std.testing.expectEqual(@as(usize, 2), c.cleanups);
}

test "focus requests are queued and drained in order" {
    const gpa = std.testing.allocator;
    var hs = HookState.init(gpa);
    defer hs.deinit();

    var a = @import("ir.zig").RefSlot{};
    var b = @import("ir.zig").RefSlot{};
    hs.beginFrame();
    hs.requestFocus(&a, .programmatic);
    hs.requestFocus(&b, .keyboard);
    try std.testing.expectEqual(@as(usize, 2), hs.focus_requests.items.len);
    try std.testing.expectEqual(@as(i32, 3), @backingInt(hs.focus_requests.items[0].state));
    try std.testing.expectEqual(@as(i32, 2), @backingInt(hs.focus_requests.items[1].state));
}

test "FocusScope cycles focus in a wrapping ring" {
    const gpa = std.testing.allocator;
    var hs = HookState.init(gpa);
    defer hs.deinit();

    var a = @import("ir.zig").RefSlot{};
    var b = @import("ir.zig").RefSlot{};
    var c = @import("ir.zig").RefSlot{};
    const scope = hs.focusScope();
    _ = scope.add(&a);
    _ = scope.add(&b);
    _ = scope.add(&c);
    try std.testing.expectEqual(@as(usize, 3), scope.count());
    try std.testing.expectEqual(&b, scope.next(&a));
    try std.testing.expectEqual(&c, scope.next(&b));
    try std.testing.expectEqual(&a, scope.next(&c));
    try std.testing.expectEqual(&c, scope.prev(&a));
    try std.testing.expectEqual(&a, scope.first());
    try std.testing.expectEqual(&c, scope.last());
    scope.clear();
    try std.testing.expectEqual(@as(usize, 0), scope.count());
    try std.testing.expect(scope.next(&a) == null);
}

test "FocusScope.handleKey: active gate, Tab wrap-around and Shift+Tab reverse" {
    const gpa = std.testing.allocator;
    var hs = HookState.init(gpa);
    defer hs.deinit();

    var a = @import("ir.zig").RefSlot{};
    var b = @import("ir.zig").RefSlot{};
    var c = @import("ir.zig").RefSlot{};
    const scope = hs.focusScope();
    _ = scope.add(&a);
    _ = scope.add(&b);
    _ = scope.add(&c);

    try std.testing.expect(!scope.handleKey(9));
    try std.testing.expect(scope.currentFocus() == null);

    scope.activate();
    try std.testing.expect(scope.active);
    try std.testing.expect(scope.handleKey(9));
    try std.testing.expectEqual(&a, scope.currentFocus().?);
    try std.testing.expect(scope.handleKey(9));
    try std.testing.expectEqual(&b, scope.currentFocus().?);
    try std.testing.expect(scope.handleKey(9));
    try std.testing.expectEqual(&c, scope.currentFocus().?);
    try std.testing.expect(scope.handleKey(9));
    try std.testing.expectEqual(&a, scope.currentFocus().?);
    try std.testing.expect(scope.handleKey(-9));
    try std.testing.expectEqual(&c, scope.currentFocus().?);
    try std.testing.expect(!scope.handleKey(27));
    try std.testing.expectEqual(&c, scope.currentFocus().?);

    scope.deactivate();
    try std.testing.expect(!scope.active);
    try std.testing.expect(!scope.handleKey(9));
}

const SyncProbe = struct {
    refreshes: usize = 0,
    fn enqueue(_: *anyopaque, target: *anyopaque, invoke: *const fn (*anyopaque) callconv(.c) void) bool {
        invoke(target);
        return true;
    }
    fn refresh(ctx: *anyopaque) void {
        const self: *SyncProbe = @ptrCast(@alignCast(ctx));
        self.refreshes += 1;
    }
};

const SumCtx = struct { n: i32 };
fn sumFetch(raw: *anyopaque) anyerror!i32 {
    const c: *SumCtx = @ptrCast(@alignCast(raw));
    return c.n * 10;
}
fn failFetch(_: *anyopaque) anyerror!i32 {
    return error.Boom;
}

test "useResource: fetch on mount, cache hit on re-render, refetch on deps change" {
    const gpa = std.testing.allocator;
    var hs = HookState.init(gpa);
    defer hs.deinit();
    var probe = SyncProbe{};
    hs.setDispatcherBridge(.{
        .enqueue_ctx = @ptrCast(&probe),
        .enqueue_fn = SyncProbe.enqueue,
        .refresh_ctx = @ptrCast(&probe),
        .refresh_fn = SyncProbe.refresh,
    }, true);

    var ctx = SumCtx{ .n = 7 };
    hs.beginFrame();
    const first = hs.resource(i32, "q", fingerprint(&.{@as(u64, 1)}), ctx, sumFetch);
    try std.testing.expect(first.isReady());
    try std.testing.expectEqual(@as(i32, 70), first.ready);
    try std.testing.expect(!hs.anyPending());

    hs.beginFrame();
    const second = hs.resource(i32, "q", fingerprint(&.{@as(u64, 1)}), ctx, sumFetch);
    try std.testing.expect(second.isReady());
    try std.testing.expectEqual(@as(i32, 70), second.ready);

    ctx.n = 9;
    hs.beginFrame();
    const third = hs.resource(i32, "q", fingerprint(&.{@as(u64, 2)}), ctx, sumFetch);
    try std.testing.expect(third.isReady());
    try std.testing.expectEqual(@as(i32, 90), third.ready);
}

test "useResource: failure surfaces and retry (deps bump) re-fetches" {
    const gpa = std.testing.allocator;
    var hs = HookState.init(gpa);
    defer hs.deinit();
    var probe = SyncProbe{};
    hs.setDispatcherBridge(.{
        .enqueue_ctx = @ptrCast(&probe),
        .enqueue_fn = SyncProbe.enqueue,
        .refresh_ctx = @ptrCast(&probe),
        .refresh_fn = SyncProbe.refresh,
    }, true);

    const ctx = SumCtx{ .n = 1 };
    hs.beginFrame();
    const failed = hs.resource(i32, "q", fingerprint(&.{@as(u64, 1)}), ctx, failFetch);
    try std.testing.expect(failed.isFailed());
    try std.testing.expect(failed.failed == error.Boom);

    hs.beginFrame();
    const retried = hs.resource(i32, "q", fingerprint(&.{@as(u64, 2)}), ctx, failFetch);
    try std.testing.expect(retried.isFailed());
    try std.testing.expect(retried.failed == error.Boom);
}

test "useResource without a bridge fails fast (no pending hang)" {
    const gpa = std.testing.allocator;
    var hs = HookState.init(gpa);
    defer hs.deinit();
    const ctx = SumCtx{ .n = 1 };
    hs.beginFrame();
    const value = hs.resource(i32, "q", 0, ctx, sumFetch);
    try std.testing.expect(value.isFailed());
    try std.testing.expect(value.failed == error.NoDispatcher);
}

test "pending count reflects pending resources declared this frame" {
    const gpa = std.testing.allocator;
    var hs = HookState.init(gpa);
    defer hs.deinit();
    hs.beginFrame();
    const slot = hs.resourceSlot("manual");
    slot.markPending(1);
    try std.testing.expect(!hs.anyPending());
    hs.pending_count += 1;
    try std.testing.expect(hs.anyPending());
    hs.beginFrame();
    try std.testing.expect(!hs.anyPending());
}

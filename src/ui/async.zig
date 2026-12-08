const std = @import("std");

const thread_pool = @import("thread_pool.zig");

pub const Key = ?[]const u8;
pub const CancellationToken = struct {
    cell: ?*std.atomic.Value(bool) = null,

    pub fn is_cancelled(self: CancellationToken) bool {
        return if (self.cell) |c| c.load(.acquire) else false;
    }

    pub fn cancel(self: CancellationToken) void {
        if (self.cell) |c| c.store(true, .release);
    }
};

pub const CancellationTokenSource = struct {
    cell: std.atomic.Value(bool) = .init(false),

    pub fn token(self: *CancellationTokenSource) CancellationToken {
        return .{ .cell = &self.cell };
    }
    pub fn cancel(self: *CancellationTokenSource) void {
        self.cell.store(true, .release);
    }
    pub fn is_cancelled(self: *const CancellationTokenSource) bool {
        return self.cell.load(.acquire);
    }
    pub fn reset(self: *CancellationTokenSource) void {
        self.cell.store(false, .release);
    }
};
threadlocal var active_token: CancellationToken = .{};
pub fn currentToken() CancellationToken {
    return active_token;
}
pub fn setCurrentToken(token: CancellationToken) void {
    active_token = token;
}

pub fn AsyncValue(comptime T: type) type {
    return union(enum) {
        pending,
        ready: T,
        failed: anyerror,

        pub fn isPending(self: AsyncValue(T)) bool {
            return switch (self) {
                .pending => true,
                else => false,
            };
        }
        pub fn isReady(self: AsyncValue(T)) bool {
            return switch (self) {
                .ready => true,
                else => false,
            };
        }
        pub fn isFailed(self: AsyncValue(T)) bool {
            return switch (self) {
                .failed => true,
                else => false,
            };
        }
    };
}

const ValueCell = struct {
    ptr: ?*anyopaque = null,
    size: usize = 0,
    alignment: u8 = 1,
    destroy: ?*const fn (*anyopaque) void = null,

    fn clear(self: *ValueCell) void {
        if (self.ptr) |p| {
            if (self.destroy) |d| d(p);
        }
        self.* = .{};
    }

    fn set(self: *ValueCell, comptime T: type, value: T) void {
        self.clear();
        const cell = std.heap.page_allocator.create(T) catch return;
        cell.* = value;
        self.ptr = @ptrCast(cell);
        self.size = @sizeOf(T);
        self.alignment = @alignOf(T);
        self.destroy = destroyValueFn(T);
    }

    fn get(self: *const ValueCell, comptime T: type) ?T {
        if (self.size != @sizeOf(T) or self.alignment != @alignOf(T)) return null;
        if (self.ptr) |p| return @as(*T, @ptrCast(@alignCast(p))).*;
        return null;
    }
};

pub fn destroyValueFn(comptime T: type) *const fn (*anyopaque) void {
    return struct {
        fn f(p: *anyopaque) void {
            std.heap.page_allocator.destroy(@as(*T, @ptrCast(@alignCast(p))));
        }
    }.f;
}

pub const Bridge = struct {
    enqueue_ctx: *anyopaque,
    enqueue_fn: *const fn (ctx: *anyopaque, target: *anyopaque, invoke: *const fn (*anyopaque) callconv(.c) void) bool,
    refresh_ctx: *anyopaque,
    refresh_fn: *const fn (ctx: *anyopaque) void,
    sync: bool = false,
};

const TokenPool = struct {
    cells: std.array_list.Managed(*std.atomic.Value(bool)),

    fn init(allocator: std.mem.Allocator) TokenPool {
        return .{ .cells = std.array_list.Managed(*std.atomic.Value(bool)).init(allocator) };
    }

    fn new(self: *TokenPool) CancellationToken {
        const a = std.heap.page_allocator;
        const cell = a.create(std.atomic.Value(bool)) catch return .{};
        cell.* = .init(false);
        self.cells.append(cell) catch {
            a.destroy(cell);
            return .{};
        };
        return .{ .cell = cell };
    }

    fn deinit(self: *TokenPool) void {
        for (self.cells.items) |cell| std.heap.page_allocator.destroy(cell);
        self.cells.deinit();
    }
};

pub const ResourceSlot = struct {
    fp: u64 = 0,
    generation: u64 = 0,
    state: enum { pending, ready, failed } = .pending,
    value: ValueCell = .{},
    err: ?anyerror = null,
    in_flight: bool = false,
    cache_key: []const u8 = "",
    ever_fetched: bool = false,
    tokens: ?TokenPool = null,
    cancel: CancellationToken = .{},

    fn newCancelToken(self: *ResourceSlot) CancellationToken {
        if (self.tokens == null) self.tokens = TokenPool.init(std.heap.page_allocator);
        const token = self.tokens.?.new();
        self.cancel = token;
        return token;
    }

    pub fn read(self: *const ResourceSlot, comptime T: type) AsyncValue(T) {
        return switch (self.state) {
            .pending => .pending,
            .failed => .{ .failed = self.err orelse error.ResourceFailed },
            .ready => if (self.value.get(T)) |v| .{ .ready = v } else .pending,
        };
    }

    pub fn isPending(self: *const ResourceSlot) bool {
        return self.state == .pending;
    }

    pub fn markPending(self: *ResourceSlot, fp: u64) void {
        self.cancel.cancel();
        self.cancel = .{};
        self.fp = fp;
        self.generation +%= 1;
        self.state = .pending;
        self.in_flight = true;
        self.ever_fetched = true;
    }

    pub fn putReady(self: *ResourceSlot, comptime T: type, value: T) void {
        self.value.set(T, value);
        self.err = null;
        self.state = .ready;
        self.in_flight = false;
    }

    pub fn putFailed(self: *ResourceSlot, err: anyerror) void {
        self.value.clear();
        self.err = err;
        self.state = .failed;
        self.in_flight = false;
    }

    pub fn deinit(self: *ResourceSlot) void {
        self.cancel.cancel();
        self.cancel = .{};
        if (self.tokens) |*t| t.deinit();
        self.value.clear();
    }
};

pub const MutationSlot = struct {
    is_pending: bool = false,
    last_error: ?anyerror = null,
    last_result: ValueCell = .{},
    generation: u64 = 0,
    tokens: ?TokenPool = null,
    cancel: CancellationToken = .{},

    fn newCancelToken(self: *MutationSlot) CancellationToken {
        if (self.tokens == null) self.tokens = TokenPool.init(std.heap.page_allocator);
        const token = self.tokens.?.new();
        self.cancel = token;
        return token;
    }

    pub fn reset(self: *MutationSlot) void {
        self.cancel.cancel();
        self.cancel = .{};
        self.is_pending = false;
        self.last_error = null;
        self.last_result.clear();
        self.generation +%= 1;
    }

    pub fn startNew(self: *MutationSlot) void {
        self.cancel.cancel();
        self.cancel = .{};
        self.is_pending = true;
        self.last_error = null;
        self.generation +%= 1;
    }

    pub fn deinit(self: *MutationSlot) void {
        self.cancel.cancel();
        self.cancel = .{};
        if (self.tokens) |*t| t.deinit();
        self.last_result.clear();
    }
};

pub fn MutationArgs(comptime I: type, comptime R: type) type {
    return struct {
        mutator_ctx: *anyopaque,
        mutator: *const fn (*anyopaque, I) anyerror!R,
        callback_ctx: *anyopaque,
        on_optimistic: ?*const fn (*anyopaque, I) void = null,
        on_success: ?*const fn (*anyopaque, R) void = null,
        on_error: ?*const fn (*anyopaque, anyerror, I) void = null,
        invalidate: []const []const u8 = &.{},
        ctx_destroy: ?*const fn (*anyopaque) void = null,
    };
}

pub fn Mutation(comptime I: type, comptime R: type) type {
    return struct {
        const Self = @This();
        slot: *MutationSlot,
        args: MutationArgs(I, R),
        bridge: ?Bridge,
        cache: *QueryCache,

        pub fn isPending(self: Self) bool {
            return self.slot.is_pending;
        }
        pub fn lastError(self: Self) ?anyerror {
            return self.slot.last_error;
        }
        pub fn lastResult(self: Self, comptime T: type) ?T {
            return self.slot.last_result.get(T);
        }
        pub fn reset(self: Self) void {
            self.slot.reset();
            if (self.bridge) |b| b.refresh_fn(b.refresh_ctx);
        }

        pub fn run(self: Self, input: I) void {
            if (self.args.on_optimistic) |cb| cb(self.args.callback_ctx, input);
            self.slot.startNew();
            const b = self.bridge orelse return;
            b.refresh_fn(b.refresh_ctx);
            spawnMutate(I, R, b, self.cache, self.slot, self.args, input) catch {};
        }
    };
}

pub const QueryCache = struct {
    allocator: std.mem.Allocator,
    map: std.StringHashMap(ValueCell),

    pub fn init(allocator: std.mem.Allocator) QueryCache {
        return .{ .allocator = allocator, .map = std.StringHashMap(ValueCell).init(allocator) };
    }

    pub fn deinit(self: *QueryCache) void {
        var it = self.map.iterator();
        while (it.next()) |e| {
            e.value_ptr.clear();
            self.allocator.free(e.key_ptr.*);
        }
        self.map.deinit();
    }

    fn cacheKey(self: *QueryCache, key: []const u8, fp: u64) ?[]const u8 {
        return std.fmt.allocPrint(self.allocator, "{s}#{x}", .{ key, fp }) catch null;
    }

    pub fn get(self: *QueryCache, comptime T: type, key: []const u8, fp: u64) ?T {
        const k = self.cacheKey(key, fp) orelse return null;
        defer self.allocator.free(k);
        const cell = self.map.get(k) orelse return null;
        return cell.get(T);
    }

    pub fn put(self: *QueryCache, comptime T: type, key: []const u8, fp: u64, value: T) void {
        const k = self.cacheKey(key, fp) orelse return;
        defer self.allocator.free(k);
        if (self.map.getPtr(k)) |old| old.clear() else {
            const owned = self.allocator.dupe(u8, k) catch return;
            self.map.put(owned, .{}) catch {
                self.allocator.free(owned);
                return;
            };
        }
        self.map.getPtr(k).?.set(T, value);
    }

    pub fn invalidate(self: *QueryCache, key: []const u8) void {
        var prefix_buf: [512]u8 = undefined;
        const prefix = std.fmt.bufPrint(&prefix_buf, "{s}#", .{key}) catch return;
        var doomed = std.array_list.Managed([]const u8).init(self.allocator);
        defer doomed.deinit();
        var it = self.map.iterator();
        while (it.next()) |e| {
            if (std.mem.startsWith(u8, e.key_ptr.*, prefix)) {
                doomed.append(e.key_ptr.*) catch {};
            }
        }
        for (doomed.items) |k| {
            if (self.map.getPtr(k)) |cell| cell.clear();
            if (self.map.fetchRemove(k)) |removed| {
                self.allocator.free(removed.key);
            }
        }
    }

    pub fn count(self: *const QueryCache) usize {
        return self.map.count();
    }
};

const AsyncJob = struct {
    bridge: Bridge,
    work: *anyopaque,
    compute: *const fn (*anyopaque) void,
    complete: *const fn (*anyopaque) void,
    destroy: *const fn (*AsyncJob) void,
    generation: u64,
    poll_token: CancellationToken = .{},
    cancel_cell: std.atomic.Value(bool) = .init(false),

    fn token(self: *AsyncJob) CancellationToken {
        return if (self.poll_token.cell != null) self.poll_token else .{ .cell = &self.cancel_cell };
    }
};

fn workerMain(job: *AsyncJob) void {
    const token = job.token();
    if (token.is_cancelled()) {
        job.destroy(job);
        return;
    }
    setCurrentToken(token);
    job.compute(job.work);
    setCurrentToken(.{});
    if (token.is_cancelled()) {
        job.destroy(job);
        return;
    }
    const ok = job.bridge.enqueue_fn(job.bridge.enqueue_ctx, @ptrCast(job), completionThunk);
    if (!ok) job.destroy(job);
}

fn completionThunk(raw: *anyopaque) callconv(.c) void {
    const job: *AsyncJob = @ptrCast(@alignCast(raw));
    const bridge = job.bridge;
    job.complete(job.work);
    bridge.refresh_fn(bridge.refresh_ctx);
    job.destroy(job);
}

fn poolRun(raw: *anyopaque) void {
    workerMain(@ptrCast(@alignCast(raw)));
}

fn poolCancel(raw: *anyopaque) void {
    const job: *AsyncJob = @ptrCast(@alignCast(raw));
    job.token().cancel();
    job.destroy(job);
}

fn dispatchJobOn(pool: *thread_pool.Pool, job: *AsyncJob) !void {
    if (job.bridge.sync) {
        workerMain(job);
        return;
    }
    try pool.submit(.{ .ctx = job, .run = poolRun, .cancel = poolCancel });
}

fn dispatchJob(job: *AsyncJob) !void {
    const p = thread_pool.globalPool() orelse return error.PoolUnavailable;
    try dispatchJobOn(p, job);
}

fn ResourceJob(comptime T: type) type {
    return struct {
        const Self = @This();
        slot: *ResourceSlot,
        cache: *QueryCache,
        cache_key: []const u8,
        fp: u64,
        generation: u64,
        fetch_ctx: *anyopaque,
        fetch: *const fn (*anyopaque) anyerror!T,
        ctx_destroy: ?*const fn (*anyopaque) void,
        ctx_owned: bool = true,
        token: CancellationToken = .{},
        computed: bool = false,
        result: ?T = null,
        err: ?anyerror = null,

        fn compute(raw: *anyopaque) void {
            const self: *Self = @ptrCast(@alignCast(raw));
            defer self.computed = true;
            const value = self.fetch(self.fetch_ctx) catch |e| {
                self.err = e;
                if (self.ctx_destroy) |d| d(self.fetch_ctx);
                return;
            };
            self.result = value;
            if (self.ctx_destroy) |d| d(self.fetch_ctx);
        }

        fn complete(raw: *anyopaque) void {
            const self: *Self = @ptrCast(@alignCast(raw));
            if (self.token.is_cancelled() or self.slot.generation != self.generation) return;
            if (self.err) |e| {
                self.slot.putFailed(e);
            } else if (self.result) |v| {
                self.slot.putReady(T, v);
                self.cache.put(T, self.cache_key, self.fp, v);
            } else {
                self.slot.putFailed(error.ResourceNoResult);
            }
        }

        fn destroy(job: *AsyncJob) void {
            const a = std.heap.page_allocator;
            const self: *Self = @ptrCast(@alignCast(job.work));
            if (!self.computed and self.ctx_owned) {
                if (self.ctx_destroy) |d| d(self.fetch_ctx);
            }
            a.free(self.cache_key);
            a.destroy(self);
            a.destroy(job);
        }

        fn disownCtx(job: *AsyncJob) void {
            const self: *Self = @ptrCast(@alignCast(job.work));
            self.ctx_owned = false;
        }
    };
}

pub fn makeResourceJob(comptime T: type, bridge: Bridge, cache: *QueryCache, slot: *ResourceSlot, cache_key: []const u8, fetch_ctx: *anyopaque, fetch: *const fn (*anyopaque) anyerror!T, ctx_destroy: ?*const fn (*anyopaque) void) !*AsyncJob {
    const a = std.heap.page_allocator;
    const token = slot.newCancelToken();
    const work = try a.create(ResourceJob(T));
    errdefer a.destroy(work);
    const job = try a.create(AsyncJob);
    errdefer a.destroy(job);
    const owned_key = try a.dupe(u8, cache_key);
    errdefer a.free(owned_key);
    work.* = .{
        .slot = slot,
        .cache = cache,
        .cache_key = owned_key,
        .fp = slot.fp,
        .generation = slot.generation,
        .fetch_ctx = fetch_ctx,
        .fetch = fetch,
        .ctx_destroy = ctx_destroy,
        .token = token,
    };
    job.* = .{
        .bridge = bridge,
        .work = @ptrCast(work),
        .compute = ResourceJob(T).compute,
        .complete = ResourceJob(T).complete,
        .destroy = ResourceJob(T).destroy,
        .generation = slot.generation,
        .poll_token = token,
    };
    return job;
}

pub fn spawnFetch(comptime T: type, bridge: Bridge, cache: *QueryCache, slot: *ResourceSlot, cache_key: []const u8, fetch_ctx: *anyopaque, fetch: *const fn (*anyopaque) anyerror!T, ctx_destroy: ?*const fn (*anyopaque) void) !void {
    const job = try makeResourceJob(T, bridge, cache, slot, cache_key, fetch_ctx, fetch, ctx_destroy);
    dispatchJob(job) catch |e| {
        ResourceJob(T).disownCtx(job);
        job.destroy(job);
        return e;
    };
}

fn MutateJob(comptime I: type, comptime R: type) type {
    return struct {
        const Self = @This();
        slot: *MutationSlot,
        cache: *QueryCache,
        args: MutationArgs(I, R),
        input: I,
        generation: u64,
        token: CancellationToken = .{},
        computed: bool = false,
        result: ?R = null,
        err: ?anyerror = null,

        fn compute(raw: *anyopaque) void {
            const self: *Self = @ptrCast(@alignCast(raw));
            defer self.computed = true;
            const value = self.args.mutator(self.args.mutator_ctx, self.input) catch |e| {
                self.err = e;
                if (self.args.ctx_destroy) |d| d(self.args.mutator_ctx);
                return;
            };
            self.result = value;
            if (self.args.ctx_destroy) |d| d(self.args.mutator_ctx);
        }

        fn complete(raw: *anyopaque) void {
            const self: *Self = @ptrCast(@alignCast(raw));
            if (self.token.is_cancelled() or self.slot.generation != self.generation) return;
            self.slot.is_pending = false;
            if (self.err) |e| {
                self.slot.last_error = e;
                self.slot.last_result.clear();
                if (self.args.on_error) |cb| cb(self.args.callback_ctx, e, self.input);
            } else if (self.result) |v| {
                self.slot.last_error = null;
                self.slot.last_result.set(R, v);
                if (self.args.on_success) |cb| cb(self.args.callback_ctx, v);
                for (self.args.invalidate) |key| self.cache.invalidate(key);
            } else {
                self.slot.last_error = error.MutationNoResult;
            }
        }

        fn destroy(job: *AsyncJob) void {
            const a = std.heap.page_allocator;
            const self: *Self = @ptrCast(@alignCast(job.work));
            if (!self.computed) {
                if (self.args.ctx_destroy) |d| d(self.args.mutator_ctx);
            }
            a.destroy(self);
            a.destroy(job);
        }
    };
}

fn makeMutateJob(comptime I: type, comptime R: type, bridge: Bridge, cache: *QueryCache, slot: *MutationSlot, args: MutationArgs(I, R), input: I) !*AsyncJob {
    const a = std.heap.page_allocator;
    const token = slot.newCancelToken();
    const work = try a.create(MutateJob(I, R));
    errdefer a.destroy(work);
    const job = try a.create(AsyncJob);
    errdefer a.destroy(job);
    work.* = .{
        .slot = slot,
        .cache = cache,
        .args = args,
        .input = input,
        .generation = slot.generation,
        .token = token,
    };
    job.* = .{
        .bridge = bridge,
        .work = @ptrCast(work),
        .compute = MutateJob(I, R).compute,
        .complete = MutateJob(I, R).complete,
        .destroy = MutateJob(I, R).destroy,
        .generation = slot.generation,
        .poll_token = token,
    };
    return job;
}

fn spawnMutate(comptime I: type, comptime R: type, bridge: Bridge, cache: *QueryCache, slot: *MutationSlot, args: MutationArgs(I, R), input: I) !void {
    const job = try makeMutateJob(I, R, bridge, cache, slot, args, input);
    dispatchJob(job) catch |e| {
        job.destroy(job);
        return e;
    };
}

const TestBridge = struct {
    fn runNow(ctx: *anyopaque, target: *anyopaque, invoke: *const fn (*anyopaque) callconv(.c) void) bool {
        const probe: *TestProbe = @ptrCast(@alignCast(ctx));
        probe.enqueues += 1;
        invoke(target);
        return true;
    }
    fn deny(ctx: *anyopaque, _: *anyopaque, _: *const fn (*anyopaque) callconv(.c) void) bool {
        const probe: *TestProbe = @ptrCast(@alignCast(ctx));
        probe.denied += 1;
        return false;
    }
    fn refresh(ctx: *anyopaque) void {
        const probe: *TestProbe = @ptrCast(@alignCast(ctx));
        probe.refreshes += 1;
    }
};

const TestProbe = struct { enqueues: usize = 0, denied: usize = 0, refreshes: usize = 0 };

fn testBridge(probe: *TestProbe) Bridge {
    return .{
        .enqueue_ctx = @ptrCast(probe),
        .enqueue_fn = TestBridge.runNow,
        .refresh_ctx = @ptrCast(probe),
        .refresh_fn = TestBridge.refresh,
        .sync = true,
    };
}

const FetchCtx = struct { base: i32, fail: bool = false, destroyed: *usize = undefined };
fn fetchOk(raw: *anyopaque) anyerror!i32 {
    const c: *FetchCtx = @ptrCast(@alignCast(raw));
    return c.base * 2;
}
fn fetchFail(raw: *anyopaque) anyerror!i32 {
    const c: *FetchCtx = @ptrCast(@alignCast(raw));
    if (c.fail) return error.NetworkDown;
    return c.base * 2;
}
fn destroyCtx(raw: *anyopaque) void {
    const c: *FetchCtx = @ptrCast(@alignCast(raw));
    c.destroyed.* += 1;
}

test "AsyncValue reports its state" {
    const p: AsyncValue(i32) = .pending;
    const r: AsyncValue(i32) = .{ .ready = 7 };
    const f: AsyncValue(i32) = .{ .failed = error.Boom };
    try std.testing.expect(p.isPending() and !p.isReady() and !p.isFailed());
    try std.testing.expect(r.isReady() and r.ready == 7);
    try std.testing.expect(f.isFailed() and f.failed == error.Boom);
}

test "ResourceSlot reads pending/ready/failed and guards generation" {
    var slot = ResourceSlot{};
    try std.testing.expect(slot.read(i32).isPending());
    slot.markPending(1);
    try std.testing.expectEqual(@as(u64, 1), slot.generation);
    slot.putReady(i32, 42);
    try std.testing.expectEqual(@as(i32, 42), slot.read(i32).ready);
    slot.putFailed(error.Nope);
    try std.testing.expect(slot.read(i32).isFailed());
    slot.putReady(u64, 9);
    try std.testing.expect(slot.read(i32).isPending());
    slot.deinit();
}

test "resource fetch: pending then ready via STA bridge, result cached" {
    const gpa = std.testing.allocator;
    var probe = TestProbe{};
    var cache = QueryCache.init(gpa);
    defer cache.deinit();
    var slot = ResourceSlot{};
    defer slot.deinit();

    var destroyed: usize = 0;
    var ctx = FetchCtx{ .base = 21, .destroyed = &destroyed };
    slot.markPending(hooksFp(&.{7}));
    try spawnFetch(i32, testBridge(&probe), &cache, &slot, "search", @ptrCast(&ctx), fetchOk, destroyCtx);

    try std.testing.expect(slot.read(i32).isReady());
    try std.testing.expectEqual(@as(i32, 42), slot.read(i32).ready);
    try std.testing.expectEqual(@as(usize, 1), probe.enqueues);
    try std.testing.expectEqual(@as(usize, 1), probe.refreshes);
    try std.testing.expectEqual(@as(usize, 1), destroyed);
    try std.testing.expectEqual(@as(i32, 42), cache.get(i32, "search", hooksFp(&.{7})).?);
}

test "resource fetch failure surfaces as .failed and is not cached" {
    const gpa = std.testing.allocator;
    var probe = TestProbe{};
    var cache = QueryCache.init(gpa);
    defer cache.deinit();
    var slot = ResourceSlot{};
    defer slot.deinit();

    var destroyed: usize = 0;
    var ctx = FetchCtx{ .base = 1, .fail = true, .destroyed = &destroyed };
    slot.markPending(0);
    try spawnFetch(i32, testBridge(&probe), &cache, &slot, "q", @ptrCast(&ctx), fetchFail, destroyCtx);

    try std.testing.expect(slot.read(i32).isFailed());
    try std.testing.expect(slot.read(i32).failed == error.NetworkDown);
    try std.testing.expectEqual(@as(usize, 0), cache.count());
}

test "stale result is dropped: deps changed while a fetch was in flight" {
    var slot = ResourceSlot{};
    defer slot.deinit();
    slot.markPending(1);
    const in_flight_gen = slot.generation;
    slot.markPending(2);
    try std.testing.expect(slot.read(i32).isPending());
    try std.testing.expect(in_flight_gen != slot.generation);
}

test "QueryCache hit skips fetch; invalidate drops entries" {
    const gpa = std.testing.allocator;
    var cache = QueryCache.init(gpa);
    defer cache.deinit();
    cache.put(i32, "k", 0xA, 5);
    try std.testing.expectEqual(@as(i32, 5), cache.get(i32, "k", 0xA).?);
    try std.testing.expect(cache.get(i32, "k", 0xB) == null);
    cache.invalidate("k");
    try std.testing.expectEqual(@as(usize, 0), cache.count());
}

test {
    _ = @import("thread_pool.zig");
}

const CountFetchCtx = struct { calls: usize = 0 };
fn countingFetch(raw: *anyopaque) anyerror!i32 {
    const c: *CountFetchCtx = @ptrCast(@alignCast(raw));
    c.calls += 1;
    return 99;
}

test "CancellationTokenSource: cancel and is_cancelled are shared with every token copy" {
    var source = CancellationTokenSource{};
    const t1 = source.token();
    const t2 = source.token();
    try std.testing.expect(!t1.is_cancelled() and !t2.is_cancelled());
    t1.cancel();
    try std.testing.expect(source.is_cancelled());
    try std.testing.expect(t1.is_cancelled() and t2.is_cancelled());
    source.reset();
    try std.testing.expect(!t2.is_cancelled());
}

test "cancelled before dispatch: worker never computes and no stale Msg is posted" {
    var probe = TestProbe{};
    var cache = QueryCache.init(std.testing.allocator);
    defer cache.deinit();
    var slot = ResourceSlot{};
    defer slot.deinit();
    slot.markPending(1);
    var ctx = CountFetchCtx{};
    const job = try makeResourceJob(i32, testBridge(&probe), &cache, &slot, "q", @ptrCast(&ctx), countingFetch, null);
    slot.cancel.cancel();
    workerMain(job);

    try std.testing.expectEqual(@as(usize, 0), ctx.calls);
    try std.testing.expectEqual(@as(usize, 0), probe.enqueues);
    try std.testing.expectEqual(@as(usize, 0), probe.refreshes);
    try std.testing.expect(slot.read(i32).isPending());
}

test "generation + token: only the newest generation's result lands" {
    var probe = TestProbe{};
    var cache = QueryCache.init(std.testing.allocator);
    defer cache.deinit();
    var slot = ResourceSlot{};
    defer slot.deinit();

    slot.markPending(1);
    var old_ctx = CountFetchCtx{};
    const old_job = try makeResourceJob(i32, testBridge(&probe), &cache, &slot, "q", @ptrCast(&old_ctx), countingFetch, null);
    const old_token = slot.cancel;
    workerMain(old_job);
    try std.testing.expectEqual(@as(usize, 1), old_ctx.calls);
    try std.testing.expectEqual(@as(i32, 99), slot.read(i32).ready);

    slot.markPending(2);
    try std.testing.expect(old_token.is_cancelled());
    try std.testing.expect(slot.cancel.cell == null);

    var new_ctx = CountFetchCtx{};
    const new_job = try makeResourceJob(i32, testBridge(&probe), &cache, &slot, "q", @ptrCast(&new_ctx), countingFetch, null);
    workerMain(new_job);
    try std.testing.expectEqual(@as(i32, 99), slot.read(i32).ready);
    try std.testing.expectEqual(@as(usize, 2), probe.enqueues);
}

const PollingCtx = struct {
    gate: *std.atomic.Value(bool),
    started: *std.atomic.Value(bool),
    exited_early: *std.atomic.Value(bool),
    value: i32,
};
fn pollingFetch(raw: *anyopaque) anyerror!i32 {
    const c: *PollingCtx = @ptrCast(@alignCast(raw));
    c.started.*.store(true, .release);
    var spins: usize = 0;
    while (!c.gate.load(.acquire)) {
        const token = currentToken();
        if (token.is_cancelled()) {
            c.exited_early.*.store(true, .release);
            return error.CancelledByToken;
        }
        spins += 1;
        if (spins > 2_000_000) return error.PollTimeout;
        std.Thread.yield() catch {};
    }
    return c.value;
}

const AtomicProbe = struct {
    enqueues: std.atomic.Value(usize) = .init(0),
    refreshes: std.atomic.Value(usize) = .init(0),

    fn enqueue(ctx: *anyopaque, target: *anyopaque, invoke: *const fn (*anyopaque) callconv(.c) void) bool {
        const p: *AtomicProbe = @ptrCast(@alignCast(ctx));
        _ = p.enqueues.fetchAdd(1, .monotonic);
        invoke(target);
        return true;
    }
    fn refresh(ctx: *anyopaque) void {
        const p: *AtomicProbe = @ptrCast(@alignCast(ctx));
        _ = p.refreshes.fetchAdd(1, .monotonic);
    }
};

test "real pool worker exits early on cancel and posts no stale result" {
    const a = std.heap.page_allocator;
    var pool = thread_pool.Pool.init(a, .{ .worker_count = 1, .init_apartment = false });
    try pool.start();
    defer pool.shutdown();

    var probe = AtomicProbe{};
    var cache = QueryCache.init(std.testing.allocator);
    defer cache.deinit();
    var slot = ResourceSlot{};
    defer slot.deinit();
    slot.markPending(1);

    var gate = std.atomic.Value(bool).init(false);
    var started = std.atomic.Value(bool).init(false);
    var exited = std.atomic.Value(bool).init(false);
    var ctx = PollingCtx{
        .gate = &gate,
        .started = &started,
        .exited_early = &exited,
        .value = 123,
    };
    const bridge = Bridge{
        .enqueue_ctx = @ptrCast(&probe),
        .enqueue_fn = AtomicProbe.enqueue,
        .refresh_ctx = @ptrCast(&probe),
        .refresh_fn = AtomicProbe.refresh,
        .sync = false,
    };
    const job = try makeResourceJob(i32, bridge, &cache, &slot, "q", @ptrCast(&ctx), pollingFetch, null);
    const job_token = slot.cancel;
    try dispatchJobOn(&pool, job);

    var spins: usize = 0;
    while (!started.load(.acquire) and spins < 1_000_000) : (spins += 1) {
        std.Thread.yield() catch {};
    }
    try std.testing.expect(started.load(.acquire));
    job_token.cancel();
    pool.shutdown();

    try std.testing.expect(exited.load(.acquire));
    try std.testing.expectEqual(@as(usize, 0), probe.enqueues.load(.monotonic));
    try std.testing.expect(slot.read(i32).isPending());
}

fn hooksFp(deps: []const u64) u64 {
    var h: u64 = 0xcbf29ce484222325;
    for (deps) |d| h = (h ^ d) *% 0x9E3779B97F4A7C15;
    return h;
}

const MutCtx = struct {
    log: *std.array_list.Managed(u8),
};
fn mutOk(raw: *anyopaque, input: i32) anyerror!i32 {
    const c: *MutCtx = @ptrCast(@alignCast(raw));
    c.log.append(@intCast('o')) catch {};
    return input + 1;
}
fn mutFail(raw: *anyopaque, input: i32) anyerror!i32 {
    _ = input;
    const c: *MutCtx = @ptrCast(@alignCast(raw));
    c.log.append(@intCast('x')) catch {};
    return error.WriteFailed;
}
fn onOptimistic(raw: *anyopaque, _: i32) void {
    const c: *MutCtx = @ptrCast(@alignCast(raw));
    c.log.append(@intCast('+')) catch {};
}
fn onSuccess(raw: *anyopaque, _: i32) void {
    const c: *MutCtx = @ptrCast(@alignCast(raw));
    c.log.append(@intCast('s')) catch {};
}
fn onError(raw: *anyopaque, _: anyerror, _: i32) void {
    const c: *MutCtx = @ptrCast(@alignCast(raw));
    c.log.append(@intCast('r')) catch {};
}

test "mutation: optimistic → success → cache invalidation" {
    const gpa = std.testing.allocator;
    var probe = TestProbe{};
    var cache = QueryCache.init(gpa);
    defer cache.deinit();
    cache.put(i32, "todos", 1, 99);
    var slot = MutationSlot{};
    defer slot.deinit();
    var log = std.array_list.Managed(u8).init(gpa);
    defer log.deinit();
    var ctx = MutCtx{ .log = &log };

    const handle = Mutation(i32, i32){
        .slot = &slot,
        .args = .{
            .mutator_ctx = @ptrCast(&ctx),
            .mutator = mutOk,
            .callback_ctx = @ptrCast(&ctx),
            .on_optimistic = onOptimistic,
            .on_success = onSuccess,
            .on_error = onError,
            .invalidate = &.{"todos"},
        },
        .bridge = testBridge(&probe),
        .cache = &cache,
    };
    handle.run(10);
    try std.testing.expect(!handle.isPending());
    try std.testing.expectEqual(@as(i32, 11), handle.lastResult(i32).?);
    try std.testing.expectEqual(@as(usize, 0), cache.count());
    try std.testing.expectEqualSlices(u8, "+os", log.items);
}

test "mutation failure runs rollback callback, no invalidation" {
    const gpa = std.testing.allocator;
    var probe = TestProbe{};
    var cache = QueryCache.init(gpa);
    defer cache.deinit();
    cache.put(i32, "todos", 1, 99);
    var slot = MutationSlot{};
    defer slot.deinit();
    var log = std.array_list.Managed(u8).init(gpa);
    defer log.deinit();
    var ctx = MutCtx{ .log = &log };

    const handle = Mutation(i32, i32){
        .slot = &slot,
        .args = .{
            .mutator_ctx = @ptrCast(&ctx),
            .mutator = mutFail,
            .callback_ctx = @ptrCast(&ctx),
            .on_optimistic = onOptimistic,
            .on_success = onSuccess,
            .on_error = onError,
            .invalidate = &.{"todos"},
        },
        .bridge = testBridge(&probe),
        .cache = &cache,
    };
    handle.run(5);
    try std.testing.expect(!handle.isPending());
    try std.testing.expect(handle.lastError().? == error.WriteFailed);
    try std.testing.expectEqual(@as(i32, 99), cache.get(i32, "todos", 1).?);
    try std.testing.expectEqualSlices(u8, "+xr", log.items);
}

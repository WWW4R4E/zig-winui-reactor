const std = @import("std");
const std_testing = std.testing;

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

pub fn Page(comptime T: type, comptime Cursor: type) type {
    return struct {
        items: []T,
        next_cursor: ?Cursor = null,
        total_count: ?usize = null,

        pub fn deinit(self: *Page(T, Cursor), allocator: std.mem.Allocator) void {
            if (self.items.len > 0) allocator.free(self.items);
            self.* = undefined;
        }
    };
}

pub fn makePage(
    allocator: std.mem.Allocator,
    comptime T: type,
    comptime Cursor: type,
    items: []const T,
    next_cursor: ?Cursor,
    total_count: ?usize,
) !Page(T, Cursor) {
    const owned = try allocator.alloc(T, items.len);
    errdefer allocator.free(owned);
    @memcpy(owned, items);
    return .{ .items = owned, .next_cursor = next_cursor, .total_count = total_count };
}

pub const LoadState = union(enum) {
    idle,
    loading,
    end_of_list,
    err: anyerror,

    pub fn isLoading(self: LoadState) bool {
        return switch (self) {
            .loading => true,
            else => false,
        };
    }
    pub fn isEnd(self: LoadState) bool {
        return switch (self) {
            .end_of_list => true,
            else => false,
        };
    }
};

pub const CancelToken = struct {
    cell: ?*std.atomic.Value(bool) = null,

    pub fn isCancelled(self: CancelToken) bool {
        return if (self.cell) |c| c.load(.acquire) else false;
    }
    pub fn cancel(self: CancelToken) void {
        if (self.cell) |c| c.store(true, .release);
    }
};

pub const CancelSource = struct {
    cell: std.atomic.Value(bool) = .init(false),

    pub fn token(self: *CancelSource) CancelToken {
        return .{ .cell = &self.cell };
    }
    pub fn cancel(self: *CancelSource) void {
        self.cell.store(true, .release);
    }
    pub fn isCancelled(self: *const CancelSource) bool {
        return self.cell.load(.acquire);
    }
    pub fn reset(self: *CancelSource) void {
        self.cell.store(false, .release);
    }
};

pub const Options = struct {
    page_size: usize = 50,
};

fn PageSlot(comptime T: type, comptime Cursor: type) type {
    const PageT = Page(T, Cursor);
    return struct {
        value: AsyncValue(PageT) = .pending,
        generation: u64 = 0,
        in_flight: bool = false,
        token: CancelToken = .{},
        cursor: ?Cursor = null,
    };
}

fn Engine(comptime T: type, comptime Cursor: type) type {
    const PageT = Page(T, Cursor);
    const SlotT = PageSlot(T, Cursor);
    const FetchFn = *const fn (*anyopaque, Cursor, u64, CancelToken) anyerror!PageT;

    return struct {
        const Self = @This();

        allocator: std.mem.Allocator,
        options: Options,
        first_cursor: Cursor,
        fetch: ?FetchFn,
        fetch_ctx: *anyopaque,
        ctx_destroy: ?*const fn (*anyopaque) void,

        pages: std.ArrayListUnmanaged(SlotT) = .empty,
        cancel_cells: std.ArrayListUnmanaged(*std.atomic.Value(bool)) = .empty,

        generation: u64 = 0,
        fp: u64 = 0,
        total_count: ?usize = null,
        end_reached: bool = false,
        last_error: ?anyerror = null,
        last_failed_page: ?usize = null,

        fn deinit(self: *Self) void {
            self.cancelAll();
            for (self.pages.items) |*p| {
                switch (p.value) {
                    .ready => |*page| page.deinit(self.allocator),
                    else => {},
                }
            }
            self.pages.deinit(self.allocator);
            for (self.cancel_cells.items) |cell| self.allocator.destroy(cell);
            self.cancel_cells.deinit(self.allocator);
            if (self.ctx_destroy) |d| d(self.fetch_ctx);
        }

        fn newToken(self: *Self) !CancelToken {
            const cell = try self.allocator.create(std.atomic.Value(bool));
            cell.* = .init(false);
            errdefer self.allocator.destroy(cell);
            try self.cancel_cells.append(self.allocator, cell);
            return .{ .cell = cell };
        }

        fn cancelAll(self: *Self) void {
            for (self.cancel_cells.items) |cell| cell.store(true, .release);
        }

        fn restart(self: *Self, fp: u64) void {
            self.generation +%= 1;
            self.fp = fp;
            self.cancelAll();
            for (self.pages.items) |*p| {
                switch (p.value) {
                    .ready => |*page| page.deinit(self.allocator),
                    else => {},
                }
            }
            self.pages.clearRetainingCapacity();
            self.total_count = null;
            self.end_reached = false;
            self.last_error = null;
            self.last_failed_page = null;
            var seed = SlotT{};
            seed.cursor = self.first_cursor;
            self.pages.append(self.allocator, seed) catch return;
        }

        fn cursorFor(self: *Self, pi: usize) ?Cursor {
            if (pi == 0) return self.first_cursor;
            if (pi > self.pages.items.len) return null;
            if (pi - 1 >= self.pages.items.len) return null;
            const prev = &self.pages.items[pi - 1];
            if (!prev.value.isReady()) return null;
            return prev.value.ready.next_cursor;
        }

        fn indexOfCursor(self: *const Self, cursor: Cursor) ?usize {
            for (self.pages.items, 0..) |p, i| {
                if (p.cursor) |c| {
                    if (std.meta.eql(c, cursor)) return i;
                }
            }
            return null;
        }

        fn loadPage(self: *Self, pi: usize) void {
            if (pi < self.pages.items.len) {
                const existing = &self.pages.items[pi];
                if (existing.in_flight or existing.value.isReady()) return;
            }
            const cursor = self.cursorFor(pi) orelse return;
            if (self.indexOfCursor(cursor)) |existing| {
                if (existing != pi) return;
            }
            if (pi == self.pages.items.len) {
                var slot = SlotT{};
                slot.cursor = cursor;
                self.pages.append(self.allocator, slot) catch return;
            } else if (pi > self.pages.items.len) {
                return;
            }
            const slot = &self.pages.items[pi];
            slot.value = .pending;
            slot.generation = self.generation;
            slot.cursor = cursor;
            slot.in_flight = true;
            const token = self.newToken() catch {
                slot.in_flight = false;
                return;
            };
            slot.token = token;

            if (self.fetch) |f| {
                const result = f(self.fetch_ctx, cursor, self.generation, token);
                self.fulfill(pi, self.generation, result);
            }
        }

        fn fulfill(self: *Self, pi: usize, gen: u64, result: anyerror!PageT) void {
            const stale = blk: {
                if (gen != self.generation) break :blk true;
                if (pi >= self.pages.items.len) break :blk true;
                const slot = &self.pages.items[pi];
                if (!slot.in_flight or slot.generation != gen) break :blk true;
                if (slot.token.isCancelled()) break :blk true;
                break :blk false;
            };
            if (stale) {
                if (result) |page| {
                    var p = page;
                    p.deinit(self.allocator);
                } else |_| {}
                return;
            }

            const slot = &self.pages.items[pi];
            slot.in_flight = false;
            slot.token = .{};
            if (result) |page| {
                slot.value = .{ .ready = page };
                if (page.total_count) |total| self.total_count = total;
                if (page.next_cursor == null) self.end_reached = true;
                self.last_error = null;
                if (self.last_failed_page != null and self.last_failed_page.? == pi) {
                    self.last_failed_page = null;
                }
            } else |err| {
                slot.value = .{ .failed = err };
                self.last_error = err;
                self.last_failed_page = pi;
            }
        }

        fn nextFrontier(self: *Self) usize {
            var pi: usize = 0;
            while (pi < self.pages.items.len) : (pi += 1) {
                const p = &self.pages.items[pi];
                if (!p.value.isReady()) return pi;
                if (p.value.ready.next_cursor == null) return pi;
            }
            return self.pages.items.len;
        }

        fn loadState(self: *const Self) LoadState {
            for (self.pages.items) |p| {
                if (p.in_flight) return .loading;
            }
            if (self.last_failed_page) |pi| {
                if (pi < self.pages.items.len and self.pages.items[pi].value.isFailed()) {
                    return .{ .err = self.last_error orelse error.PageFailed };
                }
            }
            if (self.end_reached) return .end_of_list;
            return .idle;
        }

        fn hasMore(self: *const Self) bool {
            if (self.end_reached) return false;
            if (self.total_count) |total| {
                var count: usize = 0;
                for (self.pages.items) |p| {
                    if (p.value.isReady()) count += p.value.ready.items.len;
                }
                return count < total;
            }
            return true;
        }
    };
}

pub fn InfiniteResource(comptime T: type, comptime Cursor: type) type {
    const PageT = Page(T, Cursor);
    const EngineT = Engine(T, Cursor);
    const FetchFn = *const fn (*anyopaque, Cursor, u64, CancelToken) anyerror!PageT;

    return struct {
        const Self = @This();

        engine: *EngineT,

        pub fn init(
            allocator: std.mem.Allocator,
            options: Options,
            first_cursor: Cursor,
            fetch: ?FetchFn,
            fetch_ctx: *anyopaque,
        ) !Self {
            const engine = try allocator.create(EngineT);
            errdefer allocator.destroy(engine);
            engine.* = .{
                .allocator = allocator,
                .options = .{ .page_size = if (options.page_size == 0) 1 else options.page_size },
                .first_cursor = first_cursor,
                .fetch = fetch,
                .fetch_ctx = fetch_ctx,
                .ctx_destroy = null,
            };
            var seed = PageSlot(T, Cursor){};
            seed.cursor = first_cursor;
            engine.pages.append(allocator, seed) catch {};
            return .{ .engine = engine };
        }

        pub fn deinit(self: Self) void {
            self.engine.deinit();
            self.engine.allocator.destroy(self.engine);
        }

        pub fn setContextOwner(self: Self, ctx_destroy: ?*const fn (*anyopaque) void) void {
            self.engine.ctx_destroy = ctx_destroy;
        }

        pub fn TotalCount(self: Self) ?usize {
            return self.engine.total_count;
        }

        pub fn HasMore(self: Self) bool {
            return self.engine.hasMore();
        }

        pub fn loadState(self: Self) LoadState {
            return self.engine.loadState();
        }

        pub fn generation(self: Self) u64 {
            return self.engine.generation;
        }

        pub fn isCurrent(self: Self, gen: u64) bool {
            return gen == self.engine.generation;
        }

        pub fn pageCount(self: Self) usize {
            return self.engine.pages.items.len;
        }

        pub fn pageIndexForCursor(self: Self, cursor: Cursor) ?usize {
            return self.engine.indexOfCursor(cursor);
        }

        pub fn pageState(self: Self, pi: usize) AsyncValue(PageT) {
            if (pi >= self.engine.pages.items.len) return .pending;
            const src = self.engine.pages.items[pi].value;
            return switch (src) {
                .pending => .pending,
                .failed => |e| .{ .failed = e },
                .ready => |p| .{ .ready = .{
                    .items = p.items,
                    .next_cursor = p.next_cursor,
                    .total_count = p.total_count,
                } },
            };
        }

        pub fn ItemAt(self: Self, index: usize) ?T {
            const ps = self.engine.options.page_size;
            const pi = index / ps;
            const offset = index % ps;
            if (pi < self.engine.pages.items.len) {
                const p = &self.engine.pages.items[pi];
                switch (p.value) {
                    .ready => |page| {
                        if (offset < page.items.len) return page.items[offset];
                        return null;
                    },
                    .failed => return null,
                    .pending => {
                        self.engine.loadPage(pi);
                        return null;
                    },
                }
            }
            self.engine.loadPage(pi);
            return null;
        }

        pub fn EnsureRange(self: Self, first: usize, last: usize) void {
            if (last < first) return;
            const ps = self.engine.options.page_size;
            var pi = first / ps;
            const last_page = last / ps;
            while (pi <= last_page) : (pi += 1) {
                self.engine.loadPage(pi);
            }
        }

        pub fn FetchNext(self: Self) void {
            const pi = self.engine.nextFrontier();
            if (pi < self.engine.pages.items.len) {
                const p = &self.engine.pages.items[pi];
                if (p.value.isFailed()) {
                    self.RetryPage(pi);
                } else {
                    self.engine.loadPage(pi);
                }
            } else {
                self.engine.loadPage(pi);
            }
        }

        pub fn Retry(self: Self) void {
            if (self.engine.last_failed_page) |pi| self.RetryPage(pi);
        }

        fn RetryPage(self: Self, pi: usize) void {
            if (pi >= self.engine.pages.items.len) return;
            const p = &self.engine.pages.items[pi];
            if (!p.value.isFailed()) return;
            p.value = .pending;
            p.in_flight = false;
            p.token = .{};
            self.engine.loadPage(pi);
        }

        pub fn Refresh(self: Self) void {
            self.engine.restart(self.engine.fp);
            self.engine.loadPage(0);
        }

        pub fn setFingerprint(self: Self, fp: u64) void {
            if (fp == self.engine.fp) return;
            self.engine.restart(fp);
        }

        pub fn fulfill(self: Self, pi: usize, gen: u64, result: anyerror!PageT) void {
            self.engine.fulfill(pi, gen, result);
        }
    };
}

pub const DataRequest = struct {
    cursor: usize = 0,
    page_size: usize = 0,
};

pub fn DataPage(comptime T: type) type {
    return struct {
        items: []const T,
        total_count: ?usize = null,
        next_page: ?usize = null,
    };
}

pub fn DataSource(comptime T: type) type {
    return struct {
        ctx: *anyopaque,
        load: *const fn (*anyopaque, usize, usize) anyerror!DataPage(T),
    };
}

fn DsCtx(comptime T: type) type {
    return struct {
        allocator: std.mem.Allocator,
        source: DataSource(T),
        request: DataRequest,
        page_size: usize,
    };
}

fn dsFetch(comptime T: type) *const fn (*anyopaque, usize, u64, CancelToken) anyerror!Page(T, usize) {
    return struct {
        fn f(raw: *anyopaque, pi: usize, _: u64, _: CancelToken) anyerror!Page(T, usize) {
            const c: *DsCtx(T) = @ptrCast(@alignCast(raw));
            const dp = try c.source.load(c.source.ctx, pi, c.page_size);
            const owned = try c.allocator.alloc(T, dp.items.len);
            errdefer c.allocator.free(owned);
            @memcpy(owned, dp.items);

            var next = dp.next_page;
            if (next == null) {
                if (dp.total_count) |total| {
                    const start = pi * c.page_size;
                    if (start + dp.items.len < total) next = pi + 1;
                } else if (dp.items.len == c.page_size) {
                    next = pi + 1;
                }
            }
            return .{ .items = owned, .next_cursor = next, .total_count = dp.total_count };
        }
    }.f;
}

fn destroyDsCtx(comptime T: type) *const fn (*anyopaque) void {
    return struct {
        fn f(raw: *anyopaque) void {
            const c: *DsCtx(T) = @ptrCast(@alignCast(raw));
            c.allocator.destroy(c);
        }
    }.f;
}

pub fn useDataSource(
    comptime T: type,
    allocator: std.mem.Allocator,
    source: DataSource(T),
    request: DataRequest,
) !InfiniteResource(T, usize) {
    const ps = if (request.page_size == 0) @as(usize, 50) else request.page_size;
    const ctx = try allocator.create(DsCtx(T));
    errdefer allocator.destroy(ctx);
    ctx.* = .{
        .allocator = allocator,
        .source = source,
        .request = request,
        .page_size = ps,
    };
    var resource = try InfiniteResource(T, usize).init(
        allocator,
        .{ .page_size = ps },
        request.cursor,
        dsFetch(T),
        @ptrCast(ctx),
    );
    errdefer resource.deinit();
    resource.setContextOwner(destroyDsCtx(T));
    return resource;
}

test "AsyncValue and LoadState report their state" {
    const p: AsyncValue(i32) = .pending;
    const r: AsyncValue(i32) = .{ .ready = 7 };
    const f: AsyncValue(i32) = .{ .failed = error.Boom };
    try std_testing.expect(p.isPending() and !p.isReady() and !p.isFailed());
    try std_testing.expect(r.isReady() and r.ready == 7);
    try std_testing.expect(f.isFailed() and f.failed == error.Boom);
    const ls_loading: LoadState = .loading;
    const ls_end: LoadState = .end_of_list;
    const ls_err: LoadState = .{ .err = error.X };
    try std_testing.expect(ls_loading.isLoading());
    try std_testing.expect(ls_end.isEnd());
    try std_testing.expect(!ls_err.isLoading());
}

test "paged load + ItemAt null hole (manual mode)" {
    const gpa = std_testing.allocator;
    var r = try InfiniteResource(i32, usize).init(gpa, .{ .page_size = 2 }, 0, null, @ptrFromInt(0x1));
    defer r.deinit();

    try std_testing.expect(r.ItemAt(0) == null);
    try std_testing.expectEqual(@as(u64, 0), r.generation());
    const g = r.generation();

    const p0 = try makePage(gpa, i32, usize, &.{ 10, 11 }, 1, 6);
    r.fulfill(0, g, p0);
    try std_testing.expectEqual(@as(i32, 10), r.ItemAt(0).?);
    try std_testing.expectEqual(@as(i32, 11), r.ItemAt(1).?);
    try std_testing.expectEqual(@as(?usize, 6), r.TotalCount());
    try std_testing.expectEqual(@as(?usize, 0), r.pageIndexForCursor(0));

    try std_testing.expect(r.ItemAt(2) == null);
    try std_testing.expect(r.ItemAt(4) == null);
    try std_testing.expectEqual(@as(usize, 2), r.pageCount());

    const p1 = try makePage(gpa, i32, usize, &.{ 12, 13 }, 2, 6);
    r.fulfill(1, g, p1);
    try std_testing.expectEqual(@as(i32, 12), r.ItemAt(2).?);
    try std_testing.expect(r.ItemAt(4) == null);
    try std_testing.expectEqual(@as(usize, 3), r.pageCount());
    const p2 = try makePage(gpa, i32, usize, &.{ 14, 15 }, null, 6);
    r.fulfill(2, g, p2);
    try std_testing.expectEqual(@as(i32, 15), r.ItemAt(5).?);
    try std_testing.expect(!r.HasMore());
    try std_testing.expect(r.loadState().isEnd());
    try std_testing.expect(r.ItemAt(6) == null);
}

const SyncCtx = struct {
    page_size: usize,
    total: usize,
    fail_pages: []const usize = &.{},
    calls: usize = 0,
};

fn syncFetch(raw: *anyopaque, pi: usize, _: u64, _: CancelToken) anyerror!Page(i32, usize) {
    const c: *SyncCtx = @ptrCast(@alignCast(raw));
    c.calls += 1;
    for (c.fail_pages) |fp| {
        if (fp == pi) return error.NetworkDown;
    }
    const start = pi * c.page_size;
    const end = @min(start + c.page_size, c.total);
    const a = std.heap.page_allocator;
    const items = try a.alloc(i32, end - start);
    for (items, start..) |*slot, idx| slot.* = @intCast(idx);
    const next: ?usize = if (end < c.total) pi + 1 else null;
    return .{ .items = items, .next_cursor = next, .total_count = c.total };
}

test "EnsureRange batch-loads every covering page" {
    var ctx = SyncCtx{ .page_size = 2, .total = 6 };
    var r = try InfiniteResource(i32, usize).init(
        std_heap(),
        .{ .page_size = 2 },
        0,
        syncFetch,
        @ptrCast(&ctx),
    );
    defer r.deinit();

    r.EnsureRange(0, 5);
    try std_testing.expectEqual(@as(usize, 3), r.pageCount());
    try std_testing.expectEqual(@as(i32, 5), r.ItemAt(5).?);
    try std_testing.expect(r.pageState(1).isReady());
    try std_testing.expectEqual(@as(usize, 3), ctx.calls);
    try std_testing.expect(!r.HasMore());
}

test "FetchNext walks pages and stops at end of list" {
    var ctx = SyncCtx{ .page_size = 2, .total = 4 };
    var r = try InfiniteResource(i32, usize).init(
        std_heap(),
        .{ .page_size = 2 },
        0,
        syncFetch,
        @ptrCast(&ctx),
    );
    defer r.deinit();

    try std_testing.expectEqual(@as(usize, 1), r.pageCount());
    r.FetchNext();
    try std_testing.expectEqual(@as(usize, 1), r.pageCount());
    try std_testing.expectEqual(@as(i32, 0), r.ItemAt(0).?);
    r.FetchNext();
    try std_testing.expectEqual(@as(usize, 2), r.pageCount());
    try std_testing.expectEqual(@as(i32, 3), r.ItemAt(3).?);
    r.FetchNext();
    try std_testing.expectEqual(@as(usize, 2), r.pageCount());
    try std_testing.expect(r.loadState().isEnd());
}

test "Retry re-fetches the failed page; failures are never cached" {
    var ctx = SyncCtx{ .page_size = 2, .total = 4, .fail_pages = &.{} };
    var r = try InfiniteResource(i32, usize).init(
        std_heap(),
        .{ .page_size = 2 },
        0,
        syncFetch,
        @ptrCast(&ctx),
    );
    defer r.deinit();

    ctx.fail_pages = &.{0};
    r.FetchNext();
    try std_testing.expect(r.ItemAt(0) == null);
    switch (r.loadState()) {
        .err => |e| try std_testing.expect(e == error.NetworkDown),
        else => return error.ExpectedErrorState,
    }
    try std_testing.expectEqual(@as(usize, 1), ctx.calls);

    ctx.fail_pages = &.{};
    r.Retry();
    try std_testing.expectEqual(@as(i32, 0), r.ItemAt(0).?);
    try std_testing.expectEqual(@as(usize, 2), ctx.calls);
    try std_testing.expect(!r.pageState(0).isFailed());
}

test "generation bump on deps change drops a stale page result" {
    const gpa = std_testing.allocator;
    var r = try InfiniteResource(i32, usize).init(gpa, .{ .page_size = 2 }, 0, null, @ptrFromInt(0x1));
    defer r.deinit();

    try std_testing.expect(r.ItemAt(0) == null);
    const old_gen = r.generation();

    r.setFingerprint(42);
    try std_testing.expectEqual(@as(u64, 1), r.generation());
    try std_testing.expect(!r.isCurrent(old_gen));
    try std_testing.expect(r.ItemAt(0) == null);
    const stale = try makePage(gpa, i32, usize, &.{ 99, 99 }, 1, 2);
    r.fulfill(0, old_gen, stale);
    try std_testing.expect(r.pageState(0).isPending());

    const fresh = try makePage(gpa, i32, usize, &.{ 7, 8 }, null, 2);
    r.fulfill(0, r.generation(), fresh);
    try std_testing.expectEqual(@as(i32, 7), r.ItemAt(0).?);
    try std_testing.expect(r.loadState().isEnd());
}

const DsCtxTest = struct {
    total: usize,
    calls: usize = 0,
};

fn dsLoad(raw: *anyopaque, pi: usize, page_size: usize) anyerror!DataPage(i32) {
    const c: *DsCtxTest = @ptrCast(@alignCast(raw));
    c.calls += 1;
    const start = pi * page_size;
    const end = @min(start + page_size, c.total);
    const a = std.heap.page_allocator;
    const items = try a.alloc(i32, end - start);
    for (items, start..) |*slot, idx| slot.* = @intCast(idx * 10);
    return .{ .items = items, .total_count = c.total };
}

test "UseDataSource adapter shares the infinite pull model" {
    var src_ctx = DsCtxTest{ .total = 4 };
    const source = DataSource(i32){ .ctx = @ptrCast(&src_ctx), .load = dsLoad };
    var r = try useDataSource(i32, std_heap(), source, .{ .page_size = 2 });
    defer r.deinit();

    try std_testing.expect(r.ItemAt(0) == null);
    r.EnsureRange(0, 3);
    try std_testing.expectEqual(@as(i32, 0), r.ItemAt(0).?);
    try std_testing.expectEqual(@as(i32, 30), r.ItemAt(3).?);
    try std_testing.expectEqual(@as(usize, 2), src_ctx.calls);
    try std_testing.expect(!r.HasMore());
    try std_testing.expect(r.loadState().isEnd());
}

test "NEGATIVE: a wrong generation or unknown page never lands a result" {
    const gpa = std_testing.allocator;
    var r = try InfiniteResource(i32, usize).init(gpa, .{ .page_size = 2 }, 0, null, @ptrFromInt(0x1));
    defer r.deinit();

    const bogus = try makePage(gpa, i32, usize, &.{ -1, -1 }, null, 2);
    r.fulfill(3, r.generation(), bogus);
    try std_testing.expect(r.pageState(3).isPending());
    try std_testing.expectEqual(@as(usize, 1), r.pageCount());

    var ctx = SyncCtx{ .page_size = 2, .total = 2, .fail_pages = &.{0} };
    var f = try InfiniteResource(i32, usize).init(
        std_heap(),
        .{ .page_size = 2 },
        0,
        syncFetch,
        @ptrCast(&ctx),
    );
    defer f.deinit();
    f.FetchNext();
    try std_testing.expect(f.ItemAt(0) == null);
    switch (f.loadState()) {
        .err => |e| try std_testing.expect(e == error.NetworkDown),
        else => return error.ExpectedFailureState,
    }
    f.Retry();
    try std_testing.expect(f.pageState(0).isFailed());
    try std_testing.expectEqual(@as(usize, 2), ctx.calls);
}

fn std_heap() std.mem.Allocator {
    return std.heap.page_allocator;
}

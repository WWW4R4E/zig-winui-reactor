const std = @import("std");
const w = std.os.windows;

pub const Task = struct {
    ctx: *anyopaque,
    run: *const fn (*anyopaque) void,
    cancel: ?*const fn (*anyopaque) void = null,
};

pub const Config = struct {
    worker_count: usize = 0,
    queue_capacity: usize = 1024,
    init_apartment: bool = true,
};

const Mutex = struct {
    state: std.atomic.Value(u32) = .init(0),
    fn lock(self: *Mutex) void {
        while (self.state.cmpxchgStrong(0, 1, .acquire, .monotonic) != null) {
            var expected: u32 = 1;
            _ = w.ntdll.RtlWaitOnAddress(&self.state.raw, &expected, @sizeOf(u32), null);
        }
    }

    fn unlock(self: *Mutex) void {
        self.state.store(0, .release);
        _ = w.ntdll.RtlWakeAddressSingle(&self.state.raw);
    }
};

pub fn defaultWorkerCount() usize {
    const n = std.Thread.getCpuCount() catch 1;
    return @max(1, @min(n, 16));
}

pub const Pool = struct {
    allocator: std.mem.Allocator,
    cfg: Config,
    worker_count: usize,
    mutex: Mutex = .{},
    gate: std.atomic.Value(u32) = .init(0),
    tasks: std.array_list.Managed(Task),
    workers: []std.Thread = &.{},
    started: usize = 0,
    stopping: bool = false,

    pub fn init(allocator: std.mem.Allocator, cfg: Config) Pool {
        const resolved = if (cfg.worker_count == 0) defaultWorkerCount() else @max(1, cfg.worker_count);
        return .{ .allocator = allocator, .cfg = cfg, .worker_count = resolved, .tasks = std.array_list.Managed(Task).init(allocator) };
    }

    pub fn start(self: *Pool) !void {
        if (self.workers.len != 0) return;
        self.workers = try self.allocator.alloc(std.Thread, self.worker_count);
        errdefer {
            self.stopping = true;
            self.signalAll();
            for (self.workers[0..self.started]) |t| t.join();
            self.allocator.free(self.workers);
            self.workers = &.{};
        }
        while (self.started < self.worker_count) : (self.started += 1) {
            self.workers[self.started] = try std.Thread.spawn(.{}, workerEntry, .{self});
        }
    }

    pub const SubmitError = error{ QueueFull, ShuttingDown } || std.mem.Allocator.Error;

    pub fn submit(self: *Pool, task: Task) SubmitError!void {
        self.mutex.lock();
        defer self.mutex.unlock();
        if (self.stopping) return error.ShuttingDown;
        if (self.tasks.items.len >= self.cfg.queue_capacity) return error.QueueFull;
        try self.tasks.append(task);
        self.signalOne();
    }

    pub fn queued(self: *const Pool) usize {
        return self.tasks.items.len;
    }

    pub fn shutdown(self: *Pool) void {
        self.mutex.lock();
        if (self.stopping) {
            self.mutex.unlock();
            return;
        }
        self.stopping = true;
        var doomed = std.array_list.Managed(Task).init(self.allocator);
        doomed.appendSlice(self.tasks.items) catch {};
        self.tasks.clearRetainingCapacity();
        self.mutex.unlock();

        for (doomed.items) |t| {
            if (t.cancel) |c| c(t.ctx);
        }
        doomed.deinit();
        self.signalAll();
        for (self.workers[0..self.started]) |t| t.join();
        if (self.workers.len != 0) self.allocator.free(self.workers);
        self.workers = &.{};
        self.started = 0;
        self.tasks.deinit();
    }

    fn signalOne(self: *Pool) void {
        _ = self.gate.fetchAdd(1, .release);
        _ = w.ntdll.RtlWakeAddressSingle(&self.gate.raw);
    }

    fn signalAll(self: *Pool) void {
        _ = self.gate.fetchAdd(1, .release);
        _ = w.ntdll.RtlWakeAddressAll(&self.gate.raw);
    }

    fn waitGate(self: *Pool, observed: u32) void {
        var expected = observed;
        _ = w.ntdll.RtlWaitOnAddress(&self.gate.raw, &expected, @sizeOf(u32), null);
    }

    fn workerEntry(raw: *anyopaque) void {
        const self: *Pool = @ptrCast(@alignCast(raw));
        self.workerLoop();
    }

    fn workerLoop(self: *Pool) void {
        const apartment = self.cfg.init_apartment;
        if (apartment) _ = @import("zig_winrt").activation.initApartmentForWorker();
        defer if (apartment) @import("zig_winrt").activation.uninitializeApartmentForWorker();

        while (true) {
            self.mutex.lock();
            while (self.tasks.items.len == 0 and !self.stopping) {
                const observed = self.gate.load(.acquire);
                self.mutex.unlock();
                self.waitGate(observed);
                self.mutex.lock();
            }
            if (self.stopping) {
                self.mutex.unlock();
                return;
            }
            const task = self.tasks.orderedRemove(0);
            self.mutex.unlock();

            task.run(task.ctx);
        }
    }
};

var global_ptr: std.atomic.Value(?*Pool) = .init(null);

pub fn globalPool() ?*Pool {
    if (global_ptr.load(.acquire)) |p| return p;
    const a = std.heap.page_allocator;
    const candidate = a.create(Pool) catch return global_ptr.load(.acquire);
    candidate.* = Pool.init(a, .{});
    if (global_ptr.cmpxchgStrong(null, candidate, .acq_rel, .acquire)) |existing| {
        a.destroy(candidate);
        return existing;
    }
    candidate.start() catch {
        return candidate;
    };
    return candidate;
}

pub fn shutdownGlobal() void {
    if (global_ptr.swap(null, .acq_rel)) |p| {
        p.shutdown();
        std.heap.page_allocator.destroy(p);
    }
}

test {
    _ = @import("thread_pool.zig");
}

const Counter = struct {
    runs: std.atomic.Value(usize) = .init(0),
    cancels: std.atomic.Value(usize) = .init(0),
    ids: std.atomic.Value(u64) = .init(0),
};

fn countRun(raw: *anyopaque) void {
    const c: *Counter = @ptrCast(@alignCast(raw));
    _ = c.runs.fetchAdd(1, .monotonic);
    _ = c.ids.store(@intCast(std.Thread.getCurrentId()), .monotonic);
}
fn countCancel(raw: *anyopaque) void {
    const c: *Counter = @ptrCast(@alignCast(raw));
    _ = c.cancels.fetchAdd(1, .monotonic);
}

test "thread pool: a fixed set of workers drains the queue" {
    var p = Pool.init(std.testing.allocator, .{ .worker_count = 2, .init_apartment = false });
    defer p.shutdown();
    try p.start();

    var c = Counter{};
    for (0..16) |_| {
        try p.submit(.{ .ctx = &c, .run = countRun });
    }
    var spins: usize = 0;
    while (c.runs.load(.monotonic) < 16 and spins < 1_000_000) : (spins += 1) {
        std.Thread.yield() catch {};
    }
    try std.testing.expectEqual(@as(usize, 16), c.runs.load(.monotonic));
}

test "thread pool: bounded queue rejects with QueueFull and cancels on shutdown" {
    var p = Pool.init(std.testing.allocator, .{ .worker_count = 1, .queue_capacity = 2, .init_apartment = false });
    var c1 = Counter{};
    var c2 = Counter{};
    try p.start();
    try p.submit(.{ .ctx = &c1, .run = countRun, .cancel = countCancel });
    try p.submit(.{ .ctx = &c2, .run = countRun, .cancel = countCancel });
    var extra = Counter{};
    try std.testing.expectError(error.QueueFull, p.submit(.{ .ctx = &extra, .run = countRun }));
    p.shutdown();
    try std.testing.expectEqual(@as(usize, 1), c1.cancels.load(.monotonic));
    try std.testing.expectEqual(@as(usize, 1), c2.cancels.load(.monotonic));
    try std.testing.expectEqual(@as(usize, 0), extra.runs.load(.monotonic));
}

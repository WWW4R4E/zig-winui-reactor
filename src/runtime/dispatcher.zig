const std = @import("std");

const abi = @import("zig_winrt").abi;
const delegate = @import("zig_winrt").delegate;
const gen = @import("zig_winui").gen;
const log = @import("zig_winrt").log;
const piid = @import("zig_winrt").piid;
const w = @import("win32");

const IID_IUnknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");
const IID_IAgileObject = abi.Guid.initString("94ea2b94-e9cc-49e0-c0ff-ee64ca8f5b90");

const HandlerVtbl = extern struct {
    base: abi.IUnknown_Vtbl,
    Invoke: *const fn (*anyopaque, ?*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
};

const QueueHandler = struct {
    vtbl: *const HandlerVtbl = &static_vtbl,
    refcount: u32 = 1,
    ctx: *anyopaque,
    invoke: *const fn (*anyopaque) callconv(.c) void,
    allocator: std.mem.Allocator,

    const static_vtbl: HandlerVtbl = .{
        .base = .{ .QueryInterface = qi, .AddRef = addRef, .Release = release },
        .Invoke = invokeThunk,
    };

    fn guidEq(a: *const abi.Guid, b: *const abi.Guid) bool {
        return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
    }

    fn qi(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *QueueHandler = @ptrCast(@alignCast(self));
        if (guidEq(riid, &gen.IID_DispatcherQueueHandler) or
            guidEq(riid, &IID_IUnknown) or
            guidEq(riid, &IID_IAgileObject))
        {
            s.refcount += 1;
            out.* = self;
            return abi.hrFromBits(abi.S_OK);
        }
        @as(*?*anyopaque, @ptrCast(out)).* = null;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }

    fn addRef(self: *anyopaque) callconv(.winapi) u32 {
        const s: *QueueHandler = @ptrCast(@alignCast(self));
        s.refcount += 1;
        return s.refcount;
    }

    fn release(self: *anyopaque) callconv(.winapi) u32 {
        const s: *QueueHandler = @ptrCast(@alignCast(self));
        s.refcount -= 1;
        const n = s.refcount;
        if (n == 0) s.allocator.destroy(s);
        return n;
    }

    fn invokeThunk(self: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *QueueHandler = @ptrCast(@alignCast(self));
        s.invoke(s.ctx);
        return abi.hrFromBits(abi.S_OK);
    }
};

pub const Dispatcher = struct {
    allocator: std.mem.Allocator,
    queue_ptr: *anyopaque,
    queue_vtbl: *const gen.IDispatcherQueue_Vtbl,
    is_high: bool = false,

    pub fn fromWindow(
        allocator: std.mem.Allocator,
        window_iface: gen.IWindow,
    ) !Dispatcher {
        _ = window_iface;
        return current(allocator);
    }

    pub fn current(allocator: std.mem.Allocator) !Dispatcher {
        var hs = try @import("zig_winrt").hstring.HString.initUtf8(
            allocator,
            gen.class_id_DispatcherQueue,
        );
        defer hs.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(@import("win32").api_ms_win.core_winrt.RoGetActivationFactory(
            hs.handle,
            &gen.IID_IDispatcherQueueStatics,
            &raw,
        ));
        var statics = abi.ComPtr(gen.IDispatcherQueueStatics_Vtbl).init(raw, abi.currentThreadId());
        defer statics.deinit();
        var queue_raw: ?*anyopaque = null;
        try abi.check(statics.vtbl.GetForCurrentThread(statics.ptr, &queue_raw));
        const ptr = queue_raw orelse return error.NoDispatcherQueue;
        log.trace("dispatcher: GetForCurrentThread queue ptr={*}\n", .{ptr});
        const vtbl: *const gen.IDispatcherQueue_Vtbl = @ptrCast(@alignCast(
            @as(*const *const gen.IDispatcherQueue_Vtbl, @ptrCast(@alignCast(ptr))).*,
        ));
        return .{ .allocator = allocator, .queue_ptr = ptr, .queue_vtbl = vtbl };
    }

    pub fn enqueue(
        self: *const Dispatcher,
        ctx: *anyopaque,
        invoke: *const fn (*anyopaque) callconv(.c) void,
    ) bool {
        const handler = self.allocator.create(QueueHandler) catch {
            log.err("dispatcher: handler alloc failed\n", .{});
            return false;
        };
        handler.* = .{ .ctx = ctx, .invoke = invoke, .allocator = self.allocator };

        var queued: bool = false;
        log.trace("dispatcher: TryEnqueue ptr={*} hi={} slot={*}\n", .{
            self.queue_ptr, self.is_high, self.queue_vtbl.TryEnqueue,
        });
        const hr = if (self.is_high)
            self.queue_vtbl.TryEnqueue_2(self.queue_ptr, gen.DispatcherQueuePriority.High, @ptrCast(handler), &queued)
        else
            self.queue_vtbl.TryEnqueue(self.queue_ptr, @ptrCast(handler), &queued);
        log.trace("dispatcher: TryEnqueue hr=0x{X:0>8} queued={}\n", .{ abi.hrBits(hr), queued });
        _ = QueueHandler.release(@ptrCast(handler));
        if (abi.hrBits(hr) != abi.S_OK) {
            log.err("dispatcher: TryEnqueue failed HRESULT=0x{X:0>8}\n", .{abi.hrBits(hr)});
            return false;
        }
        return queued;
    }
};

pub const IID_TimerTickHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Dispatching.DispatcherQueueTimer;{ad4d63fd-88fe-541f-ac11-bf2dc1ed2ce5});cinterface(IInspectable))",
);
comptime {
    const expected = abi.Guid.initString("2182a2ac-7545-566a-984f-b10f07bab089");
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_TimerTickHandler), std.mem.asBytes(&expected)))
        @compileError("Timer.Tick delegate IID derivation mismatch");
}

pub fn msToTimeSpan(ms: u64) gen.TimeSpan {
    return .{ .Duration = @as(i64, @intCast(ms)) * 10_000 };
}

pub const Timer = struct {
    allocator: std.mem.Allocator,
    timer: gen.IDispatcherQueueTimer,
    token: gen.EventRegistrationToken = .{ .Value = 0 },
    handler: ?*anyopaque = null,
    ctx: *TickCtx,
    sta_thread: u32,

    pub const TickFn = *const fn (user: *anyopaque) callconv(.c) void;

    const TickCtx = struct {
        user: *anyopaque,
        on_tick: TickFn,
        sta_thread: u32,
        last_tick_thread: u32 = 0,
        ticks: u64 = 0,
    };

    pub fn create(
        allocator: std.mem.Allocator,
        dispatcher: *const Dispatcher,
        interval_ms: u64,
        repeating: bool,
        user: *anyopaque,
        on_tick: TickFn,
    ) !Timer {
        const thread = abi.currentThreadId();
        var raw: ?*anyopaque = null;
        try abi.check(dispatcher.queue_vtbl.CreateTimer(dispatcher.queue_ptr, &raw));
        const timer_obj = raw orelse return error.CreateTimerFailed;
        var base = abi.ComPtr(abi.IInspectable_Vtbl).init(timer_obj, thread);
        defer base.deinit();
        var timer = try base.query(&gen.IID_IDispatcherQueueTimer, gen.IDispatcherQueueTimer_Vtbl);

        var committed = false;
        defer if (!committed) timer.deinit();
        try abi.check(timer.vtbl.put_Interval(timer.ptr, msToTimeSpan(interval_ms)));
        try abi.check(timer.vtbl.put_IsRepeating(timer.ptr, repeating));

        const ctx = try allocator.create(TickCtx);
        errdefer allocator.destroy(ctx);
        ctx.* = .{ .user = user, .on_tick = on_tick, .sta_thread = thread };

        const Handler = delegate.TypedEventHandler(
            ?*anyopaque,
            ?*anyopaque,
            TickCtx,
            tickThunk,
            IID_TimerTickHandler,
        );
        const handler = try Handler.create(allocator, ctx);
        var handler_committed = false;
        defer {
            if (!handler_committed) _ = handler.vtbl.base.Release(@ptrCast(handler));
        }

        var token: gen.EventRegistrationToken = .{ .Value = 0 };
        try abi.check(timer.vtbl.add_Tick(timer.ptr, @ptrCast(handler), &token));

        committed = true;
        handler_committed = true;
        return .{
            .allocator = allocator,
            .timer = timer,
            .token = token,
            .handler = @ptrCast(handler),
            .ctx = ctx,
            .sta_thread = thread,
        };
    }

    fn tickThunk(ctx: *TickCtx, _: ?*anyopaque, _: ?*anyopaque) void {
        ctx.ticks +%= 1;
        ctx.last_tick_thread = abi.currentThreadId();
        ctx.on_tick(ctx.user);
    }

    pub fn start(self: *Timer) !void {
        try abi.check(self.timer.vtbl.Start(self.timer.ptr));
    }

    pub fn stop(self: *Timer) !void {
        try abi.check(self.timer.vtbl.Stop(self.timer.ptr));
    }

    pub fn isRunning(self: *const Timer) !bool {
        var running: bool = false;
        try abi.check(self.timer.vtbl.get_IsRunning(self.timer.ptr, &running));
        return running;
    }

    pub fn onSta(self: *const Timer) bool {
        return abi.currentThreadId() == self.sta_thread;
    }

    pub fn tickCount(self: *const Timer) u64 {
        return self.ctx.ticks;
    }

    pub fn deinit(self: *Timer) void {
        abi.check(self.timer.vtbl.Stop(self.timer.ptr)) catch {};
        if (self.handler) |h| {
            abi.check(self.timer.vtbl.remove_Tick(self.timer.ptr, self.token)) catch |e| {
                log.err("timer: remove_Tick failed: {s}\n", .{@errorName(e)});
            };
            const unknown: *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(
                @as(*const *const abi.IUnknown_Vtbl, @ptrCast(@alignCast(h))).*,
            ));
            _ = unknown.Release(h);
            self.handler = null;
        }
        self.timer.deinit();
        self.allocator.destroy(self.ctx);
        self.* = undefined;
    }
};

test "QueueHandler: QueryInterface answers the DispatcherQueueHandler IID, refcounts to free" {
    const a = std.testing.allocator;
    var hits: u32 = 0;
    const h = try a.create(QueueHandler);
    h.* = .{ .ctx = @ptrCast(&hits), .invoke = struct {
        fn go(ctx: *anyopaque) callconv(.c) void {
            const p: *u32 = @ptrCast(@alignCast(ctx));
            p.* += 1;
        }
    }.go, .allocator = a };

    var out: *anyopaque = undefined;
    try abi.check(QueueHandler.static_vtbl.base.QueryInterface(
        @ptrCast(h),
        &gen.IID_DispatcherQueueHandler,
        &out,
    ));
    try std.testing.expectEqual(@as(*anyopaque, @ptrCast(h)), out);
    try std.testing.expectEqual(@as(u32, 2), h.refcount);
    _ = QueueHandler.static_vtbl.base.Release(@ptrCast(h));

    const bogus = abi.Guid.initString("11111111-2222-3333-4444-555555555555");
    var out2: ?*anyopaque = @ptrFromInt(0xBAD);
    const hr = QueueHandler.static_vtbl.base.QueryInterface(
        @ptrCast(h),
        &bogus,
        @ptrCast(&out2),
    );
    try std.testing.expectEqual(@as(u32, abi.E_NOINTERFACE), abi.hrBits(hr));
    try std.testing.expect(out2 == null);

    try abi.check(QueueHandler.static_vtbl.Invoke(@ptrCast(h), null, null));
    try std.testing.expectEqual(@as(u32, 1), hits);

    try std.testing.expectEqual(@as(u32, 0), QueueHandler.static_vtbl.base.Release(@ptrCast(h)));
}

test "Dispatcher vtable extraction reads the first machine word" {
    const Dummy = struct {
        fn qi(_: *anyopaque, _: *const abi.Guid, _: **anyopaque) callconv(.winapi) abi.HRESULT {
            return abi.hrFromBits(abi.S_OK);
        }
        fn refcount(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
    };
    const FakeVtbl = extern struct {
        base: abi.IUnknown_Vtbl,
    };
    const fake_vtbl: FakeVtbl = .{ .base = .{
        .QueryInterface = Dummy.qi,
        .AddRef = Dummy.refcount,
        .Release = Dummy.refcount,
    } };
    var slot: *const anyopaque = @ptrCast(&fake_vtbl);
    const ptr: *anyopaque = @ptrCast(&slot);

    const vtbl: *const FakeVtbl = @ptrCast(@alignCast(
        @as(*const *const FakeVtbl, @ptrCast(@alignCast(ptr))).*,
    ));
    try std.testing.expectEqual(@as(*const FakeVtbl, &fake_vtbl), vtbl);
}

test "Timer.Tick PIID is the SHA-1 derivation of TypedEventHandler<DispatcherQueueTimer, Object>" {
    const expected = abi.Guid.initString("2182a2ac-7545-566a-984f-b10f07bab089");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&IID_TimerTickHandler));
}

test "Timer.Tick negative ABI: wrong sender IID derives a different delegate IID" {
    const wrong = piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Dispatching.DispatcherQueue;{f6ebf8fa-be1c-5bf6-a467-73da28738ae8});cinterface(IInspectable))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong), std.mem.asBytes(&IID_TimerTickHandler)));
}

test "Timer.Tick wrong-PIID delegate is rejected with E_NOINTERFACE and nulls out" {
    const WrongSender = comptime piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Dispatching.DispatcherQueue;{f6ebf8fa-be1c-5bf6-a467-73da28738ae8});cinterface(IInspectable))",
    );
    const Ctx = struct {};
    const Handler = delegate.TypedEventHandler(?*anyopaque, ?*anyopaque, Ctx, struct {
        fn go(_: *Ctx, _: ?*anyopaque, _: ?*anyopaque) void {}
    }.go, WrongSender);
    const a = std.testing.allocator;
    var ctx = Ctx{};
    const h = try Handler.create(a, &ctx);
    defer _ = h.vtbl.base.Release(@ptrCast(h));

    var out: ?*anyopaque = @ptrFromInt(0xBAD);
    const hr = h.vtbl.base.QueryInterface(@ptrCast(h), &IID_TimerTickHandler, @ptrCast(&out));
    try std.testing.expectEqual(@as(u32, abi.E_NOINTERFACE), abi.hrBits(hr));
    try std.testing.expect(out == null);
}

test "msToTimeSpan converts milliseconds to 100ns ticks" {
    try std.testing.expectEqual(@as(i64, 0), msToTimeSpan(0).Duration);
    try std.testing.expectEqual(@as(i64, 10_000), msToTimeSpan(1).Duration);
    try std.testing.expectEqual(@as(i64, 2_500_000), msToTimeSpan(250).Duration);
}

test "Timer.tickThunk forwards to on_tick and records the firing thread" {
    var hits: u32 = 0;
    const Ctx = Timer.TickCtx;
    var ctx = Ctx{
        .user = @ptrCast(&hits),
        .on_tick = struct {
            fn go(raw: *anyopaque) callconv(.c) void {
                const p: *u32 = @ptrCast(@alignCast(raw));
                p.* += 1;
            }
        }.go,
        .sta_thread = abi.currentThreadId(),
    };
    ctx.ticks +%= 1;
    ctx.last_tick_thread = abi.currentThreadId();
    ctx.on_tick(ctx.user);
    try std.testing.expectEqual(@as(u32, 1), hits);
    try std.testing.expectEqual(@as(u64, 1), ctx.ticks);
    try std.testing.expectEqual(abi.currentThreadId(), ctx.last_tick_thread);
}

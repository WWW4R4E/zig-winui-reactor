const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;
const str = w.api_ms_win.core_winrt_string;

pub const InitCallback = extern struct {
    vtbl: *const Vtbl,
    refcount: u32 = 1,
    ctx: *anyopaque,
    invoke: *const fn (*anyopaque) callconv(.c) void,

    pub const Vtbl = extern struct {
        base: abi.IUnknown_Vtbl,
        Invoke: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    };

    const IID_InitCallback = abi.Guid.initString("1e5d0a6d-11c6-5f6e-a0ba-8b1ad0c1c6d9");
    const IID_IUnknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");

    const static_vtbl: Vtbl = .{
        .base = .{ .QueryInterface = qi, .AddRef = addRef, .Release = release },
        .Invoke = invokeThunk,
    };

    pub fn init(ctx: *anyopaque, invoke: *const fn (*anyopaque) callconv(.c) void) InitCallback {
        return .{ .vtbl = &static_vtbl, .ctx = ctx, .invoke = invoke };
    }

    fn qi(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *InitCallback = @ptrCast(@alignCast(self));
        _ = s;
        _ = riid;
        _ = IID_IUnknown;
        _ = IID_InitCallback;
        out.* = self;
        return abi.hrFromBits(abi.S_OK);
    }
    fn addRef(self: *anyopaque) callconv(.winapi) u32 {
        const s: *InitCallback = @ptrCast(@alignCast(self));
        s.refcount += 1;
        return s.refcount;
    }
    fn release(self: *anyopaque) callconv(.winapi) u32 {
        const s: *InitCallback = @ptrCast(@alignCast(self));
        s.refcount -= 1;
        return s.refcount;
    }
    fn invokeThunk(self: *anyopaque, _: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *InitCallback = @ptrCast(@alignCast(self));
        s.invoke(s.ctx);
        return abi.hrFromBits(abi.S_OK);
    }
};

pub fn initializeUiThread() !void {
    _ = w.user32.SetProcessDpiAwarenessContext(
        w.ui.hi_dpi.DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2,
    );
    const hr = w.ole32.CoInitializeEx(null, w.system.com.COINIT_APARTMENTTHREADED);
    if (abi.hrBits(hr) == abi.RPC_E_CHANGED_MODE)
        return error.WrongApartment;
    try abi.check(hr);
}

pub fn applicationStatics(allocator: std.mem.Allocator) !gen.IApplicationStatics {
    var hs = try hstring.HString.initUtf8(allocator, gen.class_id_Application);
    defer hs.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(hs.handle, &gen.IID_IApplicationStatics, &raw));
    return gen.IApplicationStatics.init(raw, abi.currentThreadId());
}

pub const ApplicationResult = struct {
    composed: abi.ComPtr(abi.IInspectable_Vtbl),
    inner: *anyopaque,
};

pub fn createApplication(
    allocator: std.mem.Allocator,
    overrides: *anyopaque,
) !ApplicationResult {
    var hs = try hstring.HString.initUtf8(allocator, gen.class_id_Application);
    defer hs.deinit();
    var factory_raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(hs.handle, &gen.IID_IApplicationFactory, &factory_raw));
    var factory = gen.IApplicationFactory.init(factory_raw, abi.currentThreadId());
    defer factory.deinit();

    var inner: ?*anyopaque = null;
    var instance: ?*anyopaque = null;
    try abi.check(factory.vtbl.CreateInstance(factory.ptr, overrides, @ptrCast(&inner), &instance));
    return .{
        .composed = abi.ComPtr(abi.IInspectable_Vtbl).init(instance.?, abi.currentThreadId()),
        .inner = inner.?,
    };
}

pub fn start(statics: gen.IApplicationStatics, callback: *InitCallback) !void {
    try abi.check(statics.vtbl.Start(statics.ptr, @ptrCast(@alignCast(callback))));
}

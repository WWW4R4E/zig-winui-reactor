const std = @import("std");
const a = std.heap.page_allocator;

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const log = @import("zig_winrt").log;

const ir = @import("ir.zig");

pub const class_id_ThemeShadow = "Microsoft.UI.Xaml.Media.ThemeShadow";
pub const IID_IThemeShadowFactory = abi.Guid.initString("704a9c96-76a0-569e-8ceb-34e92a23fe11");
pub const IID_IThemeShadow = abi.Guid.initString("c264208a-d1f4-58ae-8a88-fc59148bee69");

const FactoryVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    CreateInstance: *const fn (*anyopaque, ?*anyopaque, *anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

const IThemeShadow_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Receivers: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

const IVector_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    GetAt: *const fn (*anyopaque, u32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_Size: *const fn (*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
    GetView: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    IndexOf: *const fn (*anyopaque, ?*anyopaque, *u32, *bool) callconv(.winapi) abi.HRESULT,
    SetAt: *const fn (*anyopaque, u32, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    InsertAt: *const fn (*anyopaque, u32, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    RemoveAt: *const fn (*anyopaque, u32) callconv(.winapi) abi.HRESULT,
    Append: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    RemoveAtEnd: *const fn (*anyopaque) callconv(.winapi) abi.HRESULT,
    Clear: *const fn (*anyopaque) callconv(.winapi) abi.HRESULT,
};

fn queryInterface(obj: *anyopaque, iid: *const abi.Guid, comptime V: type) !abi.ComPtr(V) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(V).init(out, abi.currentThreadId());
}

pub fn activateShadow() !*anyopaque {
    var cid = try hstring.HString.initUtf8(a, class_id_ThemeShadow);
    defer cid.deinit();
    var raw: ?*anyopaque = null;
    try abi.check(@import("win32").api_ms_win.core_winrt.RoGetActivationFactory(
        cid.handle,
        &IID_IThemeShadowFactory,
        @ptrCast(&raw),
    ));
    var factory = abi.ComPtr(FactoryVtbl).init(raw orelse return error.NoFactory, abi.currentThreadId());
    defer factory.deinit();
    var inner: ?*anyopaque = null;
    var instance: ?*anyopaque = null;
    try abi.check(factory.vtbl.CreateInstance(factory.ptr, null, @ptrCast(&inner), &instance));
    return instance orelse error.NoShadow;
}

pub fn addReceiver(shadow: *anyopaque, receiver_ref: ?*const ir.RefSlot) void {
    if (receiver_ref == null) {
        log.err("theme_shadow: null receiver ref\n", .{});
        return;
    }
    const receiver = receiver_ref.?.obj orelse {
        log.err("theme_shadow: receiver ref not mounted\n", .{});
        return;
    };
    var ts = queryInterface(shadow, &IID_IThemeShadow, IThemeShadow_Vtbl) catch |e| {
        log.err("theme_shadow: QI IThemeShadow failed: {s}\n", .{@errorName(e)});
        return;
    };
    defer ts.deinit();
    var raw: ?*anyopaque = null;
    abi.check(ts.vtbl.get_Receivers(ts.ptr, &raw)) catch |e| {
        log.err("theme_shadow: get_Receivers failed: {s}\n", .{@errorName(e)});
        return;
    };
    const obj = raw orelse return;
    var receivers = abi.ComPtr(IVector_Vtbl).init(obj, abi.currentThreadId());
    defer receivers.deinit();
    abi.check(receivers.vtbl.Append(receivers.ptr, receiver)) catch |e| {
        log.err("theme_shadow: Receivers.Append failed: {s}\n", .{@errorName(e)});
    };
}

test "ThemeShadow vtables keep the verified WinMD slots" {
    try std.testing.expectEqual(@as(usize, 6 * @sizeOf(usize)), @offsetOf(IThemeShadow_Vtbl, "get_Receivers"));
    try std.testing.expectEqual(@as(usize, 13 * @sizeOf(usize)), @offsetOf(IVector_Vtbl, "Append"));
}

test "addReceiver soft-fails on a null ref" {
    const dummy: *anyopaque = @ptrFromInt(0x1);
    addReceiver(dummy, null);
}

const std = @import("std");
const a = std.heap.page_allocator;

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

const ir = @import("ir.zig");
const iref = @import("../winrt/iref.zig");

fn queryInterface(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type) !abi.ComPtr(Vtbl) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(Vtbl).init(out, abi.currentThreadId());
}

fn comRelease(ptr: *anyopaque) void {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(ptr, abi.currentThreadId());
    _ = base.vtbl.base.Release(base.ptr);
}

pub const ZoomOptions = struct {
    animation_mode: i32 = gen.ScrollingAnimationMode.Enabled,
    snap_points_mode: i32 = gen.ScrollingSnapPointsMode.Ignore,
};

fn makeZoomOptions(options: ZoomOptions) !*anyopaque {
    var cid = try hstring.HString.initUtf8(a, gen.class_id_ScrollingZoomOptions);
    defer cid.deinit();
    var raw_factory: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IScrollingZoomOptionsFactory, &raw_factory));
    var factory = abi.ComPtr(gen.IScrollingZoomOptionsFactory_Vtbl).init(raw_factory, abi.currentThreadId());
    defer factory.deinit();

    var inner: ?*anyopaque = null;
    var instance: ?*anyopaque = null;
    try abi.check(factory.vtbl.CreateInstance2(factory.ptr, options.animation_mode, options.snap_points_mode, null, @ptrCast(&inner), &instance));
    return instance orelse error.ZoomOptionsUnavailable;
}

const IID_IPropertyValueStatics = abi.Guid.initString("629bdbc8-d932-4ff4-96b9-8d96c5c1e858");
const PropertyValueStatics_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    CreateEmpty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateUInt8: *const fn (*anyopaque, u8, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateInt16: *const fn (*anyopaque, i16, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateUInt16: *const fn (*anyopaque, u16, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateInt32: *const fn (*anyopaque, i32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateUInt32: *const fn (*anyopaque, u32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateInt64: *const fn (*anyopaque, i64, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateUInt64: *const fn (*anyopaque, u64, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateSingle: *const fn (*anyopaque, f32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateDouble: *const fn (*anyopaque, f64, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateChar16: *const fn (*anyopaque, u16, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateBoolean: *const fn (*anyopaque, bool, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateString: *const fn (*anyopaque, ?abi.HSTRING, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateInspectable: *const fn (*anyopaque, ?*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateGuid: *const fn (*anyopaque, abi.Guid, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateDateTime: *const fn (*anyopaque, gen.DateTime, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateTimeSpan: *const fn (*anyopaque, gen.TimeSpan, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreatePoint: *const fn (*anyopaque, gen.Point, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

fn makeCenterPoint(point: gen.Point) !*anyopaque {
    var cid = try hstring.HString.initUtf8(a, "Windows.Foundation.PropertyValue");
    defer cid.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &IID_IPropertyValueStatics, &raw));
    var statics = abi.ComPtr(PropertyValueStatics_Vtbl).init(raw, abi.currentThreadId());
    defer statics.deinit();
    var out: ?*anyopaque = null;
    try abi.check(statics.vtbl.CreatePoint(statics.ptr, point, &out));
    const boxed = out orelse return error.CenterPointUnavailable;
    defer comRelease(boxed);
    const ref = try queryInterface(boxed, &iref.IID_IReference_Point, iref.IReference_Point_Vtbl);
    return ref.ptr;
}

pub fn zoomTo(ref: *ir.RefSlot, factor: f32, opts: ?ZoomOptions) !void {
    return zoomToAt(ref, factor, null, opts);
}

pub fn zoomToAt(ref: *ir.RefSlot, factor: f32, center_point: ?gen.Point, opts: ?ZoomOptions) !void {
    const obj = ref.obj orelse return;
    var sv = queryInterface(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl) catch return;
    defer sv.deinit();

    var cp: ?*anyopaque = null;
    defer if (cp) |p| comRelease(p);
    if (center_point) |point| cp = try makeCenterPoint(point);

    var correlation: i32 = 0;
    if (opts) |o| {
        const option_obj = try makeZoomOptions(o);
        defer comRelease(option_obj);
        try abi.check(sv.vtbl.ZoomTo_2(sv.ptr, factor, cp, option_obj, &correlation));
    } else {
        try abi.check(sv.vtbl.ZoomTo(sv.ptr, factor, cp, &correlation));
    }
}

pub fn zoomFactor(ref: *ir.RefSlot) ?f32 {
    const obj = ref.obj orelse return null;
    var sv = queryInterface(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl) catch return null;
    defer sv.deinit();
    var value: f32 = 0;
    abi.check(sv.vtbl.get_ZoomFactor(sv.ptr, &value)) catch return null;
    return value;
}

test "ZoomOptions defaults force Enabled/Ignore (i32 by value)" {
    const opts: ZoomOptions = .{};
    try std.testing.expectEqual(@as(i32, gen.ScrollingAnimationMode.Enabled), opts.animation_mode);
    try std.testing.expectEqual(@as(i32, 1), opts.animation_mode);
    try std.testing.expectEqual(@as(i32, gen.ScrollingSnapPointsMode.Ignore), opts.snap_points_mode);
    try std.testing.expectEqual(@as(i32, 1), opts.snap_points_mode);
}

test "null / unmounted RefSlot is a soft no-op for every zoom bridge entry point" {
    var slot = ir.RefSlot{};
    const opts: ZoomOptions = .{};
    try zoomTo(&slot, 4, null);
    try zoomTo(&slot, 4, opts);
    try zoomToAt(&slot, 4, .{ .X = 0, .Y = 0 }, opts);
    try std.testing.expectEqual(@as(?f32, null), zoomFactor(&slot));
}

test "IScrollView IID byte guard (ZoomTo owner, pinned WinMD)" {
    const b = std.mem.asBytes(&gen.IID_IScrollView);
    try std.testing.expectEqual(@as(u8, 0x6d), b[0]);
    try std.testing.expectEqual(@as(u8, 0xc8), b[1]);
    try std.testing.expectEqual(@as(u8, 0x98), b[2]);
    try std.testing.expectEqual(@as(u8, 0x8c), b[3]);
}

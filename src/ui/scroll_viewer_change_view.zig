const std = @import("std");
const a = std.heap.page_allocator;

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

const ir = @import("ir.zig");

const class_name_PropertyValue = "Windows.Foundation.PropertyValue";
const IID_IPropertyValueStatics = abi.Guid.initString("629bdbc8-d932-4ff4-96b9-8d96c5c1e858");

const IPropertyValueStatics_Vtbl = extern struct {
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
};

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

fn boxDouble(value: f64) !*anyopaque {
    var cid = try hstring.HString.initUtf8(a, class_name_PropertyValue);
    defer cid.deinit();
    var raw_factory: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &IID_IPropertyValueStatics, &raw_factory));
    var factory = abi.ComPtr(IPropertyValueStatics_Vtbl).init(raw_factory, abi.currentThreadId());
    defer factory.deinit();

    var out: ?*anyopaque = null;
    try abi.check(factory.vtbl.CreateDouble(factory.ptr, value, &out));
    const boxed = out orelse return error.ReferenceBoxUnavailable;
    defer comRelease(boxed);

    const reference = try queryInterface(boxed, &gen.IID_IReference_r8, gen.IReference_r8_Vtbl);
    return reference.ptr;
}

pub const ChangeViewOptions = struct {
    horizontal_offset: ?f64 = null,
    vertical_offset: ?f64 = null,
    zoom_factor: ?f64 = null,
    disable_animation: bool = false,
};

pub fn changeView(ref: *ir.RefSlot, opts: ChangeViewOptions) bool {
    const obj = ref.obj orelse return false;
    var sv = queryInterface(obj, &gen.IID_IScrollViewer, gen.IScrollViewer_Vtbl) catch return false;
    defer sv.deinit();

    var h: ?*anyopaque = null;
    var v: ?*anyopaque = null;
    var z: ?*anyopaque = null;
    defer if (h) |p| comRelease(p);
    defer if (v) |p| comRelease(p);
    defer if (z) |p| comRelease(p);

    if (opts.horizontal_offset) |x| h = boxDouble(x) catch return false;
    if (opts.vertical_offset) |y| v = boxDouble(y) catch return false;
    if (opts.zoom_factor) |f| z = boxDouble(f) catch return false;

    var changed: bool = false;
    if (opts.disable_animation) {
        abi.check(sv.vtbl.ChangeView_2(sv.ptr, h, v, z, true, &changed)) catch return false;
    } else {
        abi.check(sv.vtbl.ChangeView(sv.ptr, h, v, z, &changed)) catch return false;
    }
    return changed;
}

test "IPropertyValueStatics.CreateDouble sits at slot 15 (6 base + 9 methods)" {
    try std.testing.expectEqual(@as(usize, 15 * @sizeOf(usize)), @offsetOf(IPropertyValueStatics_Vtbl, "CreateDouble"));
    try std.testing.expectEqual(@as(usize, 6 * @sizeOf(usize)), @sizeOf(abi.IInspectable_Vtbl));
}

test "IScrollViewer ChangeView overload signatures match the generated vtable" {
    const Plain = *const fn (*anyopaque, ?*anyopaque, ?*anyopaque, ?*anyopaque, *bool) callconv(.winapi) abi.HRESULT;
    const Optional = *const fn (*anyopaque, ?*anyopaque, ?*anyopaque, ?*anyopaque, bool, *bool) callconv(.winapi) abi.HRESULT;
    const vtbl: gen.IScrollViewer_Vtbl = undefined;
    try std.testing.expect(@TypeOf(vtbl.ChangeView) == Plain);
    try std.testing.expect(@TypeOf(vtbl.ChangeView_2) == Optional);
}

test "IReference<double> PID is a 16-byte generated parameterization" {
    try std.testing.expectEqual(@as(usize, 16), std.mem.asBytes(&gen.IID_IReference_r8).len);
}

test "ChangeViewOptions defaults leave all dimensions unchanged" {
    const opts: ChangeViewOptions = .{};
    try std.testing.expectEqual(@as(?f64, null), opts.horizontal_offset);
    try std.testing.expectEqual(@as(?f64, null), opts.vertical_offset);
    try std.testing.expectEqual(@as(?f64, null), opts.zoom_factor);
    try std.testing.expectEqual(false, opts.disable_animation);
}

test "null / unmounted RefSlot is a soft no-op returning false" {
    var slot = ir.RefSlot{};
    try std.testing.expectEqual(false, changeView(&slot, .{}));
    try std.testing.expectEqual(false, changeView(&slot, .{
        .horizontal_offset = 10,
        .vertical_offset = 20,
        .zoom_factor = 1.5,
        .disable_animation = true,
    }));
}

const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

const gen_ctrl = @import("generated_controls.zig");
const ir = @import("ir.zig");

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

const IID_IFlyoutBaseStatics = abi.Guid.initString("63ee628e-d2e3-5515-aea4-e461088c0c4e");
const IFlyoutBaseStatics_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_TargetProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_PlacementProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_AllowFocusOnInteractionProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_LightDismissOverlayModeProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_AllowFocusWhenDisabledProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_ShowModeProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_InputDevicePrefersPrimaryCommandsProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_AreOpenCloseAnimationsEnabledProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_ShouldConstrainToRootBoundsProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_ElementSoundModeProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_OverlayInputPassThroughElementProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_IsOpenProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_AttachedFlyoutProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    GetAttachedFlyout: *const fn (*anyopaque, ?*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    SetAttachedFlyout: *const fn (*anyopaque, ?*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    ShowAttachedFlyout: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
};

pub fn showAt(allocator: std.mem.Allocator, flyout_ref: *ir.RefSlot, target_ref: *ir.RefSlot) !void {
    const flyout_obj = flyout_ref.obj orelse return;
    const target = target_ref.obj orelse return;
    var fly = queryInterface(flyout_obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl) catch return;
    defer fly.deinit();
    _ = allocator;
    try abi.check(fly.vtbl.ShowAt(fly.ptr, target));
}

fn activateComposable(
    a: std.mem.Allocator,
    class_id: []const u8,
    factory_iid: *const abi.Guid,
    comptime FactoryVtbl: type,
) !*anyopaque {
    var hs = try hstring.HString.initUtf8(a, class_id);
    defer hs.deinit();
    var factory_raw: ?*anyopaque = null;
    try abi.check(core.RoGetActivationFactory(hs.handle, factory_iid, @ptrCast(&factory_raw)));
    var factory = abi.ComPtr(FactoryVtbl).init(factory_raw.?, abi.currentThreadId());
    defer factory.deinit();
    var inner: ?*anyopaque = null;
    var instance: ?*anyopaque = null;
    try abi.check(factory.vtbl.CreateInstance(factory.ptr, null, @ptrCast(&inner), &instance));
    return instance.?;
}

pub fn showAtWithOptions(
    a: std.mem.Allocator,
    flyout_ref: *ir.RefSlot,
    target_ref: *ir.RefSlot,
    placement: i32,
    show_mode: i32,
) !void {
    if (placement == @backingInt(gen_ctrl.FlyoutPlacementMode.auto)) return;
    const flyout_obj = flyout_ref.obj orelse return;
    const target = target_ref.obj orelse return;
    var fly = queryInterface(flyout_obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl) catch return;
    defer fly.deinit();

    const options = try activateComposable(
        a,
        gen.class_id_FlyoutShowOptions,
        &gen.IID_IFlyoutShowOptionsFactory,
        gen.IFlyoutShowOptionsFactory_Vtbl,
    );
    defer comRelease(options);
    var opts = try queryInterface(options, &gen.IID_IFlyoutShowOptions, gen.IFlyoutShowOptions_Vtbl);
    defer opts.deinit();
    try abi.check(opts.vtbl.put_Placement(opts.ptr, placement));
    try abi.check(opts.vtbl.put_ShowMode(opts.ptr, show_mode));
    try abi.check(fly.vtbl.ShowAt_2(fly.ptr, target, options));
}

pub fn showAttachedFlyout(allocator: std.mem.Allocator, target_ref: *ir.RefSlot) !void {
    const target = target_ref.obj orelse return;
    var cid = try hstring.HString.initUtf8(allocator, "Microsoft.UI.Xaml.Controls.Primitives.FlyoutBase");
    defer cid.deinit();
    var raw_factory: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &IID_IFlyoutBaseStatics, &raw_factory));
    var statics = abi.ComPtr(IFlyoutBaseStatics_Vtbl).init(raw_factory, abi.currentThreadId());
    defer statics.deinit();
    try abi.check(statics.vtbl.ShowAttachedFlyout(statics.ptr, target));
}

pub fn hide(flyout_ref: *ir.RefSlot) !void {
    const obj = flyout_ref.obj orelse return;
    var fly = queryInterface(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl) catch return;
    defer fly.deinit();
    try abi.check(fly.vtbl.Hide(fly.ptr));
}

test "W7: null / unmounted refs are soft no-ops for every flyout channel" {
    var flyout_ref = ir.RefSlot{};
    var target_ref = ir.RefSlot{};
    try showAt(std.testing.allocator, &flyout_ref, &target_ref);
    try showAttachedFlyout(std.testing.allocator, &target_ref);
    try hide(&flyout_ref);
    flyout_ref.obj = @ptrFromInt(0x1000);
    try showAt(std.testing.allocator, &flyout_ref, &target_ref);
}

test "W7: IFlyoutBase IID byte guard (ShowAt owner, pinned WinMD)" {
    const b = std.mem.asBytes(&gen.IID_IFlyoutBase);
    try std.testing.expectEqual(@as(u8, 0xbf), b[0]);
    try std.testing.expectEqual(@as(u8, 0x03), b[1]);
    try std.testing.expectEqual(@as(u8, 0x66), b[2]);
    try std.testing.expectEqual(@as(u8, 0xbb), b[3]);
    try std.testing.expectEqual(@as(u8, 0x77), b[15]);
}

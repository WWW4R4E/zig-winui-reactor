const std = @import("std");
const a = std.heap.page_allocator;

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const log = @import("zig_winrt").log;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

pub const IID_IAnimatedVisualSource = abi.Guid.initString("294765c3-70e3-555c-9657-01fc4051169d");
pub const IID_IAnimatedIconStatics = abi.Guid.initString("51cc5230-a001-55ff-9fc8-bd51b2a3277b");
pub const class_id_AnimatedIcon = "Microsoft.UI.Xaml.Controls.AnimatedIcon";
const visual_source_prefix = "Microsoft.UI.Xaml.Controls.AnimatedVisuals.";

const AnimatedIconStatics_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_StateProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    SetState: *const fn (*anyopaque, ?*anyopaque, ?abi.HSTRING) callconv(.winapi) abi.HRESULT,
    GetState: *const fn (*anyopaque, ?*anyopaque, *?abi.HSTRING) callconv(.winapi) abi.HRESULT,
    get_SourceProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_FallbackIconSourceProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_MirroredWhenRightToLeftProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

fn queryInterface(obj: *anyopaque, iid: *const abi.Guid, comptime V: type) !abi.ComPtr(V) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(V).init(out, abi.currentThreadId());
}

fn release(obj: ?*anyopaque) void {
    if (obj) |o| {
        var base = abi.ComPtr(abi.IInspectable_Vtbl).init(o, abi.currentThreadId());
        base.deinit();
    }
}

fn activateSource(name: []const u8) !*anyopaque {
    var buf: [160]u8 = undefined;
    const full = std.fmt.bufPrint(&buf, "{s}{s}", .{ visual_source_prefix, name }) catch return error.NameTooLong;
    var cid = try hstring.HString.initUtf8(a, full);
    defer cid.deinit();
    var raw: ?*anyopaque = null;
    try abi.check(core.RoActivateInstance(cid.handle, @ptrCast(&raw)));
    return raw orelse error.NoVisualSource;
}

pub fn putVisualSource(icon: ?*anyopaque, name: []const u8, fallback: bool) void {
    const obj = icon orelse return;
    const src = activateSource(name) catch |e| {
        log.err("animated_icon: activate {s} failed: {s}\n", .{ name, @errorName(e) });
        return;
    };
    defer release(src);
    var vis = queryInterface(src, &IID_IAnimatedVisualSource, abi.IInspectable_Vtbl) catch |e| {
        log.err("animated_icon: QI IAnimatedVisualSource failed for {s}: {s}\n", .{ name, @errorName(e) });
        return;
    };
    vis.deinit();
    var ai = queryInterface(obj, &gen.IID_IAnimatedIcon, gen.IAnimatedIcon_Vtbl) catch |e| {
        log.err("animated_icon: QI IAnimatedIcon failed: {s}\n", .{@errorName(e)});
        return;
    };
    defer ai.deinit();
    const hr = if (fallback)
        ai.vtbl.put_FallbackIconSource(ai.ptr, src)
    else
        ai.vtbl.put_Source(ai.ptr, src);
    abi.check(hr) catch |e| {
        log.err("animated_icon: put visual source failed: {s}\n", .{@errorName(e)});
    };
}

pub fn setState(icon: ?*anyopaque, state: []const u8) void {
    const obj = icon orelse return;
    var cid = hstring.HString.initUtf8(a, class_id_AnimatedIcon) catch return;
    defer cid.deinit();
    var raw: ?*anyopaque = null;
    abi.check(core.RoGetActivationFactory(cid.handle, &IID_IAnimatedIconStatics, @ptrCast(&raw))) catch |e| {
        log.err("animated_icon: factory failed: {s}\n", .{@errorName(e)});
        return;
    };
    var factory = abi.ComPtr(AnimatedIconStatics_Vtbl).init(raw orelse return, abi.currentThreadId());
    defer factory.deinit();
    var dep = queryInterface(obj, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl) catch |e| {
        log.err("animated_icon: QI IDependencyObject (SetState) failed: {s}\n", .{@errorName(e)});
        return;
    };
    defer dep.deinit();
    var hs = hstring.HString.initUtf8(a, state) catch return;
    defer hs.deinit();
    abi.check(factory.vtbl.SetState(factory.ptr, dep.ptr, hs.handle)) catch |e| {
        log.err("animated_icon: SetState failed: {s}\n", .{@errorName(e)});
    };
}

pub fn setElementVisible(obj: ?*anyopaque, visible: bool) void {
    const o = obj orelse return;
    var ui = queryInterface(o, &gen.IID_IUIElement, gen.IUIElement_Vtbl) catch return;
    defer ui.deinit();
    abi.check(ui.vtbl.put_Visibility(ui.ptr, if (visible) 0 else 1)) catch |e| {
        log.err("animated_icon: put_Visibility failed: {s}\n", .{@errorName(e)});
    };
}

test "AnimatedIconStatics.SetState sits at slot 7 (method 1)" {
    try std.testing.expectEqual(@as(usize, 7 * @sizeOf(usize)), @offsetOf(AnimatedIconStatics_Vtbl, "SetState"));
    try std.testing.expectEqual(@as(usize, 12 * @sizeOf(usize)), @sizeOf(AnimatedIconStatics_Vtbl));
}

test "putVisualSource soft-fails on unknown source and unmounted icon" {
    putVisualSource(null, "AnimatedSettingsVisualSource", false);
    putVisualSource(null, "DefinitelyNotAnAnimatedVisualSource", true);
}

test "setState and setElementVisible soft-fail on an unmounted icon" {
    setState(null, "PointerOver");
    setElementVisible(null, false);
}

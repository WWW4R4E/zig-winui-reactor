const std = @import("std");
const a = std.heap.page_allocator;

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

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

pub const ScrollOptions = struct {
    animation_mode: i32 = gen.ScrollingAnimationMode.Enabled,
    snap_points_mode: i32 = gen.ScrollingSnapPointsMode.Ignore,
};

fn makeScrollOptions(options: ScrollOptions) !*anyopaque {
    var cid = try hstring.HString.initUtf8(a, gen.class_id_ScrollingScrollOptions);
    defer cid.deinit();
    var raw_factory: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IScrollingScrollOptionsFactory, &raw_factory));
    var factory = abi.ComPtr(gen.IScrollingScrollOptionsFactory_Vtbl).init(raw_factory, abi.currentThreadId());
    defer factory.deinit();

    var inner: ?*anyopaque = null;
    var instance: ?*anyopaque = null;
    try abi.check(factory.vtbl.CreateInstance2(factory.ptr, options.animation_mode, options.snap_points_mode, null, @ptrCast(&inner), &instance));
    return instance orelse error.ScrollOptionsUnavailable;
}

pub fn scrollTo(ref: *ir.RefSlot, x: f64, y: f64, opts: ?ScrollOptions) !void {
    const obj = ref.obj orelse return;
    var sv = queryInterface(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl) catch return;
    defer sv.deinit();

    var correlation: i32 = 0;
    if (opts) |o| {
        const option_obj = try makeScrollOptions(o);
        defer comRelease(option_obj);
        try abi.check(sv.vtbl.ScrollTo_2(sv.ptr, x, y, option_obj, &correlation));
    } else {
        try abi.check(sv.vtbl.ScrollTo(sv.ptr, x, y, &correlation));
    }
}

pub fn scrollBy(ref: *ir.RefSlot, x: f64, y: f64, opts: ?ScrollOptions) !void {
    const obj = ref.obj orelse return;
    var sv = queryInterface(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl) catch return;
    defer sv.deinit();

    var correlation: i32 = 0;
    if (opts) |o| {
        const option_obj = try makeScrollOptions(o);
        defer comRelease(option_obj);
        try abi.check(sv.vtbl.ScrollBy_2(sv.ptr, x, y, option_obj, &correlation));
    } else {
        try abi.check(sv.vtbl.ScrollBy(sv.ptr, x, y, &correlation));
    }
}

pub fn addScrollVelocity(ref: *ir.RefSlot, offsets_velocity: gen.Vector2, opts: ScrollOptions) !void {
    const obj = ref.obj orelse return;
    var sv = queryInterface(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl) catch return;
    defer sv.deinit();

    const option_obj = try makeScrollOptions(opts);
    defer comRelease(option_obj);

    var correlation: i32 = 0;
    try abi.check(sv.vtbl.AddScrollVelocity(sv.ptr, offsets_velocity, option_obj, &correlation));
}

pub fn verticalOffset(ref: *ir.RefSlot) ?f64 {
    const obj = ref.obj orelse return null;
    var sv = queryInterface(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl) catch return null;
    defer sv.deinit();
    var value: f64 = 0;
    abi.check(sv.vtbl.get_VerticalOffset(sv.ptr, &value)) catch return null;
    return value;
}

pub fn scrollableHeight(ref: *ir.RefSlot) ?f64 {
    const obj = ref.obj orelse return null;
    var sv = queryInterface(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl) catch return null;
    defer sv.deinit();
    var value: f64 = 0;
    abi.check(sv.vtbl.get_ScrollableHeight(sv.ptr, &value)) catch return null;
    return value;
}

pub fn targetVerticalOffset(scrollable_height: f64, current_offset: f64) f64 {
    if (current_offset > scrollable_height / 2) return scrollable_height / 5;
    return scrollable_height * 4 / 5;
}

test "ScrollOptions defaults force Enabled/Ignore (i32 by value)" {
    const opts: ScrollOptions = .{};
    try std.testing.expectEqual(@as(i32, gen.ScrollingAnimationMode.Enabled), opts.animation_mode);
    try std.testing.expectEqual(@as(i32, 1), opts.animation_mode);
    try std.testing.expectEqual(@as(i32, gen.ScrollingSnapPointsMode.Ignore), opts.snap_points_mode);
    try std.testing.expectEqual(@as(i32, 1), opts.snap_points_mode);
}

test "targetVerticalOffset: 0 -> 4/5, past midpoint -> 1/5" {
    try std.testing.expectEqual(@as(f64, 80), targetVerticalOffset(100, 0));
    try std.testing.expectEqual(@as(f64, 80), targetVerticalOffset(100, 50));
    try std.testing.expectEqual(@as(f64, 20), targetVerticalOffset(100, 51));
    try std.testing.expectEqual(@as(f64, 20), targetVerticalOffset(100, 100));
}

test "null / unmounted RefSlot is a soft no-op for every bridge entry point" {
    var slot = ir.RefSlot{};
    const opts: ScrollOptions = .{};
    try scrollTo(&slot, 0, 80, null);
    try scrollTo(&slot, 0, 80, opts);
    try scrollBy(&slot, 0, 80, null);
    try scrollBy(&slot, 0, 80, opts);
    try addScrollVelocity(&slot, .{ .X = 0, .Y = 100 }, opts);
    try std.testing.expectEqual(@as(?f64, null), verticalOffset(&slot));
    try std.testing.expectEqual(@as(?f64, null), scrollableHeight(&slot));
}

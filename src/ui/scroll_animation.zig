const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;

const ir = @import("ir.zig");
const read = @import("read.zig");
const scroll_view_scroll = @import("scroll_view_scroll.zig");

pub const ScrollVelocityOptions = struct {
    animation_mode: i32 = gen.ScrollingAnimationMode.Auto,
    snap_points_mode: i32 = gen.ScrollingSnapPointsMode.Default,
};

pub fn addScrollVelocity(
    ref: *ir.RefSlot,
    offsets_velocity: gen.Vector2,
    options: ScrollVelocityOptions,
) !void {
    return scroll_view_scroll.addScrollVelocity(ref, offsets_velocity, .{
        .animation_mode = options.animation_mode,
        .snap_points_mode = options.snap_points_mode,
    });
}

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

pub const KeyframeSpec = struct {
    duration_ticks: i64 = 4_000_000,
    mid_progress: f32 = 0.5,
};

pub fn keyframeValues(positions: read.ScrollAnimationPositions, spec: KeyframeSpec) [3]gen.Vector3 {
    const s = positions.start;
    const e = positions.end;
    const m = spec.mid_progress;
    return .{
        .{ .X = s.X, .Y = s.Y, .Z = 0 },
        .{ .X = s.X + (e.X - s.X) * m, .Y = s.Y + (e.Y - s.Y) * m, .Z = 0 },
        .{ .X = e.X, .Y = e.Y, .Z = 0 },
    };
}

pub fn customize(args: ?*anyopaque, spec: KeyframeSpec) bool {
    const anim_in = read.scrollAnimationAnimationOf(args) orelse return false;
    defer comRelease(anim_in);

    var composition_obj = queryInterface(anim_in, &gen.IID_ICompositionObject, gen.ICompositionObject_Vtbl) catch return false;
    defer composition_obj.deinit();

    var raw_compositor: ?*anyopaque = null;
    abi.check(composition_obj.vtbl.get_Compositor(composition_obj.ptr, &raw_compositor)) catch return false;
    const compositor_obj = raw_compositor orelse return false;
    defer comRelease(compositor_obj);

    var compositor = queryInterface(compositor_obj, &gen.IID_ICompositor, gen.ICompositor_Vtbl) catch return false;
    defer compositor.deinit();

    var raw_anim: ?*anyopaque = null;
    abi.check(compositor.vtbl.CreateVector3KeyFrameAnimation(compositor.ptr, &raw_anim)) catch return false;
    const anim_out = raw_anim orelse return false;
    defer comRelease(anim_out);

    var kf_anim = queryInterface(anim_out, &gen.IID_IVector3KeyFrameAnimation, gen.IVector3KeyFrameAnimation_Vtbl) catch return false;
    defer kf_anim.deinit();
    var kf_base = queryInterface(anim_out, &gen.IID_IKeyFrameAnimation, gen.IKeyFrameAnimation_Vtbl) catch return false;
    defer kf_base.deinit();

    const positions = read.scrollAnimationPositionOf(args) orelse return false;
    const frames = keyframeValues(positions, spec);
    abi.check(kf_anim.vtbl.InsertKeyFrame(kf_anim.ptr, 0.0, frames[0])) catch return false;
    abi.check(kf_anim.vtbl.InsertKeyFrame(kf_anim.ptr, spec.mid_progress, frames[1])) catch return false;
    abi.check(kf_anim.vtbl.InsertKeyFrame(kf_anim.ptr, 1.0, frames[2])) catch return false;
    abi.check(kf_base.vtbl.put_Duration(kf_base.ptr, .{ .Duration = spec.duration_ticks })) catch return false;

    return read.setScrollAnimationAnimation(args, anim_out);
}

test "three keyframes: start / midpoint / end, Z stays 0" {
    const spec: KeyframeSpec = .{ .mid_progress = 0.25, .duration_ticks = 4_000_000 };
    const frames = keyframeValues(.{
        .start = .{ .X = 10, .Y = 20 },
        .end = .{ .X = 50, .Y = 100 },
    }, spec);
    try std.testing.expectEqual(@as(f32, 10), frames[0].X);
    try std.testing.expectEqual(@as(f32, 20), frames[0].Y);
    try std.testing.expectEqual(@as(f32, 0), frames[0].Z);
    try std.testing.expectEqual(@as(f32, 20), frames[1].X);
    try std.testing.expectEqual(@as(f32, 40), frames[1].Y);
    try std.testing.expectEqual(@as(f32, 50), frames[2].X);
    try std.testing.expectEqual(@as(f32, 100), frames[2].Y);
    try std.testing.expectEqual(@as(i64, 4_000_000), spec.duration_ticks);
}

test "ScrollingAnimationMode / ScrollingSnapPointsMode are i32 by value" {
    try std.testing.expectEqual(@as(i32, 0), gen.ScrollingAnimationMode.Disabled);
    try std.testing.expectEqual(@as(i32, 1), gen.ScrollingAnimationMode.Enabled);
    try std.testing.expectEqual(@as(i32, 2), gen.ScrollingAnimationMode.Auto);
    try std.testing.expectEqual(@as(i32, 0), gen.ScrollingSnapPointsMode.Default);
    try std.testing.expectEqual(@as(i32, 1), gen.ScrollingSnapPointsMode.Ignore);
}

test "customize(null) soft-skips; AddScrollVelocity on empty RefSlot no-ops" {
    const spec: KeyframeSpec = .{};
    try std.testing.expect(!customize(null, spec));
    var slot = ir.RefSlot{};
    try addScrollVelocity(&slot, .{ .X = 0, .Y = 100 }, .{});
}

const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;

const ir = @import("ir.zig");

fn queryInterface(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type) !abi.ComPtr(Vtbl) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(Vtbl).init(out, abi.currentThreadId());
}

pub fn zoomToFactor(ref: *ir.RefSlot, factor: f32) !void {
    const obj = ref.obj orelse return;
    var sv = queryInterface(obj, &gen.IID_IScrollViewer, gen.IScrollViewer_Vtbl) catch return;
    defer sv.deinit();
    try abi.check(sv.vtbl.ZoomToFactor(sv.ptr, factor));
}

test "unmounted / null RefSlot is a soft no-op for zoomToFactor" {
    var slot = ir.RefSlot{};
    try zoomToFactor(&slot, 1.5);
    try zoomToFactor(&slot, 0);
}

test "IScrollViewer IID byte guard (ZoomToFactor owner, pinned WinMD)" {
    const b = std.mem.asBytes(&gen.IID_IScrollViewer);
    try std.testing.expectEqual(@as(u8, 0x2e), b[0]);
    try std.testing.expectEqual(@as(u8, 0x8c), b[1]);
    try std.testing.expectEqual(@as(u8, 0xc2), b[2]);
    try std.testing.expectEqual(@as(u8, 0x1d), b[3]);
    try std.testing.expectEqual(@as(u8, 0x46), b[15]);
}

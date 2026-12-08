const std = @import("std");

const zigwinui_reactor = @import("zig_winui_reactor");

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw = std.Io.File.Writer.init(.stdout(), init.io, &buf);
    const out = &fw.interface;

    try out.print("zigwinui-reactor — code-first WinUI 3 for Zig\n", .{});
    try out.print("  Windows App SDK pin : {s}\n", .{zigwinui_reactor.WINAPPSDK_VERSION});
    try out.print("  generated bindings  : {d} WinMD inputs\n", .{zigwinui_reactor.generated.WINMD_INPUTS.len});
    try out.print("  status              : M0-M6 end-to-end loop + self-contained deploy verified (not full WinUI coverage)\n", .{});
    try out.print("  build               : zig build test / stage / counter\n", .{});
    try out.print("  self-contained      : zig build -Dself-contained=true stage\n", .{});
    try out.flush();
}

test "library version is pinned" {
    try std.testing.expectEqualStrings("2.6.5.0", zigwinui_reactor.WINAPPSDK_VERSION);
}

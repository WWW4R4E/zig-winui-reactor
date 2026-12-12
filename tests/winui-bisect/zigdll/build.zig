const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const win32_mod = b.dependency("win32", .{}).module("win32");
    const wr_mod = b.dependency("zig_winrt", .{}).module("zig_winrt");
    const zw_mod = b.dependency("zig_winui", .{}).module("zig_winui");

    const lib = b.addLibrary(.{
        .name = "zig_swaps",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/swaps.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "win32", .module = win32_mod },
                .{ .name = "zig_winrt", .module = wr_mod },
                .{ .name = "zig_winui", .module = zw_mod },
            },
        }),
        .linkage = .dynamic,
    });
    b.installArtifact(lib);
}

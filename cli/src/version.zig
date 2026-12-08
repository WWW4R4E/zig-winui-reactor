const std = @import("std");

pub const ZW_VERSION = "0.1.0";

pub const repo_owner = "WWW4R4E";
pub const repo_name = "zig-winui-reactor";
pub const repo_url = "https://github.com/WWW4R4E/zig-winui-reactor.git";

pub const releases_api = "https://api.github.com/repos/WWW4R4E/zig-winui-reactor/releases/latest";

pub const asset_fmt = "zw-{s}-x86_64-windows.exe";

pub fn tagForVersion(a: std.mem.Allocator, version: []const u8) ![]const u8 {
    return std.fmt.allocPrint(a, "v{s}", .{version});
}

pub fn compareVersions(a: []const u8, b: []const u8) i8 {
    var ia = std.mem.splitScalar(u8, a, '.');
    var ib = std.mem.splitScalar(u8, b, '.');
    while (true) {
        const sa = ia.next();
        const sb = ib.next();
        if (sa == null and sb == null) return 0;
        const na = std.fmt.parseInt(u64, sa orelse "0", 10) catch 0;
        const nb = std.fmt.parseInt(u64, sb orelse "0", 10) catch 0;
        if (na < nb) return -1;
        if (na > nb) return 1;
    }
}

test "compareVersions" {
    try std.testing.expectEqual(@as(i8, 0), compareVersions("0.1.0", "0.1.0"));
    try std.testing.expect(compareVersions("0.2.0", "0.1.0") > 0);
    try std.testing.expect(compareVersions("0.1.0", "0.2.0") < 0);
}

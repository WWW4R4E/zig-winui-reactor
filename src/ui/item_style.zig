const std = @import("std");

pub fn validateKey(key: []const u8) !void {
    if (key.len == 0) return error.EmptyStyleKey;
    for (key) |c| switch (c) {
        'a'...'z', 'A'...'Z', '0'...'9', '_', '.', ':', '-' => {},
        else => return error.InvalidStyleKey,
    };
}

pub fn validateTargetType(target_type: []const u8) !void {
    if (target_type.len == 0) return error.EmptyTargetType;
    for (target_type) |c| switch (c) {
        'a'...'z', 'A'...'Z', '0'...'9', '_', '.' => {},
        ':' => {},
        else => return error.InvalidTargetType,
    };
}

pub fn buildXaml(a: std.mem.Allocator, target_type: []const u8, key: []const u8, prefixed: bool) ![]u8 {
    try validateTargetType(target_type);
    try validateKey(key);
    var out: std.ArrayListUnmanaged(u8) = .empty;
    errdefer out.deinit(a);
    try out.appendSlice(a, "<Style xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation'");
    try out.appendSlice(a, " xmlns:controls='using:Microsoft.UI.Xaml.Controls'");
    try out.appendSlice(a, " BasedOn='{StaticResource ");
    try out.appendSlice(a, key);
    try out.appendSlice(a, "}' TargetType='");
    if (prefixed) try out.appendSlice(a, "controls:");
    try out.appendSlice(a, target_type);
    try out.appendSlice(a, "'/>");
    return out.toOwnedSlice(a);
}

pub fn mixKey(h0: u64, key: ?[]const u8) u64 {
    if (key) |k| {
        var h = (h0 ^ 0xA57F_1E00_5354_4C45) *% 0x100000001b3;
        h = (h ^ std.hash.Wyhash.hash(0, k)) *% 0x100000001b3;
        return h;
    }
    return (h0 ^ 0x5A5A_0000_4E4F_4E45) *% 0x100000001b3;
}

test "buildXaml emits a BasedOn Style with the optional controls prefix" {
    const prefixed = try buildXaml(std.testing.allocator, "SelectorBarItem", "MyItemStyle", true);
    defer std.testing.allocator.free(prefixed);
    try std.testing.expectEqualStrings(
        "<Style xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation' xmlns:controls='using:Microsoft.UI.Xaml.Controls' BasedOn='{StaticResource MyItemStyle}' TargetType='controls:SelectorBarItem'/>",
        prefixed,
    );
    const bare = try buildXaml(std.testing.allocator, "MenuFlyoutItem", "MyItemStyle", false);
    defer std.testing.allocator.free(bare);
    try std.testing.expect(std.mem.indexOf(u8, bare, "TargetType='MenuFlyoutItem'") != null);
    try std.testing.expect(std.mem.indexOf(u8, bare, "TargetType='controls:") == null);
}

test "buildXaml rejects keys and target types that could break XAML" {
    try std.testing.expectError(error.InvalidStyleKey, validateKey("a'b"));
    try std.testing.expectError(error.InvalidStyleKey, validateKey("{StaticResource X}"));
    try std.testing.expectError(error.EmptyStyleKey, validateKey(""));
    try std.testing.expectError(error.InvalidTargetType, validateTargetType("A B"));
}

test "mixKey distinguishes absent, present, and changed keys" {
    const none = mixKey(0x1234, null);
    const a = mixKey(0x1234, "StyleA");
    const b = mixKey(0x1234, "StyleB");
    try std.testing.expect(none != a);
    try std.testing.expect(a != b);
    try std.testing.expectEqual(a, mixKey(0x1234, "StyleA"));
}

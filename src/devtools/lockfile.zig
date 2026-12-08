const std = @import("std");

pub const lock_name = "zigwinui-reactor-devtools.json";

pub const Info = struct {
    endpoint: []const u8,
    token: []const u8,
    build_tag: []const u8,
};

fn lockPath(a: std.mem.Allocator, environ: *const std.process.Environ.Map) ![]u8 {
    const temp = environ.get("TEMP") orelse environ.get("TMP") orelse ".";
    return std.fmt.allocPrint(a, "{s}/{s}", .{ temp, lock_name });
}

pub fn write(
    a: std.mem.Allocator,
    io: std.Io,
    environ: *const std.process.Environ.Map,
    info: Info,
) !void {
    const path = try lockPath(a, environ);
    var root = try std.json.ObjectMap.init(a, &.{}, &.{});
    try root.put(a, "endpoint", .{ .string = try a.dupe(u8, info.endpoint) });
    try root.put(a, "token", .{ .string = try a.dupe(u8, info.token) });
    try root.put(a, "build_tag", .{ .string = try a.dupe(u8, info.build_tag) });
    var out: std.Io.Writer.Allocating = .init(a);
    try std.json.Stringify.value(@as(std.json.Value, .{ .object = root }), .{ .whitespace = .indent_2 }, &out.writer);
    try std.Io.Dir.cwd().writeFile(io, .{ .sub_path = path, .data = out.written() });
}

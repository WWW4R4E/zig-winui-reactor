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

pub fn read(
    a: std.mem.Allocator,
    io: std.Io,
    environ: *const std.process.Environ.Map,
) !Info {
    const path = try lockPath(a, environ);
    const bytes = try std.Io.Dir.cwd().readFileAlloc(io, path, a, std.Io.Limit.limited(64 * 1024));
    const parsed = try std.json.parseFromSliceLeaky(std.json.Value, a, bytes, .{ .allocate = .alloc_always });
    if (parsed != .object) return error.InvalidLockfile;
    const obj = parsed.object;
    return .{
        .endpoint = (obj.get("endpoint") orelse return error.InvalidLockfile).string,
        .token = (obj.get("token") orelse return error.InvalidLockfile).string,
        .build_tag = if (obj.get("build_tag")) |v| v.string else "unknown",
    };
}

const std = @import("std");

pub const PlatformError = error{
    SelfReplaceFailed,
    SpawnFailed,
};

pub fn selfPath(io: std.Io, a: std.mem.Allocator) ![:0]u8 {
    return std.process.executablePathAlloc(io, a);
}

pub fn replaceSelf(
    io: std.Io,
    a: std.mem.Allocator,
    self_path: []const u8,
    new_path: []const u8,
) !void {
    const backup = try std.fmt.allocPrint(a, "{s}.old", .{self_path});
    std.Io.Dir.renameAbsolute(self_path, backup, io) catch |e| {
        std.debug.print("zw: cannot rename running exe aside: {s}\n", .{@errorName(e)});
        return error.SelfReplaceFailed;
    };
    std.Io.Dir.renameAbsolute(new_path, self_path, io) catch |e| {
        std.Io.Dir.renameAbsolute(backup, self_path, io) catch {};
        std.debug.print("zw: cannot move new exe into place: {s}\n", .{@errorName(e)});
        return error.SelfReplaceFailed;
    };
    std.Io.Dir.deleteFileAbsolute(io, backup) catch {};
}

pub const SpawnResult = struct {
    term: std.process.Child.Term,
    stdout: []u8,
    stderr: []u8,
};

pub fn runCommand(
    a: std.mem.Allocator,
    io: std.Io,
    argv: []const []const u8,
    cwd: ?[]const u8,
) !SpawnResult {
    const r = std.process.run(a, io, .{
        .argv = argv,
        .cwd = if (cwd) |c| .{ .path = c } else .inherit,
        .create_no_window = true,
    }) catch |e| {
        std.debug.print("zw: failed to run {s}: {s}\n", .{ argv[0], @errorName(e) });
        return error.SpawnFailed;
    };
    return .{ .term = r.term, .stdout = r.stdout, .stderr = r.stderr };
}

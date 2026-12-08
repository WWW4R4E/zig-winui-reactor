const std = @import("std");

const lockfile = @import("lockfile.zig");
const server = @import("server.zig");

const usage =
    \\usage:
    \\  zw devtools run [path]        build with -Ddevtools=true, launch app, print MCP endpoint
    \\  zw devtools serve [--app N]    legacy standalone spike server (no in-app tools)
    \\  zw devtools endpoint          print discovered MCP endpoint
    \\  zw devtools list              list MCP tools
    \\  zw devtools call <name> [k=v]  call a tool (e.g. click selector=Increment)
    \\
;

fn printUsage(out: *std.Io.Writer) !void {
    try out.writeAll(usage);
}

fn runApp(
    a: std.mem.Allocator,
    io: std.Io,
    out: *std.Io.Writer,
    environ: *const std.process.Environ.Map,
    args: []const []const u8,
) !void {
    const path: []const u8 = if (args.len > 0 and args[0].len > 0) args[0] else ".";
    const lock_path = lockfile.lock_name;
    std.Io.Dir.cwd().deleteFile(io, lock_path) catch {};

    const build_argv = [_][]const u8{ "zig", "build", "-Ddevtools=true", "run" };
    var child = try std.process.spawn(io, .{
        .argv = &build_argv,
        .cwd = .{ .path = path },
        .stdin = .ignore,
        .stdout = .inherit,
        .stderr = .inherit,
    });
    defer child.kill(io);

    const wait_ns: u64 = 90 * std.time.ns_per_s;
    const start = std.Io.Timestamp.now(io, .real);
    var info: ?lockfile.Info = null;
    while (true) {
        const now = std.Io.Timestamp.now(io, .real);
        if (@as(u128, @intCast(now.nanoseconds - start.nanoseconds)) > wait_ns) break;
        info = lockfile.read(a, io, environ) catch null;
        if (info != null) break;
        io.sleep(std.Io.Duration.fromNanoseconds(250 * std.time.ns_per_ms), .awake) catch {};
    }
    if (info) |i| {
        try out.print("[devtools] ready (build {s})\nMCP_ENDPOINT={s}\n", .{ i.build_tag, i.endpoint });
        try out.flush();
    } else {
        try out.writeAll("zw devtools: timed out waiting for the app lockfile\n");
        try out.flush();
    }
    _ = child.wait(io) catch {};
}

fn nextId(io: std.Io) u32 {
    const ts = std.Io.Timestamp.now(io, .real);
    return @truncate(@as(u64, @truncate(@as(u96, @bitCast(ts.nanoseconds)))) & 0x7fffffff);
}

fn rpc(a: std.mem.Allocator, io: std.Io, environ: *const std.process.Environ.Map, payload: []const u8) ![]u8 {
    const info = try lockfile.read(a, io, environ);
    const auth = try std.fmt.allocPrint(a, "Bearer {s}", .{info.token});
    var response: std.Io.Writer.Allocating = .init(a);
    var client: std.http.Client = .{ .allocator = a, .io = io };
    defer client.deinit();
    const result = try client.fetch(.{
        .location = .{ .url = info.endpoint },
        .method = .POST,
        .payload = payload,
        .response_writer = &response.writer,
        .extra_headers = &.{
            .{ .name = "authorization", .value = auth },
            .{ .name = "content-type", .value = "application/json" },
        },
    });
    if (result.status != .ok) return error.RpcFailed;
    return response.written();
}

pub fn run(
    a: std.mem.Allocator,
    io: std.Io,
    out: *std.Io.Writer,
    environ: *const std.process.Environ.Map,
    args: []const []const u8,
) !void {
    if (args.len == 0) {
        try printUsage(out);
        return;
    }
    const verb = args[0];

    if (std.mem.eql(u8, verb, "run")) {
        try runApp(a, io, out, environ, args[1..]);
        return;
    }

    if (std.mem.eql(u8, verb, "serve")) {
        var app: []const u8 = "";
        var i: usize = 1;
        while (i < args.len) : (i += 1) {
            if (std.mem.eql(u8, args[i], "--app") or std.mem.eql(u8, args[i], "-a")) {
                if (i + 1 >= args.len) {
                    try out.writeAll("zw devtools: --app needs a value\n");
                    return;
                }
                i += 1;
                app = args[i];
            } else if (std.mem.startsWith(u8, args[i], "--app=")) {
                app = args[i][6..];
            } else {
                try out.print("zw devtools: unknown serve option '{s}'\n", .{args[i]});
                return;
            }
        }
        try server.run(.{ .io = io, .allocator = a, .environ = environ, .stdout = out, .app = app });
        return;
    }

    if (std.mem.eql(u8, verb, "endpoint")) {
        const info = try lockfile.read(a, io, environ);
        try out.print("{s}\n", .{info.endpoint});
        return;
    }

    if (std.mem.eql(u8, verb, "list")) {
        const payload = try std.fmt.allocPrint(a, "{{\"jsonrpc\":\"2.0\",\"id\":{d},\"method\":\"tools/list\"}}", .{nextId(io)});
        const response = rpc(a, io, environ, payload) catch |e| {
            try out.print("zw devtools: list failed: {s} (is `zw devtools serve` running?)\n", .{@errorName(e)});
            return;
        };
        try out.writeAll(response);
        try out.writeAll("\n");
        return;
    }

    if (std.mem.eql(u8, verb, "call")) {
        if (args.len < 2) {
            try out.writeAll("zw devtools: call needs a tool name\n");
            try printUsage(out);
            return;
        }
        const tool = args[1];
        var args_json: std.Io.Writer.Allocating = .init(a);
        try args_json.writer.writeAll("{");
        var first = true;
        for (args[2..]) |kv| {
            const eq = std.mem.indexOfScalar(u8, kv, '=') orelse continue;
            const key = kv[0..eq];
            const value = kv[eq + 1 ..];
            if (!first) try args_json.writer.writeAll(",");
            first = false;
            try args_json.writer.print("\"{s}\":\"{s}\"", .{ key, value });
        }
        try args_json.writer.writeAll("}");
        const payload = try std.fmt.allocPrint(a, "{{\"jsonrpc\":\"2.0\",\"id\":{d},\"method\":\"tools/call\",\"params\":{{\"name\":\"{s}\",\"arguments\":{s}}}}}", .{ nextId(io), tool, args_json.written() });
        const response = rpc(a, io, environ, payload) catch |e| {
            try out.print("zw devtools: call failed: {s} (is `zw devtools serve` running?)\n", .{@errorName(e)});
            return;
        };
        try out.writeAll(response);
        try out.writeAll("\n");
        return;
    }

    try out.print("zw devtools: unknown verb '{s}'\n", .{verb});
    try printUsage(out);
}

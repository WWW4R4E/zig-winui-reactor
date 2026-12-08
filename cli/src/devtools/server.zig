const std = @import("std");

const lockfile = @import("lockfile.zig");
const mcp = @import("mcp.zig");

pub const Options = struct {
    io: std.Io,
    allocator: std.mem.Allocator,
    environ: *const std.process.Environ.Map,
    stdout: *std.Io.Writer,
    port_base: u16 = 54931,
    ports_to_try: u16 = 16,
    app: []const u8 = "",
};

fn makeToken(a: std.mem.Allocator, io: std.Io) ![]u8 {
    const ts = std.Io.Timestamp.now(io, .real);
    var prng = std.Random.DefaultPrng.init(@as(u64, @truncate(@as(u96, @bitCast(ts.nanoseconds)))));
    const bits = prng.random().int(u64);
    return std.fmt.allocPrint(a, "{x:0>16}", .{bits});
}

const Bound = struct {
    server: std.Io.net.Server,
    port: u16,
};

fn bindLoopback(opts: Options) !Bound {
    var port = opts.port_base;
    var tries: u16 = 0;
    while (tries < opts.ports_to_try) : (tries += 1) {
        var addr = std.Io.net.IpAddress.parse("127.0.0.1", port) catch unreachable;
        const server = addr.listen(opts.io, .{}) catch {
            port += 1;
            continue;
        };
        return .{ .server = server, .port = port };
    }
    return error.NoFreePort;
}

fn authorized(request: *const std.http.Server.Request, token: []const u8) bool {
    var it = request.iterateHeaders();
    while (it.next()) |header| {
        if (std.ascii.eqlIgnoreCase(header.name, "authorization")) {
            const expected = std.fmt.allocPrint(std.heap.page_allocator, "Bearer {s}", .{token}) catch return false;
            defer std.heap.page_allocator.free(expected);
            return std.mem.eql(u8, header.value, expected);
        }
    }
    return false;
}

fn handleConnection(opts: Options, stream_ptr: *std.Io.net.Stream, token: []const u8, ctx: mcp.Context) void {
    var read_buf: [8192]u8 = undefined;
    var write_buf: [8192]u8 = undefined;
    var reader = stream_ptr.reader(opts.io, &read_buf);
    var writer = stream_ptr.writer(opts.io, &write_buf);
    var server = std.http.Server.init(&reader.interface, &writer.interface);

    while (true) {
        var request = server.receiveHead() catch return;
        const okay_method = request.head.method == .POST;
        const okay_target = std.mem.eql(u8, request.head.target, "/mcp");
        const okay_auth = authorized(&request, token);
        if (!okay_method or !okay_target or !okay_auth) {
            const status: std.http.Status = if (!okay_auth) .unauthorized else if (!okay_target) .not_found else .method_not_allowed;
            request.respond("", .{ .status = status, .keep_alive = false }) catch return;
            return;
        }

        var body_reader = request.readerExpectNone(&.{});
        const body = body_reader.allocRemaining(opts.allocator, std.Io.Limit.limited(64 * 1024)) catch {
            request.respond("", .{ .status = .bad_request, .keep_alive = false }) catch return;
            return;
        };
        defer opts.allocator.free(body);

        const response = mcp.handle(opts.allocator, ctx, body) catch {
            request.respond("", .{ .status = .internal_server_error, .keep_alive = false }) catch return;
            return;
        };
        defer opts.allocator.free(response);

        if (response.len == 0) {
            request.respond("", .{ .status = .accepted }) catch return;
            continue;
        }
        request.respond(response, .{
            .extra_headers = &.{.{ .name = "content-type", .value = "application/json" }},
        }) catch return;
    }
}

pub fn run(opts: Options) !void {
    var bound = try bindLoopback(opts);
    defer bound.server.deinit(opts.io);

    const token = try makeToken(opts.allocator, opts.io);
    defer opts.allocator.free(token);

    const endpoint = try std.fmt.allocPrint(opts.allocator, "http://127.0.0.1:{d}/mcp", .{bound.port});
    defer opts.allocator.free(endpoint);

    try lockfile.write(opts.allocator, opts.io, opts.environ, .{
        .endpoint = endpoint,
        .token = token,
        .build_tag = "spike",
    });

    try opts.stdout.print("devtools ready (build spike)\nMCP_ENDPOINT={s}\nMCP_PORT={d}\n", .{ endpoint, bound.port });
    try opts.stdout.flush();

    const ctx = mcp.Context{ .io = opts.io, .app = opts.app, .build_tag = "spike" };
    while (true) {
        var stream = bound.server.accept(opts.io) catch |e| {
            try opts.stdout.print("devtools: accept failed: {s}\n", .{@errorName(e)});
            continue;
        };
        handleConnection(opts, &stream, token, ctx);
        stream.close(opts.io);
    }
}

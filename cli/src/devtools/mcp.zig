const std = @import("std");

pub const server_name = "zigwinui-reactor-devtools";
pub const server_version = "0.1.0";
pub const protocol_version = "2024-11-05";

pub const Context = struct {
    io: ?std.Io = null,
    app: []const u8 = "",
    pid: i32 = 0,
    build_tag: []const u8 = "spike",
};

fn putStr(a: std.mem.Allocator, obj: *std.json.ObjectMap, key: []const u8, value: []const u8) !void {
    try obj.put(a, key, .{ .string = try a.dupe(u8, value) });
}

fn stringify(a: std.mem.Allocator, value: std.json.Value) ![]u8 {
    var out: std.Io.Writer.Allocating = .init(a);
    try std.json.Stringify.value(value, .{}, &out.writer);
    return out.written();
}

fn errorResponse(a: std.mem.Allocator, id: ?std.json.Value, code: i64, message: []const u8) ![]u8 {
    var root = try std.json.ObjectMap.init(a, &.{}, &.{});
    try putStr(a, &root, "jsonrpc", "2.0");
    if (id) |v| try root.put(a, "id", v);
    var err = try std.json.ObjectMap.init(a, &.{}, &.{});
    try err.put(a, "code", .{ .integer = code });
    try putStr(a, &err, "message", message);
    try root.put(a, "error", .{ .object = err });
    return stringify(a, .{ .object = root });
}

fn okResponse(a: std.mem.Allocator, id: std.json.Value, result: std.json.Value) ![]u8 {
    var root = try std.json.ObjectMap.init(a, &.{}, &.{});
    try putStr(a, &root, "jsonrpc", "2.0");
    try root.put(a, "id", id);
    try root.put(a, "result", result);
    return stringify(a, .{ .object = root });
}

fn getString(obj: std.json.ObjectMap, key: []const u8) ?[]const u8 {
    const v = obj.get(key) orelse return null;
    return switch (v) {
        .string => |s| s,
        else => null,
    };
}

fn textResult(a: std.mem.Allocator, text: []const u8, is_error: bool) !std.json.Value {
    var arr = std.json.Array.init(a);
    var item = try std.json.ObjectMap.init(a, &.{}, &.{});
    try putStr(a, &item, "type", "text");
    try putStr(a, &item, "text", text);
    try arr.append(.{ .object = item });
    var result = try std.json.ObjectMap.init(a, &.{}, &.{});
    try result.put(a, "content", .{ .array = arr });
    try result.put(a, "isError", .{ .bool = is_error });
    return .{ .object = result };
}

const WinappResult = struct {
    term: std.process.Child.Term,
    stdout: []u8,
    stderr: []u8,
};

fn runWinapp(a: std.mem.Allocator, io: std.Io, argv: []const []const u8) !WinappResult {
    const result = try std.process.run(a, io, .{
        .argv = argv,
        .stdout_limit = std.Io.Limit.limited(4 * 1024 * 1024),
        .stderr_limit = std.Io.Limit.limited(64 * 1024),
    });
    return .{ .term = result.term, .stdout = result.stdout, .stderr = result.stderr };
}

fn describeTerm(t: std.process.Child.Term) []const u8 {
    return switch (t) {
        .exited => |code| switch (code) {
            0 => "ok",
            else => "nonzero exit",
        },
        else => "abnormal termination",
    };
}

fn commandLine(a: std.mem.Allocator, argv: []const []const u8) ![]u8 {
    var out: std.Io.Writer.Allocating = .init(a);
    for (argv, 0..) |arg, i| {
        if (i != 0) try out.writer.writeAll(" ");
        try out.writer.writeAll(arg);
    }
    return out.written();
}

fn toolError(a: std.mem.Allocator, id: std.json.Value, message: []const u8) ![]u8 {
    return okResponse(a, id, try textResult(a, message, true));
}

pub fn handle(a: std.mem.Allocator, ctx: Context, body: []const u8) ![]u8 {
    const parsed = std.json.parseFromSliceLeaky(std.json.Value, a, body, .{}) catch {
        return errorResponse(a, null, -32700, "Parse error");
    };
    if (parsed != .object) return errorResponse(a, null, -32600, "Invalid Request");
    const obj = parsed.object;

    const id = obj.get("id");
    if (id == null) return a.dupe(u8, "");
    const method = getString(obj, "method") orelse
        return errorResponse(a, id, -32600, "Invalid Request");

    var result = try std.json.ObjectMap.init(a, &.{}, &.{});

    if (std.mem.eql(u8, method, "initialize")) {
        try putStr(a, &result, "protocolVersion", protocol_version);
        var caps = try std.json.ObjectMap.init(a, &.{}, &.{});
        var tool_cap = try std.json.ObjectMap.init(a, &.{}, &.{});
        try tool_cap.put(a, "listChanged", .{ .bool = false });
        try caps.put(a, "tools", .{ .object = tool_cap });
        try result.put(a, "capabilities", .{ .object = caps });
        var info = try std.json.ObjectMap.init(a, &.{}, &.{});
        try putStr(a, &info, "name", server_name);
        try putStr(a, &info, "version", server_version);
        try result.put(a, "serverInfo", .{ .object = info });
    } else if (std.mem.eql(u8, method, "ping")) {} else if (std.mem.eql(u8, method, "tools/list")) {
        var arr = std.json.Array.init(a);
        const tools = [_]struct { name: []const u8, desc: []const u8 }{
            .{ .name = "version", .desc = "Report devtools server version and build tag" },
            .{ .name = "tree", .desc = "Dump the running app's UIA tree via winapp ui inspect" },
            .{ .name = "click", .desc = "Invoke an element by selector via winapp ui invoke" },
        };
        for (tools) |t| {
            var tool = try std.json.ObjectMap.init(a, &.{}, &.{});
            try putStr(a, &tool, "name", t.name);
            try putStr(a, &tool, "description", t.desc);
            if (std.mem.eql(u8, t.name, "click")) {
                var schema = try std.json.ObjectMap.init(a, &.{}, &.{});
                try putStr(a, &schema, "type", "object");
                var props = try std.json.ObjectMap.init(a, &.{}, &.{});
                var sel = try std.json.ObjectMap.init(a, &.{}, &.{});
                try putStr(a, &sel, "type", "string");
                try putStr(a, &sel, "description", "UIA label / AutomationId / slug");
                try props.put(a, "selector", .{ .object = sel });
                try schema.put(a, "properties", .{ .object = props });
                var required = std.json.Array.init(a);
                try required.append(.{ .string = "selector" });
                try schema.put(a, "required", .{ .array = required });
                try tool.put(a, "inputSchema", .{ .object = schema });
            }
            try arr.append(.{ .object = tool });
        }
        try result.put(a, "tools", .{ .array = arr });
    } else if (std.mem.eql(u8, method, "tools/call")) {
        const params_value = obj.get("params") orelse
            return errorResponse(a, id, -32602, "Invalid params");
        if (params_value != .object) return errorResponse(a, id, -32602, "Invalid params");
        const name = getString(params_value.object, "name") orelse
            return errorResponse(a, id, -32602, "Invalid params");
        const arguments: ?std.json.ObjectMap = if (params_value.object.get("arguments")) |v| switch (v) {
            .object => |o| o,
            else => null,
        } else null;

        if (std.mem.eql(u8, name, "version")) {
            const text = try std.fmt.allocPrint(
                a,
                "{s} {s}\nprotocol: {s}\nbuild: {s}\npid: {d}\napp: {s}\n",
                .{ server_name, server_version, protocol_version, ctx.build_tag, ctx.pid, ctx.app },
            );
            return okResponse(a, id.?, try textResult(a, text, false));
        }

        if (std.mem.eql(u8, name, "tree") or std.mem.eql(u8, name, "click")) {
            const io = ctx.io orelse return toolError(a, id.?, "server has no Io context");
            if (ctx.app.len == 0) return toolError(a, id.?, "no target app: start serve with --app <name>");

            var argv: std.ArrayList([]const u8) = .empty;
            try argv.append(a, "winapp");
            try argv.append(a, "ui");
            try argv.append(a, if (std.mem.eql(u8, name, "tree")) "inspect" else "invoke");

            if (arguments) |args_obj| {
                if (getString(args_obj, "selector")) |selector| {
                    if (selector.len > 0) try argv.append(a, selector);
                }
            }
            try argv.append(a, "-a");
            try argv.append(a, ctx.app);
            try argv.append(a, "--json");

            const cmdline = try commandLine(a, argv.items);
            const r = runWinapp(a, io, argv.items) catch |e| {
                const msg = try std.fmt.allocPrint(a, "winapp spawn failed: {s}\ncommand: {s}", .{ @errorName(e), cmdline });
                return toolError(a, id.?, msg);
            };
            defer a.free(r.stdout);
            defer a.free(r.stderr);
            if (!r.term.success()) {
                const msg = try std.fmt.allocPrint(a, "winapp ui failed: {s}\ncommand: {s}\nstderr: {s}\nstdout: {s}", .{ describeTerm(r.term), cmdline, r.stderr, r.stdout });
                return toolError(a, id.?, msg);
            }
            return okResponse(a, id.?, try textResult(a, r.stdout, false));
        }

        return errorResponse(a, id, -32602, "Unknown tool");
    } else {
        return errorResponse(a, id, -32601, "Method not found");
    }

    return okResponse(a, id.?, .{ .object = result });
}

test "initialize returns protocol and server info" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const response = try handle(a, .{}, "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"initialize\"}");
    try std.testing.expect(std.mem.indexOf(u8, response, protocol_version) != null);
    try std.testing.expect(std.mem.indexOf(u8, response, server_name) != null);
}

test "tools/list reports tree and click" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const response = try handle(a, .{}, "{\"jsonrpc\":\"2.0\",\"id\":2,\"method\":\"tools/list\"}");
    try std.testing.expect(std.mem.indexOf(u8, response, "\"tree\"") != null);
    try std.testing.expect(std.mem.indexOf(u8, response, "\"click\"") != null);
}

test "tools/call version returns text content" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const response = try handle(a, .{ .build_tag = "test-build" }, "{\"jsonrpc\":\"2.0\",\"id\":3,\"method\":\"tools/call\",\"params\":{\"name\":\"version\"}}");
    try std.testing.expect(std.mem.indexOf(u8, response, "test-build") != null);
    try std.testing.expect(std.mem.indexOf(u8, response, "\"isError\":false") != null);
}

test "tree without app is a tool error, not a transport failure" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const response = try handle(a, .{}, "{\"jsonrpc\":\"2.0\",\"id\":4,\"method\":\"tools/call\",\"params\":{\"name\":\"tree\"}}");
    try std.testing.expect(std.mem.indexOf(u8, response, "\"isError\":true") != null);
}

test "unknown method is a JSON-RPC error" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const response = try handle(a, .{}, "{\"jsonrpc\":\"2.0\",\"id\":5,\"method\":\"nope\"}");
    try std.testing.expect(std.mem.indexOf(u8, response, "-32601") != null);
}

test "malformed JSON is a parse error" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const response = try handle(a, .{}, "not json");
    try std.testing.expect(std.mem.indexOf(u8, response, "-32700") != null);
}

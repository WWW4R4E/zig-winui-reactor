const std = @import("std");

const bridge = @import("bridge.zig");

pub const server_name = "zigwinui-reactor-devtools";
pub const server_version = "0.1.0";
pub const protocol_version = "2024-11-05";

pub const AppInfo = struct {
    hwnd: usize,
    title: []const u8,
    tag: []const u8,
};

pub const Context = struct {
    io: std.Io,
    app: AppInfo,
    bridge: ?*bridge.Bridge = null,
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

fn toolError(a: std.mem.Allocator, id: std.json.Value, message: []const u8) ![]u8 {
    return okResponse(a, id, try textResult(a, message, true));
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

fn commandLine(a: std.mem.Allocator, argv: []const []const u8) ![]u8 {
    var out: std.Io.Writer.Allocating = .init(a);
    for (argv, 0..) |arg, i| {
        if (i != 0) try out.writer.writeAll(" ");
        try out.writer.writeAll(arg);
    }
    return out.written();
}

fn versionText(a: std.mem.Allocator, ctx: Context) ![]u8 {
    return std.fmt.allocPrint(
        a,
        "{s} {s}\nprotocol: {s}\nmode: in-app\ntag: {s}\ntitle: {s}\nhwnd: {d}\n",
        .{ server_name, server_version, protocol_version, ctx.app.tag, ctx.app.title, ctx.app.hwnd },
    );
}

fn windowsJson(a: std.mem.Allocator, ctx: Context) ![]u8 {
    var w = try std.json.ObjectMap.init(a, &.{}, &.{});
    try putStr(a, &w, "id", "main");
    try putStr(a, &w, "title", ctx.app.title);
    try w.put(a, "hwnd", .{ .integer = @intCast(ctx.app.hwnd) });
    var arr = std.json.Array.init(a);
    try arr.append(.{ .object = w });
    var root = try std.json.ObjectMap.init(a, &.{}, &.{});
    try root.put(a, "windows", .{ .array = arr });
    return stringify(a, .{ .object = root });
}

fn inProcessTree(a: std.mem.Allocator, ctx: Context, id: std.json.Value) ![]u8 {
    const br = ctx.bridge orelse return error.NoBridge;
    var req = bridge.Request{ .kind = .tree };
    br.submit(&req);
    if (req.err_msg) |e| return toolError(a, id, e);
    const text = req.result orelse return toolError(a, id, "no tree result");
    defer a.free(text);
    return okResponse(a, id, try textResult(a, text, false));
}

fn winappTool(
    a: std.mem.Allocator,
    ctx: Context,
    id: std.json.Value,
    name: []const u8,
    selector: ?[]const u8,
) ![]u8 {
    var argv: std.ArrayList([]const u8) = .empty;
    try argv.append(a, "winapp");
    try argv.append(a, "ui");
    try argv.append(a, if (std.mem.eql(u8, name, "tree")) "inspect" else "invoke");
    if (selector) |s| {
        if (s.len > 0) try argv.append(a, s);
    }
    const hwnd = try std.fmt.allocPrint(a, "{d}", .{ctx.app.hwnd});
    try argv.append(a, "-w");
    try argv.append(a, hwnd);
    try argv.append(a, "--json");

    const cmdline = try commandLine(a, argv.items);
    const r = runWinapp(a, ctx.io, argv.items) catch |e| {
        const msg = try std.fmt.allocPrint(a, "winapp spawn failed: {s}\ncommand: {s}", .{ @errorName(e), cmdline });
        return toolError(a, id, msg);
    };
    defer a.free(r.stdout);
    defer a.free(r.stderr);
    if (!r.term.success()) {
        const msg = try std.fmt.allocPrint(a, "winapp ui failed\ncommand: {s}\nstderr: {s}\nstdout: {s}", .{ cmdline, r.stderr, r.stdout });
        return toolError(a, id, msg);
    }
    return okResponse(a, id, try textResult(a, r.stdout, false));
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
        const tools = [_]struct { name: []const u8, desc: []const u8, backend: []const u8 }{
            .{ .name = "version", .desc = "Report in-app devtools server info", .backend = "in-process" },
            .{ .name = "windows", .desc = "List this process's top-level windows", .backend = "in-process" },
            .{ .name = "tree", .desc = "Dump the UIA tree via winapp (full tree, stable)", .backend = "winapp" },
            .{ .name = "tree-inproc", .desc = "EXPERIMENTAL: in-process root node only (VisualTreeHelper ABI issue)", .backend = "in-process/partial" },
            .{ .name = "click", .desc = "Invoke an element by selector (winapp backend)", .backend = "winapp" },
        };
        for (tools) |t| {
            var tool = try std.json.ObjectMap.init(a, &.{}, &.{});
            try putStr(a, &tool, "name", t.name);
            try putStr(a, &tool, "description", t.desc);
            try putStr(a, &tool, "backend", t.backend);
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
            const text = try versionText(a, ctx);
            return okResponse(a, id.?, try textResult(a, text, false));
        }
        if (std.mem.eql(u8, name, "windows")) {
            const text = try windowsJson(a, ctx);
            return okResponse(a, id.?, try textResult(a, text, false));
        }
        if (std.mem.eql(u8, name, "tree")) {
            return winappTool(a, ctx, id.?, name, null);
        }
        if (std.mem.eql(u8, name, "tree-inproc")) {
            if (ctx.bridge != null) return inProcessTree(a, ctx, id.?);
            return toolError(a, id.?, "no in-process bridge");
        }
        if (std.mem.eql(u8, name, "click")) {
            const selector: ?[]const u8 = if (arguments) |args_obj|
                getString(args_obj, "selector")
            else
                null;
            return winappTool(a, ctx, id.?, name, selector);
        }
        return errorResponse(a, id, -32602, "Unknown tool");
    } else {
        return errorResponse(a, id, -32601, "Method not found");
    }

    return okResponse(a, id.?, .{ .object = result });
}

test "in-process version tool reports mode" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const ctx = Context{ .io = undefined, .app = .{ .hwnd = 42, .title = "T", .tag = "gallery" } };
    const response = try handle(a, ctx, "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"tools/call\",\"params\":{\"name\":\"version\"}}");
    try std.testing.expect(std.mem.indexOf(u8, response, "in-app") != null);
    try std.testing.expect(std.mem.indexOf(u8, response, "gallery") != null);
}

test "in-process windows tool reports hwnd" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const ctx = Context{ .io = undefined, .app = .{ .hwnd = 42, .title = "T", .tag = "gallery" } };
    const response = try handle(a, ctx, "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"tools/call\",\"params\":{\"name\":\"windows\"}}");
    try std.testing.expect(std.mem.indexOf(u8, response, "hwnd") != null);
    try std.testing.expect(std.mem.indexOf(u8, response, "42") != null);
}

test "tools/list marks backend per tool" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const response = try handle(a, .{ .io = undefined, .app = .{ .hwnd = 0, .title = "", .tag = "" } }, "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"tools/list\"}");
    try std.testing.expect(std.mem.indexOf(u8, response, "in-process") != null);
    try std.testing.expect(std.mem.indexOf(u8, response, "winapp") != null);
}

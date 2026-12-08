const ThreadCtx = struct {
    opts: server.Options,
};

fn serverThread(raw: *anyopaque) void {
    const ctx: *ThreadCtx = @ptrCast(@alignCast(raw));
    server.run(ctx.opts) catch |e| {
        if (ctx.opts.stdout) |out| {
            out.print("devtools: server failed: {s}\n", .{@errorName(e)}) catch {};
            out.flush() catch {};
        }
    };
}

pub fn start(
    allocator: std.mem.Allocator,
    io: std.Io,
    environ: *const std.process.Environ.Map,
    br: ?*bridge.Bridge,
    hwnd: usize,
    title: []const u8,
    tag: []const u8,
    stdout: ?*std.Io.Writer,
) !void {
    const ctx = try allocator.create(ThreadCtx);
    ctx.* = .{
        .opts = .{
            .io = io,
            .allocator = allocator,
            .environ = environ,
            .stdout = stdout,
            .app = .{ .hwnd = hwnd, .title = title, .tag = tag },
            .bridge = br,
        },
    };
    const thread = std.Thread.spawn(.{}, serverThread, .{ctx}) catch |e| {
        allocator.destroy(ctx);
        return e;
    };
    thread.detach();
}

const std = @import("std");

const bridge = @import("bridge.zig");
const mcp = @import("mcp.zig");
pub const mcp_module = mcp;
const server = @import("server.zig");
pub const server_module = server;

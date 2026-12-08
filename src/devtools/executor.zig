const std = @import("std");

const bridge = @import("bridge.zig");
const uia = @import("uia.zig");

pub const Context = struct {
    allocator: std.mem.Allocator,
    root: *anyopaque,
};

fn nodeToJson(a: std.mem.Allocator, n: uia.Node) !std.json.Value {
    var o = try std.json.ObjectMap.init(a, &.{}, &.{});
    try o.put(a, "type", .{ .string = try a.dupe(u8, n.type_name) });
    try o.put(a, "name", .{ .string = try a.dupe(u8, n.name) });
    try o.put(a, "automationId", .{ .string = try a.dupe(u8, n.automation_id) });
    try o.put(a, "width", .{ .float = n.width });
    try o.put(a, "height", .{ .float = n.height });
    try o.put(a, "visibility", .{ .integer = n.visibility });
    try o.put(a, "childCount", .{ .integer = n.child_count });
    try o.put(a, "depth", .{ .integer = @intCast(n.depth) });
    return .{ .object = o };
}

pub fn execute(ctx_raw: *anyopaque, req: *bridge.Request) void {
    const ctx: *Context = @ptrCast(@alignCast(ctx_raw));
    const a = ctx.allocator;
    switch (req.kind) {
        .tree => {
            const nodes = uia.collectTree(a, ctx.root, req.max_depth) catch |e| {
                req.err_msg = @errorName(e);
                return;
            };
            var arr = std.json.Array.init(a);
            for (nodes) |n| arr.append(nodeToJson(a, n) catch continue) catch {};
            var root = std.json.ObjectMap.init(a, &.{}, &.{}) catch {
                req.err_msg = "oom";
                return;
            };
            root.put(a, "nodes", .{ .array = arr }) catch {
                req.err_msg = "oom";
                return;
            };
            root.put(a, "status", .{ .string = "partial" }) catch {};
            root.put(a, "note", .{ .string = "VisualTreeHelper.GetChildrenCount ABI issue: only root node available" }) catch {};
            var out: std.Io.Writer.Allocating = .init(a);
            std.json.Stringify.value(@as(std.json.Value, .{ .object = root }), .{}, &out.writer) catch {
                req.err_msg = "stringify failed";
                return;
            };
            req.result = out.written();
        },
        .click => {
            req.err_msg = "click in-process not implemented yet; use the winapp backend";
        },
    }
}

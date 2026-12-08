const std = @import("std");

const dispatcher_mod = @import("../runtime/dispatcher.zig");

pub const Request = struct {
    kind: enum { tree, click },
    selector: ?[]const u8 = null,
    max_depth: usize = 4,
    done: bool = false,
    result: ?[]u8 = null,
    err_msg: ?[]const u8 = null,
};

pub const Bridge = struct {
    io: std.Io,
    allocator: std.mem.Allocator,
    dispatcher: dispatcher_mod.Dispatcher,
    mutex: std.Io.Mutex = .init,
    cond: std.Io.Condition = .init,
    ui_ctx: ?*anyopaque = null,
    execute: ?*const fn (ctx: *anyopaque, req: *Request) void = null,

    const HandlerCtx = struct {
        bridge: *Bridge,
        req: *Request,
    };

    fn handlerThunk(raw: *anyopaque) callconv(.c) void {
        const h: *HandlerCtx = @ptrCast(@alignCast(raw));
        const self = h.bridge;
        if (self.execute) |exec| {
            if (self.ui_ctx) |ctx| exec(ctx, h.req);
        } else {
            h.req.err_msg = "no executor";
        }
        self.mutex.lockUncancelable(self.io);
        h.req.done = true;
        self.cond.signal(self.io);
        self.mutex.unlock(self.io);
    }

    pub fn submit(self: *Bridge, req: *Request) void {
        const hctx = self.allocator.create(HandlerCtx) catch {
            req.err_msg = "oom";
            req.done = true;
            return;
        };
        hctx.* = .{ .bridge = self, .req = req };
        req.done = false;
        req.result = null;
        req.err_msg = null;

        if (!self.dispatcher.enqueue(@ptrCast(hctx), handlerThunk)) {
            req.err_msg = "dispatcher enqueue failed";
            req.done = true;
            self.allocator.destroy(hctx);
            return;
        }

        self.mutex.lockUncancelable(self.io);
        while (!req.done) self.cond.waitUncancelable(self.io, &self.mutex);
        self.mutex.unlock(self.io);
        self.allocator.destroy(hctx);
    }
};

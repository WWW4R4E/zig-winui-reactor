const std = @import("std");

const abi = @import("zig_winrt").abi;
const delegate = @import("zig_winrt").delegate;
const gen = @import("zig_winui").gen;
const log = @import("zig_winrt").log;
const piid = @import("zig_winrt").piid;

const window_mod = @import("window.zig");

pub const Delivery = struct {
    enqueue_ctx: *anyopaque,
    enqueue_fn: *const fn (*anyopaque, *anyopaque, *const fn (*anyopaque) callconv(.c) void) bool,
    on_sta: *const fn (width: f64, user: *anyopaque) void,
    user: *anyopaque,
};

pub const Subscription = struct {
    allocator: std.mem.Allocator,
    window: window_mod.Window,
    token: gen.EventRegistrationToken,
    delivery: Delivery,
    handler: *anyopaque,

    pub fn create(allocator: std.mem.Allocator, window: window_mod.Window, delivery: Delivery) !*Subscription {
        const Handler = delegate.TypedEventHandler(
            ?*anyopaque,
            ?*anyopaque,
            Subscription,
            onForeignInvoke,
            piid.IID_TypedEventHandler_WindowSizeChanged,
        );
        const handler = try Handler.create(allocator, undefined);
        handler.enableAgileMarshal() catch |e| {
            log.err("window_size: FTM failed: {s}\n", .{@errorName(e)});
        };
        const self = try allocator.create(Subscription);
        self.* = .{
            .allocator = allocator,
            .window = window,
            .token = .{ .Value = 0 },
            .delivery = delivery,
            .handler = @ptrCast(handler),
        };
        handler.ctx = self;
        const raw: *anyopaque = @ptrCast(handler);
        const hr = window.iface.vtbl.add_SizeChanged(window.iface.ptr, raw, &self.token);
        abi.check(hr) catch |e| {
            log.err("window_size: add_SizeChanged failed: 0x{X:0>8} ({s})\n", .{ abi.hrBits(hr), @errorName(e) });
            _ = handler.vtbl.base.Release(@ptrCast(handler));
            allocator.destroy(self);
            return e;
        };
        log.status("window_size: subscribed token={d}\n", .{self.token.Value});
        var rect: gen.Rect = undefined;
        const width: f64 = if (abi.check(window.iface.vtbl.get_Bounds(window.iface.ptr, &rect))) |_|
            @floatCast(rect.Width)
        else |e| blk: {
            log.err("window_size: initial get_Bounds failed: {s}\n", .{@errorName(e)});
            break :blk 0;
        };
        delivery.on_sta(width, delivery.user);
        return self;
    }

    fn onForeignInvoke(self: *Subscription, _: ?*anyopaque, _: ?*anyopaque) void {
        const pending = self.allocator.create(Pending) catch return;
        pending.* = .{ .sub = self };
        if (!self.delivery.enqueue_fn(self.delivery.enqueue_ctx, pending, staThunk)) {
            self.allocator.destroy(pending);
        }
    }

    const Pending = struct { sub: *Subscription };

    fn staThunk(raw: *anyopaque) callconv(.c) void {
        const pending: *Pending = @ptrCast(@alignCast(raw));
        const self = pending.sub;
        var width: f64 = 0;
        var rect: gen.Rect = undefined;
        if (abi.check(self.window.iface.vtbl.get_Bounds(self.window.iface.ptr, &rect))) |_| {
            width = @floatCast(rect.Width);
        } else |e| {
            log.err("window_size: STA get_Bounds failed: {s}\n", .{@errorName(e)});
        }
        self.allocator.destroy(pending);
        self.delivery.on_sta(width, self.delivery.user);
    }
};

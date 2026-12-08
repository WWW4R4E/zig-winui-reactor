const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const log = @import("zig_winrt").log;

const high_contrast_mod = @import("../ui/high_contrast.zig");
const theme_mod = @import("../ui/theme.zig");
const dpi_mod = @import("dpi.zig");
const window_mod = @import("window.zig");
const window_size_mod = @import("window_size.zig");

pub const EnqueueFn = *const fn (
    ctx: *anyopaque,
    target: *anyopaque,
    invoke: *const fn (*anyopaque) callconv(.c) void,
) bool;

const DpiRelay = struct {
    real_sta: *const fn (dpi: u32, user: *anyopaque) void,
    real_user: *anyopaque,
    watcher: dpi_mod.DpiWatcher,
    win: *window_mod.Window,

    fn sta(_: f64, raw: *anyopaque) void {
        const relay: *DpiRelay = @ptrCast(@alignCast(raw));
        const hwnd = relay.win.getHwnd() catch null;
        if (relay.watcher.update(hwnd))
            relay.real_sta(relay.watcher.last_dpi, relay.real_user);
    }
};

pub fn windowSizeWatch(
    ctx: *anyopaque,
    alloc: std.mem.Allocator,
    enqueue_ctx: *anyopaque,
    enqueue_fn: EnqueueFn,
    on_sta: *const fn (width: f64, user: *anyopaque) void,
    user: *anyopaque,
) void {
    const win: *window_mod.Window = @ptrCast(@alignCast(ctx));
    _ = window_size_mod.Subscription.create(alloc, win.*, .{
        .enqueue_ctx = enqueue_ctx,
        .enqueue_fn = enqueue_fn,
        .on_sta = on_sta,
        .user = user,
    }) catch |e| {
        log.err("env_bridges: window_size subscription failed: {s}\n", .{@errorName(e)});
    };
}

pub fn highContrastWatch(
    ctx: *anyopaque,
    alloc: std.mem.Allocator,
    enqueue_ctx: *anyopaque,
    enqueue_fn: EnqueueFn,
    on_sta: *const fn (is_hc: bool, user: *anyopaque) void,
    user: *anyopaque,
) void {
    const win: *window_mod.Window = @ptrCast(@alignCast(ctx));
    var aw = win.appWindow() catch |e| {
        log.err("env_bridges: high_contrast appWindow failed: {s}\n", .{@errorName(e)});
        return;
    };
    defer aw.deinit();
    var id: gen.WindowId = undefined;
    if (abi.check(aw.vtbl.get_Id(aw.ptr, &id))) |_| {} else |e| {
        log.err("env_bridges: high_contrast get_Id failed: {s}\n", .{@errorName(e)});
        return;
    }
    _ = high_contrast_mod.Subscription.create(alloc, id, .{
        .enqueue_ctx = enqueue_ctx,
        .enqueue_fn = enqueue_fn,
        .on_sta = on_sta,
        .user = user,
    }) catch |e| {
        log.err("env_bridges: high_contrast subscription failed: {s}\n", .{@errorName(e)});
    };
}

pub fn themeWatch(
    ctx: *anyopaque,
    alloc: std.mem.Allocator,
    enqueue_ctx: *anyopaque,
    enqueue_fn: EnqueueFn,
    on_sta: *const fn (is_dark: bool, user: *anyopaque) void,
    user: *anyopaque,
) void {
    const win: *window_mod.Window = @ptrCast(@alignCast(ctx));
    var root_raw: ?*anyopaque = null;
    if (abi.check(win.iface.vtbl.get_Content(win.iface.ptr, &root_raw))) |_| {} else |e| {
        log.err("env_bridges: theme get_Content failed: {s}\n", .{@errorName(e)});
        return;
    }
    const raw = root_raw orelse {
        log.err("env_bridges: theme no window content for root element\n", .{});
        return;
    };
    var root = theme_mod.queryFrameworkElement(raw) catch |e| {
        log.err("env_bridges: theme queryFrameworkElement failed: {s}\n", .{@errorName(e)});
        return;
    };
    defer root.deinit();
    _ = theme_mod.Subscription.create(alloc, root, .{
        .enqueue_ctx = enqueue_ctx,
        .enqueue_fn = enqueue_fn,
        .on_sta = on_sta,
        .user = user,
    }) catch |e| {
        log.err("env_bridges: theme subscription failed: {s}\n", .{@errorName(e)});
    };
}

pub fn hcSchemeWatch(
    ctx: *anyopaque,
    alloc: std.mem.Allocator,
    enqueue_ctx: *anyopaque,
    enqueue_fn: EnqueueFn,
    on_sta: *const fn (scheme: ?[]const u8, user: *anyopaque) void,
    user: *anyopaque,
) void {
    const win: *window_mod.Window = @ptrCast(@alignCast(ctx));
    var aw = win.appWindow() catch |e| {
        log.err("env_bridges: hc_scheme appWindow failed: {s}\n", .{@errorName(e)});
        return;
    };
    defer aw.deinit();
    var id: gen.WindowId = undefined;
    if (abi.check(aw.vtbl.get_Id(aw.ptr, &id))) |_| {} else |e| {
        log.err("env_bridges: hc_scheme get_Id failed: {s}\n", .{@errorName(e)});
        return;
    }
    _ = high_contrast_mod.SchemeSubscription.create(alloc, id, .{
        .enqueue_ctx = enqueue_ctx,
        .enqueue_fn = enqueue_fn,
        .on_sta = on_sta,
        .user = user,
    }) catch |e| {
        log.err("env_bridges: hc_scheme subscription failed: {s}\n", .{@errorName(e)});
    };
    const initial = high_contrast_mod.isHighContrastScheme(alloc) catch |e| {
        log.err("env_bridges: hc_scheme initial read failed: {s}\n", .{@errorName(e)});
        return;
    };
    defer if (initial) |s| alloc.free(s);
    on_sta(initial, user);
}

pub fn dpiWatch(
    ctx: *anyopaque,
    alloc: std.mem.Allocator,
    enqueue_ctx: *anyopaque,
    enqueue_fn: EnqueueFn,
    on_sta: *const fn (dpi: u32, user: *anyopaque) void,
    user: *anyopaque,
) void {
    const win: *window_mod.Window = @ptrCast(@alignCast(ctx));
    const relay = alloc.create(DpiRelay) catch return;
    relay.* = .{
        .real_sta = on_sta,
        .real_user = user,
        .watcher = dpi_mod.DpiWatcher.init(),
        .win = win,
    };
    _ = window_size_mod.Subscription.create(alloc, win.*, .{
        .enqueue_ctx = enqueue_ctx,
        .enqueue_fn = enqueue_fn,
        .on_sta = DpiRelay.sta,
        .user = @ptrCast(relay),
    }) catch |e| {
        log.err("env_bridges: dpi subscription failed: {s}\n", .{@errorName(e)});
    };
}

pub fn platformWatch(
    ctx: *anyopaque,
    alloc: std.mem.Allocator,
    enqueue_ctx: *anyopaque,
    enqueue_fn: EnqueueFn,
    on_ready: *const fn (gen.WindowId, std.mem.Allocator, *anyopaque, EnqueueFn, *anyopaque) void,
    user: *anyopaque,
) void {
    const win: *window_mod.Window = @ptrCast(@alignCast(ctx));
    var aw = win.appWindow() catch |e| {
        log.err("env_bridges: platform appWindow failed: {s}\n", .{@errorName(e)});
        return;
    };
    defer aw.deinit();
    var id: gen.WindowId = undefined;
    if (abi.check(aw.vtbl.get_Id(aw.ptr, &id))) |_| {} else |e| {
        log.err("env_bridges: platform get_Id failed: {s}\n", .{@errorName(e)});
        return;
    }
    on_ready(id, alloc, enqueue_ctx, enqueue_fn, user);
}

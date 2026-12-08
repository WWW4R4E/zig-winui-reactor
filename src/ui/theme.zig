const std = @import("std");
const a = std.heap.page_allocator;

const abi = @import("zig_winrt").abi;
const activation = @import("zig_winrt").activation;
const delegate = @import("zig_winrt").delegate;
const gen = @import("zig_winui").gen;
const log = @import("zig_winrt").log;
const piid = @import("zig_winrt").piid;

pub const ApplicationTheme = enum(i32) { light = 0, dark = 1 };

pub const ElementTheme = enum(i32) { default = 0, light = 1, dark = 2 };

pub const ColorScheme = enum { light, dark };

pub fn isDarkFromApplicationTheme(value: i32) bool {
    return value == @backingInt(ApplicationTheme.dark);
}

pub fn isDarkFromElementTheme(value: i32) bool {
    return value == @backingInt(ElementTheme.dark);
}

fn step(what: []const u8, hr: abi.HRESULT) !void {
    abi.check(hr) catch |e| {
        log.err("theme: {s} = 0x{X:0>8} ({s})\n", .{ what, abi.hrBits(hr), @errorName(e) });
        return e;
    };
    log.trace("theme: {s} ok\n", .{what});
}

fn queryInterface(
    obj: *anyopaque,
    iid: *const abi.Guid,
    comptime Vtbl: type,
) !abi.ComPtr(Vtbl) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try step("QueryInterface", base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(Vtbl).init(out, abi.currentThreadId());
}

pub fn queryFrameworkElement(raw: *anyopaque) !gen.IFrameworkElement {
    return queryInterface(raw, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
}

pub fn isDarkTheme() !bool {
    var statics = try activation.activationFactory(
        a,
        gen.class_id_Application,
        &gen.IID_IApplicationStatics,
        gen.IApplicationStatics_Vtbl,
    );
    defer statics.deinit();

    var current: ?*anyopaque = null;
    try step("ApplicationStatics.get_Current", statics.vtbl.get_Current(statics.ptr, &current));
    const raw = current orelse return error.NoApplication;
    var app = try queryInterface(raw, &gen.IID_IApplication, gen.IApplication_Vtbl);
    defer app.deinit();

    var value: i32 = 0;
    try step("Application.get_RequestedTheme", app.vtbl.get_RequestedTheme(app.ptr, &value));
    return isDarkFromApplicationTheme(value);
}

pub fn colorScheme() !ColorScheme {
    return if (try isDarkTheme()) .dark else .light;
}

pub fn setApplicationTheme(theme: ApplicationTheme) !void {
    var statics = try activation.activationFactory(
        a,
        gen.class_id_Application,
        &gen.IID_IApplicationStatics,
        gen.IApplicationStatics_Vtbl,
    );
    defer statics.deinit();

    var current: ?*anyopaque = null;
    try step("ApplicationStatics.get_Current", statics.vtbl.get_Current(statics.ptr, &current));
    const raw = current orelse return error.NoApplication;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(raw, abi.currentThreadId());
    defer base.deinit();
    var app = try queryInterface(raw, &gen.IID_IApplication, gen.IApplication_Vtbl);
    defer app.deinit();
    try step(
        "Application.put_RequestedTheme",
        app.vtbl.put_RequestedTheme(app.ptr, @backingInt(theme)),
    );
}

pub fn isDarkWith(fe: gen.IFrameworkElement) !bool {
    var value: i32 = 0;
    try step("FrameworkElement.get_ActualTheme", fe.vtbl.get_ActualTheme(fe.ptr, &value));
    return isDarkFromElementTheme(value);
}

pub const IID_ActualThemeChangedHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.FrameworkElement;{fe08f13d-dc6a-5495-ad44-c2d8d21863b0});cinterface(IInspectable))",
);

comptime {
    const expected = abi.Guid.initString("53876073-be4f-5dac-9ae0-015db6e40c74");
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_ActualThemeChangedHandler), std.mem.asBytes(&expected)))
        @compileError("FrameworkElement.ActualThemeChanged delegate IID derivation mismatch");
}

pub const Delivery = struct {
    enqueue_ctx: *anyopaque,
    enqueue_fn: *const fn (*anyopaque, *anyopaque, *const fn (*anyopaque) callconv(.c) void) bool,
    on_sta: *const fn (is_dark: bool, user: *anyopaque) void,
    user: *anyopaque,
};

pub const Subscription = struct {
    allocator: std.mem.Allocator,
    element: gen.IFrameworkElement,
    token: gen.EventRegistrationToken,
    delivery: Delivery,
    handler: *anyopaque,

    pub fn create(
        allocator: std.mem.Allocator,
        root_element: gen.IFrameworkElement,
        delivery: Delivery,
    ) !*Subscription {
        const Handler = delegate.TypedEventHandler(
            ?*anyopaque,
            ?*anyopaque,
            Subscription,
            onForeignInvoke,
            IID_ActualThemeChangedHandler,
        );
        const handler = try Handler.create(allocator, undefined);
        handler.enableAgileMarshal() catch |e| {
            log.err("theme: FTM failed: {s}\n", .{@errorName(e)});
        };

        const self = try allocator.create(Subscription);
        self.* = .{
            .allocator = allocator,
            .element = root_element.clone(),
            .token = .{ .Value = 0 },
            .delivery = delivery,
            .handler = @ptrCast(handler),
        };
        handler.ctx = self;

        const raw: *anyopaque = @ptrCast(handler);
        const hr = self.element.vtbl.add_ActualThemeChanged(self.element.ptr, raw, &self.token);
        abi.check(hr) catch |e| {
            log.err("theme: add_ActualThemeChanged failed: 0x{X:0>8} ({s})\n", .{ abi.hrBits(hr), @errorName(e) });
            _ = handler.vtbl.base.Release(raw);
            self.element.deinit();
            allocator.destroy(self);
            return e;
        };
        log.status("theme: subscribed token={d}\n", .{self.token.Value});

        const dark = isDarkWith(self.element) catch |e| blk: {
            log.err("theme: initial get_ActualTheme failed: {s}\n", .{@errorName(e)});
            break :blk false;
        };
        delivery.on_sta(dark, delivery.user);
        return self;
    }

    fn onForeignInvoke(self: *Subscription, _: ?*anyopaque, _: ?*anyopaque) void {
        log.trace("theme: ActualThemeChanged invoked\n", .{});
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
        const dark = isDarkWith(self.element) catch {
            log.err("theme: STA re-read failed\n", .{});
            self.allocator.destroy(pending);
            return;
        };
        self.allocator.destroy(pending);
        self.delivery.on_sta(dark, self.delivery.user);
    }
};

test "FrameworkElement.ActualThemeChanged PIID matches the Python cross-check" {
    const expected = abi.Guid.initString("53876073-be4f-5dac-9ae0-015db6e40c74");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&IID_ActualThemeChangedHandler));
}

test "ActualThemeChanged negative ABI: wrong sender IID derives a different delegate IID" {
    const wrong = piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.FrameworkElement;{fe08f13d-dc6a-5495-ad44-c2d8d21863b1});cinterface(IInspectable))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong), std.mem.asBytes(&IID_ActualThemeChangedHandler)));
}

test "ApplicationTheme vs ElementTheme value domains are not interchangeable" {
    try std.testing.expect(!isDarkFromApplicationTheme(0));
    try std.testing.expect(isDarkFromApplicationTheme(1));
    try std.testing.expect(!isDarkFromApplicationTheme(2));
    try std.testing.expect(!isDarkFromElementTheme(0));
    try std.testing.expect(!isDarkFromElementTheme(1));
    try std.testing.expect(isDarkFromElementTheme(2));
    try std.testing.expect(!isDarkFromElementTheme(1));
}

const MockElement = struct {
    vtbl_ptr: *const gen.IFrameworkElement_Vtbl,
    theme: i32,
};

fn mockGetActualTheme(self: *anyopaque, out: *i32) callconv(.winapi) abi.HRESULT {
    const m: *MockElement = @ptrCast(@alignCast(self));
    out.* = m.theme;
    return abi.hrFromBits(abi.S_OK);
}

test "isDarkWith reads back ActualTheme through the projected vtable slot" {
    var vtbl: gen.IFrameworkElement_Vtbl = undefined;
    vtbl.get_ActualTheme = mockGetActualTheme;
    var mock = MockElement{ .vtbl_ptr = &vtbl, .theme = 2 };
    const fe = gen.IFrameworkElement{
        .ptr = @ptrCast(&mock),
        .vtbl = &vtbl,
        .owner_thread = 0,
    };
    try std.testing.expect(try isDarkWith(fe));
    mock.theme = 1;
    try std.testing.expect(!(try isDarkWith(fe)));
}

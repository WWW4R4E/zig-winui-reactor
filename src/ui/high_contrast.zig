const std = @import("std");

const abi = @import("zig_winrt").abi;
const activation = @import("zig_winrt").activation;
const delegate = @import("zig_winrt").delegate;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const log = @import("zig_winrt").log;
const piid = @import("zig_winrt").piid;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

pub const IID_ThemeSettingsChangedHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.System.ThemeSettings;{2228ee7e-6d15-563c-8f3c-e8783ba13846});cinterface(IInspectable))",
);

comptime {
    const expected = abi.Guid.initString("ad8a8846-17ae-57e3-a245-8f5a77a5ecf9");
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_ThemeSettingsChangedHandler), std.mem.asBytes(&expected)))
        @compileError("ThemeSettings.Changed delegate IID derivation mismatch");
}

fn step(what: []const u8, hr: abi.HRESULT) !void {
    abi.check(hr) catch |e| {
        log.err("high_contrast: {s} = 0x{X:0>8} ({s})\n", .{ what, abi.hrBits(hr), @errorName(e) });
        return e;
    };
    log.trace("high_contrast: {s} ok\n", .{what});
}

pub fn isHighContrast() !bool {
    var cid = try hstring.HString.initUtf8(std.heap.page_allocator, gen.class_id_AccessibilitySettings);
    defer cid.deinit();
    var raw: *w.system.win_rt.IInspectable = undefined;
    try step("RoActivateInstance", core.RoActivateInstance(cid.handle, &raw));
    const settings = try queryInterface(raw, &gen.IID_IAccessibilitySettings, gen.IAccessibilitySettings_Vtbl);
    return isHighContrastWith(gen.IAccessibilitySettings, settings);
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

pub fn isHighContrastSchemeWith(
    comptime Settings: type,
    settings: Settings,
    allocator: std.mem.Allocator,
) !?[]u8 {
    var raw: ?abi.HSTRING = null;
    const hr = settings.vtbl.get_HighContrastScheme(settings.ptr, &raw);
    var hs = hstring.HString{ .handle = raw };
    defer hs.deinit();
    try step("get_HighContrastScheme", hr);

    const wide = hs.wide() orelse return null;
    if (wide.len == 0) return null;
    return try hstring.wideToUtf8(allocator, wide);
}

pub fn isHighContrastScheme(allocator: std.mem.Allocator) !?[]u8 {
    var cid = try hstring.HString.initUtf8(std.heap.page_allocator, gen.class_id_AccessibilitySettings);
    defer cid.deinit();
    var raw: *w.system.win_rt.IInspectable = undefined;
    try step("RoActivateInstance", core.RoActivateInstance(cid.handle, &raw));
    const settings = try queryInterface(raw, &gen.IID_IAccessibilitySettings, gen.IAccessibilitySettings_Vtbl);
    return isHighContrastSchemeWith(gen.IAccessibilitySettings, settings, allocator);
}

pub const Delivery = struct {
    enqueue_ctx: *anyopaque,
    enqueue_fn: *const fn (*anyopaque, *anyopaque, *const fn (*anyopaque) callconv(.c) void) bool,
    on_sta: *const fn (is_hc: bool, user: *anyopaque) void,
    user: *anyopaque,
};

pub const SchemeDelivery = struct {
    enqueue_ctx: *anyopaque,
    enqueue_fn: *const fn (*anyopaque, *anyopaque, *const fn (*anyopaque) callconv(.c) void) bool,
    on_sta: *const fn (scheme: ?[]const u8, user: *anyopaque) void,
    user: *anyopaque,
};

pub const Subscription = struct {
    allocator: std.mem.Allocator,
    settings: gen.IThemeSettings,
    token: gen.EventRegistrationToken,
    delivery: Delivery,
    handler: *anyopaque,

    pub fn create(
        allocator: std.mem.Allocator,
        window_id: gen.WindowId,
        delivery: Delivery,
    ) !*Subscription {
        var statics = try activation.activationFactory(
            allocator,
            gen.class_id_ThemeSettings,
            &gen.IID_IThemeSettingsStatics,
            gen.IThemeSettingsStatics_Vtbl,
        );
        defer statics.deinit();

        var instance: ?*anyopaque = null;
        try step("CreateForWindowId", statics.vtbl.CreateForWindowId(statics.ptr, window_id, &instance));
        const raw = instance orelse return error.NoThemeSettings;
        var settings = try queryInterface(raw, &gen.IID_IThemeSettings, gen.IThemeSettings_Vtbl);

        const self = try allocator.create(Subscription);
        self.* = .{
            .allocator = allocator,
            .settings = settings,
            .token = .{ .Value = 0 },
            .delivery = delivery,
            .handler = undefined,
        };

        inline for (handler_candidates, 0..) |cand, i| {
            const Handler = delegate.TypedEventHandler(
                ?*anyopaque,
                ?*anyopaque,
                Subscription,
                onForeignInvoke,
                cand.iid,
            );
            const handler = try Handler.create(allocator, self);
            handler.enableAgileMarshal() catch |e| {
                log.err("high_contrast: FTM failed: {s}\n", .{@errorName(e)});
            };
            const raw_handler: *anyopaque = @ptrCast(handler);
            const hr = self.settings.vtbl.add_Changed(self.settings.ptr, raw_handler, &self.token);
            if (abi.check(hr)) |_| {
                self.handler = raw_handler;
                log.status("high_contrast: subscribed via candidate #{d} ({s}) token={d}\n", .{ i, cand.name, self.token.Value });
                return self;
            } else |_| {
                log.err("high_contrast: candidate #{d} ({s}) rejected: 0x{X:0>8}\n", .{ i, cand.name, abi.hrBits(hr) });
                _ = handler.vtbl.base.Release(raw_handler);
            }
        }
        settings.deinit();
        allocator.destroy(self);
        return error.NoHandlerIidMatched;
    }

    const Candidate = struct { name: []const u8, iid: abi.Guid };
    pub const handler_candidates = [_]Candidate{
        .{ .name = "rc(ThemeSettings;default-iface)", .iid = IID_ThemeSettingsChangedHandler },
        .{ .name = "rc(ThemeSettings;statics-iface)", .iid = piid.fromSignature("pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.System.ThemeSettings;{1586907d-30db-5f97-8fa1-8940c75dccc0});cinterface(IInspectable))") },
    };

    fn onForeignInvoke(self: *Subscription, _: ?*anyopaque, _: ?*anyopaque) void {
        log.trace("high_contrast: Changed invoked\n", .{});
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
        const hc = isHighContrastWith(gen.IThemeSettings, self.settings) catch {
            log.err("high_contrast: STA re-read failed\n", .{});
            self.allocator.destroy(pending);
            return;
        };
        self.allocator.destroy(pending);
        self.delivery.on_sta(hc, self.delivery.user);
    }
};

fn deliverSchemeFrom(
    comptime Settings: type,
    settings: Settings,
    allocator: std.mem.Allocator,
    delivery: SchemeDelivery,
) void {
    const scheme = isHighContrastSchemeWith(Settings, settings, allocator) catch {
        log.err("high_contrast: STA scheme re-read failed\n", .{});
        return;
    };
    defer if (scheme) |s| allocator.free(s);
    delivery.on_sta(scheme, delivery.user);
}

pub const SchemeSubscription = struct {
    allocator: std.mem.Allocator,
    settings: gen.IThemeSettings,
    token: gen.EventRegistrationToken,
    delivery: SchemeDelivery,
    handler: *anyopaque,

    pub fn create(
        allocator: std.mem.Allocator,
        window_id: gen.WindowId,
        delivery: SchemeDelivery,
    ) !*SchemeSubscription {
        var statics = try activation.activationFactory(
            allocator,
            gen.class_id_ThemeSettings,
            &gen.IID_IThemeSettingsStatics,
            gen.IThemeSettingsStatics_Vtbl,
        );
        defer statics.deinit();

        var instance: ?*anyopaque = null;
        try step("CreateForWindowId", statics.vtbl.CreateForWindowId(statics.ptr, window_id, &instance));
        const raw = instance orelse return error.NoThemeSettings;
        var settings = try queryInterface(raw, &gen.IID_IThemeSettings, gen.IThemeSettings_Vtbl);

        const self = try allocator.create(SchemeSubscription);
        self.* = .{
            .allocator = allocator,
            .settings = settings,
            .token = .{ .Value = 0 },
            .delivery = delivery,
            .handler = undefined,
        };

        inline for (Subscription.handler_candidates, 0..) |cand, i| {
            const Handler = delegate.TypedEventHandler(
                ?*anyopaque,
                ?*anyopaque,
                SchemeSubscription,
                onForeignInvoke,
                cand.iid,
            );
            const handler = try Handler.create(allocator, self);
            handler.enableAgileMarshal() catch |e| {
                log.err("high_contrast: FTM failed: {s}\n", .{@errorName(e)});
            };
            const raw_handler: *anyopaque = @ptrCast(handler);
            const hr = self.settings.vtbl.add_Changed(self.settings.ptr, raw_handler, &self.token);
            if (abi.check(hr)) |_| {
                self.handler = raw_handler;
                log.status("high_contrast: scheme subscribed via candidate #{d} ({s}) token={d}\n", .{ i, cand.name, self.token.Value });
                return self;
            } else |_| {
                log.err("high_contrast: scheme candidate #{d} ({s}) rejected: 0x{X:0>8}\n", .{ i, cand.name, abi.hrBits(hr) });
                _ = handler.vtbl.base.Release(raw_handler);
            }
        }
        settings.deinit();
        allocator.destroy(self);
        return error.NoHandlerIidMatched;
    }

    fn onForeignInvoke(self: *SchemeSubscription, _: ?*anyopaque, _: ?*anyopaque) void {
        log.trace("high_contrast: scheme Changed invoked\n", .{});
        const pending = self.allocator.create(Pending) catch return;
        pending.* = .{ .sub = self };
        if (!self.delivery.enqueue_fn(self.delivery.enqueue_ctx, pending, staThunk)) {
            self.allocator.destroy(pending);
        }
    }

    const Pending = struct { sub: *SchemeSubscription };

    fn staThunk(raw: *anyopaque) callconv(.c) void {
        const pending: *Pending = @ptrCast(@alignCast(raw));
        const self = pending.sub;
        self.allocator.destroy(pending);
        deliverSchemeFrom(gen.IThemeSettings, self.settings, self.allocator, self.delivery);
    }
};

fn isHighContrastWith(comptime Settings: type, settings: Settings) !bool {
    var hc: bool = false;
    try abi.check(settings.vtbl.get_HighContrast(settings.ptr, &hc));
    return hc;
}

test "ThemeSettings.Changed PIID matches the Python cross-check" {
    const expected = abi.Guid.initString("ad8a8846-17ae-57e3-a245-8f5a77a5ecf9");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&IID_ThemeSettingsChangedHandler));
}

test "ThemeSettings.Changed negative ABI: wrong sender IID derives a different delegate IID" {
    const wrong = piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.System.ThemeSettings;{fe0e8147-c4c0-4562-b962-1327b52ad5b9});cinterface(IInspectable))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong), std.mem.asBytes(&IID_ThemeSettingsChangedHandler)));
}

const SchemeMock = struct {
    const Vtbl = extern struct {
        get_HighContrastScheme: *const fn (*anyopaque, *?abi.HSTRING) callconv(.winapi) abi.HRESULT,
    };

    const Ctx = struct {
        hr: abi.HRESULT = abi.hrFromBits(abi.S_OK),
        value: ?[]const u8 = null,
        force_null: bool = false,
    };

    vtbl: Vtbl,
    ptr: *anyopaque,
    fn init(ctx: *Ctx) SchemeMock {
        return .{ .vtbl = .{ .get_HighContrastScheme = getScheme }, .ptr = @ptrCast(ctx) };
    }

    fn getScheme(self: *anyopaque, out: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
        const ctx: *Ctx = @ptrCast(@alignCast(self));
        if (ctx.force_null) {
            out.* = null;
            return ctx.hr;
        }
        if (ctx.value) |v| {
            var hs = hstring.HString.initUtf8(std.heap.page_allocator, v) catch {
                out.* = null;
                return abi.hrFromBits(abi.E_FAIL);
            };
            out.* = hs.handle;
            hs.handle = null;
        }
        return ctx.hr;
    }
};

test "isHighContrastSchemeWith returns caller-owned UTF-8 and releases the HSTRING" {
    const a = std.testing.allocator;
    var ctx = SchemeMock.Ctx{ .value = "High Contrast Black" };
    const s = SchemeMock.init(&ctx);

    const out = (try isHighContrastSchemeWith(SchemeMock, s, a)).?;
    defer a.free(out);
    try std.testing.expectEqualStrings("High Contrast Black", out);
}

test "isHighContrastSchemeWith round-trips non-ASCII scheme bytes" {
    const a = std.testing.allocator;
    const src = "高对比度 黑 🦀";
    var ctx = SchemeMock.Ctx{ .value = src };
    const s = SchemeMock.init(&ctx);

    const out = (try isHighContrastSchemeWith(SchemeMock, s, a)).?;
    defer a.free(out);
    try std.testing.expectEqualStrings(src, out);
}

test "isHighContrastSchemeWith: null HSTRING is reported as null scheme" {
    var ctx = SchemeMock.Ctx{ .force_null = true };
    const s = SchemeMock.init(&ctx);
    const out = try isHighContrastSchemeWith(SchemeMock, s, std.testing.allocator);
    try std.testing.expect(out == null);
}

test "isHighContrastSchemeWith: empty HSTRING is reported as null scheme" {
    var ctx = SchemeMock.Ctx{ .value = "" };
    const s = SchemeMock.init(&ctx);
    const out = try isHighContrastSchemeWith(SchemeMock, s, std.testing.allocator);
    try std.testing.expect(out == null);
}

test "isHighContrastSchemeWith: failed HRESULT propagates and still releases the HSTRING" {
    var ctx = SchemeMock.Ctx{ .value = "leak me", .hr = abi.hrFromBits(abi.E_FAIL) };
    const s = SchemeMock.init(&ctx);
    try std.testing.expectError(
        error.WinRtFailed,
        isHighContrastSchemeWith(SchemeMock, s, std.testing.allocator),
    );
}

const SchemeCapture = struct {
    calls: usize = 0,
    buf: [64]u8 = undefined,
    len: usize = 0,
    user_marker: usize = 0,
};

fn captureScheme(scheme: ?[]const u8, user_raw: *anyopaque) void {
    const cap: *SchemeCapture = @ptrCast(@alignCast(user_raw));
    cap.calls += 1;
    cap.user_marker = 0xC0FFEE;
    if (scheme) |s| {
        cap.len = @min(s.len, cap.buf.len);
        @memcpy(cap.buf[0..cap.len], s[0..cap.len]);
    } else {
        cap.len = 0;
    }
}

fn schemeTestDelivery(cap: *SchemeCapture) SchemeDelivery {
    return .{
        .enqueue_ctx = undefined,
        .enqueue_fn = undefined,
        .on_sta = captureScheme,
        .user = @ptrCast(cap),
    };
}

test "SchemeSubscription STA cycle delivers the scheme then frees it" {
    const a = std.testing.allocator;
    var ctx = SchemeMock.Ctx{ .value = "High Contrast Black" };
    const mock = SchemeMock.init(&ctx);
    var cap = SchemeCapture{};

    deliverSchemeFrom(SchemeMock, mock, a, schemeTestDelivery(&cap));

    try std.testing.expectEqual(@as(usize, 1), cap.calls);
    try std.testing.expectEqual(@as(usize, 0xC0FFEE), cap.user_marker);
    try std.testing.expectEqualStrings("High Contrast Black", cap.buf[0..cap.len]);
}

test "SchemeSubscription STA cycle delivers null when the source reports no scheme" {
    const a = std.testing.allocator;
    var ctx = SchemeMock.Ctx{ .force_null = true };
    const mock = SchemeMock.init(&ctx);
    var cap = SchemeCapture{};

    deliverSchemeFrom(SchemeMock, mock, a, schemeTestDelivery(&cap));

    try std.testing.expectEqual(@as(usize, 1), cap.calls);
    try std.testing.expectEqual(@as(usize, 0), cap.len);
}

test "SchemeSubscription STA cycle negative: a failed scheme read delivers nothing" {
    const a = std.testing.allocator;
    var ctx = SchemeMock.Ctx{ .value = "leak me", .hr = abi.hrFromBits(abi.E_FAIL) };
    const mock = SchemeMock.init(&ctx);
    var cap = SchemeCapture{};

    deliverSchemeFrom(SchemeMock, mock, a, schemeTestDelivery(&cap));

    try std.testing.expectEqual(@as(usize, 0), cap.calls);
}

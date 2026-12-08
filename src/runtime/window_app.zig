const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const log = @import("zig_winrt").log;
const piid = @import("zig_winrt").piid;
const w = @import("win32");

const adapter_mod = @import("../ui/adapter.zig");
const component_mod = @import("../ui/component.zig");
const app = @import("app.zig");
const bootstrap = @import("bootstrap.zig");
const dispatcher_mod = @import("dispatcher.zig");
const env_bridges = @import("env_bridges.zig");
const overrides_mod = @import("overrides.zig");
const persistence = @import("persistence.zig");
const resources = @import("resources.zig");
const window_mod = @import("window.zig");

pub const ComponentFactory = struct {
    ctx: *anyopaque,
    mount: *const fn (
        ctx: *anyopaque,
        wa: *WindowApp,
        win: *window_mod.Window,
        adapter: *adapter_mod.WinUiAdapter,
    ) anyerror!void,
};

pub const OnResourcesFn = *const fn (std.mem.Allocator, *anyopaque) void;

pub const WindowSpec = struct {
    title: []const u8,
    tag: []const u8 = "zigwinui-reactor",
    width: i32 = 960,
    height: i32 = 640,
    x: i32 = 0,
    y: i32 = 0,
    min_width: ?i32 = null,
    min_height: ?i32 = null,
    start_position: StartPosition = .manual,
    corner: Corner = .default,
    backdrop: window_mod.Window.Backdrop = .none,
    extends_content_into_title_bar: bool = false,
    title_bar_height: ?window_mod.Window.TitleBarHeight = null,
    resizable: ?bool = null,
    minimizable: ?bool = null,
    maximizable: ?bool = null,
    always_on_top: ?bool = null,
    border: ?bool = null,
    persistence_id: ?[]const u8 = null,
};

pub const StartPosition = enum { manual, center };

pub const Corner = enum(u32) {
    default = 0,
    donotround = 1,
    round = 2,
    round_small = 3,
};

pub const ShutdownPolicy = enum { on_last_closed };

const WindowEntry = struct {
    key: []const u8,
    window: window_mod.Window,
    persistence_id: ?[]const u8,
    adapter: *adapter_mod.WinUiAdapter,
};

const CloseCtx = struct {
    app: *WindowApp,
    key: []const u8,
};

pub const CanCloseFn = *const fn (*anyopaque) bool;
const CanCloseEntry = struct {
    can_close: CanCloseFn,
    ctx: *anyopaque,
};

threadlocal var current: ?*WindowApp = null;

pub const WindowApp = struct {
    allocator: std.mem.Allocator,
    tag: []const u8,
    policy: ShutdownPolicy = .on_last_closed,

    init_callback: app.InitCallback = undefined,
    overrides: overrides_mod.Overrides = undefined,
    application: ?*anyopaque = null,
    statics: ?gen.IApplicationStatics = null,
    dispatcher: ?dispatcher_mod.Dispatcher = null,
    failed: bool = false,
    closing: bool = false,

    windows: std.StringHashMap(*WindowEntry),
    can_close: std.StringHashMap(CanCloseEntry),
    store: ?persistence.Store = null,
    persisted_store: ?persistence.PersistedStore = null,

    initial_key: []const u8,
    initial_spec: WindowSpec,
    initial_factory: ComponentFactory,

    pub fn init(
        self: *WindowApp,
        allocator: std.mem.Allocator,
        tag: []const u8,
        primary_key: []const u8,
        primary_spec: WindowSpec,
        primary_factory: ComponentFactory,
    ) void {
        self.* = .{
            .allocator = allocator,
            .tag = tag,
            .windows = std.StringHashMap(*WindowEntry).init(allocator),
            .can_close = std.StringHashMap(CanCloseEntry).init(allocator),
            .initial_key = primary_key,
            .initial_spec = primary_spec,
            .initial_factory = primary_factory,
        };
        self.init_callback = app.InitCallback.init(@ptrCast(self), onInit);
        self.overrides = overrides_mod.Overrides.init(@ptrCast(self), onLaunchedThunk);
    }

    pub fn enablePersistence(self: *WindowApp, publisher: []const u8, product: []const u8, io: std.Io) void {
        self.store = persistence.Store.init(self.allocator, io, publisher, product) catch |e| {
            log.err("{s}: persistence init failed: {s}\n", .{ self.tag, @errorName(e) });
            return;
        };
    }

    pub fn enableStatePersistence(self: *WindowApp, publisher: []const u8, product: []const u8, io: std.Io) void {
        self.persisted_store = persistence.PersistedStore.init(self.allocator, io, publisher, product) catch |e| {
            log.err("{s}: state persistence init failed: {s}\n", .{ self.tag, @errorName(e) });
            return;
        };
    }

    pub fn installCanClose(self: *WindowApp, key: []const u8, can_close: CanCloseFn, ctx: *anyopaque) void {
        if (self.can_close.getPtr(key)) |existing| {
            existing.* = .{ .can_close = can_close, .ctx = ctx };
            return;
        }
        const owned = self.allocator.dupe(u8, key) catch return;
        self.can_close.put(owned, .{ .can_close = can_close, .ctx = ctx }) catch self.allocator.free(owned);
    }

    fn canClose(self: *const WindowApp, key: []const u8) bool {
        if (self.can_close.get(key)) |guard| return guard.can_close(guard.ctx);
        return true;
    }

    pub fn open(self: *WindowApp, key: []const u8, spec: WindowSpec, factory: ComponentFactory) !void {
        if (self.windows.contains(key)) return error.DuplicateWindowKey;

        var win = try window_mod.create(self.allocator);
        errdefer win.deinit();
        try win.setTitle(self.allocator, spec.title);

        if (spec.backdrop != .none) {
            win.setBackdrop(self.allocator, spec.backdrop) catch |e| {
                log.err("{s}/{s}: setBackdrop failed: {s}\n", .{ self.tag, key, @errorName(e) });
            };
        }
        if (spec.extends_content_into_title_bar) {
            win.setExtendsContentIntoTitleBar(true) catch |e| {
                log.err("{s}/{s}: extends titlebar failed: {s}\n", .{ self.tag, key, @errorName(e) });
            };
            if (spec.title_bar_height) |opt| {
                win.setTitleBarHeightOption(opt) catch |e| {
                    log.err("{s}/{s}: titleBarHeight failed: {s}\n", .{ self.tag, key, @errorName(e) });
                };
            }
        }

        const placement: ?persistence.Placement = if (spec.persistence_id) |id|
            (if (self.store) |*st| st.load(id) else null)
        else
            null;
        if (placement) |p| {
            if (p.width > 0 and p.height > 0) win.setSize(p.width, p.height) catch {};
            win.setPosition(p.x, p.y) catch {};
            log.trace("{s}/{s}: restored placement {d},{d} {d}x{d}\n", .{ self.tag, key, p.x, p.y, p.width, p.height });
        } else {
            if (spec.start_position == .center) {
                const sw = w.user32.GetSystemMetrics(w.ui.windows_and_messaging.SM_CXSCREEN);
                const sh = w.user32.GetSystemMetrics(w.ui.windows_and_messaging.SM_CYSCREEN);
                const px: i32 = @intCast(@divTrunc(@as(i32, @intCast(sw)) - spec.width, 2));
                const py: i32 = @intCast(@divTrunc(@as(i32, @intCast(sh)) - spec.height, 2));
                win.setPosition(@max(px, 0), @max(py, 0)) catch {};
            } else {
                win.setPosition(spec.x, spec.y) catch {};
            }
            win.setSize(spec.width, spec.height) catch {};
        }

        win.applyPresenter(.{
            .resizable = spec.resizable,
            .minimizable = spec.minimizable,
            .maximizable = spec.maximizable,
            .always_on_top = spec.always_on_top,
            .border = spec.border,
        });
        if (spec.min_width != null or spec.min_height != null) {
            win.setMinSize(spec.min_width, spec.min_height);
        }
        if (spec.corner != .default) win.setCornerPreference(@backingInt(spec.corner));

        const key_owned = try self.allocator.dupe(u8, key);
        const close_ctx = try self.allocator.create(CloseCtx);
        close_ctx.* = .{ .app = self, .key = key_owned };
        const adapter = try self.allocator.create(adapter_mod.WinUiAdapter);
        adapter.* = adapter_mod.WinUiAdapter.init(self.allocator);
        const entry = try self.allocator.create(WindowEntry);
        entry.* = .{
            .key = key_owned,
            .window = win,
            .persistence_id = if (spec.persistence_id) |id| try self.allocator.dupe(u8, id) else null,
            .adapter = adapter,
        };

        try factory.mount(factory.ctx, self, &entry.window, adapter);
        try self.addClosing(&entry.window, close_ctx);
        try win.addClosed(self.allocator, close_ctx, onClosedThunk);
        try self.windows.put(key_owned, entry);
        log.status("{s}/{s}: window up\n", .{ self.tag, key });
    }

    fn addClosing(self: *WindowApp, win: *window_mod.Window, close_ctx: *CloseCtx) !void {
        var aw = try win.appWindow();
        defer aw.deinit();
        const handler = try ClosingHandler.create(self.allocator, close_ctx);
        var token: gen.EventRegistrationToken = undefined;
        const hr = aw.vtbl.add_Closing(aw.ptr, @ptrCast(handler), &token);
        _ = ClosingHandler.release(@ptrCast(handler));
        try abi.check(hr);
    }

    pub fn close(self: *WindowApp, key: []const u8) void {
        const entry = self.windows.get(key) orelse return;
        if (!self.canClose(key)) {
            log.trace("{s}/{s}: close vetoed by canClose guard\n", .{ self.tag, key });
            return;
        }
        abi.check(entry.window.iface.vtbl.Close(entry.window.iface.ptr)) catch |e| {
            log.err("{s}/{s}: Close failed: {s}\n", .{ self.tag, key, @errorName(e) });
        };
    }

    pub fn get(self: *WindowApp, key: []const u8) ?*WindowEntry {
        return self.windows.get(key);
    }

    fn onWindowClosed(self: *WindowApp, key: []const u8) void {
        if (self.windows.fetchRemove(key)) |removed| {
            const entry = removed.value;
            if (entry.persistence_id) |id| {
                if (self.store) |*st| {
                    const pos = entry.window.getPosition() catch null;
                    const size = entry.window.getSize() catch null;
                    if (pos != null and size != null and size.?.Width > 0 and size.?.Height > 0) {
                        st.save(id, .{
                            .x = pos.?.X,
                            .y = pos.?.Y,
                            .width = size.?.Width,
                            .height = size.?.Height,
                        }) catch |e| {
                            log.err("{s}/{s}: save placement failed: {s}\n", .{ self.tag, key, @errorName(e) });
                        };
                    }
                }
            }
            log.trace("{s}/{s}: window closed, {d} remain\n", .{ self.tag, key, self.windows.count() });
        }
        if (self.policy == .on_last_closed and self.windows.count() == 0) {
            self.closing = true;
            w.user32.PostQuitMessage(0);
        }
    }

    pub fn run(self: *WindowApp) !void {
        _ = w.kernel32.AttachConsole(w.system.console.ATTACH_PARENT_PROCESS);
        log.status("=== {s} multi-window (WinAppSDK {s}) ===\n", .{ self.tag, bootstrap.version });
        try bootstrap.bootstrap();
        try app.initializeUiThread();
        self.statics = app.applicationStatics(self.allocator) catch |e| {
            log.err("{s}: applicationStatics failed: {s}\n", .{ self.tag, @errorName(e) });
            return e;
        };
        app.start(self.statics.?, &self.init_callback) catch |e| {
            log.err("{s}: Application.Start failed: {s} HRESULT=0x{X:0>8}\n", .{ self.tag, @errorName(e), abi.lastHresult() });
            return e;
        };
        if (self.failed) return error.StartupFailed;
        self.runMessageLoop();
        self.deinit();
    }

    pub fn deinit(self: *WindowApp) void {
        if (self.persisted_store) |*ps| {
            ps.deinit();
            self.persisted_store = null;
        }
        if (self.store) |*st| {
            st.deinit();
            self.store = null;
        }
        var cit = self.can_close.iterator();
        while (cit.next()) |e| self.allocator.free(e.key_ptr.*);
        self.can_close.deinit();
        self.can_close = std.StringHashMap(CanCloseEntry).init(self.allocator);
    }

    fn runMessageLoop(self: *WindowApp) void {
        var msg: w.ui.windows_and_messaging.MSG = undefined;
        while (!self.closing) {
            const r = w.user32.GetMessageW(&msg, null, 0, 0);
            if (r <= 0) break;
            _ = w.user32.TranslateMessage(&msg);
            _ = w.user32.DispatchMessageW(&msg);
        }
        log.status("{s}: exit\n", .{self.tag});
    }
};

fn onInit(raw: *anyopaque) callconv(.c) void {
    const wa: *WindowApp = @ptrCast(@alignCast(raw));
    const created = app.createApplication(wa.allocator, @ptrCast(&wa.overrides)) catch |e| {
        log.err("{s}: createApplication failed: {s}\n", .{ wa.tag, @errorName(e) });
        wa.failed = true;
        return;
    };
    wa.application = created.composed.ptr;
    wa.overrides.outer = created.inner;
    if (!wa.overrides.prepareProvider())
        log.err("{s}: metadata provider pre-create failed\n", .{wa.tag});
    log.status("{s}: Application created\n", .{wa.tag});
}

fn onLaunchedThunk(raw: *anyopaque) callconv(.c) void {
    const wa: *WindowApp = @ptrCast(@alignCast(raw));
    current = wa;
    log.trace("{s}: OnLaunched\n", .{wa.tag});
    resources.install(wa.allocator, wa.application.?) catch |e| {
        log.err("{s}: resources.install failed: {s}\n", .{ wa.tag, @errorName(e) });
    };
    if (dispatcher_mod.Dispatcher.fromWindow(wa.allocator, undefined)) |d| {
        wa.dispatcher = d;
    } else |e| {
        log.err("{s}: dispatcher resolve failed: {s}\n", .{ wa.tag, @errorName(e) });
    }
    wa.open(wa.initial_key, wa.initial_spec, wa.initial_factory) catch |e| {
        log.err("{s}: open primary window failed: {s}\n", .{ wa.tag, @errorName(e) });
        wa.failed = true;
    };
}

fn onClosedThunk(raw: *anyopaque) callconv(.c) void {
    const ctx: *CloseCtx = @ptrCast(@alignCast(raw));
    current = ctx.app;
    ctx.app.onWindowClosed(ctx.key);
}

const closing_delegate_signature = "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Windowing.AppWindow;{cfa788b3-643b-5c5e-ad4e-321d48a82acd});rc(Microsoft.UI.Windowing.AppWindowClosingEventArgs;{0e09d90b-2261-590b-9ad1-8504991d8754}))";
const IID_TypedEventHandler_AppWindowClosing = piid.fromSignature(closing_delegate_signature);

const ClosingHandler = struct {
    vtbl: *const Vtbl = &static_vtbl,
    refcount: u32 = 1,
    ctx: *CloseCtx,
    allocator: std.mem.Allocator,

    const Vtbl = extern struct {
        base: abi.IUnknown_Vtbl,
        Invoke: *const fn (*anyopaque, ?*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    };
    const static_vtbl: Vtbl = .{
        .base = .{ .QueryInterface = qi, .AddRef = addRef, .Release = release },
        .Invoke = invokeThunk,
    };
    const IID_IUnknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");
    const IID_IAgileObject = abi.Guid.initString("94ea2b94-e9cc-49e0-c0ff-ee64ca8f5b90");

    pub fn create(allocator: std.mem.Allocator, ctx: *CloseCtx) !*ClosingHandler {
        const p = try allocator.create(ClosingHandler);
        p.* = .{ .ctx = ctx, .allocator = allocator };
        return p;
    }
    fn guidEq(a: *const abi.Guid, b: *const abi.Guid) bool {
        return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
    }
    fn qi(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *ClosingHandler = @ptrCast(@alignCast(self));
        if (guidEq(riid, &IID_TypedEventHandler_AppWindowClosing) or
            guidEq(riid, &IID_IUnknown) or guidEq(riid, &IID_IAgileObject))
        {
            s.refcount += 1;
            out.* = self;
            return abi.hrFromBits(abi.S_OK);
        }
        @as(*?*anyopaque, @ptrCast(out)).* = null;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn addRef(self: *anyopaque) callconv(.winapi) u32 {
        const s: *ClosingHandler = @ptrCast(@alignCast(self));
        s.refcount += 1;
        return s.refcount;
    }
    fn release(self: *anyopaque) callconv(.winapi) u32 {
        const s: *ClosingHandler = @ptrCast(@alignCast(self));
        s.refcount -= 1;
        const n = s.refcount;
        if (n == 0) s.allocator.destroy(s);
        return n;
    }
    fn invokeThunk(self: *anyopaque, _: ?*anyopaque, args: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *ClosingHandler = @ptrCast(@alignCast(self));
        onClosingThunk(@ptrCast(s.ctx), args);
        return abi.hrFromBits(abi.S_OK);
    }
};

fn onClosingThunk(raw: *anyopaque, args: ?*anyopaque) callconv(.c) void {
    const ctx: *CloseCtx = @ptrCast(@alignCast(raw));
    current = ctx.app;
    if (ctx.app.canClose(ctx.key)) return;
    const a = args orelse return;
    var ea = gen.IAppWindowClosingEventArgs.init(@ptrCast(a), abi.currentThreadId());
    abi.check(ea.vtbl.put_Cancel(ea.ptr, true)) catch |e| {
        log.err("{s}/{s}: put_Cancel failed: {s}\n", .{ ctx.app.tag, ctx.key, @errorName(e) });
    };
}

fn installCloseGuard(raw: *anyopaque, key: []const u8, can_close: CanCloseFn, guard_ctx: *anyopaque) void {
    const wa: *WindowApp = @ptrCast(@alignCast(raw));
    wa.installCanClose(key, can_close, guard_ctx);
}

pub fn makeFactory(
    comptime Spec: type,
    allocator: std.mem.Allocator,
    input: Spec.Input,
    on_resources: ?OnResourcesFn,
) !ComponentFactory {
    const ComponentHost = component_mod.ComponentHost(Spec);
    const Ctx = struct {
        allocator: std.mem.Allocator,
        input: Spec.Input,
        on_resources: ?OnResourcesFn,

        fn refreshThunk(raw: *anyopaque) void {
            const comp: *ComponentHost = @ptrCast(@alignCast(raw));
            comp.refresh();
        }
    };
    const ctx = try allocator.create(Ctx);
    ctx.* = .{ .allocator = allocator, .input = input, .on_resources = on_resources };

    return .{
        .ctx = @ptrCast(ctx),
        .mount = struct {
            fn mount(
                raw: *anyopaque,
                wa: *WindowApp,
                win: *window_mod.Window,
                adapter: *adapter_mod.WinUiAdapter,
            ) anyerror!void {
                const c: *Ctx = @ptrCast(@alignCast(raw));
                if (c.on_resources) |cb| cb(c.allocator, wa.application.?);

                const comp = try ComponentHost.create(c.allocator, c.input, null, adapter.asAdapter());
                comp.installPersistedStore(if (wa.persisted_store) |*ps| ps else null);
                comp.setCloseGuardBridge(@ptrCast(wa), installCloseGuard);
                if (wa.dispatcher) |*d| {
                    comp.setDispatcherBridge(
                        @ptrCast(d),
                        dispatcherEnqueue,
                        @ptrCast(comp),
                        Ctx.refreshThunk,
                        false,
                    );
                    comp.setWindowSizeBridge(@ptrCast(win), env_bridges.windowSizeWatch);
                    comp.setHighContrastBridge(@ptrCast(win), env_bridges.highContrastWatch);
                    comp.setThemeRootBridge(@ptrCast(win), env_bridges.themeWatch);
                    comp.setHcSchemeBridge(@ptrCast(win), env_bridges.hcSchemeWatch);
                    comp.setDpiBridge(@ptrCast(win), env_bridges.dpiWatch);
                    comp.setPlatformBridge(@ptrCast(win), env_bridges.platformWatch);
                }
                comp.render();
                const root_id = comp.rootId() orelse return error.MissingRoot;
                const root = try adapter.get(root_id);
                try win.setContent(root);
                try win.activate();

                if (comp.hooks.title_bar_slot) |slot| {
                    if (slot.obj) |element| {
                        win.setExtendsContentIntoTitleBar(true) catch |e| {
                            log.err("titleBar: extend failed: {s}\n", .{@errorName(e)});
                        };
                        win.setTitleBar(element) catch |e| {
                            log.err("titleBar: SetTitleBar failed: {s}\n", .{@errorName(e)});
                        };
                        if (comp.hooks.title_bar_height) |height_raw| {
                            const opt: window_mod.Window.TitleBarHeight = @fromBackingInt(@intCast(height_raw));
                            win.setTitleBarHeightOption(opt) catch |e| {
                                log.err("titleBar: height failed: {s}\n", .{@errorName(e)});
                            };
                        }
                    }
                }

                if (wa.dispatcher != null) {
                    if (@hasDecl(Spec, "onDispatcherReady")) Spec.onDispatcherReady(comp);
                    if (comp.hooks.close_guard_slot) |slot| {
                        if (comp.close_guard_fn) |bridge| {
                            bridge(comp.close_guard_ctx.?, slot.key, slot.can_close, slot.ctx);
                        }
                    }
                }
            }

            fn dispatcherEnqueue(
                d_raw: *anyopaque,
                target: *anyopaque,
                invoke: *const fn (*anyopaque) callconv(.c) void,
            ) bool {
                const d: *dispatcher_mod.Dispatcher = @ptrCast(@alignCast(d_raw));
                return d.enqueue(target, invoke);
            }
        }.mount,
    };
}

pub fn open(key: []const u8, spec: WindowSpec, factory: ComponentFactory) !void {
    const wa = current orelse return error.NoWindowApp;
    return wa.open(key, spec, factory);
}

pub fn close(key: []const u8) void {
    if (current) |wa| wa.close(key);
}

pub fn createWindow(key: []const u8, spec: WindowSpec, factory: ComponentFactory) !void {
    return open(key, spec, factory);
}

pub fn tearOutWindowSpec(title: []const u8) WindowSpec {
    return .{
        .title = title,
        .tag = "tear-out",
        .width = 640,
        .height = 480,
        .start_position = .center,
        .backdrop = .mica,
        .extends_content_into_title_bar = true,
        .persistence_id = null,
    };
}

test "WindowSpec defaults are sane" {
    const s = WindowSpec{ .title = "x" };
    try std.testing.expectEqual(@as(i32, 960), s.width);
    try std.testing.expectEqual(StartPosition.manual, s.start_position);
    try std.testing.expect(s.persistence_id == null);
    try std.testing.expectEqual(ShutdownPolicy.on_last_closed, .on_last_closed);
}

test "negative: open/close from a non-UI thread fails without a WindowApp" {
    try std.testing.expectError(error.NoWindowApp, open("x", .{ .title = "x" }, .{
        .ctx = undefined,
        .mount = undefined,
    }));
    close("x");
}

test "WindowApp.init wires callbacks and starts with an empty registry" {
    const a = std.testing.allocator;
    var wa: WindowApp = undefined;
    wa.init(a, "t", "main", .{ .title = "t" }, .{ .ctx = undefined, .mount = undefined });
    defer wa.windows.deinit();
    try std.testing.expectEqual(@as(usize, 0), wa.windows.count());
    try std.testing.expect(!wa.failed);
    try std.testing.expect(!wa.closing);
    try std.testing.expectEqual(ShutdownPolicy.on_last_closed, wa.policy);
    try std.testing.expectEqual(@as(usize, 0), wa.can_close.count());
}

test "W2b: AppWindow.Closing delegate PIID matches the SHA-1 signature derivation" {
    const expected = abi.Guid.initString("fd0e72c8-8daa-50a2-959f-4d41446f1fc7");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&IID_TypedEventHandler_AppWindowClosing));
}

test "NEGATIVE: wrong Closing args IID derives a different delegate IID (QI mismatch)" {
    const wrong = piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Windowing.AppWindow;{cfa788b3-643b-5c5e-ad4e-321d48a82acd});rc(Microsoft.UI.Windowing.AppWindowClosingEventArgs;{1140827c-fe0a-5268-bc2b-f4492c2ccb49}))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong), std.mem.asBytes(&IID_TypedEventHandler_AppWindowClosing)));
}

test "NEGATIVE: ClosingHandler rejects the wrong delegate IID (nulls out)" {
    const a = std.testing.allocator;
    var ctx = CloseCtx{ .app = undefined, .key = "main" };
    const h = try ClosingHandler.create(a, &ctx);
    var out: ?*anyopaque = @ptrFromInt(0x1);
    const wrong = piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Windowing.AppWindow;{cfa788b3-643b-5c5e-ad4e-321d48a82acd});rc(Microsoft.UI.Windowing.AppWindowClosingEventArgs;{1140827c-fe0a-5268-bc2b-f4492c2ccb49}))",
    );
    try std.testing.expectEqual(abi.hrFromBits(abi.E_NOINTERFACE), ClosingHandler.static_vtbl.base.QueryInterface(@ptrCast(h), &wrong, @ptrCast(&out)));
    try std.testing.expect(out == null);
    _ = ClosingHandler.release(@ptrCast(h));
}

test "W2b: canClose guard vetoes closing when false and allows when true" {
    const a = std.testing.allocator;
    var wa: WindowApp = undefined;
    wa.init(a, "t", "main", .{ .title = "t" }, .{ .ctx = undefined, .mount = undefined });
    defer wa.deinit();
    defer wa.windows.deinit();

    var hits: usize = 0;
    const Guard = struct {
        fn veto(raw: *anyopaque) bool {
            const p: *usize = @ptrCast(@alignCast(raw));
            p.* += 1;
            return false;
        }
    };
    wa.installCanClose("main", Guard.veto, @ptrCast(&hits));
    try std.testing.expect(wa.canClose("other"));
    try std.testing.expect(!wa.canClose("main"));
    try std.testing.expectEqual(@as(usize, 1), hits);
    const dummy = try a.create(WindowEntry);
    defer a.destroy(dummy);
    dummy.* = .{ .key = "main", .window = undefined, .persistence_id = null, .adapter = undefined };
    try wa.windows.put("main", dummy);
    wa.close("main");
    try std.testing.expectEqual(@as(usize, 1), wa.windows.count());
    wa.installCanClose("main", struct {
        fn allow(_: *anyopaque) bool {
            return true;
        }
    }.allow, @ptrCast(&hits));
    try std.testing.expectEqual(@as(usize, 1), wa.can_close.count());
    try std.testing.expect(wa.canClose("main"));
}

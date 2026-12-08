const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const log = @import("zig_winrt").log;
const w = @import("win32");

const adapter_mod = @import("../ui/adapter.zig");
const component_mod = @import("../ui/component.zig");
const i18n_app_lang = @import("../ui/i18n_app_lang.zig");
const app = @import("app.zig");
const bootstrap = @import("bootstrap.zig");
const dispatcher_mod = @import("dispatcher.zig");
const env_bridges = @import("env_bridges.zig");
const overrides_mod = @import("overrides.zig");
const resources = @import("resources.zig");
const window_mod = @import("window.zig");

pub const LaunchedFn = *const fn (ctx: *anyopaque, host: *Host) void;

pub const Host = struct {
    allocator: std.mem.Allocator,
    tag: []const u8,
    title: []const u8,
    on_launched: LaunchedFn,
    ctx: *anyopaque,

    init_callback: app.InitCallback = undefined,
    overrides: overrides_mod.Overrides = undefined,
    application: ?*anyopaque = null,
    window: ?window_mod.Window = null,
    backdrop: window_mod.Window.Backdrop = .none,
    extends_content_into_title_bar: bool = false,
    min_width: ?i32 = null,
    min_height: ?i32 = null,
    title_bar_height: ?window_mod.Window.TitleBarHeight = null,
    icon_path: ?[]const u8 = null,
    statics: ?gen.IApplicationStatics = null,
    dispatcher: ?dispatcher_mod.Dispatcher = null,
    failed: bool = false,
    closing: bool = false,
    devtools_io: ?std.Io = null,
    devtools_environ: ?*const std.process.Environ.Map = null,

    pub fn init(
        self: *Host,
        allocator: std.mem.Allocator,
        tag: []const u8,
        title: []const u8,
        ctx: *anyopaque,
        on_launched: LaunchedFn,
    ) void {
        self.* = .{
            .allocator = allocator,
            .tag = tag,
            .title = title,
            .ctx = ctx,
            .on_launched = on_launched,
        };
        self.init_callback = app.InitCallback.init(@ptrCast(self), onInit);
        self.overrides = overrides_mod.Overrides.init(@ptrCast(self), onLaunchedThunk);
    }

    pub fn attach(self: *Host, root: *anyopaque) void {
        const win = self.window orelse {
            self.failed = true;
            return;
        };
        win.setContent(root) catch |e| {
            log.err("{s}: setContent failed: {s}\n", .{ self.tag, @errorName(e) });
            self.failed = true;
            return;
        };
        win.activate() catch |e| {
            log.err("{s}: activate failed: {s}\n", .{ self.tag, @errorName(e) });
            self.failed = true;
            return;
        };
        win.addClosed(self.allocator, self, onClosed) catch |e| {
            log.err("{s}: addClosed failed: {s} HRESULT=0x{X:0>8}\n", .{ self.tag, @errorName(e), abi.lastHresult() });
        };
        log.status("{s}: window up\n", .{self.tag});
    }

    pub fn run(self: *Host) !void {
        _ = w.kernel32.AttachConsole(w.system.console.ATTACH_PARENT_PROCESS);
        log.status("=== {s} (WinAppSDK {s}) ===\n", .{ self.tag, bootstrap.version });
        bootstrap.bootstrap() catch |e| {
            log.err("{s}: bootstrap failed: {s}\n", .{ self.tag, @errorName(e) });
            return e;
        };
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
    }

    fn startDevtools(self: *Host) void {
        const opts = @import("devtools_options");
        if (!opts.enable_devtools) return;
        if (self.devtools_io == null or self.devtools_environ == null or self.window == null) {
            log.err("{s}: devtools enabled but io/environ/window missing\n", .{self.tag});
            return;
        }
        self.startDevtoolsNow();
    }

    fn startDevtoolsNow(self: *Host) void {
        const io = self.devtools_io orelse return;
        const environ = self.devtools_environ orelse return;
        const win = self.window orelse return;
        const dispatcher = self.dispatcher orelse {
            log.err("{s}: devtools no dispatcher for UIA bridge\n", .{self.tag});
            return;
        };

        var root_raw: ?*anyopaque = null;
        _ = win.iface.vtbl.get_Content(win.iface.ptr, &root_raw);
        const root_inspectable = root_raw orelse {
            log.err("{s}: devtools no window content for UIA\n", .{self.tag});
            return;
        };
        const root: *anyopaque = root_inspectable;
        const executor_ctx = self.allocator.create(@import("../devtools/executor.zig").Context) catch return;
        executor_ctx.* = .{ .allocator = self.allocator, .root = root };
        const br = self.allocator.create(@import("../devtools/bridge.zig").Bridge) catch return;
        br.* = .{
            .io = io,
            .allocator = self.allocator,
            .dispatcher = dispatcher,
            .ui_ctx = @ptrCast(executor_ctx),
            .execute = @import("../devtools/executor.zig").execute,
        };
        var hwnd: w.foundation.HWND = undefined;
        var ok = false;
        var attempt: usize = 0;
        while (attempt < 20) : (attempt += 1) {
            hwnd = win.getHwnd() catch {
                w.kernel32.Sleep(50);
                continue;
            };
            ok = true;
            break;
        }
        if (!ok) {
            hwnd = w.user32.GetActiveWindow() orelse {
                log.err("{s}: devtools no HWND (IWindowNative + GetActiveWindow both failed)\n", .{self.tag});
                return;
            };
            log.status("{s}: devtools HWND via GetActiveWindow\n", .{self.tag});
        }
        @import("../devtools/mod.zig").start(
            self.allocator,
            io,
            environ,
            br,
            @intFromPtr(hwnd),
            self.title,
            self.tag,
            null,
        ) catch |e| {
            log.err("{s}: devtools start failed: {s}\n", .{ self.tag, @errorName(e) });
        };
    }

    fn runMessageLoop(self: *Host) void {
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
    const h: *Host = @ptrCast(@alignCast(raw));
    const created = app.createApplication(h.allocator, @ptrCast(&h.overrides)) catch |e| {
        log.err("{s}: createApplication failed: {s} HRESULT=0x{X:0>8}\n", .{ h.tag, @errorName(e), abi.lastHresult() });
        h.failed = true;
        return;
    };
    h.application = created.composed.ptr;
    h.overrides.outer = created.inner;
    if (!h.overrides.prepareProvider())
        log.err("{s}: warning: metadata provider pre-create failed\n", .{h.tag});
    log.status("{s}: Application created\n", .{h.tag});
}

fn onLaunchedThunk(raw: *anyopaque) callconv(.c) void {
    const h: *Host = @ptrCast(@alignCast(raw));
    log.trace("{s}: OnLaunched\n", .{h.tag});
    resources.install(h.allocator, h.application.?) catch |e| {
        log.err("{s}: resources.install failed: {s}\n", .{ h.tag, @errorName(e) });
    };
    var win = window_mod.create(h.allocator) catch |e| {
        log.err("{s}: window.create failed: {s}\n", .{ h.tag, @errorName(e) });
        h.failed = true;
        return;
    };
    win.setTitle(h.allocator, h.title) catch {};
    if (h.icon_path) |icon_path| {
        win.setIcon(h.allocator, icon_path) catch |e| {
            log.err("{s}: setIcon failed: {s}\n", .{ h.tag, @errorName(e) });
        };
    }
    if (h.backdrop != .none) {
        win.setBackdrop(h.allocator, h.backdrop) catch |e| {
            log.err("{s}: setBackdrop failed: {s}\n", .{ h.tag, @errorName(e) });
        };
    }
    if (h.extends_content_into_title_bar) {
        win.setExtendsContentIntoTitleBar(true) catch |e| {
            log.err("{s}: setExtendsContentIntoTitleBar failed: {s}\n", .{ h.tag, @errorName(e) });
        };
        if (h.title_bar_height) |opt| {
            win.setTitleBarHeightOption(opt) catch |e| {
                log.err("{s}: setTitleBarHeightOption failed: {s}\n", .{ h.tag, @errorName(e) });
            };
        }
    }
    if (h.min_width != null or h.min_height != null) {
        log.trace("{s}: applying min size {d}x{d}\n", .{ h.tag, h.min_width orelse -1, h.min_height orelse -1 });
        win.setMinSize(h.min_width, h.min_height);
    }
    h.window = win;
    if (dispatcher_mod.Dispatcher.fromWindow(h.allocator, win.iface)) |d| {
        h.dispatcher = d;
        log.trace("{s}: dispatcher queue resolved\n", .{h.tag});
    } else |e| {
        log.err("{s}: dispatcher resolve failed: {s} HRESULT=0x{X:0>8}\n", .{ h.tag, @errorName(e), abi.lastHresult() });
    }
    h.on_launched(h.ctx, h);
    h.startDevtools();
}

fn onClosed(ctx: *anyopaque) callconv(.c) void {
    const h: *Host = @ptrCast(@alignCast(ctx));
    h.closing = true;
    w.user32.PostQuitMessage(0);
}

pub fn RunOptions(comptime Input: type) type {
    return struct {
        title: []const u8,
        tag: []const u8 = "zigwinui-reactor",
        input: Input = {},
        backdrop: window_mod.Window.Backdrop = .none,
        extends_content_into_title_bar: bool = false,
        min_width: ?i32 = null,
        min_height: ?i32 = null,
        title_bar_height: ?window_mod.Window.TitleBarHeight = null,
        icon_path: ?[]const u8 = null,
        on_resources: ?*const fn (allocator: std.mem.Allocator, application: *anyopaque) void = null,
        io: ?std.Io = null,
        environ: ?*const std.process.Environ.Map = null,
    };
}

pub fn runComponent(
    comptime Spec: type,
    options: RunOptions(Spec.Input),
    allocator: std.mem.Allocator,
) !void {
    const ComponentHost = component_mod.ComponentHost(Spec);

    const State = struct {
        allocator: std.mem.Allocator,
        input: Spec.Input,
        adapter: adapter_mod.WinUiAdapter,
        on_resources: ?*const fn (std.mem.Allocator, *anyopaque) void,
        comp: ?*ComponentHost = null,
        host: Host = undefined,

        fn dispatcherEnqueue(
            d_raw: *anyopaque,
            target: *anyopaque,
            invoke: *const fn (*anyopaque) callconv(.c) void,
        ) bool {
            const d: *dispatcher_mod.Dispatcher = @ptrCast(@alignCast(d_raw));
            return d.enqueue(target, invoke);
        }

        fn clearWindowContent(raw: *anyopaque) void {
            const win: *window_mod.Window = @ptrCast(@alignCast(raw));
            win.clearContent() catch |e| {
                log.err("clearWindowContent failed: {s}\n", .{@errorName(e)});
            };
        }

        fn onLaunched(raw: *anyopaque, host: *Host) void {
            const s: *@This() = @ptrCast(@alignCast(raw));
            if (s.on_resources) |cb| cb(s.allocator, host.application.?);
            i18n_app_lang.enable();
            const comp = ComponentHost.create(s.allocator, s.input, null, s.adapter.asAdapter()) catch |e| {
                std.debug.print("{s}: ComponentHost.create failed: {s}\n", .{ host.tag, @errorName(e) });
                host.failed = true;
                return;
            };
            s.comp = comp;
            if (host.dispatcher) |*d| {
                comp.setDispatcherBridge(
                    @ptrCast(d),
                    dispatcherEnqueue,
                    @ptrCast(comp),
                    refreshThunk,
                    false,
                );
                if (host.window) |*win| {
                    comp.setWindowSizeBridge(@ptrCast(win), env_bridges.windowSizeWatch);
                    comp.setHighContrastBridge(@ptrCast(win), env_bridges.highContrastWatch);
                    comp.setThemeRootBridge(@ptrCast(win), env_bridges.themeWatch);
                    comp.setHcSchemeBridge(@ptrCast(win), env_bridges.hcSchemeWatch);
                    comp.setRootClearBridge(@ptrCast(win), clearWindowContent);
                    comp.setDpiBridge(@ptrCast(win), env_bridges.dpiWatch);
                    comp.setPlatformBridge(@ptrCast(win), env_bridges.platformWatch);
                }
            }
            comp.render();
            const root_id = comp.rootId() orelse {
                std.debug.print("{s}: missing root\n", .{host.tag});
                host.failed = true;
                return;
            };
            const root = s.adapter.get(root_id) catch {
                std.debug.print("{s}: missing root object\n", .{host.tag});
                host.failed = true;
                return;
            };
            host.attach(root);
            if (comp.hooks.title_bar_slot) |slot| {
                if (slot.obj) |element| {
                    if (host.window) |win| {
                        win.setExtendsContentIntoTitleBar(true) catch |e| {
                            log.err("{s}: setExtendsContentIntoTitleBar failed: {s}\n", .{ host.tag, @errorName(e) });
                        };
                        win.setTitleBar(element) catch |e| {
                            log.err("{s}: setTitleBar failed: {s}\n", .{ host.tag, @errorName(e) });
                        };
                        if (comp.hooks.title_bar_height) |height_raw| {
                            const opt: window_mod.Window.TitleBarHeight = @fromBackingInt(@intCast(height_raw));
                            win.setTitleBarHeightOption(opt) catch |e| {
                                log.err("{s}: setTitleBarHeightOption failed: {s}\n", .{ host.tag, @errorName(e) });
                            };
                            if (opt == .tall) {
                                var fe = window_mod.query(element, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl) catch null;
                                if (fe) |*f| {
                                    defer f.deinit();
                                    abi.check(f.vtbl.put_Height(f.ptr, 48)) catch |e| {
                                        log.err("{s}: title bar control Height failed: {s}\n", .{ host.tag, @errorName(e) });
                                    };
                                }
                            }
                        }
                    }
                }
            }
            if (host.dispatcher != null) {
                if (@hasDecl(Spec, "onDispatcherReady")) {
                    Spec.onDispatcherReady(comp);
                }
            }
        }

        fn refreshThunk(raw: *anyopaque) void {
            const comp: *ComponentHost = @ptrCast(@alignCast(raw));
            comp.refresh();
        }
    };

    const state = try allocator.create(State);
    state.* = .{
        .allocator = allocator,
        .input = options.input,
        .adapter = adapter_mod.WinUiAdapter.init(allocator),
        .on_resources = options.on_resources,
    };
    state.host.init(allocator, options.tag, options.title, @ptrCast(state), State.onLaunched);
    state.host.backdrop = options.backdrop;
    state.host.extends_content_into_title_bar = options.extends_content_into_title_bar;
    state.host.min_width = options.min_width;
    state.host.min_height = options.min_height;
    state.host.title_bar_height = options.title_bar_height;
    state.host.icon_path = options.icon_path;
    state.host.devtools_io = options.io;
    state.host.devtools_environ = options.environ;
    try state.host.run();
}

test "Host.init wires the callbacks without touching COM" {
    const gpa = std.testing.allocator;
    var dummy: u8 = 0;
    var h: Host = undefined;
    h.init(gpa, "test", "test window", @ptrCast(&dummy), struct {
        fn go(_: *anyopaque, _: *Host) void {}
    }.go);
    try std.testing.expectEqualStrings("test", h.tag);
    try std.testing.expectEqualStrings("test window", h.title);
    try std.testing.expect(!h.failed);
}

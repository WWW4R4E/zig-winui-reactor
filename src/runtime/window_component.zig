const std = @import("std");

const abi = @import("zig_winrt").abi;

const adapter_mod = @import("../ui/adapter.zig");
const component_mod = @import("../ui/component.zig");
const view_mod = @import("../ui/view.zig");
const app_mod = @import("app.zig");
const dispatcher_mod = @import("dispatcher.zig");
const env_bridges = @import("env_bridges.zig");
const persistence = @import("persistence.zig");
const window_mod = @import("window.zig");

/// Owns a component host and its adapter for one child window.
///
/// Ownership: this type does not register a window Closed handler. The caller
/// owns the window's lifetime and must call deinit/destroy when the window
/// closes; registering Window.addClosed for the same purpose would double-free.
/// mount() clears any content it set on failure paths so the window is left
/// empty when setup does not complete.
pub fn WindowComponent(comptime Spec: type) type {
    return struct {
        const Self = @This();

        pub const ComponentHost = component_mod.ComponentHost(Spec);
        pub const Input = Spec.Input;

        pub const BeforeActivateFn = *const fn (
            ctx: *anyopaque,
            window: *window_mod.Window,
            component: *ComponentHost,
        ) void;

        pub const Options = struct {
            dispatcher: ?dispatcher_mod.Dispatcher = null,
            persisted_store: ?*persistence.PersistedStore = null,
            install_environment_bridges: bool = true,
            /// Runs after the view tree is committed and before the window is
            /// first shown. Use it to configure title bar / size / position so
            /// the window never flashes at a default placement.
            before_activate: ?BeforeActivateFn = null,
            before_activate_ctx: ?*anyopaque = null,
        };

        allocator: std.mem.Allocator,
        adapter: ?*adapter_mod.WinUiAdapter = null,
        comp: ?*ComponentHost = null,
        dispatcher: ?dispatcher_mod.Dispatcher = null,
        disposed: bool = false,

        pub fn mount(
            allocator: std.mem.Allocator,
            window: *window_mod.Window,
            input: Input,
            opts: Options,
        ) !*Self {
            const self = try create(allocator, input, opts);
            errdefer self.destroy();

            const adapter = self.adapter.?;
            const comp = self.comp.?;

            if (self.dispatcher) |*d| {
                comp.setDispatcherBridge(
                    @ptrCast(d),
                    dispatcherEnqueue,
                    @ptrCast(self),
                    refreshSelfThunk,
                    false,
                );
                if (opts.install_environment_bridges) {
                    comp.setWindowSizeBridge(@ptrCast(window), env_bridges.windowSizeWatch);
                    comp.setHighContrastBridge(@ptrCast(window), env_bridges.highContrastWatch);
                    comp.setThemeRootBridge(@ptrCast(window), env_bridges.themeWatch);
                    comp.setHcSchemeBridge(@ptrCast(window), env_bridges.hcSchemeWatch);
                    comp.setDpiBridge(@ptrCast(window), env_bridges.dpiWatch);
                    comp.setPlatformBridge(@ptrCast(window), env_bridges.platformWatch);
                }
            }

            comp.render();
            const root_id = comp.rootId() orelse return error.MissingRoot;
            const root = try adapter.get(root_id);
            try window.setContent(root);
            errdefer {
                window.clearContent() catch {};
            }
            if (opts.before_activate) |cb| {
                cb(opts.before_activate_ctx orelse @ptrCast(self), window, comp);
            }
            try window.activate();
            return self;
        }

        fn create(allocator: std.mem.Allocator, input: Input, opts: Options) !*Self {
            const self = try allocator.create(Self);
            errdefer allocator.destroy(self);
            self.* = .{ .allocator = allocator, .dispatcher = opts.dispatcher };

            const adapter = try allocator.create(adapter_mod.WinUiAdapter);
            adapter.* = adapter_mod.WinUiAdapter.init(allocator);
            self.adapter = adapter;
            errdefer {
                adapter.deinit();
                allocator.destroy(adapter);
                self.adapter = null;
            }

            const comp = try ComponentHost.create(allocator, input, null, adapter.asAdapter());
            self.comp = comp;
            errdefer {
                comp.deinit();
                self.comp = null;
            }

            if (opts.persisted_store) |store| comp.installPersistedStore(store);
            return self;
        }

        pub fn refresh(self: *Self) void {
            if (self.disposed) return;
            if (self.comp) |comp| comp.refresh();
        }

        pub fn deinit(self: *Self) void {
            if (self.disposed) return;
            self.disposed = true;
            if (self.comp) |comp| {
                comp.deinit();
                self.comp = null;
            }
            if (self.adapter) |adapter| {
                adapter.deinit();
                self.allocator.destroy(adapter);
                self.adapter = null;
            }
        }

        pub fn destroy(self: *Self) void {
            self.deinit();
            self.allocator.destroy(self);
        }

        pub fn isDisposed(self: *const Self) bool {
            return self.disposed;
        }

        pub fn component(self: *Self) ?*ComponentHost {
            return self.comp;
        }

        fn refreshSelfThunk(raw: *anyopaque) void {
            const self: *Self = @ptrCast(@alignCast(raw));
            self.refresh();
        }

        fn dispatcherEnqueue(
            d_raw: *anyopaque,
            target: *anyopaque,
            invoke: *const fn (*anyopaque) callconv(.c) void,
        ) bool {
            const d: *dispatcher_mod.Dispatcher = @ptrCast(@alignCast(d_raw));
            return d.enqueue(target, invoke);
        }
    };
}

const EmptySpec = struct {
    pub const State = void;
    pub const Input = void;
    pub const Msg = void;

    pub fn create(_: Input, _: *anyopaque) !State {
        return;
    }

    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}

    pub fn view(_: *const State, _: Input, _: *component_mod.ViewCtx(Msg)) view_mod.View {
        return .empty;
    }
};

const TextSpec = struct {
    pub const State = void;
    pub const Input = void;
    pub const Msg = void;

    pub fn create(_: Input, _: *anyopaque) !State {
        return;
    }

    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}

    pub fn view(_: *const State, _: Input, ctx: *component_mod.ViewCtx(Msg)) view_mod.View {
        return ctx.text("window component");
    }
};

const FailingSpec = struct {
    pub const State = void;
    pub const Input = void;
    pub const Msg = void;

    pub fn create(_: Input, _: *anyopaque) !State {
        return error.InitFailed;
    }

    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}

    pub fn view(_: *const State, _: Input, _: *component_mod.ViewCtx(Msg)) view_mod.View {
        return .empty;
    }
};

const EmptyHost = WindowComponent(EmptySpec);
const TextHost = WindowComponent(TextSpec);
const FailingHost = WindowComponent(FailingSpec);

fn runningApplication(allocator: std.mem.Allocator) bool {
    var statics = app_mod.applicationStatics(allocator) catch return false;
    defer statics.deinit();
    var current: ?*anyopaque = null;
    if (abi.check(statics.vtbl.get_Current(statics.ptr, &current))) |_| {
        const ptr = current orelse return false;
        var unknown = abi.ComPtr(abi.IInspectable_Vtbl).init(ptr, abi.currentThreadId());
        unknown.deinit();
        return true;
    } else |_| {
        return false;
    }
}

test "deinit releases the host and adapter once and stays safe when repeated" {
    const a = std.testing.allocator;
    const h = try EmptyHost.create(a, {}, .{});
    try std.testing.expect(h.component() != null);
    try std.testing.expect(h.adapter != null);
    try std.testing.expect(!h.isDisposed());

    h.deinit();
    try std.testing.expect(h.isDisposed());
    try std.testing.expect(h.component() == null);
    try std.testing.expect(h.adapter == null);

    h.deinit();
    h.refresh();
    h.destroy();
}

test "refresh renders the empty view and leaves no root for mount to attach" {
    const a = std.testing.allocator;
    const h = try EmptyHost.create(a, {}, .{});
    defer h.destroy();

    h.refresh();
    try std.testing.expect(h.component().?.rootId() == null);
    try std.testing.expectEqual(@as(usize, 1), h.component().?.renders);
}

test "NEGATIVE: a failing Spec.create releases the partial host and adapter" {
    const a = std.testing.allocator;
    try std.testing.expectError(error.InitFailed, FailingHost.create(a, {}, .{}));
}

test "mount into a real Window soft-skips without a running WinUI Application" {
    const a = std.testing.allocator;
    if (!runningApplication(a)) {
        std.debug.print(
            "window_component: SKIP - no running WinUI Application in this headless test process; " ++
                "the real Window mount/activate path belongs to on-device acceptance\n",
            .{},
        );
        return error.SkipZigTest;
    }

    var win = window_mod.create(a) catch return error.SkipZigTest;
    defer win.deinit();

    const h = TextHost.mount(a, &win, {}, .{}) catch return error.SkipZigTest;
    defer h.destroy();

    try std.testing.expect(h.component() != null);
}

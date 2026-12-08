const std = @import("std");

const abi = @import("zig_winrt").abi;
const extras = @import("zig_winrt").extras;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const log = @import("zig_winrt").log;
const piid = @import("zig_winrt").piid;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;
const str = w.api_ms_win.core_winrt_string;

pub const PresenterConfig = struct {
    resizable: ?bool = null,
    minimizable: ?bool = null,
    maximizable: ?bool = null,
    always_on_top: ?bool = null,
    border: ?bool = null,
};

pub const Window = struct {
    object: *anyopaque,
    iface: gen.IWindow,

    pub fn deinit(self: *Window) void {
        var i = self.iface;
        i.deinit();
        var o = abi.ComPtr(abi.IInspectable_Vtbl).init(self.object, abi.currentThreadId());
        o.deinit();
    }

    pub fn setTitle(self: Window, allocator: std.mem.Allocator, title: []const u8) !void {
        var hs = try hstring.HString.initUtf8(allocator, title);
        defer hs.deinit();
        try abi.check(self.iface.vtbl.put_Title(self.iface.ptr, hs.handle));
    }

    pub fn setContent(self: Window, content: *anyopaque) !void {
        try abi.check(self.iface.vtbl.put_Content(self.iface.ptr, content));
    }

    pub fn clearContent(self: Window) !void {
        try abi.check(self.iface.vtbl.put_Content(self.iface.ptr, null));
    }

    pub fn setIcon(self: Window, allocator: std.mem.Allocator, icon_path: []const u8) !void {
        var aw = try self.appWindow();
        defer aw.deinit();
        var hs = try hstring.HString.initUtf8(allocator, icon_path);
        defer hs.deinit();
        try abi.check(aw.vtbl.SetIcon(aw.ptr, hs.handle));
        log.trace("window: icon set to {s}\n", .{icon_path});
    }

    pub fn activate(self: Window) !void {
        try abi.check(self.iface.vtbl.Activate(self.iface.ptr));
        log.trace("window: activated\n", .{});
    }

    pub const Backdrop = enum {
        none,
        mica,
        mica_alt,
        desktop_acrylic,
    };

    pub fn setBackdrop(self: Window, allocator: std.mem.Allocator, kind: Backdrop) !void {
        if (kind == .none) return;
        var win2 = try query(self.object, &gen.IID_IWindow2, gen.IWindow2_Vtbl);
        defer win2.deinit();

        const backdrop = switch (kind) {
            .none => unreachable,
            .mica, .mica_alt => try createComposable(
                allocator,
                gen.class_id_MicaBackdrop,
                &gen.IID_IMicaBackdropFactory,
                gen.IMicaBackdropFactory_Vtbl,
            ),
            .desktop_acrylic => try createComposable(
                allocator,
                gen.class_id_DesktopAcrylicBackdrop,
                &gen.IID_IDesktopAcrylicBackdropFactory,
                gen.IDesktopAcrylicBackdropFactory_Vtbl,
            ),
        };
        defer releaseObject(backdrop);
        try abi.check(win2.vtbl.put_SystemBackdrop(win2.ptr, backdrop));
        log.trace("window: backdrop set\n", .{});
    }

    pub fn setExtendsContentIntoTitleBar(self: Window, enabled: bool) !void {
        try abi.check(self.iface.vtbl.put_ExtendsContentIntoTitleBar(self.iface.ptr, enabled));
    }

    pub fn setTitleBar(self: Window, element: *anyopaque) !void {
        try abi.check(self.iface.vtbl.SetTitleBar(self.iface.ptr, element));
    }

    pub const TitleBarHeight = enum(i32) {
        standard = 0,
        tall = 1,
        collapsed = 2,
    };

    pub fn setTitleBarHeightOption(self: Window, option: TitleBarHeight) !void {
        var win2 = try query(self.object, &gen.IID_IWindow2, gen.IWindow2_Vtbl);
        defer win2.deinit();
        var appwin_raw: ?*anyopaque = null;
        try abi.check(win2.vtbl.get_AppWindow(win2.ptr, &appwin_raw));
        const appwin_obj = appwin_raw orelse return error.NoAppWindow;
        var appwin = abi.ComPtr(abi.IInspectable_Vtbl).init(appwin_obj, abi.currentThreadId());
        defer appwin.deinit();
        var tb_raw: ?*anyopaque = null;
        var iaw = try query(appwin_obj, &gen.IID_IAppWindow, gen.IAppWindow_Vtbl);
        defer iaw.deinit();
        try abi.check(iaw.vtbl.get_TitleBar(iaw.ptr, &tb_raw));
        const tb_obj = tb_raw orelse return error.NoTitleBar;
        var tb2 = try query(tb_obj, &gen.IID_IAppWindowTitleBar2, gen.IAppWindowTitleBar2_Vtbl);
        defer tb2.deinit();
        releaseObject(tb_obj);
        try abi.check(tb2.vtbl.put_PreferredHeightOption(tb2.ptr, @backingInt(option)));
    }

    pub fn getHwnd(self: Window) !w.foundation.HWND {
        var native = try query(self.object, &extras.IID_IWindowNative, extras.IWindowNative_Vtbl);
        defer native.deinit();
        var hwnd: w.foundation.HWND = undefined;
        try abi.check(native.vtbl.get_WindowHandle(native.ptr, &hwnd));
        return hwnd;
    }

    pub fn appWindow(self: Window) !abi.ComPtr(gen.IAppWindow_Vtbl) {
        var win2 = try query(self.object, &gen.IID_IWindow2, gen.IWindow2_Vtbl);
        defer win2.deinit();
        var raw: ?*anyopaque = null;
        try abi.check(win2.vtbl.get_AppWindow(win2.ptr, &raw));
        const obj = raw orelse return error.NoAppWindow;
        return query(obj, &gen.IID_IAppWindow, gen.IAppWindow_Vtbl);
    }

    pub fn getPosition(self: Window) !gen.PointInt32 {
        var aw = try self.appWindow();
        defer aw.deinit();
        var pos: gen.PointInt32 = undefined;
        try abi.check(aw.vtbl.get_Position(aw.ptr, &pos));
        return pos;
    }

    pub fn setPosition(self: Window, x: i32, y: i32) !void {
        var aw = try self.appWindow();
        defer aw.deinit();
        try abi.check(aw.vtbl.Move(aw.ptr, .{ .X = x, .Y = y }));
    }

    pub fn getSize(self: Window) !gen.SizeInt32 {
        var aw = try self.appWindow();
        defer aw.deinit();
        var size: gen.SizeInt32 = undefined;
        try abi.check(aw.vtbl.get_Size(aw.ptr, &size));
        return size;
    }

    pub fn setSize(self: Window, width: i32, height: i32) !void {
        var aw = try self.appWindow();
        defer aw.deinit();
        try abi.check(aw.vtbl.Resize(aw.ptr, .{ .Width = width, .Height = height }));
    }

    pub fn applyPresenter(self: Window, cfg: PresenterConfig) void {
        var aw = self.appWindow() catch |e| {
            log.err("window: appWindow (presenter) failed: {s}\n", .{@errorName(e)});
            return;
        };
        defer aw.deinit();
        var raw: ?*anyopaque = null;
        abi.check(aw.vtbl.get_Presenter(aw.ptr, &raw)) catch |e| {
            log.err("window: get_Presenter failed: {s}\n", .{@errorName(e)});
            return;
        };
        const pobj = raw orelse return;
        var p = query(pobj, &gen.IID_IOverlappedPresenter, gen.IOverlappedPresenter_Vtbl) catch |e| {
            log.err("window: QI IOverlappedPresenter failed: {s}\n", .{@errorName(e)});
            releaseObject(pobj);
            return;
        };
        defer p.deinit();
        releaseObject(pobj);

        if (cfg.resizable) |v| abi.check(p.vtbl.put_IsResizable(p.ptr, v)) catch |e| {
            log.err("window: put_IsResizable failed: {s}\n", .{@errorName(e)});
        };
        if (cfg.minimizable) |v| abi.check(p.vtbl.put_IsMinimizable(p.ptr, v)) catch |e| {
            log.err("window: put_IsMinimizable failed: {s}\n", .{@errorName(e)});
        };
        if (cfg.maximizable) |v| abi.check(p.vtbl.put_IsMaximizable(p.ptr, v)) catch |e| {
            log.err("window: put_IsMaximizable failed: {s}\n", .{@errorName(e)});
        };
        if (cfg.always_on_top) |v| abi.check(p.vtbl.put_IsAlwaysOnTop(p.ptr, v)) catch |e| {
            log.err("window: put_IsAlwaysOnTop failed: {s}\n", .{@errorName(e)});
        };
        if (cfg.border) |v| {
            var has_tb: bool = true;
            _ = p.vtbl.get_HasTitleBar(p.ptr, &has_tb);
            abi.check(p.vtbl.SetBorderAndTitleBar(p.ptr, v, has_tb)) catch |e| {
                log.err("window: SetBorderAndTitleBar failed: {s}\n", .{@errorName(e)});
            };
        }
    }

    pub fn setMinSize(self: Window, width: ?i32, height: ?i32) void {
        var aw = self.appWindow() catch |e| {
            log.err("window: appWindow (min-size) failed: {s}\n", .{@errorName(e)});
            return;
        };
        defer aw.deinit();
        var raw: ?*anyopaque = null;
        abi.check(aw.vtbl.get_Presenter(aw.ptr, &raw)) catch return;
        const pobj = raw orelse return;
        defer releaseObject(pobj);
        var p3 = query(pobj, &gen.IID_IOverlappedPresenter3, gen.IOverlappedPresenter3_Vtbl) catch |e| {
            log.err("window: IOverlappedPresenter3 QI failed (min-size): {s}\n", .{@errorName(e)});
            return;
        };
        defer p3.deinit();

        var f = propertyValueStatics(self) catch return;
        defer f.deinit();

        if (width) |v| {
            var boxed: ?*anyopaque = null;
            if (abi.check(f.vtbl.CreateInt32(f.ptr, v, &boxed))) |_| {
                defer if (boxed) |b| releaseObject(b);
                abi.check(p3.vtbl.put_PreferredMinimumWidth(p3.ptr, boxed)) catch |e| {
                    log.err("window: put_MinWidth failed: {s}\n", .{@errorName(e)});
                };
            } else |e| {
                log.err("window: CreateInt32(min-width) failed: {s}\n", .{@errorName(e)});
            }
        }
        if (height) |v| {
            var boxed: ?*anyopaque = null;
            if (abi.check(f.vtbl.CreateInt32(f.ptr, v, &boxed))) |_| {
                defer if (boxed) |b| releaseObject(b);
                abi.check(p3.vtbl.put_PreferredMinimumHeight(p3.ptr, boxed)) catch |e| {
                    log.err("window: put_MinHeight failed: {s}\n", .{@errorName(e)});
                };
            } else |e| {
                log.err("window: CreateInt32(min-height) failed: {s}\n", .{@errorName(e)});
            }
        }
    }

    pub fn setMaxSize(self: Window, width: ?i32, height: ?i32) void {
        var aw = self.appWindow() catch |e| {
            log.err("window: appWindow (max-size) failed: {s}\n", .{@errorName(e)});
            return;
        };
        defer aw.deinit();
        var raw: ?*anyopaque = null;
        abi.check(aw.vtbl.get_Presenter(aw.ptr, &raw)) catch return;
        const pobj = raw orelse return;
        defer releaseObject(pobj);
        var p3 = query(pobj, &gen.IID_IOverlappedPresenter3, gen.IOverlappedPresenter3_Vtbl) catch |e| {
            log.err("window: IOverlappedPresenter3 QI failed (max-size): {s}\n", .{@errorName(e)});
            return;
        };
        defer p3.deinit();

        var f = propertyValueStatics(self) catch return;
        defer f.deinit();
        if (width) |v| {
            var boxed: ?*anyopaque = null;
            if (abi.check(f.vtbl.CreateInt32(f.ptr, v, &boxed))) |_| {
                defer if (boxed) |b| releaseObject(b);
                abi.check(p3.vtbl.put_PreferredMaximumWidth(p3.ptr, boxed)) catch |e| {
                    log.err("window: put_MaxWidth failed: {s}\n", .{@errorName(e)});
                };
            } else |e| {
                log.err("window: CreateInt32(max-width) failed: {s}\n", .{@errorName(e)});
            }
        }
        if (height) |v| {
            var boxed: ?*anyopaque = null;
            if (abi.check(f.vtbl.CreateInt32(f.ptr, v, &boxed))) |_| {
                defer if (boxed) |b| releaseObject(b);
                abi.check(p3.vtbl.put_PreferredMaximumHeight(p3.ptr, boxed)) catch |e| {
                    log.err("window: put_MaxHeight failed: {s}\n", .{@errorName(e)});
                };
            } else |e| {
                log.err("window: CreateInt32(max-height) failed: {s}\n", .{@errorName(e)});
            }
        }
    }

    pub fn setBorderAndTitleBar(self: Window, border: bool, title_bar: bool) void {
        var aw = self.appWindow() catch |e| {
            log.err("window: appWindow (border) failed: {s}\n", .{@errorName(e)});
            return;
        };
        defer aw.deinit();
        var raw: ?*anyopaque = null;
        abi.check(aw.vtbl.get_Presenter(aw.ptr, &raw)) catch return;
        const pobj = raw orelse return;
        defer releaseObject(pobj);
        var p = query(pobj, &gen.IID_IOverlappedPresenter, gen.IOverlappedPresenter_Vtbl) catch |e| {
            log.err("window: QI IOverlappedPresenter failed (border): {s}\n", .{@errorName(e)});
            return;
        };
        defer p.deinit();
        abi.check(p.vtbl.SetBorderAndTitleBar(p.ptr, border, title_bar)) catch |e| {
            log.err("window: SetBorderAndTitleBar failed: {s}\n", .{@errorName(e)});
        };
    }

    pub fn setPresenterKind(self: Window, kind: i32) void {
        var aw = self.appWindow() catch |e| {
            log.err("window: appWindow (presenter kind) failed: {s}\n", .{@errorName(e)});
            return;
        };
        defer aw.deinit();
        abi.check(aw.vtbl.SetPresenter_2(aw.ptr, kind)) catch |e| {
            log.err("window: SetPresenter failed: {s}\n", .{@errorName(e)});
        };
    }

    pub fn resizeClient(self: Window, width: i32, height: i32) void {
        var aw = self.appWindow() catch |e| {
            log.err("window: appWindow (resize client) failed: {s}\n", .{@errorName(e)});
            return;
        };
        defer aw.deinit();
        var aw2 = query(aw.ptr, &gen.IID_IAppWindow2, gen.IAppWindow2_Vtbl) catch |e| {
            log.err("window: QI IAppWindow2 failed (resize client): {s}\n", .{@errorName(e)});
            return;
        };
        defer aw2.deinit();
        abi.check(aw2.vtbl.ResizeClient(aw2.ptr, .{ .Width = width, .Height = height })) catch |e| {
            log.err("window: ResizeClient failed: {s}\n", .{@errorName(e)});
        };
    }

    pub fn setTextContent(self: Window, text: []const u8) void {
        const allocator = std.heap.page_allocator;
        const tb = createTextBlock(allocator, text) catch |e| {
            log.err("window: createTextBlock failed: {s}\n", .{@errorName(e)});
            return;
        };
        var t = query(tb, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl) catch {
            releaseObject(tb);
            return;
        };
        defer t.deinit();
        abi.check(t.vtbl.put_TextWrapping(t.ptr, 2)) catch {};
        var fe = query(tb, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl) catch {
            releaseObject(tb);
            return;
        };
        defer fe.deinit();
        abi.check(fe.vtbl.put_HorizontalAlignment(fe.ptr, 1)) catch {};
        abi.check(fe.vtbl.put_VerticalAlignment(fe.ptr, 1)) catch {};
        abi.check(fe.vtbl.put_Margin(fe.ptr, .{
            .Left = 24,
            .Top = 24,
            .Right = 24,
            .Bottom = 24,
        })) catch {};
        self.setContent(tb) catch |e| {
            log.err("window: setContent failed: {s}\n", .{@errorName(e)});
        };
        releaseObject(tb);
    }

    pub fn centerOnPrimary(self: Window, width: i32, height: i32) void {
        const sx = w.user32.GetSystemMetrics(w.ui.windows_and_messaging.SM_CXSCREEN);
        const sy = w.user32.GetSystemMetrics(w.ui.windows_and_messaging.SM_CYSCREEN);
        const px: i32 = @intCast(@divTrunc(@as(i32, @intCast(sx)) - width, 2));
        const py: i32 = @intCast(@divTrunc(@as(i32, @intCast(sy)) - height, 2));
        self.setPosition(@max(px, 0), @max(py, 0)) catch {};
        self.setSize(width, height) catch {};
    }

    pub fn setCornerPreference(self: Window, preference: u32) void {
        const hwnd = self.getHwnd() catch |e| {
            log.err("window: getHwnd (corner) failed: {s}\n", .{@errorName(e)});
            return;
        };
        var value: i32 = @intCast(preference);
        const hr = w.dwmapi.DwmSetWindowAttribute(
            hwnd,
            w.graphics.dwm.DWMWA_WINDOW_CORNER_PREFERENCE,
            &value,
            @sizeOf(i32),
        );
        if (abi.check(hr)) |_| {
            log.trace("window: corner preference set to {d}\n", .{preference});
        } else |e| {
            log.err("window: DwmSetWindowAttribute failed: {s}\n", .{@errorName(e)});
        }
    }

    pub fn addClosed(
        self: Window,
        allocator: std.mem.Allocator,
        ctx: *anyopaque,
        invoke: *const fn (*anyopaque) callconv(.c) void,
    ) !void {
        const handler = try ClosedHandler.create(allocator, ctx, invoke);
        var token: gen.EventRegistrationToken = undefined;
        const hr = self.iface.vtbl.add_Closed(self.iface.ptr, @ptrCast(handler), &token);
        _ = ClosedHandler.release(@ptrCast(handler));
        try abi.check(hr);
    }
};

const ClosedHandler = struct {
    vtbl: *const Vtbl = &static_vtbl,
    refcount: u32 = 1,
    ctx: *anyopaque,
    invoke: *const fn (*anyopaque) callconv(.c) void,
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

    pub fn create(
        allocator: std.mem.Allocator,
        ctx: *anyopaque,
        invoke: *const fn (*anyopaque) callconv(.c) void,
    ) !*ClosedHandler {
        const p = try allocator.create(ClosedHandler);
        p.* = .{ .ctx = ctx, .invoke = invoke, .allocator = allocator };
        return p;
    }

    fn guidEq(a: *const abi.Guid, b: *const abi.Guid) bool {
        return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
    }

    fn qi(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *ClosedHandler = @ptrCast(@alignCast(self));
        if (guidEq(riid, &piid.IID_TypedEventHandler_WindowClosed) or
            guidEq(riid, &IID_IUnknown) or
            guidEq(riid, &IID_IAgileObject))
        {
            s.refcount += 1;
            out.* = self;
            return abi.hrFromBits(abi.S_OK);
        }
        @as(*?*anyopaque, @ptrCast(out)).* = null;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn addRef(self: *anyopaque) callconv(.winapi) u32 {
        const s: *ClosedHandler = @ptrCast(@alignCast(self));
        s.refcount += 1;
        return s.refcount;
    }
    fn release(self: *anyopaque) callconv(.winapi) u32 {
        const s: *ClosedHandler = @ptrCast(@alignCast(self));
        s.refcount -= 1;
        const n = s.refcount;
        if (n == 0) s.allocator.destroy(s);
        return n;
    }
    fn invokeThunk(self: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *ClosedHandler = @ptrCast(@alignCast(self));
        s.invoke(s.ctx);
        return abi.hrFromBits(abi.S_OK);
    }
};

const IID_IPropertyValueStatics = abi.Guid.initString("629bdbc8-d932-4ff4-96b9-8d96c5c1e858");
const PropertyValueStatics_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    CreateEmpty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateUInt8: *const fn (*anyopaque, u8, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateInt16: *const fn (*anyopaque, i16, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateUInt16: *const fn (*anyopaque, u16, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateInt32: *const fn (*anyopaque, i32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};
fn propertyValueStatics(_: Window) !abi.ComPtr(PropertyValueStatics_Vtbl) {
    var hs = try hstring.HString.initUtf8(std.heap.page_allocator, "Windows.Foundation.PropertyValue");
    defer hs.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(hs.handle, &IID_IPropertyValueStatics, &raw));
    return abi.ComPtr(PropertyValueStatics_Vtbl).init(raw, abi.currentThreadId());
}

fn createComposable(
    allocator: std.mem.Allocator,
    class_id: []const u8,
    factory_iid: *const abi.Guid,
    comptime FactoryVtbl: type,
) !*anyopaque {
    var hs = try hstring.HString.initUtf8(allocator, class_id);
    defer hs.deinit();
    var factory_raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(hs.handle, factory_iid, &factory_raw));
    var factory = abi.ComPtr(FactoryVtbl).init(factory_raw, abi.currentThreadId());
    defer factory.deinit();
    var inner: ?*anyopaque = null;
    var instance: ?*anyopaque = null;
    try abi.check(factory.vtbl.CreateInstance(factory.ptr, null, @ptrCast(&inner), &instance));
    return instance.?;
}

pub fn create(allocator: std.mem.Allocator) !Window {
    const obj = try createComposable(allocator, gen.class_id_Window, &gen.IID_IWindowFactory, gen.IWindowFactory_Vtbl);
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IWindow, &out));
    return .{
        .object = obj,
        .iface = gen.IWindow.init(out, abi.currentThreadId()),
    };
}

fn releaseObject(obj: *anyopaque) void {
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    base.deinit();
}

pub fn query(
    obj: *anyopaque,
    iid: *const abi.Guid,
    comptime Vtbl: type,
) !abi.ComPtr(Vtbl) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(Vtbl).init(out, abi.currentThreadId());
}

pub fn activate(allocator: std.mem.Allocator, class_id: []const u8) !*anyopaque {
    var hs = try hstring.HString.initUtf8(allocator, class_id);
    defer hs.deinit();
    var raw: *w.system.win_rt.IInspectable = undefined;
    try abi.check(core.RoActivateInstance(hs.handle, &raw));
    return @ptrCast(raw);
}

pub fn createBorder(allocator: std.mem.Allocator) !*anyopaque {
    return activate(allocator, gen.class_id_Border);
}

pub fn createButton(allocator: std.mem.Allocator) !*anyopaque {
    return createComposable(allocator, gen.class_id_Button, &gen.IID_IButtonFactory, gen.IButtonFactory_Vtbl);
}

pub fn createTextBlock(allocator: std.mem.Allocator, text: []const u8) !*anyopaque {
    const obj = try activate(allocator, gen.class_id_TextBlock);
    var hs = try hstring.HString.initUtf8(allocator, text);
    defer hs.deinit();
    var tb = try query(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl);
    defer tb.deinit();
    try abi.check(tb.vtbl.put_Text(tb.ptr, hs.handle));
    return obj;
}

test "ClosedHandler vtable has IUnknown + single Invoke slot" {
    const V = ClosedHandler.Vtbl;
    try std.testing.expectEqual(@as(usize, 4 * @sizeOf(usize)), @sizeOf(V));
    try std.testing.expectEqual(@as(usize, 3 * @sizeOf(usize)), @offsetOf(V, "Invoke"));
}

test "ClosedHandler QueryInterface, Invoke, and refcount-to-free lifecycle" {
    const a = std.testing.allocator;
    var hits: u32 = 0;
    const h = try ClosedHandler.create(a, @ptrCast(&hits), struct {
        fn go(ctx: *anyopaque) callconv(.c) void {
            const p: *u32 = @ptrCast(@alignCast(ctx));
            p.* += 1;
        }
    }.go);

    var out: *anyopaque = undefined;
    const vt = ClosedHandler.static_vtbl.base;

    try abi.check(vt.QueryInterface(@ptrCast(h), &piid.IID_TypedEventHandler_WindowClosed, &out));
    try std.testing.expectEqual(@as(*anyopaque, @ptrCast(h)), out);
    try std.testing.expectEqual(@as(u32, 2), h.refcount);
    _ = vt.Release(@ptrCast(h));

    try abi.check(vt.QueryInterface(@ptrCast(h), &ClosedHandler.IID_IAgileObject, &out));
    _ = vt.Release(@ptrCast(h));

    const bogus = abi.Guid.initString("11111111-2222-3333-4444-555555555555");
    const hr = vt.QueryInterface(@ptrCast(h), &bogus, &out);
    try std.testing.expectEqual(@as(u32, abi.E_NOINTERFACE), abi.hrBits(hr));

    try abi.check(ClosedHandler.static_vtbl.Invoke(@ptrCast(h), null, null));
    try std.testing.expectEqual(@as(u32, 1), hits);

    try std.testing.expectEqual(@as(u32, 0), vt.Release(@ptrCast(h)));
}

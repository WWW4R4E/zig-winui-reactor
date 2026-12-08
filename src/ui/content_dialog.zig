const std = @import("std");
const a = std.heap.page_allocator;

const abi = @import("zig_winrt").abi;
const activation = @import("zig_winrt").activation;
const async_op = @import("zig_winrt").async_op;
const delegate = @import("zig_winrt").delegate;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const log = @import("zig_winrt").log;
const piid = @import("zig_winrt").piid;

pub const Options = struct {
    title: []const u8,
    body_xaml: []const u8,
    primary_button: []const u8 = "OK",
    secondary_button: ?[]const u8 = null,
    close_button: ?[]const u8 = null,
    default_button: ?i32 = null,
    result_tag: u8 = 0,
};

pub const Result = enum(i32) { none = 0, primary = 1, secondary = 2 };

pub const ResultSink = struct {
    on_result: *const fn (result: Result, tag: u8, user: *anyopaque) void,
    user: *anyopaque,
};
var result_sink: ?ResultSink = null;

pub fn setResultSink(sink: ResultSink) void {
    result_sink = sink;
}

var delivery: async_op.Delivery = undefined;
var delivery_ready: bool = false;

pub fn onReady(
    _: gen.WindowId,
    _: std.mem.Allocator,
    enqueue_ctx: *anyopaque,
    enqueue_fn: @TypeOf(@as(async_op.Delivery, undefined).enqueue_fn),
    _: *anyopaque,
) void {
    delivery = .{
        .enqueue_ctx = enqueue_ctx,
        .enqueue_fn = enqueue_fn,
        .on_sta = undefined,
        .user = undefined,
    };
    delivery_ready = true;
}

const sig_result = "enum(Microsoft.UI.Xaml.Controls.ContentDialogResult;i4)";
const ResultWaiter = async_op.Waiter(i32, sig_result);

const PendingResult = struct {
    tag: u8,
    func: *const fn (Result, u8, *anyopaque) void,
    user: *anyopaque,
};

fn resultOnSta(raw: *anyopaque, status: async_op.AsyncStatus, user: *anyopaque) void {
    const pending: *PendingResult = @ptrCast(@alignCast(user));
    defer a.destroy(pending);
    if (status != .completed) return;
    const value: *i32 = @ptrCast(@alignCast(raw));
    const r: Result = @fromBackingInt(@intCast(value.*));
    pending.func(r, pending.tag, pending.user);
}

var live: ?abi.ComPtr(gen.IContentDialog_Vtbl) = null;
var live_closed: bool = false;
var live_tag: u8 = 0;
var declared_open: bool = false;

pub fn isShowing() bool {
    return live != null and !live_closed;
}

pub fn currentTag() u8 {
    return live_tag;
}

pub fn sync(is_open: bool, opts: Options, anchor: ?*anyopaque) void {
    if (is_open == declared_open) return;
    declared_open = is_open;
    if (is_open) show(opts, anchor) else hide();
}

pub fn show(opts: Options, anchor: ?*anyopaque) void {
    if (live) |*old| {
        if (!live_closed) return;
        old.deinit();
        live = null;
    }
    live_closed = false;
    createAndShow(opts, anchor) catch |e| {
        log.err("content_dialog: show failed: {s} HRESULT=0x{X:0>8}\n", .{ @errorName(e), abi.lastHresult() });
    };
}

pub fn hide() void {
    var d = live orelse return;
    if (live_closed) {
        d.deinit();
        live = null;
        return;
    }
    abi.check(d.vtbl.Hide(d.ptr)) catch |e| {
        log.err("content_dialog: Hide failed: {s}\n", .{@errorName(e)});
    };
}

fn createAndShow(opts: Options, anchor: ?*anyopaque) !void {
    var factory = try activation.activationFactory(
        a,
        gen.class_id_ContentDialog,
        &gen.IID_IContentDialogFactory,
        gen.IContentDialogFactory_Vtbl,
    );
    defer factory.deinit();
    var inner: ?*anyopaque = null;
    var instance: ?*anyopaque = null;
    try abi.check(factory.vtbl.CreateInstance(factory.ptr, null, @ptrCast(&inner), &instance));
    if (inner) |i| releaseObj(i);

    var dialog = abi.ComPtr(gen.IContentDialog_Vtbl).init(instance orelse return error.NoDialog, abi.currentThreadId());
    errdefer dialog.deinit();

    if (anchor) |root_obj| {
        var root_ui = try queryInterface(root_obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
        defer root_ui.deinit();
        var xaml_root: ?*anyopaque = null;
        try abi.check(root_ui.vtbl.get_XamlRoot(root_ui.ptr, &xaml_root));
        if (xaml_root) |xr| {
            defer releaseObj(xr);
            var dlg_ui = try queryInterface(dialog.ptr, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
            defer dlg_ui.deinit();
            try abi.check(dlg_ui.vtbl.put_XamlRoot(dlg_ui.ptr, xr));
        }
    }

    const boxed = try @import("clipboard_data.zig").boxString(a, opts.title);
    defer releaseObj(boxed);
    try abi.check(dialog.vtbl.put_Title(dialog.ptr, boxed));
    try putText(dialog, "put_PrimaryButtonText", opts.primary_button);
    if (opts.secondary_button) |t| try putText(dialog, "put_SecondaryButtonText", t);
    if (opts.close_button) |t| try putText(dialog, "put_CloseButtonText", t);
    if (opts.default_button) |v| try abi.check(dialog.vtbl.put_DefaultButton(dialog.ptr, v));

    var content = try loadXaml(opts.body_xaml);
    defer content.deinit();
    var cc = try queryInterface(dialog.ptr, &gen.IID_IContentControl, gen.IContentControl_Vtbl);
    defer cc.deinit();
    try abi.check(cc.vtbl.put_Content(cc.ptr, content.ptr));

    applyDefaultStyle(dialog.ptr);

    try subscribeClosed(dialog);

    var op: ?*anyopaque = null;
    try abi.check(dialog.vtbl.ShowAsync(dialog.ptr, &op));
    if (op) |o| {
        if (delivery_ready and result_sink != null) {
            const sink = result_sink.?;
            const pending = a.create(PendingResult) catch {
                releaseObj(o);
                live = dialog;
                live_tag = opts.result_tag;
                return;
            };
            pending.* = .{ .tag = opts.result_tag, .func = sink.on_result, .user = sink.user };
            var d = delivery;
            d.on_sta = resultOnSta;
            d.user = pending;
            _ = ResultWaiter.start(a, o, d) catch |e| {
                log.err("content_dialog: result waiter failed: {s}\n", .{@errorName(e)});
                a.destroy(pending);
                releaseObj(o);
            };
        } else {
            releaseObj(o);
        }
    }

    live = dialog;
    live_tag = opts.result_tag;
}

fn putText(dialog: abi.ComPtr(gen.IContentDialog_Vtbl), comptime prop: []const u8, value: []const u8) !void {
    var hs = try hstring.HString.initUtf8(a, value);
    defer hs.deinit();
    const put = @field(dialog.vtbl, prop);
    try abi.check(put(dialog.ptr, hs.handle));
}

fn loadXaml(xaml: []const u8) !abi.ComPtr(abi.IInspectable_Vtbl) {
    var factory = try activation.activationFactory(
        a,
        gen.class_id_XamlReader,
        &gen.IID_IXamlReaderStatics,
        gen.IXamlReaderStatics_Vtbl,
    );
    defer factory.deinit();
    var hs = try hstring.HString.initUtf8(a, xaml);
    defer hs.deinit();
    var out: ?*anyopaque = null;
    try abi.check(factory.vtbl.Load(factory.ptr, hs.handle, &out));
    return abi.ComPtr(abi.IInspectable_Vtbl).init(out orelse return error.XamlLoadFailed, abi.currentThreadId());
}

fn applyDefaultStyle(dialog: *anyopaque) void {
    const map_opt = @import("../runtime/resources.zig").appResources();
    if (map_opt == null) return;
    const map = map_opt.?;
    const key = @import("clipboard_data.zig").boxString(a, "DefaultContentDialogStyle") catch return;
    defer releaseObj(key);
    var style_raw: ?*anyopaque = null;
    abi.check(map.vtbl.Lookup(map.ptr, key, &style_raw)) catch |e| {
        log.err("content_dialog: DefaultContentDialogStyle lookup failed: {s}\n", .{@errorName(e)});
        return;
    };
    const style = style_raw orelse return;
    defer releaseObj(style);
    var fe = queryInterface(dialog, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl) catch |e| {
        log.err("content_dialog: QI IFrameworkElement (style) failed: {s}\n", .{@errorName(e)});
        return;
    };
    defer fe.deinit();
    abi.check(fe.vtbl.put_Style(fe.ptr, style)) catch |e| {
        log.err("content_dialog: put_Style failed: {s}\n", .{@errorName(e)});
    };
}

fn queryInterface(obj: *anyopaque, iid: *const abi.Guid, comptime V: type) !abi.ComPtr(V) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(V).init(out, abi.currentThreadId());
}

fn releaseObj(obj: *anyopaque) void {
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    base.deinit();
}

pub const iid_closed = piid.fromSignature(
    "rc(Windows.Foundation.TypedEventHandler`2;rc(Microsoft.UI.Xaml.Controls.ContentDialog);rc(Microsoft.UI.Xaml.Controls.ContentDialogClosedEventArgs))",
);

const ClosedCtx = struct {};
fn onClosed(_: *ClosedCtx, _: ?*anyopaque, _: ?*anyopaque) void {
    live_closed = true;
}
const ClosedHandler = struct {
    const Self = @This();
    vtbl: *const Vtbl = &static_vtbl,
    refcount: u32 = 1,
    ctx: *ClosedCtx,

    pub const Vtbl = extern struct {
        base: abi.IUnknown_Vtbl,
        Invoke: *const fn (*anyopaque, ?*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    };
    const static_vtbl: Vtbl = .{
        .base = .{
            .QueryInterface = qi,
            .AddRef = addRef,
            .Release = release,
        },
        .Invoke = invokeThunk,
    };
    fn create(ctx: *ClosedCtx) !*Self {
        const p = try a.create(Self);
        p.* = .{ .ctx = ctx };
        return p;
    }
    fn qi(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *Self = @ptrCast(@alignCast(self));
        if (std.mem.eql(u8, std.mem.asBytes(riid), std.mem.asBytes(&iid_closed)) or
            std.mem.eql(u8, std.mem.asBytes(riid), std.mem.asBytes(&delegate.IID_IUnknown)) or
            std.mem.eql(u8, std.mem.asBytes(riid), std.mem.asBytes(&delegate.IID_IAgileObject)))
        {
            _ = s.vtbl.base.AddRef(self);
            out.* = self;
            return abi.hrFromBits(abi.S_OK);
        }
        @as(*?*anyopaque, @ptrCast(out)).* = null;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn addRef(self: *anyopaque) callconv(.winapi) u32 {
        const s: *Self = @ptrCast(@alignCast(self));
        s.refcount += 1;
        return s.refcount;
    }
    fn release(self: *anyopaque) callconv(.winapi) u32 {
        const s: *Self = @ptrCast(@alignCast(self));
        s.refcount -= 1;
        const n = s.refcount;
        if (n == 0) a.destroy(s);
        return n;
    }
    fn invokeThunk(raw: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        const self: *Self = @ptrCast(@alignCast(raw));
        onClosed(self.ctx, null, null);
        return abi.hrFromBits(abi.S_OK);
    }
};

var closed_ctx = ClosedCtx{};
var closed_handler: ?*ClosedHandler = null;

fn subscribeClosed(dialog: abi.ComPtr(gen.IContentDialog_Vtbl)) !void {
    if (closed_handler == null) closed_handler = try ClosedHandler.create(&closed_ctx);
    var token: gen.EventRegistrationToken = undefined;
    try abi.check(dialog.vtbl.add_Closed(dialog.ptr, @ptrCast(closed_handler.?), &token));
}

test "ContentDialogResult async PIID: wrong underlying type derives a different IID" {
    const correct = async_op.iidCompletedHandler(sig_result);
    const wrong = async_op.iidCompletedHandler("enum(Microsoft.UI.Xaml.Controls.ContentDialogResult;i8)");
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&correct), std.mem.asBytes(&wrong)));
}

test "Closed delegate is a bare IUnknown handler at the derived PIID" {
    try std.testing.expectEqual(@as(usize, 4 * @sizeOf(usize)), @sizeOf(ClosedHandler.Vtbl));
    const expected = piid.fromSignature(
        "rc(Windows.Foundation.TypedEventHandler`2;rc(Microsoft.UI.Xaml.Controls.ContentDialog);rc(Microsoft.UI.Xaml.Controls.ContentDialogClosedEventArgs))",
    );
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&iid_closed));
}

test "#8476: applyDefaultStyle soft-fails with no cached Application.Resources" {
    applyDefaultStyle(@ptrFromInt(@alignOf(usize)));
}

test "sync is edge-triggered and hide soft-fails with no live dialog" {
    declared_open = false;
    live = null;
    live_closed = false;
    hide();
    sync(false, .{ .title = "t", .body_xaml = "<Grid xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation'/>" }, null);
    try std.testing.expect(!declared_open);
}

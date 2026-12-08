const std = @import("std");

const abi = @import("zig_winrt").abi;
const core = @import("win32").api_ms_win.core_winrt;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const piid = @import("zig_winrt").piid;

const adapter_mod = @import("adapter.zig");
const component_mod = @import("component.zig");
const factories = @import("factories.zig");
const generated = @import("generated_controls.zig");
const ir = @import("ir.zig");
const reconcile_mod = @import("reconcile.zig");
const view_mod = @import("view.zig");

pub const IID_ContainerContentChangingEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.ListViewBase;{775c57ac-abce-5beb-8e34-3b8158aedd80});rc(Microsoft.UI.Xaml.Controls.ContainerContentChangingEventArgs;{f4c8c937-b070-53ce-a76c-074ee5750a71}))",
);
comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_ContainerContentChangingEventHandler), &[_]u8{ 0x51, 0xa1, 0xf1, 0xa6, 0x50, 0x7a, 0x54, 0x5f, 0x98, 0x8d, 0x97, 0xca, 0xd5, 0x57, 0xde, 0x3b }))
        @compileError("ContainerContentChanging delegate IID derivation mismatch");
}

const CCCArgs = extern struct {
    base: abi.IInspectable_Vtbl,
    get_ItemContainer: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_InRecycleQueue: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
    get_ItemIndex: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
    get_Item: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};
pub const IID_CCCArgs = abi.Guid.initString("f4c8c937-b070-53ce-a76c-074ee5750a71");

const IID_IUnknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");
const IID_IAgileObject = abi.Guid.initString("94ea2b94-e9cc-49e0-c0ff-ee64ca8f5b90");

fn guidEq(a: *const abi.Guid, b: *const abi.Guid) bool {
    return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
}

const ViewBuilder = *const fn (ctx: *anyopaque, index: i32, text: []const u8, arena: std.mem.Allocator) anyerror!view_mod.View;

const TemplateSelectorFn = *const fn (
    ctx: *anyopaque,
    index: i32,
    payload: ir.CellPayload,
    arena: std.mem.Allocator,
) ?view_mod.SelectedTemplate;

fn samePayloads(a: ?[]const ir.CellPayload, b: ?[]const ir.CellPayload) bool {
    if (a == null or b == null) return a == null and b == null;
    return a.?.len == b.?.len and a.?.ptr == b.?.ptr;
}

const Inner = struct {
    allocator: std.mem.Allocator,
    items: []const []const u8 = &.{},
    builder: ?ir.CellBuildRef = null,
    token_text: bool = false,
    builder_rebind_pending: bool = false,
    payload_view: ?*ir.PayloadView = null,
    select: ?*const anyopaque = null,
    select_ctx: ?*anyopaque = null,
    view_ctx_store: component_mod.CellViewCtxStore = undefined,
};

pub const Channel = struct {
    inner: *Inner,
    handler: ?*CccHandler = null,
    token: gen.EventRegistrationToken = .{ .Value = 0 },
    registered: bool = false,
    list_view: ?*anyopaque = null,

    pub fn init(allocator: std.mem.Allocator) !Channel {
        const inner = try allocator.create(Inner);
        inner.* = .{
            .allocator = allocator,
            .view_ctx_store = component_mod.CellViewCtxStore.init(allocator),
        };
        return .{ .inner = inner };
    }

    pub fn setBuilder(self: *Channel, builder: ir.CellBuildRef) bool {
        const cur = self.inner.builder;
        const changed = cur == null or
            cur.?.build != builder.build or cur.?.ctx != builder.ctx or
            cur.?.build_ex != builder.build_ex or
            cur.?.select != builder.select or cur.?.select_ctx != builder.select_ctx or
            cur.?.ex != builder.ex or !samePayloads(cur.?.payloads, builder.payloads);
        if (changed) {
            self.inner.builder = builder;
            self.inner.builder_rebind_pending = true;
        }
        return changed;
    }

    pub fn setPayloadContext(
        self: *Channel,
        payload_view: ?*ir.PayloadView,
        select: ?*const anyopaque,
        select_ctx: ?*anyopaque,
    ) void {
        self.inner.payload_view = payload_view;
        self.inner.select = select;
        self.inner.select_ctx = select_ctx;
    }

    pub fn takeBuilderRebind(self: *Channel) bool {
        const pending = self.inner.builder_rebind_pending;
        self.inner.builder_rebind_pending = false;
        return pending;
    }

    pub fn setTokenTextMode(self: *Channel, enabled: bool) void {
        self.inner.token_text = enabled;
    }

    pub fn deinit(self: *Channel) void {
        if (self.registered) {
            if (self.list_view) |lv| {
                if (tryQI(lv, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl)) |lvb| {
                    var b = lvb;
                    defer b.deinit();
                    _ = b.vtbl.remove_ContainerContentChanging(b.ptr, self.token);
                } else |_| {}
            }
        }
        if (self.handler) |h| releaseRaw(@ptrCast(h));
        const a = self.inner.allocator;
        self.inner.view_ctx_store.deinit(a);
        if (self.inner.items.len != 0) a.free(self.inner.items);
        a.destroy(self.inner);
    }

    fn updateItems(self: *Channel, items: []const []const u8) !void {
        const a = self.inner.allocator;
        if (self.inner.items.len != 0) a.free(self.inner.items);
        self.inner.items = try a.dupe([]const u8, items);
    }
};

pub fn install(
    channel: *Channel,
    id: u64,
    obj: *anyopaque,
    items: []const []const u8,
) !void {
    _ = id;
    channel.list_view = obj;
    try channel.updateItems(items);

    var cid = try hstring.HString.initUtf8(channel.inner.allocator, "Microsoft.UI.Xaml.Markup.XamlReader");
    defer cid.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IXamlReaderStatics, &raw));
    var xr = abi.ComPtr(gen.IXamlReaderStatics_Vtbl).init(raw, abi.currentThreadId());
    defer xr.deinit();

    const xaml =
        "<DataTemplate xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation'>" ++
        "<ContentControl HorizontalContentAlignment='Stretch' VerticalContentAlignment='Stretch'/>" ++
        "</DataTemplate>";
    var hs = try hstring.HString.initUtf8(channel.inner.allocator, xaml);
    defer hs.deinit();
    var tmpl: ?*anyopaque = null;
    try abi.check(xr.vtbl.Load(xr.ptr, hs.handle, &tmpl));

    var ic = try tryQI(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl);
    defer ic.deinit();
    try abi.check(ic.vtbl.put_ItemTemplate(ic.ptr, tmpl));
    if (tmpl) |t| releaseRaw(t);

    const h = try CccHandler.create(channel.inner.allocator, channel.inner);
    channel.handler = h;

    var lvb = try tryQI(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl);
    defer lvb.deinit();
    try abi.check(lvb.vtbl.add_ContainerContentChanging(lvb.ptr, @ptrCast(h), &channel.token));
    channel.registered = true;
}

pub fn setItems(channel: *Channel, items: []const []const u8) !void {
    try channel.updateItems(items);
}

const CccHandler = struct {
    vtbl: *const Vtbl = &static_vtbl,
    refcount: u32 = 1,
    ctx: *Inner,
    allocator: std.mem.Allocator,

    const Vtbl = extern struct {
        base: abi.IUnknown_Vtbl,
        Invoke: *const fn (*anyopaque, ?*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    };

    const static_vtbl: Vtbl = .{
        .base = .{ .QueryInterface = qi, .AddRef = addRef, .Release = release },
        .Invoke = invoke,
    };

    fn create(allocator: std.mem.Allocator, ctx: *Inner) !*CccHandler {
        const p = try allocator.create(CccHandler);
        p.* = .{ .ctx = ctx, .allocator = allocator };
        return p;
    }

    fn qi(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *CccHandler = @ptrCast(@alignCast(self));
        if (guidEq(riid, &IID_ContainerContentChangingEventHandler) or
            guidEq(riid, &IID_IUnknown) or guidEq(riid, &IID_IAgileObject))
        {
            _ = s.vtbl.base.AddRef(self);
            out.* = self;
            return abi.hrFromBits(abi.S_OK);
        }
        @as(*?*anyopaque, @ptrCast(out)).* = null;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn addRef(self: *anyopaque) callconv(.winapi) u32 {
        const s: *CccHandler = @ptrCast(@alignCast(self));
        s.refcount += 1;
        return s.refcount;
    }
    fn release(self: *anyopaque) callconv(.winapi) u32 {
        const s: *CccHandler = @ptrCast(@alignCast(self));
        s.refcount -= 1;
        if (s.refcount == 0) {
            const a = s.allocator;
            a.destroy(s);
        }
        return s.refcount;
    }

    fn invoke(self: *anyopaque, _: ?*anyopaque, args: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *CccHandler = @ptrCast(@alignCast(self));
        const a = args orelse return abi.hrFromBits(abi.S_OK);
        onContentChanging(s.ctx, a) catch |e| {
            std.debug.print("list_view_cells: CCC failed: {s}\n", .{@errorName(e)});
        };
        return abi.hrFromBits(abi.S_OK);
    }
};

fn boxedTokenText(allocator: std.mem.Allocator, obj: ?*anyopaque) ?[]const u8 {
    const raw_obj = obj orelse return null;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(raw_obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    if (abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IPropertyValue, &raw))) |_| {} else |_| return null;
    var prop = abi.ComPtr(gen.IPropertyValue_Vtbl).init(raw, abi.currentThreadId());
    defer prop.deinit();
    var handle: ?abi.HSTRING = null;
    if (abi.check(prop.vtbl.GetString(prop.ptr, &handle))) |_| {} else |_| return null;
    const h = handle orelse return null;
    var hs = hstring.HString{ .handle = h };
    defer hs.deinit();
    return hs.toUtf8(allocator) catch null;
}

fn onContentChanging(channel: *Inner, args: *anyopaque) !void {
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(args, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, &IID_CCCArgs, &raw));
    var ea = abi.ComPtr(CCCArgs).init(raw, abi.currentThreadId());
    defer ea.deinit();

    var recycle: bool = false;
    try abi.check(ea.vtbl.get_InRecycleQueue(ea.ptr, &recycle));

    var container: ?*anyopaque = null;
    try abi.check(ea.vtbl.get_ItemContainer(ea.ptr, &container));
    const item_container = container orelse return error.NoItemContainer;

    if (recycle) {
        clearContent(item_container);
        return;
    }

    var index: i32 = -1;
    try abi.check(ea.vtbl.get_ItemIndex(ea.ptr, &index));
    if (index < 0) return;
    if (!channel.token_text and index >= channel.items.len) return;

    setHandled(args, true);

    if (channel.token_text) {
        var item: ?*anyopaque = null;
        if (abi.check(ea.vtbl.get_Item(ea.ptr, &item))) |_| {} else |_| {}
        if (boxedTokenText(channel.allocator, item)) |owned| {
            defer channel.allocator.free(owned);
            const text = if (std.mem.indexOfScalar(u8, owned, '|')) |bar| owned[bar + 1 ..] else owned;
            return mountRowEx(channel.allocator, channel.builder, channel.payload_view, channel.select, channel.select_ctx, &channel.view_ctx_store, item_container, index, text);
        }
    }
    if (index >= channel.items.len) return;
    const text = channel.items[@intCast(index)];
    try mountRowEx(channel.allocator, channel.builder, channel.payload_view, channel.select, channel.select_ctx, &channel.view_ctx_store, item_container, index, text);
}

pub fn refreshRealizedContainers(
    channel: *Channel,
    obj: *anyopaque,
    items: []const []const u8,
) void {
    var mapping = tryQI(obj, &gen.IID_IItemContainerMapping, gen.IItemContainerMapping_Vtbl) catch return;
    defer mapping.deinit();
    for (items, 0..) |text, i| {
        var container: ?*anyopaque = null;
        if (abi.check(mapping.vtbl.ContainerFromIndex(mapping.ptr, @intCast(i), &container))) |_| {} else |_| continue;
        const c = container orelse continue;
        mountRowEx(
            channel.inner.allocator,
            channel.inner.builder,
            channel.inner.payload_view,
            channel.inner.select,
            channel.inner.select_ctx,
            &channel.inner.view_ctx_store,
            c,
            @intCast(i),
            text,
        ) catch |e| {
            std.debug.print("list_view_cells: refreshRealizedContainers row {d} failed: {s}\n", .{ i, @errorName(e) });
        };
    }
}

pub fn clearContent(item_container: *anyopaque) void {
    var cc = tryQI(item_container, &gen.IID_IContentControl, gen.IContentControl_Vtbl) catch return;
    defer cc.deinit();
    var root: ?*anyopaque = null;
    if (abi.check(cc.vtbl.get_ContentTemplateRoot(cc.ptr, &root))) |_| {
        if (root) |shell| {
            var shell_cc = tryQI(shell, &gen.IID_IContentControl, gen.IContentControl_Vtbl) catch return;
            defer shell_cc.deinit();
            _ = shell_cc.vtbl.put_Content(shell_cc.ptr, null);
        }
    } else |_| {}
}

pub fn mountRow(
    allocator: std.mem.Allocator,
    builder: ?ir.CellBuildRef,
    item_container: *anyopaque,
    index: i32,
    text: []const u8,
) !void {
    return mountRowEx(allocator, builder, null, null, null, null, item_container, index, text);
}

pub fn mountRowEx(
    allocator: std.mem.Allocator,
    builder: ?ir.CellBuildRef,
    payload_view: ?*ir.PayloadView,
    select: ?*const anyopaque,
    select_ctx: ?*anyopaque,
    store_in: ?*component_mod.CellViewCtxStore,
    item_container: *anyopaque,
    index: i32,
    text: []const u8,
) !void {
    var cc = try tryQI(item_container, &gen.IID_IContentControl, gen.IContentControl_Vtbl);
    defer cc.deinit();
    var root: ?*anyopaque = null;
    try abi.check(cc.vtbl.get_ContentTemplateRoot(cc.ptr, &root));
    const shell = root orelse return error.NoContentTemplateRoot;

    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const aa = arena.allocator();
    var adapter = adapter_mod.WinUiAdapter.init(allocator);
    defer adapter.deinit();

    var hs = try hstring.HString.initUtf8(allocator, gen.class_id_Border);
    defer hs.deinit();
    var border_raw: *anyopaque = undefined;
    try abi.check(core.RoActivateInstance(hs.handle, @ptrCast(&border_raw)));
    try adapter.adoptRootObject(1, .generated, border_raw, @import("generated_controls.zig").Desc.border);

    var local_store: ?component_mod.CellViewCtxStore = null;
    defer if (local_store) |*s| s.deinit(allocator);
    const tree = if (builder) |ref| blk: {
        if (ref.build_ex != null or ref.select != null) {
            if (store_in == null)
                local_store = component_mod.CellViewCtxStore.init(allocator);
            const store = store_in orelse &local_store.?;
            var vc = component_mod.makeCellViewCtx(aa, &arena, store);
            const payload = if (payload_view) |pv| pv.at(index) else ir.CellPayload{};
            const plain: ViewBuilder = @ptrCast(ref.build);
            var chosen: ?view_mod.SelectedTemplate = null;
            if (select) |raw| {
                const sel: TemplateSelectorFn = @ptrCast(@alignCast(raw));
                chosen = sel(select_ctx orelse @ptrCast(store), index, payload, aa);
            }
            if (chosen) |t| {
                break :blk t.build_ex(t.ctx, index, text, aa, @ptrCast(&vc), payload) catch
                    try plain(ref.ctx, index, text, aa);
            }
            if (ref.build_ex) |raw| {
                const be: view_mod.ViewBuilderEx = @ptrCast(@alignCast(raw));
                break :blk be(ref.ctx, index, text, aa, @ptrCast(&vc), payload) catch
                    try plain(ref.ctx, index, text, aa);
            }
            break :blk try plain(ref.ctx, index, text, aa);
        }
        const build: ViewBuilder = @ptrCast(ref.build);
        break :blk try build(ref.ctx, index, text, aa);
    } else try buildRow(index, text, aa);
    const child_ptr = try aa.create(view_mod.View);
    child_ptr.* = tree;
    const kids = try aa.alloc(view_mod.GeneratedChild, 1);
    kids[0] = .{ .slot = 0, .view = child_ptr };
    const root_view: view_mod.View = .{ .generated = .{
        .descriptor = @import("generated_controls.zig").Desc.border,
        .props = &.{},
        .children = kids,
    } };
    var frame = reconcile_mod.Frame.init(allocator);
    defer frame.deinit();
    try frame.renderInto(root_view, adapter.asAdapter());

    var shell_cc = try tryQI(shell, &gen.IID_IContentControl, gen.IContentControl_Vtbl);
    defer shell_cc.deinit();
    try abi.check(shell_cc.vtbl.put_Content(shell_cc.ptr, border_raw));
}

fn buildRow(_: i32, text: []const u8, arena: std.mem.Allocator) anyerror!view_mod.View {
    var it = std.mem.splitScalar(u8, text, '|');
    _ = it.next();
    const title = it.next() orelse "";
    const subtitle = it.next() orelse "";
    const title_owned = try arena.dupe(u8, title);
    const sub_owned = try arena.dupe(u8, subtitle);
    const title_view = factories.text(title_owned).styled(.{
        .font_size = 14,
        .foreground = .{ .theme = view_mod.Theme.primary_text },
    });
    const sub_view = factories.text(sub_owned).styled(.{
        .font_size = 12,
        .foreground = .{ .theme = view_mod.Theme.secondary_text },
    });
    const kids = try arena.create([2]view_mod.View);
    kids.* = .{ title_view, sub_view };
    const child = try arena.create([1]view_mod.GeneratedChild);
    child.* = .{.{ .slot = 0, .views = kids }};
    const panel_props = try arena.create([2]ir.GeneratedProp);
    panel_props.* = .{
        .{ .slot = 0, .value = .{ .number = 2 } }, .{ .slot = 1, .value = .{ .flag = @backingInt(generated.Orientation.vertical) } },
    };
    return factories.generatedWithChildren(2, 1, 3, panel_props, child).styled(.{
        .padding = .{ 4, 4, 4, 4 },
        .h_align = .stretch,
    });
}

fn setHandled(args: *anyopaque, value: bool) void {
    const FullArgs = extern struct {
        base: abi.IInspectable_Vtbl,
        get_ItemContainer: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        get_InRecycleQueue: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
        get_ItemIndex: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
        get_Item: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        get_Phase: *const fn (*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
        get_Handled: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
        put_Handled: *const fn (*anyopaque, bool) callconv(.winapi) abi.HRESULT,
    };
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(args, abi.currentThreadId());
    var raw: ?*anyopaque = null;
    if (abi.check(base.vtbl.base.QueryInterface(base.ptr, &IID_CCCArgs, @ptrCast(&raw)))) |_| {
        if (raw) |r| {
            var fa = abi.ComPtr(FullArgs).init(r, abi.currentThreadId());
            defer fa.deinit();
            _ = fa.vtbl.put_Handled(fa.ptr, value);
        }
    } else |_| {}
}

fn tryQI(obj: *anyopaque, iid: *const abi.Guid, comptime V: type) !abi.ComPtr(V) {
    var raw: *anyopaque = undefined;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &raw));
    return abi.ComPtr(V).init(raw, abi.currentThreadId());
}

fn releaseRaw(ptr: *anyopaque) void {
    const slot: *const *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(ptr));
    _ = slot.*.Release(ptr);
}

fn testBuilder(_: *anyopaque, _: i32, _: []const u8, arena: std.mem.Allocator) anyerror!view_mod.View {
    return factories.text(try arena.dupe(u8, "cell"));
}

test "#216 setBuilder flags a real identity swap exactly once" {
    const a = std.testing.allocator;
    var ch = try Channel.init(a);
    defer ch.deinit();

    var ctx_a: u8 = 1;
    var ctx_b: u8 = 2;
    const ref_a = ir.CellBuildRef{ .build = @ptrCast(&testBuilder), .ctx = &ctx_a };
    const ref_b = ir.CellBuildRef{ .build = @ptrCast(&testBuilder), .ctx = &ctx_b };

    try std.testing.expect(ch.setBuilder(ref_a));
    try std.testing.expect(ch.takeBuilderRebind());
    try std.testing.expect(!ch.takeBuilderRebind());
    try std.testing.expect(!ch.setBuilder(ref_a));
    try std.testing.expect(!ch.takeBuilderRebind());

    try std.testing.expect(ch.setBuilder(ref_b));
    try std.testing.expect(ch.takeBuilderRebind());
    try std.testing.expect(!ch.takeBuilderRebind());

    try std.testing.expect(ch.setBuilder(ref_a));
    try std.testing.expect(ch.takeBuilderRebind());
    try std.testing.expect(!ch.setBuilder(ref_a));
    try std.testing.expect(!ch.takeBuilderRebind());
}

test "#220 setBuilder treats ex/selector/payload identities as a real swap" {
    const a = std.testing.allocator;
    var ch = try Channel.init(a);
    defer ch.deinit();

    var ctx: u8 = 1;
    var sel_ctx: u8 = 3;
    const payloads_a = [_]ir.CellPayload{.{ .tag = 1 }};
    const payloads_b = [_]ir.CellPayload{.{ .tag = 2 }};
    const base = ir.CellBuildRef{ .build = @ptrCast(&testBuilder), .ctx = &ctx };
    const ex_ref = ir.CellBuildRef{
        .build = base.build,
        .ctx = base.ctx,
        .ex = true,
        .select = @ptrCast(&testSelector),
        .select_ctx = &sel_ctx,
        .payloads = &payloads_a,
    };
    try std.testing.expect(ch.setBuilder(base));
    _ = ch.takeBuilderRebind();
    try std.testing.expect(!ch.setBuilder(base));
    try std.testing.expect(ch.setBuilder(.{ .build = base.build, .ctx = base.ctx, .ex = true }));
    _ = ch.takeBuilderRebind();
    try std.testing.expect(ch.setBuilder(ex_ref));
    _ = ch.takeBuilderRebind();
    try std.testing.expect(!ch.setBuilder(ex_ref));
    const changed_payloads = ir.CellBuildRef{
        .build = base.build,
        .ctx = base.ctx,
        .ex = true,
        .select = @ptrCast(&testSelector),
        .select_ctx = &sel_ctx,
        .payloads = &payloads_b,
    };
    try std.testing.expect(ch.setBuilder(changed_payloads));
    _ = ch.takeBuilderRebind();
}

fn testSelector(
    _: *anyopaque,
    _: i32,
    payload: ir.CellPayload,
    _: std.mem.Allocator,
) ?view_mod.SelectedTemplate {
    if (payload.tag == 7) return .{ .ctx = undefined, .build_ex = undefined };
    return null;
}

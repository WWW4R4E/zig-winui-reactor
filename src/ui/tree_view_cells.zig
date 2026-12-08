const std = @import("std");

const abi = @import("zig_winrt").abi;
const core = @import("win32").api_ms_win.core_winrt;
const gen = @import("zig_winui").gen;
const IID_IPropertyValue = gen.IID_IPropertyValue;
const hstring = @import("zig_winrt").hstring;

const collections = @import("../winrt/gen_collections.zig");
const adapter_mod = @import("adapter.zig");
const ir = @import("ir.zig");
const list_view_cells = @import("list_view_cells.zig");

const IID_IUnknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");
const IID_IAgileObject = abi.Guid.initString("94ea2b94-e9cc-49e0-c0ff-ee64ca8f5b90");
const IID_IPropertyValueStatics = abi.Guid.initString("629bdbc8-d932-4ff4-96b9-8d96c5c1e858");
const IPropertyValueStatics_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    CreateEmpty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateUInt8: *const fn (*anyopaque, u8, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateInt16: *const fn (*anyopaque, i16, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateUInt16: *const fn (*anyopaque, u16, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateInt32: *const fn (*anyopaque, i32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateUInt32: *const fn (*anyopaque, u32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateInt64: *const fn (*anyopaque, i64, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateUInt64: *const fn (*anyopaque, u64, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateSingle: *const fn (*anyopaque, f32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateDouble: *const fn (*anyopaque, f64, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateChar16: *const fn (*anyopaque, u16, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateBoolean: *const fn (*anyopaque, bool, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateString: *const fn (*anyopaque, ?abi.HSTRING, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

const CCCArgs = extern struct {
    base: abi.IInspectable_Vtbl,
    get_ItemContainer: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_InRecycleQueue: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
    get_ItemIndex: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
    get_Item: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

fn guidEq(a: *const abi.Guid, b: *const abi.Guid) bool {
    return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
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

fn comRelease(ptr: *anyopaque) void {
    releaseRaw(ptr);
}

const NodeEntry = struct {
    key: []const u8,
    token: []const u8,
    node: *anyopaque,
    children: std.ArrayListUnmanaged(*NodeEntry) = .empty,
};

const Inner = struct {
    allocator: std.mem.Allocator,
    obj: *anyopaque,
    builder: ?ir.CellBuildRef = null,

    roots: std.ArrayListUnmanaged(*NodeEntry) = .empty,
    by_key: std.StringHashMapUnmanaged(*NodeEntry) = .empty,

    template_installed: bool = false,
    attach_attempts: u8 = 0,
    attached: bool = false,
    list: ?*anyopaque = null,

    routed_handler: ?*RoutedDelegate = null,
    loaded_token: gen.EventRegistrationToken = .{ .Value = 0 },
    layout_token: gen.EventRegistrationToken = .{ .Value = 0 },
    loaded_registered: bool = false,
    layout_registered: bool = false,

    ccc_handler: ?*CccHandler = null,
    ccc_token: gen.EventRegistrationToken = .{ .Value = 0 },
    ccc_registered: bool = false,
};

pub const Channel = struct {
    inner: *Inner,

    pub fn init(allocator: std.mem.Allocator, obj: *anyopaque) !Channel {
        const inner = try allocator.create(Inner);
        inner.* = .{ .allocator = allocator, .obj = obj };
        return .{ .inner = inner };
    }

    pub fn install(self: *Channel, builder: ir.CellBuildRef) !void {
        const inner = self.inner;
        inner.builder = builder;
        if (!inner.template_installed) {
            try installTemplate(inner);
            inner.template_installed = true;
        }
        if (!inner.attached and !inner.loaded_registered) {
            try registerRouted(inner);
        }
    }

    pub fn setBuilder(self: *Channel, builder: ir.CellBuildRef) void {
        self.inner.builder = builder;
    }

    pub fn applyNodes(self: *Channel, nodes: []const ir.TreeNodeSpec) !void {
        try rebuildForest(self.inner, nodes);
    }

    pub fn setSelectedKey(self: *Channel, key: []const u8) void {
        const inner = self.inner;
        var tv2 = tryQI(inner.obj, &gen.IID_ITreeView2, gen.ITreeView2_Vtbl) catch return;
        defer tv2.deinit();
        if (key.len == 0) {
            _ = tv2.vtbl.put_SelectedNode(tv2.ptr, null);
            return;
        }
        const entry = inner.by_key.get(key) orelse {
            std.debug.print("tree_view_cells: selected_key '{s}' not found (soft-skipped)\n", .{key});
            return;
        };
        _ = tv2.vtbl.put_SelectedNode(tv2.ptr, entry.node);
    }

    pub fn deinit(self: *Channel) void {
        const inner = self.inner;
        const a = inner.allocator;

        if (inner.ccc_registered) {
            if (inner.list) |lv| {
                if (tryQI(lv, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl)) |lvb| {
                    var b = lvb;
                    defer b.deinit();
                    _ = b.vtbl.remove_ContainerContentChanging(b.ptr, inner.ccc_token);
                } else |_| {}
            }
        }
        if (inner.loaded_registered) {
            if (tryQI(inner.obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl)) |fe| {
                var f = fe;
                defer f.deinit();
                _ = f.vtbl.remove_Loaded(f.ptr, inner.loaded_token);
            } else |_| {}
        }
        if (inner.layout_registered) {
            if (tryQI(inner.obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl)) |fe| {
                var f = fe;
                defer f.deinit();
                _ = f.vtbl.remove_LayoutUpdated(f.ptr, inner.layout_token);
            } else |_| {}
        }
        if (inner.ccc_handler) |h| releaseRaw(@ptrCast(h));
        if (inner.routed_handler) |h| releaseRaw(@ptrCast(h));

        var it = inner.by_key.iterator();
        while (it.next()) |kv| comRelease(kv.value_ptr.*.node);
        it = inner.by_key.iterator();
        while (it.next()) |kv| {
            const e = kv.value_ptr.*;
            e.children.deinit(a);
            a.free(e.key);
            a.free(e.token);
            a.destroy(e);
            a.free(kv.key_ptr.*);
        }
        inner.by_key.deinit(a);
        inner.roots.deinit(a);
        a.destroy(inner);
    }
};

fn installTemplate(inner: *Inner) !void {
    const a = inner.allocator;
    var cid = try hstring.HString.initUtf8(a, "Microsoft.UI.Xaml.Markup.XamlReader");
    defer cid.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IXamlReaderStatics, &raw));
    var xr = abi.ComPtr(gen.IXamlReaderStatics_Vtbl).init(raw, abi.currentThreadId());
    defer xr.deinit();

    const xaml =
        "<DataTemplate xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation'>" ++
        "<ContentControl HorizontalContentAlignment='Stretch' VerticalContentAlignment='Stretch'/>" ++
        "</DataTemplate>";
    var hs = try hstring.HString.initUtf8(a, xaml);
    defer hs.deinit();
    var tmpl: ?*anyopaque = null;
    try abi.check(xr.vtbl.Load(xr.ptr, hs.handle, &tmpl));

    var tv2 = try tryQI(inner.obj, &gen.IID_ITreeView2, gen.ITreeView2_Vtbl);
    defer tv2.deinit();
    try abi.check(tv2.vtbl.put_ItemTemplate(tv2.ptr, tmpl));
    if (tmpl) |t| releaseRaw(t);
}

const RoutedDelegate = struct {
    vtbl: *const Vtbl = &static_vtbl,
    refcount: u32 = 1,
    ctx: *Inner,

    const Vtbl = extern struct {
        base: abi.IUnknown_Vtbl,
        Invoke: *const fn (*anyopaque, ?*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    };
    const static_vtbl: Vtbl = .{ .base = .{ .QueryInterface = qi, .AddRef = addRef, .Release = release }, .Invoke = invoke };

    fn create(allocator: std.mem.Allocator, ctx: *Inner) !*RoutedDelegate {
        const p = try allocator.create(RoutedDelegate);
        p.* = .{ .ctx = ctx };
        return p;
    }
    fn qi(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *RoutedDelegate = @ptrCast(@alignCast(self));
        if (guidEq(riid, &adapter_mod.IID_RoutedEventHandler) or guidEq(riid, &IID_IUnknown) or guidEq(riid, &IID_IAgileObject)) {
            _ = s.vtbl.base.AddRef(self);
            out.* = self;
            return abi.hrFromBits(abi.S_OK);
        }
        @as(*?*anyopaque, @ptrCast(out)).* = null;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn addRef(self: *anyopaque) callconv(.winapi) u32 {
        const s: *RoutedDelegate = @ptrCast(@alignCast(self));
        s.refcount += 1;
        return s.refcount;
    }
    fn release(self: *anyopaque) callconv(.winapi) u32 {
        const s: *RoutedDelegate = @ptrCast(@alignCast(self));
        s.refcount -= 1;
        if (s.refcount == 0) s.ctx.allocator.destroy(s);
        return s.refcount;
    }
    fn invoke(self: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *RoutedDelegate = @ptrCast(@alignCast(self));
        attachList(s.ctx) catch |e| {
            std.debug.print("tree_view_cells: attach failed: {s}\n", .{@errorName(e)});
        };
        return abi.hrFromBits(abi.S_OK);
    }
};

fn registerRouted(inner: *Inner) !void {
    var fe = try tryQI(inner.obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
    defer fe.deinit();
    const h = try RoutedDelegate.create(inner.allocator, inner);
    inner.routed_handler = h;
    const hp: *anyopaque = @ptrCast(h);
    try abi.check(fe.vtbl.add_Loaded(fe.ptr, hp, &inner.loaded_token));
    inner.loaded_registered = true;
    try abi.check(fe.vtbl.add_LayoutUpdated(fe.ptr, hp, &inner.layout_token));
    inner.layout_registered = true;
}

fn attachList(inner: *Inner) !void {
    if (inner.attached) return;
    if (inner.attach_attempts >= 8) return;
    inner.attach_attempts += 1;

    const list = findListView(inner) orelse return;
    inner.list = list;

    const h = try CccHandler.create(inner.allocator, inner);
    inner.ccc_handler = h;
    var lv = try tryQI(list, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl);
    defer lv.deinit();
    try abi.check(lv.vtbl.add_ContainerContentChanging(lv.ptr, @ptrCast(h), &inner.ccc_token));
    inner.ccc_registered = true;
    inner.attached = true;

    if (inner.loaded_registered) {
        if (tryQI(inner.obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl)) |fe| {
            var f = fe;
            defer f.deinit();
            _ = f.vtbl.remove_Loaded(f.ptr, inner.loaded_token);
        } else |_| {}
        inner.loaded_registered = false;
    }
    if (inner.layout_registered) {
        if (tryQI(inner.obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl)) |fe| {
            var f = fe;
            defer f.deinit();
            _ = f.vtbl.remove_LayoutUpdated(f.ptr, inner.layout_token);
        } else |_| {}
        inner.layout_registered = false;
    }
}

fn findListView(inner: *Inner) ?*anyopaque {
    const a = inner.allocator;
    var cid = hstring.HString.initUtf8(a, "Microsoft.UI.Xaml.Media.VisualTreeHelper") catch return null;
    defer cid.deinit();
    var raw: *anyopaque = undefined;
    if (abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IVisualTreeHelperStatics, &raw))) |_| {} else |_| return null;
    var vth = abi.ComPtr(gen.IVisualTreeHelperStatics_Vtbl).init(raw, abi.currentThreadId());
    defer vth.deinit();
    return walkForList(&vth, inner.obj, 0);
}

fn walkForList(vth: *abi.ComPtr(gen.IVisualTreeHelperStatics_Vtbl), node: *anyopaque, depth: u8) ?*anyopaque {
    if (depth > 24) return null;
    if (tryQI(node, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl)) |got| {
        var lv = got;
        lv.deinit();
        return node;
    } else |_| {}
    var count: i32 = 0;
    if (abi.check(vth.vtbl.GetChildrenCount(vth.ptr, node, &count))) |_| {} else |_| return null;
    var i: i32 = 0;
    while (i < count) : (i += 1) {
        var child: ?*anyopaque = null;
        if (abi.check(vth.vtbl.GetChild(vth.ptr, node, i, &child))) |_| {
            if (child) |c| {
                if (walkForList(vth, c, depth + 1)) |found| return found;
            }
        } else |_| {}
    }
    return null;
}

const CccHandler = struct {
    vtbl: *const Vtbl = &static_vtbl,
    refcount: u32 = 1,
    ctx: *Inner,

    const Vtbl = extern struct {
        base: abi.IUnknown_Vtbl,
        Invoke: *const fn (*anyopaque, ?*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    };
    const static_vtbl: Vtbl = .{ .base = .{ .QueryInterface = qi, .AddRef = addRef, .Release = release }, .Invoke = invoke };

    fn create(allocator: std.mem.Allocator, ctx: *Inner) !*CccHandler {
        const p = try allocator.create(CccHandler);
        p.* = .{ .ctx = ctx };
        return p;
    }
    fn qi(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *CccHandler = @ptrCast(@alignCast(self));
        if (guidEq(riid, &list_view_cells.IID_ContainerContentChangingEventHandler) or guidEq(riid, &IID_IUnknown) or guidEq(riid, &IID_IAgileObject)) {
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
        if (s.refcount == 0) s.ctx.allocator.destroy(s);
        return s.refcount;
    }
    fn invoke(self: *anyopaque, _: ?*anyopaque, args: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *CccHandler = @ptrCast(@alignCast(self));
        const a = args orelse return abi.hrFromBits(abi.S_OK);
        onContentChanging(s.ctx, a) catch |e| {
            std.debug.print("tree_view_cells: CCC failed: {s}\n", .{@errorName(e)});
        };
        return abi.hrFromBits(abi.S_OK);
    }
};

fn onContentChanging(inner: *Inner, args: *anyopaque) !void {
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(args, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, &list_view_cells.IID_CCCArgs, &raw));
    var ea = abi.ComPtr(CCCArgs).init(raw, abi.currentThreadId());
    defer ea.deinit();

    var recycle: bool = false;
    try abi.check(ea.vtbl.get_InRecycleQueue(ea.ptr, &recycle));
    var container: ?*anyopaque = null;
    try abi.check(ea.vtbl.get_ItemContainer(ea.ptr, &container));
    const item_container = container orelse return error.NoItemContainer;

    if (recycle) {
        list_view_cells.clearContent(item_container);
        return;
    }

    var item: ?*anyopaque = null;
    try abi.check(ea.vtbl.get_Item(ea.ptr, &item));
    const node_obj = item orelse return error.NoNode;
    var tn = try tryQI(node_obj, &gen.IID_ITreeViewNode, gen.ITreeViewNode_Vtbl);
    defer tn.deinit();
    var content: ?*anyopaque = null;
    try abi.check(tn.vtbl.get_Content(tn.ptr, &content));
    const borrowed = try boxedTokenUtf8(inner.allocator, content);
    defer inner.allocator.free(borrowed);

    const builder = inner.builder orelse return;
    try list_view_cells.mountRow(inner.allocator, builder, item_container, 0, borrowed);
}

fn boxedTokenUtf8(a: std.mem.Allocator, boxed: ?*anyopaque) ![]const u8 {
    const obj = boxed orelse return error.NoToken;
    var b = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var pv_raw: *anyopaque = undefined;
    try abi.check(b.vtbl.base.QueryInterface(b.ptr, &IID_IPropertyValue, &pv_raw));
    var pv = abi.ComPtr(gen.IPropertyValue_Vtbl).init(pv_raw, abi.currentThreadId());
    defer pv.deinit();
    var handle: ?abi.HSTRING = null;
    try abi.check(pv.vtbl.GetString(pv.ptr, &handle));
    const h = handle orelse return error.NoToken;
    var hs = hstring.HString{ .handle = h };
    defer hs.deinit();
    return try hs.toUtf8(a);
}

fn rebuildForest(inner: *Inner, specs: []const ir.TreeNodeSpec) !void {
    const a = inner.allocator;

    var new_roots: std.ArrayListUnmanaged(*NodeEntry) = .empty;
    errdefer new_roots.deinit(a);
    var new_by_key: std.StringHashMapUnmanaged(*NodeEntry) = .empty;
    errdefer new_by_key.deinit(a);
    const root_specs = specs;
    for (root_specs) |spec| {
        const e = try buildEntries(inner, spec, null, &new_by_key);
        try new_roots.append(a, e);
    }

    var tv = try tryQI(inner.obj, &gen.IID_ITreeView, gen.ITreeView_Vtbl);
    defer tv.deinit();
    var raw_roots: ?*anyopaque = null;
    try abi.check(tv.vtbl.get_RootNodes(tv.ptr, &raw_roots));
    var vec = collections.IVector.init(raw_roots.?, abi.currentThreadId());
    defer vec.deinit();
    _ = vec.vtbl.Clear(vec.ptr);
    for (new_roots.items) |e| {
        const hr = vec.vtbl.Append(vec.ptr, e.node);
        if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
    }

    var old_it2 = inner.by_key.iterator();
    while (old_it2.next()) |kv| {
        const old = kv.value_ptr.*;
        if (!new_by_key.contains(kv.key_ptr.*)) comRelease(old.node);
        old.children.deinit(a);
        a.free(old.key);
        a.free(old.token);
        a.destroy(old);
        a.free(kv.key_ptr.*);
    }
    inner.by_key.deinit(a);
    inner.roots.deinit(a);

    inner.roots = new_roots;
    inner.by_key = new_by_key;
}

fn buildEntries(
    inner: *Inner,
    spec: ir.TreeNodeSpec,
    parent: ?*NodeEntry,
    by_key: *std.StringHashMapUnmanaged(*NodeEntry),
) !*NodeEntry {
    const a = inner.allocator;
    const e = try a.create(NodeEntry);
    e.* = .{ .key = try a.dupe(u8, spec.key), .token = try a.dupe(u8, spec.token), .node = undefined };

    if (inner.by_key.get(spec.key)) |old| {
        e.node = old.node;
        if (!std.mem.eql(u8, old.token, spec.token)) {
            var tn = try tryQI(e.node, &gen.IID_ITreeViewNode, gen.ITreeViewNode_Vtbl);
            defer tn.deinit();
            const boxed = try boxString(a, spec.token);
            defer comRelease(boxed);
            try abi.check(tn.vtbl.put_Content(tn.ptr, boxed));
        }
        var tn2 = try tryQI(e.node, &gen.IID_ITreeViewNode, gen.ITreeViewNode_Vtbl);
        defer tn2.deinit();
        try abi.check(tn2.vtbl.put_IsExpanded(tn2.ptr, spec.is_expanded));
    } else {
        e.node = try createTreeNode(a, spec.token, spec.is_expanded);
    }
    try by_key.put(a, e.key, e);

    for (spec.children) |child_spec| {
        const child = try buildEntries(inner, child_spec, e, by_key);
        try e.children.append(a, child);
    }
    if (e.children.items.len != 0) {
        var tn = try tryQI(e.node, &gen.IID_ITreeViewNode, gen.ITreeViewNode_Vtbl);
        defer tn.deinit();
        var raw_children: ?*anyopaque = null;
        try abi.check(tn.vtbl.get_Children(tn.ptr, &raw_children));
        var kids = collections.IVector.init(raw_children.?, abi.currentThreadId());
        defer kids.deinit();
        _ = kids.vtbl.Clear(kids.ptr);
        for (e.children.items) |c| {
            const hr = kids.vtbl.Append(kids.ptr, c.node);
            try abi.check(hr);
        }
    }
    _ = parent;
    return e;
}

fn createTreeNode(a: std.mem.Allocator, token: []const u8, expanded: bool) !*anyopaque {
    var cid = try hstring.HString.initUtf8(a, gen.class_id_TreeViewNode);
    defer cid.deinit();
    var raw_factory: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_ITreeViewNodeFactory, &raw_factory));
    var factory = abi.ComPtr(gen.ITreeViewNodeFactory_Vtbl).init(raw_factory, abi.currentThreadId());
    defer factory.deinit();

    var inner_unknown: ?*anyopaque = null;
    var instance: ?*anyopaque = null;
    try abi.check(factory.vtbl.CreateInstance(factory.ptr, null, @ptrCast(&inner_unknown), &instance));
    const node = instance orelse return error.TreeViewNodeCreateFailed;

    var tn = try tryQI(node, &gen.IID_ITreeViewNode, gen.ITreeViewNode_Vtbl);
    defer tn.deinit();
    const boxed = try boxString(a, token);
    errdefer comRelease(boxed);
    try abi.check(tn.vtbl.put_Content(tn.ptr, boxed));
    comRelease(boxed);
    try abi.check(tn.vtbl.put_IsExpanded(tn.ptr, expanded));
    return node;
}

fn boxString(a: std.mem.Allocator, s: []const u8) !*anyopaque {
    var cid = try hstring.HString.initUtf8(a, "Windows.Foundation.PropertyValue");
    defer cid.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &IID_IPropertyValueStatics, &raw));
    var f = abi.ComPtr(IPropertyValueStatics_Vtbl).init(raw, abi.currentThreadId());
    defer f.deinit();
    var hs = try hstring.HString.initUtf8(a, s);
    defer hs.deinit();
    var out: ?*anyopaque = null;
    try abi.check(f.vtbl.CreateString(f.ptr, hs.handle, &out));
    return out orelse error.BoxStringFailed;
}

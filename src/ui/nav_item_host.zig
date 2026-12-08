const std = @import("std");

const abi = @import("zig_winrt").abi;
const core = @import("win32").api_ms_win.core_winrt;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;

const adapter_mod = @import("adapter.zig");
const CellViewBuilder = @import("cell_host.zig").ViewBuilder;
const component_mod = @import("component.zig");
const icon_resolver = @import("icon_resolver.zig");
const ir = @import("ir.zig");
const item_style = @import("item_style.zig");
const reconcile_mod = @import("reconcile.zig");
const TemplateSelectorFn = @import("cell_host.zig").TemplateSelectorFn;
const view_mod = @import("view.zig");
const View = view_mod.View;

fn queryInterface(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type) !abi.ComPtr(Vtbl) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(Vtbl).init(out, abi.currentThreadId());
}

fn activateComposable(
    a: std.mem.Allocator,
    class_id: []const u8,
    factory_iid: *const abi.Guid,
    comptime FactoryVtbl: type,
) !*anyopaque {
    var hs = try hstring.HString.initUtf8(a, class_id);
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

fn putOn(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type, comptime name: []const u8, arg: anytype) !void {
    var iface = try queryInterface(obj, iid, Vtbl);
    defer iface.deinit();
    const f = @field(iface.vtbl, name);
    try abi.check(f(iface.ptr, arg));
}

fn comRelease(ptr: *anyopaque) void {
    const slot: *const *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(ptr));
    _ = slot.*.Release(ptr);
}

pub const ContainerKind = enum { pivot, tab_view, nav_view_item };

pub const NavItemHost = struct {
    allocator: std.mem.Allocator,
    key: []u8,
    kind: ContainerKind,
    item: *anyopaque,
    border: *anyopaque,
    adapter: adapter_mod.WinUiAdapter,
    frame: reconcile_mod.Frame,
    store: component_mod.CellViewCtxStore,
    arena: std.heap.ArenaAllocator,

    header_hash: u64 = 0,
    content_hash: u64 = 0,
    closable_hash: u64 = 0,
    automation_hash: u64 = 0,
    icon_hash: u64 = 0,
    has_declarative_content: bool = false,
    content_initialized: bool = false,
    tag_hash: u64 = 0,
    tooltip_hash: u64 = 0,
    badge_hash: u64 = 0,
    selects_hash: u64 = 0,
    style_hash: u64 = 0,

    pub fn create(a: std.mem.Allocator, key: []const u8, kind: ContainerKind) !*NavItemHost {
        const self = try a.create(NavItemHost);
        errdefer a.destroy(self);
        const owned_key = try a.dupe(u8, key);
        errdefer a.free(owned_key);

        const item = switch (kind) {
            .tab_view => try activateComposable(a, gen.class_id_TabViewItem, &gen.IID_ITabViewItemFactory, gen.ITabViewItemFactory_Vtbl),
            .pivot => try activateComposable(a, gen.class_id_PivotItem, &gen.IID_IPivotItemFactory, gen.IPivotItemFactory_Vtbl),
            .nav_view_item => try @import("generated_controls.zig").create(a, @import("generated_controls.zig").Desc.navigation_view_item),
        };
        errdefer comRelease(item);

        var hs = try hstring.HString.initUtf8(a, gen.class_id_Border);
        defer hs.deinit();
        var border_raw: *anyopaque = undefined;
        try abi.check(core.RoActivateInstance(hs.handle, @ptrCast(&border_raw)));
        errdefer comRelease(border_raw);

        var adapter = adapter_mod.WinUiAdapter.init(a);
        errdefer adapter.deinit();
        try adapter.adoptRootObject(1, .generated, border_raw, @import("generated_controls.zig").Desc.border);

        self.* = .{
            .allocator = a,
            .key = owned_key,
            .kind = kind,
            .item = item,
            .border = border_raw,
            .adapter = adapter,
            .frame = reconcile_mod.Frame.init(a),
            .store = component_mod.CellViewCtxStore.init(a),
            .arena = std.heap.ArenaAllocator.init(a),
        };
        return self;
    }

    pub fn deinit(self: *NavItemHost) void {
        self.frame.deinit();
        self.adapter.deinit();
        self.store.deinit(self.allocator);
        self.arena.deinit();
        comRelease(self.border);
        comRelease(self.item);
        self.allocator.free(self.key);
        self.allocator.destroy(self);
    }

    pub fn update(self: *NavItemHost, index: i32, spec: ir.NavItemSpec) !void {
        const header_hash = std.hash.Wyhash.hash(0, spec.header);
        if (self.kind != .nav_view_item and header_hash != self.header_hash) {
            const boxed = try self.adapter.boxString(spec.header);
            defer comRelease(boxed);
            if (self.kind == .tab_view) {
                try putOn(self.item, &gen.IID_ITabViewItem, gen.ITabViewItem_Vtbl, "put_Header", boxed);
            } else {
                try putOn(self.item, &gen.IID_IPivotItem, gen.IPivotItem_Vtbl, "put_Header", boxed);
            }
            self.header_hash = header_hash;
        }

        if (self.kind == .nav_view_item) {
            const tag = if (spec.tag.len != 0) spec.tag else self.key;
            const tag_hash = std.hash.Wyhash.hash(0, tag);
            if (tag_hash != self.tag_hash) {
                const boxed_tag = try self.adapter.boxString(tag);
                defer comRelease(boxed_tag);
                try putOn(self.item, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed_tag);
                self.tag_hash = tag_hash;
            }
            const selects_hash: u64 = if (spec.selects_on_invoked) |s|
                (0x1000 | @as(u64, @intFromBool(s)))
            else
                0;
            if (selects_hash != self.selects_hash) {
                var nv2 = try queryInterface(self.item, &gen.IID_INavigationViewItem2, gen.INavigationViewItem2_Vtbl);
                defer nv2.deinit();
                try abi.check(nv2.vtbl.put_SelectsOnInvoked(nv2.ptr, spec.selects_on_invoked != null and spec.selects_on_invoked.?));
                self.selects_hash = selects_hash;
            }
            const tooltip_hash = std.hash.Wyhash.hash(0, spec.tooltip);
            if (tooltip_hash != self.tooltip_hash) {
                try self.adapter.setToolTip(self.item, spec.tooltip);
                self.tooltip_hash = tooltip_hash;
            }
            var badge_hash: u64 = 0;
            if (spec.badge) |b| {
                badge_hash = 0x1000 ^ @as(u64, @as(u32, @bitCast(b.value))) ^
                    std.hash.Wyhash.hash(0, b.style_key) ^
                    (if (b.opacity) |o| @as(u64, @bitCast(o)) else 0);
            }
            if (badge_hash != self.badge_hash) {
                if (spec.badge) |b| {
                    const badge_obj = try self.adapter.makeNavBadge(b);
                    defer comRelease(badge_obj);
                    var nv3 = try queryInterface(self.item, &gen.IID_INavigationViewItem3, gen.INavigationViewItem3_Vtbl);
                    defer nv3.deinit();
                    try abi.check(nv3.vtbl.put_InfoBadge(nv3.ptr, badge_obj));
                } else {
                    var nv3 = try queryInterface(self.item, &gen.IID_INavigationViewItem3, gen.INavigationViewItem3_Vtbl);
                    defer nv3.deinit();
                    try abi.check(nv3.vtbl.put_InfoBadge(nv3.ptr, null));
                }
                self.badge_hash = badge_hash;
            }
        }

        const closable_hash: u64 = if (spec.is_closable) |c|
            (0x1000 | @as(u64, @intFromBool(c)))
        else
            0;
        if (self.kind == .tab_view and closable_hash != self.closable_hash) {
            try putOn(self.item, &gen.IID_ITabViewItem, gen.ITabViewItem_Vtbl, "put_IsClosable", spec.is_closable != null and spec.is_closable.?);
            self.closable_hash = closable_hash;
        }

        const automation_hash = std.hash.Wyhash.hash(0, spec.automation_name);
        if (automation_hash != self.automation_hash) {
            try self.adapter.setAutomationName(self.item, spec.automation_name);
            self.automation_hash = automation_hash;
        }

        applyItemIcon(self, spec.icon);

        const style_hash = item_style.mixKey(0, spec.apply_style);
        if (style_hash != self.style_hash) {
            self.adapter.applyItemStyle(self.item, switch (self.kind) {
                .tab_view => "TabViewItem",
                .pivot => "PivotItem",
                .nav_view_item => "NavigationViewItem",
            }, spec.apply_style);
            self.style_hash = style_hash;
        }

        const content_hash = if (spec.content) |b| ir.hashNavItemSpec(.{ .header = spec.header, .content = b }) else 0;
        if (self.content_initialized and content_hash == self.content_hash and
            (spec.content == null) == !self.has_declarative_content) return;
        self.content_hash = content_hash;
        self.content_initialized = true;

        if (spec.content) |b| {
            if (!self.has_declarative_content) {
                try putOn(self.item, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", self.border);
                self.has_declarative_content = true;
            }
            try self.reconcileContent(b, index, spec.header);
        } else if (self.has_declarative_content) {
            const boxed = try self.adapter.boxString(spec.header);
            defer comRelease(boxed);
            try putOn(self.item, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
            self.has_declarative_content = false;
            self.frame.deinit();
            self.frame = reconcile_mod.Frame.init(self.allocator);
        } else {
            const boxed = try self.adapter.boxString(spec.header);
            defer comRelease(boxed);
            try putOn(self.item, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
        }
    }

    fn reconcileContent(self: *NavItemHost, b: ir.CellBuildRef, index: i32, text: []const u8) !void {
        _ = self.arena.reset(.retain_capacity);
        const aa = self.arena.allocator();
        var tree: View = undefined;
        if (b.ex or b.build_ex != null or b.select != null) {
            var vc = component_mod.makeCellViewCtx(aa, &self.arena, &self.store);
            vc.hooks.beginFrame();
            if (self.key.len != 0) {
                const scope = component_mod.ViewCtx(void).scopeOf(self.key);
                vc.active_scope = scope;
                vc.hooks.active_scope = scope;
            }
            const payload = if (b.payloads) |ps| (if (index >= 0 and @as(usize, @intCast(index)) < ps.len) ps[@intCast(index)] else ir.CellPayload{}) else ir.CellPayload{};
            var chosen: ?view_mod.SelectedTemplate = null;
            if (b.select) |raw| {
                const sel: TemplateSelectorFn = @ptrCast(@alignCast(raw));
                chosen = sel(b.select_ctx orelse @ptrCast(&self.store), index, payload, aa);
            }
            if (chosen) |t| {
                tree = t.build_ex(t.ctx, index, text, aa, @ptrCast(&vc), payload) catch
                    try reconcilePlain(b, index, text, aa);
            } else if (b.build_ex) |raw| {
                const be: view_mod.ViewBuilderEx = @ptrCast(@alignCast(raw));
                tree = be(b.ctx, index, text, aa, @ptrCast(&vc), payload) catch
                    try reconcilePlain(b, index, text, aa);
            } else {
                tree = try reconcilePlain(b, index, text, aa);
            }
        } else {
            tree = try reconcilePlain(b, index, text, aa);
        }

        tree.setKey(self.key);
        const child_ptr = try aa.create(View);
        child_ptr.* = tree;
        const kids = try aa.alloc(view_mod.GeneratedChild, 1);
        kids[0] = .{ .slot = 0, .view = child_ptr };
        const root: View = .{ .generated = .{
            .descriptor = @import("generated_controls.zig").Desc.border,
            .props = &.{},
            .children = kids,
        } };
        try self.frame.renderInto(root, self.adapter.asAdapter());
    }
};

fn reconcilePlain(b: ir.CellBuildRef, index: i32, text: []const u8, aa: std.mem.Allocator) anyerror!View {
    const build: CellViewBuilder = @ptrCast(@alignCast(b.build));
    return build(b.ctx, index, text, aa);
}

pub fn applyItemIcon(host: *NavItemHost, spec: ir.NavIconSpec) void {
    const icon_hash = ir.hashNavIconSpec(spec);
    if (icon_hash == host.icon_hash) return;
    host.icon_hash = icon_hash;

    if (host.kind == .pivot) return;

    if (host.kind == .nav_view_item) {
        const icon = icon_resolver.resolveIconElement(host.allocator, spec);
        defer if (icon) |obj| icon_resolver.release(obj);
        putOn(host.item, &gen.IID_INavigationViewItem, gen.INavigationViewItem_Vtbl, "put_Icon", icon) catch |e| {
            std.debug.print("nav_item_host: put_Icon soft-skip ({s})\n", .{@errorName(e)});
        };
        return;
    }

    const icon = icon_resolver.resolveIconSource(host.allocator, spec);
    defer if (icon) |obj| icon_resolver.release(obj);
    putOn(host.item, &gen.IID_ITabViewItem, gen.ITabViewItem_Vtbl, "put_IconSource", icon) catch |e| {
        std.debug.print("nav_item_host: put_IconSource soft-skip ({s})\n", .{@errorName(e)});
    };
}

pub fn attachItemContextFlyout(host: *NavItemHost, flyout: ?*anyopaque) void {
    _ = host;
    _ = flyout;
}

pub const NavItemHostSet = struct {
    allocator: std.mem.Allocator,
    hosts: std.ArrayListUnmanaged(*NavItemHost) = .empty,
    retired: std.ArrayListUnmanaged(*NavItemHost) = .empty,

    pub fn init(a: std.mem.Allocator) NavItemHostSet {
        return .{ .allocator = a };
    }

    pub fn deinit(self: *NavItemHostSet) void {
        for (self.hosts.items) |h| h.deinit();
        self.hosts.deinit(self.allocator);
        for (self.retired.items) |h| h.deinit();
        self.retired.deinit(self.allocator);
    }

    pub fn find(self: *const NavItemHostSet, key: []const u8) ?*NavItemHost {
        for (self.hosts.items) |h| {
            if (std.mem.eql(u8, h.key, key)) return h;
        }
        return null;
    }

    pub fn put(self: *NavItemHostSet, h: *NavItemHost) !void {
        try self.hosts.append(self.allocator, h);
    }

    pub fn retireAbsent(self: *NavItemHostSet, specs: []const ir.NavItemSpec) void {
        var i: usize = 0;
        while (i < self.hosts.items.len) {
            const h = self.hosts.items[i];
            var present = false;
            for (specs) |spec| {
                if (std.mem.eql(u8, h.key, spec.key)) {
                    present = true;
                    break;
                }
            }
            if (!present) {
                _ = self.hosts.orderedRemove(i);
                self.retired.append(self.allocator, h) catch {
                    h.deinit();
                };
            } else i += 1;
        }
    }
};

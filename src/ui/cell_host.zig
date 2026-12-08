const std = @import("std");

const abi = @import("zig_winrt").abi;
const core = @import("win32").api_ms_win.core_winrt;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;

const element_factory = @import("../winrt/element_factory.zig");
const CellHost = element_factory.CellHost;
const adapter_mod = @import("adapter.zig");
const component_mod = @import("component.zig");
const ir = @import("ir.zig");
pub const PayloadView = ir.PayloadView;
const reconcile_mod = @import("reconcile.zig");
const view_mod = @import("view.zig");
const View = view_mod.View;
pub const CellRebinder = view_mod.CellRebinder;

fn queryInterface(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type) !abi.ComPtr(Vtbl) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(Vtbl).init(out, abi.currentThreadId());
}

pub const ViewBuilder = *const fn (ctx: *anyopaque, index: i32, text: []const u8, arena: std.mem.Allocator) anyerror!View;

pub const TemplateSelectorFn = *const fn (
    ctx: *anyopaque,
    index: i32,
    payload: ir.CellPayload,
    arena: std.mem.Allocator,
) ?view_mod.SelectedTemplate;

pub const RootKind = enum { border, item_container };

pub const CachedRow = struct {
    index: i32 = -1,
    key: []const u8 = "",
    text: []const u8 = "",
    gen: u64 = 0,
};

pub fn cachedRowMatches(cached: CachedRow, builder_gen: u64, index: i32, key: []const u8, text: []const u8) bool {
    return cached.gen == builder_gen and cached.index >= 0 and cached.index == index and
        std.mem.eql(u8, cached.key, key) and std.mem.eql(u8, cached.text, text);
}

const CachedTree = struct {
    view: view_mod.View,
    arena: std.heap.ArenaAllocator,
    last_used: u64,
};

pub fn effectiveCacheCapacity(configured: usize, realized_cells: usize) usize {
    return @max(configured, realized_cells);
}

pub const ResolvedRow = struct {
    index: i32,
    key: []const u8,
    text: []const u8,
};

pub const RowLookup = *const fn (lookup_ctx: *anyopaque, cached: CachedRow) ?ResolvedRow;

const Cell = struct {
    adapter: adapter_mod.WinUiAdapter,
    frame: reconcile_mod.Frame,
    border: *anyopaque,
    root: *anyopaque,
    arena: std.heap.ArenaAllocator,
    cache_arena: std.heap.ArenaAllocator,
    cached: CachedRow = .{},
    template_arena: std.heap.ArenaAllocator,
    template: ?view_mod.View = null,
    template_gen: u64 = 0,
    parked: bool = false,
};

pub const CellRenderer = struct {
    allocator: std.mem.Allocator,
    ctx: *anyopaque,
    build: ViewBuilder,
    root_kind: RootKind = .border,
    pool: std.ArrayListUnmanaged(Cell) = .empty,
    build_ex: ?view_mod.ViewBuilderEx = null,
    select: ?*const anyopaque = null,
    select_ctx: ?*anyopaque = null,
    payload_view: ?*PayloadView = null,
    rebind: ?CellRebinder = null,
    store: component_mod.CellViewCtxStore,
    gen: u64 = 0,
    view_cache: std.StringHashMapUnmanaged(CachedTree) = .empty,
    cache_tick: u64 = 0,
    cache_capacity: usize = 512,

    pub const BuilderBinding = struct {
        ctx: *anyopaque,
        build: ViewBuilder,
        build_ex: ?view_mod.ViewBuilderEx,
        select: ?*const anyopaque,
        select_ctx: ?*anyopaque,
        payload_view: ?*PayloadView,
        rebind: ?CellRebinder = null,
    };

    pub fn canUpdateInPlace(self: *const CellRenderer, root_kind: RootKind) bool {
        return self.root_kind == root_kind;
    }

    fn cacheKey(self: *CellRenderer, a: std.mem.Allocator, index: i32, key: []const u8, text: []const u8) ![]const u8 {
        _ = self;
        if (key.len != 0) return key;
        return std.fmt.allocPrint(a, "{d}\x00{s}", .{ index, text });
    }

    fn cacheLookup(self: *CellRenderer, cache_key: []const u8) ?*CachedTree {
        const entry = self.view_cache.getPtr(cache_key) orelse return null;
        self.cache_tick +%= 1;
        entry.last_used = self.cache_tick;
        return entry;
    }

    fn cacheInsert(
        self: *CellRenderer,
        key_storage: []const u8,
        tree: view_mod.View,
        entry_arena: std.heap.ArenaAllocator,
    ) !void {
        if (self.view_cache.fetchRemove(key_storage)) |old| old.value.arena.deinit();
        self.cache_tick +%= 1;
        try self.view_cache.put(self.allocator, key_storage, .{
            .view = tree,
            .arena = entry_arena,
            .last_used = self.cache_tick,
        });
        const cap = effectiveCacheCapacity(self.cache_capacity, self.pool.items.len);
        while (self.view_cache.count() > cap) {
            var oldest_key: ?[]const u8 = null;
            var oldest: u64 = std.math.maxInt(u64);
            var it = self.view_cache.iterator();
            while (it.next()) |e| {
                if (e.value_ptr.last_used < oldest) {
                    oldest = e.value_ptr.last_used;
                    oldest_key = e.key_ptr.*;
                }
            }
            const k = oldest_key orelse break;
            var removed = self.view_cache.fetchRemove(k).?;
            removed.value.arena.deinit();
        }
    }

    fn clearCache(self: *CellRenderer) void {
        var it = self.view_cache.iterator();
        while (it.next()) |e| e.value_ptr.arena.deinit();
        self.view_cache.clearRetainingCapacity();
        self.cache_tick = 0;
    }

    fn buildCellTree(
        self: *CellRenderer,
        index: i32,
        key: []const u8,
        text: []const u8,
        a: std.mem.Allocator,
        arena: *std.heap.ArenaAllocator,
    ) !view_mod.View {
        var tree: view_mod.View = undefined;
        if (self.build_ex != null or self.select != null) {
            var vc = component_mod.makeCellViewCtx(a, arena, &self.store);
            vc.hooks.beginFrame();
            if (key.len != 0) {
                const scope = component_mod.ViewCtx(void).scopeOf(key);
                vc.active_scope = scope;
                vc.hooks.active_scope = scope;
            }
            const payload = if (self.payload_view) |pv| pv.at(index) else ir.CellPayload{};
            var chosen: ?view_mod.SelectedTemplate = null;
            if (self.select) |raw| {
                const sel: TemplateSelectorFn = @ptrCast(@alignCast(raw));
                chosen = sel(self.select_ctx orelse @ptrCast(&self.store), index, payload, a);
            }
            if (chosen) |t| {
                tree = t.build_ex(t.ctx, index, text, a, @ptrCast(&vc), payload) catch
                    try self.build(self.ctx, index, text, a);
            } else if (self.build_ex) |be| {
                tree = be(self.ctx, index, text, a, @ptrCast(&vc), payload) catch
                    try self.build(self.ctx, index, text, a);
            } else {
                tree = try self.build(self.ctx, index, text, a);
            }
        } else {
            tree = try self.build(self.ctx, index, text, a);
        }
        if (key.len != 0) tree.setKey(key);
        return tree;
    }

    fn buildAndCache(
        self: *CellRenderer,
        index: i32,
        key: []const u8,
        text: []const u8,
        cache_key: []const u8,
    ) !view_mod.View {
        var entry_arena = std.heap.ArenaAllocator.init(self.allocator);
        errdefer entry_arena.deinit();
        const ea = entry_arena.allocator();
        const key_c = try ea.dupe(u8, key);
        const text_c = try ea.dupe(u8, text);
        const tree = try self.buildCellTree(index, key_c, text_c, ea, &entry_arena);
        const key_storage = try ea.dupe(u8, cache_key);
        try self.cacheInsert(key_storage, tree, entry_arena);
        return tree;
    }

    fn obtainTree(
        self: *CellRenderer,
        a: std.mem.Allocator,
        index: i32,
        key: []const u8,
        text: []const u8,
        force: bool,
    ) !view_mod.View {
        const cache_key = try self.cacheKey(a, index, key, text);
        if (!force) {
            if (self.cacheLookup(cache_key)) |entry| return entry.view;
        }
        return self.buildAndCache(index, key, text, cache_key);
    }

    fn buildTemplate(self: *CellRenderer, cell: *Cell, index: i32, key: []const u8, text: []const u8) !void {
        _ = cell.template_arena.reset(.retain_capacity);
        const ta = cell.template_arena.allocator();
        const key_t = try ta.dupe(u8, key);
        const text_t = try ta.dupe(u8, text);
        cell.template = try self.buildCellTree(index, key_t, text_t, ta, &cell.template_arena);
        cell.template_gen = self.gen;
    }

    fn obtainCellTree(self: *CellRenderer, cell: *Cell, index: i32, key: []const u8, text: []const u8, force: bool) !view_mod.View {
        if (self.rebind != null and self.select == null) {
            if (cell.template == null or cell.template_gen != self.gen or force) {
                try self.buildTemplate(cell, index, key, text);
            } else {
                const rb = self.rebind.?;
                rb(self.ctx, &cell.template.?, index, text, cell.arena.allocator()) catch {
                    try self.buildTemplate(cell, index, key, text);
                };
            }
            return cell.template.?;
        }
        return self.obtainTree(cell.arena.allocator(), index, key, text, force);
    }

    pub fn updateInPlace(self: *CellRenderer, binding: BuilderBinding) void {
        self.gen +%= 1;
        self.clearCache();
        self.ctx = binding.ctx;
        self.build = binding.build;
        self.build_ex = binding.build_ex;
        self.select = binding.select;
        self.select_ctx = binding.select_ctx;
        self.payload_view = binding.payload_view;
        self.rebind = binding.rebind;
    }

    pub fn init(allocator: std.mem.Allocator, ctx: *anyopaque, build: ViewBuilder) CellRenderer {
        return .{
            .allocator = allocator,
            .ctx = ctx,
            .build = build,
            .store = component_mod.CellViewCtxStore.init(allocator),
        };
    }

    pub fn initItemContainer(allocator: std.mem.Allocator, ctx: *anyopaque, build: ViewBuilder) CellRenderer {
        return .{
            .allocator = allocator,
            .ctx = ctx,
            .build = build,
            .root_kind = .item_container,
            .store = component_mod.CellViewCtxStore.init(allocator),
        };
    }

    pub fn initEx(
        allocator: std.mem.Allocator,
        ctx: *anyopaque,
        build: ViewBuilder,
        build_ex: view_mod.ViewBuilderEx,
        select: ?*const anyopaque,
        select_ctx: ?*anyopaque,
        payload_view: ?*PayloadView,
    ) CellRenderer {
        var r = init(allocator, ctx, build);
        r.build_ex = build_ex;
        r.select = select;
        r.select_ctx = select_ctx;
        r.payload_view = payload_view;
        return r;
    }

    pub fn initItemContainerEx(
        allocator: std.mem.Allocator,
        ctx: *anyopaque,
        build: ViewBuilder,
        build_ex: view_mod.ViewBuilderEx,
        select: ?*const anyopaque,
        select_ctx: ?*anyopaque,
        payload_view: ?*PayloadView,
    ) CellRenderer {
        var r = initItemContainer(allocator, ctx, build);
        r.build_ex = build_ex;
        r.select = select;
        r.select_ctx = select_ctx;
        r.payload_view = payload_view;
        return r;
    }

    pub fn deinit(self: *CellRenderer) void {
        self.clearCache();
        self.view_cache.deinit(self.allocator);
        for (self.pool.items) |*cell| {
            cell.frame.deinit();
            cell.adapter.deinit();
            cell.arena.deinit();
            cell.cache_arena.deinit();
            cell.template_arena.deinit();
        }
        self.pool.deinit(self.allocator);
        self.store.deinit(self.allocator);
    }

    pub fn cellHost(self: *CellRenderer) CellHost {
        return .{
            .ctx = self,
            .acquire = acquireThunk,
            .release = releaseThunk,
            .free = freeThunk,
        };
    }

    fn freeThunk(ctx: *anyopaque) void {
        const self: *CellRenderer = @ptrCast(@alignCast(ctx));
        self.deinit();
        self.allocator.destroy(self);
    }

    fn newCell(self: *CellRenderer) !Cell {
        var hs = try hstring.HString.initUtf8(self.allocator, gen.class_id_Border);
        defer hs.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoActivateInstance(hs.handle, @ptrCast(&raw)));
        var adapter = adapter_mod.WinUiAdapter.init(self.allocator);
        try adapter.adoptRootObject(1, .generated, raw, @import("generated_controls.zig").Desc.border);
        var root: *anyopaque = raw;
        if (self.root_kind == .item_container) {
            var chs = try hstring.HString.initUtf8(self.allocator, gen.class_id_ItemContainer);
            defer chs.deinit();
            var factory_raw: *anyopaque = undefined;
            try abi.check(core.RoGetActivationFactory(chs.handle, &gen.IID_IItemContainerFactory, @ptrCast(&factory_raw)));
            var factory = abi.ComPtr(gen.IItemContainerFactory_Vtbl).init(factory_raw, abi.currentThreadId());
            defer factory.deinit();
            var inner: ?*anyopaque = null;
            var instance: ?*anyopaque = null;
            try abi.check(factory.vtbl.CreateInstance(factory.ptr, null, @ptrCast(&inner), &instance));
            root = instance.?;
            var ic = abi.ComPtr(gen.IItemContainer_Vtbl).init(instance.?, abi.currentThreadId());
            defer ic.deinit();
            try abi.check(ic.vtbl.put_Child(ic.ptr, raw));
        }
        return .{
            .adapter = adapter,
            .frame = reconcile_mod.Frame.init(self.allocator),
            .border = raw,
            .root = root,
            .arena = std.heap.ArenaAllocator.init(self.allocator),
            .cache_arena = std.heap.ArenaAllocator.init(self.allocator),
            .template_arena = std.heap.ArenaAllocator.init(self.allocator),
        };
    }

    fn acquireThunk(ctx: *anyopaque, index: i32, key: []const u8, text: []const u8, recycled: ?*anyopaque) anyerror!*anyopaque {
        const self: *CellRenderer = @ptrCast(@alignCast(ctx));
        var cell: *Cell = undefined;
        if (recycled) |el| {
            cell = self.findByRoot(el) orelse try self.createCell();
        } else {
            cell = try self.createCell();
        }

        if (cachedRowMatches(cell.cached, self.gen, index, key, text)) {
            cell.parked = false;
            return cell.root;
        }

        try self.renderCell(cell, index, key, text, false);
        try self.stampCache(cell, index, key, text);
        return cell.root;
    }

    fn renderCell(self: *CellRenderer, cell: *Cell, index: i32, key: []const u8, text: []const u8, force: bool) !void {
        _ = cell.arena.reset(.retain_capacity);
        const aa = cell.arena.allocator();

        var tree = try self.obtainCellTree(cell, index, key, text, force);

        const key_a = try aa.dupe(u8, key);
        if (key_a.len != 0) tree.setKey(key_a);
        if (self.root_kind == .item_container) {
            const root_style = tree.styleOf();
            if (root_style.width != null or root_style.height != null) {
                var fe = try queryInterface(cell.root, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
                defer fe.deinit();
                if (root_style.width) |w| try abi.check(fe.vtbl.put_Width(fe.ptr, w));
                if (root_style.height) |h| try abi.check(fe.vtbl.put_Height(fe.ptr, h));
            }
            try cell.adapter.setAutomationName(cell.root, root_style.automation_name orelse "");
        }
        const child_ptr = aa.create(view_mod.View) catch return error.OutOfMemory;
        child_ptr.* = tree;
        const kids = aa.alloc(view_mod.GeneratedChild, 1) catch return error.OutOfMemory;
        kids[0] = .{ .slot = 0, .view = child_ptr };
        const root: view_mod.View = .{ .generated = .{
            .descriptor = @import("generated_controls.zig").Desc.border,
            .props = &.{},
            .children = kids,
        } };
        try cell.frame.renderInto(root, cell.adapter.asAdapter());
    }

    fn stampCache(self: *CellRenderer, cell: *Cell, index: i32, key: []const u8, text: []const u8) !void {
        const key_tmp = try self.allocator.dupe(u8, key);
        defer self.allocator.free(key_tmp);
        const text_tmp = try self.allocator.dupe(u8, text);
        defer self.allocator.free(text_tmp);

        _ = cell.cache_arena.reset(.retain_capacity);
        const a = cell.cache_arena.allocator();
        cell.cached = .{
            .index = index,
            .key = try a.dupe(u8, key_tmp),
            .text = try a.dupe(u8, text_tmp),
            .gen = self.gen,
        };
        cell.parked = false;
    }

    fn releaseThunk(ctx: *anyopaque, element: *anyopaque) void {
        const self: *CellRenderer = @ptrCast(@alignCast(ctx));
        if (self.findByRoot(element)) |cell| cell.parked = true;
    }

    pub fn refreshRealizedItems(self: *CellRenderer, lookup: RowLookup, lookup_ctx: *anyopaque) void {
        for (self.pool.items) |*cell| {
            if (cell.parked) continue;
            const row = lookup(lookup_ctx, cell.cached) orelse continue;
            var ok = true;
            self.renderCell(cell, row.index, row.key, row.text, true) catch |err| {
                std.debug.print("cell_host: refreshRealizedItems renderCell failed: {s}\n", .{@errorName(err)});
                ok = false;
            };
            if (!ok) continue;
            self.stampCache(cell, row.index, row.key, row.text) catch |err| {
                std.debug.print("cell_host: refreshRealizedItems stampCache failed: {s}\n", .{@errorName(err)});
            };
        }
    }

    fn createCell(self: *CellRenderer) !*Cell {
        try self.pool.append(self.allocator, try self.newCell());
        return &self.pool.items[self.pool.items.len - 1];
    }

    fn findByRoot(self: *CellRenderer, el: *anyopaque) ?*Cell {
        for (self.pool.items) |*cell| {
            if (sameObject(cell.root, el)) return cell;
        }
        return null;
    }
};

fn sameObject(a: *anyopaque, b: *anyopaque) bool {
    const iid_unknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");
    var ua: *anyopaque = undefined;
    var ub: *anyopaque = undefined;
    const ba = abi.ComPtr(abi.IInspectable_Vtbl).init(a, abi.currentThreadId());
    const bb = abi.ComPtr(abi.IInspectable_Vtbl).init(b, abi.currentThreadId());
    if (abi.hrBits(ba.vtbl.base.QueryInterface(ba.ptr, &iid_unknown, @ptrCast(&ua))) != abi.S_OK) return false;
    defer releaseRaw(ua);
    if (abi.hrBits(bb.vtbl.base.QueryInterface(bb.ptr, &iid_unknown, @ptrCast(&ub))) != abi.S_OK) return false;
    defer releaseRaw(ub);
    return ua == ub;
}

fn releaseRaw(ptr: *anyopaque) void {
    const slot: *const *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(ptr));
    _ = slot.*.Release(ptr);
}

test "cachedRowMatches: exact row hit skips build+diff" {
    const cached = CachedRow{ .index = 42, .key = "icon-42", .text = "\u{E80F}|Home", .gen = 3 };
    try std.testing.expect(cachedRowMatches(cached, 3, 42, "icon-42", "\u{E80F}|Home"));
}

test "cachedRowMatches: compares key/text by value, not slice identity" {
    const key_buf = "icon-7";
    const text_buf = "Wi-Fi";
    const cached = CachedRow{ .index = 7, .key = key_buf, .text = text_buf, .gen = 0 };
    const key_copy = try std.testing.allocator.dupe(u8, "icon-7");
    defer std.testing.allocator.free(key_copy);
    const text_copy = try std.testing.allocator.dupe(u8, "Wi-Fi");
    defer std.testing.allocator.free(text_copy);
    try std.testing.expect(cachedRowMatches(cached, 0, 7, key_copy, text_copy));
}

test "cachedRowMatches: any row component change is a miss" {
    const cached = CachedRow{ .index = 5, .key = "k5", .text = "five", .gen = 1 };
    try std.testing.expect(!cachedRowMatches(cached, 1, 6, "k5", "five"));
    try std.testing.expect(!cachedRowMatches(cached, 1, 5, "k6", "five"));
    try std.testing.expect(!cachedRowMatches(cached, 1, 5, "k5", "FIVE"));
}

test "cachedRowMatches: builder swap (gen bump) invalidates every cached row" {
    const cached = CachedRow{ .index = 5, .key = "k5", .text = "five", .gen = 1 };
    try std.testing.expect(!cachedRowMatches(cached, 2, 5, "k5", "five"));
}

test "cachedRowMatches: fresh/never-rendered cell cannot hit" {
    const cached = CachedRow{};
    try std.testing.expect(!cachedRowMatches(cached, 0, 0, "", ""));
}

test "effectiveCacheCapacity: never smaller than the realized window" {
    try std.testing.expectEqual(@as(usize, 512), effectiveCacheCapacity(512, 155));
    try std.testing.expectEqual(@as(usize, 900), effectiveCacheCapacity(512, 900));
    try std.testing.expectEqual(@as(usize, 512), effectiveCacheCapacity(512, 0));
}

const CountingCtx = struct { calls: usize = 0 };

fn countingBuild(raw: *anyopaque, _: i32, text: []const u8, arena: std.mem.Allocator) anyerror!view_mod.View {
    const c: *CountingCtx = @ptrCast(@alignCast(raw));
    c.calls += 1;
    const owned = try arena.dupe(u8, text);
    return .{ .text = .{ .value = owned } };
}

test "build cache: hit skips builder, miss builds once" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var ctx = CountingCtx{};
    var renderer = CellRenderer.init(std.testing.allocator, @ptrCast(&ctx), countingBuild);
    defer renderer.deinit();

    _ = try renderer.obtainTree(arena.allocator(), 0, "k1", "alpha", false);
    try std.testing.expectEqual(@as(usize, 1), ctx.calls);
    _ = try renderer.obtainTree(arena.allocator(), 0, "k1", "alpha", false);
    try std.testing.expectEqual(@as(usize, 1), ctx.calls);
    _ = try renderer.obtainTree(arena.allocator(), 1, "k2", "beta", false);
    try std.testing.expectEqual(@as(usize, 2), ctx.calls);
}

test "build cache: force bypasses the cache" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var ctx = CountingCtx{};
    var renderer = CellRenderer.init(std.testing.allocator, @ptrCast(&ctx), countingBuild);
    defer renderer.deinit();

    _ = try renderer.obtainTree(arena.allocator(), 0, "k1", "alpha", false);
    try std.testing.expectEqual(@as(usize, 1), ctx.calls);
    _ = try renderer.obtainTree(arena.allocator(), 0, "k1", "alpha", true);
    try std.testing.expectEqual(@as(usize, 2), ctx.calls);
}

test "build cache: LRU evicts the least-recently-used entry" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var ctx = CountingCtx{};
    var renderer = CellRenderer.init(std.testing.allocator, @ptrCast(&ctx), countingBuild);
    defer renderer.deinit();
    renderer.cache_capacity = 2;

    const a = arena.allocator();
    _ = try renderer.obtainTree(a, 0, "k1", "alpha", false);
    _ = try renderer.obtainTree(a, 1, "k2", "beta", false);
    try std.testing.expectEqual(@as(usize, 2), renderer.view_cache.count());
    _ = try renderer.obtainTree(a, 0, "k1", "alpha", false);
    try std.testing.expectEqual(@as(usize, 2), ctx.calls);
    _ = try renderer.obtainTree(a, 2, "k3", "gamma", false);
    try std.testing.expectEqual(@as(usize, 3), ctx.calls);
    try std.testing.expectEqual(@as(usize, 2), renderer.view_cache.count());
    _ = try renderer.obtainTree(a, 1, "k2", "beta", false);
    try std.testing.expectEqual(@as(usize, 4), ctx.calls);
}

test "build cache: updateInPlace clears every cached tree" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var ctx = CountingCtx{};
    var renderer = CellRenderer.init(std.testing.allocator, @ptrCast(&ctx), countingBuild);
    defer renderer.deinit();

    _ = try renderer.obtainTree(arena.allocator(), 0, "k1", "alpha", false);
    try std.testing.expectEqual(@as(usize, 1), renderer.view_cache.count());
    renderer.updateInPlace(.{
        .ctx = @ptrCast(&ctx),
        .build = countingBuild,
        .build_ex = null,
        .select = null,
        .select_ctx = null,
        .payload_view = null,
    });
    try std.testing.expectEqual(@as(usize, 0), renderer.view_cache.count());
    try std.testing.expectEqual(@as(u64, 1), renderer.gen);
    _ = try renderer.obtainTree(arena.allocator(), 0, "k1", "alpha", false);
    try std.testing.expectEqual(@as(usize, 2), ctx.calls);
}

const RebindCtx = struct { builds: usize = 0, rebinds: usize = 0 };

fn rebindBuild(raw: *anyopaque, _: i32, text: []const u8, arena: std.mem.Allocator) anyerror!view_mod.View {
    const c: *RebindCtx = @ptrCast(@alignCast(raw));
    c.builds += 1;
    return .{ .text = .{ .value = try arena.dupe(u8, text) } };
}

fn rebindUpdate(raw: *anyopaque, tree: *view_mod.View, _: i32, text: []const u8, arena: std.mem.Allocator) anyerror!void {
    const c: *RebindCtx = @ptrCast(@alignCast(raw));
    c.rebinds += 1;
    tree.* = .{ .text = .{ .value = try arena.dupe(u8, text) } };
}

fn rebindFail(_: *anyopaque, _: *view_mod.View, _: i32, _: []const u8, _: std.mem.Allocator) anyerror!void {
    return error.RebindFailed;
}

fn makeTestCell(allocator: std.mem.Allocator) Cell {
    return .{
        .adapter = undefined,
        .frame = undefined,
        .border = undefined,
        .root = undefined,
        .arena = std.heap.ArenaAllocator.init(allocator),
        .cache_arena = std.heap.ArenaAllocator.init(allocator),
        .template_arena = std.heap.ArenaAllocator.init(allocator),
    };
}

test "rebind: builds once, then rebinds every new row in place" {
    const allocator = std.testing.allocator;
    var ctx = RebindCtx{};
    var renderer = CellRenderer.init(allocator, @ptrCast(&ctx), rebindBuild);
    defer renderer.deinit();
    renderer.rebind = rebindUpdate;

    var cell = makeTestCell(allocator);
    defer {
        cell.arena.deinit();
        cell.cache_arena.deinit();
        cell.template_arena.deinit();
    }

    var tree = try renderer.obtainCellTree(&cell, 0, "k0", "alpha", false);
    try std.testing.expectEqual(@as(usize, 1), ctx.builds);
    try std.testing.expectEqual(@as(usize, 0), ctx.rebinds);
    try std.testing.expectEqualStrings("alpha", tree.text.value);

    tree = try renderer.obtainCellTree(&cell, 1, "k1", "beta", false);
    try std.testing.expectEqual(@as(usize, 1), ctx.builds);
    try std.testing.expectEqual(@as(usize, 1), ctx.rebinds);
    try std.testing.expectEqualStrings("beta", tree.text.value);

    tree = try renderer.obtainCellTree(&cell, 2, "k2", "gamma", false);
    try std.testing.expectEqual(@as(usize, 1), ctx.builds);
    try std.testing.expectEqual(@as(usize, 2), ctx.rebinds);
    try std.testing.expectEqualStrings("gamma", tree.text.value);
}

test "rebind: builder swap and force both rebuild the template" {
    const allocator = std.testing.allocator;
    var ctx = RebindCtx{};
    var renderer = CellRenderer.init(allocator, @ptrCast(&ctx), rebindBuild);
    defer renderer.deinit();
    renderer.rebind = rebindUpdate;

    var cell = makeTestCell(allocator);
    defer {
        cell.arena.deinit();
        cell.cache_arena.deinit();
        cell.template_arena.deinit();
    }

    _ = try renderer.obtainCellTree(&cell, 0, "k0", "alpha", false);
    try std.testing.expectEqual(@as(usize, 1), ctx.builds);

    _ = try renderer.obtainCellTree(&cell, 0, "k0", "alpha", true);
    try std.testing.expectEqual(@as(usize, 2), ctx.builds);

    renderer.updateInPlace(.{
        .ctx = @ptrCast(&ctx),
        .build = rebindBuild,
        .build_ex = null,
        .select = null,
        .select_ctx = null,
        .payload_view = null,
        .rebind = rebindUpdate,
    });
    _ = try renderer.obtainCellTree(&cell, 0, "k0", "alpha", false);
    try std.testing.expectEqual(@as(usize, 3), ctx.builds);
}

test "rebind: a failing rebinder falls back to a full build" {
    const allocator = std.testing.allocator;
    var ctx = RebindCtx{};
    var renderer = CellRenderer.init(allocator, @ptrCast(&ctx), rebindBuild);
    defer renderer.deinit();
    renderer.rebind = rebindFail;

    var cell = makeTestCell(allocator);
    defer {
        cell.arena.deinit();
        cell.cache_arena.deinit();
        cell.template_arena.deinit();
    }

    _ = try renderer.obtainCellTree(&cell, 0, "k0", "alpha", false);
    _ = try renderer.obtainCellTree(&cell, 1, "k1", "beta", false);
    try std.testing.expectEqual(@as(usize, 2), ctx.builds);
}

test "build cache: unkeyed rows key by index and text" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var ctx = CountingCtx{};
    var renderer = CellRenderer.init(std.testing.allocator, @ptrCast(&ctx), countingBuild);
    defer renderer.deinit();

    const k = try renderer.cacheKey(arena.allocator(), 7, "", "hello");
    try std.testing.expectEqualStrings("7\x00hello", k);
    _ = try renderer.obtainTree(arena.allocator(), 7, "", "hello", false);
    _ = try renderer.obtainTree(arena.allocator(), 7, "", "hello", false);
    try std.testing.expectEqual(@as(usize, 1), ctx.calls);
    _ = try renderer.obtainTree(arena.allocator(), 7, "", "world", false);
    try std.testing.expectEqual(@as(usize, 2), ctx.calls);
}

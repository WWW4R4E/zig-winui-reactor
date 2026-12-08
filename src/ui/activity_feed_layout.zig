const std = @import("std");

const abi = @import("zig_winrt").abi;
const IID_IInspectable = abi.IID_IInspectable;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

const E_OUTOFMEMORY: u32 = 0x8007000E;

const IID_IUnknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");
const IID_IAgileObject = abi.Guid.initString("94ea2b94-e9cc-49e0-c0ff-ee64ca8f5b90");
const IID_IVirtualizingLayoutFactory = abi.Guid.initString("c7c128e1-5df7-5345-b5cd-43afdfa948b4");
const IID_IVirtualizingLayoutOverrides = abi.Guid.initString("4357a35b-3703-5819-a776-d139848e9ed9");
const IID_IVirtualizingLayoutContext = abi.Guid.initString("5b5b186a-a7f9-5a2e-b1f0-8950ccd97350");
const IID_ILayoutContext = abi.Guid.initString("b45a2e55-2ecc-5462-bb26-d47c455bb48e");

const IVirtualizingLayoutFactoryVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    CreateInstance: *const fn (*anyopaque, ?*anyopaque, *anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

const IVirtualizingLayoutContextVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_ItemCount: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
    GetItemAt: *const fn (*anyopaque, i32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_RealizationRect: *const fn (*anyopaque, *gen.Rect) callconv(.winapi) abi.HRESULT,
    GetOrCreateElementAt: *const fn (*anyopaque, i32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    GetOrCreateElementAt2: *const fn (*anyopaque, i32, i32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    RecycleElement: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_RecommendedAnchorIndex: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
    get_LayoutOrigin: *const fn (*anyopaque, *gen.Point) callconv(.winapi) abi.HRESULT,
    put_LayoutOrigin: *const fn (*anyopaque, gen.Point) callconv(.winapi) abi.HRESULT,
};

const ILayoutContextVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_LayoutState: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    put_LayoutState: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
};

const OverridesVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    InitializeForContextCore: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    UninitializeForContextCore: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    MeasureOverride: *const fn (*anyopaque, ?*anyopaque, gen.Size, *gen.Size) callconv(.winapi) abi.HRESULT,
    ArrangeOverride: *const fn (*anyopaque, ?*anyopaque, gen.Size, *gen.Size) callconv(.winapi) abi.HRESULT,
    OnItemsChangedCore: *const fn (*anyopaque, ?*anyopaque, ?*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
};

pub const Params = struct {
    column_spacing: f32,
    min_item_width: f32,
    min_item_height: f32,
    row_spacing: f32,

    pub fn parse(spec: []const u8) ?Params {
        var it = std.mem.splitScalar(u8, spec, ':');
        const kind = it.next() orelse return null;
        if (!std.mem.eql(u8, kind, "activity_feed")) return null;
        const col = std.fmt.parseFloat(f64, it.next() orelse return null) catch return null;
        const mw = std.fmt.parseFloat(f64, it.next() orelse return null) catch return null;
        const mh = std.fmt.parseFloat(f64, it.next() orelse return null) catch return null;
        const row = std.fmt.parseFloat(f64, it.next() orelse return null) catch return null;
        if (it.next() != null) return null;
        return .{
            .column_spacing = @floatCast(col),
            .min_item_width = @floatCast(mw),
            .min_item_height = @floatCast(mh),
            .row_spacing = @floatCast(row),
        };
    }
};

pub const Bounds = [3]gen.Rect;

pub fn desiredItemWidth(p: Params, available_width: f32) f32 {
    return @max(p.min_item_width, (available_width - p.column_spacing * 3) / 4);
}

pub fn calculateBoundsForRow(p: Params, row_index: i32, desired: f32) Bounds {
    const y_offset: f32 = @as(f32, @floatFromInt(row_index)) * (p.min_item_height + p.row_spacing);
    var b: Bounds = undefined;
    for (0..3) |i| b[i] = .{ .X = 0, .Y = y_offset, .Width = 0, .Height = p.min_item_height };
    const wide = desired * 2 + p.column_spacing;
    if (@mod(row_index, 2) == 0) {
        b[0].Width = desired;
        b[1].X = desired + p.column_spacing;
        b[1].Width = desired;
        b[2].X = b[1].X + desired + p.column_spacing;
        b[2].Width = wide;
    } else {
        b[0].Width = wide;
        b[1].X = wide + p.column_spacing;
        b[1].Width = desired;
        b[2].X = b[1].X + desired + p.column_spacing;
        b[2].Width = desired;
    }
    return b;
}

pub fn extentHeight(p: Params, item_count: i32) f32 {
    const rows = @divTrunc(item_count, 3);
    if (rows <= 0) return 0;
    return @as(f32, @floatFromInt(rows - 1)) * (p.min_item_height + p.row_spacing) + p.min_item_height;
}

fn guidEq(a: *const abi.Guid, b: *const abi.Guid) bool {
    return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
}
fn succeeded(hr: abi.HRESULT) bool {
    const bits = abi.hrBits(hr);
    return bits == abi.S_OK or bits == abi.S_FALSE;
}
fn sok() abi.HRESULT {
    return abi.hrFromBits(abi.S_OK);
}
fn fail(bits: u32) abi.HRESULT {
    return abi.hrFromBits(bits);
}

fn queryRaw(obj: *anyopaque, iid: *const abi.Guid, comptime V: type) !abi.ComPtr(V) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    return base.query(iid, V);
}

const LayoutState = struct {
    vtbl: *const abi.IInspectable_Vtbl = &layout_state_vtbl,
    refcount: u32 = 1,
    allocator: std.mem.Allocator,
    first_realized_index: i32 = 0,
    rects: std.ArrayListUnmanaged(gen.Rect) = .empty,

    fn create(allocator: std.mem.Allocator) !*LayoutState {
        const s = try allocator.create(LayoutState);
        s.* = .{ .allocator = allocator };
        return s;
    }
    fn owner(p: *anyopaque) *LayoutState {
        return @ptrCast(@alignCast(p));
    }
    fn qi(p: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        if (guidEq(riid, &IID_IUnknown) or guidEq(riid, IID_IInspectable) or guidEq(riid, &IID_IAgileObject)) {
            _ = addRef(p);
            out.* = p;
            return sok();
        }
        @as(*?*anyopaque, @ptrCast(out)).* = null;
        return fail(abi.E_NOINTERFACE);
    }
    fn addRef(p: *anyopaque) callconv(.winapi) u32 {
        const s = owner(p);
        s.refcount += 1;
        return s.refcount;
    }
    fn release(p: *anyopaque) callconv(.winapi) u32 {
        const s = owner(p);
        s.refcount -= 1;
        if (s.refcount == 0) {
            s.rects.deinit(s.allocator);
            s.allocator.destroy(s);
        }
        return s.refcount;
    }
    fn noIids(_: *anyopaque, count: ?*u32, _: [*]?*abi.Guid) callconv(.winapi) abi.HRESULT {
        if (count) |c| c.* = 0;
        return sok();
    }
    fn noRCN(_: *anyopaque, name: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
        name.* = null;
        return sok();
    }
    fn noTrust(_: *anyopaque, trust: *?w.system.win_rt.TrustLevel) callconv(.winapi) abi.HRESULT {
        trust.* = null;
        return sok();
    }
    const layout_state_vtbl = abi.IInspectable_Vtbl{
        .base = .{ .QueryInterface = qi, .AddRef = addRef, .Release = release },
        .GetIids = noIids,
        .GetRuntimeClassName = noRCN,
        .GetTrustLevel = noTrust,
    };
};

pub const Created = struct {
    layout: *anyopaque,
    overrides: *ActivityFeedLayout,
};

pub const ActivityFeedLayout = struct {
    overrides_iface: InterfacePtr = .{ .vtbl = &overrides_vtbl },

    allocator: std.mem.Allocator,
    params: Params,
    refcount: u32 = 1,
    inner: ?*anyopaque = null,

    const InterfacePtr = extern struct { vtbl: *const anyopaque };

    pub fn create(allocator: std.mem.Allocator, params: Params) !Created {
        const self = try allocator.create(ActivityFeedLayout);
        errdefer allocator.destroy(self);
        self.* = .{ .allocator = allocator, .params = params };

        var hs = try hstring.HString.initUtf8(allocator, "Microsoft.UI.Xaml.Controls.VirtualizingLayout");
        defer hs.deinit();
        var factory_raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(hs.handle, &IID_IVirtualizingLayoutFactory, &factory_raw));
        var factory = abi.ComPtr(IVirtualizingLayoutFactoryVtbl).init(factory_raw, abi.currentThreadId());
        defer factory.deinit();

        var inner: ?*anyopaque = null;
        var instance: ?*anyopaque = null;
        try abi.check(factory.vtbl.CreateInstance(
            factory.ptr,
            @ptrCast(&self.overrides_iface),
            @ptrCast(&inner),
            &instance,
        ));
        self.inner = inner;
        return .{ .layout = instance.?, .overrides = self };
    }

    fn selfFrom(p: *anyopaque) *ActivityFeedLayout {
        return @fieldParentPtr("overrides_iface", @as(*InterfacePtr, @ptrCast(@alignCast(p))));
    }

    fn qi(p: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const s = selfFrom(p);
        if (guidEq(riid, &IID_IUnknown) or guidEq(riid, IID_IInspectable) or
            guidEq(riid, &IID_IVirtualizingLayoutOverrides))
        {
            _ = addRef(p);
            out.* = @ptrCast(&s.overrides_iface);
            return sok();
        }
        if (s.inner) |inner| {
            const unk: *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(
                @as(*const *const abi.IUnknown_Vtbl, @ptrCast(@alignCast(inner))).*,
            ));
            return unk.QueryInterface(inner, riid, out);
        }
        @as(*?*anyopaque, @ptrCast(out)).* = null;
        return fail(abi.E_NOINTERFACE);
    }
    fn addRef(p: *anyopaque) callconv(.winapi) u32 {
        const s = selfFrom(p);
        s.refcount += 1;
        return s.refcount;
    }
    fn release(p: *anyopaque) callconv(.winapi) u32 {
        const s = selfFrom(p);
        s.refcount -= 1;
        return s.refcount;
    }
    fn noIids(_: *anyopaque, count: ?*u32, _: [*]?*abi.Guid) callconv(.winapi) abi.HRESULT {
        if (count) |c| c.* = 0;
        return sok();
    }
    fn noRCN(_: *anyopaque, name: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
        name.* = null;
        return sok();
    }
    fn noTrust(_: *anyopaque, trust: *?w.system.win_rt.TrustLevel) callconv(.winapi) abi.HRESULT {
        trust.* = null;
        return sok();
    }

    const overrides_vtbl = OverridesVtbl{
        .base = .{
            .base = .{ .QueryInterface = qi, .AddRef = addRef, .Release = release },
            .GetIids = noIids,
            .GetRuntimeClassName = noRCN,
            .GetTrustLevel = noTrust,
        },
        .InitializeForContextCore = initializeForContext,
        .UninitializeForContextCore = uninitializeForContext,
        .MeasureOverride = measureOverride,
        .ArrangeOverride = arrangeOverride,
        .OnItemsChangedCore = onItemsChanged,
    };

    fn initializeForContext(p: *anyopaque, context_raw: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        const s = selfFrom(p);
        const ctx = context_raw orelse return fail(abi.E_INVALIDARG);
        var lc = queryRaw(ctx, &IID_ILayoutContext, ILayoutContextVtbl) catch return fail(abi.E_NOINTERFACE);
        defer lc.deinit();
        var existing: ?*anyopaque = null;
        if (!succeeded(lc.vtbl.get_LayoutState(lc.ptr, &existing))) return fail(abi.E_FAIL);
        if (existing == null) {
            const state = LayoutState.create(s.allocator) catch return fail(E_OUTOFMEMORY);
            _ = lc.vtbl.put_LayoutState(lc.ptr, @ptrCast(state));
        }
        return sok();
    }

    fn uninitializeForContext(_: *anyopaque, context_raw: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        const ctx = context_raw orelse return fail(abi.E_INVALIDARG);
        var lc = queryRaw(ctx, &IID_ILayoutContext, ILayoutContextVtbl) catch return fail(abi.E_NOINTERFACE);
        defer lc.deinit();
        _ = lc.vtbl.put_LayoutState(lc.ptr, null);
        return sok();
    }

    fn stateFor(s: *ActivityFeedLayout, context_raw: *anyopaque) !abi.ComPtr(abi.IInspectable_Vtbl) {
        var lc = try queryRaw(context_raw, &IID_ILayoutContext, ILayoutContextVtbl);
        defer lc.deinit();
        var raw: ?*anyopaque = null;
        if (!succeeded(lc.vtbl.get_LayoutState(lc.ptr, &raw)) or raw == null) {
            const state = try LayoutState.create(s.allocator);
            _ = lc.vtbl.put_LayoutState(lc.ptr, @ptrCast(state));
            raw = @ptrCast(state);
        }
        return abi.ComPtr(abi.IInspectable_Vtbl).init(raw.?, abi.currentThreadId());
    }

    fn measureOverride(p: *anyopaque, context_raw: ?*anyopaque, available: gen.Size, out: *gen.Size) callconv(.winapi) abi.HRESULT {
        const s = selfFrom(p);
        const ctx = context_raw orelse return fail(abi.E_INVALIDARG);
        var vctx = queryRaw(ctx, &IID_IVirtualizingLayoutContext, IVirtualizingLayoutContextVtbl) catch return fail(abi.E_NOINTERFACE);
        defer vctx.deinit();

        var realization: gen.Rect = .{ .X = 0, .Y = 0, .Width = 0, .Height = 0 };
        if (!succeeded(vctx.vtbl.get_RealizationRect(vctx.ptr, &realization))) return fail(abi.E_FAIL);
        var item_count: i32 = 0;
        if (!succeeded(vctx.vtbl.get_ItemCount(vctx.ptr, &item_count))) return fail(abi.E_FAIL);

        var state_ref = stateFor(s, ctx) catch return fail(abi.E_FAIL);
        defer state_ref.deinit();
        const state: *LayoutState = @ptrCast(@alignCast(state_ref.ptr));
        state.rects.clearRetainingCapacity();

        const row_stride = s.params.min_item_height + s.params.row_spacing;
        var first_row: i32 = if (row_stride > 0)
            @as(i32, @intFromFloat(@floor(realization.Y / row_stride))) - 1
        else
            0;
        if (first_row < 0) first_row = 0;
        const bottom = realization.Y + realization.Height;
        var last_row: i32 = if (row_stride > 0)
            @as(i32, @intFromFloat(@floor(bottom / row_stride))) + 1
        else
            0;
        const max_row = @divTrunc(item_count, 3);
        if (last_row > max_row) last_row = max_row;

        state.first_realized_index = first_row * 3;

        const desired = desiredItemWidth(s.params, available.Width);
        var row = first_row;
        while (row < last_row) : (row += 1) {
            const bounds = calculateBoundsForRow(s.params, row, desired);
            for (0..3) |col| {
                const index = row * 3 + @as(i32, @intCast(col));
                var element: ?*anyopaque = null;
                if (!succeeded(vctx.vtbl.GetOrCreateElementAt(vctx.ptr, index, &element))) return fail(abi.E_FAIL);
                if (element) |el| {
                    var uie = queryRaw(el, &gen.IID_IUIElement, gen.IUIElement_Vtbl) catch return fail(abi.E_NOINTERFACE);
                    defer uie.deinit();
                    if (!succeeded(uie.vtbl.Measure(uie.ptr, .{
                        .Width = bounds[col].Width,
                        .Height = bounds[col].Height,
                    }))) return fail(abi.E_FAIL);
                }
                state.rects.append(s.allocator, bounds[col]) catch return fail(E_OUTOFMEMORY);
            }
        }

        out.* = .{
            .Width = desired * 4 + s.params.column_spacing * 2,
            .Height = extentHeight(s.params, item_count),
        };
        return sok();
    }

    fn arrangeOverride(p: *anyopaque, context_raw: ?*anyopaque, final_size: gen.Size, out: *gen.Size) callconv(.winapi) abi.HRESULT {
        const s = selfFrom(p);
        const ctx = context_raw orelse return fail(abi.E_INVALIDARG);
        var vctx = queryRaw(ctx, &IID_IVirtualizingLayoutContext, IVirtualizingLayoutContextVtbl) catch return fail(abi.E_NOINTERFACE);
        defer vctx.deinit();
        var state_ref = stateFor(s, ctx) catch return fail(abi.E_FAIL);
        defer state_ref.deinit();
        const state: *LayoutState = @ptrCast(@alignCast(state_ref.ptr));

        var current = state.first_realized_index;
        for (state.rects.items) |rect| {
            var element: ?*anyopaque = null;
            if (!succeeded(vctx.vtbl.GetOrCreateElementAt(vctx.ptr, current, &element))) return fail(abi.E_FAIL);
            if (element) |el| {
                var uie = queryRaw(el, &gen.IID_IUIElement, gen.IUIElement_Vtbl) catch return fail(abi.E_NOINTERFACE);
                defer uie.deinit();
                if (!succeeded(uie.vtbl.Arrange(uie.ptr, rect))) return fail(abi.E_FAIL);
            }
            current += 1;
        }
        out.* = final_size;
        return sok();
    }

    fn onItemsChanged(_: *anyopaque, _: ?*anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        return sok();
    }
};

test "activity_feed: spec parsing" {
    const p = Params.parse("activity_feed:12:80:108:12").?;
    try std.testing.expectEqual(@as(f32, 12), p.column_spacing);
    try std.testing.expectEqual(@as(f32, 80), p.min_item_width);
    try std.testing.expectEqual(@as(f32, 108), p.min_item_height);
    try std.testing.expectEqual(@as(f32, 12), p.row_spacing);
    try std.testing.expect(Params.parse("stack:v") == null);
    try std.testing.expect(Params.parse("activity_feed:12:80:108") == null);
    try std.testing.expect(Params.parse("activity_feed:12:80:108:12:99") == null);
    try std.testing.expect(Params.parse("activity_feed:a:80:108:12") == null);
}

test "activity_feed: desired width fills available space, clamps to min" {
    const p = Params{ .column_spacing = 12, .min_item_width = 80, .min_item_height = 108, .row_spacing = 12 };
    try std.testing.expectEqual(@as(f32, 91), desiredItemWidth(p, 400));
    try std.testing.expectEqual(@as(f32, 80), desiredItemWidth(p, 300));
}

test "activity_feed: even row is narrow/narrow/wide, odd row is wide/narrow/narrow" {
    const p = Params{ .column_spacing = 12, .min_item_width = 80, .min_item_height = 108, .row_spacing = 12 };
    const d: f32 = 91;
    const wide = d * 2 + p.column_spacing;
    const even = calculateBoundsForRow(p, 0, d);
    try std.testing.expectEqual(@as(f32, 0), even[0].X);
    try std.testing.expectEqual(@as(f32, d), even[0].Width);
    try std.testing.expectEqual(@as(f32, d + 12), even[1].X);
    try std.testing.expectEqual(@as(f32, d), even[1].Width);
    try std.testing.expectEqual(@as(f32, d * 2 + 24), even[2].X);
    try std.testing.expectEqual(@as(f32, wide), even[2].Width);
    for (even) |r| try std.testing.expectEqual(@as(f32, 108), r.Height);

    const odd = calculateBoundsForRow(p, 1, d);
    try std.testing.expectEqual(@as(f32, 0), odd[0].X);
    try std.testing.expectEqual(@as(f32, wide), odd[0].Width);
    try std.testing.expectEqual(@as(f32, wide + 12), odd[1].X);
    try std.testing.expectEqual(@as(f32, d), odd[1].Width);
    try std.testing.expectEqual(@as(f32, wide + 12 + d + 12), odd[2].X);
    try std.testing.expectEqual(@as(f32, d), odd[2].Width);
    for (odd) |r| try std.testing.expectEqual(@as(f32, 108 + 12), r.Y);
}

test "activity_feed: extent height" {
    const p = Params{ .column_spacing = 12, .min_item_width = 80, .min_item_height = 108, .row_spacing = 12 };
    try std.testing.expectEqual(@as(f32, 0), extentHeight(p, 0));
    try std.testing.expectEqual(@as(f32, 108), extentHeight(p, 3));
    try std.testing.expectEqual(@as(f32, 108 * 2 + 12), extentHeight(p, 6));
}

const std = @import("std");

const abi = @import("zig_winrt").abi;
const core = @import("win32").api_ms_win.core_winrt;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const string_vector = @import("zig_winrt").string_vector;

const adapter_mod = @import("adapter.zig");
const factories = @import("factories.zig");
const ir = @import("ir.zig");
const ObjectId = ir.ObjectId;
const reconcile_mod = @import("reconcile.zig");
const view_mod = @import("view.zig");

var dummy_ctx: u8 = 0;

fn queryInterface(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type) !abi.ComPtr(Vtbl) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(Vtbl).init(out, abi.currentThreadId());
}

fn releaseRaw(ptr: *anyopaque) void {
    const slot: *const *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(ptr));
    _ = slot.*.Release(ptr);
}

fn sameBuilder(a: ir.CellBuildRef, b: ir.CellBuildRef) bool {
    return a.build == b.build and a.ctx == b.ctx;
}

pub const ViewBuilder = *const fn (ctx: *anyopaque, index: i32, text: []const u8, arena: std.mem.Allocator) anyerror!view_mod.View;

const Cell = struct {
    adapter: adapter_mod.WinUiAdapter,
    frame: reconcile_mod.Frame,
    border: *anyopaque,
    arena: std.heap.ArenaAllocator,
};

const Inner = struct {
    allocator: std.mem.Allocator,
    obj: *anyopaque,
    items: []const []const u8 = &.{},
    builder: ?ir.CellBuildRef = null,
    cells: std.ArrayListUnmanaged(Cell) = .empty,
    source: ?*string_vector.StringVector = null,
};

pub const Channel = struct {
    inner: *Inner,

    pub fn init(allocator: std.mem.Allocator, obj: *anyopaque) !Channel {
        const inner = try allocator.create(Inner);
        inner.* = .{ .allocator = allocator, .obj = obj };
        return .{ .inner = inner };
    }

    pub fn setBuilder(self: *Channel, builder: ir.CellBuildRef) !void {
        const inner = self.inner;
        if (inner.builder) |old| {
            if (sameBuilder(old, builder)) return;
        }
        inner.builder = builder;
        if (inner.items.len == 0) return;
        var tmp = std.heap.ArenaAllocator.init(inner.allocator);
        defer tmp.deinit();
        const aa = tmp.allocator();
        const snapshot = try aa.alloc([]const u8, inner.items.len);
        for (inner.items, 0..) |s, i| snapshot[i] = try aa.dupe(u8, s);
        try self.setItems(snapshot);
    }

    pub fn deinit(self: *Channel) void {
        const inner = self.inner;
        const a = inner.allocator;
        if (inner.source) |vec| releaseRaw(vec.asIVector());
        for (inner.cells.items) |*cell| {
            cell.frame.deinit();
            cell.adapter.deinit();
            cell.arena.deinit();
        }
        inner.cells.deinit(a);
        freeItems(a, inner.items);
        a.destroy(inner);
    }

    fn newCell(allocator: std.mem.Allocator) !Cell {
        var hs = try hstring.HString.initUtf8(allocator, gen.class_id_Border);
        defer hs.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoActivateInstance(hs.handle, @ptrCast(&raw)));

        var adapter = adapter_mod.WinUiAdapter.init(allocator);
        errdefer adapter.deinit();
        try adapter.adoptRootObject(1, .generated, raw, @import("generated_controls.zig").Desc.border);

        return .{
            .adapter = adapter,
            .frame = reconcile_mod.Frame.init(allocator),
            .border = raw,
            .arena = std.heap.ArenaAllocator.init(allocator),
        };
    }

    fn freeItems(a: std.mem.Allocator, items: []const []const u8) void {
        for (items) |s| a.free(s);
        a.free(items);
    }

    pub fn setItems(self: *Channel, items: []const []const u8) !void {
        const inner = self.inner;
        const a = inner.allocator;

        const copies = try a.alloc([]const u8, items.len);
        var copied: usize = 0;
        errdefer {
            for (copies[0..copied]) |s| a.free(s);
            a.free(copies);
        }
        for (items, 0..) |s, i| {
            copies[i] = try a.dupe(u8, s);
            copied += 1;
        }
        freeItems(a, inner.items);
        inner.items = copies;

        while (inner.cells.items.len < items.len) {
            try inner.cells.append(a, try newCell(a));
        }

        for (inner.items, 0..) |text, i| {
            const cell = &inner.cells.items[i];
            _ = cell.arena.reset(.retain_capacity);
            const aa = cell.arena.allocator();
            const tree = if (inner.builder) |ref| blk: {
                const build: ViewBuilder = @ptrCast(ref.build);
                break :blk try build(ref.ctx, @intCast(i), text, aa);
            } else try factories.textCell(&dummy_ctx, @intCast(i), text, aa);

            const child_ptr = try aa.create(view_mod.View);
            child_ptr.* = tree;
            const kids = try aa.alloc(view_mod.GeneratedChild, 1);
            kids[0] = .{ .slot = 0, .view = child_ptr };
            const root: view_mod.View = .{ .generated = .{
                .descriptor = @import("generated_controls.zig").Desc.border,
                .props = &.{},
                .children = kids,
            } };
            try cell.frame.renderInto(root, cell.adapter.asAdapter());
        }

        const vec = try string_vector.StringVector.create(a);
        errdefer releaseRaw(vec.asIVector());
        for (inner.cells.items[0..items.len]) |cell| {
            const hr = vec.append(cell.border);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
        }

        var ic = try queryInterface(inner.obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl);
        defer ic.deinit();
        try abi.check(ic.vtbl.put_ItemsSource(ic.ptr, vec.asIVector()));

        if (inner.source) |old| releaseRaw(old.asIVector());
        inner.source = vec;
    }
};

test "ItemsHost Channel builder recording survives a value copy" {
    const allocator = std.testing.allocator;
    const dummy: *anyopaque = @ptrFromInt(1);
    var ch = try Channel.init(allocator, dummy);
    defer ch.deinit();

    const ref = ir.CellBuildRef{ .build = @ptrCast(&fakeBuild), .ctx = dummy };
    ch.inner.builder = ref;
    try std.testing.expectEqual(ref.build, ch.inner.builder.?.build);
    try std.testing.expectEqual(ref.ctx, ch.inner.builder.?.ctx);
}

test "ItemsHost unchanged builder is a no-op (palette-flip regression)" {
    const a: *anyopaque = @ptrFromInt(1);
    const b: *anyopaque = @ptrFromInt(2);
    const r1 = ir.CellBuildRef{ .build = @ptrCast(&fakeBuild), .ctx = a };
    const r2 = ir.CellBuildRef{ .build = @ptrCast(&fakeBuild), .ctx = a };
    const r3 = ir.CellBuildRef{ .build = @ptrCast(&fakeBuild), .ctx = b };
    try std.testing.expect(sameBuilder(r1, r2));
    try std.testing.expect(!sameBuilder(r1, r3));
}

fn fakeBuild(_: *anyopaque, _: i32, _: []const u8, _: std.mem.Allocator) anyerror!view_mod.View {
    return .empty;
}

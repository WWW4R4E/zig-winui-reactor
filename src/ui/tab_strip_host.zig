const std = @import("std");

const abi = @import("zig_winrt").abi;
const core = @import("win32").api_ms_win.core_winrt;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;

const adapter_mod = @import("adapter.zig");
const CellViewBuilder = @import("cell_host.zig").ViewBuilder;
const component_mod = @import("component.zig");
const ir = @import("ir.zig");
const reconcile_mod = @import("reconcile.zig");
const TemplateSelectorFn = @import("cell_host.zig").TemplateSelectorFn;
const view_mod = @import("view.zig");
const View = view_mod.View;

fn comRelease(ptr: *anyopaque) void {
    const slot: *const *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(ptr));
    _ = slot.*.Release(ptr);
}

fn reconcilePlain(b: ir.CellBuildRef, index: i32, text: []const u8, aa: std.mem.Allocator) anyerror!View {
    const build: CellViewBuilder = @ptrCast(@alignCast(b.build));
    return build(b.ctx, index, text, aa);
}

pub const TabStripSlotHost = struct {
    allocator: std.mem.Allocator,
    border: *anyopaque,
    adapter: adapter_mod.WinUiAdapter,
    frame: reconcile_mod.Frame,
    store: component_mod.CellViewCtxStore,
    arena: std.heap.ArenaAllocator,
    build_hash: u64 = 0,

    pub fn create(a: std.mem.Allocator) !*TabStripSlotHost {
        const self = try a.create(TabStripSlotHost);
        errdefer a.destroy(self);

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
            .border = border_raw,
            .adapter = adapter,
            .frame = reconcile_mod.Frame.init(a),
            .store = component_mod.CellViewCtxStore.init(a),
            .arena = std.heap.ArenaAllocator.init(a),
        };
        return self;
    }

    pub fn deinit(self: *TabStripSlotHost) void {
        self.frame.deinit();
        self.adapter.deinit();
        self.store.deinit(self.allocator);
        self.arena.deinit();
        comRelease(self.border);
        self.allocator.destroy(self);
    }

    pub fn update(self: *TabStripSlotHost, build: ir.CellBuildRef) !void {
        const h = ir.hashGeneratedValue(.{ .tab_strip = .{
            .is_header = true,
            .build = build,
        } });
        if (h == self.build_hash) return;
        self.build_hash = h;

        _ = self.arena.reset(.retain_capacity);
        const aa = self.arena.allocator();
        var tree: View = undefined;
        if (build.ex or build.build_ex != null or build.select != null) {
            var vc = component_mod.makeCellViewCtx(aa, &self.arena, &self.store);
            const payload: ir.CellPayload = if (build.payloads) |ps|
                (if (ps.len != 0) ps[0] else ir.CellPayload{})
            else
                ir.CellPayload{};
            var chosen: ?view_mod.SelectedTemplate = null;
            if (build.select) |raw| {
                const sel: TemplateSelectorFn = @ptrCast(@alignCast(raw));
                chosen = sel(build.select_ctx orelse @ptrCast(&self.store), 0, payload, aa);
            }
            if (chosen) |t| {
                tree = t.build_ex(t.ctx, 0, "", aa, @ptrCast(&vc), payload) catch
                    try reconcilePlain(build, 0, "", aa);
            } else if (build.build_ex) |raw| {
                const be: view_mod.ViewBuilderEx = @ptrCast(@alignCast(raw));
                tree = be(build.ctx, 0, "", aa, @ptrCast(&vc), payload) catch
                    try reconcilePlain(build, 0, "", aa);
            } else {
                tree = try reconcilePlain(build, 0, "", aa);
            }
        } else {
            tree = try reconcilePlain(build, 0, "", aa);
        }

        tree.setKey("tab_strip_slot");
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

pub const TabStripSlotSet = struct {
    header: ?*TabStripSlotHost = null,
    footer: ?*TabStripSlotHost = null,

    pub fn deinit(self: *TabStripSlotSet) void {
        if (self.header) |h| h.deinit();
        if (self.footer) |f| f.deinit();
    }
};

test "W4/E4: TabStripSlotHost build identity memoizes without a COM call" {
    var ctx: u8 = 0;
    const b = ir.CellBuildRef{ .build = @ptrCast(&reconcilePlain), .ctx = &ctx };
    const h1 = ir.hashGeneratedValue(.{ .tab_strip = .{ .is_header = true, .build = b } });
    const h2 = ir.hashGeneratedValue(.{ .tab_strip = .{ .is_header = true, .build = b } });
    try std.testing.expectEqual(h1, h2);
    try std.testing.expect(h1 != 0);
}

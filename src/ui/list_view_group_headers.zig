const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const piid = @import("zig_winrt").piid;

const ir = @import("ir.zig");
const list_view_cells = @import("list_view_cells.zig");

const IID_IUnknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");
const IID_IAgileObject = abi.Guid.initString("94ea2b94-e9cc-49e0-c0ff-ee64ca8f5b90");

pub const IID_ChoosingGroupHeaderContainerEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};" ++
        "rc(Microsoft.UI.Xaml.Controls.ListViewBase;{775c57ac-abce-5beb-8e34-3b8158aedd80});" ++
        "rc(Microsoft.UI.Xaml.Controls.ChoosingGroupHeaderContainerEventArgs;{2db1b0b0-aee9-55fa-8c30-c98f00643d00}))",
);

fn guidEq(x: *const abi.Guid, y: *const abi.Guid) bool {
    return std.mem.eql(u8, std.mem.asBytes(x), std.mem.asBytes(y));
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

const Inner = struct {
    allocator: std.mem.Allocator,
    builder: ?ir.CellBuildRef = null,
};

pub const Channel = struct {
    allocator: std.mem.Allocator,
    id: u64,
    inner: *Inner,
    list_view: ?*anyopaque = null,
    handler: ?*GroupHeaderHandler = null,
    token: gen.EventRegistrationToken = .{ .Value = 0 },
    registered: bool = false,

    pub fn init(allocator: std.mem.Allocator, id: u64) !Channel {
        const inner = try allocator.create(Inner);
        inner.* = .{ .allocator = allocator };
        return .{ .allocator = allocator, .id = id, .inner = inner };
    }

    pub fn setBuilder(self: *Channel, builder: ir.CellBuildRef) void {
        const cur = self.inner.builder;
        if (cur != null and cur.?.build == builder.build and cur.?.ctx == builder.ctx) return;
        self.inner.builder = builder;
    }

    fn unregister(self: *Channel) void {
        if (self.registered) {
            if (self.list_view) |lv| {
                if (tryQI(lv, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl)) |lvb| {
                    var b = lvb;
                    defer b.deinit();
                    _ = b.vtbl.remove_ChoosingGroupHeaderContainer(b.ptr, self.token);
                } else |_| {}
            }
            self.registered = false;
        }
        if (self.handler) |h| {
            releaseRaw(@ptrCast(h));
            self.handler = null;
        }
    }

    pub fn deinit(self: *Channel) void {
        self.unregister();
        self.allocator.destroy(self.inner);
    }

    pub fn install(self: *Channel, obj: *anyopaque) !void {
        if (self.registered and self.list_view == obj) return;
        self.unregister();
        self.list_view = obj;

        const h = try GroupHeaderHandler.create(self.allocator, self.inner);
        self.handler = h;
        var lvb = try tryQI(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl);
        defer lvb.deinit();
        try abi.check(lvb.vtbl.add_ChoosingGroupHeaderContainer(lvb.ptr, @ptrCast(h), &self.token));
        self.registered = true;
    }
};

fn boxedText(allocator: std.mem.Allocator, obj: ?*anyopaque) ?[]u8 {
    const o = obj orelse return null;
    var prop = tryQI(o, &gen.IID_IPropertyValue, gen.IPropertyValue_Vtbl) catch return null;
    defer prop.deinit();
    var handle: ?abi.HSTRING = null;
    if (abi.check(prop.vtbl.GetString(prop.ptr, &handle))) |_| {} else |_| return null;
    const h = handle orelse return null;
    var owned = hstring.HString{ .handle = h };
    defer owned.deinit();
    return owned.toUtf8(allocator) catch null;
}

const GroupHeaderHandler = struct {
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

    fn create(allocator: std.mem.Allocator, ctx: *Inner) !*GroupHeaderHandler {
        const p = try allocator.create(GroupHeaderHandler);
        p.* = .{ .ctx = ctx, .allocator = allocator };
        return p;
    }

    fn qi(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *GroupHeaderHandler = @ptrCast(@alignCast(self));
        if (guidEq(riid, &IID_ChoosingGroupHeaderContainerEventHandler) or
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
        const s: *GroupHeaderHandler = @ptrCast(@alignCast(self));
        s.refcount += 1;
        return s.refcount;
    }
    fn release(self: *anyopaque) callconv(.winapi) u32 {
        const s: *GroupHeaderHandler = @ptrCast(@alignCast(self));
        s.refcount -= 1;
        const n = s.refcount;
        if (n == 0) s.allocator.destroy(s);
        return n;
    }
    fn invoke(self: *anyopaque, _: ?*anyopaque, args: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *GroupHeaderHandler = @ptrCast(@alignCast(self));
        if (args) |a| {
            onChoosing(s.ctx, a) catch {};
        }
        return abi.hrFromBits(abi.S_OK);
    }
};

fn onChoosing(inner: *Inner, args: *anyopaque) !void {
    var ea = try tryQI(args, &gen.IID_IChoosingGroupHeaderContainerEventArgs, gen.IChoosingGroupHeaderContainerEventArgs_Vtbl);
    defer ea.deinit();

    var container: ?*anyopaque = null;
    try abi.check(ea.vtbl.get_GroupHeaderContainer(ea.ptr, &container));
    const header_container = container orelse return error.NoGroupHeaderContainer;

    var index: i32 = -1;
    try abi.check(ea.vtbl.get_GroupIndex(ea.ptr, &index));

    var group_obj: ?*anyopaque = null;
    try abi.check(ea.vtbl.get_Group(ea.ptr, &group_obj));
    const group = group_obj orelse return error.NoGroup;

    var cvg = try tryQI(group, &gen.IID_ICollectionViewGroup, gen.ICollectionViewGroup_Vtbl);
    defer cvg.deinit();
    var key_obj: ?*anyopaque = null;
    try abi.check(cvg.vtbl.get_Group(cvg.ptr, &key_obj));
    const key = boxedText(inner.allocator, key_obj) orelse return error.NoGroupKey;
    defer inner.allocator.free(key);

    const builder = inner.builder orelse return;
    try list_view_cells.mountRow(inner.allocator, builder, header_container, index, key);
}

test "ChoosingGroupHeaderContainer delegate IID is a distinct version-5 PIID" {
    const g = IID_ChoosingGroupHeaderContainerEventHandler;
    try std.testing.expectEqual(@as(u16, 5), (g.Ints.c >> 12) & 0xf);
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&g), std.mem.asBytes(&abi.Guid.initString("2a954d28-7f8b-5479-8ce9-900424a0409f"))));
}

test "group header handler answers its own IID and rejects wrong ones (negative)" {
    var channel = try Channel.init(std.testing.allocator, 7);
    defer channel.deinit();
    var handler = GroupHeaderHandler{ .ctx = channel.inner, .allocator = std.testing.allocator };
    var out: ?*anyopaque = null;
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(GroupHeaderHandler.qi(@ptrCast(&handler), &IID_ChoosingGroupHeaderContainerEventHandler, @ptrCast(&out))));
    try std.testing.expect(out != null);
    out = null;
    try std.testing.expectEqual(abi.E_NOINTERFACE, abi.hrBits(GroupHeaderHandler.qi(@ptrCast(&handler), &gen.IID_IListViewBase, @ptrCast(&out))));
    try std.testing.expect(out == null);
}

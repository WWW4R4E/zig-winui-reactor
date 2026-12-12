const std = @import("std");

const abi = @import("zig_winrt").abi;
const HRESULT = abi.HRESULT;
const Guid = abi.Guid;
const IID_IInspectable = abi.IID_IInspectable;
const core = @import("win32").api_ms_win.core_winrt;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;

pub const IID_IElementFactory = Guid.initString("75faba47-2cf2-54ae-91e6-0581556fddaa");
const IID_IUnknown = Guid.initString("00000000-0000-0000-c000-000000000046");
const IID_IAgileObject = Guid.initString("94ea2b94-e9cc-49e0-c0ff-ee64ca8f5b90");
const IID_IPropertyValue = Guid.initString("4bd682dd-7554-40e9-9a9b-82654ede7e62");
const E_OUTOFMEMORY: u32 = 0x8007000E;
const MAX_POOL = 512;

fn sok() HRESULT {
    return abi.hrFromBits(abi.S_OK);
}
fn fail(bits: u32) HRESULT {
    return abi.hrFromBits(bits);
}
fn guidEq(a: *const Guid, b: *const Guid) bool {
    return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
}

pub const CellHost = struct {
    ctx: *anyopaque,
    resolve_index: ?*const fn (ctx: *anyopaque, key: []const u8, fallback_index: i32) i32 = null,
    acquire: *const fn (ctx: *anyopaque, index: i32, key: []const u8, text: []const u8, recycled: ?*anyopaque) anyerror!*anyopaque,
    release: *const fn (ctx: *anyopaque, element: *anyopaque) void,
    free: *const fn (ctx: *anyopaque) void,
};

pub const IPropertyValue_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Type: *const fn (*anyopaque, *i32) callconv(.winapi) HRESULT,
    get_IsNumericScalar: *const fn (*anyopaque, *bool) callconv(.winapi) HRESULT,
    GetUInt8: *const fn (*anyopaque, *u8) callconv(.winapi) HRESULT,
    GetInt16: *const fn (*anyopaque, *i16) callconv(.winapi) HRESULT,
    GetUInt16: *const fn (*anyopaque, *u16) callconv(.winapi) HRESULT,
    GetInt32: *const fn (*anyopaque, *i32) callconv(.winapi) HRESULT,
    GetUInt32: *const fn (*anyopaque, *u32) callconv(.winapi) HRESULT,
    GetInt64: *const fn (*anyopaque, *i64) callconv(.winapi) HRESULT,
    GetUInt64: *const fn (*anyopaque, *u64) callconv(.winapi) HRESULT,
    GetSingle: *const fn (*anyopaque, *f32) callconv(.winapi) HRESULT,
    GetDouble: *const fn (*anyopaque, *f64) callconv(.winapi) HRESULT,
    GetChar16: *const fn (*anyopaque, *u16) callconv(.winapi) HRESULT,
    GetBoolean: *const fn (*anyopaque, *bool) callconv(.winapi) HRESULT,
    GetString: *const fn (*anyopaque, *?abi.HSTRING) callconv(.winapi) HRESULT,
};

const IElementFactoryVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    GetElement: *const fn (*anyopaque, ?*anyopaque, *?*anyopaque) callconv(.winapi) HRESULT,
    RecycleElement: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) HRESULT,
};

pub const ElementFactory = struct {
    allocator: std.mem.Allocator,
    ielement_factory_vtbl: *const IElementFactoryVtbl = &element_factory_vtbl,
    refcount: u32 = 1,
    host: CellHost,
    pool: std.ArrayListUnmanaged(*anyopaque) = .empty,

    pub fn create(allocator: std.mem.Allocator, host: CellHost) !*ElementFactory {
        const p = try allocator.create(ElementFactory);
        p.* = .{ .allocator = allocator, .host = host };
        return p;
    }

    pub fn asIElementFactory(self: *ElementFactory) *anyopaque {
        return @ptrCast(&self.ielement_factory_vtbl);
    }

    fn deinit(self: *ElementFactory) void {
        self.pool.deinit(self.allocator);
        self.host.free(self.host.ctx);
        self.allocator.destroy(self);
    }

    fn queryInterface(self: *ElementFactory, riid: *const Guid, out: **anyopaque) HRESULT {
        if (guidEq(riid, &IID_IElementFactory) or guidEq(riid, &IID_IUnknown) or
            guidEq(riid, IID_IInspectable) or guidEq(riid, &IID_IAgileObject))
        {
            out.* = @ptrCast(&self.ielement_factory_vtbl);
        } else {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return fail(abi.E_NOINTERFACE);
        }
        self.refcount += 1;
        return sok();
    }
    fn addRefRaw(self: *ElementFactory) u32 {
        self.refcount += 1;
        return self.refcount;
    }
    fn releaseRaw(self: *ElementFactory) u32 {
        self.refcount -= 1;
        const n = self.refcount;
        if (n == 0) self.deinit();
        return n;
    }

    fn getElement(self: *ElementFactory, args: ?*anyopaque, result: *?*anyopaque) HRESULT {
        const a = args orelse return fail(abi.E_INVALIDARG);
        var ga = queryRaw(a, &gen.IID_IElementFactoryGetArgs, gen.IElementFactoryGetArgs_Vtbl) catch return fail(abi.E_NOINTERFACE);
        defer ga.deinit();
        var data: ?*anyopaque = null;
        if (abi.hrBits(ga.vtbl.get_Data(ga.ptr, &data)) != abi.S_OK) return fail(abi.E_FAIL);

        var packed_text: []const u8 = "";
        if (data) |d| {
            var pv = queryRaw(d, &IID_IPropertyValue, IPropertyValue_Vtbl) catch null;
            if (pv) |*pvp| {
                defer pvp.deinit();
                var hs: ?abi.HSTRING = null;
                if (abi.hrBits(pvp.vtbl.GetString(pvp.ptr, &hs)) == abi.S_OK and hs != null) {
                    var owned = hstring.HString{ .handle = hs };
                    defer owned.deinit();
                    packed_text = owned.toUtf8(self.allocator) catch "";
                }
            }
        }
        defer if (packed_text.len > 0) self.allocator.free(@constCast(packed_text));

        const row = decodeRowToken(packed_text);

        var index = row.index;
        if (row.key.len != 0) {
            if (self.host.resolve_index) |resolve| {
                const resolved = resolve(self.host.ctx, row.key, row.index);
                if (resolved >= 0) index = resolved;
            }
        }

        const recycled: ?*anyopaque = if (self.pool.items.len > 0) self.pool.pop().? else null;
        const el = self.host.acquire(self.host.ctx, index, row.key, row.display, recycled) catch return fail(abi.E_FAIL);

        var uie_raw: *anyopaque = undefined;
        const base = abi.ComPtr(abi.IInspectable_Vtbl).init(el, abi.currentThreadId());
        if (abi.hrBits(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IUIElement, @ptrCast(&uie_raw))) != abi.S_OK)
            return fail(abi.E_NOINTERFACE);
        result.* = uie_raw;
        return sok();
    }

    fn recycleElement(self: *ElementFactory, args: ?*anyopaque) HRESULT {
        const a = args orelse return fail(abi.E_INVALIDARG);
        var ra = queryRaw(a, &gen.IID_IElementFactoryRecycleArgs, gen.IElementFactoryRecycleArgs_Vtbl) catch return fail(abi.E_NOINTERFACE);
        defer ra.deinit();
        var element: ?*anyopaque = null;
        if (abi.hrBits(ra.vtbl.get_Element(ra.ptr, &element)) != abi.S_OK) return fail(abi.E_FAIL);
        if (element) |el| {
            self.host.release(self.host.ctx, el);
            if (self.pool.items.len < MAX_POOL) {
                self.pool.append(self.allocator, el) catch {};
            }
        }
        return sok();
    }
};

fn queryRaw(obj: *anyopaque, iid: *const Guid, comptime V: type) !abi.ComPtr(V) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    return base.query(iid, V);
}

fn efOwner(p: *anyopaque) *ElementFactory {
    return @ptrFromInt(@intFromPtr(p) - @offsetOf(ElementFactory, "ielement_factory_vtbl"));
}
fn ef_qi(p: *anyopaque, r: *const Guid, o: **anyopaque) callconv(.winapi) HRESULT {
    return efOwner(p).queryInterface(r, o);
}
fn ef_add(p: *anyopaque) callconv(.winapi) u32 {
    return efOwner(p).addRefRaw();
}
fn ef_release(p: *anyopaque) callconv(.winapi) u32 {
    return efOwner(p).releaseRaw();
}
fn ef_get(p: *anyopaque, a: ?*anyopaque, o: *?*anyopaque) callconv(.winapi) HRESULT {
    return efOwner(p).getElement(a, o);
}
fn ef_recycle(p: *anyopaque, a: ?*anyopaque) callconv(.winapi) HRESULT {
    return efOwner(p).recycleElement(a);
}
fn ef_noIids(_: *anyopaque, _: ?*u32, _: [*]?*Guid) callconv(.winapi) HRESULT {
    return fail(abi.E_NOINTERFACE);
}
fn ef_noRCN(_: *anyopaque, _: *?abi.HSTRING) callconv(.winapi) HRESULT {
    return fail(abi.E_NOINTERFACE);
}
fn ef_noTrust(_: *anyopaque, _: *?abi.TrustLevel) callconv(.winapi) HRESULT {
    return fail(abi.E_NOINTERFACE);
}
const element_factory_vtbl = IElementFactoryVtbl{
    .base = .{
        .base = .{ .QueryInterface = ef_qi, .AddRef = ef_add, .Release = ef_release },
        .GetIids = ef_noIids,
        .GetRuntimeClassName = ef_noRCN,
        .GetTrustLevel = ef_noTrust,
    },
    .GetElement = ef_get,
    .RecycleElement = ef_recycle,
};

pub const RowToken = struct { index: i32, key: []const u8, display: []const u8 };
pub fn decodeRowToken(token: []const u8) RowToken {
    var index: i32 = -1;
    var display = token;
    var key: []const u8 = "";
    if (std.mem.indexOfScalar(u8, token, '|')) |bar| {
        index = std.fmt.parseInt(i32, token[0..bar], 10) catch -1;
        display = token[bar + 1 ..];
        if (std.mem.indexOfScalar(u8, display, 0x1f)) |us| {
            key = display[0..us];
            display = display[us + 1 ..];
        }
    }
    return .{ .index = index, .key = key, .display = display };
}

test "ElementFactory vtable size" {
    try std.testing.expectEqual(@as(usize, 8 * @sizeOf(usize)), @sizeOf(IElementFactoryVtbl));
    try std.testing.expectEqual(@as(usize, 19 * @sizeOf(usize)), @offsetOf(IPropertyValue_Vtbl, "GetString"));
}

test "decodeRowToken: legacy and keySelector tokens" {
    const plain = decodeRowToken("3|Hello");
    try std.testing.expectEqual(@as(i32, 3), plain.index);
    try std.testing.expectEqualStrings("", plain.key);
    try std.testing.expectEqualStrings("Hello", plain.display);

    const keyed = decodeRowToken("2|home-key\x1fHome");
    try std.testing.expectEqual(@as(i32, 2), keyed.index);
    try std.testing.expectEqualStrings("home-key", keyed.key);
    try std.testing.expectEqualStrings("Home", keyed.display);

    const glyph = decodeRowToken("0|icon-1\x1f\u{E80F}|Home");
    try std.testing.expectEqualStrings("icon-1", glyph.key);
    try std.testing.expectEqualStrings("\u{E80F}|Home", glyph.display);
}

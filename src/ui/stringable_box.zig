const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const w = @import("win32");

const IID_IUnknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");
const IID_IInspectable = abi.Guid.initString("af86e2e0-b12d-4c6a-9c5a-d7aa65101e90");
const IID_IAgileObject = abi.Guid.initString("94ea2b94-e9cc-49e0-c0ff-ee64ca8f5b90");
const IID_IStringable = abi.Guid.initString("96369f54-8eb6-48f0-abce-c1b211e627c3");
const E_NOTIMPL: u32 = 0x80004001;

fn guidEq(a: *const abi.Guid, b: *const abi.Guid) bool {
    return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
}

const InspectableView = extern struct {
    vtbl_ptr: *const abi.IInspectable_Vtbl = &inspectable_vtbl,
};
const StringableView = extern struct {
    vtbl_ptr: *const StringableVtbl = &stringable_vtbl,
};
const ProviderView = extern struct {
    vtbl_ptr: *const gen.ICustomPropertyProvider_Vtbl = &provider_vtbl,
};

const StringableVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    ToString: *const fn (*anyopaque, *?abi.HSTRING) callconv(.winapi) abi.HRESULT,
};

const StringBox = struct {
    inspectable_view: InspectableView = .{},
    stringable_view: StringableView = .{},
    provider_view: ProviderView = .{},
    refcount: u32 = 1,
    allocator: std.mem.Allocator,
    text: []const u8,

    fn ownerFromInspectable(self: *anyopaque) *StringBox {
        return @fieldParentPtr("inspectable_view", @as(*InspectableView, @ptrCast(@alignCast(self))));
    }
    fn ownerFromStringable(self: *anyopaque) *StringBox {
        return @fieldParentPtr("stringable_view", @as(*StringableView, @ptrCast(@alignCast(self))));
    }
    fn ownerFromProvider(self: *anyopaque) *StringBox {
        return @fieldParentPtr("provider_view", @as(*ProviderView, @ptrCast(@alignCast(self))));
    }

    fn queryImpl(o: *StringBox, riid: *const abi.Guid, out: **anyopaque) abi.HRESULT {
        if (guidEq(riid, &IID_IStringable)) {
            out.* = @ptrCast(&o.stringable_view);
        } else if (guidEq(riid, &gen.IID_ICustomPropertyProvider)) {
            out.* = @ptrCast(&o.provider_view);
        } else if (guidEq(riid, &IID_IUnknown) or
            guidEq(riid, &IID_IInspectable) or
            guidEq(riid, &IID_IAgileObject))
        {
            out.* = @ptrCast(&o.inspectable_view);
        } else {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
        o.refcount += 1;
        return abi.hrFromBits(abi.S_OK);
    }
    fn releaseImpl(o: *StringBox) u32 {
        o.refcount -= 1;
        const n = o.refcount;
        if (n == 0) {
            const a = o.allocator;
            a.free(o.text);
            a.destroy(o);
        }
        return n;
    }

    fn inspectableQuery(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        return queryImpl(ownerFromInspectable(self), riid, out);
    }
    fn stringableQuery(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        return queryImpl(ownerFromStringable(self), riid, out);
    }
    fn providerQuery(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        return queryImpl(ownerFromProvider(self), riid, out);
    }
    fn inspectableAddRef(self: *anyopaque) callconv(.winapi) u32 {
        const o = ownerFromInspectable(self);
        o.refcount += 1;
        return o.refcount;
    }
    fn stringableAddRef(self: *anyopaque) callconv(.winapi) u32 {
        const o = ownerFromStringable(self);
        o.refcount += 1;
        return o.refcount;
    }
    fn providerAddRef(self: *anyopaque) callconv(.winapi) u32 {
        const o = ownerFromProvider(self);
        o.refcount += 1;
        return o.refcount;
    }
    fn inspectableRelease(self: *anyopaque) callconv(.winapi) u32 {
        return releaseImpl(ownerFromInspectable(self));
    }
    fn stringableRelease(self: *anyopaque) callconv(.winapi) u32 {
        return releaseImpl(ownerFromStringable(self));
    }
    fn providerRelease(self: *anyopaque) callconv(.winapi) u32 {
        return releaseImpl(ownerFromProvider(self));
    }

    fn getIids(_: *anyopaque, count: ?*u32, _: [*]?*abi.Guid) callconv(.winapi) abi.HRESULT {
        if (count) |c| c.* = 0;
        return abi.hrFromBits(abi.S_OK);
    }
    fn getRuntimeClassName(_: *anyopaque, name: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
        name.* = null;
        return abi.hrFromBits(abi.S_OK);
    }
    fn getTrustLevel(_: *anyopaque, level: *?abi.TrustLevel) callconv(.winapi) abi.HRESULT {
        level.* = .BaseTrust;
        return abi.hrFromBits(abi.S_OK);
    }

    fn hstringOf(o: *StringBox) ?abi.HSTRING {
        var hs = hstring.HString.initUtf8(o.allocator, o.text) catch return null;
        const handle = hs.handle;
        hs.handle = null;
        return handle;
    }

    fn toString(self: *anyopaque, out: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
        out.* = hstringOf(ownerFromStringable(self));
        return if (out.* != null) abi.hrFromBits(abi.S_OK) else abi.hrFromBits(abi.E_FAIL);
    }

    fn getStringRepresentation(self: *anyopaque, out: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
        out.* = hstringOf(ownerFromProvider(self));
        return if (out.* != null) abi.hrFromBits(abi.S_OK) else abi.hrFromBits(abi.E_FAIL);
    }
    fn getCustomProperty(_: *anyopaque, _: ?abi.HSTRING, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        out.* = null;
        return abi.hrFromBits(E_NOTIMPL);
    }
    fn getIndexedProperty(_: *anyopaque, _: ?abi.HSTRING, _: gen.TypeName, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        out.* = null;
        return abi.hrFromBits(E_NOTIMPL);
    }
    fn getProviderType(_: *anyopaque, out: *gen.TypeName) callconv(.winapi) abi.HRESULT {
        out.* = .{ .Name = null, .Kind = 0 };
        return abi.hrFromBits(abi.S_OK);
    }
};

const inspectable_vtbl: abi.IInspectable_Vtbl = .{
    .base = .{
        .QueryInterface = StringBox.inspectableQuery,
        .AddRef = StringBox.inspectableAddRef,
        .Release = StringBox.inspectableRelease,
    },
    .GetIids = StringBox.getIids,
    .GetRuntimeClassName = StringBox.getRuntimeClassName,
    .GetTrustLevel = StringBox.getTrustLevel,
};
const stringable_vtbl: StringableVtbl = .{
    .base = .{
        .base = .{
            .QueryInterface = StringBox.stringableQuery,
            .AddRef = StringBox.stringableAddRef,
            .Release = StringBox.stringableRelease,
        },
        .GetIids = StringBox.getIids,
        .GetRuntimeClassName = StringBox.getRuntimeClassName,
        .GetTrustLevel = StringBox.getTrustLevel,
    },
    .ToString = StringBox.toString,
};
const provider_vtbl: gen.ICustomPropertyProvider_Vtbl = .{
    .base = .{
        .base = .{
            .QueryInterface = StringBox.providerQuery,
            .AddRef = StringBox.providerAddRef,
            .Release = StringBox.providerRelease,
        },
        .GetIids = StringBox.getIids,
        .GetRuntimeClassName = StringBox.getRuntimeClassName,
        .GetTrustLevel = StringBox.getTrustLevel,
    },
    .GetCustomProperty = StringBox.getCustomProperty,
    .GetIndexedProperty = StringBox.getIndexedProperty,
    .GetStringRepresentation = StringBox.getStringRepresentation,
    .get_Type = StringBox.getProviderType,
};

pub fn create(allocator: std.mem.Allocator, text: []const u8) !*anyopaque {
    const box = try allocator.create(StringBox);
    errdefer allocator.destroy(box);
    box.* = .{
        .allocator = allocator,
        .text = try allocator.dupe(u8, text),
    };
    return @ptrCast(&box.inspectable_view);
}

test "stringable box QI exposes IStringable + ICustomPropertyProvider and rejects misses" {
    var box = StringBox{
        .allocator = std.testing.allocator,
        .text = try std.testing.allocator.dupe(u8, "Azure"),
    };
    defer std.testing.allocator.free(box.text);
    const self: *anyopaque = @ptrCast(&box.inspectable_view);
    var out: *anyopaque = undefined;

    try std.testing.expectEqual(abi.S_OK, abi.hrBits(StringBox.inspectableQuery(self, &IID_IStringable, &out)));
    try std.testing.expect(out == @as(*anyopaque, @ptrCast(&box.stringable_view)));
    try std.testing.expectEqual(@as(u32, 1), StringBox.stringableRelease(out));

    try std.testing.expectEqual(abi.S_OK, abi.hrBits(StringBox.inspectableQuery(self, &gen.IID_ICustomPropertyProvider, &out)));
    try std.testing.expect(out == @as(*anyopaque, @ptrCast(&box.provider_view)));
    try std.testing.expectEqual(@as(u32, 1), StringBox.providerRelease(out));

    const bogus = abi.Guid.initString("00000000-0000-0000-0000-000000000000");
    var miss: ?*anyopaque = @ptrCast(self);
    try std.testing.expectEqual(abi.E_NOINTERFACE, abi.hrBits(StringBox.inspectableQuery(self, &bogus, @ptrCast(&miss))));
    try std.testing.expectEqual(@as(?*anyopaque, null), miss);
}

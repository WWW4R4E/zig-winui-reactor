const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const w = @import("win32");

const stringable_box = @import("stringable_box.zig");

const IID_IUnknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");
const IID_IInspectable = abi.Guid.initString("af86e2e0-b12d-4c6a-9c5a-d7aa65101e90");
const IID_IAgileObject = abi.Guid.initString("94ea2b94-e9cc-49e0-c0ff-ee64ca8f5b90");
const E_NOTIMPL: u32 = 0x80004001;

fn guidEq(a: *const abi.Guid, b: *const abi.Guid) bool {
    return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
}

const InspectableView = extern struct {
    vtbl_ptr: *const abi.IInspectable_Vtbl = &inspectable_vtbl,
};
const LabelView = extern struct {
    vtbl_ptr: *const gen.IAnnotatedScrollBarLabel_Vtbl = &label_vtbl,
};
const ProviderView = extern struct {
    vtbl_ptr: *const gen.ICustomPropertyProvider_Vtbl = &provider_vtbl,
};
const PropertyView = extern struct {
    vtbl_ptr: *const gen.ICustomProperty_Vtbl = &property_vtbl,
};

const LabelBox = struct {
    inspectable_view: InspectableView = .{},
    label_view: LabelView = .{},
    provider_view: ProviderView = .{},
    property_view: PropertyView = .{},
    refcount: u32 = 1,
    allocator: std.mem.Allocator,
    text: []const u8,
    offset: f64,
    content: *anyopaque,
    fn ownerFromInspectable(self: *anyopaque) *LabelBox {
        return @fieldParentPtr("inspectable_view", @as(*InspectableView, @ptrCast(@alignCast(self))));
    }
    fn ownerFromLabel(self: *anyopaque) *LabelBox {
        return @fieldParentPtr("label_view", @as(*LabelView, @ptrCast(@alignCast(self))));
    }
    fn ownerFromProvider(self: *anyopaque) *LabelBox {
        return @fieldParentPtr("provider_view", @as(*ProviderView, @ptrCast(@alignCast(self))));
    }
    fn ownerFromProperty(self: *anyopaque) *LabelBox {
        return @fieldParentPtr("property_view", @as(*PropertyView, @ptrCast(@alignCast(self))));
    }

    fn queryImpl(o: *LabelBox, riid: *const abi.Guid, out: **anyopaque) abi.HRESULT {
        if (guidEq(riid, &gen.IID_IAnnotatedScrollBarLabel)) {
            out.* = @ptrCast(&o.label_view);
        } else if (guidEq(riid, &gen.IID_ICustomPropertyProvider)) {
            out.* = @ptrCast(&o.provider_view);
        } else if (guidEq(riid, &gen.IID_ICustomProperty)) {
            out.* = @ptrCast(&o.property_view);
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
    fn releaseImpl(o: *LabelBox) u32 {
        o.refcount -= 1;
        const n = o.refcount;
        if (n == 0) {
            const a = o.allocator;
            const base = abi.ComPtr(abi.IInspectable_Vtbl).init(o.content, abi.currentThreadId());
            _ = base.vtbl.base.Release(base.ptr);
            a.free(o.text);
            a.destroy(o);
        }
        return n;
    }

    fn inspectableQuery(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        return queryImpl(ownerFromInspectable(self), riid, out);
    }
    fn labelQuery(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        return queryImpl(ownerFromLabel(self), riid, out);
    }
    fn providerQuery(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        return queryImpl(ownerFromProvider(self), riid, out);
    }
    fn propertyQuery(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        return queryImpl(ownerFromProperty(self), riid, out);
    }
    fn inspectableAddRef(self: *anyopaque) callconv(.winapi) u32 {
        const o = ownerFromInspectable(self);
        o.refcount += 1;
        return o.refcount;
    }
    fn labelAddRef(self: *anyopaque) callconv(.winapi) u32 {
        const o = ownerFromLabel(self);
        o.refcount += 1;
        return o.refcount;
    }
    fn providerAddRef(self: *anyopaque) callconv(.winapi) u32 {
        const o = ownerFromProvider(self);
        o.refcount += 1;
        return o.refcount;
    }
    fn propertyAddRef(self: *anyopaque) callconv(.winapi) u32 {
        const o = ownerFromProperty(self);
        o.refcount += 1;
        return o.refcount;
    }
    fn inspectableRelease(self: *anyopaque) callconv(.winapi) u32 {
        return releaseImpl(ownerFromInspectable(self));
    }
    fn labelRelease(self: *anyopaque) callconv(.winapi) u32 {
        return releaseImpl(ownerFromLabel(self));
    }
    fn providerRelease(self: *anyopaque) callconv(.winapi) u32 {
        return releaseImpl(ownerFromProvider(self));
    }
    fn propertyRelease(self: *anyopaque) callconv(.winapi) u32 {
        return releaseImpl(ownerFromProperty(self));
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

    fn boolHstring(o: *LabelBox, s: []const u8) ?abi.HSTRING {
        var hs = hstring.HString.initUtf8(o.allocator, s) catch return null;
        const handle = hs.handle;
        hs.handle = null;
        return handle;
    }

    fn getContent(self: *anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        const o = ownerFromLabel(self);
        const base = abi.ComPtr(abi.IInspectable_Vtbl).init(o.content, abi.currentThreadId());
        _ = base.vtbl.base.AddRef(base.ptr);
        out.* = o.content;
        return abi.hrFromBits(abi.S_OK);
    }
    fn getScrollOffset(self: *anyopaque, out: *f64) callconv(.winapi) abi.HRESULT {
        out.* = ownerFromLabel(self).offset;
        return abi.hrFromBits(abi.S_OK);
    }

    fn getCustomProperty(self: *anyopaque, name: ?abi.HSTRING, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        out.* = null;
        const o = ownerFromProvider(self);
        const handle = name orelse return abi.hrFromBits(abi.S_OK);
        var hs = hstring.HString{ .handle = handle };
        defer hs.deinit();
        const prop_name = hs.toUtf8(o.allocator) catch return abi.hrFromBits(abi.E_FAIL);
        defer o.allocator.free(prop_name);
        if (std.mem.eql(u8, prop_name, "Content")) {
            const p = @as(*anyopaque, @ptrCast(&o.property_view));
            _ = propertyAddRef(p);
            out.* = p;
        }
        return abi.hrFromBits(abi.S_OK);
    }
    fn getIndexedProperty(_: *anyopaque, _: ?abi.HSTRING, _: gen.TypeName, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        out.* = null;
        return abi.hrFromBits(E_NOTIMPL);
    }
    fn getStringRepresentation(self: *anyopaque, out: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
        const o = ownerFromProvider(self);
        out.* = boolHstring(o, o.text);
        return if (out.* != null) abi.hrFromBits(abi.S_OK) else abi.hrFromBits(abi.E_FAIL);
    }
    fn getProviderType(_: *anyopaque, out: *gen.TypeName) callconv(.winapi) abi.HRESULT {
        out.* = .{ .Name = null, .Kind = 0 };
        return abi.hrFromBits(abi.S_OK);
    }

    fn propertyGetType(_: *anyopaque, out: *gen.TypeName) callconv(.winapi) abi.HRESULT {
        out.* = .{ .Name = null, .Kind = 0 };
        return abi.hrFromBits(abi.S_OK);
    }
    fn propertyGetName(self: *anyopaque, out: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
        const o = ownerFromProperty(self);
        out.* = boolHstring(o, "Content");
        return if (out.* != null) abi.hrFromBits(abi.S_OK) else abi.hrFromBits(abi.E_FAIL);
    }
    fn propertyGetValue(self: *anyopaque, _: ?*anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        const o = ownerFromProperty(self);
        const base = abi.ComPtr(abi.IInspectable_Vtbl).init(o.content, abi.currentThreadId());
        _ = base.vtbl.base.AddRef(base.ptr);
        out.* = o.content;
        return abi.hrFromBits(abi.S_OK);
    }
    fn propertySetValue(_: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        return abi.hrFromBits(E_NOTIMPL);
    }
    fn propertyGetIndexedValue(_: *anyopaque, _: ?*anyopaque, _: ?*anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        out.* = null;
        return abi.hrFromBits(E_NOTIMPL);
    }
    fn propertySetIndexedValue(_: *anyopaque, _: ?*anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        return abi.hrFromBits(E_NOTIMPL);
    }
    fn propertyGetCanWrite(_: *anyopaque, out: *bool) callconv(.winapi) abi.HRESULT {
        out.* = false;
        return abi.hrFromBits(abi.S_OK);
    }
    fn propertyGetCanRead(_: *anyopaque, out: *bool) callconv(.winapi) abi.HRESULT {
        out.* = true;
        return abi.hrFromBits(abi.S_OK);
    }
};

const inspectable_vtbl: abi.IInspectable_Vtbl = .{
    .base = .{
        .QueryInterface = LabelBox.inspectableQuery,
        .AddRef = LabelBox.inspectableAddRef,
        .Release = LabelBox.inspectableRelease,
    },
    .GetIids = LabelBox.getIids,
    .GetRuntimeClassName = LabelBox.getRuntimeClassName,
    .GetTrustLevel = LabelBox.getTrustLevel,
};
const label_vtbl: gen.IAnnotatedScrollBarLabel_Vtbl = .{
    .base = .{
        .base = .{
            .QueryInterface = LabelBox.labelQuery,
            .AddRef = LabelBox.labelAddRef,
            .Release = LabelBox.labelRelease,
        },
        .GetIids = LabelBox.getIids,
        .GetRuntimeClassName = LabelBox.getRuntimeClassName,
        .GetTrustLevel = LabelBox.getTrustLevel,
    },
    .get_Content = LabelBox.getContent,
    .get_ScrollOffset = LabelBox.getScrollOffset,
};
const provider_vtbl: gen.ICustomPropertyProvider_Vtbl = .{
    .base = .{
        .base = .{
            .QueryInterface = LabelBox.providerQuery,
            .AddRef = LabelBox.providerAddRef,
            .Release = LabelBox.providerRelease,
        },
        .GetIids = LabelBox.getIids,
        .GetRuntimeClassName = LabelBox.getRuntimeClassName,
        .GetTrustLevel = LabelBox.getTrustLevel,
    },
    .GetCustomProperty = LabelBox.getCustomProperty,
    .GetIndexedProperty = LabelBox.getIndexedProperty,
    .GetStringRepresentation = LabelBox.getStringRepresentation,
    .get_Type = LabelBox.getProviderType,
};
const property_vtbl: gen.ICustomProperty_Vtbl = .{
    .base = .{
        .base = .{
            .QueryInterface = LabelBox.propertyQuery,
            .AddRef = LabelBox.propertyAddRef,
            .Release = LabelBox.propertyRelease,
        },
        .GetIids = LabelBox.getIids,
        .GetRuntimeClassName = LabelBox.getRuntimeClassName,
        .GetTrustLevel = LabelBox.getTrustLevel,
    },
    .get_Type = LabelBox.propertyGetType,
    .get_Name = LabelBox.propertyGetName,
    .GetValue = LabelBox.propertyGetValue,
    .SetValue = LabelBox.propertySetValue,
    .GetIndexedValue = LabelBox.propertyGetIndexedValue,
    .SetIndexedValue = LabelBox.propertySetIndexedValue,
    .get_CanWrite = LabelBox.propertyGetCanWrite,
    .get_CanRead = LabelBox.propertyGetCanRead,
};

fn releaseContent(content: *anyopaque) void {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(content, abi.currentThreadId());
    _ = base.vtbl.base.Release(base.ptr);
}

pub fn create(allocator: std.mem.Allocator, text: []const u8, offset: f64) !*anyopaque {
    const content = try stringable_box.create(allocator, text);
    errdefer releaseContent(content);
    const box = try allocator.create(LabelBox);
    errdefer allocator.destroy(box);
    box.* = .{
        .allocator = allocator,
        .text = try allocator.dupe(u8, text),
        .offset = offset,
        .content = content,
    };
    return @ptrCast(&box.inspectable_view);
}

test "label box QI exposes label + custom property provider and rejects misses" {
    const content = stringable_box.create(std.testing.allocator, "Azure") catch return;
    defer releaseContent(content);
    var box = LabelBox{
        .allocator = std.testing.allocator,
        .text = try std.testing.allocator.dupe(u8, "Azure"),
        .offset = 12.5,
        .content = content,
    };
    defer std.testing.allocator.free(box.text);
    const self: *anyopaque = @ptrCast(&box.inspectable_view);
    var out: *anyopaque = undefined;

    try std.testing.expectEqual(abi.S_OK, abi.hrBits(LabelBox.inspectableQuery(self, &gen.IID_IAnnotatedScrollBarLabel, &out)));
    try std.testing.expect(out == @as(*anyopaque, @ptrCast(&box.label_view)));
    var off: f64 = 0;
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(LabelBox.getScrollOffset(out, &off)));
    try std.testing.expectEqual(@as(f64, 12.5), off);
    try std.testing.expectEqual(@as(u32, 1), LabelBox.labelRelease(out));

    try std.testing.expectEqual(abi.S_OK, abi.hrBits(LabelBox.inspectableQuery(self, &gen.IID_ICustomPropertyProvider, &out)));
    try std.testing.expect(out == @as(*anyopaque, @ptrCast(&box.provider_view)));
    try std.testing.expectEqual(@as(u32, 1), LabelBox.providerRelease(out));

    const bogus = abi.Guid.initString("00000000-0000-0000-0000-000000000000");
    var miss: ?*anyopaque = @ptrCast(self);
    try std.testing.expectEqual(abi.E_NOINTERFACE, abi.hrBits(LabelBox.inspectableQuery(self, &bogus, @ptrCast(&miss))));
    try std.testing.expectEqual(@as(?*anyopaque, null), miss);
}

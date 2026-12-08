const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const string_vector = @import("zig_winrt").string_vector;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

const ir = @import("ir.zig");

const IID_IUnknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");
const IID_IAgileObject = abi.Guid.initString("94ea2b94-e9cc-49e0-c0ff-ee64ca8f5b90");
const IID_IInspectable = abi.Guid.initString("af86e2e0-b12d-4c6a-9c5a-d7aa65101e90");
const E_NOTIMPL: u32 = 0x80004001;

fn trace(comptime fmt: []const u8, args: anytype) void {
    std.debug.print("group_source: " ++ fmt ++ "\n", args);
}

fn guidEq(a: *const abi.Guid, b: *const abi.Guid) bool {
    return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
}

fn comRelease(ptr: *anyopaque) void {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(ptr, abi.currentThreadId());
    _ = base.vtbl.base.Release(base.ptr);
}

const IID_IPropertyValueStatics = abi.Guid.initString("629bdbc8-d932-4ff4-96b9-8d96c5c1e858");
const IPropertyValueStaticsVtbl = extern struct {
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

fn boxString(allocator: std.mem.Allocator, s: []const u8) !*anyopaque {
    var cid = try hstring.HString.initUtf8(allocator, "Windows.Foundation.PropertyValue");
    defer cid.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &IID_IPropertyValueStatics, &raw));
    var pv = abi.ComPtr(IPropertyValueStaticsVtbl).init(raw, abi.currentThreadId());
    defer pv.deinit();
    var hs = try hstring.HString.initUtf8(allocator, s);
    defer hs.deinit();
    var out: ?*anyopaque = null;
    try abi.check(pv.vtbl.CreateString(pv.ptr, hs.handle, &out));
    return out.?;
}

const GroupObject = struct {
    inspectable_view: InspectableView,
    provider_view: ProviderView,
    group_view: GroupView,
    refcount: u32 = 1,
    allocator: std.mem.Allocator,
    key: []const u8,
    items: *anyopaque,
    const InspectableView = extern struct {
        vtbl_ptr: *const abi.IInspectable_Vtbl = &inspectable_vtbl,
    };
    const ProviderView = extern struct {
        vtbl_ptr: *const gen.ICustomPropertyProvider_Vtbl = &provider_vtbl,
    };
    const GroupView = extern struct {
        vtbl_ptr: *const gen.ICollectionViewGroup_Vtbl = &group_vtbl,
    };

    fn ownerFromInspectable(self: *anyopaque) *GroupObject {
        return @fieldParentPtr("inspectable_view", @as(*InspectableView, @ptrCast(@alignCast(self))));
    }
    fn ownerFromProvider(self: *anyopaque) *GroupObject {
        return @fieldParentPtr("provider_view", @as(*ProviderView, @ptrCast(@alignCast(self))));
    }
    fn ownerFromGroup(self: *anyopaque) *GroupObject {
        return @fieldParentPtr("group_view", @as(*GroupView, @ptrCast(@alignCast(self))));
    }

    fn addRefCore(o: *GroupObject) callconv(.winapi) u32 {
        o.refcount += 1;
        return o.refcount;
    }
    fn releaseCore(o: *GroupObject) callconv(.winapi) u32 {
        o.refcount -= 1;
        const n = o.refcount;
        if (n == 0) {
            const a = o.allocator;
            comRelease(o.items);
            a.free(o.key);
            a.destroy(o);
        }
        return n;
    }
    fn queryInterfaceCore(o: *GroupObject, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        if (guidEq(riid, &gen.IID_ICustomPropertyProvider)) {
            out.* = @ptrCast(&o.provider_view);
        } else if (guidEq(riid, &gen.IID_ICollectionViewGroup)) {
            out.* = @ptrCast(&o.group_view);
        } else if (guidEq(riid, &string_vector.IID_IVector_IInspectable) or
            guidEq(riid, &string_vector.IID_IIterable_IInspectable))
        {
            const base = abi.ComPtr(abi.IInspectable_Vtbl).init(o.items, abi.currentThreadId());
            return base.vtbl.base.QueryInterface(base.ptr, riid, out);
        } else if (guidEq(riid, &IID_IUnknown) or guidEq(riid, &IID_IAgileObject) or guidEq(riid, &IID_IInspectable)) {
            out.* = @ptrCast(&o.inspectable_view);
        } else {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
        _ = addRefCore(o);
        return abi.hrFromBits(abi.S_OK);
    }

    fn inspectable_queryInterface(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        return queryInterfaceCore(ownerFromInspectable(self), riid, out);
    }
    fn inspectable_addRef(self: *anyopaque) callconv(.winapi) u32 {
        return addRefCore(ownerFromInspectable(self));
    }
    fn inspectable_release(self: *anyopaque) callconv(.winapi) u32 {
        return releaseCore(ownerFromInspectable(self));
    }
    fn provider_queryInterface(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        return queryInterfaceCore(ownerFromProvider(self), riid, out);
    }
    fn provider_addRef(self: *anyopaque) callconv(.winapi) u32 {
        return addRefCore(ownerFromProvider(self));
    }
    fn provider_release(self: *anyopaque) callconv(.winapi) u32 {
        return releaseCore(ownerFromProvider(self));
    }
    fn group_queryInterface(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        return queryInterfaceCore(ownerFromGroup(self), riid, out);
    }
    fn group_addRef(self: *anyopaque) callconv(.winapi) u32 {
        return addRefCore(ownerFromGroup(self));
    }
    fn group_release(self: *anyopaque) callconv(.winapi) u32 {
        return releaseCore(ownerFromGroup(self));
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

    fn getCustomProperty(self: *anyopaque, name: ?abi.HSTRING, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        out.* = null;
        const o = ownerFromProvider(self);
        return getCustomPropertyInner(o, name, out) catch abi.hrFromBits(abi.E_FAIL);
    }
    fn getCustomPropertyInner(o: *GroupObject, name: ?abi.HSTRING, out: *?*anyopaque) !abi.HRESULT {
        const h = name orelse return abi.hrFromBits(abi.E_INVALIDARG);
        var hs = hstring.HString{ .handle = h };
        const prop_name = try hs.toUtf8(o.allocator);
        defer o.allocator.free(prop_name);
        if (std.mem.eql(u8, prop_name, "Items") or std.mem.eql(u8, prop_name, "Key")) {
            const prop = try PropertyObject.create(o.allocator, o, prop_name);
            out.* = @ptrCast(&prop.view);
            return abi.hrFromBits(abi.S_OK);
        }
        return abi.hrFromBits(E_NOTIMPL);
    }
    fn getIndexedProperty(_: *anyopaque, _: ?abi.HSTRING, _: gen.TypeName, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        out.* = null;
        return abi.hrFromBits(E_NOTIMPL);
    }
    fn getStringRepresentation(self: *anyopaque, out: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
        out.* = null;
        const o = ownerFromProvider(self);
        var hs = hstring.HString.initUtf8(o.allocator, o.key) catch return abi.hrFromBits(abi.E_FAIL);
        out.* = hs.handle;
        hs.handle = null;
        return abi.hrFromBits(abi.S_OK);
    }
    fn getProviderType(_: *anyopaque, out: *gen.TypeName) callconv(.winapi) abi.HRESULT {
        out.* = .{ .Name = null, .Kind = 0 };
        return abi.hrFromBits(abi.S_OK);
    }

    fn getGroup(self: *anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        const o = ownerFromGroup(self);
        const boxed = boxString(o.allocator, o.key) catch return abi.hrFromBits(abi.E_FAIL);
        out.* = boxed;
        return abi.hrFromBits(abi.S_OK);
    }
    fn getGroupItems(self: *anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        const o = ownerFromGroup(self);
        const base = abi.ComPtr(abi.IInspectable_Vtbl).init(o.items, abi.currentThreadId());
        _ = base.vtbl.base.AddRef(base.ptr);
        out.* = o.items;
        return abi.hrFromBits(abi.S_OK);
    }

    const inspectable_vtbl: abi.IInspectable_Vtbl = .{
        .base = .{ .QueryInterface = inspectable_queryInterface, .AddRef = inspectable_addRef, .Release = inspectable_release },
        .GetIids = getIids,
        .GetRuntimeClassName = getRuntimeClassName,
        .GetTrustLevel = getTrustLevel,
    };
    const provider_vtbl: gen.ICustomPropertyProvider_Vtbl = .{
        .base = .{
            .base = .{ .QueryInterface = provider_queryInterface, .AddRef = provider_addRef, .Release = provider_release },
            .GetIids = getIids,
            .GetRuntimeClassName = getRuntimeClassName,
            .GetTrustLevel = getTrustLevel,
        },
        .GetCustomProperty = getCustomProperty,
        .GetIndexedProperty = getIndexedProperty,
        .GetStringRepresentation = getStringRepresentation,
        .get_Type = getProviderType,
    };
    const group_vtbl: gen.ICollectionViewGroup_Vtbl = .{
        .base = .{
            .base = .{ .QueryInterface = group_queryInterface, .AddRef = group_addRef, .Release = group_release },
            .GetIids = getIids,
            .GetRuntimeClassName = getRuntimeClassName,
            .GetTrustLevel = getTrustLevel,
        },
        .get_Group = getGroup,
        .get_GroupItems = getGroupItems,
    };
};

const PropertyObject = struct {
    const PropertyView = extern struct { vtbl_ptr: *const gen.ICustomProperty_Vtbl = &property_vtbl };
    view: PropertyView,
    refcount: u32 = 1,
    allocator: std.mem.Allocator,
    owner: *GroupObject,
    name: []const u8,

    fn create(allocator: std.mem.Allocator, owner: *GroupObject, name: []const u8) !*PropertyObject {
        const dup = try allocator.dupe(u8, name);
        errdefer allocator.free(dup);
        const p = try allocator.create(PropertyObject);
        errdefer allocator.destroy(p);
        const base = abi.ComPtr(abi.IInspectable_Vtbl).init(@ptrCast(&owner.inspectable_view), abi.currentThreadId());
        _ = base.vtbl.base.AddRef(base.ptr);
        p.* = .{ .view = .{}, .allocator = allocator, .owner = owner, .name = dup };
        return p;
    }
    fn selfPtr(self: *anyopaque) *PropertyObject {
        return @fieldParentPtr("view", @as(*PropertyView, @ptrCast(@alignCast(self))));
    }
    fn addRef(self: *anyopaque) callconv(.winapi) u32 {
        const p = selfPtr(self);
        p.refcount += 1;
        return p.refcount;
    }
    fn release(self: *anyopaque) callconv(.winapi) u32 {
        const p = selfPtr(self);
        p.refcount -= 1;
        const n = p.refcount;
        if (n == 0) {
            const base = abi.ComPtr(abi.IInspectable_Vtbl).init(@ptrCast(&p.owner.inspectable_view), abi.currentThreadId());
            _ = base.vtbl.base.Release(base.ptr);
            p.allocator.free(p.name);
            p.allocator.destroy(p);
        }
        return n;
    }
    fn queryInterface(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const p = selfPtr(self);
        if (guidEq(riid, &gen.IID_ICustomProperty) or guidEq(riid, &IID_IUnknown) or guidEq(riid, &IID_IAgileObject)) {
            _ = addRef(self);
            out.* = @ptrCast(&p.view);
            return abi.hrFromBits(abi.S_OK);
        }
        @as(*?*anyopaque, @ptrCast(out)).* = null;
        return abi.hrFromBits(abi.E_NOINTERFACE);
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
    fn getType(_: *anyopaque, out: *gen.TypeName) callconv(.winapi) abi.HRESULT {
        out.* = .{ .Name = null, .Kind = 0 };
        return abi.hrFromBits(abi.S_OK);
    }
    fn getName(self: *anyopaque, out: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
        out.* = null;
        const p = selfPtr(self);
        var hs = hstring.HString.initUtf8(p.allocator, p.name) catch return abi.hrFromBits(abi.E_FAIL);
        out.* = hs.handle;
        hs.handle = null;
        return abi.hrFromBits(abi.S_OK);
    }
    fn getValue(self: *anyopaque, _: ?*anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        out.* = null;
        const p = selfPtr(self);
        return getValueInner(p, out) catch abi.hrFromBits(abi.E_FAIL);
    }
    fn getValueInner(p: *PropertyObject, out: *?*anyopaque) !abi.HRESULT {
        if (std.mem.eql(u8, p.name, "Items")) {
            const base = abi.ComPtr(abi.IInspectable_Vtbl).init(p.owner.items, abi.currentThreadId());
            _ = base.vtbl.base.AddRef(base.ptr);
            out.* = p.owner.items;
        } else {
            out.* = try boxString(p.allocator, p.owner.key);
        }
        return abi.hrFromBits(abi.S_OK);
    }
    fn setValue(_: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        return abi.hrFromBits(E_NOTIMPL);
    }
    fn getIndexedValue(_: *anyopaque, _: ?*anyopaque, _: ?*anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        out.* = null;
        return abi.hrFromBits(E_NOTIMPL);
    }
    fn setIndexedValue(_: *anyopaque, _: ?*anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        return abi.hrFromBits(E_NOTIMPL);
    }
    fn getCanWrite(_: *anyopaque, out: *bool) callconv(.winapi) abi.HRESULT {
        out.* = false;
        return abi.hrFromBits(abi.S_OK);
    }
    fn getCanRead(_: *anyopaque, out: *bool) callconv(.winapi) abi.HRESULT {
        out.* = true;
        return abi.hrFromBits(abi.S_OK);
    }

    const property_vtbl: gen.ICustomProperty_Vtbl = .{
        .base = .{
            .base = .{ .QueryInterface = queryInterface, .AddRef = addRef, .Release = release },
            .GetIids = getIids,
            .GetRuntimeClassName = getRuntimeClassName,
            .GetTrustLevel = getTrustLevel,
        },
        .get_Type = getType,
        .get_Name = getName,
        .GetValue = getValue,
        .SetValue = setValue,
        .GetIndexedValue = getIndexedValue,
        .SetIndexedValue = setIndexedValue,
        .get_CanWrite = getCanWrite,
        .get_CanRead = getCanRead,
    };
};

pub fn createGroupVector(allocator: std.mem.Allocator, groups: ir.GroupedItems) !*anyopaque {
    const vec = try string_vector.StringVector.create(allocator);
    errdefer comRelease(vec.asIVector());
    for (groups.groups) |g| {
        const items_vec = try string_vector.StringVector.create(allocator);
        errdefer comRelease(items_vec.asIVector());
        for (g.items) |text| {
            const boxed = try boxString(allocator, text);
            defer comRelease(boxed);
            try abi.check(items_vec.append(boxed));
        }
        const group = try allocator.create(GroupObject);
        errdefer allocator.destroy(group);
        const dup_key = try allocator.dupe(u8, g.key);
        errdefer allocator.free(dup_key);
        group.* = .{
            .inspectable_view = .{},
            .provider_view = .{},
            .group_view = .{},
            .allocator = allocator,
            .key = dup_key,
            .items = items_vec.asIVector(),
        };
        const group_ptr: *anyopaque = @ptrCast(&group.inspectable_view);
        try abi.check(vec.append(group_ptr));
        comRelease(group_ptr);
    }
    return vec.asIVector();
}

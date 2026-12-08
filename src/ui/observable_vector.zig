const std = @import("std");

const abi = @import("zig_winrt").abi;
const HRESULT = abi.HRESULT;
const Guid = abi.Guid;
const hstring = @import("zig_winrt").hstring;
const piid = @import("zig_winrt").piid;

pub const IID_IVector_IInspectable = Guid.initString("b32bdca4-5e52-5b27-bc5d-d66a1a268c2a");
pub const IID_IVectorView_IInspectable = Guid.initString("a6487363-b074-5c60-ab16-866dce4ee54d");
pub const IID_IIterable_IInspectable = Guid.initString("092b849b-60b1-52be-a44a-6fe8e933cbe4");
pub const IID_IIterator_IInspectable = Guid.initString("cfd1b82a-6043-5e08-8597-5be2ff81681a");
pub const IID_IVectorChangedEventArgs = Guid.initString("575933df-34fe-4480-af15-07691f3d5d9b");

pub const IID_IObservableVector_IInspectable = piid.fromSignature(
    "pinterface({5917eb53-50b4-4a0d-b309-65862b3f1dbc};cinterface(IInspectable))",
);
pub const IID_VectorChangedEventHandler_IInspectable = piid.fromSignature(
    "pinterface({0c051752-9fbf-4c70-aa0c-0e4c82d9a761};cinterface(IInspectable))",
);

comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_IObservableVector_IInspectable), &[_]u8{
        0x6a, 0xc5, 0x81, 0x7b, 0x85, 0x09, 0x8d, 0x51, 0xba, 0xa9, 0x0d, 0xa9, 0xae, 0x00, 0x9f, 0x65,
    })) @compileError("IObservableVector<IInspectable> PIID derivation mismatch");
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_VectorChangedEventHandler_IInspectable), &[_]u8{
        0x01, 0xa8, 0x23, 0xb4, 0x5e, 0xd3, 0xb9, 0x56, 0x81, 0x3b, 0x00, 0x88, 0x95, 0x36, 0xcb, 0x98,
    })) @compileError("VectorChangedEventHandler<IInspectable> PIID derivation mismatch");
}

const IID_IUnknown = Guid.initString("00000000-0000-0000-c000-000000000046");
const IID_IAgileObject = Guid.initString("94ea2b94-e9cc-49e0-c0ff-ee64ca8f5b90");
const E_BOUNDS: u32 = 0x8000000B;
const E_OUTOFMEMORY: u32 = 0x8007000E;

fn sok() HRESULT {
    return abi.hrFromBits(abi.S_OK);
}
fn fail(bits: u32) HRESULT {
    return abi.hrFromBits(bits);
}
fn guidEq(a: *const Guid, b: *const Guid) bool {
    return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
}
fn releaseItem(ptr: *anyopaque) void {
    const slot: *const *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(ptr));
    _ = slot.*.Release(ptr);
}
fn addRefItem(ptr: *anyopaque) u32 {
    const slot: *const *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(ptr));
    return slot.*.AddRef(ptr);
}

const IVectorVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    GetAt: *const fn (*anyopaque, u32, *?*anyopaque) callconv(.winapi) HRESULT,
    get_Size: *const fn (*anyopaque, *u32) callconv(.winapi) HRESULT,
    GetView: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) HRESULT,
    IndexOf: *const fn (*anyopaque, ?*anyopaque, *u32, *bool) callconv(.winapi) HRESULT,
    SetAt: *const fn (*anyopaque, u32, ?*anyopaque) callconv(.winapi) HRESULT,
    InsertAt: *const fn (*anyopaque, u32, ?*anyopaque) callconv(.winapi) HRESULT,
    RemoveAt: *const fn (*anyopaque, u32) callconv(.winapi) HRESULT,
    Append: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) HRESULT,
    RemoveAtEnd: *const fn (*anyopaque) callconv(.winapi) HRESULT,
    Clear: *const fn (*anyopaque) callconv(.winapi) HRESULT,
    GetMany: *const fn (*anyopaque, u32, u32, [*]?*anyopaque, *u32) callconv(.winapi) HRESULT,
    ReplaceAll: *const fn (*anyopaque, u32, [*]?*anyopaque) callconv(.winapi) HRESULT,
};
const IObservableVectorVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    add_VectorChanged: *const fn (*anyopaque, ?*anyopaque, *i64) callconv(.winapi) HRESULT,
    remove_VectorChanged: *const fn (*anyopaque, i64) callconv(.winapi) HRESULT,
};
const IIterableVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    First: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) HRESULT,
};
const IVectorViewVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    GetAt: *const fn (*anyopaque, u32, *?*anyopaque) callconv(.winapi) HRESULT,
    Size: *const fn (*anyopaque, *u32) callconv(.winapi) HRESULT,
    IndexOf: *const fn (*anyopaque, ?*anyopaque, *u32, *bool) callconv(.winapi) HRESULT,
    GetMany: *const fn (*anyopaque, u32, u32, [*]?*anyopaque, *u32) callconv(.winapi) HRESULT,
};
const IIteratorVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Current: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) HRESULT,
    get_HasCurrent: *const fn (*anyopaque, *bool) callconv(.winapi) HRESULT,
    MoveNext: *const fn (*anyopaque, *bool) callconv(.winapi) HRESULT,
    GetMany: *const fn (*anyopaque, u32, [*]?*anyopaque, *u32) callconv(.winapi) HRESULT,
};
const HandlerVtbl = extern struct {
    base: abi.IUnknown_Vtbl,
    Invoke: *const fn (*anyopaque, ?*anyopaque, ?*anyopaque) callconv(.winapi) HRESULT,
};
const ArgsVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_CollectionChange: *const fn (*anyopaque, *i32) callconv(.winapi) HRESULT,
    get_Index: *const fn (*anyopaque, *u32) callconv(.winapi) HRESULT,
};

const Args = struct {
    allocator: std.mem.Allocator,
    vtbl_ptr: *const ArgsVtbl = &args_vtbl,
    refcount: u32 = 1,
    change: i32,
    index: u32,

    fn qi(self: *Args, riid: *const Guid, out: **anyopaque) HRESULT {
        if (guidEq(riid, &IID_IVectorChangedEventArgs) or
            guidEq(riid, &IID_IUnknown) or guidEq(riid, abi.IID_IInspectable) or
            guidEq(riid, &IID_IAgileObject))
        {
            out.* = @ptrCast(&self.vtbl_ptr);
            _ = self.addRef();
            return sok();
        }
        @as(*?*anyopaque, @ptrCast(out)).* = null;
        return fail(abi.E_NOINTERFACE);
    }
    fn addRef(self: *Args) u32 {
        self.refcount += 1;
        return self.refcount;
    }
    fn release(self: *Args) u32 {
        self.refcount -= 1;
        const n = self.refcount;
        if (n == 0) self.allocator.destroy(self);
        return n;
    }
};

fn argsQi(p: *anyopaque, r: *const Guid, o: **anyopaque) callconv(.winapi) HRESULT {
    return argsOwner(p).qi(r, o);
}
fn argsAdd(p: *anyopaque) callconv(.winapi) u32 {
    return argsOwner(p).addRef();
}
fn argsRelease(p: *anyopaque) callconv(.winapi) u32 {
    return argsOwner(p).release();
}
fn argsGetIids(_: *anyopaque, c: ?*u32, _: [*]?*Guid) callconv(.winapi) HRESULT {
    if (c) |x| x.* = 0;
    return sok();
}
fn argsRCN(self: *anyopaque, out: *?abi.HSTRING) callconv(.winapi) HRESULT {
    const a = argsOwner(self).allocator;
    var hs = hstring.HString.initUtf8(a, "Windows.Foundation.Collections.IVectorChangedEventArgs") catch return fail(abi.E_FAIL);
    out.* = hs.handle;
    hs.handle = null;
    return sok();
}
fn argsTrust(_: *anyopaque, out: *?abi.TrustLevel) callconv(.winapi) HRESULT {
    out.* = @fromBackingInt(@intCast(0));
    return sok();
}
fn argsChange(p: *anyopaque, out: *i32) callconv(.winapi) HRESULT {
    out.* = argsOwner(p).change;
    return sok();
}
fn argsIndex(p: *anyopaque, out: *u32) callconv(.winapi) HRESULT {
    out.* = argsOwner(p).index;
    return sok();
}
fn argsOwner(p: *anyopaque) *Args {
    return @ptrFromInt(@intFromPtr(p) - @offsetOf(Args, "vtbl_ptr"));
}
const args_vtbl = ArgsVtbl{
    .base = .{
        .base = .{ .QueryInterface = argsQi, .AddRef = argsAdd, .Release = argsRelease },
        .GetIids = argsGetIids,
        .GetRuntimeClassName = argsRCN,
        .GetTrustLevel = argsTrust,
    },
    .get_CollectionChange = argsChange,
    .get_Index = argsIndex,
};

const VectorView = struct {
    allocator: std.mem.Allocator,
    vtbl_ptr: *const IVectorViewVtbl = &view_vtbl,
    items: []?*anyopaque,
    refcount: u32 = 1,

    fn create(a: std.mem.Allocator, src: []const *anyopaque) !*VectorView {
        const copy = try a.alloc(?*anyopaque, src.len);
        for (src, 0..) |item, i| {
            copy[i] = item;
            _ = addRefItem(item);
        }
        const p = try a.create(VectorView);
        p.* = .{ .allocator = a, .items = copy };
        return p;
    }
    fn qi(self: *VectorView, riid: *const Guid, out: **anyopaque) HRESULT {
        if (guidEq(riid, &IID_IVectorView_IInspectable) or guidEq(riid, &IID_IUnknown) or
            guidEq(riid, abi.IID_IInspectable) or guidEq(riid, &IID_IAgileObject))
        {
            out.* = @ptrCast(&self.vtbl_ptr);
            _ = self.addRef();
            return sok();
        }
        @as(*?*anyopaque, @ptrCast(out)).* = null;
        return fail(abi.E_NOINTERFACE);
    }
    fn addRef(self: *VectorView) u32 {
        self.refcount += 1;
        return self.refcount;
    }
    fn release(self: *VectorView) u32 {
        self.refcount -= 1;
        if (self.refcount == 0) {
            for (self.items) |it| if (it) |x| releaseItem(x);
            self.allocator.free(self.items);
            self.allocator.destroy(self);
        }
        return self.refcount;
    }
};
fn vwQi(p: *anyopaque, r: *const Guid, o: **anyopaque) callconv(.winapi) HRESULT {
    return viewOwner(p).qi(r, o);
}
fn vwAdd(p: *anyopaque) callconv(.winapi) u32 {
    return viewOwner(p).addRef();
}
fn vwRelease(p: *anyopaque) callconv(.winapi) u32 {
    return viewOwner(p).release();
}
fn vwIids(_: *anyopaque, c: ?*u32, _: [*]?*Guid) callconv(.winapi) HRESULT {
    if (c) |x| x.* = 0;
    return sok();
}
fn vwRCN(self: *anyopaque, o: *?abi.HSTRING) callconv(.winapi) HRESULT {
    var hs = hstring.HString.initUtf8(viewOwner(self).allocator, "Windows.Foundation.Collections.IVectorView`1") catch return fail(abi.E_FAIL);
    o.* = hs.handle;
    hs.handle = null;
    return sok();
}
fn vwTrust(_: *anyopaque, o: *?abi.TrustLevel) callconv(.winapi) HRESULT {
    o.* = @fromBackingInt(@intCast(0));
    return sok();
}
fn vwGetAt(p: *anyopaque, i: u32, o: *?*anyopaque) callconv(.winapi) HRESULT {
    const v = viewOwner(p);
    if (i >= v.items.len) return fail(E_BOUNDS);
    const item = v.items[i] orelse return fail(E_BOUNDS);
    o.* = item;
    _ = addRefItem(item);
    return sok();
}
fn vwSize(p: *anyopaque, o: *u32) callconv(.winapi) HRESULT {
    o.* = @intCast(viewOwner(p).items.len);
    return sok();
}
fn vwIndexOf(p: *anyopaque, value: ?*anyopaque, i: *u32, found: *bool) callconv(.winapi) HRESULT {
    i.* = 0;
    found.* = false;
    const v = value orelse return sok();
    for (viewOwner(p).items, 0..) |it, n| if (it != null and it.? == v) {
        i.* = @intCast(n);
        found.* = true;
        break;
    };
    return sok();
}
fn vwGetMany(p: *anyopaque, start: u32, count: u32, dst: [*]?*anyopaque, written: *u32) callconv(.winapi) HRESULT {
    const v = viewOwner(p);
    var n: u32 = 0;
    if (start < v.items.len) {
        const avail = @min(count, @as(u32, @intCast(v.items.len)) - start);
        while (n < avail) : (n += 1) {
            const it = v.items[start + n] orelse break;
            dst[n] = it;
            _ = addRefItem(it);
        }
    }
    written.* = n;
    return sok();
}
fn viewOwner(p: *anyopaque) *VectorView {
    return @ptrFromInt(@intFromPtr(p) - @offsetOf(VectorView, "vtbl_ptr"));
}
const view_vtbl = IVectorViewVtbl{
    .base = .{
        .base = .{ .QueryInterface = vwQi, .AddRef = vwAdd, .Release = vwRelease },
        .GetIids = vwIids,
        .GetRuntimeClassName = vwRCN,
        .GetTrustLevel = vwTrust,
    },
    .GetAt = vwGetAt,
    .Size = vwSize,
    .IndexOf = vwIndexOf,
    .GetMany = vwGetMany,
};

const Iterator = struct {
    allocator: std.mem.Allocator,
    vtbl_ptr: *const IIteratorVtbl = &iter_vtbl,
    owner: *VectorView,
    index: usize = 0,
    refcount: u32 = 1,

    fn qi(self: *Iterator, riid: *const Guid, out: **anyopaque) HRESULT {
        if (guidEq(riid, &IID_IIterator_IInspectable) or guidEq(riid, &IID_IUnknown) or
            guidEq(riid, abi.IID_IInspectable) or guidEq(riid, &IID_IAgileObject))
        {
            out.* = @ptrCast(&self.vtbl_ptr);
            _ = self.addRef();
            return sok();
        }
        @as(*?*anyopaque, @ptrCast(out)).* = null;
        return fail(abi.E_NOINTERFACE);
    }
    fn addRef(self: *Iterator) u32 {
        self.refcount += 1;
        return self.refcount;
    }
    fn release(self: *Iterator) u32 {
        self.refcount -= 1;
        if (self.refcount == 0) {
            _ = self.owner.release();
            self.allocator.destroy(self);
        }
        return self.refcount;
    }
};
fn itQi(p: *anyopaque, r: *const Guid, o: **anyopaque) callconv(.winapi) HRESULT {
    return iterOwner(p).qi(r, o);
}
fn itAdd(p: *anyopaque) callconv(.winapi) u32 {
    return iterOwner(p).addRef();
}
fn itRelease(p: *anyopaque) callconv(.winapi) u32 {
    return iterOwner(p).release();
}
fn itIids(_: *anyopaque, c: ?*u32, _: [*]?*Guid) callconv(.winapi) HRESULT {
    if (c) |x| x.* = 0;
    return sok();
}
fn itRCN(self: *anyopaque, o: *?abi.HSTRING) callconv(.winapi) HRESULT {
    var hs = hstring.HString.initUtf8(iterOwner(self).allocator, "Windows.Foundation.Collections.IIterator`1") catch return fail(abi.E_FAIL);
    o.* = hs.handle;
    hs.handle = null;
    return sok();
}
fn itTrust(_: *anyopaque, o: *?abi.TrustLevel) callconv(.winapi) HRESULT {
    o.* = @fromBackingInt(@intCast(0));
    return sok();
}
fn itCurrent(p: *anyopaque, o: *?*anyopaque) callconv(.winapi) HRESULT {
    const it = iterOwner(p);
    if (it.index >= it.owner.items.len) return fail(E_BOUNDS);
    const v = it.owner.items[it.index] orelse return fail(E_BOUNDS);
    o.* = v;
    _ = addRefItem(v);
    return sok();
}
fn itHas(p: *anyopaque, o: *bool) callconv(.winapi) HRESULT {
    o.* = iterOwner(p).index < iterOwner(p).owner.items.len;
    return sok();
}
fn itMove(p: *anyopaque, o: *bool) callconv(.winapi) HRESULT {
    const it = iterOwner(p);
    if (it.index < it.owner.items.len) it.index += 1;
    o.* = it.index < it.owner.items.len;
    return sok();
}
fn itGetMany(p: *anyopaque, count: u32, dst: [*]?*anyopaque, written: *u32) callconv(.winapi) HRESULT {
    const it = iterOwner(p);
    const avail: u32 = if (it.index < it.owner.items.len)
        @min(count, @as(u32, @intCast(it.owner.items.len)) - @as(u32, @intCast(it.index)))
    else
        0;
    var n: u32 = 0;
    while (n < avail) : (n += 1) {
        const v = it.owner.items[it.index + n] orelse break;
        dst[n] = v;
        _ = addRefItem(v);
    }
    it.index += n;
    written.* = n;
    return sok();
}
fn iterOwner(p: *anyopaque) *Iterator {
    return @ptrFromInt(@intFromPtr(p) - @offsetOf(Iterator, "vtbl_ptr"));
}
const iter_vtbl = IIteratorVtbl{
    .base = .{
        .base = .{ .QueryInterface = itQi, .AddRef = itAdd, .Release = itRelease },
        .GetIids = itIids,
        .GetRuntimeClassName = itRCN,
        .GetTrustLevel = itTrust,
    },
    .get_Current = itCurrent,
    .get_HasCurrent = itHas,
    .MoveNext = itMove,
    .GetMany = itGetMany,
};

const HandlerEntry = struct { ptr: *anyopaque, token: i64 };

pub const ObservableVector = struct {
    allocator: std.mem.Allocator,
    ivector_vtbl: *const IVectorVtbl = &vector_vtbl,
    iiterable_vtbl: *const IIterableVtbl = &iterable_vtbl,
    iobservable_vtbl: *const IObservableVectorVtbl = &observable_vtbl,
    refcount: u32 = 1,
    items: std.ArrayListUnmanaged(*anyopaque) = .empty,
    handlers: std.ArrayListUnmanaged(HandlerEntry) = .empty,
    next_token: i64 = 1,

    pub fn create(allocator: std.mem.Allocator) !*ObservableVector {
        const p = try allocator.create(ObservableVector);
        p.* = .{ .allocator = allocator };
        return p;
    }

    pub fn asIVector(self: *ObservableVector) *anyopaque {
        return @ptrCast(&self.ivector_vtbl);
    }
    pub fn asIObservableVector(self: *ObservableVector) *anyopaque {
        return @ptrCast(&self.iobservable_vtbl);
    }

    fn deinit(self: *ObservableVector) void {
        for (self.handlers.items) |h| releaseItem(h.ptr);
        self.handlers.deinit(self.allocator);
        for (self.items.items) |item| releaseItem(item);
        self.items.deinit(self.allocator);
        self.allocator.destroy(self);
    }

    fn queryInterface(self: *ObservableVector, riid: *const Guid, out: **anyopaque, which: enum { vec, iter, obs }) HRESULT {
        if (guidEq(riid, &IID_IObservableVector_IInspectable)) {
            out.* = @ptrCast(&self.iobservable_vtbl);
        } else if (guidEq(riid, &IID_IIterable_IInspectable)) {
            out.* = @ptrCast(&self.iiterable_vtbl);
        } else if (guidEq(riid, &IID_IVector_IInspectable) or
            guidEq(riid, &IID_IUnknown) or guidEq(riid, abi.IID_IInspectable) or
            guidEq(riid, &IID_IAgileObject))
        {
            _ = which;
            out.* = @ptrCast(&self.ivector_vtbl);
        } else {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return fail(abi.E_NOINTERFACE);
        }
        _ = self.addRef();
        return sok();
    }
    fn addRef(self: *ObservableVector) u32 {
        self.refcount += 1;
        return self.refcount;
    }
    fn release(self: *ObservableVector) u32 {
        self.refcount -= 1;
        const n = self.refcount;
        if (n == 0) self.deinit();
        return n;
    }
    fn getIids(_: *ObservableVector, count: ?*u32, iids: [*]?*Guid) HRESULT {
        const ids = [_]*const Guid{ &IID_IObservableVector_IInspectable, &IID_IVector_IInspectable, &IID_IIterable_IInspectable, abi.IID_IInspectable };
        if (count) |c| c.* = @intCast(ids.len);
        for (ids, 0..) |id, i| iids[i] = @constCast(id);
        return sok();
    }
    fn rcn(self: *ObservableVector, out: *?abi.HSTRING) HRESULT {
        var hs = hstring.HString.initUtf8(self.allocator, "Windows.Foundation.Collections.IObservableVector`1") catch return fail(abi.E_FAIL);
        out.* = hs.handle;
        hs.handle = null;
        return sok();
    }
    fn trust(_: *ObservableVector, out: *?abi.TrustLevel) HRESULT {
        out.* = @fromBackingInt(@intCast(0));
        return sok();
    }

    fn getAt(self: *ObservableVector, index: u32, out: *?*anyopaque) HRESULT {
        if (index >= self.items.items.len) return fail(E_BOUNDS);
        const item = self.items.items[index];
        out.* = item;
        _ = addRefItem(item);
        return sok();
    }
    fn getSize(self: *ObservableVector, out: *u32) HRESULT {
        out.* = @intCast(self.items.items.len);
        return sok();
    }
    fn getView(self: *ObservableVector, out: *?*anyopaque) HRESULT {
        const view = VectorView.create(self.allocator, self.items.items) catch return fail(E_OUTOFMEMORY);
        out.* = @ptrCast(&view.vtbl_ptr);
        return sok();
    }
    fn indexOf(self: *ObservableVector, value: ?*anyopaque, index: *u32, found: *bool) HRESULT {
        index.* = 0;
        found.* = false;
        const v = value orelse return sok();
        for (self.items.items, 0..) |item, i| if (item == v) {
            index.* = @intCast(i);
            found.* = true;
            break;
        };
        return sok();
    }

    fn fire(self: *ObservableVector, change: i32, index: u32) void {
        if (self.handlers.items.len == 0) return;
        const snapshot = self.allocator.dupe(HandlerEntry, self.handlers.items) catch return;
        defer self.allocator.free(snapshot);
        const args = self.allocator.create(Args) catch return;
        args.* = .{ .allocator = self.allocator, .change = change, .index = index };
        for (snapshot) |h| {
            const slot: *const *const HandlerVtbl = @ptrCast(@alignCast(h.ptr));
            const hr = slot.*.Invoke(h.ptr, self.asIObservableVector(), @ptrCast(&args.vtbl_ptr));
            if (abi.hrBits(hr) != abi.S_OK) {
                std.debug.print("observable_vector: VectorChanged handler failed: 0x{x}\n", .{abi.hrBits(hr)});
            }
        }
        _ = args.release();
    }

    fn setAt(self: *ObservableVector, index: u32, value: ?*anyopaque) HRESULT {
        if (index >= self.items.items.len) return fail(E_BOUNDS);
        const v = value orelse return fail(abi.E_INVALIDARG);
        releaseItem(self.items.items[index]);
        self.items.items[index] = v;
        _ = addRefItem(v);
        self.fire(3, index);
        return sok();
    }
    fn insertAt(self: *ObservableVector, index: u32, value: ?*anyopaque) HRESULT {
        if (index > self.items.items.len) return fail(E_BOUNDS);
        const v = value orelse return fail(abi.E_INVALIDARG);
        self.items.insert(self.allocator, index, v) catch return fail(E_OUTOFMEMORY);
        _ = addRefItem(v);
        self.fire(1, index);
        return sok();
    }
    fn removeAt(self: *ObservableVector, index: u32) HRESULT {
        if (index >= self.items.items.len) return fail(E_BOUNDS);
        releaseItem(self.items.orderedRemove(index));
        self.fire(2, index);
        return sok();
    }
    pub fn append(self: *ObservableVector, value: ?*anyopaque) HRESULT {
        const v = value orelse return fail(abi.E_INVALIDARG);
        self.items.append(self.allocator, v) catch return fail(E_OUTOFMEMORY);
        _ = addRefItem(v);
        self.fire(1, @intCast(self.items.items.len - 1));
        return sok();
    }
    fn removeAtEnd(self: *ObservableVector) HRESULT {
        if (self.items.items.len == 0) return fail(E_BOUNDS);
        releaseItem(self.items.pop().?);
        self.fire(2, @intCast(self.items.items.len));
        return sok();
    }
    fn clear(self: *ObservableVector) HRESULT {
        for (self.items.items) |item| releaseItem(item);
        self.items.clearRetainingCapacity();
        self.fire(0, 0);
        return sok();
    }
    fn getMany(self: *ObservableVector, start: u32, count: u32, dst: [*]?*anyopaque, written: *u32) HRESULT {
        var n: u32 = 0;
        if (start < self.items.items.len) {
            const avail = @min(count, @as(u32, @intCast(self.items.items.len)) - start);
            while (n < avail) : (n += 1) {
                const item = self.items.items[start + n];
                dst[n] = item;
                _ = addRefItem(item);
            }
        }
        written.* = n;
        return sok();
    }
    fn replaceAll(self: *ObservableVector, count: u32, src: [*]?*anyopaque) HRESULT {
        for (self.items.items) |item| releaseItem(item);
        self.items.clearRetainingCapacity();
        for (0..count) |i| {
            const v = src[i] orelse continue;
            self.items.append(self.allocator, v) catch return fail(E_OUTOFMEMORY);
            _ = addRefItem(v);
        }
        self.fire(0, 0);
        return sok();
    }

    fn addHandler(self: *ObservableVector, handler: ?*anyopaque, token: *i64) HRESULT {
        const h = handler orelse return fail(abi.E_INVALIDARG);
        const t = self.next_token;
        self.next_token += 1;
        self.handlers.append(self.allocator, .{ .ptr = h, .token = t }) catch return fail(E_OUTOFMEMORY);
        _ = addRefItem(h);
        token.* = t;
        return sok();
    }
    fn removeHandler(self: *ObservableVector, token: i64) HRESULT {
        for (self.handlers.items, 0..) |h, i| {
            if (h.token == token) {
                releaseItem(h.ptr);
                _ = self.handlers.orderedRemove(i);
                return sok();
            }
        }
        return sok();
    }

    pub fn replaceItems(self: *ObservableVector, items: []const *anyopaque) !void {
        for (self.items.items) |item| releaseItem(item);
        self.items.clearRetainingCapacity();
        try self.items.appendSlice(self.allocator, items);
        for (items) |item| _ = addRefItem(item);
        self.fire(0, 0);
    }
    pub fn len(self: *const ObservableVector) usize {
        return self.items.items.len;
    }

    pub fn insertBoxed(self: *ObservableVector, index: usize, value: *anyopaque) !void {
        try abi.check(self.insertAt(@intCast(index), value));
    }

    pub fn removeBoxedAt(self: *ObservableVector, index: usize) !void {
        try abi.check(self.removeAt(@intCast(index)));
    }

    pub fn setBoxedAt(self: *ObservableVector, index: usize, value: *anyopaque) !void {
        try abi.check(self.setAt(@intCast(index), value));
    }

    pub fn moveBoxed(self: *ObservableVector, from: usize, to: usize) !void {
        if (from >= self.items.items.len or to >= self.items.items.len) return error.Bounds;
        if (from == to) return;
        const item = self.items.items[from];
        _ = addRefItem(item);
        _ = self.items.orderedRemove(from);
        self.items.insert(self.allocator, to, item) catch {
            releaseItem(item);
            return error.OutOfMemory;
        };
        self.fire(2, @intCast(from));
        self.fire(1, @intCast(to));
        releaseItem(item);
    }
};

fn vecOwner(p: *anyopaque) *ObservableVector {
    return @ptrFromInt(@intFromPtr(p) - @offsetOf(ObservableVector, "ivector_vtbl"));
}
fn iterVtblOwner(p: *anyopaque) *ObservableVector {
    return @ptrFromInt(@intFromPtr(p) - @offsetOf(ObservableVector, "iiterable_vtbl"));
}
fn obsOwner(p: *anyopaque) *ObservableVector {
    return @ptrFromInt(@intFromPtr(p) - @offsetOf(ObservableVector, "iobservable_vtbl"));
}

fn v_qi(p: *anyopaque, r: *const Guid, o: **anyopaque) callconv(.winapi) HRESULT {
    return vecOwner(p).queryInterface(r, o, .vec);
}
fn v_add(p: *anyopaque) callconv(.winapi) u32 {
    return vecOwner(p).addRef();
}
fn v_release(p: *anyopaque) callconv(.winapi) u32 {
    return vecOwner(p).release();
}
fn v_iids(p: *anyopaque, c: ?*u32, i: [*]?*Guid) callconv(.winapi) HRESULT {
    return vecOwner(p).getIids(c, i);
}
fn v_rcn(p: *anyopaque, o: *?abi.HSTRING) callconv(.winapi) HRESULT {
    return vecOwner(p).rcn(o);
}
fn v_trust(p: *anyopaque, o: *?abi.TrustLevel) callconv(.winapi) HRESULT {
    return vecOwner(p).trust(o);
}
fn v_getAt(p: *anyopaque, i: u32, o: *?*anyopaque) callconv(.winapi) HRESULT {
    return vecOwner(p).getAt(i, o);
}
fn v_size(p: *anyopaque, o: *u32) callconv(.winapi) HRESULT {
    return vecOwner(p).getSize(o);
}
fn v_view(p: *anyopaque, o: *?*anyopaque) callconv(.winapi) HRESULT {
    return vecOwner(p).getView(o);
}
fn v_indexOf(p: *anyopaque, v: ?*anyopaque, i: *u32, f: *bool) callconv(.winapi) HRESULT {
    return vecOwner(p).indexOf(v, i, f);
}
fn v_setAt(p: *anyopaque, i: u32, v: ?*anyopaque) callconv(.winapi) HRESULT {
    return vecOwner(p).setAt(i, v);
}
fn v_insertAt(p: *anyopaque, i: u32, v: ?*anyopaque) callconv(.winapi) HRESULT {
    return vecOwner(p).insertAt(i, v);
}
fn v_removeAt(p: *anyopaque, i: u32) callconv(.winapi) HRESULT {
    return vecOwner(p).removeAt(i);
}
fn v_append(p: *anyopaque, v: ?*anyopaque) callconv(.winapi) HRESULT {
    return vecOwner(p).append(v);
}
fn v_removeAtEnd(p: *anyopaque) callconv(.winapi) HRESULT {
    return vecOwner(p).removeAtEnd();
}
fn v_clear(p: *anyopaque) callconv(.winapi) HRESULT {
    return vecOwner(p).clear();
}
fn v_getMany(p: *anyopaque, s: u32, c: u32, d: [*]?*anyopaque, w: *u32) callconv(.winapi) HRESULT {
    return vecOwner(p).getMany(s, c, d, w);
}
fn v_replaceAll(p: *anyopaque, c: u32, d: [*]?*anyopaque) callconv(.winapi) HRESULT {
    return vecOwner(p).replaceAll(c, d);
}

const vector_inspect = abi.IInspectable_Vtbl{
    .base = .{ .QueryInterface = v_qi, .AddRef = v_add, .Release = v_release },
    .GetIids = v_iids,
    .GetRuntimeClassName = v_rcn,
    .GetTrustLevel = v_trust,
};
const vector_vtbl = IVectorVtbl{
    .base = vector_inspect,
    .GetAt = v_getAt,
    .get_Size = v_size,
    .GetView = v_view,
    .IndexOf = v_indexOf,
    .SetAt = v_setAt,
    .InsertAt = v_insertAt,
    .RemoveAt = v_removeAt,
    .Append = v_append,
    .RemoveAtEnd = v_removeAtEnd,
    .Clear = v_clear,
    .GetMany = v_getMany,
    .ReplaceAll = v_replaceAll,
};

fn ib_qi(p: *anyopaque, r: *const Guid, o: **anyopaque) callconv(.winapi) HRESULT {
    return iterVtblOwner(p).queryInterface(r, o, .iter);
}
fn ib_add(p: *anyopaque) callconv(.winapi) u32 {
    return iterVtblOwner(p).addRef();
}
fn ib_release(p: *anyopaque) callconv(.winapi) u32 {
    return iterVtblOwner(p).release();
}
fn ib_iids(p: *anyopaque, c: ?*u32, i: [*]?*Guid) callconv(.winapi) HRESULT {
    return iterVtblOwner(p).getIids(c, i);
}
fn ib_rcn(p: *anyopaque, o: *?abi.HSTRING) callconv(.winapi) HRESULT {
    return iterVtblOwner(p).rcn(o);
}
fn ib_trust(p: *anyopaque, o: *?abi.TrustLevel) callconv(.winapi) HRESULT {
    return iterVtblOwner(p).trust(o);
}
fn ib_first(p: *anyopaque, out: *?*anyopaque) callconv(.winapi) HRESULT {
    const owner = iterVtblOwner(p);
    const view = VectorView.create(owner.allocator, owner.items.items) catch return fail(E_OUTOFMEMORY);
    const it = owner.allocator.create(Iterator) catch return fail(E_OUTOFMEMORY);
    it.* = .{ .allocator = owner.allocator, .owner = view };
    out.* = @ptrCast(&it.vtbl_ptr);
    return sok();
}
const iterable_vtbl = IIterableVtbl{
    .base = .{
        .base = .{ .QueryInterface = ib_qi, .AddRef = ib_add, .Release = ib_release },
        .GetIids = ib_iids,
        .GetRuntimeClassName = ib_rcn,
        .GetTrustLevel = ib_trust,
    },
    .First = ib_first,
};

fn ob_qi(p: *anyopaque, r: *const Guid, o: **anyopaque) callconv(.winapi) HRESULT {
    return obsOwner(p).queryInterface(r, o, .obs);
}
fn ob_add(p: *anyopaque) callconv(.winapi) u32 {
    return obsOwner(p).addRef();
}
fn ob_release(p: *anyopaque) callconv(.winapi) u32 {
    return obsOwner(p).release();
}
fn ob_iids(p: *anyopaque, c: ?*u32, i: [*]?*Guid) callconv(.winapi) HRESULT {
    return obsOwner(p).getIids(c, i);
}
fn ob_rcn(p: *anyopaque, o: *?abi.HSTRING) callconv(.winapi) HRESULT {
    return obsOwner(p).rcn(o);
}
fn ob_trust(p: *anyopaque, o: *?abi.TrustLevel) callconv(.winapi) HRESULT {
    return obsOwner(p).trust(o);
}
fn ob_addHandler(p: *anyopaque, h: ?*anyopaque, t: *i64) callconv(.winapi) HRESULT {
    return obsOwner(p).addHandler(h, t);
}
fn ob_removeHandler(p: *anyopaque, t: i64) callconv(.winapi) HRESULT {
    return obsOwner(p).removeHandler(t);
}

const observable_vtbl = IObservableVectorVtbl{
    .base = .{
        .base = .{ .QueryInterface = ob_qi, .AddRef = ob_add, .Release = ob_release },
        .GetIids = ob_iids,
        .GetRuntimeClassName = ob_rcn,
        .GetTrustLevel = ob_trust,
    },
    .add_VectorChanged = ob_addHandler,
    .remove_VectorChanged = ob_removeHandler,
};

const FakeHandler = struct {
    vtbl_ptr: *const HandlerVtbl,
    changes: std.ArrayListUnmanaged(struct { change: i32, index: u32 }) = .empty,

    fn qi(_: *anyopaque, r: *const Guid, out: **anyopaque) callconv(.winapi) HRESULT {
        if (guidEq(r, &IID_VectorChangedEventHandler_IInspectable) or guidEq(r, &IID_IUnknown)) return sok();
        @as(*?*anyopaque, @ptrCast(out)).* = null;
        return fail(abi.E_NOINTERFACE);
    }
    fn add(_: *anyopaque) callconv(.winapi) u32 {
        return 2;
    }
    fn release(_: *anyopaque) callconv(.winapi) u32 {
        return 1;
    }
    fn invoke(self: *anyopaque, _: ?*anyopaque, args: ?*anyopaque) callconv(.winapi) HRESULT {
        const f: *FakeHandler = @ptrCast(@alignCast(self));
        const a = args orelse return sok();
        const slot: *const *const ArgsVtbl = @ptrCast(@alignCast(a));
        var change: i32 = 0;
        var index: u32 = 0;
        _ = slot.*.get_CollectionChange(a, &change);
        _ = slot.*.get_Index(a, &index);
        f.changes.append(std.heap.page_allocator, .{ .change = change, .index = index }) catch {};
        return sok();
    }
};

test "derived observable-vector IIDs match independent golden values" {
    var buf: [36]u8 = undefined;
    const obs = IID_IObservableVector_IInspectable;
    const bytes = std.mem.asBytes(&obs);
    _ = try std.fmt.bufPrint(&buf, "{x:0>2}{x:0>2}{x:0>2}{x:0>2}-{x:0>2}{x:0>2}-{x:0>2}{x:0>2}-{x:0>2}{x:0>2}-{x:0>2}{x:0>2}{x:0>2}{x:0>2}{x:0>2}{x:0>2}", .{ bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7], bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15] });
    try std.testing.expectEqual(@as(u8, 0x6a), bytes[0]);
    try std.testing.expectEqual(@as(u8, 0x65), bytes[15]);
}

test "#85: IObservableVector vtable has declared-methods-only layout" {
    try std.testing.expectEqual(@as(usize, 8 * @sizeOf(usize)), @sizeOf(IObservableVectorVtbl));

    const a = std.heap.page_allocator;
    const vec = try ObservableVector.create(a);
    defer _ = vec.release();

    const Box = struct {
        vtbl: *const abi.IUnknown_Vtbl,
        fn qi(_: *anyopaque, _: *const Guid, _: **anyopaque) callconv(.winapi) HRESULT {
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
        fn add(_: *anyopaque) callconv(.winapi) u32 {
            return 2;
        }
        fn rel(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
    };
    const box_vtbl = abi.IUnknown_Vtbl{ .QueryInterface = Box.qi, .AddRef = Box.add, .Release = Box.rel };
    var box_obj = Box{ .vtbl = &box_vtbl };
    const boxed: *anyopaque = @ptrCast(&box_obj.vtbl);
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(vec.append(boxed)));

    const vtbl = HandlerVtbl{ .base = .{ .QueryInterface = FakeHandler.qi, .AddRef = FakeHandler.add, .Release = FakeHandler.release }, .Invoke = FakeHandler.invoke };
    var fake = FakeHandler{ .vtbl_ptr = &vtbl };
    defer fake.changes.deinit(std.heap.page_allocator);
    const obs_ptr = vec.asIObservableVector();
    const obs_vtbl: *const *const IObservableVectorVtbl = @ptrCast(@alignCast(obs_ptr));
    var token: i64 = 0;
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(obs_vtbl.*.add_VectorChanged(obs_ptr, @ptrCast(&fake), &token)));
    try std.testing.expect(token != 0);
    try std.testing.expectEqual(@as(usize, 1), vec.handlers.items.len);

    const iv_ptr = vec.asIVector();
    const iv_vtbl: *const *const IVectorVtbl = @ptrCast(@alignCast(iv_ptr));
    var got: ?*anyopaque = null;
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(iv_vtbl.*.GetAt(iv_ptr, 0, &got)));
    try std.testing.expectEqual(boxed, got.?);
    releaseItem(got.?);
}

test "observable vector exposes IObservableVector and fires VectorChanged on mutators" {
    const vtbl = HandlerVtbl{ .base = .{ .QueryInterface = FakeHandler.qi, .AddRef = FakeHandler.add, .Release = FakeHandler.release }, .Invoke = FakeHandler.invoke };
    var fake = FakeHandler{ .vtbl_ptr = &vtbl };
    defer fake.changes.deinit(std.heap.page_allocator);

    const a = std.heap.page_allocator;
    const vec = try ObservableVector.create(a);
    defer _ = vec.release();

    var out: ?*anyopaque = null;
    const hr = vec.queryInterface(&IID_IObservableVector_IInspectable, @ptrCast(&out), .vec);
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(hr));
    try std.testing.expect(out != null);
    _ = vec.release();
    var token: i64 = 0;
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(vec.addHandler(@ptrCast(&fake), &token)));
    try std.testing.expect(token != 0);

    var boxed: *anyopaque = undefined;
    const Box = struct {
        vtbl: *const abi.IUnknown_Vtbl,
        fn qi(_: *anyopaque, _: *const Guid, _: **anyopaque) callconv(.winapi) HRESULT {
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
        fn add(_: *anyopaque) callconv(.winapi) u32 {
            return 2;
        }
        fn rel(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
    };
    const box_vtbl = abi.IUnknown_Vtbl{ .QueryInterface = Box.qi, .AddRef = Box.add, .Release = Box.rel };
    var box_obj = Box{ .vtbl = &box_vtbl };
    boxed = @ptrCast(&box_obj.vtbl);

    try std.testing.expectEqual(abi.S_OK, abi.hrBits(vec.append(boxed)));
    try std.testing.expectEqual(@as(usize, 1), fake.changes.items.len);
    try std.testing.expectEqual(@as(i32, 1), fake.changes.items[0].change);
    try std.testing.expectEqual(@as(u32, 0), fake.changes.items[0].index);

    try std.testing.expectEqual(abi.S_OK, abi.hrBits(vec.removeAt(0)));
    try std.testing.expectEqual(@as(usize, 2), fake.changes.items.len);
    try std.testing.expectEqual(@as(i32, 2), fake.changes.items[1].change);
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(vec.removeHandler(token)));
}

test "#85 moveBoxed emits Remove+Insert once with stable boxed identity" {
    const a = std.heap.page_allocator;
    const vec = try ObservableVector.create(a);
    defer _ = vec.release();

    const vtbl = HandlerVtbl{ .base = .{ .QueryInterface = FakeHandler.qi, .AddRef = FakeHandler.add, .Release = FakeHandler.release }, .Invoke = FakeHandler.invoke };
    var fake = FakeHandler{ .vtbl_ptr = &vtbl };
    defer fake.changes.deinit(a);
    var token: i64 = 0;
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(vec.addHandler(@ptrCast(&fake), &token)));

    const Refs = struct { vtbl: *const abi.IUnknown_Vtbl, refs: u32 };
    const Box = struct {
        vtbl: *const abi.IUnknown_Vtbl,
        refs: u32 = 1,
        fn qi(_: *anyopaque, _: *const Guid, _: **anyopaque) callconv(.winapi) HRESULT {
            return fail(abi.E_NOINTERFACE);
        }
        fn add(s: *anyopaque) callconv(.winapi) u32 {
            const b: *Refs = @ptrCast(@alignCast(s));
            b.refs += 1;
            return b.refs;
        }
        fn rel(s: *anyopaque) callconv(.winapi) u32 {
            const b: *Refs = @ptrCast(@alignCast(s));
            b.refs -= 1;
            return b.refs;
        }
    };
    const box_vtbl = abi.IUnknown_Vtbl{ .QueryInterface = Box.qi, .AddRef = Box.add, .Release = Box.rel };
    var b0 = Box{ .vtbl = &box_vtbl };
    var b1 = Box{ .vtbl = &box_vtbl };
    var b2 = Box{ .vtbl = &box_vtbl };

    try abi.check(vec.append(@ptrCast(&b0)));
    try abi.check(vec.append(@ptrCast(&b1)));
    try abi.check(vec.append(@ptrCast(&b2)));
    fake.changes.clearRetainingCapacity();

    try vec.moveBoxed(2, 0);
    try std.testing.expectEqual(@as(usize, 2), fake.changes.items.len);
    try std.testing.expectEqual(@as(i32, 2), fake.changes.items[0].change);
    try std.testing.expectEqual(@as(u32, 2), fake.changes.items[0].index);
    try std.testing.expectEqual(@as(i32, 1), fake.changes.items[1].change);
    try std.testing.expectEqual(@as(u32, 0), fake.changes.items[1].index);

    var item: ?*anyopaque = null;
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(vec.getAt(0, &item)));
    try std.testing.expectEqual(@as(*anyopaque, @ptrCast(&b2)), item.?);
    try std.testing.expectEqual(@as(u32, 3), b2.refs);
    releaseItem(item.?);
    fake.changes.clearRetainingCapacity();
    try std.testing.expectError(error.Bounds, vec.moveBoxed(9, 0));
    try vec.moveBoxed(1, 1);
    try std.testing.expectEqual(@as(usize, 0), fake.changes.items.len);
}

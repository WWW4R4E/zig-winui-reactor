const std = @import("std");
const a = std.heap.page_allocator;

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const piid = @import("zig_winrt").piid;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

const ir = @import("ir.zig");

fn queryInterface(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type) !abi.ComPtr(Vtbl) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(Vtbl).init(out, abi.currentThreadId());
}

fn comRelease(ptr: *anyopaque) void {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(ptr, abi.currentThreadId());
    _ = base.vtbl.base.Release(base.ptr);
}

fn guidEq(x: *const abi.Guid, y: *const abi.Guid) bool {
    return std.mem.eql(u8, std.mem.asBytes(x), std.mem.asBytes(y));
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

fn propertyValueStatics() !abi.ComPtr(IPropertyValueStaticsVtbl) {
    var cid = try hstring.HString.initUtf8(a, "Windows.Foundation.PropertyValue");
    defer cid.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &IID_IPropertyValueStatics, &raw));
    return abi.ComPtr(IPropertyValueStaticsVtbl).init(raw, abi.currentThreadId());
}

fn boxString(s: []const u8) !*anyopaque {
    var f = try propertyValueStatics();
    defer f.deinit();
    var hs = try hstring.HString.initUtf8(a, s);
    defer hs.deinit();
    var out: ?*anyopaque = null;
    try abi.check(f.vtbl.CreateString(f.ptr, hs.handle, &out));
    return out.?;
}

const IID_IPropertyValue = abi.Guid.initString("4bd682dd-7554-40e9-9a9b-82654ede7e62");
const IPropertyValueVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Type: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
    get_IsNumericScalar: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
    GetUInt8: *const fn (*anyopaque, *u8) callconv(.winapi) abi.HRESULT,
    GetInt16: *const fn (*anyopaque, *i16) callconv(.winapi) abi.HRESULT,
    GetUInt16: *const fn (*anyopaque, *u16) callconv(.winapi) abi.HRESULT,
    GetInt32: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
    GetUInt32: *const fn (*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
    GetInt64: *const fn (*anyopaque, *i64) callconv(.winapi) abi.HRESULT,
    GetUInt64: *const fn (*anyopaque, *u64) callconv(.winapi) abi.HRESULT,
    GetSingle: *const fn (*anyopaque, *f32) callconv(.winapi) abi.HRESULT,
    GetDouble: *const fn (*anyopaque, *f64) callconv(.winapi) abi.HRESULT,
    GetChar16: *const fn (*anyopaque, *u16) callconv(.winapi) abi.HRESULT,
    GetBoolean: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
    GetString: *const fn (*anyopaque, *?abi.HSTRING) callconv(.winapi) abi.HRESULT,
};

const IID_IStringable = abi.Guid.initString("96369f54-5eb6-48f0-abce-c1b211e627c3");
const IStringableVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    ToString: *const fn (*anyopaque, *?abi.HSTRING) callconv(.winapi) abi.HRESULT,
};

fn objectText(obj: ?*anyopaque) ?[]u8 {
    const o = obj orelse return null;
    var pv = queryInterface(o, &IID_IPropertyValue, IPropertyValueVtbl) catch null;
    if (pv) |*p| {
        var hs: ?abi.HSTRING = null;
        if (abi.hrBits(p.vtbl.GetString(p.ptr, &hs)) == abi.S_OK and hs != null) {
            p.deinit();
            var owned = hstring.HString{ .handle = hs };
            defer owned.deinit();
            return owned.toUtf8(a) catch null;
        }
        p.deinit();
    }
    var sb = queryInterface(o, &IID_IStringable, IStringableVtbl) catch return null;
    defer sb.deinit();
    var hs: ?abi.HSTRING = null;
    if (abi.hrBits(sb.vtbl.ToString(sb.ptr, &hs)) != abi.S_OK or hs == null) return null;
    var owned = hstring.HString{ .handle = hs };
    defer owned.deinit();
    return owned.toUtf8(a) catch null;
}

const IID_IUnknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");
const IID_IInspectable = abi.Guid.initString("af86e2e0-b12d-4c6f-9c5a-607ba0cf5ee5");
const IID_IAgileObject = abi.Guid.initString("94ea2b94-e9cc-49e0-c0ff-ee64ca8f5b90");
const IID_IMarshal = abi.Guid.initString("00000003-0000-0000-c000-000000000046");
const IID_IAsyncInfo = abi.Guid.initString("00000036-0000-0000-c000-000000000046");

pub const IID_ListViewItemToKeyHandler = abi.Guid.initString("2a47f009-91fc-54ce-9861-344e80f7e9d7");
pub const IID_ListViewKeyToItemHandler = abi.Guid.initString("46c8e78e-b948-5ef3-b845-b278b5918ba9");
pub const IID_IAsyncAction = abi.Guid.initString("5a648006-843a-4da9-865b-9d26e5dfad7b");
pub const IID_AsyncActionCompletedHandler = abi.Guid.initString("a4ed5c81-76c9-40bd-8be6-b1d90fb20ae7");

pub const IID_IAsyncOperationObject = piid.fromSignature(
    "pinterface({9fc2b0bb-e446-44e2-aa61-9cab8f636af2};cinterface(IInspectable))",
);

fn enableAgile(ftm: *?*anyopaque, self: *anyopaque) void {
    if (ftm.* != null) return;
    var f: ?*anyopaque = null;
    const unk: ?*w.system.com.IUnknown = @ptrCast(@alignCast(self));
    _ = w.ole32.CoCreateFreeThreadedMarshaler(unk, @ptrCast(&f));
    ftm.* = f;
}

fn delegateQIFn(comptime H: type, comptime iid: abi.Guid) fn (*anyopaque, *const abi.Guid, **anyopaque) callconv(.winapi) abi.HRESULT {
    return struct {
        fn f(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            const s: *H = @ptrCast(@alignCast(self));
            if (guidEq(riid, &iid) or guidEq(riid, &IID_IUnknown) or guidEq(riid, &IID_IAgileObject)) {
                s.refcount += 1;
                out.* = self;
                return abi.hrFromBits(abi.S_OK);
            }
            if (guidEq(riid, &IID_IMarshal)) {
                if (s.ftm) |ftm| {
                    const unk: *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(
                        @as(*const *const abi.IUnknown_Vtbl, @ptrCast(@alignCast(ftm))).*,
                    ));
                    return unk.QueryInterface(ftm, riid, out);
                }
            }
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
    }.f;
}

fn delegateAddRef(comptime H: type) fn (*anyopaque) callconv(.winapi) u32 {
    return struct {
        fn f(self: *anyopaque) callconv(.winapi) u32 {
            const s: *H = @ptrCast(@alignCast(self));
            s.refcount += 1;
            return s.refcount;
        }
    }.f;
}

fn delegateRelease(comptime H: type, comptime on_free: fn (*H) void) fn (*anyopaque) callconv(.winapi) u32 {
    return struct {
        fn f(self: *anyopaque) callconv(.winapi) u32 {
            const s: *H = @ptrCast(@alignCast(self));
            s.refcount -= 1;
            const n = s.refcount;
            if (n == 0) on_free(s);
            return n;
        }
    }.f;
}

const ItemToKeyVtbl = extern struct {
    base: abi.IUnknown_Vtbl,
    Invoke: *const fn (*anyopaque, ?*anyopaque, *?abi.HSTRING) callconv(.winapi) abi.HRESULT,
};

const ItemToKeyDelegate = struct {
    vtable_ptr: *const ItemToKeyVtbl = &item_to_key_vtbl,
    refcount: u32 = 1,
    ftm: ?*anyopaque = null,
    map: *const fn ([]const u8) []const u8,

    fn create(map: *const fn ([]const u8) []const u8) !*ItemToKeyDelegate {
        const p = try a.create(ItemToKeyDelegate);
        p.* = .{ .map = map };
        enableAgile(&p.ftm, @ptrCast(p));
        return p;
    }
};

const itemToKeyQI = delegateQIFn(ItemToKeyDelegate, IID_ListViewItemToKeyHandler);
fn itemToKeyRelease(self: *anyopaque) callconv(.winapi) u32 {
    return delegateRelease(ItemToKeyDelegate, struct {
        fn free(s: *ItemToKeyDelegate) void {
            if (s.ftm) |f| comRelease(f);
            a.destroy(s);
        }
    }.free)(self);
}
fn itemToKeyInvoke(self: *anyopaque, item: ?*anyopaque, out: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
    const s: *ItemToKeyDelegate = @ptrCast(@alignCast(self));
    out.* = null;
    const text = objectText(item) orelse return abi.hrFromBits(abi.S_OK);
    defer a.free(text);
    const key = s.map(text);
    var hs = hstring.HString.initUtf8(a, key) catch return abi.hrFromBits(abi.S_OK);
    out.* = hs.handle;
    hs.handle = null;
    return abi.hrFromBits(abi.S_OK);
}
const item_to_key_vtbl = ItemToKeyVtbl{
    .base = .{ .QueryInterface = itemToKeyQI, .AddRef = delegateAddRef(ItemToKeyDelegate), .Release = itemToKeyRelease },
    .Invoke = itemToKeyInvoke,
};

const KeyToItemVtbl = extern struct {
    base: abi.IUnknown_Vtbl,
    Invoke: *const fn (*anyopaque, ?*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

const KeyToItemDelegate = struct {
    vtable_ptr: *const KeyToItemVtbl = &key_to_item_vtbl,
    refcount: u32 = 1,
    ftm: ?*anyopaque = null,
    map: *const fn ([]const u8) []const u8,

    fn create(map: *const fn ([]const u8) []const u8) !*KeyToItemDelegate {
        const p = try a.create(KeyToItemDelegate);
        p.* = .{ .map = map };
        enableAgile(&p.ftm, @ptrCast(p));
        return p;
    }
    fn retain(self: *KeyToItemDelegate) void {
        self.refcount += 1;
    }
    fn release(self: *KeyToItemDelegate) void {
        self.refcount -= 1;
        if (self.refcount == 0) {
            if (self.ftm) |f| comRelease(f);
            a.destroy(self);
        }
    }
};

const keyToItemQI = delegateQIFn(KeyToItemDelegate, IID_ListViewKeyToItemHandler);
fn keyToItemAddRef(self: *anyopaque) callconv(.winapi) u32 {
    return delegateAddRef(KeyToItemDelegate)(self);
}
fn keyToItemRelease(self: *anyopaque) callconv(.winapi) u32 {
    return delegateRelease(KeyToItemDelegate, struct {
        fn free(s: *KeyToItemDelegate) void {
            if (s.ftm) |f| comRelease(f);
            a.destroy(s);
        }
    }.free)(self);
}
fn keyToItemInvoke(self: *anyopaque, key: ?*anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
    const s: *KeyToItemDelegate = @ptrCast(@alignCast(self));
    out.* = null;
    const key_text = objectText(key) orelse return abi.hrFromBits(abi.S_OK);
    defer a.free(key_text);
    const item_text = s.map(key_text);
    const boxed = boxString(item_text) catch return abi.hrFromBits(abi.S_OK);
    const op = createCompletedObjectOp(boxed) catch {
        comRelease(boxed);
        return abi.hrFromBits(abi.S_OK);
    };
    out.* = @ptrCast(op);
    return abi.hrFromBits(abi.S_OK);
}
const key_to_item_vtbl = KeyToItemVtbl{
    .base = .{ .QueryInterface = keyToItemQI, .AddRef = keyToItemAddRef, .Release = keyToItemRelease },
    .Invoke = keyToItemInvoke,
};

const AsyncObjectOpVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    put_Completed: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_Completed: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    GetResults: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

const AsyncOpCompletedVtbl = extern struct {
    base: abi.IUnknown_Vtbl,
    Invoke: *const fn (*anyopaque, ?*anyopaque, i32) callconv(.winapi) abi.HRESULT,
};

const AsyncObjectOp = struct {
    vtable_ptr: *const AsyncObjectOpVtbl = &async_object_op_vtbl,
    refcount: u32 = 1,
    ftm: ?*anyopaque = null,
    result: ?*anyopaque,
    handler: ?*anyopaque = null,

    fn retain(self: *AsyncObjectOp) void {
        self.refcount += 1;
    }
    fn release(self: *AsyncObjectOp) void {
        self.refcount -= 1;
        if (self.refcount == 0) {
            if (self.handler) |h| comRelease(h);
            if (self.result) |r| comRelease(r);
            if (self.ftm) |f| comRelease(f);
            a.destroy(self);
        }
    }
};

const AsyncInfoVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Id: *const fn (*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
    get_Status: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
    get_ErrorCode: *const fn (*anyopaque, *abi.HRESULT) callconv(.winapi) abi.HRESULT,
    Cancel: *const fn (*anyopaque) callconv(.winapi) abi.HRESULT,
    Close: *const fn (*anyopaque) callconv(.winapi) abi.HRESULT,
};

const AsyncInfoTearOff = struct {
    vtable_ptr: *const AsyncInfoVtbl = &async_info_vtbl,
    refcount: u32 = 1,
    owner: *AsyncObjectOp,
};

fn asyncObjectOpQI(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
    const s: *AsyncObjectOp = @ptrCast(@alignCast(self));
    if (guidEq(riid, &IID_IAsyncInfo)) {
        const t = a.create(AsyncInfoTearOff) catch {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return abi.hrFromBits(abi.E_FAIL);
        };
        t.* = .{ .owner = s };
        s.retain();
        out.* = @ptrCast(t);
        return abi.hrFromBits(abi.S_OK);
    }
    if (guidEq(riid, &IID_IAsyncOperationObject) or guidEq(riid, &IID_IInspectable) or
        guidEq(riid, &IID_IUnknown) or guidEq(riid, &IID_IAgileObject))
    {
        s.retain();
        out.* = self;
        return abi.hrFromBits(abi.S_OK);
    }
    if (guidEq(riid, &IID_IMarshal)) {
        if (s.ftm) |ftm| {
            const unk: *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(
                @as(*const *const abi.IUnknown_Vtbl, @ptrCast(@alignCast(ftm))).*,
            ));
            return unk.QueryInterface(ftm, riid, out);
        }
    }
    @as(*?*anyopaque, @ptrCast(out)).* = null;
    return abi.hrFromBits(abi.E_NOINTERFACE);
}
fn asyncObjectOpAddRef(self: *anyopaque) callconv(.winapi) u32 {
    const s: *AsyncObjectOp = @ptrCast(@alignCast(self));
    s.retain();
    return s.refcount;
}
fn asyncObjectOpRelease(self: *anyopaque) callconv(.winapi) u32 {
    const s: *AsyncObjectOp = @ptrCast(@alignCast(self));
    const n = s.refcount - 1;
    s.release();
    return n;
}
fn inspectableGetIids(_: *anyopaque, count: ?*u32, _: [*]?*abi.Guid) callconv(.winapi) abi.HRESULT {
    if (count) |c| c.* = 0;
    return abi.hrFromBits(abi.S_OK);
}
fn inspectableGetRuntimeClassName(_: *anyopaque, out: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
    out.* = null;
    return abi.hrFromBits(abi.S_OK);
}
fn inspectableGetTrustLevel(_: *anyopaque, out: *?abi.TrustLevel) callconv(.winapi) abi.HRESULT {
    out.* = @fromBackingInt(@intCast(0));
    return abi.hrFromBits(abi.S_OK);
}
fn asyncObjectOpPutCompleted(self: *anyopaque, handler: ?*anyopaque) callconv(.winapi) abi.HRESULT {
    const s: *AsyncObjectOp = @ptrCast(@alignCast(self));
    const h = handler orelse return abi.hrFromBits(abi.E_INVALIDARG);
    if (s.handler) |old| comRelease(old);
    s.handler = h;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(h, abi.currentThreadId());
    _ = base.vtbl.base.AddRef(h);
    const vt: *const AsyncOpCompletedVtbl = @ptrCast(@alignCast(@as(*const *const AsyncOpCompletedVtbl, @ptrCast(@alignCast(h))).*));
    _ = vt.Invoke(h, self, 1);
    return abi.hrFromBits(abi.S_OK);
}
fn asyncObjectOpGetCompleted(self: *anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
    const s: *AsyncObjectOp = @ptrCast(@alignCast(self));
    out.* = s.handler;
    if (s.handler) |h| {
        const base = abi.ComPtr(abi.IInspectable_Vtbl).init(h, abi.currentThreadId());
        _ = base.vtbl.base.AddRef(h);
    }
    return abi.hrFromBits(abi.S_OK);
}
fn asyncObjectOpGetResults(self: *anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
    const s: *AsyncObjectOp = @ptrCast(@alignCast(self));
    out.* = s.result;
    if (s.result) |r| {
        const base = abi.ComPtr(abi.IInspectable_Vtbl).init(r, abi.currentThreadId());
        _ = base.vtbl.base.AddRef(r);
    }
    return abi.hrFromBits(abi.S_OK);
}
const async_object_op_vtbl = AsyncObjectOpVtbl{
    .base = .{
        .base = .{ .QueryInterface = asyncObjectOpQI, .AddRef = asyncObjectOpAddRef, .Release = asyncObjectOpRelease },
        .GetIids = inspectableGetIids,
        .GetRuntimeClassName = inspectableGetRuntimeClassName,
        .GetTrustLevel = inspectableGetTrustLevel,
    },
    .put_Completed = asyncObjectOpPutCompleted,
    .get_Completed = asyncObjectOpGetCompleted,
    .GetResults = asyncObjectOpGetResults,
};

fn createCompletedObjectOp(boxed_item: ?*anyopaque) !*AsyncObjectOp {
    const p = try a.create(AsyncObjectOp);
    p.* = .{ .result = boxed_item };
    enableAgile(&p.ftm, @ptrCast(p));
    return p;
}

fn asyncInfoQI(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
    const t: *AsyncInfoTearOff = @ptrCast(@alignCast(self));
    return asyncObjectOpQI(@ptrCast(t.owner), riid, out);
}
fn asyncInfoAddRef(self: *anyopaque) callconv(.winapi) u32 {
    const t: *AsyncInfoTearOff = @ptrCast(@alignCast(self));
    t.refcount += 1;
    _ = asyncObjectOpAddRef(@ptrCast(t.owner));
    return t.refcount;
}
fn asyncInfoRelease(self: *anyopaque) callconv(.winapi) u32 {
    const t: *AsyncInfoTearOff = @ptrCast(@alignCast(self));
    t.refcount -= 1;
    _ = asyncObjectOpRelease(@ptrCast(t.owner));
    const n = t.refcount;
    if (n == 0) a.destroy(t);
    return n;
}
fn asyncInfoGetId(_: *anyopaque, out: *u32) callconv(.winapi) abi.HRESULT {
    out.* = 1;
    return abi.hrFromBits(abi.S_OK);
}
fn asyncInfoGetStatus(_: *anyopaque, out: *i32) callconv(.winapi) abi.HRESULT {
    out.* = 1;
    return abi.hrFromBits(abi.S_OK);
}
fn asyncInfoGetErrorCode(_: *anyopaque, out: *abi.HRESULT) callconv(.winapi) abi.HRESULT {
    out.* = abi.hrFromBits(abi.S_OK);
    return abi.hrFromBits(abi.S_OK);
}
fn asyncInfoCancel(_: *anyopaque) callconv(.winapi) abi.HRESULT {
    return abi.hrFromBits(abi.S_OK);
}
fn asyncInfoClose(_: *anyopaque) callconv(.winapi) abi.HRESULT {
    return abi.hrFromBits(abi.S_OK);
}
const async_info_vtbl = AsyncInfoVtbl{
    .base = .{
        .base = .{ .QueryInterface = asyncInfoQI, .AddRef = asyncInfoAddRef, .Release = asyncInfoRelease },
        .GetIids = inspectableGetIids,
        .GetRuntimeClassName = inspectableGetRuntimeClassName,
        .GetTrustLevel = inspectableGetTrustLevel,
    },
    .get_Id = asyncInfoGetId,
    .get_Status = asyncInfoGetStatus,
    .get_ErrorCode = asyncInfoGetErrorCode,
    .Cancel = asyncInfoCancel,
    .Close = asyncInfoClose,
};

const IAsyncActionVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    put_Completed: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_Completed: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    GetResults: *const fn (*anyopaque) callconv(.winapi) abi.HRESULT,
};

const ActionCompletedDelegate = struct {
    vtable_ptr: *const AsyncOpCompletedVtbl = &action_completed_vtbl,
    refcount: u32 = 1,
    ftm: ?*anyopaque = null,
    action: *anyopaque,
};

const actionCompletedQI = delegateQIFn(ActionCompletedDelegate, IID_AsyncActionCompletedHandler);
fn actionCompletedAddRef(self: *anyopaque) callconv(.winapi) u32 {
    return delegateAddRef(ActionCompletedDelegate)(self);
}
fn actionCompletedRelease(self: *anyopaque) callconv(.winapi) u32 {
    return delegateRelease(ActionCompletedDelegate, struct {
        fn free(s: *ActionCompletedDelegate) void {
            if (s.ftm) |f| comRelease(f);
            a.destroy(s);
        }
    }.free)(self);
}
fn actionCompletedInvoke(self: *anyopaque, _: ?*anyopaque, _: i32) callconv(.winapi) abi.HRESULT {
    const s: *ActionCompletedDelegate = @ptrCast(@alignCast(self));
    _ = actionCompletedAddRef(self);
    comRelease(s.action);
    _ = actionCompletedRelease(self);
    return abi.hrFromBits(abi.S_OK);
}
const action_completed_vtbl = AsyncOpCompletedVtbl{
    .base = .{ .QueryInterface = actionCompletedQI, .AddRef = actionCompletedAddRef, .Release = actionCompletedRelease },
    .Invoke = actionCompletedInvoke,
};

fn persistenceStatics() !abi.ComPtr(gen.IListViewPersistenceHelperStatics_Vtbl) {
    var cid = try hstring.HString.initUtf8(a, gen.class_id_ListViewPersistenceHelper);
    defer cid.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IListViewPersistenceHelperStatics, &raw));
    return abi.ComPtr(gen.IListViewPersistenceHelperStatics_Vtbl).init(raw, abi.currentThreadId());
}

pub fn scrollIntoView(ref: *ir.RefSlot, item: []const u8, alignment: ir.ScrollIntoViewAlignment) !void {
    if (item.len == 0) return;
    const obj = ref.obj orelse return;
    var lv = queryInterface(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl) catch return;
    defer lv.deinit();
    const boxed = try boxString(item);
    defer comRelease(boxed);
    try abi.check(lv.vtbl.ScrollIntoView_2(lv.ptr, boxed, @backingInt(alignment)));
}

pub fn getRelativeScrollPosition(ref: *ir.RefSlot, itemToKey: *const fn ([]const u8) []const u8) ![]u8 {
    const obj = ref.obj orelse return error.NoRefAttached;
    var lv = queryInterface(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl) catch return error.NotListView;
    defer lv.deinit();

    const del = try ItemToKeyDelegate.create(itemToKey);
    var statics = try persistenceStatics();
    defer statics.deinit();

    var hs: ?abi.HSTRING = null;
    try abi.check(statics.vtbl.GetRelativeScrollPosition(statics.ptr, lv.ptr, @ptrCast(del), &hs));
    _ = itemToKeyRelease(@ptrCast(del));

    const handle = hs orelse return error.NoRelativePosition;
    var owned = hstring.HString{ .handle = handle };
    defer owned.deinit();
    return owned.toUtf8(a);
}

pub fn setRelativeScrollPosition(ref: *ir.RefSlot, position: []const u8, keyToItem: *const fn ([]const u8) []const u8) !void {
    if (position.len == 0) return;
    const obj = ref.obj orelse return error.NoRefAttached;
    var lv = queryInterface(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl) catch return error.NotListView;
    defer lv.deinit();

    const del = try KeyToItemDelegate.create(keyToItem);
    var hs = try hstring.HString.initUtf8(a, position);
    defer hs.deinit();
    var statics = try persistenceStatics();
    defer statics.deinit();

    var op_raw: ?*anyopaque = null;
    try abi.check(statics.vtbl.SetRelativeScrollPositionAsync(
        statics.ptr,
        lv.ptr,
        hs.handle,
        @ptrCast(del),
        &op_raw,
    ));
    del.release();

    const op = op_raw orelse return error.NoAsyncAction;
    var action = abi.ComPtr(IAsyncActionVtbl).init(op, abi.currentThreadId());
    _ = action.vtbl.base.base.AddRef(op);
    const done = try a.create(ActionCompletedDelegate);
    done.* = .{ .action = op };
    enableAgile(&done.ftm, @ptrCast(done));
    try abi.check(action.vtbl.put_Completed(action.ptr, @ptrCast(done)));
    _ = actionCompletedRelease(@ptrCast(done));
    action.deinit();
}

test "ScrollIntoViewAlignment values match the WinMD enum (i32 by value)" {
    try std.testing.expectEqual(@as(i32, 0), @backingInt(ir.ScrollIntoViewAlignment.default));
    try std.testing.expectEqual(@as(i32, 1), @backingInt(ir.ScrollIntoViewAlignment.leading));
}

test "pinned persistence delegate / async IIDs are distinct; derived one is version-5" {
    const iids = [_]abi.Guid{
        IID_ListViewItemToKeyHandler,
        IID_ListViewKeyToItemHandler,
        IID_IAsyncAction,
        IID_AsyncActionCompletedHandler,
        IID_IAsyncOperationObject,
    };
    try std.testing.expectEqual(@as(u16, 5), (IID_IAsyncOperationObject.Ints.c >> 12) & 0xf);
    for (iids, 0..) |g, i| {
        for (iids[i + 1 ..]) |other| {
            try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&g), std.mem.asBytes(&other)));
        }
    }
}

test "persistence delegates answer their own IID and reject a wrong one (negative)" {
    const map = struct {
        fn f(text: []const u8) []const u8 {
            return text;
        }
    }.f;

    const item_ctx = try a.create(ItemToKeyDelegate);
    defer a.destroy(item_ctx);
    item_ctx.* = .{ .map = map };
    var out: ?*anyopaque = null;
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(itemToKeyQI(@ptrCast(item_ctx), &IID_ListViewItemToKeyHandler, @ptrCast(&out))));
    try std.testing.expect(out != null);
    out = null;
    try std.testing.expectEqual(abi.E_NOINTERFACE, abi.hrBits(itemToKeyQI(@ptrCast(item_ctx), &IID_ListViewKeyToItemHandler, @ptrCast(&out))));
    try std.testing.expect(out == null);
    const key_ctx = try a.create(KeyToItemDelegate);
    defer a.destroy(key_ctx);
    key_ctx.* = .{ .map = map };
    out = null;
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(keyToItemQI(@ptrCast(key_ctx), &IID_ListViewKeyToItemHandler, @ptrCast(&out))));
    try std.testing.expect(out != null);
    out = null;
    try std.testing.expectEqual(abi.E_NOINTERFACE, abi.hrBits(keyToItemQI(@ptrCast(key_ctx), &IID_ListViewItemToKeyHandler, @ptrCast(&out))));
    try std.testing.expect(out == null);
}

const FakeOpHandler = struct {
    vtable_ptr: *const AsyncOpCompletedVtbl = &fake_op_vtbl,
    refcount: u32 = 1,
    calls: u32 = 0,
    status: i32 = 0,
};
fn fakeOpQI(_: *anyopaque, _: *const abi.Guid, _: **anyopaque) callconv(.winapi) abi.HRESULT {
    return abi.hrFromBits(abi.E_NOINTERFACE);
}
fn fakeOpAddRef(self: *anyopaque) callconv(.winapi) u32 {
    const s: *FakeOpHandler = @ptrCast(@alignCast(self));
    s.refcount += 1;
    return s.refcount;
}
fn fakeOpRelease(self: *anyopaque) callconv(.winapi) u32 {
    const s: *FakeOpHandler = @ptrCast(@alignCast(self));
    s.refcount -= 1;
    return s.refcount;
}
fn fakeOpInvoke(self: *anyopaque, _: ?*anyopaque, status: i32) callconv(.winapi) abi.HRESULT {
    const s: *FakeOpHandler = @ptrCast(@alignCast(self));
    s.calls += 1;
    s.status = status;
    return abi.hrFromBits(abi.S_OK);
}
const fake_op_vtbl = AsyncOpCompletedVtbl{
    .base = .{ .QueryInterface = fakeOpQI, .AddRef = fakeOpAddRef, .Release = fakeOpRelease },
    .Invoke = fakeOpInvoke,
};

test "completed IAsyncOperation<object> reports Completed and fires a late handler" {
    const op = try createCompletedObjectOp(null);
    var out: ?*anyopaque = null;
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(asyncObjectOpQI(@ptrCast(op), &IID_IAsyncInfo, @ptrCast(&out))));
    try std.testing.expect(out != null);
    const info: *AsyncInfoTearOff = @ptrCast(@alignCast(out.?));
    var status: i32 = 0;
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(asyncInfoGetStatus(@ptrCast(info), &status)));
    try std.testing.expectEqual(@as(i32, 1), status);

    var handler = FakeOpHandler{};
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(asyncObjectOpPutCompleted(@ptrCast(op), @ptrCast(&handler))));
    try std.testing.expectEqual(@as(u32, 1), handler.calls);
    try std.testing.expectEqual(@as(i32, 1), handler.status);

    out = null;
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(asyncObjectOpGetResults(@ptrCast(op), @ptrCast(&out))));
    try std.testing.expect(out == null);

    _ = asyncInfoRelease(@ptrCast(info));
    _ = asyncObjectOpRelease(@ptrCast(op));
    while (handler.refcount > 1) _ = fakeOpRelease(@ptrCast(&handler));
}

const std = @import("std");

const abi = @import("zig_winrt").abi;
const IID_IInspectable = abi.IID_IInspectable;
const async_op = @import("zig_winrt").async_op;
const hstring = @import("zig_winrt").hstring;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

fn hr(bits: u32) abi.HRESULT {
    return abi.hrFromBits(bits);
}
fn guidEq(a: *const abi.Guid, b: *const abi.Guid) bool {
    return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
}

fn check(what: []const u8, h: abi.HRESULT) !void {
    abi.check(h) catch |e| {
        std.log.err("clipboard_data: {s} = 0x{X:0>8} ({s})", .{ what, abi.hrBits(h), @errorName(e) });
        return e;
    };
}

pub const IID_IUriRuntimeClassFactory = abi.Guid.initString("44a9796f-723e-4fdf-a218-033e75b0c084");
pub const IID_IRandomAccessStreamReferenceStatics = abi.Guid.initString("857309dc-3fbf-4e7d-986f-ef3b1a07a964");
pub const IID_IClipboardStatics2 = abi.Guid.initString("d2ac1b6a-d29f-554b-b303-f0452345fe02");
pub const IID_IClipboardStatics = abi.Guid.initString("c627e291-34e2-4963-8eed-93cbb0ea3d70");
pub const IID_IDataPackageView = abi.Guid.initString("7b840471-5900-4d85-a90b-10cb85fe3552");
pub const IID_IClipboardContentOptions = abi.Guid.initString("e888a98c-ad4b-5447-a056-ab3556276d2b");
pub const IID_IBitmapSource = abi.Guid.initString("8424269d-9b82-534f-8fea-af5b5ef96bf2");
pub const IID_IStorageFileStatics = abi.Guid.initString("5984c710-daf2-43c8-8bb4-a4d3eacfd03f");
pub const IID_IStorageItem = abi.Guid.initString("4207a996-ca2f-42f7-bde8-8b10457a7f30");

const IID_IUnknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");
const IID_IAgileObject = abi.Guid.initString("94ea2b94-e9cc-49e0-c0ff-ee64ca8f5b90");
const IID_IMarshal = abi.Guid.initString("00000003-0000-0000-c000-000000000046");
const IID_IRandomAccessStream = abi.Guid.initString("905a0fe1-bc53-11df-8c49-001e4fc686da");
const IID_INoMarshal = abi.Guid.initString("ecc8691b-c1db-4dc0-855e-65f6c551af49");

pub const sig_StorageFile = "rc(Windows.Storage.StorageFile;{fa3f6186-4214-428c-a64c-14c9ac7315ea})";
pub const sig_RandomAccessStreamReference = "rc(Windows.Storage.Streams.RandomAccessStreamReference;{33ee3134-1dd6-4e3a-8067-d1c162e8642b})";
pub const sig_RandomAccessStreamWithContentType = "{cc254827-4b3d-438f-9232-10c76bc7e038}";
pub const sig_StorageItemThumbnail = "rc(Windows.Storage.FileProperties.StorageItemThumbnail;{cc254827-4b3d-438f-9232-10c76bc7e038})";
pub const sig_IVectorView_StorageItem = "pinterface({bbe1fa4c-b0e3-4583-baef-1f1b2e483e56};{4207a996-ca2f-42f7-bde8-8b10457a7f30})";
pub const sig_IVectorView_PickFileResult = "pinterface({bbe1fa4c-b0e3-4583-baef-1f1b2e483e56};rc(Microsoft.Windows.Storage.Pickers.PickFileResult;{e6f2e3d6-7bb0-5d81-9e7d-6fd35a1f25ab}))";

comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&async_op.iidCompletedHandler(sig_StorageFile)), std.mem.asBytes(&abi.Guid.initString("e521c894-2c26-5946-9e61-2b5e188d01ed"))))
        @compileError("CompletedHandler<StorageFile> IID mismatch");
}

const E_BOUNDS: u32 = 0x8000000B;
const E_OUTOFMEMORY: u32 = 0x8007000E;

pub const IUriRuntimeClassFactory_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    CreateUri: *const fn (*anyopaque, ?abi.HSTRING, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

pub const IRandomAccessStreamReferenceStatics_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    CreateFromFile: *const fn (*anyopaque, ?*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateFromUri: *const fn (*anyopaque, ?*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateFromStream: *const fn (*anyopaque, ?*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

const AnyMethod = *const fn (*anyopaque, *anyopaque) callconv(.winapi) abi.HRESULT;

pub const IClipboardStatics2_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    GetHistoryItemsAsync: AnyMethod,
    ClearHistory: AnyMethod,
    DeleteItemFromHistory: AnyMethod,
    SetHistoryItemAsContent: AnyMethod,
    IsHistoryEnabled: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
    IsRoamingEnabled: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
    SetContentWithOptions: *const fn (*anyopaque, ?*anyopaque, ?*anyopaque, *u8) callconv(.winapi) abi.HRESULT,
};

const IClipboardStaticsProbe_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    GetContent: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

const IDataPackageViewProbe_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Properties: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_RequestedOperation: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
};

pub const IClipboardContentOptions_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_IsRoamable: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
    put_IsRoamable: *const fn (*anyopaque, bool) callconv(.winapi) abi.HRESULT,
    get_IsAllowedInHistory: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
    put_IsAllowedInHistory: *const fn (*anyopaque, bool) callconv(.winapi) abi.HRESULT,
    get_RoamingFormats: AnyMethod,
    get_HistoryFormats: AnyMethod,
};

pub const IBitmapSource_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_PixelWidth: *const fn (*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
    get_PixelHeight: *const fn (*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
    SetSource: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    SetSourceAsync: AnyMethod,
};

pub const IStorageFileStatics_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    GetFileFromPathAsync: *const fn (*anyopaque, ?abi.HSTRING, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

pub const IStorageItem_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    RenameAsync_1: AnyMethod,
    RenameAsync_2: AnyMethod,
    DeleteAsync_1: AnyMethod,
    DeleteAsync_2: AnyMethod,
    GetBasicPropertiesAsync: AnyMethod,
    get_Name: *const fn (*anyopaque, *?abi.HSTRING) callconv(.winapi) abi.HRESULT,
    get_Path: *const fn (*anyopaque, *?abi.HSTRING) callconv(.winapi) abi.HRESULT,
};

pub const IVectorViewStorageItem_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    GetAt: *const fn (*anyopaque, u32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_Size: *const fn (*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
    IndexOf: AnyMethod,
    GetMany: AnyMethod,
};

pub fn queryInterface(obj: *anyopaque, iid: *const abi.Guid, comptime V: type) !abi.ComPtr(V) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try check("QueryInterface", base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(V).init(out, abi.currentThreadId());
}

fn statics(
    allocator: std.mem.Allocator,
    class_id: []const u8,
    iid: *const abi.Guid,
    comptime V: type,
) !abi.ComPtr(V) {
    var cid = try hstring.HString.initUtf8(allocator, class_id);
    defer cid.deinit();
    var raw: ?*anyopaque = null;
    try check("RoGetActivationFactory", core.RoGetActivationFactory(cid.handle, iid, @ptrCast(&raw)));
    const p = raw orelse return error.NoFactory;
    return abi.ComPtr(V).init(p, abi.currentThreadId());
}

pub fn createUri(allocator: std.mem.Allocator, uri: []const u8) !*anyopaque {
    var f = try statics(allocator, "Windows.Foundation.Uri", &IID_IUriRuntimeClassFactory, IUriRuntimeClassFactory_Vtbl);
    defer f.deinit();
    var hs = try hstring.HString.initUtf8(allocator, uri);
    defer hs.deinit();
    var out: ?*anyopaque = null;
    try check("IUriRuntimeClassFactory.CreateUri", f.vtbl.CreateUri(f.ptr, hs.handle, &out));
    return out orelse error.NoUri;
}

pub fn streamReferenceFromUri(allocator: std.mem.Allocator, uri: []const u8) !*anyopaque {
    const u = try createUri(allocator, uri);
    defer comRelease(u);
    var f = try statics(
        allocator,
        "Windows.Storage.Streams.RandomAccessStreamReference",
        &IID_IRandomAccessStreamReferenceStatics,
        IRandomAccessStreamReferenceStatics_Vtbl,
    );
    defer f.deinit();
    var out: ?*anyopaque = null;
    try check("CreateFromUri", f.vtbl.CreateFromUri(f.ptr, u, &out));
    return out orelse error.NoStreamReference;
}

pub fn streamReferenceFromFile(allocator: std.mem.Allocator, file: *anyopaque) !*anyopaque {
    var f = try statics(
        allocator,
        "Windows.Storage.Streams.RandomAccessStreamReference",
        &IID_IRandomAccessStreamReferenceStatics,
        IRandomAccessStreamReferenceStatics_Vtbl,
    );
    defer f.deinit();
    var out: ?*anyopaque = null;
    try check("CreateFromFile", f.vtbl.CreateFromFile(f.ptr, file, &out));
    return out orelse error.NoStreamReference;
}

pub fn streamReferenceFromStream(allocator: std.mem.Allocator, stream: *anyopaque) !*anyopaque {
    var f = try statics(
        allocator,
        "Windows.Storage.Streams.RandomAccessStreamReference",
        &IID_IRandomAccessStreamReferenceStatics,
        IRandomAccessStreamReferenceStatics_Vtbl,
    );
    defer f.deinit();
    var out: ?*anyopaque = null;
    try check("CreateFromStream", f.vtbl.CreateFromStream(f.ptr, stream, &out));
    return out orelse error.NoStreamReference;
}

pub fn comRelease(p: *anyopaque) void {
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(p, abi.currentThreadId());
    base.deinit();
}

pub const IID_IPropertyValueStatics = abi.Guid.initString("629bdbc8-d932-4ff4-96b9-8d96c5c1e858");

pub const PropertyValueStatics_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    CreateEmpty: AnyMethod,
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

pub fn boxString(allocator: std.mem.Allocator, s: []const u8) !*anyopaque {
    var f = try statics(allocator, "Windows.Foundation.PropertyValue", &IID_IPropertyValueStatics, PropertyValueStatics_Vtbl);
    defer f.deinit();
    var hs = try hstring.HString.initUtf8(allocator, s);
    defer hs.deinit();
    var out: ?*anyopaque = null;
    try check("PropertyValue.CreateString", f.vtbl.CreateString(f.ptr, hs.handle, &out));
    return out orelse error.NoBoxedString;
}

pub const ContentOptions = struct {
    is_roamable: bool = false,
    is_allowed_in_history: bool = false,
};

pub fn createContentOptions(allocator: std.mem.Allocator, options: ContentOptions) !*anyopaque {
    var inst = try activationActivate(allocator, "Windows.ApplicationModel.DataTransfer.ClipboardContentOptions");
    errdefer inst.deinit();
    var o = try queryInterface(inst.ptr, &IID_IClipboardContentOptions, IClipboardContentOptions_Vtbl);
    defer o.deinit();
    try check("put_IsRoamable", o.vtbl.put_IsRoamable(o.ptr, options.is_roamable));
    try check("put_IsAllowedInHistory", o.vtbl.put_IsAllowedInHistory(o.ptr, options.is_allowed_in_history));
    const raw = inst.ptr;
    inst.ptr = undefined;
    return raw;
}

pub const HistoryOptions = struct {
    is_history_enabled: bool = false,
    is_roaming_enabled: bool = false,
};

pub fn queryHistoryOptions(allocator: std.mem.Allocator) !HistoryOptions {
    var clipboard_statics = try statics(
        allocator,
        "Windows.ApplicationModel.DataTransfer.Clipboard",
        &IID_IClipboardStatics2,
        IClipboardStatics2_Vtbl,
    );
    defer clipboard_statics.deinit();
    var result = HistoryOptions{};
    try check("IClipboardStatics2.IsHistoryEnabled", clipboard_statics.vtbl.IsHistoryEnabled(clipboard_statics.ptr, &result.is_history_enabled));
    try check("IClipboardStatics2.IsRoamingEnabled", clipboard_statics.vtbl.IsRoamingEnabled(clipboard_statics.ptr, &result.is_roaming_enabled));
    return result;
}

pub fn requestedOperation(allocator: std.mem.Allocator) !i32 {
    var clipboard_statics = try statics(
        allocator,
        "Windows.ApplicationModel.DataTransfer.Clipboard",
        &IID_IClipboardStatics,
        IClipboardStaticsProbe_Vtbl,
    );
    defer clipboard_statics.deinit();
    var view_raw: ?*anyopaque = null;
    try check("IClipboardStatics.GetContent", clipboard_statics.vtbl.GetContent(clipboard_statics.ptr, &view_raw));
    const raw = view_raw orelse return error.NoClipboardContent;
    var view = try queryInterface(raw, &IID_IDataPackageView, IDataPackageViewProbe_Vtbl);
    defer view.deinit();
    var operation: i32 = 0;
    try check("IDataPackageView.get_RequestedOperation", view.vtbl.get_RequestedOperation(view.ptr, &operation));
    return operation;
}

fn activationActivate(allocator: std.mem.Allocator, class_id: []const u8) !abi.ComPtr(abi.IInspectable_Vtbl) {
    var cid = try hstring.HString.initUtf8(allocator, class_id);
    defer cid.deinit();
    var raw: ?*anyopaque = null;
    try check("RoActivateInstance", core.RoActivateInstance(cid.handle, @ptrCast(&raw)));
    const p = raw orelse return error.NoInstance;
    return abi.ComPtr(abi.IInspectable_Vtbl).init(p, abi.currentThreadId());
}

pub fn setBitmapSource(bitmap: *anyopaque, stream: *anyopaque) !void {
    var src = try queryInterface(bitmap, &IID_IBitmapSource, IBitmapSource_Vtbl);
    defer src.deinit();
    var ras = try queryInterface(stream, &IID_IRandomAccessStream, abi.IInspectable_Vtbl);
    defer ras.deinit();
    try check("IBitmapSource.SetSource", src.vtbl.SetSource(src.ptr, ras.ptr));
}

pub fn storageFileFromPathAsync(allocator: std.mem.Allocator, path: []const u8) !*anyopaque {
    var f = try statics(allocator, "Windows.Storage.StorageFile", &IID_IStorageFileStatics, IStorageFileStatics_Vtbl);
    defer f.deinit();
    var hs = try hstring.HString.initUtf8(allocator, path);
    defer hs.deinit();
    var out: ?*anyopaque = null;
    try check("StorageFile.GetFileFromPathAsync", f.vtbl.GetFileFromPathAsync(f.ptr, hs.handle, &out));
    return out orelse error.NoAsyncOperation;
}

pub fn storageItemPath(allocator: std.mem.Allocator, item: *anyopaque) ![]const u8 {
    var si = try queryInterface(item, &IID_IStorageItem, IStorageItem_Vtbl);
    defer si.deinit();
    var hs: ?abi.HSTRING = null;
    try check("IStorageItem.get_Path", si.vtbl.get_Path(si.ptr, &hs));
    const handle = hs orelse return error.NoPath;
    var owned = hstring.HString{ .handle = handle };
    defer owned.deinit();
    return owned.toUtf8(allocator);
}

pub const AsyncOpVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    put_Completed: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_Completed: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    GetResults: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

const IID_IAsyncInfo = abi.Guid.initString("00000036-0000-0000-c000-000000000046");
const IAsyncInfo_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Id: *const fn (*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
    get_Status: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
    get_ErrorCode: *const fn (*anyopaque, *abi.HRESULT) callconv(.winapi) abi.HRESULT,
    Cancel: *const fn (*anyopaque) callconv(.winapi) abi.HRESULT,
    Close: *const fn (*anyopaque) callconv(.winapi) abi.HRESULT,
};

const HandlerVtbl = extern struct {
    base: abi.IUnknown_Vtbl,
    Invoke: *const fn (*anyopaque, ?*anyopaque, i32) callconv(.winapi) abi.HRESULT,
};

const Pending = struct {
    ctx: *HandlerCtx,
    status: async_op.AsyncStatus,
};

const HandlerCtx = struct {
    vtable_ptr: *const HandlerVtbl = &handler_vtbl,
    delegate_iid: abi.Guid,
    allocator: std.mem.Allocator,
    operation: *anyopaque,
    refcount: u32 = 1,
    enqueue_ctx: *anyopaque,
    enqueue_fn: *const fn (*anyopaque, *anyopaque, *const fn (*anyopaque) callconv(.c) void) bool,
    on_sta: *const fn (result: *anyopaque, status: async_op.AsyncStatus, user: *anyopaque) void,
    user: *anyopaque,
    ftm: ?*anyopaque = null,

    fn addRefRaw(self: *HandlerCtx) u32 {
        self.refcount += 1;
        return self.refcount;
    }
    fn releaseRaw(self: *HandlerCtx) u32 {
        self.refcount -= 1;
        const n = self.refcount;
        if (n == 0) {
            const a = self.allocator;
            a.destroy(self);
        }
        return n;
    }
    fn enableAgile(self: *HandlerCtx) void {
        if (self.ftm != null) return;
        var f: ?*anyopaque = null;
        _ = w.ole32.CoCreateFreeThreadedMarshaler(@ptrCast(self), @ptrCast(&f));
        self.ftm = f;
    }
};

fn handlerQI(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
    const s: *HandlerCtx = @ptrCast(@alignCast(self));
    if (guidEq(riid, &IID_IMarshal)) {
        if (s.ftm) |ftm| {
            const unk: *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(
                @as(*const *const abi.IUnknown_Vtbl, @ptrCast(@alignCast(ftm))).*,
            ));
            return unk.QueryInterface(ftm, riid, out);
        }
    } else if (guidEq(riid, &s.delegate_iid) or
        guidEq(riid, &IID_IUnknown) or
        guidEq(riid, IID_IInspectable) or
        guidEq(riid, &IID_IAgileObject))
    {
        _ = s.addRefRaw();
        out.* = self;
        return hr(abi.S_OK);
    }
    @as(*?*anyopaque, @ptrCast(out)).* = null;
    return hr(abi.E_NOINTERFACE);
}

fn handlerAddRef(self: *anyopaque) callconv(.winapi) u32 {
    const s: *HandlerCtx = @ptrCast(@alignCast(self));
    return s.addRefRaw();
}
fn handlerRelease(self: *anyopaque) callconv(.winapi) u32 {
    const s: *HandlerCtx = @ptrCast(@alignCast(self));
    return s.releaseRaw();
}

fn handlerInvoke(self: *anyopaque, _: ?*anyopaque, status: i32) callconv(.winapi) abi.HRESULT {
    const s: *HandlerCtx = @ptrCast(@alignCast(self));
    const pending = s.allocator.create(Pending) catch return hr(E_OUTOFMEMORY);
    pending.* = .{ .ctx = s, .status = @fromBackingInt(@intCast(status)) };
    _ = s.addRefRaw();
    if (!s.enqueue_fn(s.enqueue_ctx, pending, staThunk)) {
        s.allocator.destroy(pending);
        _ = s.releaseRaw();
    }
    return hr(abi.S_OK);
}

fn staThunk(raw: *anyopaque) callconv(.c) void {
    const pending: *Pending = @ptrCast(@alignCast(raw));
    const s = pending.ctx;
    const status = pending.status;
    s.allocator.destroy(pending);

    var result: ?*anyopaque = null;
    if (status == .completed) {
        const op = abi.ComPtr(AsyncOpVtbl).init(s.operation, abi.currentThreadId());
        const results_hr = op.vtbl.GetResults(op.ptr, &result);
        if (abi.hrBits(results_hr) != 0) {
            std.log.err("clipboard_data: GetResults failed: 0x{X:0>8}", .{abi.hrBits(results_hr)});
            result = null;
        }
    } else {
        var info_status: i32 = -1;
        var code = abi.hrFromBits(0);
        if (queryInterface(s.operation, &IID_IAsyncInfo, IAsyncInfo_Vtbl)) |captured| {
            var info = captured;
            defer info.deinit();
            const status_hr = info.vtbl.get_Status(info.ptr, &info_status);
            const code_hr = info.vtbl.get_ErrorCode(info.ptr, &code);
            std.log.err("clipboard_data: async status={d} IAsyncInfo.status={d} getStatus=0x{X:0>8} ErrorCode=0x{X:0>8} getCode=0x{X:0>8} handlerIID.data1=0x{X:0>8}", .{
                @backingInt(status), info_status, abi.hrBits(status_hr), abi.hrBits(code), abi.hrBits(code_hr), s.delegate_iid.Ints.a,
            });
        } else |e| {
            std.log.err("clipboard_data: async status={d} IAsyncInfo QI failed: {s} handlerIID.data1=0x{X:0>8}", .{
                @backingInt(status), @errorName(e), s.delegate_iid.Ints.a,
            });
        }
    }
    s.on_sta(@ptrCast(&result), status, s.user);

    var op = abi.ComPtr(AsyncOpVtbl).init(s.operation, abi.currentThreadId());
    op.deinit();
    _ = s.releaseRaw();
}

const handler_vtbl = HandlerVtbl{
    .base = .{
        .QueryInterface = handlerQI,
        .AddRef = handlerAddRef,
        .Release = handlerRelease,
    },
    .Invoke = handlerInvoke,
};

pub fn waitAsync(
    comptime t_sig: []const u8,
    allocator: std.mem.Allocator,
    op_raw: *anyopaque,
    delivery: async_op.Delivery,
    on_sta: *const fn (result: *anyopaque, status: async_op.AsyncStatus, user: *anyopaque) void,
    user: *anyopaque,
) !void {
    const ctx = try allocator.create(HandlerCtx);
    ctx.* = .{
        .delegate_iid = async_op.iidCompletedHandler(t_sig),
        .allocator = allocator,
        .operation = op_raw,
        .enqueue_ctx = delivery.enqueue_ctx,
        .enqueue_fn = delivery.enqueue_fn,
        .on_sta = on_sta,
        .user = user,
    };
    ctx.enableAgile();
    const op = abi.ComPtr(AsyncOpVtbl).init(op_raw, abi.currentThreadId());
    try check("put_Completed", op.vtbl.put_Completed(op.ptr, @ptrCast(ctx)));
    _ = ctx.releaseRaw();
}

pub fn asyncResult(result_ptr: *anyopaque) ?*anyopaque {
    const p: *?*anyopaque = @ptrCast(@alignCast(result_ptr));
    return p.*;
}

const IterableVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    First: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};
const IteratorVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Current: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_HasCurrent: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
    MoveNext: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
    GetMany: *const fn (*anyopaque, u32, [*]?*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
};

const Iterator = struct {
    allocator: std.mem.Allocator,
    vtbl_ptr: *const IteratorVtbl = &iterator_vtbl,
    owner: *StorageItemIterable,
    pos: u32 = 0,
    refcount: u32 = 1,

    fn addRefRaw(self: *Iterator) u32 {
        self.refcount += 1;
        return self.refcount;
    }
    fn releaseRaw(self: *Iterator) u32 {
        self.refcount -= 1;
        const n = self.refcount;
        if (n == 0) {
            const a = self.allocator;
            const owner = self.owner;
            a.destroy(self);
            _ = owner.releaseRaw();
        }
        return n;
    }
};

pub const StorageItemIterable = struct {
    allocator: std.mem.Allocator,
    vtbl_ptr: *const IterableVtbl = &iterable_vtbl,
    items: []*anyopaque,
    refcount: u32 = 1,

    pub fn create(allocator: std.mem.Allocator, items: []*anyopaque) !*StorageItemIterable {
        const p = try allocator.create(StorageItemIterable);
        p.* = .{ .allocator = allocator, .items = items };
        return p;
    }
    fn addRefRaw(self: *StorageItemIterable) u32 {
        self.refcount += 1;
        return self.refcount;
    }
    fn releaseRaw(self: *StorageItemIterable) u32 {
        self.refcount -= 1;
        const n = self.refcount;
        if (n == 0) self.allocator.destroy(self);
        return n;
    }
    pub fn release(self: *StorageItemIterable) void {
        _ = self.releaseRaw();
    }
    pub fn asOpaque(self: *StorageItemIterable) *anyopaque {
        return @ptrCast(&self.vtbl_ptr);
    }
};

fn iterableOwner(p: *anyopaque) *StorageItemIterable {
    return @ptrFromInt(@intFromPtr(p) - @offsetOf(StorageItemIterable, "vtbl_ptr"));
}
fn iterableQI(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
    _ = riid;
    _ = iterableOwner(self).addRefRaw();
    out.* = self;
    return hr(abi.S_OK);
}
fn iterableAddRef(self: *anyopaque) callconv(.winapi) u32 {
    return iterableOwner(self).addRefRaw();
}
fn iterableRelease(self: *anyopaque) callconv(.winapi) u32 {
    return iterableOwner(self).releaseRaw();
}
fn iterableGetIids(_: *anyopaque, count: ?*u32, _: [*]?*abi.Guid) callconv(.winapi) abi.HRESULT {
    if (count) |c| c.* = 0;
    return hr(abi.S_OK);
}
fn iterableGetClassName(_: *anyopaque, out: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
    out.* = null;
    return hr(abi.S_OK);
}
fn iterableGetTrustLevel(_: *anyopaque, out: *?abi.TrustLevel) callconv(.winapi) abi.HRESULT {
    out.* = @fromBackingInt(@intCast(0));
    return hr(abi.S_OK);
}
fn iterableFirst(self: *anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
    const s = iterableOwner(self);
    const it = s.allocator.create(Iterator) catch return hr(E_OUTOFMEMORY);
    it.* = .{ .allocator = s.allocator, .owner = s };
    _ = s.addRefRaw();
    out.* = @ptrCast(&it.vtbl_ptr);
    return hr(abi.S_OK);
}

const iterable_vtbl = IterableVtbl{
    .base = .{
        .base = .{
            .QueryInterface = iterableQI,
            .AddRef = iterableAddRef,
            .Release = iterableRelease,
        },
        .GetIids = iterableGetIids,
        .GetRuntimeClassName = iterableGetClassName,
        .GetTrustLevel = iterableGetTrustLevel,
    },
    .First = iterableFirst,
};

fn iteratorRecover(self: *anyopaque) *Iterator {
    return @ptrFromInt(@intFromPtr(self) - @offsetOf(Iterator, "vtbl_ptr"));
}
fn iteratorQI(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
    _ = riid;
    _ = iteratorRecover(self).addRefRaw();
    out.* = self;
    return hr(abi.S_OK);
}
fn iteratorAddRef(self: *anyopaque) callconv(.winapi) u32 {
    return iteratorRecover(self).addRefRaw();
}
fn iteratorRelease(self: *anyopaque) callconv(.winapi) u32 {
    return iteratorRecover(self).releaseRaw();
}
fn iteratorGetIids(_: *anyopaque, count: ?*u32, _: [*]?*abi.Guid) callconv(.winapi) abi.HRESULT {
    if (count) |c| c.* = 0;
    return hr(abi.S_OK);
}
fn iteratorGetClassName(_: *anyopaque, out: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
    out.* = null;
    return hr(abi.S_OK);
}
fn iteratorGetTrustLevel(_: *anyopaque, out: *?abi.TrustLevel) callconv(.winapi) abi.HRESULT {
    out.* = @fromBackingInt(@intCast(0));
    return hr(abi.S_OK);
}
fn iteratorCurrent(self: *anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
    const it = iteratorRecover(self);
    if (it.pos >= it.owner.items.len) return hr(E_BOUNDS);
    out.* = it.owner.items[it.pos];
    comAddRef(out.*.?);
    return hr(abi.S_OK);
}
fn iteratorHasCurrent(self: *anyopaque, out: *bool) callconv(.winapi) abi.HRESULT {
    const it = iteratorRecover(self);
    out.* = it.pos < it.owner.items.len;
    return hr(abi.S_OK);
}
fn iteratorMoveNext(self: *anyopaque, out: *bool) callconv(.winapi) abi.HRESULT {
    const it = iteratorRecover(self);
    if (it.pos < it.owner.items.len) it.pos += 1;
    out.* = it.pos < it.owner.items.len;
    return hr(abi.S_OK);
}
fn iteratorGetMany(self: *anyopaque, capacity: u32, values: [*]?*anyopaque, written: *u32) callconv(.winapi) abi.HRESULT {
    const it = iteratorRecover(self);
    var n: u32 = 0;
    while (n < capacity and it.pos < it.owner.items.len) : (n += 1) {
        values[n] = it.owner.items[it.pos];
        comAddRef(it.owner.items[it.pos]);
        it.pos += 1;
    }
    written.* = n;
    return hr(abi.S_OK);
}

const iterator_vtbl = IteratorVtbl{
    .base = .{
        .base = .{
            .QueryInterface = iteratorQI,
            .AddRef = iteratorAddRef,
            .Release = iteratorRelease,
        },
        .GetIids = iteratorGetIids,
        .GetRuntimeClassName = iteratorGetClassName,
        .GetTrustLevel = iteratorGetTrustLevel,
    },
    .get_Current = iteratorCurrent,
    .get_HasCurrent = iteratorHasCurrent,
    .MoveNext = iteratorMoveNext,
    .GetMany = iteratorGetMany,
};

fn comAddRef(p: *anyopaque) void {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(p, abi.currentThreadId());
    _ = base.vtbl.base.AddRef(base.ptr);
}

test "completion delegate is a bare IUnknown vtable with Invoke at slot 3" {
    try std.testing.expectEqual(@as(usize, 4 * @sizeOf(usize)), @sizeOf(HandlerVtbl));
    try std.testing.expectEqual(@as(usize, 3 * @sizeOf(usize)), @offsetOf(HandlerVtbl, "Invoke"));
}

test "completion handler vtable pointer sits at offset 0" {
    try std.testing.expectEqual(@as(usize, 0), @offsetOf(HandlerCtx, "vtable_ptr"));
}

fn fakeHandler(delegate_iid: abi.Guid) HandlerCtx {
    return .{
        .delegate_iid = delegate_iid,
        .allocator = std.testing.allocator,
        .operation = @ptrFromInt(0x1),
        .enqueue_ctx = @ptrFromInt(0x1),
        .enqueue_fn = undefined,
        .on_sta = undefined,
        .user = @ptrFromInt(0x1),
    };
}

test "handlerQI rejects INoMarshal with E_NOINTERFACE and null out" {
    var ctx = fakeHandler(async_op.iidCompletedHandler(sig_StorageFile));
    var out: ?*anyopaque = @ptrFromInt(0x1);
    const h = handlerQI(@ptrCast(&ctx), &IID_INoMarshal, @ptrCast(&out));
    try std.testing.expectEqual(abi.E_NOINTERFACE, abi.hrBits(h));
    try std.testing.expect(out == null);
    try std.testing.expectEqual(@as(u32, 1), ctx.refcount);
}

test "handlerQI accepts only the delegate IID and the IUnknown family" {
    var ctx = fakeHandler(async_op.iidCompletedHandler(sig_StorageFile));
    const accepted = [_]abi.Guid{
        ctx.delegate_iid,
        IID_IUnknown,
        IID_IInspectable.*,
        IID_IAgileObject,
    };
    for (accepted) |iid| {
        var out: ?*anyopaque = null;
        const h = handlerQI(@ptrCast(&ctx), &iid, @ptrCast(&out));
        try std.testing.expectEqual(abi.S_OK, abi.hrBits(h));
        try std.testing.expectEqual(@as(*anyopaque, @ptrCast(&ctx)), out.?);
    }
    try std.testing.expectEqual(@as(u32, 1 + accepted.len), ctx.refcount);

    var out: ?*anyopaque = @ptrFromInt(0x1);
    const wrong = async_op.iidCompletedHandler(sig_RandomAccessStreamReference);
    const h = handlerQI(@ptrCast(&ctx), &wrong, @ptrCast(&out));
    try std.testing.expectEqual(abi.E_NOINTERFACE, abi.hrBits(h));
    try std.testing.expect(out == null);
}

test "custom IIterable/IIterator vtables keep IInspectable base + methods" {
    try std.testing.expectEqual(@as(usize, 7 * @sizeOf(usize)), @sizeOf(IterableVtbl));
    try std.testing.expectEqual(@as(usize, 10 * @sizeOf(usize)), @sizeOf(IteratorVtbl));
}

test "IClipboardStatics2 history getters are typed bool slots 10/11" {
    try std.testing.expectEqual(@as(usize, 13 * @sizeOf(usize)), @sizeOf(IClipboardStatics2_Vtbl));
    try std.testing.expectEqual(@as(usize, 10 * @sizeOf(usize)), @offsetOf(IClipboardStatics2_Vtbl, "IsHistoryEnabled"));
    try std.testing.expectEqual(@as(usize, 11 * @sizeOf(usize)), @offsetOf(IClipboardStatics2_Vtbl, "IsRoamingEnabled"));
    try std.testing.expectEqual(@as(usize, 12 * @sizeOf(usize)), @offsetOf(IClipboardStatics2_Vtbl, "SetContentWithOptions"));
    try std.testing.expect(@FieldType(IClipboardStatics2_Vtbl, "SetContentWithOptions") ==
        *const fn (*anyopaque, ?*anyopaque, ?*anyopaque, *u8) callconv(.winapi) abi.HRESULT);
}

test "RequestedOperation read-back vtables put get_RequestedOperation at slot 7" {
    try std.testing.expectEqual(@as(usize, 8 * @sizeOf(usize)), @sizeOf(IDataPackageViewProbe_Vtbl));
    try std.testing.expectEqual(@as(usize, 7 * @sizeOf(usize)), @offsetOf(IDataPackageViewProbe_Vtbl, "get_RequestedOperation"));
    try std.testing.expectEqual(@as(usize, 7 * @sizeOf(usize)), @sizeOf(IClipboardStaticsProbe_Vtbl));
}

test "PropertyValue.CreateString stays at vtable slot 18" {
    try std.testing.expectEqual(@as(usize, 18 * @sizeOf(usize)), @offsetOf(PropertyValueStatics_Vtbl, "CreateString"));
}

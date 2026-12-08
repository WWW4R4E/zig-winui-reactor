const std = @import("std");

const abi = @import("zig_winrt").abi;
const activation = @import("zig_winrt").activation;
const async_op = @import("zig_winrt").async_op;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const log = @import("zig_winrt").log;
const piid = @import("zig_winrt").piid;
const w = @import("win32");

const data = @import("clipboard_data.zig");

fn step(what: []const u8, hr: abi.HRESULT) !void {
    abi.check(hr) catch |e| {
        log.err("storage_pickers: {s} = 0x{X:0>8} ({s})\n", .{ what, abi.hrBits(hr), @errorName(e) });
        return e;
    };
    log.trace("storage_pickers: {s} ok\n", .{what});
}

fn queryInterface(
    obj: *anyopaque,
    iid: *const abi.Guid,
    comptime Vtbl: type,
) !abi.ComPtr(Vtbl) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try step("QueryInterface", base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(Vtbl).init(out, abi.currentThreadId());
}

const IID_IVector_String = abi.Guid.initString("98b9acc1-4b56-532e-ac73-03d5291cca90");

const IVectorStringVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    GetAt: *const fn (*anyopaque, u32, *?abi.HSTRING) callconv(.winapi) abi.HRESULT,
    get_Size: *const fn (*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
    GetView: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    IndexOf: *const fn (*anyopaque, ?abi.HSTRING, *u32, *bool) callconv(.winapi) abi.HRESULT,
    SetAt: *const fn (*anyopaque, u32, ?abi.HSTRING) callconv(.winapi) abi.HRESULT,
    InsertAt: *const fn (*anyopaque, u32, ?abi.HSTRING) callconv(.winapi) abi.HRESULT,
    RemoveAt: *const fn (*anyopaque, u32) callconv(.winapi) abi.HRESULT,
    Append: *const fn (*anyopaque, ?abi.HSTRING) callconv(.winapi) abi.HRESULT,
    RemoveAtEnd: *const fn (*anyopaque) callconv(.winapi) abi.HRESULT,
    Clear: *const fn (*anyopaque) callconv(.winapi) abi.HRESULT,
};

fn appendFilters(
    allocator: std.mem.Allocator,
    filter_raw: ?*anyopaque,
    exts: []const []const u8,
) !void {
    const raw = filter_raw orelse return error.NoFileTypeFilter;
    var vec = try queryInterface(raw, &IID_IVector_String, IVectorStringVtbl);
    defer vec.deinit();
    for (exts) |ext| {
        var hs = try hstring.HString.initUtf8(allocator, ext);
        defer hs.deinit();
        try step("IVector<String>.Append", vec.vtbl.Append(vec.ptr, hs.handle));
    }
}

pub const PickUser = struct {
    on_path: *const fn (path: ?[]const u8, user: *anyopaque) void,
    on_paths: ?*const fn (paths: ?[]const []const u8, user: *anyopaque) void = null,
    user: *anyopaque,
};

const PickContext = struct { user: PickUser };
const PickMultiContext = struct {
    allocator: std.mem.Allocator,
    user: PickUser,
};

fn fileOnSta(result: *anyopaque, status: async_op.AsyncStatus, user: *anyopaque) void {
    const ctx: *PickContext = @ptrCast(@alignCast(user));
    if (status != .completed) {
        ctx.user.on_path(null, ctx.user.user);
        return;
    }
    const raw_ptr: *?*anyopaque = @ptrCast(@alignCast(result));
    if (raw_ptr.*) |raw| {
        const path = pathFromResult(raw, gen.IPickFileResult_Vtbl, gen.IID_IPickFileResult) catch {
            ctx.user.on_path(null, ctx.user.user);
            return;
        };
        ctx.user.on_path(path, ctx.user.user);
    } else {
        ctx.user.on_path(null, ctx.user.user);
    }
}

fn folderOnSta(result: *anyopaque, status: async_op.AsyncStatus, user: *anyopaque) void {
    const ctx: *PickContext = @ptrCast(@alignCast(user));
    if (status != .completed) {
        ctx.user.on_path(null, ctx.user.user);
        return;
    }
    const raw_ptr: *?*anyopaque = @ptrCast(@alignCast(result));
    if (raw_ptr.*) |raw| {
        const path = pathFromResult(raw, gen.IPickFolderResult_Vtbl, gen.IID_IPickFolderResult) catch {
            ctx.user.on_path(null, ctx.user.user);
            return;
        };
        ctx.user.on_path(path, ctx.user.user);
    } else {
        ctx.user.on_path(null, ctx.user.user);
    }
}

fn pathFromResult(raw: *anyopaque, comptime Vtbl: type, comptime iid: abi.Guid) ![]const u8 {
    var result = try queryInterface(raw, &iid, Vtbl);
    defer result.deinit();
    var hs: ?abi.HSTRING = null;
    try step("IPick*Result.get_Path", result.vtbl.get_Path(result.ptr, &hs));
    if (hs) |h| {
        var owned = hstring.HString{ .handle = h };
        defer owned.deinit();
        return owned.toUtf8(std.heap.page_allocator);
    }
    return error.NoPath;
}

pub const FileTypeChoice = struct {
    name: []const u8,
    extensions: []const []const u8,
};

pub const OpenOptions = struct {
    suggested_start_location: i32 = gen.PickerLocationId.DocumentsLibrary,
    view_mode: i32 = gen.PickerViewMode.List,
    commit_button_text: ?[]const u8 = null,
    title: ?[]const u8 = null,
    file_type_filter: []const []const u8 = &.{},
    file_type_choices: []const FileTypeChoice = &.{},
};

pub fn pickOpenFile(
    allocator: std.mem.Allocator,
    window_id: gen.WindowId,
    options: OpenOptions,
    dispatch: async_op.Delivery,
    user: PickUser,
) !void {
    var factory = try activation.activationFactory(
        allocator,
        gen.class_id_FileOpenPicker,
        &gen.IID_IFileOpenPickerFactory,
        gen.IFileOpenPickerFactory_Vtbl,
    );
    defer factory.deinit();

    var raw: ?*anyopaque = null;
    try step("IFileOpenPickerFactory.CreateInstance", factory.vtbl.CreateInstance(factory.ptr, window_id, &raw));
    const picker_raw = raw orelse return error.NoPicker;
    var picker = try queryInterface(picker_raw, &gen.IID_IFileOpenPicker, gen.IFileOpenPicker_Vtbl);
    defer picker.deinit();

    try step("put_ViewMode", picker.vtbl.put_ViewMode(picker.ptr, options.view_mode));
    try step("put_SuggestedStartLocation", picker.vtbl.put_SuggestedStartLocation(picker.ptr, options.suggested_start_location));
    try putText(picker.vtbl.put_CommitButtonText, picker.ptr, options.commit_button_text, allocator);

    var filter_raw: ?*anyopaque = null;
    try step("get_FileTypeFilter", picker.vtbl.get_FileTypeFilter(picker.ptr, &filter_raw));
    if (filter_raw) |fr| try appendFilters(allocator, fr, options.file_type_filter);

    if (options.title != null) {
        var picker2 = try queryInterface(picker_raw, &gen.IID_IFileOpenPicker2, gen.IFileOpenPicker2_Vtbl);
        defer picker2.deinit();
        try putText(picker2.vtbl.put_Title, picker2.ptr, options.title, allocator);
    }

    const ctx = try allocator.create(PickContext);
    ctx.* = .{ .user = user };
    var op_raw: ?*anyopaque = null;
    try step("PickSingleFileAsync", picker.vtbl.PickSingleFileAsync(picker.ptr, &op_raw));
    const op = op_raw orelse return error.NoAsyncOperation;
    const FileWaiter = async_op.Waiter(?*anyopaque, async_op.sig_PickFileResult);
    _ = try FileWaiter.start(allocator, op, .{
        .enqueue_ctx = dispatch.enqueue_ctx,
        .enqueue_fn = dispatch.enqueue_fn,
        .on_sta = fileOnSta,
        .user = @ptrCast(ctx),
    });
}

const IVectorViewPickFileResultVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    GetAt: *const fn (*anyopaque, u32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_Size: *const fn (*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
};

fn filesOnSta(result: *anyopaque, status: async_op.AsyncStatus, user: *anyopaque) void {
    const ctx: *PickMultiContext = @ptrCast(@alignCast(user));
    const on_paths = ctx.user.on_paths orelse return;
    if (status != .completed) {
        on_paths(null, ctx.user.user);
        return;
    }
    const raw = data.asyncResult(result) orelse {
        on_paths(null, ctx.user.user);
        return;
    };
    var view = abi.ComPtr(IVectorViewPickFileResultVtbl).init(raw, abi.currentThreadId());
    defer view.deinit();
    var count: u32 = 0;
    abi.check(view.vtbl.get_Size(view.ptr, &count)) catch {
        on_paths(null, ctx.user.user);
        return;
    };
    const paths = ctx.allocator.alloc([]const u8, count) catch {
        on_paths(null, ctx.user.user);
        return;
    };
    var n: usize = 0;
    while (n < count) : (n += 1) {
        var item: ?*anyopaque = null;
        abi.check(view.vtbl.GetAt(view.ptr, @intCast(n), &item)) catch break;
        const iraw = item orelse break;
        paths[n] = pathFromResult(iraw, gen.IPickFileResult_Vtbl, gen.IID_IPickFileResult) catch break;
        data.comRelease(iraw);
    }
    if (n != count) {
        for (paths[0..n]) |p| ctx.allocator.free(p);
        ctx.allocator.free(paths);
        on_paths(null, ctx.user.user);
        return;
    }
    on_paths(paths, ctx.user.user);
}

pub fn pickOpenFiles(
    allocator: std.mem.Allocator,
    window_id: gen.WindowId,
    options: OpenOptions,
    dispatch: async_op.Delivery,
    user: PickUser,
) !void {
    if (user.on_paths == null) return error.NoPathsCallback;
    var factory = try activation.activationFactory(
        allocator,
        gen.class_id_FileOpenPicker,
        &gen.IID_IFileOpenPickerFactory,
        gen.IFileOpenPickerFactory_Vtbl,
    );
    defer factory.deinit();

    var raw: ?*anyopaque = null;
    try step("IFileOpenPickerFactory.CreateInstance", factory.vtbl.CreateInstance(factory.ptr, window_id, &raw));
    const picker_raw = raw orelse return error.NoPicker;
    var picker = try queryInterface(picker_raw, &gen.IID_IFileOpenPicker, gen.IFileOpenPicker_Vtbl);
    defer picker.deinit();

    try step("put_ViewMode", picker.vtbl.put_ViewMode(picker.ptr, options.view_mode));
    try step("put_SuggestedStartLocation", picker.vtbl.put_SuggestedStartLocation(picker.ptr, options.suggested_start_location));
    try putText(picker.vtbl.put_CommitButtonText, picker.ptr, options.commit_button_text, allocator);

    var filter_raw: ?*anyopaque = null;
    try step("get_FileTypeFilter", picker.vtbl.get_FileTypeFilter(picker.ptr, &filter_raw));
    if (filter_raw) |fr| try appendFilters(allocator, fr, options.file_type_filter);

    if (options.title != null or options.file_type_choices.len != 0) {
        var picker2 = try queryInterface(picker_raw, &gen.IID_IFileOpenPicker2, gen.IFileOpenPicker2_Vtbl);
        defer picker2.deinit();
        try putText(picker2.vtbl.put_Title, picker2.ptr, options.title, allocator);
        if (options.file_type_choices.len != 0) {
            var choices_raw: ?*anyopaque = null;
            try step("IFileOpenPicker2.get_FileTypeChoices", picker2.vtbl.get_FileTypeChoices(picker2.ptr, &choices_raw));
            if (choices_raw) |cr| try insertFileTypeChoices(allocator, cr, options.file_type_choices);
        }
    }

    const ctx = try allocator.create(PickMultiContext);
    ctx.* = .{ .allocator = allocator, .user = user };
    var op_raw: ?*anyopaque = null;
    try step("PickMultipleFilesAsync", picker.vtbl.PickMultipleFilesAsync(picker.ptr, &op_raw));
    const op = op_raw orelse return error.NoAsyncOperation;
    try data.waitAsync(data.sig_IVectorView_PickFileResult, allocator, op, dispatch, filesOnSta, ctx);
}

pub fn pickFolder(
    allocator: std.mem.Allocator,
    window_id: gen.WindowId,
    options: OpenOptions,
    dispatch: async_op.Delivery,
    user: PickUser,
) !void {
    var factory = try activation.activationFactory(
        allocator,
        gen.class_id_FolderPicker,
        &gen.IID_IFolderPickerFactory,
        gen.IFolderPickerFactory_Vtbl,
    );
    defer factory.deinit();
    var raw: ?*anyopaque = null;
    try step("IFolderPickerFactory.CreateInstance", factory.vtbl.CreateInstance(factory.ptr, window_id, &raw));
    const picker_raw = raw orelse return error.NoPicker;
    var picker = try queryInterface(picker_raw, &gen.IID_IFolderPicker, gen.IFolderPicker_Vtbl);
    defer picker.deinit();
    try step("put_ViewMode", picker.vtbl.put_ViewMode(picker.ptr, options.view_mode));
    try step("put_SuggestedStartLocation", picker.vtbl.put_SuggestedStartLocation(picker.ptr, options.suggested_start_location));
    try putText(picker.vtbl.put_CommitButtonText, picker.ptr, options.commit_button_text, allocator);

    const ctx = try allocator.create(PickContext);
    ctx.* = .{ .user = user };
    var op_raw: ?*anyopaque = null;
    try step("PickSingleFolderAsync", picker.vtbl.PickSingleFolderAsync(picker.ptr, &op_raw));
    const op = op_raw orelse return error.NoAsyncOperation;
    const FolderWaiter = async_op.Waiter(?*anyopaque, async_op.sig_PickFolderResult);
    _ = try FolderWaiter.start(allocator, op, .{
        .enqueue_ctx = dispatch.enqueue_ctx,
        .enqueue_fn = dispatch.enqueue_fn,
        .on_sta = folderOnSta,
        .user = @ptrCast(ctx),
    });
}

pub const SaveOptions = struct {
    suggested_file_name: ?[]const u8 = null,
    default_extension: ?[]const u8 = null,
    commit_button_text: ?[]const u8 = null,
    title: ?[]const u8 = null,
    suggested_start_location: i32 = gen.PickerLocationId.DocumentsLibrary,
    suggested_folder: ?[]const u8 = null,
    file_type_choices: []const FileTypeChoice = &.{},
};

pub fn pickSaveFile(
    allocator: std.mem.Allocator,
    window_id: gen.WindowId,
    options: SaveOptions,
    dispatch: async_op.Delivery,
    user: PickUser,
) !void {
    var factory = try activation.activationFactory(
        allocator,
        gen.class_id_FileSavePicker,
        &gen.IID_IFileSavePickerFactory,
        gen.IFileSavePickerFactory_Vtbl,
    );
    defer factory.deinit();
    var raw: ?*anyopaque = null;
    try step("IFileSavePickerFactory.CreateInstance", factory.vtbl.CreateInstance(factory.ptr, window_id, &raw));
    const picker_raw = raw orelse return error.NoPicker;
    var picker = try queryInterface(picker_raw, &gen.IID_IFileSavePicker, gen.IFileSavePicker_Vtbl);
    defer picker.deinit();

    try step("put_SuggestedStartLocation", picker.vtbl.put_SuggestedStartLocation(picker.ptr, options.suggested_start_location));
    try putText(picker.vtbl.put_SuggestedFileName, picker.ptr, options.suggested_file_name, allocator);
    try putText(picker.vtbl.put_DefaultFileExtension, picker.ptr, options.default_extension, allocator);
    try putText(picker.vtbl.put_CommitButtonText, picker.ptr, options.commit_button_text, allocator);
    try putText(picker.vtbl.put_SuggestedFolder, picker.ptr, options.suggested_folder, allocator);

    if (options.file_type_choices.len != 0) {
        var choices_raw: ?*anyopaque = null;
        try step("IFileSavePicker.get_FileTypeChoices", picker.vtbl.get_FileTypeChoices(picker.ptr, &choices_raw));
        if (choices_raw) |cr| try insertFileTypeChoices(allocator, cr, options.file_type_choices);
    }

    if (options.title != null) {
        var picker2 = try queryInterface(picker_raw, &gen.IID_IFileSavePicker2, gen.IFileSavePicker2_Vtbl);
        defer picker2.deinit();
        try putText(picker2.vtbl.put_Title, picker2.ptr, options.title, allocator);
    }

    const ctx = try allocator.create(PickContext);
    ctx.* = .{ .user = user };
    var op_raw: ?*anyopaque = null;
    try step("PickSaveFileAsync", picker.vtbl.PickSaveFileAsync(picker.ptr, &op_raw));
    const op = op_raw orelse return error.NoAsyncOperation;
    const FileWaiter = async_op.Waiter(?*anyopaque, async_op.sig_PickFileResult);
    _ = try FileWaiter.start(allocator, op, .{
        .enqueue_ctx = dispatch.enqueue_ctx,
        .enqueue_fn = dispatch.enqueue_fn,
        .on_sta = fileOnSta,
        .user = @ptrCast(ctx),
    });
}

const IID_IVectorView_String = abi.Guid.initString("2f13c006-a03a-5f69-b090-75a43e33423e");
const IID_IAgileObject = abi.Guid.initString("94ea2b94-e9cc-49e0-c0ff-ee64ca8f5b90");
const IID_IUnknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");
const E_NOINTERFACE_u32: u32 = 0x80004002;
const E_OUTOFMEMORY_u32: u32 = 0x8007000E;
const E_INVALIDARG_u32: u32 = 0x80070057;
const E_BOUNDS_u32: u32 = 0x8000000B;
const E_NOTIMPL_u32: u32 = 0x80004001;

fn hrs(bits: u32) abi.HRESULT {
    return abi.hrFromBits(bits);
}
fn guidEq(a: *const abi.Guid, b: *const abi.Guid) bool {
    return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
}

const IVectorStringFullVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    GetAt: *const fn (*anyopaque, u32, *?abi.HSTRING) callconv(.winapi) abi.HRESULT,
    get_Size: *const fn (*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
    GetView: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    IndexOf: *const fn (*anyopaque, ?abi.HSTRING, *u32, *bool) callconv(.winapi) abi.HRESULT,
    SetAt: *const fn (*anyopaque, u32, ?abi.HSTRING) callconv(.winapi) abi.HRESULT,
    InsertAt: *const fn (*anyopaque, u32, ?abi.HSTRING) callconv(.winapi) abi.HRESULT,
    RemoveAt: *const fn (*anyopaque, u32) callconv(.winapi) abi.HRESULT,
    Append: *const fn (*anyopaque, ?abi.HSTRING) callconv(.winapi) abi.HRESULT,
    RemoveAtEnd: *const fn (*anyopaque) callconv(.winapi) abi.HRESULT,
    Clear: *const fn (*anyopaque) callconv(.winapi) abi.HRESULT,
    GetMany: *const fn (*anyopaque, u32, u32, [*]?abi.HSTRING, *u32) callconv(.winapi) abi.HRESULT,
    ReplaceAll: *const fn (*anyopaque, u32, [*]?abi.HSTRING) callconv(.winapi) abi.HRESULT,
};

const IVectorViewStringFullVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    GetAt: *const fn (*anyopaque, u32, *?abi.HSTRING) callconv(.winapi) abi.HRESULT,
    get_Size: *const fn (*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
    IndexOf: *const fn (*anyopaque, ?abi.HSTRING, *u32, *bool) callconv(.winapi) abi.HRESULT,
    GetMany: *const fn (*anyopaque, u32, u32, [*]?abi.HSTRING, *u32) callconv(.winapi) abi.HRESULT,
};

const IMapStringVectorVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    Lookup: *const fn (*anyopaque, ?abi.HSTRING, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_Size: *const fn (*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
    HasKey: *const fn (*anyopaque, ?abi.HSTRING, *bool) callconv(.winapi) abi.HRESULT,
    GetView: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    Insert: *const fn (*anyopaque, ?abi.HSTRING, ?*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
};

const StringVector = struct {
    allocator: std.mem.Allocator,
    ivector_vtbl: *const IVectorStringFullVtbl = &string_vector_vtbl,
    ivectorview_vtbl: *const IVectorViewStringFullVtbl = &string_vector_view_vtbl,
    items: std.ArrayListUnmanaged([]const u8) = .empty,
    refcount: u32 = 1,

    fn create(allocator: std.mem.Allocator) !*StringVector {
        const p = try allocator.create(StringVector);
        p.* = .{ .allocator = allocator };
        return p;
    }
    fn asOpaque(self: *StringVector) *anyopaque {
        return @ptrCast(&self.ivector_vtbl);
    }
    fn addRefRaw(self: *StringVector) u32 {
        self.refcount += 1;
        return self.refcount;
    }
    fn releaseRaw(self: *StringVector) u32 {
        self.refcount -= 1;
        const n = self.refcount;
        if (n == 0) {
            const a = self.allocator;
            for (self.items.items) |s| a.free(s);
            self.items.deinit(a);
            a.destroy(self);
        }
        return n;
    }
    fn queryInterface(self: *StringVector, riid: *const abi.Guid, out: **anyopaque) abi.HRESULT {
        if (guidEq(riid, &IID_IVectorView_String)) {
            out.* = @ptrCast(&self.ivectorview_vtbl);
        } else if (guidEq(riid, &IID_IVector_String) or
            guidEq(riid, &IID_IUnknown) or guidEq(riid, abi.IID_IInspectable) or
            guidEq(riid, &IID_IAgileObject))
        {
            out.* = @ptrCast(&self.ivector_vtbl);
        } else {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return hrs(E_NOINTERFACE_u32);
        }
        _ = self.addRefRaw();
        return hrs(abi.S_OK);
    }
};

fn vectorOwner(p: *anyopaque) *StringVector {
    return @ptrFromInt(@intFromPtr(p) - @offsetOf(StringVector, "ivector_vtbl"));
}
fn viewOwner(p: *anyopaque) *StringVector {
    return @ptrFromInt(@intFromPtr(p) - @offsetOf(StringVector, "ivectorview_vtbl"));
}

fn vecQI(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
    return vectorOwner(self).queryInterface(riid, out);
}
fn vecAddRef(self: *anyopaque) callconv(.winapi) u32 {
    return vectorOwner(self).addRefRaw();
}
fn vecRelease(self: *anyopaque) callconv(.winapi) u32 {
    return vectorOwner(self).releaseRaw();
}
fn viewQI(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
    return viewOwner(self).queryInterface(riid, out);
}
fn viewAddRef(self: *anyopaque) callconv(.winapi) u32 {
    return viewOwner(self).addRefRaw();
}
fn viewRelease(self: *anyopaque) callconv(.winapi) u32 {
    return viewOwner(self).releaseRaw();
}
fn svGetIids(_: *anyopaque, count: ?*u32, _: [*]?*abi.Guid) callconv(.winapi) abi.HRESULT {
    if (count) |c| c.* = 0;
    return hrs(abi.S_OK);
}
fn svClassName(_: *anyopaque, out: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
    out.* = null;
    return hrs(abi.S_OK);
}
fn svTrust(_: *anyopaque, out: *?abi.TrustLevel) callconv(.winapi) abi.HRESULT {
    out.* = @fromBackingInt(@intCast(0));
    return hrs(abi.S_OK);
}

fn svDupString(self: *StringVector, hs: ?abi.HSTRING) !?[]const u8 {
    const handle = hs orelse return null;
    var owned = hstring.HString{ .handle = handle };
    defer owned.deinit();
    const bytes = try owned.toUtf8(self.allocator);
    errdefer self.allocator.free(bytes);
    return bytes;
}
fn svMakeHString(utf8: []const u8) ?abi.HSTRING {
    var hs = hstring.HString.initUtf8(std.heap.page_allocator, utf8) catch return null;
    const h = hs.handle;
    hs.handle = null;
    return h;
}

fn vecGetAt(self: *anyopaque, index: u32, out: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
    const s = vectorOwner(self);
    if (index >= s.items.items.len) {
        out.* = null;
        return hrs(E_BOUNDS_u32);
    }
    out.* = svMakeHString(s.items.items[index]);
    return if (out.* == null) hrs(E_OUTOFMEMORY_u32) else hrs(abi.S_OK);
}
fn vecSize(self: *anyopaque, out: *u32) callconv(.winapi) abi.HRESULT {
    out.* = @intCast(vectorOwner(self).items.items.len);
    return hrs(abi.S_OK);
}
fn vecGetView(self: *anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
    const s = vectorOwner(self);
    _ = s.addRefRaw();
    out.* = @ptrCast(&s.ivectorview_vtbl);
    return hrs(abi.S_OK);
}
fn vecIndexOf(self: *anyopaque, value: ?abi.HSTRING, index: *u32, found: *bool) callconv(.winapi) abi.HRESULT {
    const s = vectorOwner(self);
    const needle = svDupString(s, value) catch return hrs(E_OUTOFMEMORY_u32);
    defer if (needle) |n| s.allocator.free(n);
    const n = needle orelse "";
    for (s.items.items, 0..) |item, i| {
        if (std.mem.eql(u8, item, n)) {
            index.* = @intCast(i);
            found.* = true;
            return hrs(abi.S_OK);
        }
    }
    index.* = 0;
    found.* = false;
    return hrs(abi.S_OK);
}
fn vecSetAt(self: *anyopaque, index: u32, value: ?abi.HSTRING) callconv(.winapi) abi.HRESULT {
    const s = vectorOwner(self);
    if (index >= s.items.items.len) return hrs(E_BOUNDS_u32);
    const bytes = svDupString(s, value) catch return hrs(E_OUTOFMEMORY_u32);
    if (bytes == null) return hrs(E_INVALIDARG_u32);
    s.allocator.free(s.items.items[index]);
    s.items.items[index] = bytes.?;
    return hrs(abi.S_OK);
}
fn vecInsertAt(self: *anyopaque, index: u32, value: ?abi.HSTRING) callconv(.winapi) abi.HRESULT {
    const s = vectorOwner(self);
    if (index > s.items.items.len) return hrs(E_BOUNDS_u32);
    const bytes = svDupString(s, value) catch return hrs(E_OUTOFMEMORY_u32);
    s.items.insert(s.allocator, @intCast(index), bytes orelse "") catch {
        if (bytes) |b| s.allocator.free(b);
        return hrs(E_OUTOFMEMORY_u32);
    };
    return hrs(abi.S_OK);
}
fn vecRemoveAt(self: *anyopaque, index: u32) callconv(.winapi) abi.HRESULT {
    const s = vectorOwner(self);
    if (index >= s.items.items.len) return hrs(E_BOUNDS_u32);
    s.allocator.free(s.items.orderedRemove(@intCast(index)));
    return hrs(abi.S_OK);
}
fn vecAppend(self: *anyopaque, value: ?abi.HSTRING) callconv(.winapi) abi.HRESULT {
    const s = vectorOwner(self);
    const bytes = svDupString(s, value) catch return hrs(E_OUTOFMEMORY_u32);
    s.items.append(s.allocator, bytes orelse "") catch {
        if (bytes) |b| s.allocator.free(b);
        return hrs(E_OUTOFMEMORY_u32);
    };
    return hrs(abi.S_OK);
}
fn vecRemoveAtEnd(self: *anyopaque) callconv(.winapi) abi.HRESULT {
    const s = vectorOwner(self);
    if (s.items.items.len == 0) return hrs(E_BOUNDS_u32);
    s.allocator.free(s.items.pop().?);
    return hrs(abi.S_OK);
}
fn vecClear(self: *anyopaque) callconv(.winapi) abi.HRESULT {
    const s = vectorOwner(self);
    for (s.items.items) |item| s.allocator.free(item);
    s.items.clearRetainingCapacity();
    return hrs(abi.S_OK);
}
fn vecGetMany(self: *anyopaque, start: u32, capacity: u32, out: [*]?abi.HSTRING, written: *u32) callconv(.winapi) abi.HRESULT {
    const s = vectorOwner(self);
    var n: u32 = 0;
    if (start < s.items.items.len) {
        while (n < capacity and start + n < s.items.items.len) : (n += 1) {
            out[n] = svMakeHString(s.items.items[start + n]);
            if (out[n] == null) return hrs(E_OUTOFMEMORY_u32);
        }
    }
    written.* = n;
    return hrs(abi.S_OK);
}
fn vecReplaceAll(self: *anyopaque, count: u32, values: [*]?abi.HSTRING) callconv(.winapi) abi.HRESULT {
    const s = vectorOwner(self);
    var fresh: std.ArrayListUnmanaged([]const u8) = .empty;
    for (0..count) |i| {
        const bytes = svDupString(s, values[i]) catch {
            for (fresh.items) |b| s.allocator.free(b);
            fresh.deinit(s.allocator);
            return hrs(E_OUTOFMEMORY_u32);
        };
        fresh.append(s.allocator, bytes orelse "") catch {
            if (bytes) |b| s.allocator.free(b);
            for (fresh.items) |b| s.allocator.free(b);
            fresh.deinit(s.allocator);
            return hrs(E_OUTOFMEMORY_u32);
        };
    }
    for (s.items.items) |item| s.allocator.free(item);
    s.items.deinit(s.allocator);
    s.items = fresh;
    return hrs(abi.S_OK);
}

const string_vector_vtbl = IVectorStringFullVtbl{
    .base = .{
        .base = .{ .QueryInterface = vecQI, .AddRef = vecAddRef, .Release = vecRelease },
        .GetIids = svGetIids,
        .GetRuntimeClassName = svClassName,
        .GetTrustLevel = svTrust,
    },
    .GetAt = vecGetAt,
    .get_Size = vecSize,
    .GetView = vecGetView,
    .IndexOf = vecIndexOf,
    .SetAt = vecSetAt,
    .InsertAt = vecInsertAt,
    .RemoveAt = vecRemoveAt,
    .Append = vecAppend,
    .RemoveAtEnd = vecRemoveAtEnd,
    .Clear = vecClear,
    .GetMany = vecGetMany,
    .ReplaceAll = vecReplaceAll,
};

const string_vector_view_vtbl = IVectorViewStringFullVtbl{
    .base = .{
        .base = .{ .QueryInterface = viewQI, .AddRef = viewAddRef, .Release = viewRelease },
        .GetIids = svGetIids,
        .GetRuntimeClassName = svClassName,
        .GetTrustLevel = svTrust,
    },
    .GetAt = vecGetAt,
    .get_Size = vecSize,
    .IndexOf = vecIndexOf,
    .GetMany = vecGetMany,
};

fn insertFileTypeChoices(
    allocator: std.mem.Allocator,
    map_raw: *anyopaque,
    choices: []const FileTypeChoice,
) !void {
    const map = abi.ComPtr(IMapStringVectorVtbl).init(map_raw, abi.currentThreadId());
    for (choices) |choice| {
        var vec = try StringVector.create(allocator);
        defer _ = vec.releaseRaw();
        try appendFilters(allocator, vec.asOpaque(), choice.extensions);
        var name = try hstring.HString.initUtf8(allocator, choice.name);
        defer name.deinit();
        var replaced: bool = false;
        try step("IMap<String,IVector<String>>.Insert", map.vtbl.Insert(map.ptr, name.handle, vec.asOpaque(), &replaced));
    }
}

fn putText(
    put: anytype,
    obj: *anyopaque,
    text: ?[]const u8,
    allocator: std.mem.Allocator,
) !void {
    if (text) |t| {
        var hs = try hstring.HString.initUtf8(allocator, t);
        defer hs.deinit();
        try step("put_Text", put(obj, hs.handle));
    }
}

pub const ThumbnailUser = struct {
    on_stream: *const fn (stream: ?*anyopaque, user: *anyopaque) void,
    user: *anyopaque,
};

const ThumbCtx = struct {
    allocator: std.mem.Allocator,
    delivery: async_op.Delivery,
    user: ThumbnailUser,
    mode: i32,
    requested_size: u32,
    options: i32,
    file: ?*anyopaque = null,
};

pub fn getThumbnail(
    allocator: std.mem.Allocator,
    path: []const u8,
    mode: i32,
    requested_size: u32,
    options: i32,
    delivery: async_op.Delivery,
    user: ThumbnailUser,
) !void {
    const ctx = try allocator.create(ThumbCtx);
    ctx.* = .{
        .allocator = allocator,
        .delivery = delivery,
        .user = user,
        .mode = mode,
        .requested_size = requested_size,
        .options = options,
    };
    const op = try data.storageFileFromPathAsync(allocator, path);
    try data.waitAsync(data.sig_StorageFile, allocator, op, delivery, thumbFileOnSta, ctx);
}

fn thumbFileOnSta(result: *anyopaque, status: async_op.AsyncStatus, user: *anyopaque) void {
    const ctx: *ThumbCtx = @ptrCast(@alignCast(user));
    if (status != .completed) {
        ctx.user.on_stream(null, ctx.user.user);
        return;
    }
    const raw = data.asyncResult(result) orelse {
        ctx.user.on_stream(null, ctx.user.user);
        return;
    };
    ctx.file = raw;
    var props = queryInterface(raw, &gen.IID_IStorageItemProperties, gen.IStorageItemProperties_Vtbl) catch {
        data.comRelease(raw);
        ctx.file = null;
        ctx.user.on_stream(null, ctx.user.user);
        return;
    };
    defer props.deinit();
    var op_raw: ?*anyopaque = null;
    abi.check(props.vtbl.GetThumbnailAsync_3(props.ptr, ctx.mode, ctx.requested_size, ctx.options, &op_raw)) catch {
        data.comRelease(raw);
        ctx.file = null;
        ctx.user.on_stream(null, ctx.user.user);
        return;
    };
    const op = op_raw orelse {
        data.comRelease(raw);
        ctx.file = null;
        ctx.user.on_stream(null, ctx.user.user);
        return;
    };
    data.waitAsync(data.sig_StorageItemThumbnail, ctx.allocator, op, ctx.delivery, thumbStreamOnSta, ctx) catch {
        data.comRelease(op);
        data.comRelease(raw);
        ctx.file = null;
        ctx.user.on_stream(null, ctx.user.user);
    };
}

fn thumbStreamOnSta(result: *anyopaque, status: async_op.AsyncStatus, user: *anyopaque) void {
    const ctx: *ThumbCtx = @ptrCast(@alignCast(user));
    if (ctx.file) |f| data.comRelease(f);
    ctx.file = null;
    if (status != .completed) {
        ctx.user.on_stream(null, ctx.user.user);
        return;
    }
    ctx.user.on_stream(data.asyncResult(result), ctx.user.user);
}

pub fn writeTextFile(path: []const u8, bytes: []const u8) !void {
    const io = std.Io.Threaded.global_single_threaded.io();
    try std.Io.Dir.cwd().writeFile(io, .{ .sub_path = path, .data = bytes });
    log.status("storage_pickers: wrote {d} bytes to {s}\n", .{ bytes.len, path });
}

test "IVector<String> IID derivation cross-check" {
    const derived = piid.fromSignature("pinterface({913337e9-11a1-4345-a3a2-4e7f956e222d};string)");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&IID_IVector_String), std.mem.asBytes(&derived));
}

test "negative ABI: IVector<IInspectable> IID differs from IVector<String>" {
    const inspectable = piid.fromSignature("pinterface({913337e9-11a1-4345-a3a2-4e7f956e222d};cinterface(IInspectable))");
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&IID_IVector_String), std.mem.asBytes(&inspectable)));
}

test "self-hosted FileTypeChoices vectors keep the full WinMD slot counts" {
    try std.testing.expectEqual(@as(usize, 18 * @sizeOf(usize)), @sizeOf(IVectorStringFullVtbl));
    try std.testing.expectEqual(@as(usize, 10 * @sizeOf(usize)), @sizeOf(IVectorViewStringFullVtbl));
    try std.testing.expectEqual(@as(usize, 11 * @sizeOf(usize)), @sizeOf(IMapStringVectorVtbl));
    try std.testing.expectEqual(@as(usize, 10 * @sizeOf(usize)), @offsetOf(IMapStringVectorVtbl, "Insert"));
    try std.testing.expectEqual(@as(usize, 8 * @sizeOf(usize)), @offsetOf(IVectorStringFullVtbl, "GetView"));
    try std.testing.expectEqual(@as(usize, 13 * @sizeOf(usize)), @offsetOf(IVectorStringFullVtbl, "Append"));
}

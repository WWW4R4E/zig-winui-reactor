const std = @import("std");

const abi = @import("zig_winrt").abi;
const activation = @import("zig_winrt").activation;
const async_op = @import("zig_winrt").async_op;
const delegate = @import("zig_winrt").delegate;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const log = @import("zig_winrt").log;

const data = @import("clipboard_data.zig");
pub const setBitmapSource = data.setBitmapSource;
pub const ContentOptions = data.ContentOptions;
pub const getRequestedOperation = data.requestedOperation;
pub const queryHistoryOptions = data.queryHistoryOptions;
pub const HistoryOptions = data.HistoryOptions;
pub const releaseStream = data.comRelease;

fn step(what: []const u8, hr: abi.HRESULT) !void {
    abi.check(hr) catch |e| {
        log.err("clipboard: {s} = 0x{X:0>8} ({s})\n", .{ what, abi.hrBits(hr), @errorName(e) });
        return e;
    };
    log.trace("clipboard: {s} ok\n", .{what});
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

pub fn setText(allocator: std.mem.Allocator, text: []const u8) !void {
    var pkg = activation.activateInstance(allocator, gen.class_id_DataPackage) catch |e| {
        log.err("clipboard: activateInstance(DataPackage) failed: {s} 0x{X:0>8}\n", .{ @errorName(e), abi.lastHresult() });
        return e;
    };
    defer pkg.deinit();
    var dp = try queryInterface(pkg.ptr, &gen.IID_IDataPackage, gen.IDataPackage_Vtbl);
    defer dp.deinit();

    var hs = try hstring.HString.initUtf8(allocator, text);
    defer hs.deinit();
    try step("IDataPackage.SetText", dp.vtbl.SetText(dp.ptr, hs.handle));

    var statics = try activation.activationFactory(
        allocator,
        gen.class_id_Clipboard,
        &gen.IID_IClipboardStatics,
        gen.IClipboardStatics_Vtbl,
    );
    defer statics.deinit();
    try step("IClipboardStatics.SetContent", statics.vtbl.SetContent(statics.ptr, dp.ptr));
    log.status("clipboard: setText ({d} bytes)\n", .{text.len});
}

pub fn clear(allocator: std.mem.Allocator) !void {
    var statics = try activation.activationFactory(
        allocator,
        gen.class_id_Clipboard,
        &gen.IID_IClipboardStatics,
        gen.IClipboardStatics_Vtbl,
    );
    defer statics.deinit();
    try step("IClipboardStatics.Clear", statics.vtbl.Clear(statics.ptr));
}

pub const ReadResult = ?[]const u8;

pub fn readText(
    allocator: std.mem.Allocator,
    delivery: async_op.Delivery,
) !void {
    var statics = try activation.activationFactory(
        allocator,
        gen.class_id_Clipboard,
        &gen.IID_IClipboardStatics,
        gen.IClipboardStatics_Vtbl,
    );
    defer statics.deinit();

    var view_raw: ?*anyopaque = null;
    try step("IClipboardStatics.GetContent", statics.vtbl.GetContent(statics.ptr, &view_raw));
    const raw = view_raw orelse return error.NoClipboardContent;
    var view = try queryInterface(raw, &gen.IID_IDataPackageView, gen.IDataPackageView_Vtbl);

    var op_raw: ?*anyopaque = null;
    try step("IDataPackageView.GetTextAsync", view.vtbl.GetTextAsync(view.ptr, &op_raw));
    const op = op_raw orelse return error.NoAsyncOperation;
    view.deinit();

    const TextWaiter = async_op.Waiter(?abi.HSTRING, async_op.sig_String);
    _ = try TextWaiter.start(allocator, op, .{
        .enqueue_ctx = delivery.enqueue_ctx,
        .enqueue_fn = delivery.enqueue_fn,
        .on_sta = textOnSta,
        .user = delivery.user,
    });
}

fn textOnSta(result: *anyopaque, status: async_op.AsyncStatus, user: *anyopaque) void {
    const ctx: *TextUser = @ptrCast(@alignCast(user));
    if (status != .completed) {
        ctx.on_text(null, ctx.user);
        return;
    }
    const hs_ptr: *?abi.HSTRING = @ptrCast(@alignCast(result));
    if (hs_ptr.*) |hs| {
        var owned = hstring.HString{ .handle = hs };
        defer owned.deinit();
        const text = owned.toUtf8(std.heap.page_allocator) catch {
            ctx.on_text(null, ctx.user);
            return;
        };
        ctx.on_text(text, ctx.user);
    } else {
        ctx.on_text(null, ctx.user);
    }
}

pub const TextUser = struct {
    on_text: *const fn (text: ?[]const u8, user: *anyopaque) void,
    user: *anyopaque,
};

pub fn setBitmapFromUri(allocator: std.mem.Allocator, uri: []const u8) !void {
    const stream_ref = try data.streamReferenceFromUri(allocator, uri);
    defer data.comRelease(stream_ref);
    try setBitmapStreamRef(allocator, stream_ref, null);
    log.status("clipboard: setBitmapFromUri ({d} bytes uri)\n", .{uri.len});
}

pub fn setBitmapFromReference(allocator: std.mem.Allocator, stream_ref: *anyopaque) !void {
    try setBitmapStreamRef(allocator, stream_ref, null);
}

pub fn setBitmapFromStream(allocator: std.mem.Allocator, stream: *anyopaque) !void {
    const stream_ref = try data.streamReferenceFromStream(allocator, stream);
    defer data.comRelease(stream_ref);
    try setBitmapStreamRef(allocator, stream_ref, null);
}

pub fn setBitmapFromUriWithOptions(
    allocator: std.mem.Allocator,
    uri: []const u8,
    options: data.ContentOptions,
) !void {
    const stream_ref = try data.streamReferenceFromUri(allocator, uri);
    defer data.comRelease(stream_ref);
    const package = try makeBitmapPackage(allocator, stream_ref);
    defer data.comRelease(package);
    const opts = try data.createContentOptions(allocator, options);
    defer data.comRelease(opts);
    var statics = try activation.activationFactory(
        allocator,
        gen.class_id_Clipboard,
        &data.IID_IClipboardStatics2,
        data.IClipboardStatics2_Vtbl,
    );
    defer statics.deinit();
    var set_result: u8 = 0;
    try step("IClipboardStatics2.SetContentWithOptions", statics.vtbl.SetContentWithOptions(statics.ptr, package, opts, &set_result));
    if (set_result == 0) return error.SetContentRejected;
}

fn setBitmapStreamRef(allocator: std.mem.Allocator, stream_ref: *anyopaque, _: ?*anyopaque) !void {
    const package = try makeBitmapPackage(allocator, stream_ref);
    defer data.comRelease(package);
    var statics = try activation.activationFactory(
        allocator,
        gen.class_id_Clipboard,
        &gen.IID_IClipboardStatics,
        gen.IClipboardStatics_Vtbl,
    );
    defer statics.deinit();
    try step("IClipboardStatics.SetContent", statics.vtbl.SetContent(statics.ptr, package));
}

fn makeBitmapPackage(allocator: std.mem.Allocator, stream_ref: *anyopaque) !*anyopaque {
    var pkg = activation.activateInstance(allocator, gen.class_id_DataPackage) catch |e| {
        log.err("clipboard: activateInstance(DataPackage) failed: {s}", .{@errorName(e)});
        return e;
    };
    var transferred = false;
    defer if (!transferred) pkg.deinit();
    var dp = try queryInterface(pkg.ptr, &gen.IID_IDataPackage, gen.IDataPackage_Vtbl);
    defer dp.deinit();
    try step("IDataPackage.SetBitmap", dp.vtbl.SetBitmap(dp.ptr, stream_ref));
    const raw = pkg.ptr;
    transferred = true;
    pkg.ptr = undefined;
    return raw;
}

pub fn setContentWithOptions(allocator: std.mem.Allocator, package: *anyopaque, options: data.ContentOptions) !void {
    const opts = try data.createContentOptions(allocator, options);
    defer data.comRelease(opts);
    var statics = try activation.activationFactory(
        allocator,
        gen.class_id_Clipboard,
        &data.IID_IClipboardStatics2,
        data.IClipboardStatics2_Vtbl,
    );
    defer statics.deinit();
    var set_result: u8 = 0;
    try step("IClipboardStatics2.SetContentWithOptions", statics.vtbl.SetContentWithOptions(statics.ptr, package, opts, &set_result));
    if (set_result == 0) return error.SetContentRejected;
}

pub const BitmapUser = struct {
    on_stream: *const fn (stream: ?*anyopaque, user: *anyopaque) void,
    user: *anyopaque,
};

const BitmapReadCtx = struct {
    allocator: std.mem.Allocator,
    delivery: async_op.Delivery,
    user: BitmapUser,
    stream_ref: ?*anyopaque = null,
};

pub fn readBitmap(allocator: std.mem.Allocator, delivery: async_op.Delivery, user: BitmapUser) !void {
    var statics = try activation.activationFactory(
        allocator,
        gen.class_id_Clipboard,
        &gen.IID_IClipboardStatics,
        gen.IClipboardStatics_Vtbl,
    );
    defer statics.deinit();
    var view_raw: ?*anyopaque = null;
    try step("IClipboardStatics.GetContent", statics.vtbl.GetContent(statics.ptr, &view_raw));
    const raw = view_raw orelse return error.NoClipboardContent;
    var view = try queryInterface(raw, &gen.IID_IDataPackageView, gen.IDataPackageView_Vtbl);
    defer view.deinit();

    var op_raw: ?*anyopaque = null;
    try step("IDataPackageView.GetBitmapAsync", view.vtbl.GetBitmapAsync(view.ptr, &op_raw));
    const op = op_raw orelse return error.NoAsyncOperation;

    const ctx = try allocator.create(BitmapReadCtx);
    ctx.* = .{ .allocator = allocator, .delivery = delivery, .user = user };
    try data.waitAsync(data.sig_RandomAccessStreamReference, allocator, op, delivery, bitmapRefOnSta, ctx);
}

fn bitmapRefOnSta(result: *anyopaque, status: async_op.AsyncStatus, user: *anyopaque) void {
    const ctx: *BitmapReadCtx = @ptrCast(@alignCast(user));
    if (status != .completed) {
        std.log.err("clipboard: GetBitmapAsync status={d}, no bitmap delivered\n", .{@backingInt(status)});
        ctx.user.on_stream(null, ctx.user.user);
        return;
    }
    const ref = data.asyncResult(result) orelse {
        std.log.err("clipboard: GetBitmapAsync GetResults returned null reference\n", .{});
        ctx.user.on_stream(null, ctx.user.user);
        return;
    };
    ctx.stream_ref = ref;

    const IID_IRandomAccessStreamReference = abi.Guid.initString("33ee3134-1dd6-4e3a-8067-d1c162e8642b");
    const OpenVtbl = extern struct {
        base: abi.IInspectable_Vtbl,
        OpenReadAsync: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    };
    var open = data.queryInterface(ref, &IID_IRandomAccessStreamReference, OpenVtbl) catch |e| {
        std.log.err("clipboard: QI to IRandomAccessStreamReference failed: {s}\n", .{@errorName(e)});
        ctx.user.on_stream(null, ctx.user.user);
        return;
    };
    defer open.deinit();
    var stream_op: ?*anyopaque = null;
    abi.check(open.vtbl.OpenReadAsync(open.ptr, &stream_op)) catch |e| {
        std.log.err("clipboard: IRandomAccessStreamReference.OpenReadAsync failed: {s}\n", .{@errorName(e)});
        ctx.user.on_stream(null, ctx.user.user);
        return;
    };
    const op = stream_op orelse {
        std.log.err("clipboard: OpenReadAsync returned no operation\n", .{});
        ctx.user.on_stream(null, ctx.user.user);
        return;
    };
    const stream_ctx = ctx;
    data.waitAsync(data.sig_RandomAccessStreamWithContentType, ctx.allocator, op, ctx.delivery, streamOnSta, stream_ctx) catch |e| {
        std.log.err("clipboard: OpenReadAsync waitAsync(put_Completed) failed: {s}\n", .{@errorName(e)});
        ctx.user.on_stream(null, ctx.user.user);
    };
}

fn streamOnSta(result: *anyopaque, status: async_op.AsyncStatus, user: *anyopaque) void {
    const ctx: *BitmapReadCtx = @ptrCast(@alignCast(user));
    if (ctx.stream_ref) |ref| data.comRelease(ref);
    ctx.stream_ref = null;
    if (status != .completed) {
        std.log.err("clipboard: OpenReadAsync status={d}, no stream delivered\n", .{@backingInt(status)});
        ctx.user.on_stream(null, ctx.user.user);
        return;
    }
    const stream = data.asyncResult(result);
    if (stream == null) std.log.err("clipboard: OpenReadAsync GetResults returned null stream\n", .{});
    ctx.user.on_stream(stream, ctx.user.user);
}

const PathsUser = struct {
    on_paths: *const fn (paths: ?[]const []const u8, user: *anyopaque) void,
    user: *anyopaque,
};

const ResolveCtx = struct {
    allocator: std.mem.Allocator,
    delivery: async_op.Delivery,
    paths: []const []const u8,
    files: []?*anyopaque,
    remaining: usize,
    user: PathsUser,
    failed: bool = false,
};

pub fn setStorageItemsFromPaths(
    allocator: std.mem.Allocator,
    paths: []const []const u8,
    delivery: async_op.Delivery,
    user: PathsUser,
) !void {
    if (paths.len == 0) return error.NoPaths;
    const files = try allocator.alloc(?*anyopaque, paths.len);
    @memset(files, null);
    const ctx = try allocator.create(ResolveCtx);
    ctx.* = .{
        .allocator = allocator,
        .delivery = delivery,
        .paths = paths,
        .files = files,
        .remaining = paths.len,
        .user = user,
    };
    for (paths, 0..) |path, i| {
        const op = data.storageFileFromPathAsync(allocator, path) catch {
            ctx.failed = true;
            continue;
        };
        const slot = try allocator.create(ResolveSlot);
        slot.* = .{ .ctx = ctx, .slot = try allocator.create(usize) };
        slot.slot.* = i;
        data.waitAsync(data.sig_StorageFile, allocator, op, delivery, fileOnSta, slot) catch {
            ctx.failed = true;
        };
    }
}

const ResolveSlot = struct { ctx: *ResolveCtx, slot: *usize };

fn fileOnSta(result: *anyopaque, status: async_op.AsyncStatus, user: *anyopaque) void {
    const s: *ResolveSlot = @ptrCast(@alignCast(user));
    const ctx = s.ctx;
    defer ctx.allocator.destroy(s);
    defer ctx.allocator.destroy(s.slot);
    if (status == .completed) {
        if (data.asyncResult(result)) |file| {
            ctx.files[s.slot.*] = file;
        } else {
            std.log.warn("clipboard: StorageFile.GetFileFromPathAsync[{d}] returned null\n", .{s.slot.*});
            ctx.failed = true;
        }
    } else {
        std.log.warn("clipboard: StorageFile.GetFileFromPathAsync[{d}] status={d}\n", .{ s.slot.*, @backingInt(status) });
        ctx.failed = true;
    }
    ctx.remaining -= 1;
    if (ctx.remaining != 0) return;

    if (ctx.failed) {
        ctx.user.on_paths(null, ctx.user.user);
        return;
    }
    const files = ctx.allocator.alloc(*anyopaque, ctx.files.len) catch {
        ctx.user.on_paths(null, ctx.user.user);
        return;
    };
    defer ctx.allocator.free(files);
    for (ctx.files, 0..) |f, i| files[i] = f orelse {
        ctx.user.on_paths(null, ctx.user.user);
        return;
    };
    publishStorageItems(ctx.allocator, files) catch |e| {
        std.log.warn("clipboard: publishStorageItems failed: {s}\n", .{@errorName(e)});
        ctx.user.on_paths(null, ctx.user.user);
        return;
    };
    ctx.user.on_paths(ctx.paths, ctx.user.user);
}

fn publishStorageItems(allocator: std.mem.Allocator, files: []*anyopaque) !void {
    var pkg = activation.activateInstance(allocator, gen.class_id_DataPackage) catch |e| return e;
    defer pkg.deinit();
    var dp = try queryInterface(pkg.ptr, &gen.IID_IDataPackage, gen.IDataPackage_Vtbl);
    defer dp.deinit();
    const iterable = try data.StorageItemIterable.create(allocator, files);
    defer iterable.release();
    try step("IDataPackage.SetStorageItems", dp.vtbl.SetStorageItems(dp.ptr, iterable.asOpaque()));
    try step(
        "IDataPackage.put_RequestedOperation",
        dp.vtbl.put_RequestedOperation(dp.ptr, gen.DataPackageOperation.Copy),
    );
    var statics = try activation.activationFactory(
        allocator,
        gen.class_id_Clipboard,
        &gen.IID_IClipboardStatics,
        gen.IClipboardStatics_Vtbl,
    );
    defer statics.deinit();
    try step("IClipboardStatics.SetContent", statics.vtbl.SetContent(statics.ptr, dp.ptr));
}

const ReadItemsCtx = struct {
    allocator: std.mem.Allocator,
    user: PathsUser,
};

pub fn readStorageItems(allocator: std.mem.Allocator, delivery: async_op.Delivery, user: PathsUser) !void {
    var statics = try activation.activationFactory(
        allocator,
        gen.class_id_Clipboard,
        &gen.IID_IClipboardStatics,
        gen.IClipboardStatics_Vtbl,
    );
    defer statics.deinit();
    var view_raw: ?*anyopaque = null;
    try step("IClipboardStatics.GetContent", statics.vtbl.GetContent(statics.ptr, &view_raw));
    const raw = view_raw orelse return error.NoClipboardContent;
    var view = try queryInterface(raw, &gen.IID_IDataPackageView, gen.IDataPackageView_Vtbl);
    defer view.deinit();
    var op_raw: ?*anyopaque = null;
    try step("IDataPackageView.GetStorageItemsAsync", view.vtbl.GetStorageItemsAsync(view.ptr, &op_raw));
    const op = op_raw orelse return error.NoAsyncOperation;
    const ctx = try allocator.create(ReadItemsCtx);
    ctx.* = .{ .allocator = allocator, .user = user };
    try data.waitAsync(data.sig_IVectorView_StorageItem, allocator, op, delivery, storageItemsOnSta, ctx);
}

fn storageItemsOnSta(result: *anyopaque, status: async_op.AsyncStatus, user: *anyopaque) void {
    const ctx: *ReadItemsCtx = @ptrCast(@alignCast(user));
    const view_raw = if (status == .completed) data.asyncResult(result) else null;
    if (view_raw == null) {
        std.log.err("clipboard: GetStorageItemsAsync status={d}, no vector view\n", .{@backingInt(status)});
        ctx.user.on_paths(null, ctx.user.user);
        return;
    }
    var view = abi.ComPtr(data.IVectorViewStorageItem_Vtbl).init(view_raw.?, abi.currentThreadId());
    defer view.deinit();
    var count: u32 = 0;
    abi.check(view.vtbl.get_Size(view.ptr, &count)) catch |e| {
        std.log.err("clipboard: IVectorView<IStorageItem>.get_Size failed: {s}\n", .{@errorName(e)});
        ctx.user.on_paths(null, ctx.user.user);
        return;
    };
    std.log.info("clipboard: GetStorageItemsAsync returned {d} item(s)\n", .{count});
    if (count == 0) {
        ctx.user.on_paths(null, ctx.user.user);
        return;
    }
    const paths = ctx.allocator.alloc([]const u8, count) catch {
        ctx.user.on_paths(null, ctx.user.user);
        return;
    };
    var n: usize = 0;
    while (n < count) : (n += 1) {
        var item: ?*anyopaque = null;
        abi.check(view.vtbl.GetAt(view.ptr, @intCast(n), &item)) catch |e| {
            std.log.err("clipboard: IVectorView.GetAt({d}) failed: {s}\n", .{ n, @errorName(e) });
            break;
        };
        const raw = item orelse {
            std.log.err("clipboard: IVectorView.GetAt({d}) returned null\n", .{n});
            break;
        };
        paths[n] = data.storageItemPath(ctx.allocator, raw) catch |e| {
            std.log.err("clipboard: IStorageItem.get_Path({d}) failed: {s}\n", .{ n, @errorName(e) });
            break;
        };
        data.comRelease(raw);
    }
    if (n != count) {
        ctx.user.on_paths(null, ctx.user.user);
        return;
    }
    ctx.user.on_paths(paths, ctx.user.user);
}

pub const BitmapSize = struct { width: u32, height: u32 };

pub fn bitmapPixelSize(bitmap: *anyopaque) !BitmapSize {
    var src = try data.queryInterface(bitmap, &data.IID_IBitmapSource, data.IBitmapSource_Vtbl);
    defer src.deinit();
    var size = BitmapSize{ .width = 0, .height = 0 };
    try step("IBitmapSource.get_PixelWidth", src.vtbl.get_PixelWidth(src.ptr, &size.width));
    try step("IBitmapSource.get_PixelHeight", src.vtbl.get_PixelHeight(src.ptr, &size.height));
    return size;
}

pub fn contains(allocator: std.mem.Allocator, format_id: []const u8) !bool {
    var statics = try activation.activationFactory(
        allocator,
        gen.class_id_Clipboard,
        &gen.IID_IClipboardStatics,
        gen.IClipboardStatics_Vtbl,
    );
    defer statics.deinit();
    var view_raw: ?*anyopaque = null;
    try step("IClipboardStatics.GetContent", statics.vtbl.GetContent(statics.ptr, &view_raw));
    const raw = view_raw orelse return false;
    var view = try queryInterface(raw, &gen.IID_IDataPackageView, gen.IDataPackageView_Vtbl);
    defer view.deinit();
    var hs = try hstring.HString.initUtf8(allocator, format_id);
    defer hs.deinit();
    var has: bool = false;
    try step("IDataPackageView.Contains", view.vtbl.Contains(view.ptr, hs.handle, &has));
    return has;
}

pub const IID_IVectorView_String = abi.Guid.initString("2f13c006-a03a-5f69-b090-75a43e33423e");
const IVectorViewString_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    GetAt: *const fn (*anyopaque, u32, *?abi.HSTRING) callconv(.winapi) abi.HRESULT,
    Size: *const fn (*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
    IndexOf: *const fn (*anyopaque, ?abi.HSTRING, *u32, *bool) callconv(.winapi) abi.HRESULT,
    GetMany: *const fn (*anyopaque, u32, u32, ?[*]abi.HSTRING) callconv(.winapi) abi.HRESULT,
};

pub fn availableFormats(allocator: std.mem.Allocator) ![]const []const u8 {
    var statics = try activation.activationFactory(
        allocator,
        gen.class_id_Clipboard,
        &gen.IID_IClipboardStatics,
        gen.IClipboardStatics_Vtbl,
    );
    defer statics.deinit();
    var view_raw: ?*anyopaque = null;
    try step("IClipboardStatics.GetContent", statics.vtbl.GetContent(statics.ptr, &view_raw));
    const raw = view_raw orelse return &.{};
    var view = try queryInterface(raw, &gen.IID_IDataPackageView, gen.IDataPackageView_Vtbl);
    defer view.deinit();
    var fmts_raw: ?*anyopaque = null;
    try step("IDataPackageView.get_AvailableFormats", view.vtbl.get_AvailableFormats(view.ptr, &fmts_raw));
    const fr = fmts_raw orelse return &.{};
    defer data.comRelease(fr);
    var vec = try queryInterface(fr, &IID_IVectorView_String, IVectorViewString_Vtbl);
    defer vec.deinit();
    var count: u32 = 0;
    try step("IVectorView<String>.Size", vec.vtbl.Size(vec.ptr, &count));
    if (count == 0) return &.{};
    const out = try allocator.alloc([]const u8, count);
    var n: usize = 0;
    while (n < count) : (n += 1) {
        var hs: ?abi.HSTRING = null;
        try step("IVectorView<String>.GetAt", vec.vtbl.GetAt(vec.ptr, @intCast(n), &hs));
        const handle = hs orelse return error.NoFormatId;
        var owned = hstring.HString{ .handle = handle };
        defer owned.deinit();
        out[n] = try owned.toUtf8(allocator);
    }
    return out;
}

pub const IID_IImageSource = abi.Guid.initString("6c2038f6-d6d5-55e9-9b9e-082f12dbff60");

pub fn setBitmapSourceToImage(
    allocator: std.mem.Allocator,
    image_obj: *anyopaque,
    stream: *anyopaque,
) !void {
    var bitmap = try activation.activateInstance(allocator, gen.class_id_BitmapImage);
    defer bitmap.deinit();
    try data.setBitmapSource(bitmap.ptr, stream);
    var src = try queryInterface(bitmap.ptr, &IID_IImageSource, abi.IInspectable_Vtbl);
    defer src.deinit();
    var img = try queryInterface(image_obj, &gen.IID_IImage, gen.IImage_Vtbl);
    defer img.deinit();
    try step("IImage.put_Source", img.vtbl.put_Source(img.ptr, src.ptr));
}

pub const IID_EventHandler_Object = abi.Guid.initString("c50898f6-c536-5f47-8583-8b2c2438a13b");

pub const ContentChangedDelivery = struct {
    enqueue_ctx: *anyopaque,
    enqueue_fn: *const fn (*anyopaque, *anyopaque, *const fn (*anyopaque) callconv(.c) void) bool,
    on_sta: *const fn (user: *anyopaque) void,
    user: *anyopaque,
};

pub const ContentChangedSubscription = struct {
    allocator: std.mem.Allocator,
    statics: gen.IClipboardStatics,
    handler: *anyopaque,
    token: gen.EventRegistrationToken,
    delivery: ContentChangedDelivery,

    pub fn create(
        allocator: std.mem.Allocator,
        delivery: ContentChangedDelivery,
    ) !*ContentChangedSubscription {
        var statics = try activation.activationFactory(
            allocator,
            gen.class_id_Clipboard,
            &gen.IID_IClipboardStatics,
            gen.IClipboardStatics_Vtbl,
        );
        errdefer statics.deinit();

        const Handler = delegate.TypedEventHandler(
            ?*anyopaque,
            ?*anyopaque,
            ContentChangedSubscription,
            onForeignInvoke,
            IID_EventHandler_Object,
        );
        const handler = try Handler.create(allocator, undefined);
        handler.enableAgileMarshal() catch {};

        const self = try allocator.create(ContentChangedSubscription);
        errdefer allocator.destroy(self);
        self.* = .{
            .allocator = allocator,
            .statics = statics,
            .handler = @ptrCast(handler),
            .token = .{ .Value = 0 },
            .delivery = delivery,
        };
        handler.ctx = self;

        const raw: *anyopaque = @ptrCast(handler);
        const hr = statics.vtbl.add_ContentChanged(statics.ptr, raw, &self.token);
        abi.check(hr) catch |e| {
            log.err("clipboard: add_ContentChanged failed: 0x{X:0>8} ({s})\n", .{ abi.hrBits(hr), @errorName(e) });
            _ = handler.vtbl.base.Release(raw);
            allocator.destroy(self);
            statics.deinit();
            return e;
        };
        statics.ptr = undefined;
        return self;
    }

    fn onForeignInvoke(self: *ContentChangedSubscription, _: ?*anyopaque, _: ?*anyopaque) void {
        const pending = self.allocator.create(ContentChangedPending) catch return;
        pending.* = .{ .sub = self };
        if (!self.delivery.enqueue_fn(self.delivery.enqueue_ctx, pending, staThunk)) {
            self.allocator.destroy(pending);
        }
    }

    const ContentChangedPending = struct { sub: *ContentChangedSubscription };

    fn staThunk(raw: *anyopaque) callconv(.c) void {
        const pending: *ContentChangedPending = @ptrCast(@alignCast(raw));
        const self = pending.sub;
        self.allocator.destroy(pending);
        self.delivery.on_sta(self.delivery.user);
    }

    pub fn unsubscribe(self: *ContentChangedSubscription) void {
        _ = abi.check(self.statics.vtbl.remove_ContentChanged(self.statics.ptr, self.token)) catch {};
        var unk = abi.ComPtr(abi.IUnknown_Vtbl).init(self.handler, abi.currentThreadId());
        _ = unk.vtbl.Release(self.handler);
        self.statics.deinit();
        self.allocator.destroy(self);
    }
};

test "class ids used by the clipboard path are the canonical WinRT names" {
    try std.testing.expectEqualStrings("Windows.ApplicationModel.DataTransfer.DataPackage", gen.class_id_DataPackage);
    try std.testing.expectEqualStrings("Windows.ApplicationModel.DataTransfer.Clipboard", gen.class_id_Clipboard);
}

test "clipboard vtable slot counts match the pinned WinMD" {
    try std.testing.expectEqual(@as(usize, 1 * @sizeOf(usize)), @sizeOf(data.IUriRuntimeClassFactory_Vtbl) - 6 * @sizeOf(usize));
    try std.testing.expectEqual(@as(usize, 3 * @sizeOf(usize)), @sizeOf(data.IRandomAccessStreamReferenceStatics_Vtbl) - 6 * @sizeOf(usize));
    try std.testing.expectEqual(@as(usize, 7 * @sizeOf(usize)), @sizeOf(data.IClipboardStatics2_Vtbl) - 6 * @sizeOf(usize));
    try std.testing.expectEqual(@as(usize, 4 * @sizeOf(usize)), @sizeOf(data.IBitmapSource_Vtbl) - 6 * @sizeOf(usize));
}

test "DataPackageOperation flags are the WinMD values (by-value i32 ABI)" {
    try std.testing.expectEqual(@as(i32, 0), gen.DataPackageOperation.None);
    try std.testing.expectEqual(@as(i32, 1), gen.DataPackageOperation.Copy);
    try std.testing.expectEqual(@as(i32, 2), gen.DataPackageOperation.Move);
    try std.testing.expectEqual(@as(i32, 4), gen.DataPackageOperation.Link);
}

test "RequestedOperation IIDs are the canonical WinMD values" {
    try std.testing.expectEqualSlices(
        u8,
        std.mem.asBytes(&abi.Guid.initString("61ebf5c7-efea-4346-9554-981d7e198ffe")),
        std.mem.asBytes(&gen.IID_IDataPackage),
    );
    try std.testing.expectEqualSlices(
        u8,
        std.mem.asBytes(&abi.Guid.initString("7b840471-5900-4d85-a90b-10cb85fe3552")),
        std.mem.asBytes(&data.IID_IDataPackageView),
    );
    try std.testing.expectEqualSlices(
        u8,
        std.mem.asBytes(&abi.Guid.initString("c627e291-34e2-4963-8eed-93cbb0ea3d70")),
        std.mem.asBytes(&data.IID_IClipboardStatics),
    );
    try std.testing.expectEqual(@as(usize, 9 * @sizeOf(usize)), @offsetOf(gen.IDataPackage_Vtbl, "put_RequestedOperation"));
}

test "clipboard inspection vtables keep Contains and AvailableFormats at the WinMD slots" {
    try std.testing.expectEqual(@as(usize, 10 * @sizeOf(usize)), @offsetOf(gen.IDataPackageView_Vtbl, "Contains"));
    try std.testing.expectEqual(@as(usize, 9 * @sizeOf(usize)), @offsetOf(gen.IDataPackageView_Vtbl, "get_AvailableFormats"));
    try std.testing.expectEqual(@as(usize, 10 * @sizeOf(usize)), @sizeOf(IVectorViewString_Vtbl));
    try std.testing.expectEqual(@as(usize, 7 * @sizeOf(usize)), @offsetOf(IVectorViewString_Vtbl, "Size"));
}

test "ContentChanged delegate is an EventHandler<Object> with a bare IUnknown prefix" {
    const expected = abi.Guid.initString("c50898f6-c536-5f47-8583-8b2c2438a13b");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&IID_EventHandler_Object));
    try std.testing.expectEqual(@as(usize, 10 * @sizeOf(usize)), @offsetOf(gen.IClipboardStatics_Vtbl, "add_ContentChanged"));
    try std.testing.expectEqual(@as(usize, 11 * @sizeOf(usize)), @offsetOf(gen.IClipboardStatics_Vtbl, "remove_ContentChanged"));
}

test "fileOnSta frees the per-slot index before its owner" {
    const gpa = std.testing.allocator;
    var got: ?bool = null;
    const user = PathsUser{
        .on_paths = struct {
            fn call(paths: ?[]const []const u8, raw: *anyopaque) void {
                const out: *?bool = @ptrCast(@alignCast(raw));
                out.* = paths == null;
            }
        }.call,
        .user = &got,
    };
    var files = [_]?*anyopaque{null};
    var ctx = ResolveCtx{
        .allocator = gpa,
        .delivery = undefined,
        .paths = &.{},
        .files = &files,
        .remaining = 1,
        .user = user,
    };
    const slot = try gpa.create(ResolveSlot);
    slot.* = .{ .ctx = &ctx, .slot = try gpa.create(usize) };
    slot.slot.* = 0;

    fileOnSta(@ptrFromInt(0x1), .@"error", slot);
    try std.testing.expectEqual(@as(?bool, true), got);
}

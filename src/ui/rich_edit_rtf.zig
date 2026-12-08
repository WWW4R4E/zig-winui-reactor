const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

const ir = @import("ir.zig");

fn queryInterface(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type) !abi.ComPtr(Vtbl) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(Vtbl).init(out, abi.currentThreadId());
}

fn document(ref: *ir.RefSlot) !abi.ComPtr(gen.ITextDocument_Vtbl) {
    const obj = ref.obj orelse return error.NoRichEditRef;
    var reb = try queryInterface(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl);
    defer reb.deinit();
    var raw: ?*anyopaque = null;
    try abi.check(reb.vtbl.get_Document(reb.ptr, &raw));
    return abi.ComPtr(gen.ITextDocument_Vtbl).init(raw orelse return error.NoRichEditDocument, abi.currentThreadId());
}

pub fn createMemoryStream(allocator: std.mem.Allocator) !*anyopaque {
    var cid = try hstring.HString.initUtf8(allocator, gen.class_id_InMemoryRandomAccessStream);
    defer cid.deinit();
    var raw: *w.system.win_rt.IInspectable = undefined;
    try abi.checkWith(core.RoActivateInstance(cid.handle, &raw), gen.class_id_InMemoryRandomAccessStream);
    return @ptrCast(raw);
}

pub fn releaseStream(stream: *anyopaque) void {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(stream, abi.currentThreadId());
    _ = base.vtbl.base.Release(base.ptr);
}

pub fn seekToStart(stream: *anyopaque) !void {
    var ras = try queryInterface(stream, &gen.IID_IRandomAccessStream, gen.IRandomAccessStream_Vtbl);
    defer ras.deinit();
    try abi.check(ras.vtbl.Seek(ras.ptr, 0));
}

pub fn loadRtf(_: std.mem.Allocator, ref: *ir.RefSlot, stream: *anyopaque) !void {
    var doc = try document(ref);
    defer doc.deinit();
    try abi.check(doc.vtbl.LoadFromStream(doc.ptr, gen.TextSetOptions.FormatRtf, stream));
}

pub fn saveRtf(_: std.mem.Allocator, ref: *ir.RefSlot, stream: *anyopaque) !void {
    var doc = try document(ref);
    defer doc.deinit();
    try abi.check(doc.vtbl.SaveToStream(doc.ptr, gen.TextGetOptions.FormatRtf, stream));
}

test "RTF format flags are 8192 on both get and set options" {
    try std.testing.expectEqual(@as(i32, 8192), @as(i32, @intCast(gen.TextSetOptions.FormatRtf)));
    try std.testing.expectEqual(@as(i32, 8192), @as(i32, @intCast(gen.TextGetOptions.FormatRtf)));
}

test "every public RTF bridge function compiles under a real reference" {
    try std.testing.expect(@intFromPtr(&createMemoryStream) != 0);
    try std.testing.expect(@intFromPtr(&releaseStream) != 0);
    try std.testing.expect(@intFromPtr(&seekToStart) != 0);
    try std.testing.expect(@intFromPtr(&loadRtf) != 0);
    try std.testing.expect(@intFromPtr(&saveRtf) != 0);
}

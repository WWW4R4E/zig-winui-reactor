const std = @import("std");
const a = std.heap.page_allocator;

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

const collections = @import("../winrt/gen_collections.zig");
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

const IVectorTextRangeVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    GetAt: *const fn (*anyopaque, u32, *gen.TextRange) callconv(.winapi) abi.HRESULT,
    get_Size: *const fn (*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
    GetView: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    IndexOf: *const fn (*anyopaque, gen.TextRange, *u32, *bool) callconv(.winapi) abi.HRESULT,
    SetAt: *const fn (*anyopaque, u32, gen.TextRange) callconv(.winapi) abi.HRESULT,
    InsertAt: *const fn (*anyopaque, u32, gen.TextRange) callconv(.winapi) abi.HRESULT,
    RemoveAt: *const fn (*anyopaque, u32) callconv(.winapi) abi.HRESULT,
    Append: *const fn (*anyopaque, gen.TextRange) callconv(.winapi) abi.HRESULT,
    RemoveAtEnd: *const fn (*anyopaque) callconv(.winapi) abi.HRESULT,
    Clear: *const fn (*anyopaque) callconv(.winapi) abi.HRESULT,
};

const IVectorTextRange = abi.ComPtr(IVectorTextRangeVtbl);

fn colorOf(argb: u32) gen.Color {
    return .{
        .A = @truncate(argb >> 24),
        .R = @truncate(argb >> 16),
        .G = @truncate(argb >> 8),
        .B = @truncate(argb),
    };
}

fn solidBrush(argb: u32) !*anyopaque {
    var cid = try hstring.HString.initUtf8(a, gen.class_id_SolidColorBrush);
    defer cid.deinit();
    var raw: *w.system.win_rt.IInspectable = undefined;
    try abi.checkWith(core.RoActivateInstance(cid.handle, &raw), gen.class_id_SolidColorBrush);
    const obj: *anyopaque = @ptrCast(raw);
    var brush = try queryInterface(obj, &gen.IID_ISolidColorBrush, gen.ISolidColorBrush_Vtbl);
    defer brush.deinit();
    try abi.check(brush.vtbl.put_Color(brush.ptr, colorOf(argb)));
    return obj;
}

fn createHighlighter() !*anyopaque {
    var cid = try hstring.HString.initUtf8(a, gen.class_id_TextHighlighter);
    defer cid.deinit();
    var raw: *anyopaque = undefined;
    try abi.checkWith(core.RoGetActivationFactory(cid.handle, &gen.IID_ITextHighlighterFactory, &raw), gen.class_id_TextHighlighter);
    var factory = abi.ComPtr(gen.ITextHighlighterFactory_Vtbl).init(raw, abi.currentThreadId());
    defer factory.deinit();
    var inner: ?*anyopaque = null;
    var instance: ?*anyopaque = null;
    try abi.check(factory.vtbl.CreateInstance(factory.ptr, null, @ptrCast(&inner), &instance));
    return instance.?;
}

pub fn apply(ref: *ir.RefSlot, start: i32, length: i32, background_argb: u32) !void {
    const obj = ref.obj orelse return;
    var rtb = queryInterface(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl) catch null;
    defer if (rtb) |*p| p.deinit();

    var raw_list: ?*anyopaque = null;
    if (rtb) |*p| {
        try abi.check(p.vtbl.get_TextHighlighters(p.ptr, &raw_list));
    } else {
        var tb = try queryInterface(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl);
        defer tb.deinit();
        try abi.check(tb.vtbl.get_TextHighlighters(tb.ptr, &raw_list));
    }
    const list_obj = raw_list orelse return;
    var list = collections.fromOpaque(list_obj);
    defer list.deinit();

    const highlighter = try createHighlighter();
    defer comRelease(highlighter);
    var hl = try queryInterface(highlighter, &gen.IID_ITextHighlighter, gen.ITextHighlighter_Vtbl);
    defer hl.deinit();

    const brush = try solidBrush(background_argb);
    defer comRelease(brush);
    try abi.check(hl.vtbl.put_Background(hl.ptr, brush));

    var raw_ranges: ?*anyopaque = null;
    try abi.check(hl.vtbl.get_Ranges(hl.ptr, &raw_ranges));
    var ranges = IVectorTextRange.init(raw_ranges orelse return error.NoTextRanges, abi.currentThreadId());
    defer ranges.deinit();
    try abi.check(ranges.vtbl.Append(ranges.ptr, .{ .StartIndex = start, .Length = length }));

    try abi.check(list.vtbl.Clear(list.ptr));
    try abi.check(list.vtbl.Append(list.ptr, highlighter));
}

test "TextRange is an {i32,i32} value struct appended by value" {
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(gen.TextRange));
    try std.testing.expectEqual(@as(usize, 13 * @sizeOf(usize)), @offsetOf(IVectorTextRangeVtbl, "Append"));
}

test "public TextHighlighter bridge compiles under a real reference" {
    try std.testing.expect(@intFromPtr(&apply) != 0);
}

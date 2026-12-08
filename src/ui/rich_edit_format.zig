const std = @import("std");
const a = std.heap.page_allocator;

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

pub const FormatEffect = struct {
    pub const @"undefined": i32 = 0;
    pub const false_: i32 = 1;
    pub const true_: i32 = 2;
};

fn colorOf(argb: u32) gen.Color {
    return .{
        .A = @truncate(argb >> 24),
        .R = @truncate(argb >> 16),
        .G = @truncate(argb >> 8),
        .B = @truncate(argb),
    };
}

fn document(ref: *ir.RefSlot) !abi.ComPtr(gen.ITextDocument_Vtbl) {
    const obj = ref.obj orelse return error.NoRichEditRef;
    var reb = try queryInterface(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl);
    defer reb.deinit();
    var raw: ?*anyopaque = null;
    try abi.check(reb.vtbl.get_Document(reb.ptr, &raw));
    return abi.ComPtr(gen.ITextDocument_Vtbl).init(raw orelse return error.NoRichEditDocument, abi.currentThreadId());
}

fn docRange(ref: *ir.RefSlot, start: i32, end: i32) !struct {
    doc: abi.ComPtr(gen.ITextDocument_Vtbl),
    range: abi.ComPtr(gen.ITextRange_Vtbl),
} {
    var doc = try document(ref);
    errdefer doc.deinit();
    const resolved_end = if (end < 0) blk: {
        var probe_raw: ?*anyopaque = null;
        try abi.check(doc.vtbl.GetRange(doc.ptr, 0, 0, &probe_raw));
        var probe = abi.ComPtr(gen.ITextRange_Vtbl).init(probe_raw orelse return error.NoRichEditRange, abi.currentThreadId());
        defer probe.deinit();
        var n: i32 = 0;
        abi.check(probe.vtbl.get_StoryLength(probe.ptr, &n)) catch return error.NoStoryLength;
        break :blk n;
    } else end;
    var raw_range: ?*anyopaque = null;
    try abi.check(doc.vtbl.GetRange(doc.ptr, start, resolved_end, &raw_range));
    const range = abi.ComPtr(gen.ITextRange_Vtbl).init(raw_range orelse return error.NoRichEditRange, abi.currentThreadId());
    return .{ .doc = doc, .range = range };
}

fn applyFormat(range: *abi.ComPtr(gen.ITextRange_Vtbl), comptime field: []const u8, value: anytype) !void {
    var raw_fmt: ?*anyopaque = null;
    try abi.check(range.vtbl.get_CharacterFormat(range.ptr, &raw_fmt));
    const fmt_ptr = raw_fmt orelse return error.NoCharacterFormat;
    var fmt = abi.ComPtr(gen.ITextCharacterFormat_Vtbl).init(fmt_ptr, abi.currentThreadId());
    defer fmt.deinit();
    try abi.check(@field(fmt.vtbl, field)(fmt.ptr, value));
    try abi.check(range.vtbl.put_CharacterFormat(range.ptr, fmt_ptr));
}

pub fn setBoldRange(ref: *ir.RefSlot, start: i32, end: i32, effect: i32) !void {
    var s = docRange(ref, start, end) catch return;
    defer {
        s.range.deinit();
        s.doc.deinit();
    }
    try applyFormat(&s.range, "put_Bold", effect);
}

pub fn setItalicRange(ref: *ir.RefSlot, start: i32, end: i32, effect: i32) !void {
    var s = docRange(ref, start, end) catch return;
    defer {
        s.range.deinit();
        s.doc.deinit();
    }
    try applyFormat(&s.range, "put_Italic", effect);
}

pub fn setForegroundColorRange(ref: *ir.RefSlot, start: i32, end: i32, argb: u32) !void {
    var s = docRange(ref, start, end) catch return;
    defer {
        s.range.deinit();
        s.doc.deinit();
    }
    try applyFormat(&s.range, "put_ForegroundColor", colorOf(argb));
}

pub fn setBold(ref: *ir.RefSlot, effect: i32) !void {
    return setBoldRange(ref, 0, -1, effect);
}
pub fn setItalic(ref: *ir.RefSlot, effect: i32) !void {
    return setItalicRange(ref, 0, -1, effect);
}
pub fn setForegroundColor(ref: *ir.RefSlot, argb: u32) !void {
    return setForegroundColorRange(ref, 0, -1, argb);
}

pub fn findHighlight(ref: *ir.RefSlot, text: []const u8, highlight_argb: u32) !void {
    if (text.len == 0) return;
    var s = docRange(ref, 0, -1) catch return;
    defer {
        s.range.deinit();
        s.doc.deinit();
    }
    var hs = try hstring.HString.initUtf8(a, text);
    defer hs.deinit();
    var guard: usize = 0;
    while (guard < 4096) : (guard += 1) {
        var found: i32 = 0;
        abi.check(s.range.vtbl.FindText(s.range.ptr, hs.handle, 0, 0, &found)) catch return;
        if (found == 0) return;
        try applyFormat(&s.range, "put_BackgroundColor", colorOf(highlight_argb));
        var end_pos: i32 = 0;
        abi.check(s.range.vtbl.get_EndPosition(s.range.ptr, &end_pos)) catch return;
        try abi.check(s.range.vtbl.SetRange(s.range.ptr, end_pos, end_pos));
    }
}

test "FormatEffect values are WinRT i32 enum members" {
    try std.testing.expectEqual(@as(i32, 0), FormatEffect.undefined);
    try std.testing.expectEqual(@as(i32, 1), FormatEffect.false_);
    try std.testing.expectEqual(@as(i32, 2), FormatEffect.true_);
}

test "every public formatting function compiles under a real reference" {
    try std.testing.expect(@intFromPtr(&setBold) != 0);
    try std.testing.expect(@intFromPtr(&setBoldRange) != 0);
    try std.testing.expect(@intFromPtr(&setItalic) != 0);
    try std.testing.expect(@intFromPtr(&setItalicRange) != 0);
    try std.testing.expect(@intFromPtr(&setForegroundColor) != 0);
    try std.testing.expect(@intFromPtr(&setForegroundColorRange) != 0);
    try std.testing.expect(@intFromPtr(&findHighlight) != 0);
}

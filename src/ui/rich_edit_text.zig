const std = @import("std");
const a = std.heap.page_allocator;

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const log = @import("zig_winrt").log;

const ir = @import("ir.zig");

fn step(what: []const u8, hr: abi.HRESULT) !void {
    abi.check(hr) catch |e| {
        log.err("rich_edit_text: {s} = 0x{X:0>8} ({s})\n", .{ what, abi.hrBits(hr), @errorName(e) });
        return e;
    };
}

fn queryInterface(
    obj: *anyopaque,
    iid: *const abi.Guid,
    comptime V: type,
) !abi.ComPtr(V) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try step("QueryInterface", base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(V).init(out, abi.currentThreadId());
}

const Document = struct {
    range: abi.ComPtr(gen.ITextRange_Vtbl),
    doc: abi.ComPtr(gen.ITextDocument_Vtbl),

    fn deinit(self: *Document) void {
        self.range.deinit();
        self.doc.deinit();
    }
};

fn documentRange(obj: ?*anyopaque, end: i32) !Document {
    const raw = obj orelse return error.NoRichEditBox;
    var reb = try queryInterface(raw, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl);
    defer reb.deinit();
    var doc_raw: ?*anyopaque = null;
    try step("IRichEditBox.get_Document", reb.vtbl.get_Document(reb.ptr, &doc_raw));
    var doc = abi.ComPtr(gen.ITextDocument_Vtbl).init(
        doc_raw orelse return error.RichEditDocumentMissing,
        abi.currentThreadId(),
    );
    errdefer doc.deinit();
    var range_raw: ?*anyopaque = null;
    try step("ITextDocument.GetRange", doc.vtbl.GetRange(doc.ptr, 0, end, &range_raw));
    return .{
        .doc = doc,
        .range = abi.ComPtr(gen.ITextRange_Vtbl).init(
            range_raw orelse return error.RichEditSelectionMissing,
            abi.currentThreadId(),
        ),
    };
}

fn getDocument(obj: ?*anyopaque) !abi.ComPtr(gen.ITextDocument_Vtbl) {
    const raw = obj orelse return error.NoRichEditBox;
    var reb = try queryInterface(raw, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl);
    defer reb.deinit();
    var doc_raw: ?*anyopaque = null;
    try step("IRichEditBox.get_Document", reb.vtbl.get_Document(reb.ptr, &doc_raw));
    return abi.ComPtr(gen.ITextDocument_Vtbl).init(
        doc_raw orelse return error.RichEditDocumentMissing,
        abi.currentThreadId(),
    );
}

fn toColor(argb: u32) gen.Color {
    return .{
        .A = @truncate(argb >> 24),
        .R = @truncate(argb >> 16),
        .G = @truncate(argb >> 8),
        .B = @truncate(argb),
    };
}

fn applyRangeColor(range: *abi.ComPtr(gen.ITextRange_Vtbl), argb: u32) void {
    var raw_fmt: ?*anyopaque = null;
    abi.check(range.vtbl.get_CharacterFormat(range.ptr, &raw_fmt)) catch |e| {
        log.err("rich_edit_text: get_CharacterFormat failed: {s}\n", .{@errorName(e)});
        return;
    };
    const fmt_ptr = raw_fmt orelse return;
    var fmt = abi.ComPtr(gen.ITextCharacterFormat_Vtbl).init(fmt_ptr, abi.currentThreadId());
    defer fmt.deinit();
    const want = toColor(argb);
    abi.check(fmt.vtbl.put_ForegroundColor(fmt.ptr, want)) catch |e| {
        log.err("rich_edit_text: put_ForegroundColor failed: {s}\n", .{@errorName(e)});
        return;
    };
    abi.check(range.vtbl.put_CharacterFormat(range.ptr, fmt_ptr)) catch |e| {
        log.err("rich_edit_text: put_CharacterFormat failed: {s}\n", .{@errorName(e)});
    };
}

pub fn setDocumentText(obj: ?*anyopaque, text: []const u8) void {
    var doc = getDocument(obj) catch |e| {
        log.err("rich_edit_text: setDocumentText: {s}\n", .{@errorName(e)});
        return;
    };
    defer doc.deinit();
    var hs = hstring.HString.initUtf8(a, text) catch return;
    defer hs.deinit();
    abi.check(doc.vtbl.SetText(doc.ptr, gen.TextSetOptions.None, hs.handle)) catch |e| {
        log.err("rich_edit_text: SetText failed: {s} hr=0x{X:0>8}\n", .{ @errorName(e), abi.lastHresult() });
    };
}

pub fn fillDocumentText(obj: ?*anyopaque, text: []const u8, argb: u32) void {
    var doc = getDocument(obj) catch |e| {
        log.err("rich_edit_text: fillDocumentText: {s}\n", .{@errorName(e)});
        return;
    };
    defer doc.deinit();
    var hs = hstring.HString.initUtf8(a, text) catch return;
    defer hs.deinit();
    abi.check(doc.vtbl.SetText(doc.ptr, gen.TextSetOptions.None, hs.handle)) catch |e| {
        log.err("rich_edit_text: SetText failed: {s} hr=0x{X:0>8}\n", .{ @errorName(e), abi.lastHresult() });
        return;
    };
    var raw_range: ?*anyopaque = null;
    const end: i32 = @intCast(text.len);
    abi.check(doc.vtbl.GetRange(doc.ptr, 0, end, &raw_range)) catch |e| {
        log.err("rich_edit_text: GetRange failed: {s}\n", .{@errorName(e)});
        return;
    };
    var range = abi.ComPtr(gen.ITextRange_Vtbl).init(
        raw_range orelse return,
        abi.currentThreadId(),
    );
    defer range.deinit();
    applyRangeColor(&range, argb);
}

pub fn setSelectionColor(obj: ?*anyopaque, argb: u32, end: i32) void {
    var d = documentRange(obj, end) catch |e| {
        log.err("rich_edit_text: setSelectionColor: {s}\n", .{@errorName(e)});
        return;
    };
    defer d.deinit();
    applyRangeColor(&d.range, argb);
}

pub fn reapplyColorIfNeeded(obj: ?*anyopaque, argb: u32, end: i32) void {
    var d = documentRange(obj, end) catch return;
    defer d.deinit();
    var raw_fmt: ?*anyopaque = null;
    abi.check(d.range.vtbl.get_CharacterFormat(d.range.ptr, &raw_fmt)) catch return;
    var fmt = abi.ComPtr(gen.ITextCharacterFormat_Vtbl).init(raw_fmt orelse return, abi.currentThreadId());
    defer fmt.deinit();
    var current: gen.Color = undefined;
    abi.check(fmt.vtbl.get_ForegroundColor(fmt.ptr, &current)) catch return;
    const want = toColor(argb);
    if (current.A == want.A and current.R == want.R and current.G == want.G and current.B == want.B) return;
    applyRangeColor(&d.range, argb);
}

var rtf_editor_slot: ?*ir.RefSlot = null;

pub fn setRtfEditorSlot(slot: *ir.RefSlot) void {
    rtf_editor_slot = slot;
}

pub fn getRtfText() ?[]const u8 {
    var doc = getDocument(if (rtf_editor_slot) |s| s.obj else null) catch return null;
    defer doc.deinit();
    var out_hs: ?abi.HSTRING = null;
    abi.check(doc.vtbl.GetText(doc.ptr, gen.TextGetOptions.FormatRtf, @ptrCast(&out_hs))) catch return null;
    const handle = out_hs orelse return null;
    var hs = hstring.HString{ .handle = handle };
    defer hs.deinit();
    return hs.toUtf8(a) catch null;
}

pub fn setRtfText(text: []const u8) bool {
    var doc = getDocument(if (rtf_editor_slot) |s| s.obj else null) catch return false;
    defer doc.deinit();
    var hs = hstring.HString.initUtf8(a, text) catch return false;
    defer hs.deinit();
    abi.check(doc.vtbl.SetText(doc.ptr, gen.TextSetOptions.FormatRtf, hs.handle)) catch return false;
    return true;
}

test "ITextDocument.SetText sits at the WinMD slot 31" {
    try std.testing.expectEqual(@as(usize, 31 * @sizeOf(usize)), @offsetOf(gen.ITextDocument_Vtbl, "SetText"));
    try std.testing.expectEqual(@as(usize, 23 * @sizeOf(usize)), @offsetOf(gen.ITextDocument_Vtbl, "GetRange"));
}

test "FormatRtf option values are the native 8192 flags" {
    try std.testing.expectEqual(@as(i32, 8192), gen.TextSetOptions.FormatRtf);
    try std.testing.expectEqual(@as(i32, 8192), gen.TextGetOptions.FormatRtf);
    try std.testing.expectEqual(@as(i32, 0), gen.TextSetOptions.None);
}

test "ARGB to Color conversion preserves every channel" {
    const c = toColor(0xFF336699);
    try std.testing.expectEqual(@as(u8, 0xFF), c.A);
    try std.testing.expectEqual(@as(u8, 0x33), c.R);
    try std.testing.expectEqual(@as(u8, 0x66), c.G);
    try std.testing.expectEqual(@as(u8, 0x99), c.B);
}

test "native entry points soft-fail on a null element" {
    setDocumentText(null, "x");
    fillDocumentText(null, "x", 0xFF000000);
    setSelectionColor(null, 0xFF000000, 1);
    reapplyColorIfNeeded(null, 0xFF000000, 1);
    const saved = rtf_editor_slot;
    defer rtf_editor_slot = saved;
    rtf_editor_slot = null;
    try std.testing.expect(getRtfText() == null);
    try std.testing.expect(!setRtfText("x"));
}

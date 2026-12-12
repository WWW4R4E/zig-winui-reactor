const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const string_vector = @import("zig_winrt").string_vector;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

const collections = @import("../winrt/gen_collections.zig");

pub const TEXT_CAPACITY: usize = 256;

pub const Text = struct {
    buf: [TEXT_CAPACITY]u8 = undefined,
    len: usize = 0,
    truncated: bool = false,

    pub fn slice(self: *const Text) []const u8 {
        return self.buf[0..self.len];
    }

    pub fn fromSlice(s: []const u8) Text {
        var out = Text{};
        const n = @min(s.len, TEXT_CAPACITY);
        out.truncated = n < s.len;
        if (n < s.len) {
            var end = n;
            while (end > 0 and (s[end] & 0xC0) == 0x80) end -= 1;
            @memcpy(out.buf[0..end], s[0..end]);
            out.len = end;
            return out;
        }
        @memcpy(out.buf[0..n], s[0..n]);
        out.len = n;
        return out;
    }
};

pub fn textOf(sender: ?*anyopaque) Text {
    var out = Text{};
    out.len = copyTextWithFlag(sender, &out.buf, &out.truncated);
    return out;
}

pub fn copyText(sender: ?*anyopaque, buf: []u8) usize {
    return copyTextWithFlag(sender, buf, null);
}

pub fn copyTextWithFlag(sender: ?*anyopaque, buf: []u8, truncated: ?*bool) usize {
    if (truncated) |t| t.* = false;
    const obj = sender orelse return 0;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: ?*anyopaque = null;
    var handle: ?abi.HSTRING = null;
    if (abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_ITextBox, @ptrCast(&raw)))) |_| {
        var tb = abi.ComPtr(gen.ITextBox_Vtbl).init(raw.?, abi.currentThreadId());
        defer tb.deinit();
        abi.check(tb.vtbl.get_Text(tb.ptr, &handle)) catch return 0;
    } else |_| {
        abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IAutoSuggestBox, @ptrCast(&raw))) catch return 0;
        var asb = abi.ComPtr(gen.IAutoSuggestBox_Vtbl).init(raw.?, abi.currentThreadId());
        defer asb.deinit();
        abi.check(asb.vtbl.get_Text(asb.ptr, &handle)) catch return 0;
    }
    var hs = hstring.HString{ .handle = handle };
    defer hs.deinit();
    const wide = hs.wide() orelse return 0;
    if (truncated) |t| t.* = hstring.utf16ToUtf8Len(wide) > buf.len;
    return hstring.utf16ToUtf8Buf(buf, wide);
}

pub const OwnedText = struct {
    buf: []u8 = &.{},

    pub fn slice(self: *const OwnedText) []const u8 {
        return self.buf;
    }

    pub fn deinit(self: *OwnedText, allocator: std.mem.Allocator) void {
        if (self.buf.len != 0) allocator.free(self.buf);
        self.* = .{};
    }
};

pub fn ownedTextFromUtf8(allocator: std.mem.Allocator, utf8: []const u8) !OwnedText {
    if (utf8.len == 0) return OwnedText{};
    const buf = try allocator.alloc(u8, utf8.len);
    errdefer allocator.free(buf);
    @memcpy(buf, utf8);
    return OwnedText{ .buf = buf };
}

pub fn ownedTextOf(allocator: std.mem.Allocator, sender: ?*anyopaque) !OwnedText {
    const obj = sender orelse return OwnedText{};
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: ?*anyopaque = null;
    var handle: ?abi.HSTRING = null;
    defer if (handle) |h| {
        var owned_handle = hstring.HString{ .handle = h };
        owned_handle.deinit();
    };

    if (abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_ITextBox, @ptrCast(&raw)))) |_| {
        var tb = abi.ComPtr(gen.ITextBox_Vtbl).init(raw.?, abi.currentThreadId());
        defer tb.deinit();
        try abi.check(tb.vtbl.get_Text(tb.ptr, &handle));
    } else |_| {
        try abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IAutoSuggestBox, @ptrCast(&raw)));
        var asb = abi.ComPtr(gen.IAutoSuggestBox_Vtbl).init(raw.?, abi.currentThreadId());
        defer asb.deinit();
        try abi.check(asb.vtbl.get_Text(asb.ptr, &handle));
    }
    const view = hstring.HString{ .handle = handle };
    const wide = view.wide() orelse return OwnedText{};
    const utf8_len = hstring.utf16ToUtf8Len(wide);
    if (utf8_len == 0) return OwnedText{};
    const buf = try allocator.alloc(u8, utf8_len);
    errdefer allocator.free(buf);
    const written = hstring.utf16ToUtf8Buf(buf, wide);
    return OwnedText{ .buf = buf[0..written] };
}

pub fn richEditTextOf(sender: ?*anyopaque, buf: []u8, truncated: ?*bool) usize {
    const obj = sender orelse return 0;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw_reb: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IRichEditBox, &raw_reb)) catch return 0;
    var reb = abi.ComPtr(gen.IRichEditBox_Vtbl).init(raw_reb, abi.currentThreadId());
    defer reb.deinit();
    var raw_doc: ?*anyopaque = null;
    abi.check(reb.vtbl.get_Document(reb.ptr, &raw_doc)) catch return 0;
    const doc_obj = raw_doc orelse return 0;
    var doc = abi.ComPtr(gen.ITextDocument_Vtbl).init(doc_obj, abi.currentThreadId());
    defer doc.deinit();
    var out_hs: ?abi.HSTRING = null;
    abi.check(doc.vtbl.GetText(doc.ptr, gen.TextGetOptions.None, @ptrCast(&out_hs))) catch return 0;
    var hs = hstring.HString{ .handle = out_hs orelse return 0 };
    defer hs.deinit();
    const wide = hs.wide() orelse return 0;
    if (truncated) |t| t.* = hstring.utf16ToUtf8Len(wide) > buf.len;
    return hstring.utf16ToUtf8Buf(buf, wide);
}

pub fn richEditMathOf(sender: ?*anyopaque, buf: []u8, truncated: ?*bool) usize {
    const obj = sender orelse return 0;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw_reb: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IRichEditBox, &raw_reb)) catch return 0;
    var reb = abi.ComPtr(gen.IRichEditBox_Vtbl).init(raw_reb, abi.currentThreadId());
    defer reb.deinit();
    var raw_doc: ?*anyopaque = null;
    abi.check(reb.vtbl.get_Document(reb.ptr, &raw_doc)) catch return 0;
    const doc_obj = raw_doc orelse return 0;
    var doc = abi.ComPtr(gen.ITextDocument_Vtbl).init(doc_obj, abi.currentThreadId());
    defer doc.deinit();
    var raw2: *anyopaque = undefined;
    abi.check(doc.vtbl.base.base.QueryInterface(doc.ptr, &gen.IID_ITextDocument2, &raw2)) catch return 0;
    var doc2 = abi.ComPtr(gen.ITextDocument2_Vtbl).init(raw2, abi.currentThreadId());
    defer doc2.deinit();
    var out_hs: ?abi.HSTRING = null;
    abi.check(doc2.vtbl.GetMathML(doc2.ptr, @ptrCast(&out_hs))) catch return 0;
    var hs = hstring.HString{ .handle = out_hs orelse return 0 };
    defer hs.deinit();
    const wide = hs.wide() orelse return 0;
    if (truncated) |t| t.* = hstring.utf16ToUtf8Len(wide) > buf.len;
    return hstring.utf16ToUtf8Buf(buf, wide);
}

test "richEditMathOf links: ITextDocument2 QI path compiles under real reference" {
    const f = richEditMathOf;
    try std.testing.expect(@intFromPtr(&f) != 0);
}

pub fn passwordOf(sender: ?*anyopaque, buf: []u8, truncated: ?*bool) usize {
    const obj = sender orelse return 0;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IPasswordBox, &raw)) catch return 0;
    var pb = abi.ComPtr(gen.IPasswordBox_Vtbl).init(raw, abi.currentThreadId());
    defer pb.deinit();
    var out_hs: ?abi.HSTRING = null;
    abi.check(pb.vtbl.get_Password(pb.ptr, &out_hs)) catch return 0;
    var hs = hstring.HString{ .handle = out_hs orelse return 0 };
    defer hs.deinit();
    const wide = hs.wide() orelse return 0;
    if (truncated) |t| t.* = hstring.utf16ToUtf8Len(wide) > buf.len;
    return hstring.utf16ToUtf8Buf(buf, wide);
}

pub fn numberBoxValueOf(sender: ?*anyopaque) f64 {
    const obj = sender orelse return 0;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_INumberBox, &raw)) catch return 0;
    var nb = abi.ComPtr(gen.INumberBox_Vtbl).init(raw, abi.currentThreadId());
    defer nb.deinit();
    var v: f64 = 0;
    abi.check(nb.vtbl.get_Value(nb.ptr, &v)) catch return 0;
    return v;
}

pub fn scrollViewerZoomFactorOf(sender: ?*anyopaque) f32 {
    const obj = sender orelse return 0;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IScrollViewer, &raw)) catch return 0;
    var sv = abi.ComPtr(gen.IScrollViewer_Vtbl).init(raw, abi.currentThreadId());
    defer sv.deinit();
    var v: f32 = 0;
    abi.check(sv.vtbl.get_ZoomFactor(sv.ptr, &v)) catch return 0;
    return v;
}

test "scrollViewerZoomFactorOf reads f32 snapshot + soft-skips null/foreign senders (negative)" {
    const ZoomSv = extern struct {
        vtbl: *const gen.IScrollViewer_Vtbl,
        zoom: f32 = 1.75,
        get_calls: usize = 0,

        fn addRef(_: *anyopaque) callconv(.winapi) u32 {
            return 2;
        }
        fn release(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
        fn query(p: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            out.* = p;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
        fn getZoom(p: *anyopaque, out: *f32) callconv(.winapi) abi.HRESULT {
            const self: *@This() = @ptrCast(@alignCast(p));
            self.get_calls += 1;
            out.* = self.zoom;
            return abi.hrFromBits(abi.S_OK);
        }
    };
    const ZoomRoot = extern struct {
        vtbl: *const abi.IInspectable_Vtbl,
        sv: ?*anyopaque = null,

        fn addRef(_: *anyopaque) callconv(.winapi) u32 {
            return 2;
        }
        fn release(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
        fn query(p: *anyopaque, iid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            const self: *@This() = @ptrCast(@alignCast(p));
            if (std.mem.eql(u8, std.mem.asBytes(iid), std.mem.asBytes(&gen.IID_IScrollViewer))) {
                if (self.sv) |sv| {
                    out.* = sv;
                    return abi.hrFromBits(abi.S_OK);
                }
            }
            out.* = p;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
    };

    try std.testing.expectEqual(@as(f32, 0), scrollViewerZoomFactorOf(null));

    var sv_vtbl: gen.IScrollViewer_Vtbl = undefined;
    sv_vtbl.base = .{
        .base = .{ .QueryInterface = ZoomSv.query, .AddRef = ZoomSv.addRef, .Release = ZoomSv.release },
        .GetIids = undefined,
        .GetRuntimeClassName = undefined,
        .GetTrustLevel = undefined,
    };
    sv_vtbl.get_ZoomFactor = ZoomSv.getZoom;
    var sv: ZoomSv = .{ .vtbl = &sv_vtbl, .zoom = 1.75 };

    var root_vtbl: abi.IInspectable_Vtbl = .{
        .base = .{ .QueryInterface = ZoomRoot.query, .AddRef = ZoomRoot.addRef, .Release = ZoomRoot.release },
        .GetIids = undefined,
        .GetRuntimeClassName = undefined,
        .GetTrustLevel = undefined,
    };
    var root: ZoomRoot = .{ .vtbl = &root_vtbl, .sv = @ptrCast(&sv) };

    try std.testing.expectEqual(@as(f32, 1.75), scrollViewerZoomFactorOf(@ptrCast(&root)));
    try std.testing.expectEqual(@as(usize, 1), sv.get_calls);

    var foreign: ZoomRoot = .{ .vtbl = &root_vtbl, .sv = null };
    try std.testing.expectEqual(@as(f32, 0), scrollViewerZoomFactorOf(@ptrCast(&foreign)));
    try std.testing.expectEqual(@as(usize, 1), sv.get_calls);
}

test "scalar readers snapshot values and soft-skip null/foreign senders (negative)" {
    const Root = extern struct {
        vtbl: *const abi.IInspectable_Vtbl,
        iface: ?*anyopaque = null,
        iid: abi.Guid = undefined,

        fn addRef(_: *anyopaque) callconv(.winapi) u32 {
            return 2;
        }
        fn release(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
        fn query(p: *anyopaque, id: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            const self: *@This() = @ptrCast(@alignCast(p));
            if (self.iface) |f| {
                if (std.mem.eql(u8, std.mem.asBytes(id), std.mem.asBytes(&self.iid))) {
                    out.* = f;
                    return abi.hrFromBits(abi.S_OK);
                }
            }
            out.* = p;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
    };
    const IUnknownFns = struct {
        fn addRef(_: *anyopaque) callconv(.winapi) u32 {
            return 2;
        }
        fn release(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
        fn query(_: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            out.* = undefined;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
    };
    const base_iunk = abi.IUnknown_Vtbl{
        .QueryInterface = IUnknownFns.query,
        .AddRef = IUnknownFns.addRef,
        .Release = IUnknownFns.release,
    };
    const base_inspectable = abi.IInspectable_Vtbl{
        .base = base_iunk,
        .GetIids = undefined,
        .GetRuntimeClassName = undefined,
        .GetTrustLevel = undefined,
    };

    const Fe = extern struct {
        vtbl: *const gen.IFrameworkElement_Vtbl,
        width: f64,
        fn get(p: *anyopaque, out: *f64) callconv(.winapi) abi.HRESULT {
            const self: *@This() = @ptrCast(@alignCast(p));
            out.* = self.width;
            return abi.hrFromBits(abi.S_OK);
        }
    };
    var fe_vtbl: gen.IFrameworkElement_Vtbl = undefined;
    fe_vtbl.base = base_inspectable;
    fe_vtbl.get_ActualWidth = Fe.get;
    var fe: Fe = .{ .vtbl = &fe_vtbl, .width = 360.5 };

    const Sv = extern struct {
        vtbl: *const gen.IScrollView_Vtbl,
        offset: f64,
        viewport_width: f64,
        viewport_height: f64,
        scrollable_width: f64,
        scrollable_height: f64,
        fn get(p: *anyopaque, out: *f64) callconv(.winapi) abi.HRESULT {
            const self: *@This() = @ptrCast(@alignCast(p));
            out.* = self.offset;
            return abi.hrFromBits(abi.S_OK);
        }
        fn getViewportWidth(p: *anyopaque, out: *f64) callconv(.winapi) abi.HRESULT {
            const self: *@This() = @ptrCast(@alignCast(p));
            out.* = self.viewport_width;
            return abi.hrFromBits(abi.S_OK);
        }
        fn getViewportHeight(p: *anyopaque, out: *f64) callconv(.winapi) abi.HRESULT {
            const self: *@This() = @ptrCast(@alignCast(p));
            out.* = self.viewport_height;
            return abi.hrFromBits(abi.S_OK);
        }
        fn getScrollableWidth(p: *anyopaque, out: *f64) callconv(.winapi) abi.HRESULT {
            const self: *@This() = @ptrCast(@alignCast(p));
            out.* = self.scrollable_width;
            return abi.hrFromBits(abi.S_OK);
        }
        fn getScrollableHeight(p: *anyopaque, out: *f64) callconv(.winapi) abi.HRESULT {
            const self: *@This() = @ptrCast(@alignCast(p));
            out.* = self.scrollable_height;
            return abi.hrFromBits(abi.S_OK);
        }
    };
    var sv_vtbl: gen.IScrollView_Vtbl = undefined;
    sv_vtbl.base = base_inspectable;
    sv_vtbl.get_HorizontalOffset = Sv.get;
    sv_vtbl.get_ViewportWidth = Sv.getViewportWidth;
    sv_vtbl.get_ViewportHeight = Sv.getViewportHeight;
    sv_vtbl.get_ScrollableWidth = Sv.getScrollableWidth;
    sv_vtbl.get_ScrollableHeight = Sv.getScrollableHeight;
    var sv: Sv = .{
        .vtbl = &sv_vtbl,
        .offset = 128.25,
        .viewport_width = 640.0,
        .viewport_height = 480.0,
        .scrollable_width = 1024.0,
        .scrollable_height = 768.0,
    };

    const Sz = extern struct {
        vtbl: *const gen.IScrollViewer_Vtbl,
        min: f32,
        max: f32,
        fn getMin(p: *anyopaque, out: *f32) callconv(.winapi) abi.HRESULT {
            const self: *@This() = @ptrCast(@alignCast(p));
            out.* = self.min;
            return abi.hrFromBits(abi.S_OK);
        }
    };
    var sz_vtbl: gen.IScrollViewer_Vtbl = undefined;
    sz_vtbl.base = base_inspectable;
    sz_vtbl.get_MinZoomFactor = Sz.getMin;
    var sz: Sz = .{ .vtbl = &sz_vtbl, .min = 0.5, .max = 4.0 };
    const SzMax = extern struct {
        vtbl: *const gen.IScrollViewer_Vtbl,
        min: f32,
        max: f32,
        fn get(p: *anyopaque, out: *f32) callconv(.winapi) abi.HRESULT {
            const self: *@This() = @ptrCast(@alignCast(p));
            out.* = self.max;
            return abi.hrFromBits(abi.S_OK);
        }
    };
    var sz_max_vtbl: gen.IScrollViewer_Vtbl = undefined;
    sz_max_vtbl.base = base_inspectable;
    sz_max_vtbl.get_MaxZoomFactor = SzMax.get;
    var sz_max: SzMax = .{ .vtbl = &sz_max_vtbl, .min = 0.5, .max = 4.0 };

    const Args = extern struct {
        vtbl: *const gen.IScrollViewerViewChangedEventArgs_Vtbl,
        value: bool,
        fn get(p: *anyopaque, out: *bool) callconv(.winapi) abi.HRESULT {
            const self: *@This() = @ptrCast(@alignCast(p));
            out.* = self.value;
            return abi.hrFromBits(abi.S_OK);
        }
    };
    var args_vtbl: gen.IScrollViewerViewChangedEventArgs_Vtbl = undefined;
    args_vtbl.base = base_inspectable;
    args_vtbl.get_IsIntermediate = Args.get;
    var args: Args = .{ .vtbl = &args_vtbl, .value = true };

    const root_vtbl: abi.IInspectable_Vtbl = .{
        .base = .{ .QueryInterface = Root.query, .AddRef = Root.addRef, .Release = Root.release },
        .GetIids = undefined,
        .GetRuntimeClassName = undefined,
        .GetTrustLevel = undefined,
    };
    var r_fe: Root = .{ .vtbl = &root_vtbl, .iface = @ptrCast(&fe), .iid = gen.IID_IFrameworkElement };
    var r_sv: Root = .{ .vtbl = &root_vtbl, .iface = @ptrCast(&sv), .iid = gen.IID_IScrollView };
    var r_sz_min: Root = .{ .vtbl = &root_vtbl, .iface = @ptrCast(&sz), .iid = gen.IID_IScrollViewer };
    var r_sz_max: Root = .{ .vtbl = &root_vtbl, .iface = @ptrCast(&sz_max), .iid = gen.IID_IScrollViewer };
    var r_args: Root = .{ .vtbl = &root_vtbl, .iface = @ptrCast(&args), .iid = gen.IID_IScrollViewerViewChangedEventArgs };
    var r_foreign: Root = .{ .vtbl = &root_vtbl, .iface = null };

    try std.testing.expectEqual(@as(f64, 0), actualWidthOf(null));
    try std.testing.expectEqual(@as(f64, 0), scrollViewHorizontalOffsetOf(@ptrCast(&r_foreign)));
    try std.testing.expectEqual(@as(f64, 0), scrollViewViewportWidthOf(@ptrCast(&r_foreign)));
    try std.testing.expectEqual(@as(f64, 0), scrollViewViewportHeightOf(@ptrCast(&r_foreign)));
    try std.testing.expectEqual(@as(f64, 0), scrollViewScrollableWidthOf(@ptrCast(&r_foreign)));
    try std.testing.expectEqual(@as(f64, 0), scrollViewScrollableHeightOf(@ptrCast(&r_foreign)));
    try std.testing.expectEqual(@as(f32, 0), scrollViewerMinZoomFactorOf(@ptrCast(&r_foreign)));
    try std.testing.expectEqual(@as(f32, 0), scrollViewerMaxZoomFactorOf(null));
    try std.testing.expect(scrollViewerIsIntermediateOf(null) == null);
    try std.testing.expect(scrollViewerIsIntermediateOf(@ptrCast(&r_foreign)) == null);

    try std.testing.expectEqual(@as(f64, 360.5), actualWidthOf(@ptrCast(&r_fe)));
    try std.testing.expectEqual(@as(f64, 128.25), scrollViewHorizontalOffsetOf(@ptrCast(&r_sv)));
    try std.testing.expectEqual(@as(f64, 640.0), scrollViewViewportWidthOf(@ptrCast(&r_sv)));
    try std.testing.expectEqual(@as(f64, 480.0), scrollViewViewportHeightOf(@ptrCast(&r_sv)));
    try std.testing.expectEqual(@as(f64, 1024.0), scrollViewScrollableWidthOf(@ptrCast(&r_sv)));
    try std.testing.expectEqual(@as(f64, 768.0), scrollViewScrollableHeightOf(@ptrCast(&r_sv)));
    try std.testing.expectEqual(@as(f32, 0.5), scrollViewerMinZoomFactorOf(@ptrCast(&r_sz_min)));
    try std.testing.expectEqual(@as(f32, 4.0), scrollViewerMaxZoomFactorOf(@ptrCast(&r_sz_max)));
    try std.testing.expectEqual(@as(?bool, true), scrollViewerIsIntermediateOf(@ptrCast(&r_args)));
}

pub fn actualWidthOf(sender: ?*anyopaque) f64 {
    const obj = sender orelse return 0;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IFrameworkElement, &raw)) catch return 0;
    var fe = abi.ComPtr(gen.IFrameworkElement_Vtbl).init(raw, abi.currentThreadId());
    defer fe.deinit();
    var v: f64 = 0;
    abi.check(fe.vtbl.get_ActualWidth(fe.ptr, &v)) catch return 0;
    return v;
}

pub fn scrollViewerIsIntermediateOf(args: ?*anyopaque) ?bool {
    const obj = args orelse return null;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IScrollViewerViewChangedEventArgs, &raw)) catch return null;
    var ea = abi.ComPtr(gen.IScrollViewerViewChangedEventArgs_Vtbl).init(raw, abi.currentThreadId());
    defer ea.deinit();
    var v: bool = false;
    abi.check(ea.vtbl.get_IsIntermediate(ea.ptr, &v)) catch return null;
    return v;
}

pub fn scrollViewHorizontalOffsetOf(sender: ?*anyopaque) f64 {
    const obj = sender orelse return 0;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IScrollView, &raw)) catch return 0;
    var sv = abi.ComPtr(gen.IScrollView_Vtbl).init(raw, abi.currentThreadId());
    defer sv.deinit();
    var v: f64 = 0;
    abi.check(sv.vtbl.get_HorizontalOffset(sv.ptr, &v)) catch return 0;
    return v;
}

pub fn scrollViewViewportWidthOf(sender: ?*anyopaque) f64 {
    const obj = sender orelse return 0;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IScrollView, &raw)) catch return 0;
    var sv = abi.ComPtr(gen.IScrollView_Vtbl).init(raw, abi.currentThreadId());
    defer sv.deinit();
    var v: f64 = 0;
    abi.check(sv.vtbl.get_ViewportWidth(sv.ptr, &v)) catch return 0;
    return v;
}

pub fn scrollViewViewportHeightOf(sender: ?*anyopaque) f64 {
    const obj = sender orelse return 0;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IScrollView, &raw)) catch return 0;
    var sv = abi.ComPtr(gen.IScrollView_Vtbl).init(raw, abi.currentThreadId());
    defer sv.deinit();
    var v: f64 = 0;
    abi.check(sv.vtbl.get_ViewportHeight(sv.ptr, &v)) catch return 0;
    return v;
}

pub fn scrollViewScrollableWidthOf(sender: ?*anyopaque) f64 {
    const obj = sender orelse return 0;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IScrollView, &raw)) catch return 0;
    var sv = abi.ComPtr(gen.IScrollView_Vtbl).init(raw, abi.currentThreadId());
    defer sv.deinit();
    var v: f64 = 0;
    abi.check(sv.vtbl.get_ScrollableWidth(sv.ptr, &v)) catch return 0;
    return v;
}

pub fn scrollViewScrollableHeightOf(sender: ?*anyopaque) f64 {
    const obj = sender orelse return 0;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IScrollView, &raw)) catch return 0;
    var sv = abi.ComPtr(gen.IScrollView_Vtbl).init(raw, abi.currentThreadId());
    defer sv.deinit();
    var v: f64 = 0;
    abi.check(sv.vtbl.get_ScrollableHeight(sv.ptr, &v)) catch return 0;
    return v;
}

pub fn scrollViewerMinZoomFactorOf(sender: ?*anyopaque) f32 {
    const obj = sender orelse return 0;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IScrollViewer, &raw)) catch return 0;
    var sv = abi.ComPtr(gen.IScrollViewer_Vtbl).init(raw, abi.currentThreadId());
    defer sv.deinit();
    var v: f32 = 0;
    abi.check(sv.vtbl.get_MinZoomFactor(sv.ptr, &v)) catch return 0;
    return v;
}

pub fn scrollViewerMaxZoomFactorOf(sender: ?*anyopaque) f32 {
    const obj = sender orelse return 0;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IScrollViewer, &raw)) catch return 0;
    var sv = abi.ComPtr(gen.IScrollViewer_Vtbl).init(raw, abi.currentThreadId());
    defer sv.deinit();
    var v: f32 = 0;
    abi.check(sv.vtbl.get_MaxZoomFactor(sv.ptr, &v)) catch return 0;
    return v;
}

pub fn infoBarIsOpenOf(sender: ?*anyopaque) bool {
    const obj = sender orelse return false;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IInfoBar, &raw)) catch return false;
    var ib = abi.ComPtr(gen.IInfoBar_Vtbl).init(raw, abi.currentThreadId());
    defer ib.deinit();
    var v: bool = false;
    abi.check(ib.vtbl.get_IsOpen(ib.ptr, &v)) catch return false;
    return v;
}

pub fn isTextTrimmedOf(sender: ?*anyopaque) bool {
    const obj = sender orelse return false;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_ITextBlock, &raw)) catch return false;
    var tb = abi.ComPtr(gen.ITextBlock_Vtbl).init(raw, abi.currentThreadId());
    defer tb.deinit();
    var v: bool = false;
    abi.check(tb.vtbl.get_IsTextTrimmed(tb.ptr, &v)) catch return false;
    return v;
}

pub fn semanticZoomSourceIsZoomedInOf(args: ?*anyopaque) ?bool {
    const obj = args orelse return null;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_ISemanticZoomViewChangedEventArgs, &raw)) catch return null;
    var ea = abi.ComPtr(gen.ISemanticZoomViewChangedEventArgs_Vtbl).init(raw, abi.currentThreadId());
    defer ea.deinit();
    var v: bool = false;
    abi.check(ea.vtbl.get_IsSourceZoomedInView(ea.ptr, &v)) catch return null;
    return v;
}

test "semanticZoomSourceIsZoomedInOf soft-skips null and wrong-IID args (negative)" {
    try std.testing.expect(semanticZoomSourceIsZoomedInOf(null) == null);
    var vtbl: abi.IInspectable_Vtbl = .{
        .base = .{ .QueryInterface = CountProbe.noInterface, .AddRef = CountProbe.addRef, .Release = CountProbe.release },
        .GetIids = undefined,
        .GetRuntimeClassName = undefined,
        .GetTrustLevel = undefined,
    };
    var root = CountBareRoot{ .vtbl = &vtbl };
    try std.testing.expect(semanticZoomSourceIsZoomedInOf(@ptrCast(&root)) == null);
}

pub fn itemsRepeaterPreparedIndexOf(args: ?*anyopaque) i32 {
    const obj = args orelse return -1;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IItemsRepeaterElementPreparedEventArgs, &raw)) catch return -1;
    var ea = abi.ComPtr(gen.IItemsRepeaterElementPreparedEventArgs_Vtbl).init(raw, abi.currentThreadId());
    defer ea.deinit();
    var index: i32 = -1;
    abi.check(ea.vtbl.get_Index(ea.ptr, &index)) catch return -1;
    return index;
}

pub fn valueOf(sender: ?*anyopaque) f64 {
    const obj = sender orelse return 0;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    // NumberBox exposes Value on INumberBox (not IRangeBase). Read that first,
    // otherwise the spin buttons reset to minimum instead of stepping from the
    // currently displayed value.
    var nb_raw: *anyopaque = undefined;
    if (abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_INumberBox, &nb_raw))) |_| {
        var nb = abi.ComPtr(gen.INumberBox_Vtbl).init(nb_raw, abi.currentThreadId());
        defer nb.deinit();
        var nv: f64 = 0;
        if (abi.check(nb.vtbl.get_Value(nb.ptr, &nv))) |_| return nv else |_| {}
    } else |_| {}
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IRangeBase, &raw)) catch return 0;
    var rb = abi.ComPtr(gen.IRangeBase_Vtbl).init(raw, abi.currentThreadId());
    defer rb.deinit();
    var v: f64 = 0;
    abi.check(rb.vtbl.get_Value(rb.ptr, &v)) catch return 0;
    return v;
}

pub fn indexOf(sender: ?*anyopaque) i32 {
    const obj = sender orelse return -1;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_ISelector, &raw)) catch return -1;
    var sel = abi.ComPtr(gen.ISelector_Vtbl).init(raw, abi.currentThreadId());
    defer sel.deinit();
    var v: i32 = -1;
    abi.check(sel.vtbl.get_SelectedIndex(sel.ptr, &v)) catch return -1;
    return v;
}

pub fn isOnOf(sender: ?*anyopaque) ?bool {
    const obj = sender orelse return null;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IToggleSwitch, &raw)) catch return null;
    var ts = abi.ComPtr(gen.IToggleSwitch_Vtbl).init(raw, abi.currentThreadId());
    defer ts.deinit();
    var v = false;
    abi.check(ts.vtbl.get_IsOn(ts.ptr, &v)) catch return null;
    return v;
}

pub fn isCheckedOf(sender: ?*anyopaque) ?bool {
    const obj = sender orelse return null;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IToggleButton, &raw)) catch return null;
    var tb = abi.ComPtr(gen.IToggleButton_Vtbl).init(raw, abi.currentThreadId());
    defer tb.deinit();
    var ref: ?*anyopaque = null;
    abi.check(tb.vtbl.get_IsChecked(tb.ptr, &ref)) catch return null;
    return referenceBool(ref);
}

fn referenceBool(ref: ?*anyopaque) ?bool {
    const p = ref orelse return null;
    const Vtbl = extern struct {
        base: abi.IInspectable_Vtbl,
        get_Value: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
    };
    var boxed = abi.ComPtr(Vtbl).init(p, abi.currentThreadId());
    defer boxed.deinit();
    var v = false;
    abi.check(boxed.vtbl.get_Value(boxed.ptr, &v)) catch return null;
    return v;
}

pub fn selectorBarTextOf(sender: ?*anyopaque) Text {
    const obj = sender orelse return Text{};
    var out = Text{};
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var sb_raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_ISelectorBar, &sb_raw)) catch return out;
    var sb = abi.ComPtr(gen.ISelectorBar_Vtbl).init(sb_raw, abi.currentThreadId());
    defer sb.deinit();
    var selected: ?*anyopaque = null;
    abi.check(sb.vtbl.get_SelectedItem(sb.ptr, &selected)) catch return out;
    const item = selected orelse return out;

    var ib = abi.ComPtr(abi.IInspectable_Vtbl).init(item, abi.currentThreadId());
    defer ib.deinit();
    var item_raw: *anyopaque = undefined;
    abi.check(ib.vtbl.base.QueryInterface(ib.ptr, &gen.IID_ISelectorBarItem, &item_raw)) catch return out;
    var sbi = abi.ComPtr(gen.ISelectorBarItem_Vtbl).init(item_raw, abi.currentThreadId());
    defer sbi.deinit();
    var handle: ?abi.HSTRING = null;
    abi.check(sbi.vtbl.get_Text(sbi.ptr, &handle)) catch return out;
    var hs = hstring.HString{ .handle = handle };
    defer hs.deinit();
    const wide = hs.wide() orelse return out;
    out.len = hstring.utf16ToUtf8Buf(&out.buf, wide);
    return out;
}

pub fn pivotSelectedIndexOf(sender: ?*anyopaque) ?i32 {
    const obj = sender orelse return null;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IPivot, &raw)) catch return null;
    var p = abi.ComPtr(gen.IPivot_Vtbl).init(raw, abi.currentThreadId());
    defer p.deinit();
    var idx: i32 = -1;
    abi.check(p.vtbl.get_SelectedIndex(p.ptr, &idx)) catch return null;
    return idx;
}

pub fn pipsPagerSelectedIndexOf(sender: ?*anyopaque) ?i32 {
    const obj = sender orelse return null;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IPipsPager, &raw)) catch return null;
    var p = abi.ComPtr(gen.IPipsPager_Vtbl).init(raw, abi.currentThreadId());
    defer p.deinit();
    var idx: i32 = -1;
    abi.check(p.vtbl.get_SelectedPageIndex(p.ptr, &idx)) catch return null;
    return idx;
}

pub fn itemsViewCurrentIndexOf(sender: ?*anyopaque) ?i32 {
    const obj = sender orelse return null;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IItemsView, &raw)) catch return null;
    var iv = abi.ComPtr(gen.IItemsView_Vtbl).init(raw, abi.currentThreadId());
    defer iv.deinit();
    var idx: i32 = -1;
    abi.check(iv.vtbl.get_CurrentItemIndex(iv.ptr, &idx)) catch return null;
    return idx;
}

pub fn tabViewSelectedIndexOf(sender: ?*anyopaque) ?i32 {
    const obj = sender orelse return null;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_ITabView, &raw)) catch return null;
    var tv = abi.ComPtr(gen.ITabView_Vtbl).init(raw, abi.currentThreadId());
    defer tv.deinit();
    var idx: i32 = -1;
    abi.check(tv.vtbl.get_SelectedIndex(tv.ptr, &idx)) catch return null;
    return idx;
}

pub fn navTagOf(sender: ?*anyopaque) Text {
    const obj = sender orelse return Text{};
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var nv_raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_INavigationView, &nv_raw)) catch return Text{};
    var nv = abi.ComPtr(gen.INavigationView_Vtbl).init(nv_raw, abi.currentThreadId());
    defer nv.deinit();

    var selected: ?*anyopaque = null;
    abi.check(nv.vtbl.get_SelectedItem(nv.ptr, &selected)) catch return Text{};
    const item = selected orelse return Text{};
    return tagOfElement(item);
}

pub fn navInvokedTagOf(args: ?*anyopaque) Text {
    const obj = args orelse return Text{};
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var ev_raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_INavigationViewItemInvokedEventArgs2, &ev_raw)) catch return Text{};
    var ev = abi.ComPtr(gen.INavigationViewItemInvokedEventArgs2_Vtbl).init(ev_raw, abi.currentThreadId());
    defer ev.deinit();
    var v1_raw: *anyopaque = undefined;
    if (abi.hrBits(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_INavigationViewItemInvokedEventArgs, &v1_raw)) == 0) {
        var v1 = abi.ComPtr(gen.INavigationViewItemInvokedEventArgs_Vtbl).init(v1_raw, abi.currentThreadId());
        defer v1.deinit();
        var is_settings: bool = false;
        if (abi.check(v1.vtbl.get_IsSettingsInvoked(v1.ptr, &is_settings))) |_| {
            if (is_settings) return Text.fromSlice(@import("ir.zig").nav_settings_tag);
        } else |_| {}
    }
    var container: ?*anyopaque = null;
    abi.check(ev.vtbl.get_InvokedItemContainer(ev.ptr, &container)) catch return Text{};
    const clicked = container orelse return Text{};
    var clicked_base = abi.ComPtr(abi.IInspectable_Vtbl).init(clicked, abi.currentThreadId());
    var item2_raw: *anyopaque = undefined;
    if (abi.hrBits(clicked_base.vtbl.base.QueryInterface(
        clicked_base.ptr,
        &gen.IID_INavigationViewItem2,
        &item2_raw,
    )) == 0) {
        var item2 = abi.ComPtr(gen.INavigationViewItem2_Vtbl).init(item2_raw, abi.currentThreadId());
        defer item2.deinit();
        var selects: bool = true;
        if (abi.check(item2.vtbl.get_SelectsOnInvoked(item2.ptr, &selects))) |_| {
            if (!selects) return Text{};
        } else |_| {}
    }
    return tagOfElement(clicked);
}

pub fn keyOf(args: ?*anyopaque) i32 {
    const obj = args orelse return 0;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IKeyRoutedEventArgs, &raw)) catch return 0;
    var ev = abi.ComPtr(gen.IKeyRoutedEventArgs_Vtbl).init(raw, abi.currentThreadId());
    defer ev.deinit();
    var key: i32 = 0;
    abi.check(ev.vtbl.get_Key(ev.ptr, &key)) catch return 0;
    return key;
}

fn boxedStringTextOf(obj: ?*anyopaque) Text {
    var out = Text{};
    const item = obj orelse return out;
    var boxed = abi.ComPtr(abi.IInspectable_Vtbl).init(item, abi.currentThreadId());
    defer boxed.deinit();
    var pv: *anyopaque = undefined;
    abi.check(boxed.vtbl.base.QueryInterface(boxed.ptr, &gen.IID_IPropertyValue, &pv)) catch return out;
    var prop = abi.ComPtr(gen.IPropertyValue_Vtbl).init(pv, abi.currentThreadId());
    defer prop.deinit();
    var handle: ?abi.HSTRING = null;
    abi.check(prop.vtbl.GetString(prop.ptr, &handle)) catch return out;
    const h = handle orelse return out;
    var hs = hstring.HString{ .handle = h };
    defer hs.deinit();
    const wide = hs.wide() orelse return out;
    out.truncated = hstring.utf16ToUtf8Len(wide) > out.buf.len;
    out.len = hstring.utf16ToUtf8Buf(&out.buf, wide);
    return out;
}

fn stripItemIndexPrefix(out: *Text) void {
    const s = out.slice();
    const bar = std.mem.indexOfScalar(u8, s, '|') orelse return;
    if (bar == 0) return;
    for (s[0..bar]) |c| if (c < '0' or c > '9') return;
    const rest = s[bar + 1 ..];
    std.mem.copyForwards(u8, out.buf[0..rest.len], rest);
    out.len = rest.len;
}

pub fn queryTextOf(args: ?*anyopaque) Text {
    const obj = args orelse return Text{};
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IAutoSuggestBoxQuerySubmittedEventArgs, &raw)) catch return Text{};
    var ev = abi.ComPtr(gen.IAutoSuggestBoxQuerySubmittedEventArgs_Vtbl).init(raw, abi.currentThreadId());
    defer ev.deinit();
    var handle: ?abi.HSTRING = null;
    abi.check(ev.vtbl.get_QueryText(ev.ptr, &handle)) catch return Text{};
    const h = handle orelse return Text{};
    var hs = hstring.HString{ .handle = h };
    defer hs.deinit();
    const wide = hs.wide() orelse return Text{};
    var out = Text{};
    out.truncated = hstring.utf16ToUtf8Len(wide) > out.buf.len;
    out.len = hstring.utf16ToUtf8Buf(&out.buf, wide);
    return out;
}

pub fn comboBoxTextSubmittedTextOf(args: ?*anyopaque) Text {
    const obj = args orelse return Text{};
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IComboBoxTextSubmittedEventArgs, &raw)) catch return Text{};
    var ev = abi.ComPtr(gen.IComboBoxTextSubmittedEventArgs_Vtbl).init(raw, abi.currentThreadId());
    defer ev.deinit();
    var handle: ?abi.HSTRING = null;
    abi.check(ev.vtbl.get_Text(ev.ptr, &handle)) catch return Text{};
    const h = handle orelse return Text{};
    var hs = hstring.HString{ .handle = h };
    defer hs.deinit();
    const wide = hs.wide() orelse return Text{};
    var out = Text{};
    out.truncated = hstring.utf16ToUtf8Len(wide) > out.buf.len;
    out.len = hstring.utf16ToUtf8Buf(&out.buf, wide);
    return out;
}

fn treeViewNodeTokenOf(node: ?*anyopaque) Text {
    const obj = node orelse return Text{};
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_ITreeViewNode, &raw)) catch return Text{};
    var tn = abi.ComPtr(gen.ITreeViewNode_Vtbl).init(raw, abi.currentThreadId());
    defer tn.deinit();
    var content: ?*anyopaque = null;
    abi.check(tn.vtbl.get_Content(tn.ptr, &content)) catch return Text{};
    return boxedStringTextOf(content);
}

pub fn treeViewInvokedTokenOf(args: ?*anyopaque) Text {
    const obj = args orelse return Text{};
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    const iid = abi.Guid.initString("1a05853c-b101-542c-9a1e-775a044c4652");
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &iid, &raw)) catch return Text{};
    const Args = extern struct {
        base: abi.IInspectable_Vtbl,
        get_InvokedItem: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    };
    var ev = abi.ComPtr(Args).init(raw, abi.currentThreadId());
    defer ev.deinit();
    var item: ?*anyopaque = null;
    abi.check(ev.vtbl.get_InvokedItem(ev.ptr, &item)) catch return Text{};
    return treeViewNodeTokenOf(item);
}

pub fn treeViewExpandingTokenOf(args: ?*anyopaque) Text {
    const obj = args orelse return Text{};
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    const iid = abi.Guid.initString("bd769ef7-cadc-5334-93ad-c9bbe820643d");
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &iid, &raw)) catch return Text{};
    const Args = extern struct {
        base: abi.IInspectable_Vtbl,
        get_Node: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    };
    var ev = abi.ComPtr(Args).init(raw, abi.currentThreadId());
    defer ev.deinit();
    var node: ?*anyopaque = null;
    abi.check(ev.vtbl.get_Node(ev.ptr, &node)) catch return Text{};
    return treeViewNodeTokenOf(node);
}

pub fn selectedItemTextOf(args: ?*anyopaque) Text {
    const obj = args orelse return Text{};
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IAutoSuggestBoxSuggestionChosenEventArgs, &raw)) catch return Text{};
    var ev = abi.ComPtr(gen.IAutoSuggestBoxSuggestionChosenEventArgs_Vtbl).init(raw, abi.currentThreadId());
    defer ev.deinit();
    var item: ?*anyopaque = null;
    abi.check(ev.vtbl.get_SelectedItem(ev.ptr, &item)) catch return Text{};
    return boxedStringTextOf(item);
}

pub fn itemClickTextOf(args: ?*anyopaque) Text {
    const obj = args orelse return Text{};
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IItemClickEventArgs, &raw)) catch return Text{};
    var ev = abi.ComPtr(gen.IItemClickEventArgs_Vtbl).init(raw, abi.currentThreadId());
    defer ev.deinit();
    var item: ?*anyopaque = null;
    abi.check(ev.vtbl.get_ClickedItem(ev.ptr, &item)) catch return Text{};
    var out = boxedStringTextOf(item);
    stripItemIndexPrefix(&out);
    return out;
}

fn tagOfElement(item: *anyopaque) Text {
    var out = Text{};
    var ib = abi.ComPtr(abi.IInspectable_Vtbl).init(item, abi.currentThreadId());
    defer ib.deinit();
    var fe: *anyopaque = undefined;
    abi.check(ib.vtbl.base.QueryInterface(ib.ptr, &gen.IID_IFrameworkElement, &fe)) catch return out;
    var elem = abi.ComPtr(gen.IFrameworkElement_Vtbl).init(fe, abi.currentThreadId());
    defer elem.deinit();
    var tag: ?*anyopaque = null;
    abi.check(elem.vtbl.get_Tag(elem.ptr, &tag)) catch return out;
    const tag_obj = tag orelse return out;

    var boxed = abi.ComPtr(abi.IInspectable_Vtbl).init(tag_obj, abi.currentThreadId());
    defer boxed.deinit();
    var pv: *anyopaque = undefined;
    abi.check(boxed.vtbl.base.QueryInterface(boxed.ptr, &gen.IID_IPropertyValue, &pv)) catch return out;
    var prop = abi.ComPtr(gen.IPropertyValue_Vtbl).init(pv, abi.currentThreadId());
    defer prop.deinit();
    var handle: ?abi.HSTRING = null;
    abi.check(prop.vtbl.GetString(prop.ptr, &handle)) catch return out;
    var hs = hstring.HString{ .handle = handle };
    defer hs.deinit();
    const wide = hs.wide() orelse return out;
    out.len = hstring.utf16ToUtf8Buf(&out.buf, wide);
    return out;
}

test "Text snapshot owns its bytes" {
    var t = Text{};
    const src = "hello";
    @memcpy(t.buf[0..src.len], src);
    t.len = src.len;
    try std.testing.expectEqualStrings("hello", t.slice());
}

test "Text.fromSlice flags truncation without cutting a scalar" {
    var exact: [TEXT_CAPACITY]u8 = undefined;
    @memset(&exact, 'a');
    const t1 = Text.fromSlice(&exact);
    try std.testing.expect(!t1.truncated);
    try std.testing.expectEqual(@as(usize, TEXT_CAPACITY), t1.len);

    var big: [TEXT_CAPACITY + 3]u8 = undefined;
    @memcpy(big[0..TEXT_CAPACITY], exact[0..]);
    @memcpy(big[TEXT_CAPACITY..], "你");
    const t2 = Text.fromSlice(&big);
    try std.testing.expect(t2.truncated);
    try std.testing.expectEqual(@as(usize, TEXT_CAPACITY), t2.len);
    try std.testing.expectEqualStrings(exact[0..], t2.slice());
}

test "short text stays inline: default path allocates nothing" {
    const short = "hello world";
    const t = Text.fromSlice(short);
    try std.testing.expect(!t.truncated);
    try std.testing.expectEqual(short.len, t.len);
    try std.testing.expectEqualStrings(short, t.slice());
    const value_start = @intFromPtr(&t);
    const slice_start = @intFromPtr(t.slice().ptr);
    try std.testing.expect(slice_start >= value_start);
    try std.testing.expect(slice_start < value_start + @sizeOf(Text));
}

test "owned path carries full >256B text without truncation" {
    const gpa = std.testing.allocator;
    var long: [TEXT_CAPACITY + 64]u8 = undefined;
    for (&long, 0..) |*b, i| b.* = @intCast('a' + (i % 26));

    var owned = try ownedTextFromUtf8(gpa, &long);
    defer owned.deinit(gpa);
    try std.testing.expectEqual(long.len, owned.slice().len);
    try std.testing.expectEqualStrings(&long, owned.slice());

    const inlined = Text.fromSlice(&long);
    try std.testing.expect(inlined.truncated);
    try std.testing.expectEqual(@as(usize, TEXT_CAPACITY), inlined.len);
}

test "no opt-in still truncates on a UTF-8 scalar boundary with truncated=true" {
    var big: [TEXT_CAPACITY + 3]u8 = undefined;
    @memset(big[0..TEXT_CAPACITY], 'x');
    @memcpy(big[TEXT_CAPACITY..], "你");
    const t = Text.fromSlice(&big);
    try std.testing.expect(t.truncated);
    try std.testing.expectEqual(@as(usize, TEXT_CAPACITY), t.len);
    for (t.slice()) |b| try std.testing.expectEqual(@as(u8, 'x'), b);
}

test "OwnedText deinit frees exactly once; a second deinit is a no-op" {
    const gpa = std.testing.allocator;
    const src = "owned payload";
    var owned = try ownedTextFromUtf8(gpa, src);
    try std.testing.expectEqualStrings(src, owned.slice());
    owned.deinit(gpa);
    try std.testing.expectEqual(@as(usize, 0), owned.slice().len);
    owned.deinit(gpa);
}

test "args readers return an empty snapshot for null args" {
    try std.testing.expectEqual(@as(usize, 0), queryTextOf(null).len);
    try std.testing.expectEqual(@as(usize, 0), selectedItemTextOf(null).len);
    try std.testing.expectEqual(@as(usize, 0), itemClickTextOf(null).len);
}

test "pipsPagerSelectedIndexOf returns null for a null sender" {
    try std.testing.expect(pipsPagerSelectedIndexOf(null) == null);
}

test "pipsPagerSelectedIndexOf soft-fails for a non-PipsPager sender" {
    const Stubs = struct {
        fn query(_: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
        fn addRef(_: *anyopaque) callconv(.winapi) u32 {
            return 2;
        }
        fn release(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
        fn getIids(_: *anyopaque, _: ?*u32, _: [*]?*abi.Guid) callconv(.winapi) abi.HRESULT {
            return abi.hrFromBits(abi.S_OK);
        }
        fn getRuntimeClassName(_: *anyopaque, _: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
            return abi.hrFromBits(abi.S_OK);
        }
        fn getTrustLevel(_: *anyopaque, _: *?abi.TrustLevel) callconv(.winapi) abi.HRESULT {
            return abi.hrFromBits(abi.S_OK);
        }
    };
    var vtbl = abi.IInspectable_Vtbl{
        .base = .{ .QueryInterface = Stubs.query, .AddRef = Stubs.addRef, .Release = Stubs.release },
        .GetIids = Stubs.getIids,
        .GetRuntimeClassName = Stubs.getRuntimeClassName,
        .GetTrustLevel = Stubs.getTrustLevel,
    };
    var vtable_ptr: *const abi.IInspectable_Vtbl = &vtbl;
    const foreign: *anyopaque = @ptrCast(&vtable_ptr);
    try std.testing.expect(pipsPagerSelectedIndexOf(foreign) == null);
}

test "#214: observable ItemsSource index prefix is stripped from ClickedItem text" {
    var cases = [_][2][]const u8{
        .{ "0|Item 1", "Item 1" },
        .{ "7|beta", "beta" },
        .{ "12|Item 3|extra", "Item 3|extra" },
        .{ "beta", "beta" },
        .{ "abc|def", "abc|def" },
        .{ "|foo", "|foo" },
        .{ "5|", "" },
        .{ "", "" },
    };
    for (&cases) |c| {
        var t = Text.fromSlice(c[0]);
        stripItemIndexPrefix(&t);
        try std.testing.expectEqualStrings(c[1], t.slice());
    }
}

test "args-derived Text snapshot survives after the source buffer is gone" {
    var source: [16]u8 = undefined;
    @memcpy(source[0..5], "query");
    var snap = Text.fromSlice(source[0..5]);
    @memset(&source, 0);
    try std.testing.expectEqualStrings("query", snap.slice());
    try std.testing.expectEqual(@as(usize, 3), @typeInfo(Text).@"struct".field_names.len);
}

pub fn colorPickerColorOf(sender: ?*anyopaque) Text {
    var out = Text{};
    const obj = sender orelse return out;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IColorPicker, &raw)) catch return out;
    var cp = abi.ComPtr(gen.IColorPicker_Vtbl).init(raw, abi.currentThreadId());
    defer cp.deinit();
    var c: gen.Color = undefined;
    abi.check(cp.vtbl.get_Color(cp.ptr, &c)) catch return out;
    const s = std.fmt.bufPrint(&out.buf, "#{X:0>2}{X:0>2}{X:0>2}{X:0>2}", .{ c.A, c.R, c.G, c.B }) catch return out;
    out.len = s.len;
    return out;
}

pub fn ratingValueOf(sender: ?*anyopaque) ?f64 {
    const obj = sender orelse return null;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IRatingControl, &raw)) catch return null;
    var r = abi.ComPtr(gen.IRatingControl_Vtbl).init(raw, abi.currentThreadId());
    defer r.deinit();
    var v: f64 = 0;
    abi.check(r.vtbl.get_Value(r.ptr, &v)) catch return null;
    return v;
}

pub fn listViewSelectedIndexOf(sender: ?*anyopaque) ?i32 {
    const obj = sender orelse return null;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_ISelector, &raw)) catch return null;
    var sel = abi.ComPtr(gen.ISelector_Vtbl).init(raw, abi.currentThreadId());
    defer sel.deinit();
    var idx: i32 = -1;
    abi.check(sel.vtbl.get_SelectedIndex(sel.ptr, &idx)) catch return null;
    return idx;
}

const IVectorViewIInspectable_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    GetAt: *const fn (*anyopaque, u32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_Size: *const fn (*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
    IndexOf: *const fn (*anyopaque, ?*anyopaque, *u32, *bool) callconv(.winapi) abi.HRESULT,
    GetMany: *const fn (*anyopaque, u32, u32, [*]?*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
};
const IID_IVectorView_IInspectable = abi.Guid.initString("a6487363-b074-5c60-ab16-866dce4ee54d");

pub fn itemsViewSelectedItemsCountOf(sender: ?*anyopaque) ?u32 {
    const obj = sender orelse return null;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var iv_raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IItemsView, &iv_raw)) catch return null;
    var iv = abi.ComPtr(gen.IItemsView_Vtbl).init(iv_raw, abi.currentThreadId());
    defer iv.deinit();
    var selected_raw: ?*anyopaque = null;
    abi.check(iv.vtbl.get_SelectedItems(iv.ptr, &selected_raw)) catch return null;
    const selected_obj = selected_raw orelse return null;
    var selected = abi.ComPtr(abi.IInspectable_Vtbl).init(selected_obj, abi.currentThreadId());
    defer selected.deinit();
    var vec_raw: *anyopaque = undefined;
    if (abi.check(selected.vtbl.base.QueryInterface(selected.ptr, &collections.IID_IVector_IInspectable, &vec_raw))) |_| {
        var vec = abi.ComPtr(collections.IVector_Vtbl).init(vec_raw, abi.currentThreadId());
        defer vec.deinit();
        var count: u32 = 0;
        abi.check(vec.vtbl.get_Size(vec.ptr, &count)) catch return null;
        return count;
    } else |_| {}
    var view_raw: *anyopaque = undefined;
    abi.check(selected.vtbl.base.QueryInterface(selected.ptr, &IID_IVectorView_IInspectable, &view_raw)) catch return null;
    var view = abi.ComPtr(IVectorViewIInspectable_Vtbl).init(view_raw, abi.currentThreadId());
    defer view.deinit();
    var count: u32 = 0;
    abi.check(view.vtbl.get_Size(view.ptr, &count)) catch return null;
    return count;
}

pub fn listViewSelectedItemsCountOf(sender: ?*anyopaque) ?u32 {
    const obj = sender orelse return null;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var lb_raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IListViewBase, &lb_raw)) catch return null;
    var lb = abi.ComPtr(gen.IListViewBase_Vtbl).init(lb_raw, abi.currentThreadId());
    defer lb.deinit();
    var selected_raw: ?*anyopaque = null;
    abi.check(lb.vtbl.get_SelectedItems(lb.ptr, &selected_raw)) catch return null;
    const selected_obj = selected_raw orelse return null;
    var selected = abi.ComPtr(abi.IInspectable_Vtbl).init(selected_obj, abi.currentThreadId());
    defer selected.deinit();
    var vec_raw: *anyopaque = undefined;
    abi.check(selected.vtbl.base.QueryInterface(selected.ptr, &collections.IID_IVector_IInspectable, &vec_raw)) catch return null;
    var vec = abi.ComPtr(collections.IVector_Vtbl).init(vec_raw, abi.currentThreadId());
    defer vec.deinit();
    var count: u32 = 0;
    abi.check(vec.vtbl.get_Size(vec.ptr, &count)) catch return null;
    return count;
}

const IID_IPropertyValueStatics = abi.Guid.initString("629bdbc8-d932-4ff4-96b9-8d96c5c1e858");
const PropertyValueStaticsVtbl = extern struct {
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

fn comRelease(ptr: *anyopaque) void {
    const slot: *const *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(ptr));
    const unknown: *const abi.IUnknown_Vtbl = @ptrCast(slot.*);
    _ = unknown.Release(ptr);
}

fn boxDragString(s: []const u8) !*anyopaque {
    const a = std.heap.page_allocator;
    var cid = try hstring.HString.initUtf8(a, "Windows.Foundation.PropertyValue");
    defer cid.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &IID_IPropertyValueStatics, &raw));
    var f = abi.ComPtr(PropertyValueStaticsVtbl).init(raw, abi.currentThreadId());
    defer f.deinit();
    var hs = try hstring.HString.initUtf8(a, s);
    defer hs.deinit();
    var out: ?*anyopaque = null;
    try abi.check(f.vtbl.CreateString(f.ptr, hs.handle, &out));
    return out.?;
}

pub fn dragItemsStartingTextOf(args: ?*anyopaque) Text {
    const obj = args orelse return Text{};
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IDragItemsStartingEventArgs, &raw)) catch return Text{};
    var ev = abi.ComPtr(gen.IDragItemsStartingEventArgs_Vtbl).init(raw, abi.currentThreadId());
    defer ev.deinit();
    var items_raw: ?*anyopaque = null;
    abi.check(ev.vtbl.get_Items(ev.ptr, &items_raw)) catch return Text{};
    const items_obj = items_raw orelse return Text{};
    var items = abi.ComPtr(abi.IInspectable_Vtbl).init(items_obj, abi.currentThreadId());
    defer items.deinit();
    var vec_raw: *anyopaque = undefined;
    abi.check(items.vtbl.base.QueryInterface(items.ptr, &collections.IID_IVector_IInspectable, &vec_raw)) catch return Text{};
    var vec = abi.ComPtr(collections.IVector_Vtbl).init(vec_raw, abi.currentThreadId());
    defer vec.deinit();
    var count: u32 = 0;
    abi.check(vec.vtbl.get_Size(vec.ptr, &count)) catch return Text{};
    if (count == 0) return Text{};
    var first: ?*anyopaque = null;
    abi.check(vec.vtbl.GetAt(vec.ptr, 0, &first)) catch return Text{};
    return boxedStringTextOf(first);
}

pub fn dragSetData(args: ?*anyopaque, format_id: []const u8, text: []const u8) bool {
    const obj = args orelse return false;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IDragItemsStartingEventArgs, &raw)) catch return false;
    var ev = abi.ComPtr(gen.IDragItemsStartingEventArgs_Vtbl).init(raw, abi.currentThreadId());
    defer ev.deinit();
    var data_raw: ?*anyopaque = null;
    abi.check(ev.vtbl.get_Data(ev.ptr, &data_raw)) catch return false;
    const data_obj = data_raw orelse return false;
    var data = abi.ComPtr(gen.IDataPackage_Vtbl).init(data_obj, abi.currentThreadId());
    defer data.deinit();

    const a = std.heap.page_allocator;
    var format = hstring.HString.initUtf8(a, format_id) catch return false;
    defer format.deinit();
    const boxed = boxDragString(text) catch return false;
    defer comRelease(boxed);
    abi.check(data.vtbl.SetData(data.ptr, format.handle, boxed)) catch return false;
    _ = abi.check(data.vtbl.put_RequestedOperation(data.ptr, gen.DataPackageOperation.Move)) catch {};
    return true;
}

pub fn dragArgsSnapshotOf(args: ?*anyopaque) ?i32 {
    const obj = args orelse return null;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IDragEventArgs, &raw)) catch return null;
    var ev = abi.ComPtr(gen.IDragEventArgs_Vtbl).init(raw, abi.currentThreadId());
    defer ev.deinit();
    var allowed: i32 = 0;
    abi.check(ev.vtbl.get_AllowedOperations(ev.ptr, &allowed)) catch return null;
    return allowed;
}

pub fn dragAcceptOperation(args: ?*anyopaque, op: i32) bool {
    const obj = args orelse return false;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IDragEventArgs, &raw)) catch return false;
    var ev = abi.ComPtr(gen.IDragEventArgs_Vtbl).init(raw, abi.currentThreadId());
    defer ev.deinit();
    abi.check(ev.vtbl.put_AcceptedOperation(ev.ptr, op)) catch return false;
    return true;
}

pub fn annotatedScrollBarDetailLabelOf(args: ?*anyopaque) ?f64 {
    const obj = args orelse return null;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IAnnotatedScrollBarDetailLabelRequestedEventArgs, &raw)) catch return null;
    var ea = abi.ComPtr(gen.IAnnotatedScrollBarDetailLabelRequestedEventArgs_Vtbl).init(raw, abi.currentThreadId());
    defer ea.deinit();
    var offset: f64 = 0;
    abi.check(ea.vtbl.get_ScrollOffset(ea.ptr, &offset)) catch return null;
    return offset;
}

pub fn annotatedScrollBarDetailLabelOffsetOf(args: ?*anyopaque) ?f64 {
    return annotatedScrollBarDetailLabelOf(args);
}

pub fn annotatedScrollBarDetailLabelSetContent(args: ?*anyopaque, text: []const u8) bool {
    const obj = args orelse return false;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IAnnotatedScrollBarDetailLabelRequestedEventArgs, &raw)) catch return false;
    var ea = abi.ComPtr(gen.IAnnotatedScrollBarDetailLabelRequestedEventArgs_Vtbl).init(raw, abi.currentThreadId());
    defer ea.deinit();
    const boxed = boxDragString(text) catch return false;
    defer comRelease(boxed);
    abi.check(ea.vtbl.put_Content(ea.ptr, boxed)) catch return false;
    return true;
}

pub const ScrollAnimationPositions = struct {
    start: gen.Vector2 = .{ .X = 0, .Y = 0 },
    end: gen.Vector2 = .{ .X = 0, .Y = 0 },
};

fn scrollAnimationArgs(args: ?*anyopaque) ?abi.ComPtr(gen.IScrollingScrollAnimationStartingEventArgs_Vtbl) {
    const obj = args orelse return null;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IScrollingScrollAnimationStartingEventArgs, &raw)) catch return null;
    return abi.ComPtr(gen.IScrollingScrollAnimationStartingEventArgs_Vtbl).init(raw, abi.currentThreadId());
}

pub fn scrollAnimationPositionOf(args: ?*anyopaque) ?ScrollAnimationPositions {
    var ea = scrollAnimationArgs(args) orelse return null;
    defer ea.deinit();
    var out: ScrollAnimationPositions = .{};
    abi.check(ea.vtbl.get_StartPosition(ea.ptr, &out.start)) catch return null;
    abi.check(ea.vtbl.get_EndPosition(ea.ptr, &out.end)) catch return null;
    return out;
}

pub fn scrollAnimationPosOf(args: ?*anyopaque) ?ScrollAnimationPositions {
    return scrollAnimationPositionOf(args);
}

pub fn scrollAnimationCorrelationIdOf(args: ?*anyopaque) ?i32 {
    var ea = scrollAnimationArgs(args) orelse return null;
    defer ea.deinit();
    var id: i32 = 0;
    abi.check(ea.vtbl.get_CorrelationId(ea.ptr, &id)) catch return null;
    return id;
}

pub fn scrollAnimationAnimationOf(args: ?*anyopaque) ?*anyopaque {
    var ea = scrollAnimationArgs(args) orelse return null;
    defer ea.deinit();
    var raw: ?*anyopaque = null;
    abi.check(ea.vtbl.get_Animation(ea.ptr, &raw)) catch return null;
    return raw;
}

pub fn setScrollAnimationAnimation(args: ?*anyopaque, anim: ?*anyopaque) bool {
    if (anim == null) return false;
    var ea = scrollAnimationArgs(args) orelse return false;
    defer ea.deinit();
    abi.check(ea.vtbl.put_Animation(ea.ptr, anim)) catch return false;
    return true;
}

pub fn radioButtonsSelectedIndexOf(sender: ?*anyopaque) ?i32 {
    const obj = sender orelse return null;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IRadioButtons, &raw)) catch return null;
    var r = abi.ComPtr(gen.IRadioButtons_Vtbl).init(raw, abi.currentThreadId());
    defer r.deinit();
    var idx: i32 = -1;
    abi.check(r.vtbl.get_SelectedIndex(r.ptr, &idx)) catch return null;
    return idx;
}

pub fn tsbIsCheckedOf(sender: ?*anyopaque) ?bool {
    const obj = sender orelse return null;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IToggleSplitButton, &raw)) catch return null;
    var r = abi.ComPtr(gen.IToggleSplitButton_Vtbl).init(raw, abi.currentThreadId());
    defer r.deinit();
    var v: bool = false;
    abi.check(r.vtbl.get_IsChecked(r.ptr, &v)) catch return null;
    return v;
}

pub fn datePickerDateOf(sender: ?*anyopaque) ?i64 {
    const obj = sender orelse return null;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IDatePicker, &raw)) catch return null;
    var dp = abi.ComPtr(gen.IDatePicker_Vtbl).init(raw, abi.currentThreadId());
    defer dp.deinit();
    var dt: gen.DateTime = undefined;
    abi.check(dp.vtbl.get_Date(dp.ptr, &dt)) catch return null;
    return dt.UniversalTime;
}

pub fn datePickerSelectedDateOf(sender: ?*anyopaque) ?i64 {
    const obj = sender orelse return null;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IDatePicker, &raw)) catch return null;
    var dp = abi.ComPtr(gen.IDatePicker_Vtbl).init(raw, abi.currentThreadId());
    defer dp.deinit();
    var boxed: ?*anyopaque = null;
    abi.check(dp.vtbl.get_SelectedDate(dp.ptr, &boxed)) catch return null;
    const tag_obj = boxed orelse return null;
    var box = abi.ComPtr(abi.IInspectable_Vtbl).init(tag_obj, abi.currentThreadId());
    defer box.deinit();
    var pv: *anyopaque = undefined;
    abi.check(box.vtbl.base.QueryInterface(box.ptr, &gen.IID_IPropertyValue, &pv)) catch return null;
    var prop = abi.ComPtr(gen.IPropertyValue_Vtbl).init(pv, abi.currentThreadId());
    defer prop.deinit();
    var dt: gen.DateTime = undefined;
    abi.check(prop.vtbl.GetDateTime(prop.ptr, &dt)) catch return null;
    return dt.UniversalTime;
}

test "listViewSelectedItemsCountOf soft-skips a null sender (negative)" {
    try std.testing.expectEqual(@as(?u32, null), listViewSelectedItemsCountOf(null));
}

const CountProbe = struct {
    count: u32 = 0,
    selected_calls: usize = 0,
    size_calls: usize = 0,

    fn addRef(_: *anyopaque) callconv(.winapi) u32 {
        return 2;
    }
    fn release(_: *anyopaque) callconv(.winapi) u32 {
        return 1;
    }
    fn iidEql(a: *const abi.Guid, b: *const abi.Guid) bool {
        return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
    }
    fn noInterface(p: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        out.* = p;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn rootQuery(p: *anyopaque, iid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const root: *CountRoot = @ptrCast(@alignCast(p));
        if (iidEql(iid, &gen.IID_IListViewBase)) {
            out.* = @ptrCast(&root.list_view);
            return abi.hrFromBits(abi.S_OK);
        }
        out.* = p;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn getSelectedItems(p: *anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        const lv: *CountListView = @ptrCast(@alignCast(p));
        lv.probe.selected_calls += 1;
        out.* = @ptrCast(&lv.selected);
        return abi.hrFromBits(abi.S_OK);
    }
    fn selectedQuery(p: *anyopaque, iid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const sel: *CountSelected = @ptrCast(@alignCast(p));
        if (iidEql(iid, &collections.IID_IVector_IInspectable)) {
            out.* = @ptrCast(&sel.vec);
            return abi.hrFromBits(abi.S_OK);
        }
        out.* = p;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn getSize(p: *anyopaque, out: *u32) callconv(.winapi) abi.HRESULT {
        const vec: *CountVector = @ptrCast(@alignCast(p));
        vec.probe.size_calls += 1;
        out.* = vec.probe.count;
        return abi.hrFromBits(abi.S_OK);
    }
};

const CountVector = extern struct {
    vtbl: *const collections.IVector_Vtbl,
    probe: *CountProbe,
};
const CountSelected = extern struct {
    vtbl: *const abi.IInspectable_Vtbl,
    probe: *CountProbe,
    vec: CountVector,
};
const CountListView = extern struct {
    vtbl: *const gen.IListViewBase_Vtbl,
    probe: *CountProbe,
    selected: CountSelected,
};
const CountRoot = extern struct {
    vtbl: *const abi.IInspectable_Vtbl,
    probe: *CountProbe,
    list_view: CountListView,
};
const CountBareRoot = extern struct {
    vtbl: *const abi.IInspectable_Vtbl,
};
const CountCtx = struct {
    root: CountRoot,
    root_vtbl: abi.IInspectable_Vtbl,
    lv_vtbl: gen.IListViewBase_Vtbl,
    selected_vtbl: abi.IInspectable_Vtbl,
    vec_vtbl: collections.IVector_Vtbl,
};

fn initCountCtx(ctx: *CountCtx, probe: *CountProbe) void {
    ctx.root_vtbl = .{
        .base = .{ .QueryInterface = CountProbe.rootQuery, .AddRef = CountProbe.addRef, .Release = CountProbe.release },
        .GetIids = undefined,
        .GetRuntimeClassName = undefined,
        .GetTrustLevel = undefined,
    };
    ctx.lv_vtbl = undefined;
    ctx.lv_vtbl.base = .{
        .base = .{ .QueryInterface = CountProbe.noInterface, .AddRef = CountProbe.addRef, .Release = CountProbe.release },
        .GetIids = undefined,
        .GetRuntimeClassName = undefined,
        .GetTrustLevel = undefined,
    };
    ctx.lv_vtbl.get_SelectedItems = CountProbe.getSelectedItems;
    ctx.selected_vtbl = .{
        .base = .{ .QueryInterface = CountProbe.selectedQuery, .AddRef = CountProbe.addRef, .Release = CountProbe.release },
        .GetIids = undefined,
        .GetRuntimeClassName = undefined,
        .GetTrustLevel = undefined,
    };
    ctx.vec_vtbl = undefined;
    ctx.vec_vtbl.base = .{
        .base = .{ .QueryInterface = CountProbe.noInterface, .AddRef = CountProbe.addRef, .Release = CountProbe.release },
        .GetIids = undefined,
        .GetRuntimeClassName = undefined,
        .GetTrustLevel = undefined,
    };
    ctx.vec_vtbl.get_Size = CountProbe.getSize;
    ctx.root = .{
        .vtbl = &ctx.root_vtbl,
        .probe = probe,
        .list_view = .{
            .vtbl = &ctx.lv_vtbl,
            .probe = probe,
            .selected = .{
                .vtbl = &ctx.selected_vtbl,
                .probe = probe,
                .vec = .{ .vtbl = &ctx.vec_vtbl, .probe = probe },
            },
        },
    };
}

test "listViewSelectedItemsCountOf reads SelectedItems.Count through the fake vtable chain" {
    var probe = CountProbe{ .count = 3 };
    var ctx: CountCtx = undefined;
    initCountCtx(&ctx, &probe);
    try std.testing.expectEqual(@as(?u32, 3), listViewSelectedItemsCountOf(@ptrCast(&ctx.root)));
    try std.testing.expectEqual(@as(usize, 1), probe.selected_calls);
    try std.testing.expectEqual(@as(usize, 1), probe.size_calls);
}

test "listViewSelectedItemsCountOf soft-skips a non-ListViewBase sender (negative)" {
    var vtbl: abi.IInspectable_Vtbl = .{
        .base = .{ .QueryInterface = CountProbe.noInterface, .AddRef = CountProbe.addRef, .Release = CountProbe.release },
        .GetIids = undefined,
        .GetRuntimeClassName = undefined,
        .GetTrustLevel = undefined,
    };
    var root = CountBareRoot{ .vtbl = &vtbl };
    try std.testing.expectEqual(@as(?u32, null), listViewSelectedItemsCountOf(@ptrCast(&root)));
}

const DragProbe = struct {
    allowed: i32 = 0,
    accepted: i32 = 0,
    accepted_calls: usize = 0,
    allowed_calls: usize = 0,

    fn addRef(_: *anyopaque) callconv(.winapi) u32 {
        return 2;
    }
    fn release(_: *anyopaque) callconv(.winapi) u32 {
        return 1;
    }
    fn query(p: *anyopaque, iid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        if (std.mem.eql(u8, std.mem.asBytes(iid), std.mem.asBytes(&gen.IID_IDragEventArgs))) {
            out.* = p;
            return abi.hrFromBits(abi.S_OK);
        }
        out.* = p;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn getAllowed(p: *anyopaque, out: *i32) callconv(.winapi) abi.HRESULT {
        const root: *DragRoot = @ptrCast(@alignCast(p));
        root.probe.allowed_calls += 1;
        out.* = root.probe.allowed;
        return abi.hrFromBits(abi.S_OK);
    }
    fn putAccepted(p: *anyopaque, op: i32) callconv(.winapi) abi.HRESULT {
        const root: *DragRoot = @ptrCast(@alignCast(p));
        root.probe.accepted_calls += 1;
        root.probe.accepted = op;
        return abi.hrFromBits(abi.S_OK);
    }
};

const DragRoot = extern struct {
    vtbl: *const gen.IDragEventArgs_Vtbl,
    probe: *DragProbe,
};
const DragCtx = struct {
    root: DragRoot,
    vtbl: gen.IDragEventArgs_Vtbl,
};

fn initDragCtx(ctx: *DragCtx, probe: *DragProbe) void {
    ctx.vtbl = undefined;
    ctx.vtbl.base = .{
        .base = .{ .QueryInterface = DragProbe.query, .AddRef = DragProbe.addRef, .Release = DragProbe.release },
        .GetIids = undefined,
        .GetRuntimeClassName = undefined,
        .GetTrustLevel = undefined,
    };
    ctx.vtbl.get_AllowedOperations = DragProbe.getAllowed;
    ctx.vtbl.put_AcceptedOperation = DragProbe.putAccepted;
    ctx.root = .{ .vtbl = &ctx.vtbl, .probe = probe };
}

test "#206 DataPackageOperation.Move is the pinned value 2" {
    try std.testing.expectEqual(@as(i32, 2), gen.DataPackageOperation.Move);
    try std.testing.expectEqual(@as(i32, 1), gen.DataPackageOperation.Copy);
}

test "#206 dragArgsSnapshotOf / dragAcceptOperation read+write through the fake vtable" {
    var probe = DragProbe{ .allowed = gen.DataPackageOperation.Move | gen.DataPackageOperation.Copy };
    var ctx: DragCtx = undefined;
    initDragCtx(&ctx, &probe);
    const args: ?*anyopaque = @ptrCast(&ctx.root);
    try std.testing.expectEqual(@as(?i32, 3), dragArgsSnapshotOf(args));
    try std.testing.expectEqual(@as(usize, 1), probe.allowed_calls);
    try std.testing.expect(dragAcceptOperation(args, gen.DataPackageOperation.Move));
    try std.testing.expectEqual(@as(usize, 1), probe.accepted_calls);
    try std.testing.expectEqual(@as(i32, 2), probe.accepted);
}

test "#206 drag readers soft-skip null and foreign args (negative)" {
    try std.testing.expectEqual(@as(usize, 0), dragItemsStartingTextOf(null).len);
    try std.testing.expectEqual(@as(?i32, null), dragArgsSnapshotOf(null));
    try std.testing.expect(!dragAcceptOperation(null, gen.DataPackageOperation.Move));
    try std.testing.expect(!dragSetData(null, "Text", "x"));
}

test "AnnotatedScrollBar detail-label readers: offset snapshot + QI miss soft-skip (negative)" {
    const FakeArgs = extern struct {
        vtbl: *const gen.IAnnotatedScrollBarDetailLabelRequestedEventArgs_Vtbl,
        offset: f64,
        answer_iid: abi.Guid,
    };
    const query = struct {
        fn f(p: *anyopaque, iid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            const a: *FakeArgs = @ptrCast(@alignCast(p));
            if (std.mem.eql(u8, std.mem.asBytes(iid), std.mem.asBytes(&a.answer_iid))) {
                out.* = p;
                return abi.hrFromBits(abi.S_OK);
            }
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
    }.f;
    const get_offset = struct {
        fn f(p: *anyopaque, out: *f64) callconv(.winapi) abi.HRESULT {
            const a: *FakeArgs = @ptrCast(@alignCast(p));
            out.* = a.offset;
            return abi.hrFromBits(abi.S_OK);
        }
    }.f;
    const put_content = struct {
        fn f(_: *anyopaque, _: ?*anyopaque) callconv(.winapi) abi.HRESULT {
            return abi.hrFromBits(abi.S_OK);
        }
    }.f;

    var vtbl: gen.IAnnotatedScrollBarDetailLabelRequestedEventArgs_Vtbl = undefined;
    vtbl.base = .{
        .base = .{ .QueryInterface = query, .AddRef = DragProbe.addRef, .Release = DragProbe.release },
        .GetIids = undefined,
        .GetRuntimeClassName = undefined,
        .GetTrustLevel = undefined,
    };
    vtbl.get_Content = undefined;
    vtbl.put_Content = put_content;
    vtbl.get_ScrollOffset = get_offset;

    var args = FakeArgs{
        .vtbl = &vtbl,
        .offset = 123.5,
        .answer_iid = gen.IID_IAnnotatedScrollBarDetailLabelRequestedEventArgs,
    };
    try std.testing.expectEqual(@as(?f64, 123.5), annotatedScrollBarDetailLabelOf(@ptrCast(&args)));
    try std.testing.expectEqual(@as(?f64, 123.5), annotatedScrollBarDetailLabelOffsetOf(@ptrCast(&args)));

    args.answer_iid = abi.Guid.initString("00000000-0000-0000-0000-000000000000");
    try std.testing.expectEqual(@as(?f64, null), annotatedScrollBarDetailLabelOf(@ptrCast(&args)));

    try std.testing.expectEqual(@as(?f64, null), annotatedScrollBarDetailLabelOf(null));
    try std.testing.expect(!annotatedScrollBarDetailLabelSetContent(null, "x"));
}

const DragBox = extern struct {
    vtbl: *const gen.IPropertyValue_Vtbl,
    handle: ?abi.HSTRING,
};
const DragVec = extern struct {
    vtbl: *const collections.IVector_Vtbl,
    box: *DragBox,
    get_at_calls: *usize,
};
const DragItemsArgs = extern struct {
    vtbl: *const gen.IDragItemsStartingEventArgs_Vtbl,
    vec: *DragVec,
};
const DragItemsCtx = struct {
    args: DragItemsArgs,
    box: DragBox,
    vec: DragVec,
    args_vtbl: gen.IDragItemsStartingEventArgs_Vtbl,
    vec_vtbl: collections.IVector_Vtbl,
    pv_vtbl: gen.IPropertyValue_Vtbl,
    get_at_calls: usize = 0,
};

fn dragBoxQuery(p: *anyopaque, iid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
    if (std.mem.eql(u8, std.mem.asBytes(iid), std.mem.asBytes(&gen.IID_IPropertyValue))) {
        out.* = p;
        return abi.hrFromBits(abi.S_OK);
    }
    out.* = p;
    return abi.hrFromBits(abi.E_NOINTERFACE);
}
fn dragBoxGetString(p: *anyopaque, out: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
    const b: *DragBox = @ptrCast(@alignCast(p));
    out.* = b.handle;
    return abi.hrFromBits(abi.S_OK);
}
fn dragVecGetSize(_: *anyopaque, out: *u32) callconv(.winapi) abi.HRESULT {
    out.* = 1;
    return abi.hrFromBits(abi.S_OK);
}
fn dragVecGetAt(p: *anyopaque, index: u32, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
    const v: *DragVec = @ptrCast(@alignCast(p));
    v.get_at_calls.* += 1;
    if (index != 0) {
        out.* = null;
        return abi.hrFromBits(abi.E_INVALIDARG);
    }
    out.* = @ptrCast(v.box);
    return abi.hrFromBits(abi.S_OK);
}
fn dragItemsQuery(p: *anyopaque, iid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
    if (std.mem.eql(u8, std.mem.asBytes(iid), std.mem.asBytes(&gen.IID_IDragItemsStartingEventArgs))) {
        out.* = p;
        return abi.hrFromBits(abi.S_OK);
    }
    out.* = p;
    return abi.hrFromBits(abi.E_NOINTERFACE);
}
fn dragItemsGetItems(p: *anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
    const a: *DragItemsArgs = @ptrCast(@alignCast(p));
    out.* = @ptrCast(a.vec);
    return abi.hrFromBits(abi.S_OK);
}
fn dragVecQuery(p: *anyopaque, iid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
    if (std.mem.eql(u8, std.mem.asBytes(iid), std.mem.asBytes(&collections.IID_IVector_IInspectable))) {
        out.* = p;
        return abi.hrFromBits(abi.S_OK);
    }
    out.* = p;
    return abi.hrFromBits(abi.E_NOINTERFACE);
}

test "#206 dragItemsStartingTextOf reads the first item through the fake vtable chain" {
    const a = std.testing.allocator;
    var hs = hstring.HString.initUtf8(a, "dragged item") catch return;
    defer hs.deinit();
    var ctx: DragItemsCtx = undefined;
    ctx.get_at_calls = 0;
    ctx.args_vtbl = undefined;
    ctx.args_vtbl.base = .{
        .base = .{ .QueryInterface = dragItemsQuery, .AddRef = DragProbe.addRef, .Release = DragProbe.release },
        .GetIids = undefined,
        .GetRuntimeClassName = undefined,
        .GetTrustLevel = undefined,
    };
    ctx.args_vtbl.get_Items = dragItemsGetItems;
    ctx.vec_vtbl = undefined;
    ctx.vec_vtbl.base = .{
        .base = .{ .QueryInterface = dragVecQuery, .AddRef = DragProbe.addRef, .Release = DragProbe.release },
        .GetIids = undefined,
        .GetRuntimeClassName = undefined,
        .GetTrustLevel = undefined,
    };
    ctx.vec_vtbl.get_Size = dragVecGetSize;
    ctx.vec_vtbl.GetAt = dragVecGetAt;
    ctx.pv_vtbl = undefined;
    ctx.pv_vtbl.base = .{
        .base = .{ .QueryInterface = dragBoxQuery, .AddRef = DragProbe.addRef, .Release = DragProbe.release },
        .GetIids = undefined,
        .GetRuntimeClassName = undefined,
        .GetTrustLevel = undefined,
    };
    ctx.pv_vtbl.GetString = dragBoxGetString;
    ctx.box = .{ .vtbl = &ctx.pv_vtbl, .handle = hs.handle };
    ctx.vec = .{ .vtbl = &ctx.vec_vtbl, .box = &ctx.box, .get_at_calls = &ctx.get_at_calls };
    ctx.args = .{ .vtbl = &ctx.args_vtbl, .vec = &ctx.vec };

    const snap = dragItemsStartingTextOf(@ptrCast(&ctx.args));
    try std.testing.expectEqualStrings("dragged item", snap.slice());
    try std.testing.expectEqual(@as(usize, 1), ctx.get_at_calls);
}

pub fn breadcrumbItemClickedIndexOf(args: ?*anyopaque) i32 {
    const obj = args orelse return -1;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    const iid = abi.Guid.initString("1ceea503-365e-580d-bcd4-e9ad0248f6b5");
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &iid, &raw)) catch return -1;
    const Args = extern struct {
        base: abi.IInspectable_Vtbl,
        get_Index: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
        get_Item: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    };
    var ea = abi.ComPtr(Args).init(raw, abi.currentThreadId());
    defer ea.deinit();
    var index: i32 = -1;
    abi.check(ea.vtbl.get_Index(ea.ptr, &index)) catch return -1;
    return index;
}

pub fn tabViewCloseRequestedIndexOf(sender: ?*anyopaque, args: ?*anyopaque) i32 {
    const a = args orelse return -1;
    const s = sender orelse return -1;
    const CloseArgs = extern struct {
        base: abi.IInspectable_Vtbl,
        get_Item: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        get_Tab: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    };
    const args_iid = abi.Guid.initString("d56ab9b2-e264-5c7e-a1cb-e41a16a6c6c6");
    const args_base = abi.ComPtr(abi.IInspectable_Vtbl).init(a, abi.currentThreadId());
    var args_raw: *anyopaque = undefined;
    abi.check(args_base.vtbl.base.QueryInterface(args_base.ptr, &args_iid, &args_raw)) catch return -1;
    var ea = abi.ComPtr(CloseArgs).init(args_raw, abi.currentThreadId());
    defer ea.deinit();
    var tab_raw: ?*anyopaque = null;
    abi.check(ea.vtbl.get_Tab(ea.ptr, &tab_raw)) catch return -1;
    const tab_obj = tab_raw orelse return -1;
    var tab = abi.ComPtr(abi.IInspectable_Vtbl).init(tab_obj, abi.currentThreadId());
    defer tab.deinit();

    const sender_base = abi.ComPtr(abi.IInspectable_Vtbl).init(s, abi.currentThreadId());
    var tv_raw: *anyopaque = undefined;
    abi.check(sender_base.vtbl.base.QueryInterface(sender_base.ptr, &gen.IID_ITabView, &tv_raw)) catch return -1;
    var tv = abi.ComPtr(gen.ITabView_Vtbl).init(tv_raw, abi.currentThreadId());
    defer tv.deinit();
    var items_raw: ?*anyopaque = null;
    abi.check(tv.vtbl.get_TabItems(tv.ptr, &items_raw)) catch return -1;
    const items_obj = items_raw orelse return -1;
    var items = abi.ComPtr(abi.IInspectable_Vtbl).init(items_obj, abi.currentThreadId());
    defer items.deinit();
    var vec_raw: *anyopaque = undefined;
    abi.check(items.vtbl.base.QueryInterface(items.ptr, &collections.IID_IVector_IInspectable, &vec_raw)) catch return -1;
    var vec = abi.ComPtr(collections.IVector_Vtbl).init(vec_raw, abi.currentThreadId());
    defer vec.deinit();
    var index: u32 = 0;
    var found = false;
    abi.check(vec.vtbl.IndexOf(vec.ptr, tab.ptr, &index, &found)) catch return -1;
    return if (found) @intCast(index) else -1;
}

pub const NavSelectionSnapshot = struct {
    is_settings_selected: bool = false,
    selected_tag: Text = .{},
};

pub fn navSelectionChangedOf(args: ?*anyopaque) NavSelectionSnapshot {
    var out = NavSelectionSnapshot{};
    const obj = args orelse return out;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_INavigationViewSelectionChangedEventArgs, &raw)) catch return out;
    var ea = abi.ComPtr(gen.INavigationViewSelectionChangedEventArgs_Vtbl).init(raw, abi.currentThreadId());
    defer ea.deinit();
    abi.check(ea.vtbl.get_IsSettingsSelected(ea.ptr, &out.is_settings_selected)) catch {};
    if (out.is_settings_selected) return out;
    var selected: ?*anyopaque = null;
    abi.check(ea.vtbl.get_SelectedItem(ea.ptr, &selected)) catch return out;
    const item = selected orelse return out;
    out.selected_tag = tagOfElement(item);
    return out;
}

pub const AcceleratorSnapshot = struct {
    key: i32 = 0,
    modifiers: i32 = 0,
};

pub fn keyboardAcceleratorKeyOf(sender: ?*anyopaque) AcceleratorSnapshot {
    var out = AcceleratorSnapshot{};
    const obj = sender orelse return out;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    const iid = abi.Guid.initString("6f8bf1e2-4e91-5cf9-a6be-4770caf3d770");
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &iid, &raw)) catch return out;
    const Accel = extern struct {
        base: abi.IInspectable_Vtbl,
        get_Key: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
        put_Key: *const fn (*anyopaque, i32) callconv(.winapi) abi.HRESULT,
        get_Modifiers: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
    };
    var accel = abi.ComPtr(Accel).init(raw, abi.currentThreadId());
    defer accel.deinit();
    abi.check(accel.vtbl.get_Key(accel.ptr, &out.key)) catch return out;
    abi.check(accel.vtbl.get_Modifiers(accel.ptr, &out.modifiers)) catch return out;
    return out;
}

pub const CommandSnapshot = struct {
    label: [128]u8 = undefined,
    label_len: usize = 0,
    description: [256]u8 = undefined,
    description_len: usize = 0,

    pub fn labelSlice(self: *const CommandSnapshot) []const u8 {
        return self.label[0..self.label_len];
    }
    pub fn descriptionSlice(self: *const CommandSnapshot) []const u8 {
        return self.description[0..self.description_len];
    }
};

pub fn commandExecuteOf(sender: ?*anyopaque) CommandSnapshot {
    var out = CommandSnapshot{};
    const obj = sender orelse return out;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IXamlUICommand, &raw)) catch return out;
    var cmd = abi.ComPtr(gen.IXamlUICommand_Vtbl).init(raw, abi.currentThreadId());
    defer cmd.deinit();

    var hs: ?abi.HSTRING = null;
    defer if (hs) |h| {
        var owned = hstring.HString{ .handle = h };
        owned.deinit();
    };
    abi.check(cmd.vtbl.get_Label(cmd.ptr, &hs)) catch return out;
    if (hs) |h| {
        var view = hstring.HString{ .handle = h };
        if (view.wide()) |wide|
            out.label_len = hstring.utf16ToUtf8Buf(&out.label, wide);
    }

    if (hs) |h| {
        var owned = hstring.HString{ .handle = h };
        owned.deinit();
        hs = null;
    }
    abi.check(cmd.vtbl.get_Description(cmd.ptr, &hs)) catch return out;
    if (hs) |h| {
        var view = hstring.HString{ .handle = h };
        if (view.wide()) |wide|
            out.description_len = hstring.utf16ToUtf8Buf(&out.description, wide);
    }
    return out;
}

test "W3 navigation readers soft-fail on null args/sender" {
    try std.testing.expectEqual(@as(i32, -1), breadcrumbItemClickedIndexOf(null));
    try std.testing.expectEqual(@as(i32, -1), tabViewCloseRequestedIndexOf(null, null));
    try std.testing.expectEqual(@as(i32, -1), tabViewCloseRequestedIndexOf(@ptrFromInt(1), null));
    const nav = navSelectionChangedOf(null);
    try std.testing.expect(!nav.is_settings_selected);
    try std.testing.expectEqual(@as(usize, 0), nav.selected_tag.len);
    const accel = keyboardAcceleratorKeyOf(null);
    try std.testing.expectEqual(@as(i32, 0), accel.key);
    try std.testing.expectEqual(@as(i32, 0), accel.modifiers);
}

test "W3 keyboardAcceleratorKeyOf soft-fails for a non-KeyboardAccelerator sender" {
    const Stubs = struct {
        fn query(_: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
        fn addRef(_: *anyopaque) callconv(.winapi) u32 {
            return 2;
        }
        fn release(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
        fn getIids(_: *anyopaque, _: ?*u32, _: [*]?*abi.Guid) callconv(.winapi) abi.HRESULT {
            return abi.hrFromBits(abi.S_OK);
        }
        fn getRuntimeClassName(_: *anyopaque, _: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
            return abi.hrFromBits(abi.S_OK);
        }
        fn getTrustLevel(_: *anyopaque, _: *?abi.TrustLevel) callconv(.winapi) abi.HRESULT {
            return abi.hrFromBits(abi.S_OK);
        }
    };
    var vtbl = abi.IInspectable_Vtbl{
        .base = .{ .QueryInterface = Stubs.query, .AddRef = Stubs.addRef, .Release = Stubs.release },
        .GetIids = Stubs.getIids,
        .GetRuntimeClassName = Stubs.getRuntimeClassName,
        .GetTrustLevel = Stubs.getTrustLevel,
    };
    var vtable_ptr: *const abi.IInspectable_Vtbl = &vtbl;
    const foreign: *anyopaque = @ptrCast(&vtable_ptr);
    const snap = keyboardAcceleratorKeyOf(foreign);
    try std.testing.expectEqual(@as(i32, 0), snap.key);
    try std.testing.expectEqual(@as(i32, 0), snap.modifiers);
}

test "W8 commandExecuteOf soft-fails for a non-XamlUICommand sender" {
    const Stubs = struct {
        fn query(_: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
        fn addRef(_: *anyopaque) callconv(.winapi) u32 {
            return 2;
        }
        fn release(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
        fn getIids(_: *anyopaque, _: ?*u32, _: [*]?*abi.Guid) callconv(.winapi) abi.HRESULT {
            return abi.hrFromBits(abi.S_OK);
        }
        fn getRuntimeClassName(_: *anyopaque, _: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
            return abi.hrFromBits(abi.S_OK);
        }
        fn getTrustLevel(_: *anyopaque, _: *?abi.TrustLevel) callconv(.winapi) abi.HRESULT {
            return abi.hrFromBits(abi.S_OK);
        }
    };
    var vtbl = abi.IInspectable_Vtbl{
        .base = .{ .QueryInterface = Stubs.query, .AddRef = Stubs.addRef, .Release = Stubs.release },
        .GetIids = Stubs.getIids,
        .GetRuntimeClassName = Stubs.getRuntimeClassName,
        .GetTrustLevel = Stubs.getTrustLevel,
    };
    var vtable_ptr: *const abi.IInspectable_Vtbl = &vtbl;
    const foreign: *anyopaque = @ptrCast(&vtable_ptr);
    const snap = commandExecuteOf(foreign);
    try std.testing.expectEqual(@as(usize, 0), snap.label_len);
    try std.testing.expectEqual(@as(usize, 0), snap.description_len);
    const nil = commandExecuteOf(null);
    try std.testing.expectEqual(@as(usize, 0), nil.labelSlice().len);
}

test "W3 breadcrumbItemClickedIndexOf soft-fails for a non-args object" {
    const Stubs = struct {
        fn query(_: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
        fn addRef(_: *anyopaque) callconv(.winapi) u32 {
            return 2;
        }
        fn release(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
        fn getIids(_: *anyopaque, _: ?*u32, _: [*]?*abi.Guid) callconv(.winapi) abi.HRESULT {
            return abi.hrFromBits(abi.S_OK);
        }
        fn getRuntimeClassName(_: *anyopaque, _: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
            return abi.hrFromBits(abi.S_OK);
        }
        fn getTrustLevel(_: *anyopaque, _: *?abi.TrustLevel) callconv(.winapi) abi.HRESULT {
            return abi.hrFromBits(abi.S_OK);
        }
    };
    var vtbl = abi.IInspectable_Vtbl{
        .base = .{ .QueryInterface = Stubs.query, .AddRef = Stubs.addRef, .Release = Stubs.release },
        .GetIids = Stubs.getIids,
        .GetRuntimeClassName = Stubs.getRuntimeClassName,
        .GetTrustLevel = Stubs.getTrustLevel,
    };
    var vtable_ptr: *const abi.IInspectable_Vtbl = &vtbl;
    const foreign: *anyopaque = @ptrCast(&vtable_ptr);
    try std.testing.expectEqual(@as(i32, -1), breadcrumbItemClickedIndexOf(foreign));
}

fn queryArgs(comptime Vtbl: type, iid: *const abi.Guid, args: ?*anyopaque) ?abi.ComPtr(Vtbl) {
    const obj = args orelse return null;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &raw)) catch return null;
    return abi.ComPtr(Vtbl).init(raw, abi.currentThreadId());
}

fn vectorCount(obj: ?*anyopaque) i32 {
    const o = obj orelse return -1;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(o, abi.currentThreadId());
    var raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &collections.IID_IVector_IInspectable, &raw)) catch return -1;
    var vec = abi.ComPtr(collections.IVector_Vtbl).init(raw, abi.currentThreadId());
    defer vec.deinit();
    var size: u32 = 0;
    abi.check(vec.vtbl.get_Size(vec.ptr, &size)) catch return -1;
    return @intCast(size);
}

pub const TabTearOutArgs = struct {
    items_count: i32 = -1,
    tabs_count: i32 = -1,
    new_window_id: u64 = 0,
    valid: bool = false,
};

pub fn tabTearOutRequestedOf(args: ?*anyopaque) TabTearOutArgs {
    var ev = queryArgs(gen.ITabViewTabTearOutRequestedEventArgs_Vtbl, &gen.IID_ITabViewTabTearOutRequestedEventArgs, args) orelse return .{};
    defer ev.deinit();
    var out = TabTearOutArgs{ .valid = true };
    var items: ?*anyopaque = null;
    abi.check(ev.vtbl.get_Items(ev.ptr, &items)) catch {};
    out.items_count = vectorCount(items);
    var tabs: ?*anyopaque = null;
    abi.check(ev.vtbl.get_Tabs(ev.ptr, &tabs)) catch {};
    out.tabs_count = vectorCount(tabs);
    var wid: gen.WindowId = .{ .Value = 0 };
    abi.check(ev.vtbl.get_NewWindowId(ev.ptr, &wid)) catch {};
    out.new_window_id = wid.Value;
    return out;
}

pub fn tabTearOutWindowRequestedOf(args: ?*anyopaque) TabTearOutArgs {
    var ev = queryArgs(gen.ITabViewTabTearOutWindowRequestedEventArgs_Vtbl, &gen.IID_ITabViewTabTearOutWindowRequestedEventArgs, args) orelse return .{};
    defer ev.deinit();
    var out = TabTearOutArgs{ .valid = true };
    var items: ?*anyopaque = null;
    abi.check(ev.vtbl.get_Items(ev.ptr, &items)) catch {};
    out.items_count = vectorCount(items);
    var tabs: ?*anyopaque = null;
    abi.check(ev.vtbl.get_Tabs(ev.ptr, &tabs)) catch {};
    out.tabs_count = vectorCount(tabs);
    var wid: gen.WindowId = .{ .Value = 0 };
    abi.check(ev.vtbl.get_NewWindowId(ev.ptr, &wid)) catch {};
    out.new_window_id = wid.Value;
    return out;
}

pub fn tabTearOutWindowRequestedSetId(args: ?*anyopaque, value: u64) bool {
    var ev = queryArgs(gen.ITabViewTabTearOutWindowRequestedEventArgs_Vtbl, &gen.IID_ITabViewTabTearOutWindowRequestedEventArgs, args) orelse return false;
    defer ev.deinit();
    abi.check(ev.vtbl.put_NewWindowId(ev.ptr, gen.WindowId{ .Value = value })) catch return false;
    return true;
}

pub const TabDropArgs = struct {
    items_count: i32 = -1,
    tabs_count: i32 = -1,
    drop_index: i32 = -1,
    allow_drop: bool = false,
    valid: bool = false,
};

pub fn externalTornOutTabsDroppingOf(args: ?*anyopaque) TabDropArgs {
    var ev = queryArgs(gen.ITabViewExternalTornOutTabsDroppingEventArgs_Vtbl, &gen.IID_ITabViewExternalTornOutTabsDroppingEventArgs, args) orelse return .{};
    defer ev.deinit();
    var out = TabDropArgs{ .valid = true };
    var items: ?*anyopaque = null;
    abi.check(ev.vtbl.get_Items(ev.ptr, &items)) catch {};
    out.items_count = vectorCount(items);
    var tabs: ?*anyopaque = null;
    abi.check(ev.vtbl.get_Tabs(ev.ptr, &tabs)) catch {};
    out.tabs_count = vectorCount(tabs);
    abi.check(ev.vtbl.get_DropIndex(ev.ptr, &out.drop_index)) catch {};
    abi.check(ev.vtbl.get_AllowDrop(ev.ptr, &out.allow_drop)) catch {};
    return out;
}

pub fn externalTornOutTabsDroppedOf(args: ?*anyopaque) TabDropArgs {
    var ev = queryArgs(gen.ITabViewExternalTornOutTabsDroppedEventArgs_Vtbl, &gen.IID_ITabViewExternalTornOutTabsDroppedEventArgs, args) orelse return .{};
    defer ev.deinit();
    var out = TabDropArgs{ .valid = true };
    var items: ?*anyopaque = null;
    abi.check(ev.vtbl.get_Items(ev.ptr, &items)) catch {};
    out.items_count = vectorCount(items);
    var tabs: ?*anyopaque = null;
    abi.check(ev.vtbl.get_Tabs(ev.ptr, &tabs)) catch {};
    out.tabs_count = vectorCount(tabs);
    abi.check(ev.vtbl.get_DropIndex(ev.ptr, &out.drop_index)) catch {};
    return out;
}

pub fn externalTornOutTabsDroppingSetAllowDrop(args: ?*anyopaque, allow: bool) bool {
    var ev = queryArgs(gen.ITabViewExternalTornOutTabsDroppingEventArgs_Vtbl, &gen.IID_ITabViewExternalTornOutTabsDroppingEventArgs, args) orelse return false;
    defer ev.deinit();
    abi.check(ev.vtbl.put_AllowDrop(ev.ptr, allow)) catch return false;
    return true;
}

pub const TabDroppedOutsideArgs = struct {
    header: Text = .{},
    valid: bool = false,
};

pub fn tabDroppedOutsideOf(args: ?*anyopaque) TabDroppedOutsideArgs {
    var ev = queryArgs(gen.ITabViewTabDroppedOutsideEventArgs_Vtbl, &gen.IID_ITabViewTabDroppedOutsideEventArgs, args) orelse return .{};
    defer ev.deinit();
    var tab: ?*anyopaque = null;
    abi.check(ev.vtbl.get_Tab(ev.ptr, &tab)) catch return .{};
    const t = tab orelse return .{};
    var tvi = queryArgs(gen.ITabViewItem_Vtbl, &gen.IID_ITabViewItem, t) orelse return .{};
    defer tvi.deinit();
    var header: ?*anyopaque = null;
    abi.check(tvi.vtbl.get_Header(tvi.ptr, &header)) catch return .{};
    return .{ .header = boxedStringTextOf(header), .valid = true };
}

test "W5 tear-out args readers soft-fail on null/wrong args (negative cases)" {
    const tear = tabTearOutRequestedOf(null);
    try std.testing.expect(!tear.valid);
    try std.testing.expectEqual(@as(i32, -1), tear.items_count);
    try std.testing.expectEqual(@as(u64, 0), tear.new_window_id);
    const win = tabTearOutWindowRequestedOf(null);
    try std.testing.expect(!win.valid);
    try std.testing.expect(!tabTearOutWindowRequestedSetId(null, 1));
    const dropping = externalTornOutTabsDroppingOf(null);
    try std.testing.expect(!dropping.valid);
    try std.testing.expect(!externalTornOutTabsDroppingSetAllowDrop(null, true));
    const dropped = externalTornOutTabsDroppedOf(null);
    try std.testing.expect(!dropped.valid);
    const outside = tabDroppedOutsideOf(null);
    try std.testing.expect(!outside.valid);
    try std.testing.expectEqual(@as(usize, 0), outside.header.slice().len);
    try std.testing.expectEqual(@as(i32, -1), vectorCount(null));
}

pub const ContainerContentChangingArgs = struct {
    item_index: i32 = -1,
    phase: u32 = 0,
    in_recycle_queue: bool = false,
    handled: bool = false,
    valid: bool = false,
};

pub fn containerContentChangingOf(args: ?*anyopaque) ContainerContentChangingArgs {
    var out = ContainerContentChangingArgs{};
    var ea = queryArgs(
        gen.IContainerContentChangingEventArgs_Vtbl,
        &gen.IID_IContainerContentChangingEventArgs,
        args,
    ) orelse return out;
    defer ea.deinit();
    abi.check(ea.vtbl.get_ItemIndex(ea.ptr, &out.item_index)) catch return .{};
    abi.check(ea.vtbl.get_Phase(ea.ptr, &out.phase)) catch return .{};
    abi.check(ea.vtbl.get_InRecycleQueue(ea.ptr, &out.in_recycle_queue)) catch return .{};
    abi.check(ea.vtbl.get_Handled(ea.ptr, &out.handled)) catch return .{};
    out.valid = true;
    return out;
}

pub const AccessKeyInvokedArgs = struct {
    handled: bool = false,
    valid: bool = false,
};

pub fn accessKeyInvokedOf(args: ?*anyopaque) AccessKeyInvokedArgs {
    var out = AccessKeyInvokedArgs{};
    var ea = queryArgs(gen.IAccessKeyInvokedEventArgs_Vtbl, &gen.IID_IAccessKeyInvokedEventArgs, args) orelse return out;
    defer ea.deinit();
    abi.check(ea.vtbl.get_Handled(ea.ptr, &out.handled)) catch return .{};
    out.valid = true;
    return out;
}

pub const AccessKeyDisplayRequestedArgs = struct {
    pressed_keys: Text = .{},
    valid: bool = false,
};

pub fn accessKeyDisplayRequestedOf(args: ?*anyopaque) AccessKeyDisplayRequestedArgs {
    var out = AccessKeyDisplayRequestedArgs{};
    var ea = queryArgs(
        gen.IAccessKeyDisplayRequestedEventArgs_Vtbl,
        &gen.IID_IAccessKeyDisplayRequestedEventArgs,
        args,
    ) orelse return out;
    defer ea.deinit();
    var raw: ?abi.HSTRING = null;
    abi.check(ea.vtbl.get_PressedKeys(ea.ptr, &raw)) catch return .{};
    const hs = raw orelse return .{};
    var owned = hstring.HString{ .handle = hs };
    defer owned.deinit();
    const wide = owned.wide() orelse return .{};
    out.pressed_keys.truncated = hstring.utf16ToUtf8Len(wide) > out.pressed_keys.buf.len;
    out.pressed_keys.len = hstring.utf16ToUtf8Buf(&out.pressed_keys.buf, wide);
    out.valid = true;
    return out;
}

test "W9: typed args readers soft-fail on null/wrong args (negative cases)" {
    const ccc = containerContentChangingOf(null);
    try std.testing.expect(!ccc.valid);
    try std.testing.expectEqual(@as(i32, -1), ccc.item_index);
    const invoked = accessKeyInvokedOf(null);
    try std.testing.expect(!invoked.valid);
    try std.testing.expect(!invoked.handled);
    const display = accessKeyDisplayRequestedOf(null);
    try std.testing.expect(!display.valid);
    try std.testing.expectEqual(@as(usize, 0), display.pressed_keys.slice().len);
}

test "W9: typed args readers reject a foreign IInspectable (negative case)" {
    const Stubs = struct {
        fn query(_: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
        fn addRef(_: *anyopaque) callconv(.winapi) u32 {
            return 2;
        }
        fn release(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
        fn getIids(_: *anyopaque, _: ?*u32, _: [*]?*abi.Guid) callconv(.winapi) abi.HRESULT {
            return abi.hrFromBits(abi.S_OK);
        }
        fn getRuntimeClassName(_: *anyopaque, _: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
            return abi.hrFromBits(abi.S_OK);
        }
        fn getTrustLevel(_: *anyopaque, _: *?abi.TrustLevel) callconv(.winapi) abi.HRESULT {
            return abi.hrFromBits(abi.S_OK);
        }
    };
    var vtbl = abi.IInspectable_Vtbl{
        .base = .{ .QueryInterface = Stubs.query, .AddRef = Stubs.addRef, .Release = Stubs.release },
        .GetIids = Stubs.getIids,
        .GetRuntimeClassName = Stubs.getRuntimeClassName,
        .GetTrustLevel = Stubs.getTrustLevel,
    };
    var vtable_ptr: *const abi.IInspectable_Vtbl = &vtbl;
    const foreign: *anyopaque = @ptrCast(&vtable_ptr);
    try std.testing.expect(!containerContentChangingOf(foreign).valid);
    try std.testing.expect(!accessKeyInvokedOf(foreign).valid);
    try std.testing.expect(!accessKeyDisplayRequestedOf(foreign).valid);
}

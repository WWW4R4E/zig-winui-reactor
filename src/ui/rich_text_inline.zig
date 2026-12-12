const std = @import("std");
const a = std.heap.page_allocator;

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const HString = hstring.HString;
const log = @import("zig_winrt").log;
const piid = @import("zig_winrt").piid;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

const collections = @import("../winrt/gen_collections.zig");
const clipboard_data = @import("clipboard_data.zig");
const ir = @import("ir.zig");

fn queryInterface(obj: *anyopaque, iid: *const abi.Guid, comptime V: type) !abi.ComPtr(V) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(V).init(out, abi.currentThreadId());
}

fn comRelease(ptr: *anyopaque) void {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(ptr, abi.currentThreadId());
    _ = base.vtbl.base.Release(base.ptr);
}

fn releaseObj(ptr: ?*anyopaque) void {
    if (ptr) |p| comRelease(p);
}

fn activate(class_id: []const u8, iid: *const abi.Guid, comptime V: type) !abi.ComPtr(V) {
    var hs = try HString.initUtf8(a, class_id);
    defer hs.deinit();
    var raw: *w.system.win_rt.IInspectable = undefined;
    try abi.check(core.RoActivateInstance(hs.handle, &raw));
    const raw_ptr: *anyopaque = @ptrCast(raw);
    const result = try queryInterface(raw_ptr, iid, V);
    comRelease(raw_ptr);
    return result;
}

fn makeFontFamily(name: []const u8) !*anyopaque {
    var cid = try HString.initUtf8(a, gen.class_id_FontFamily);
    defer cid.deinit();
    var factory_raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IFontFamilyFactory, &factory_raw));
    var factory = abi.ComPtr(gen.IFontFamilyFactory_Vtbl).init(factory_raw, abi.currentThreadId());
    defer factory.deinit();
    var hs = try HString.initUtf8(a, name);
    defer hs.deinit();
    var inner: ?*anyopaque = null;
    var instance: ?*anyopaque = null;
    try abi.check(factory.vtbl.CreateInstanceWithName(factory.ptr, hs.handle, null, @ptrCast(&inner), &instance));
    return instance.?;
}

const IID_IInlineUIContainer = abi.Guid.initString("d529bef6-c05a-5bad-85e8-640127cf86f5");
const IInlineUIContainer_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Child: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    put_Child: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
};
const IID_IImageSource = abi.Guid.initString("6c2038f6-d6d5-55e9-9b9e-082f12dbff60");

pub const InlineImageSpec = ir.RichInlineImageSpec;

fn makeInlineImage(spec: InlineImageSpec) !*anyopaque {
    var bitmap = try activate(gen.class_id_BitmapImage, &gen.IID_IBitmapImage, gen.IBitmapImage_Vtbl);
    defer bitmap.deinit();
    const uri_obj = try clipboard_data.createUri(a, spec.uri);
    defer releaseObj(uri_obj);
    try abi.check(bitmap.vtbl.put_UriSource(bitmap.ptr, uri_obj));

    var image_src = try queryInterface(bitmap.ptr, &IID_IImageSource, abi.IInspectable_Vtbl);
    defer image_src.deinit();
    var image = try activate(gen.class_id_Image, &gen.IID_IImage, gen.IImage_Vtbl);
    errdefer image.deinit();
    try abi.check(image.vtbl.put_Source(image.ptr, image_src.ptr));
    if (spec.width != 0 or spec.height != 0) {
        var fe = try queryInterface(image.ptr, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
        defer fe.deinit();
        if (spec.width != 0) try abi.check(fe.vtbl.put_Width(fe.ptr, spec.width));
        if (spec.height != 0) try abi.check(fe.vtbl.put_Height(fe.ptr, spec.height));
    }

    var container = try activate("Microsoft.UI.Xaml.Documents.InlineUIContainer", &IID_IInlineUIContainer, IInlineUIContainer_Vtbl);
    errdefer container.deinit();
    var ui_el = try queryInterface(image.ptr, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
    defer ui_el.deinit();
    try abi.check(container.vtbl.put_Child(container.ptr, ui_el.ptr));
    return container.ptr;
}

pub const LinkSpec = ir.RichLinkSpec;
pub const RunSpec = ir.RichRunSpec;

const normal_weight = gen.FontWeight{ .Weight = 400 };
const semi_bold_weight = gen.FontWeight{ .Weight = 600 };
const bold_weight = gen.FontWeight{ .Weight = 700 };
const font_style_italic: i32 = 1;
const text_deco_underline: i32 = 1;

fn makeRun(spec: RunSpec) !*anyopaque {
    var run = try activate(gen.class_id_Run, &gen.IID_IRun, gen.IRun_Vtbl);
    errdefer run.deinit();
    var ht = try HString.initUtf8(a, spec.text);
    defer ht.deinit();
    try abi.check(run.vtbl.put_Text(run.ptr, ht.handle));

    var te = try queryInterface(run.ptr, &gen.IID_ITextElement, gen.ITextElement_Vtbl);
    defer te.deinit();
    if (spec.bold) try abi.check(te.vtbl.put_FontWeight(te.ptr, bold_weight));
    if (spec.semi_bold) try abi.check(te.vtbl.put_FontWeight(te.ptr, semi_bold_weight));
    if (spec.italic) try abi.check(te.vtbl.put_FontStyle(te.ptr, font_style_italic));
    if (spec.underline) try abi.check(te.vtbl.put_TextDecorations(te.ptr, text_deco_underline));
    if (spec.font_family) |name| {
        const ff = try makeFontFamily(name);
        defer releaseObj(ff);
        try abi.check(te.vtbl.put_FontFamily(te.ptr, ff));
    }
    return run.ptr;
}

const click_iid_pinterface = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Documents.Hyperlink;{ac09bd16-cdfa-54c2-8d03-a474181545b1});rc(Microsoft.UI.Xaml.Documents.HyperlinkClickEventArgs;{f8f89552-873d-5ef5-82bf-c79a9509b07c}))",
);
const click_iid_rc = piid.fromSignature(
    "rc(Windows.Foundation.TypedEventHandler`2;rc(Microsoft.UI.Xaml.Documents.Hyperlink);rc(Microsoft.UI.Xaml.Documents.HyperlinkClickEventArgs))",
);
const iid_iunknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");
const iid_iagile = abi.Guid.initString("94ea2b94-e9cc-49e0-c0ff-ee64ca8f5b90");

const ClickHandler = struct {
    const Self = @This();
    vtbl: *const Vtbl = &static_vtbl,
    refcount: u32 = 1,
    handler: ir.HandlerRef,

    pub const Vtbl = extern struct {
        base: abi.IUnknown_Vtbl,
        Invoke: *const fn (*anyopaque, ?*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    };
    const static_vtbl: Vtbl = .{
        .base = .{ .QueryInterface = qi, .AddRef = addRef, .Release = release },
        .Invoke = invokeThunk,
    };
    fn create(handler: ir.HandlerRef) !*Self {
        const p = try a.create(Self);
        p.* = .{ .handler = handler };
        return p;
    }
    fn guidEq(x: *const abi.Guid, y: *const abi.Guid) bool {
        return std.mem.eql(u8, std.mem.asBytes(x), std.mem.asBytes(y));
    }
    fn qi(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *Self = @ptrCast(@alignCast(self));
        if (guidEq(riid, &click_iid_pinterface) or guidEq(riid, &click_iid_rc) or
            guidEq(riid, &iid_iunknown) or guidEq(riid, &iid_iagile))
        {
            _ = s.vtbl.base.AddRef(self);
            out.* = self;
            return abi.hrFromBits(abi.S_OK);
        }
        @as(*?*anyopaque, @ptrCast(out)).* = null;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn addRef(self: *anyopaque) callconv(.winapi) u32 {
        const s: *Self = @ptrCast(@alignCast(self));
        s.refcount += 1;
        return s.refcount;
    }
    fn release(self: *anyopaque) callconv(.winapi) u32 {
        const s: *Self = @ptrCast(@alignCast(self));
        s.refcount -= 1;
        const n = s.refcount;
        if (n == 0) a.destroy(s);
        return n;
    }
    fn invokeThunk(self: *anyopaque, sender: ?*anyopaque, args: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        const s: *Self = @ptrCast(@alignCast(self));
        _ = s.handler.invoke(s.handler.ctx, sender, args);
        return abi.hrFromBits(abi.S_OK);
    }
};

fn wrapRunInHyperlink(run: *anyopaque, link: LinkSpec) !*anyopaque {
    var hl = try activate(gen.class_id_Hyperlink, &gen.IID_IHyperlink, gen.IHyperlink_Vtbl);
    errdefer hl.deinit();

    const uri_obj = try clipboard_data.createUri(a, link.uri);
    defer releaseObj(uri_obj);
    try abi.check(hl.vtbl.put_NavigateUri(hl.ptr, uri_obj));
    try abi.check(hl.vtbl.put_UnderlineStyle(hl.ptr, link.underline_style));

    var span = try queryInterface(hl.ptr, &gen.IID_ISpan, gen.ISpan_Vtbl);
    defer span.deinit();
    var inlines_raw: ?*anyopaque = null;
    try abi.check(span.vtbl.get_Inlines(span.ptr, &inlines_raw));
    var inlines = collections.IVector.init(inlines_raw.?, abi.currentThreadId());
    defer inlines.deinit();
    try abi.check(inlines.vtbl.Append(inlines.ptr, run));

    if (link.click) |handler| {
        const ch = try ClickHandler.create(handler);
        var token: gen.EventRegistrationToken = undefined;
        try abi.check(hl.vtbl.add_Click(hl.ptr, @ptrCast(ch), &token));
    }
    return hl.ptr;
}

pub fn isDark(element: *anyopaque) bool {
    var fe = queryInterface(element, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl) catch return false;
    defer fe.deinit();
    var theme: i32 = 0;
    if (abi.check(fe.vtbl.get_ActualTheme(fe.ptr, &theme))) |_| return theme == 2 else |_| return false;
}

pub fn setTextSelectionEnabled(richtextblock: *anyopaque, enabled: bool) bool {
    var rtb = queryInterface(richtextblock, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl) catch return false;
    defer rtb.deinit();
    if (abi.check(rtb.vtbl.put_IsTextSelectionEnabled(rtb.ptr, enabled))) |_| return true else |e| {
        log.err("rich_text_inline: put_IsTextSelectionEnabled failed: {s} (host limitation)\n", .{@errorName(e)});
        return false;
    }
}

pub const ParagraphSpec = ir.RichParagraphSpec;

fn appendParagraph(blocks: *collections.IVector, spec: ParagraphSpec) void {
    var para = activate(gen.class_id_Paragraph, &gen.IID_IParagraph, gen.IParagraph_Vtbl) catch |e| {
        log.err("rich_text_inline: activate Paragraph failed: {s}\n", .{@errorName(e)});
        return;
    };
    if (spec.margin) |m| {
        if (queryInterface(para.ptr, &gen.IID_IBlock, gen.IBlock_Vtbl)) |block_unwrapped| {
            var block = block_unwrapped;
            defer block.deinit();
            abi.check(block.vtbl.put_Margin(block.ptr, gen.Thickness{
                .Left = m[0],
                .Top = m[1],
                .Right = m[2],
                .Bottom = m[3],
            })) catch |e| {
                log.err("rich_text_inline: put_Margin failed: {s}\n", .{@errorName(e)});
            };
        } else |e| {
            log.err("rich_text_inline: Paragraph QI IBlock failed: {s}\n", .{@errorName(e)});
        }
    }
    var inlines_raw: ?*anyopaque = null;
    abi.check(para.vtbl.get_Inlines(para.ptr, &inlines_raw)) catch |e| {
        log.err("rich_text_inline: Paragraph.get_Inlines failed: {s}\n", .{@errorName(e)});
        para.deinit();
        return;
    };
    var inlines = collections.IVector.init(inlines_raw.?, abi.currentThreadId());
    defer inlines.deinit();

    var count: usize = 0;
    for (spec.runs) |run_spec| {
        const element: ?*anyopaque = if (run_spec.image) |img_spec| blk: {
            break :blk makeInlineImage(img_spec) catch |e| {
                log.err("rich_text_inline: makeInlineImage at {d} failed: {s}\n", .{ count, @errorName(e) });
                break :blk null;
            };
        } else blk: {
            var run = makeRun(run_spec) catch |e| {
                log.err("rich_text_inline: makeRun at {d} failed: {s}\n", .{ count, @errorName(e) });
                break :blk null;
            };
            if (run_spec.link) |link| {
                run = wrapRunInHyperlink(run, link) catch |e| {
                    log.err("rich_text_inline: wrapRunInHyperlink at {d} failed: {s}\n", .{ count, @errorName(e) });
                    break :blk null;
                };
            }
            break :blk run;
        };
        const el = element orelse continue;
        abi.check(inlines.vtbl.Append(inlines.ptr, el)) catch |e| {
            log.err("rich_text_inline: Append at {d} failed: {s}\n", .{ count, @errorName(e) });
            continue;
        };
        count += 1;
    }
    abi.check(blocks.vtbl.Append(blocks.ptr, para.ptr)) catch |e| {
        log.err("rich_text_inline: Blocks.Append failed: {s}\n", .{@errorName(e)});
        para.deinit();
        return;
    };
    log.trace("rich_text_inline: {d} runs in a paragraph\n", .{count});
}

pub fn fillParagraphs(richtextblock: *anyopaque, paragraphs: []const ParagraphSpec) void {
    var rtb = queryInterface(richtextblock, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl) catch |e| {
        log.err("rich_text_inline: QI IRichTextBlock failed: {s}\n", .{@errorName(e)});
        return;
    };
    defer rtb.deinit();

    var blocks_raw: ?*anyopaque = null;
    abi.check(rtb.vtbl.get_Blocks(rtb.ptr, &blocks_raw)) catch |e| {
        log.err("rich_text_inline: get_Blocks failed: {s}\n", .{@errorName(e)});
        return;
    };
    var blocks = collections.IVector.init(blocks_raw.?, abi.currentThreadId());
    defer blocks.deinit();
    _ = blocks.vtbl.Clear(blocks.ptr);

    for (paragraphs) |spec| appendParagraph(&blocks, spec);
}

pub fn fill(richtextblock: *anyopaque, runs: []const RunSpec) void {
    const one = [_]ParagraphSpec{.{ .runs = runs }};
    fillParagraphs(richtextblock, &one);
}

test "RunSpec / LinkSpec / ParagraphSpec keep the gallery-facing field shapes" {
    const run = RunSpec{
        .text = "x",
        .bold = true,
        .semi_bold = false,
        .italic = false,
        .underline = false,
        .font_family = "Consolas",
    };
    try std.testing.expectEqualStrings("x", run.text);
    try std.testing.expect(run.bold);
    try std.testing.expectEqualStrings("Consolas", run.font_family.?);
    const link = LinkSpec{ .uri = "https://example.com" };
    try std.testing.expect(link.click == null);
    const plain = ParagraphSpec{ .runs = &.{} };
    try std.testing.expect(plain.margin == null);
    const spaced = ParagraphSpec{ .runs = &.{}, .margin = .{ 0, 0, 0, 4 } };
    try std.testing.expectEqual(@as(f32, 4), spaced.margin.?[3]);
}

test "InlineUIContainer hand-written vtable has the right slot layout" {
    try std.testing.expectEqual(@as(usize, 8 * @sizeOf(usize)), @sizeOf(IInlineUIContainer_Vtbl));
    try std.testing.expectEqual(@as(usize, 7 * @sizeOf(usize)), @offsetOf(IInlineUIContainer_Vtbl, "put_Child"));
}

test "Hyperlink.Click delegate derives two distinct parameterized IIDs" {
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&click_iid_pinterface), std.mem.asBytes(&click_iid_rc)));
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&click_iid_pinterface), std.mem.asBytes(&iid_iunknown)));
}

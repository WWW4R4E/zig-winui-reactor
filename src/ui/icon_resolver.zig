const std = @import("std");

const abi = @import("zig_winrt").abi;
const core = @import("win32").api_ms_win.core_winrt;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const w = @import("win32");

const ir = @import("ir.zig");

pub const class_id_SymbolIconSource = "Microsoft.UI.Xaml.Controls.SymbolIconSource";
pub const IID_ISymbolIconSource = abi.Guid.initString("45120d6b-e868-59f2-a30a-b1915ce374bd");
pub const IID_ISymbolIconSourceFactory = abi.Guid.initString("afbf55fa-ff79-552a-a3a1-48e2ef17152a");

const ISymbolIconSource_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Symbol: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
    put_Symbol: *const fn (*anyopaque, i32) callconv(.winapi) abi.HRESULT,
};
const ISymbolIconSourceFactory_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    CreateInstance: *const fn (*anyopaque, ?*anyopaque, *anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

const IID_IUriRuntimeClassFactory = abi.Guid.initString("44a9796f-723e-4fdf-a218-033e75b0c084");
const IUriRuntimeClassFactory_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    CreateUri: *const fn (*anyopaque, ?abi.HSTRING, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

fn queryInterface(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type) !abi.ComPtr(Vtbl) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(Vtbl).init(out, abi.currentThreadId());
}

fn activateInstance(a: std.mem.Allocator, class_id: []const u8) !*anyopaque {
    var hs = try hstring.HString.initUtf8(a, class_id);
    defer hs.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoActivateInstance(hs.handle, @ptrCast(&raw)));
    return raw;
}

fn activateComposable(
    a: std.mem.Allocator,
    class_id: []const u8,
    factory_iid: *const abi.Guid,
    comptime FactoryVtbl: type,
) !*anyopaque {
    var hs = try hstring.HString.initUtf8(a, class_id);
    defer hs.deinit();
    var factory_raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(hs.handle, factory_iid, &factory_raw));
    var factory = abi.ComPtr(FactoryVtbl).init(factory_raw, abi.currentThreadId());
    defer factory.deinit();
    var inner: ?*anyopaque = null;
    var instance: ?*anyopaque = null;
    try abi.check(factory.vtbl.CreateInstance(factory.ptr, null, @ptrCast(&inner), &instance));
    return instance.?;
}

pub fn release(obj: *anyopaque) void {
    const slot: *const *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(obj));
    _ = slot.*.Release(obj);
}

pub const IconPlan = union(enum) {
    symbol: i32,
    font: []const u8,
    bitmap: struct { uri: []const u8, monochrome: bool },
};

const SymbolEntry = struct { name: []const u8, value: i32 };

const symbol_table = [_]SymbolEntry{
    .{ .name = "Previous", .value = 57600 },
    .{ .name = "Next", .value = 57601 },
    .{ .name = "Play", .value = 57602 },
    .{ .name = "Pause", .value = 57603 },
    .{ .name = "Edit", .value = 57604 },
    .{ .name = "Save", .value = 57605 },
    .{ .name = "Clear", .value = 57606 },
    .{ .name = "Delete", .value = 57607 },
    .{ .name = "Remove", .value = 57608 },
    .{ .name = "Add", .value = 57609 },
    .{ .name = "Cancel", .value = 57610 },
    .{ .name = "Accept", .value = 57611 },
    .{ .name = "More", .value = 57612 },
    .{ .name = "Redo", .value = 57613 },
    .{ .name = "Undo", .value = 57614 },
    .{ .name = "Home", .value = 57615 },
    .{ .name = "Up", .value = 57616 },
    .{ .name = "Forward", .value = 57617 },
    .{ .name = "Back", .value = 57618 },
    .{ .name = "Favorite", .value = 57619 },
    .{ .name = "Camera", .value = 57620 },
    .{ .name = "Setting", .value = 57621 },
    .{ .name = "Video", .value = 57622 },
    .{ .name = "Sync", .value = 57623 },
    .{ .name = "Download", .value = 57624 },
    .{ .name = "Mail", .value = 57625 },
    .{ .name = "Find", .value = 57626 },
    .{ .name = "Help", .value = 57627 },
    .{ .name = "Upload", .value = 57628 },
    .{ .name = "Emoji", .value = 57629 },
    .{ .name = "TwoPage", .value = 57630 },
    .{ .name = "LeaveChat", .value = 57631 },
    .{ .name = "MailForward", .value = 57632 },
    .{ .name = "Clock", .value = 57633 },
    .{ .name = "Send", .value = 57634 },
    .{ .name = "Crop", .value = 57635 },
    .{ .name = "RotateCamera", .value = 57636 },
    .{ .name = "People", .value = 57637 },
    .{ .name = "OpenPane", .value = 57638 },
    .{ .name = "ClosePane", .value = 57639 },
    .{ .name = "World", .value = 57640 },
    .{ .name = "Flag", .value = 57641 },
    .{ .name = "PreviewLink", .value = 57642 },
    .{ .name = "Globe", .value = 57643 },
    .{ .name = "Trim", .value = 57644 },
    .{ .name = "AttachCamera", .value = 57645 },
    .{ .name = "ZoomIn", .value = 57646 },
    .{ .name = "Bookmarks", .value = 57647 },
    .{ .name = "Document", .value = 57648 },
    .{ .name = "ProtectedDocument", .value = 57649 },
    .{ .name = "Page", .value = 57650 },
    .{ .name = "Bullets", .value = 57651 },
    .{ .name = "Comment", .value = 57652 },
    .{ .name = "MailFilled", .value = 57653 },
    .{ .name = "ContactInfo", .value = 57654 },
    .{ .name = "HangUp", .value = 57655 },
    .{ .name = "ViewAll", .value = 57656 },
    .{ .name = "MapPin", .value = 57657 },
    .{ .name = "Phone", .value = 57658 },
    .{ .name = "VideoChat", .value = 57659 },
    .{ .name = "Switch", .value = 57660 },
    .{ .name = "Contact", .value = 57661 },
    .{ .name = "Rename", .value = 57662 },
    .{ .name = "Pin", .value = 57665 },
    .{ .name = "MusicInfo", .value = 57666 },
    .{ .name = "Go", .value = 57667 },
    .{ .name = "Keyboard", .value = 57668 },
    .{ .name = "DockLeft", .value = 57669 },
    .{ .name = "DockRight", .value = 57670 },
    .{ .name = "DockBottom", .value = 57671 },
    .{ .name = "Remote", .value = 57672 },
    .{ .name = "Refresh", .value = 57673 },
    .{ .name = "Rotate", .value = 57674 },
    .{ .name = "Shuffle", .value = 57675 },
    .{ .name = "List", .value = 57676 },
    .{ .name = "Shop", .value = 57677 },
    .{ .name = "SelectAll", .value = 57678 },
    .{ .name = "Orientation", .value = 57679 },
    .{ .name = "Import", .value = 57680 },
    .{ .name = "ImportAll", .value = 57681 },
    .{ .name = "BrowsePhotos", .value = 57685 },
    .{ .name = "WebCam", .value = 57686 },
    .{ .name = "Pictures", .value = 57688 },
    .{ .name = "SaveLocal", .value = 57689 },
    .{ .name = "Caption", .value = 57690 },
    .{ .name = "Stop", .value = 57691 },
    .{ .name = "ShowResults", .value = 57692 },
    .{ .name = "Volume", .value = 57693 },
    .{ .name = "Repair", .value = 57694 },
    .{ .name = "Message", .value = 57695 },
    .{ .name = "Page2", .value = 57696 },
    .{ .name = "CalendarDay", .value = 57697 },
    .{ .name = "CalendarWeek", .value = 57698 },
    .{ .name = "Calendar", .value = 57699 },
    .{ .name = "Character", .value = 57700 },
    .{ .name = "MailReplyAll", .value = 57701 },
    .{ .name = "Read", .value = 57702 },
    .{ .name = "Link", .value = 57703 },
    .{ .name = "Account", .value = 57704 },
    .{ .name = "ShowBcc", .value = 57705 },
    .{ .name = "HideBcc", .value = 57706 },
    .{ .name = "Cut", .value = 57707 },
    .{ .name = "Attach", .value = 57708 },
    .{ .name = "Paste", .value = 57709 },
    .{ .name = "Filter", .value = 57710 },
    .{ .name = "Copy", .value = 57711 },
    .{ .name = "Emoji2", .value = 57712 },
    .{ .name = "Important", .value = 57713 },
    .{ .name = "MailReply", .value = 57714 },
    .{ .name = "SlideShow", .value = 57715 },
    .{ .name = "Sort", .value = 57716 },
    .{ .name = "Manage", .value = 57720 },
    .{ .name = "AllApps", .value = 57721 },
    .{ .name = "DisconnectDrive", .value = 57722 },
    .{ .name = "MapDrive", .value = 57723 },
    .{ .name = "NewWindow", .value = 57724 },
    .{ .name = "OpenWith", .value = 57725 },
    .{ .name = "ContactPresence", .value = 57729 },
    .{ .name = "Priority", .value = 57730 },
    .{ .name = "GoToToday", .value = 57732 },
    .{ .name = "Font", .value = 57733 },
    .{ .name = "FontColor", .value = 57734 },
    .{ .name = "Contact2", .value = 57735 },
    .{ .name = "Folder", .value = 57736 },
    .{ .name = "Audio", .value = 57737 },
    .{ .name = "Placeholder", .value = 57738 },
    .{ .name = "View", .value = 57739 },
    .{ .name = "SetLockScreen", .value = 57740 },
    .{ .name = "SetTile", .value = 57741 },
    .{ .name = "ClosedCaption", .value = 57744 },
    .{ .name = "StopSlideShow", .value = 57745 },
    .{ .name = "Permissions", .value = 57746 },
    .{ .name = "Highlight", .value = 57747 },
    .{ .name = "DisableUpdates", .value = 57748 },
    .{ .name = "UnFavorite", .value = 57749 },
    .{ .name = "UnPin", .value = 57750 },
    .{ .name = "OpenLocal", .value = 57751 },
    .{ .name = "Mute", .value = 57752 },
    .{ .name = "Italic", .value = 57753 },
    .{ .name = "Underline", .value = 57754 },
    .{ .name = "Bold", .value = 57755 },
    .{ .name = "MoveToFolder", .value = 57756 },
    .{ .name = "LikeDislike", .value = 57757 },
    .{ .name = "Dislike", .value = 57758 },
    .{ .name = "Like", .value = 57759 },
    .{ .name = "AlignRight", .value = 57760 },
    .{ .name = "AlignCenter", .value = 57761 },
    .{ .name = "AlignLeft", .value = 57762 },
    .{ .name = "Zoom", .value = 57763 },
    .{ .name = "ZoomOut", .value = 57764 },
    .{ .name = "OpenFile", .value = 57765 },
    .{ .name = "OtherUser", .value = 57766 },
    .{ .name = "Admin", .value = 57767 },
    .{ .name = "Street", .value = 57795 },
    .{ .name = "Map", .value = 57796 },
    .{ .name = "ClearSelection", .value = 57797 },
    .{ .name = "FontDecrease", .value = 57798 },
    .{ .name = "FontIncrease", .value = 57799 },
    .{ .name = "FontSize", .value = 57800 },
    .{ .name = "CellPhone", .value = 57801 },
    .{ .name = "ReShare", .value = 57802 },
    .{ .name = "Tag", .value = 57803 },
    .{ .name = "RepeatOne", .value = 57804 },
    .{ .name = "RepeatAll", .value = 57805 },
    .{ .name = "OutlineStar", .value = 57806 },
    .{ .name = "SolidStar", .value = 57807 },
    .{ .name = "Calculator", .value = 57808 },
    .{ .name = "Directions", .value = 57809 },
    .{ .name = "Target", .value = 57810 },
    .{ .name = "Library", .value = 57811 },
    .{ .name = "PhoneBook", .value = 57812 },
    .{ .name = "Memo", .value = 57813 },
    .{ .name = "Microphone", .value = 57814 },
    .{ .name = "PostUpdate", .value = 57815 },
    .{ .name = "BackToWindow", .value = 57816 },
    .{ .name = "FullScreen", .value = 57817 },
    .{ .name = "NewFolder", .value = 57818 },
    .{ .name = "CalendarReply", .value = 57819 },
    .{ .name = "UnSyncFolder", .value = 57821 },
    .{ .name = "ReportHacked", .value = 57822 },
    .{ .name = "SyncFolder", .value = 57823 },
    .{ .name = "BlockContact", .value = 57824 },
    .{ .name = "SwitchApps", .value = 57825 },
    .{ .name = "AddFriend", .value = 57826 },
    .{ .name = "TouchPointer", .value = 57827 },
    .{ .name = "GoToStart", .value = 57828 },
    .{ .name = "ZeroBars", .value = 57829 },
    .{ .name = "OneBar", .value = 57830 },
    .{ .name = "TwoBars", .value = 57831 },
    .{ .name = "ThreeBars", .value = 57832 },
    .{ .name = "FourBars", .value = 57833 },
    .{ .name = "Scan", .value = 58004 },
    .{ .name = "Preview", .value = 58005 },
    .{ .name = "GlobalNavigationButton", .value = 59136 },
    .{ .name = "Share", .value = 59181 },
    .{ .name = "Print", .value = 59209 },
    .{ .name = "XboxOneConsole", .value = 59792 },
};

pub fn symbolValue(name: []const u8) ?i32 {
    for (symbol_table) |e| {
        if (std.ascii.eqlIgnoreCase(e.name, name)) return e.value;
    }
    return null;
}

fn validUri(uri: []const u8) bool {
    if (uri.len == 0) return false;
    for (uri) |c| if (std.ascii.isWhitespace(c)) return false;
    if (std.mem.indexOf(u8, uri, "://") != null) return true;
    if (uri[0] == '/' or uri[0] == '\\') return true;
    if (uri.len >= 3 and std.ascii.isAlphabetic(uri[0]) and uri[1] == ':' and
        (uri[2] == '\\' or uri[2] == '/')) return true;
    return false;
}

pub fn plan(spec: ir.NavIconSpec) ?IconPlan {
    return switch (spec.kind) {
        .none => null,
        .symbol => if (symbolValue(spec.value)) |v| .{ .symbol = v } else null,
        .font => if (spec.value.len == 0) null else .{ .font = spec.value },
        .bitmap => if (validUri(spec.value))
            .{ .bitmap = .{ .uri = spec.value, .monochrome = spec.monochrome } }
        else
            null,
    };
}

fn resolveAppxUri(a: std.mem.Allocator, uri: []const u8) !?[]const u8 {
    const prefix = "ms-appx:///";
    if (!std.mem.startsWith(u8, uri, prefix)) return null;
    var buf: [4096]u16 = undefined;
    const n = w.kernel32.GetModuleFileNameW(w.kernel32.GetModuleHandleW(null), @ptrCast(&buf), @intCast(buf.len));
    if (n == 0 or n >= buf.len) return null;
    const exe = try std.unicode.utf16LeToUtf8Alloc(a, buf[0..n]);
    defer a.free(exe);
    const dir = std.fs.path.dirname(exe) orelse return null;
    return try std.fmt.allocPrint(a, "file:///{s}/{s}", .{ dir, uri[prefix.len..] });
}

fn createUri(a: std.mem.Allocator, uri: []const u8) !*anyopaque {
    const resolved = try resolveAppxUri(a, uri);
    defer if (resolved) |r| a.free(r);
    var cid = try hstring.HString.initUtf8(a, "Windows.Foundation.Uri");
    defer cid.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &IID_IUriRuntimeClassFactory, &raw));
    var f = abi.ComPtr(IUriRuntimeClassFactory_Vtbl).init(raw, abi.currentThreadId());
    defer f.deinit();
    var value = try hstring.HString.initUtf8(a, resolved orelse uri);
    defer value.deinit();
    var out: ?*anyopaque = null;
    try abi.check(f.vtbl.CreateUri(f.ptr, value.handle, &out));
    return out.?;
}

fn construct(a: std.mem.Allocator, p: IconPlan, as_source: bool) !*anyopaque {
    switch (p) {
        .symbol => |v| {
            if (as_source) {
                const inst = try activateComposable(a, class_id_SymbolIconSource, &IID_ISymbolIconSourceFactory, ISymbolIconSourceFactory_Vtbl);
                errdefer release(inst);
                var s = try queryInterface(inst, &IID_ISymbolIconSource, ISymbolIconSource_Vtbl);
                defer s.deinit();
                try abi.check(s.vtbl.put_Symbol(s.ptr, v));
                return inst;
            }
            var cid = try hstring.HString.initUtf8(a, gen.class_id_SymbolIcon);
            defer cid.deinit();
            var raw: *anyopaque = undefined;
            try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_ISymbolIconFactory, &raw));
            var f = abi.ComPtr(gen.ISymbolIconFactory_Vtbl).init(raw, abi.currentThreadId());
            defer f.deinit();
            var out: ?*anyopaque = null;
            try abi.check(f.vtbl.CreateInstanceWithSymbol(f.ptr, v, &out));
            return out.?;
        },
        .font => |glyph| {
            const inst = if (as_source)
                try activateComposable(a, gen.class_id_FontIconSource, &gen.IID_IFontIconSourceFactory, gen.IFontIconSourceFactory_Vtbl)
            else
                try activateInstance(a, gen.class_id_FontIcon);
            errdefer release(inst);
            var hs = try hstring.HString.initUtf8(a, glyph);
            defer hs.deinit();
            if (as_source) {
                var i = try queryInterface(inst, &gen.IID_IFontIconSource, gen.IFontIconSource_Vtbl);
                defer i.deinit();
                try abi.check(i.vtbl.put_Glyph(i.ptr, hs.handle));
            } else {
                var i = try queryInterface(inst, &gen.IID_IFontIcon, gen.IFontIcon_Vtbl);
                defer i.deinit();
                try abi.check(i.vtbl.put_Glyph(i.ptr, hs.handle));
            }
            return inst;
        },
        .bitmap => |b| {
            const uri_obj = try createUri(a, b.uri);
            defer release(uri_obj);
            const inst = if (as_source)
                try activateComposable(a, gen.class_id_BitmapIconSource, &gen.IID_IBitmapIconSourceFactory, gen.IBitmapIconSourceFactory_Vtbl)
            else
                try activateInstance(a, gen.class_id_BitmapIcon);
            errdefer release(inst);
            if (as_source) {
                var i = try queryInterface(inst, &gen.IID_IBitmapIconSource, gen.IBitmapIconSource_Vtbl);
                defer i.deinit();
                try abi.check(i.vtbl.put_UriSource(i.ptr, uri_obj));
                try abi.check(i.vtbl.put_ShowAsMonochrome(i.ptr, b.monochrome));
            } else {
                var i = try queryInterface(inst, &gen.IID_IBitmapIcon, gen.IBitmapIcon_Vtbl);
                defer i.deinit();
                try abi.check(i.vtbl.put_UriSource(i.ptr, uri_obj));
                try abi.check(i.vtbl.put_ShowAsMonochrome(i.ptr, b.monochrome));
            }
            return inst;
        },
    }
}

fn resolve(a: std.mem.Allocator, spec: ir.NavIconSpec, as_source: bool) ?*anyopaque {
    const p = plan(spec) orelse return null;
    const obj = construct(a, p, as_source) catch |e| {
        std.debug.print("icon_resolver: soft-skipping {s} icon ({s}): {s}\n", .{
            @tagName(spec.kind), if (as_source) "IconSource" else "IconElement", @errorName(e),
        });
        return null;
    };
    return obj;
}

pub fn resolveIconElement(a: std.mem.Allocator, spec: ir.NavIconSpec) ?*anyopaque {
    return resolve(a, spec, false);
}

pub fn resolveIconSource(a: std.mem.Allocator, spec: ir.NavIconSpec) ?*anyopaque {
    return resolve(a, spec, true);
}

test "unknown symbol name soft-skips (negative case)" {
    try std.testing.expect(symbolValue("DefinitelyNotASymbol") == null);
    try std.testing.expect(plan(.{ .kind = .symbol, .value = "DefinitelyNotASymbol" }) == null);
}

test "invalid URI soft-skips (negative case)" {
    try std.testing.expect(!validUri("not a uri"));
    try std.testing.expect(plan(.{ .kind = .bitmap, .value = "not a uri" }) == null);
    try std.testing.expect(plan(.{ .kind = .bitmap, .value = "" }) == null);
}

test "empty glyph and none kind soft-skip (negative case)" {
    try std.testing.expect(plan(.{ .kind = .font, .value = "" }) == null);
    try std.testing.expect(plan(.{ .kind = .none }) == null);
    try std.testing.expect(plan(.{ .kind = .none, .value = "Mail" }) == null);
}

test "symbol names resolve case-insensitively to pinned enum values" {
    try std.testing.expectEqual(@as(i32, gen.Symbol.Home), symbolValue("Home").?);
    try std.testing.expectEqual(@as(i32, gen.Symbol.Home), symbolValue("home").?);
    try std.testing.expectEqual(@as(i32, gen.Symbol.Mail), symbolValue("MAIL").?);
    try std.testing.expectEqual(@as(i32, gen.Symbol.Clock), symbolValue("Clock").?);
    try std.testing.expectEqual(@as(i32, gen.Symbol.Favorite), symbolValue("Favorite").?);
    try std.testing.expectEqual(@as(i32, gen.Symbol.Document), symbolValue("Document").?);
    try std.testing.expectEqual(@as(i32, gen.Symbol.MusicInfo), symbolValue("MusicInfo").?);
    try std.testing.expectEqual(@as(i32, gen.Symbol.Share), symbolValue("Share").?);
}

test "resolve entry points soft-skip invalid specs without touching COM (negative case)" {
    try std.testing.expect(resolveIconSource(std.testing.allocator, .{
        .kind = .symbol,
        .value = "DefinitelyNotASymbol",
    }) == null);
    try std.testing.expect(resolveIconElement(std.testing.allocator, .{
        .kind = .bitmap,
        .value = "not a uri",
    }) == null);
    try std.testing.expect(resolveIconSource(std.testing.allocator, .{
        .kind = .none,
        .value = "Mail",
    }) == null);
}

test "plans carry glyph / uri / monochrome data" {
    const font = plan(.{ .kind = .font, .value = "\u{E80A}" }).?;
    try std.testing.expectEqualStrings("\u{E80A}", font.font);
    const bmp = plan(.{ .kind = .bitmap, .value = "ms-appx:///Assets/cmd.png", .monochrome = true }).?;
    try std.testing.expectEqualStrings("ms-appx:///Assets/cmd.png", bmp.bitmap.uri);
    try std.testing.expect(bmp.bitmap.monochrome);
    try std.testing.expect(validUri("file:///C:/Assets/x.png"));
    try std.testing.expect(validUri("C:\\Assets\\x.png"));
    try std.testing.expect(validUri("/usr/share/x.png"));
}

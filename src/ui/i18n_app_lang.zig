const std = @import("std");

const gen = @import("zig_winui").gen;
const zigwinui_reactor = @import("zig_winrt");
const abi = zigwinui_reactor.abi;
const hstring = zigwinui_reactor.hstring;
const activation = zigwinui_reactor.activation;

const class_id = "Microsoft.Windows.Globalization.ApplicationLanguages";

var g_lang_buf: [64]u8 = undefined;
var g_lang: []const u8 = "en-US";
var g_dirty: bool = true;
var g_enabled: bool = false;
var g_failed: bool = false;
var g_last_hr: u32 = 0;

pub fn setLanguage(lang: []const u8) void {
    if (lang.len > g_lang_buf.len) return;
    @memcpy(g_lang_buf[0..lang.len], lang);
    g_lang = g_lang_buf[0..lang.len];
    g_dirty = true;
    if (g_enabled) apply();
}

pub fn enable() void {
    g_enabled = true;
    apply();
}

fn apply() void {
    if (!g_enabled or !g_dirty or g_failed) return;

    const a = std.heap.page_allocator;
    var statics = activation.activationFactory(
        a,
        class_id,
        &gen.IID_IApplicationLanguagesStatics,
        gen.IApplicationLanguagesStatics_Vtbl,
    ) catch {
        g_failed = true;
        return;
    };
    defer statics.deinit();

    var tag = hstring.HString.initUtf8(a, g_lang) catch {
        g_failed = true;
        return;
    };
    defer tag.deinit();

    const hr = statics.vtbl.put_PrimaryLanguageOverride(statics.ptr, tag.handle);
    g_last_hr = abi.hrBits(hr);
    abi.check(hr) catch {
        g_failed = true;
        return;
    };
    g_dirty = false;
}

pub fn lastHr() u32 {
    return g_last_hr;
}

pub fn isApplied() bool {
    return !g_failed and !g_dirty and g_enabled;
}

pub fn resetForTests() void {
    g_lang = "en-US";
    g_dirty = true;
    g_enabled = false;
    g_failed = false;
    g_last_hr = 0;
}

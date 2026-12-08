const std = @import("std");

const gen = @import("zig_winui").gen;
const w = @import("win32");
const k32 = w.kernel32;
const zigwinui_reactor = @import("zig_winrt");
const abi = zigwinui_reactor.abi;
const hstring = zigwinui_reactor.hstring;
const activation = zigwinui_reactor.activation;

fn priPresent() bool {
    if (g_pri_checked) return g_pri_ok;
    g_pri_checked = true;
    g_pri_ok = checkPriFile();
    return g_pri_ok;
}

fn checkPriFile() bool {
    var buf: [1024]u16 = undefined;
    const filename_ptr: [*:0]u16 = @ptrCast(&buf);
    const len = k32.GetModuleFileNameW(k32.GetModuleHandleW(null), filename_ptr, buf.len);
    if (len == 0 or len >= buf.len) return false;
    const exe_path = std.unicode.utf16LeToUtf8Alloc(std.heap.page_allocator, buf[0..len]) catch return false;
    defer std.heap.page_allocator.free(exe_path);
    const dir = std.fs.path.dirname(exe_path) orelse return false;
    const pri = std.fs.path.join(std.heap.page_allocator, &.{ dir, "resources.pri" }) catch return false;
    defer std.heap.page_allocator.free(pri);
    const pri_w = std.unicode.utf8ToUtf16LeAllocZ(std.heap.page_allocator, pri) catch return false;
    defer std.heap.page_allocator.free(pri_w);
    return k32.GetFileAttributesW(pri_w.ptr) != w.storage.file_system.INVALID_FILE_ATTRIBUTES;
}

const class_id_resource_loader = "Windows.ApplicationModel.Resources.ResourceLoader";
const class_id_resource_context = "Windows.ApplicationModel.Resources.Core.ResourceContext";
const language_qualifier = "Language";

var g_statics: ?abi.ComPtr(gen.IResourceLoaderStatics2_Vtbl) = null;
var g_ctx_statics: ?abi.ComPtr(gen.IResourceContextStatics2_Vtbl) = null;
var g_loader: ?abi.ComPtr(gen.IResourceLoader_Vtbl) = null;
var g_init_ok: bool = false;
var g_pri_checked: bool = false;
var g_pri_ok: bool = false;

var g_lang_buf: [64]u8 = undefined;
var g_lang: []const u8 = "en-US";
var g_lang_dirty: bool = true;

var g_disabled: bool = false;

const ring_slots = 8;
const ring_len = 512;
var g_ring: [ring_slots][ring_len]u8 = undefined;
var g_ring_next: usize = 0;

fn ensureInit() bool {
    if (g_disabled) return false;
    if (g_init_ok) return true;
    const a = std.heap.page_allocator;
    g_statics = activation.activationFactory(
        a,
        class_id_resource_loader,
        &gen.IID_IResourceLoaderStatics2,
        gen.IResourceLoaderStatics2_Vtbl,
    ) catch {
        g_statics = null;
        return false;
    };
    g_ctx_statics = activation.activationFactory(
        a,
        class_id_resource_context,
        &gen.IID_IResourceContextStatics2,
        gen.IResourceContextStatics2_Vtbl,
    ) catch {
        g_statics.?.deinit();
        g_statics = null;
        g_ctx_statics = null;
        return false;
    };
    g_init_ok = true;
    return true;
}

fn ensureLoader() bool {
    if (g_loader != null) return true;
    var raw: ?*anyopaque = null;
    const s = &g_statics.?;
    const hr = s.vtbl.GetForViewIndependentUse(s.ptr, &raw);
    abi.check(hr) catch return false;
    const obj = raw orelse return false;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    const qi = base.vtbl.base.QueryInterface(base.ptr, &gen.IID_IResourceLoader, &out);
    abi.check(qi) catch return false;
    g_loader = abi.ComPtr(gen.IResourceLoader_Vtbl).init(out, abi.currentThreadId());
    return true;
}

fn readString(alloc: ?std.mem.Allocator, key: []const u8) ?[]const u8 {
    const loader = g_loader orelse return null;
    const a = alloc orelse std.heap.page_allocator;
    var hs = hstring.HString.initUtf8(a, key) catch return null;
    defer hs.deinit();
    var out_h: ?abi.HSTRING = null;
    const hr = loader.vtbl.GetString(loader.ptr, hs.handle, &out_h);
    abi.check(hr) catch return null;
    const rh = out_h orelse return null;
    var wrapped = hstring.HString{ .handle = rh };
    defer wrapped.deinit();
    if (alloc) |mem| return wrapped.toUtf8(mem) catch null;
    const wide = wrapped.wide() orelse return "";
    const slot = g_ring_next;
    g_ring_next = (g_ring_next + 1) % ring_slots;
    const dst = &g_ring[slot];
    const n = hstring.utf16ToUtf8Buf(dst, wide);
    return dst[0..@min(n, dst.len)];
}

fn applyLanguage() bool {
    if (!g_lang_dirty) return true;
    const a = std.heap.page_allocator;
    var qname = hstring.HString.initUtf8(a, language_qualifier) catch return false;
    defer qname.deinit();
    var qval = hstring.HString.initUtf8(a, g_lang) catch return false;
    defer qval.deinit();
    const cs = &g_ctx_statics.?;
    const hr = cs.vtbl.SetGlobalQualifierValue(cs.ptr, qname.handle, qval.handle);
    abi.check(hr) catch return false;
    if (g_loader) |*l| {
        l.deinit();
        g_loader = null;
    }
    g_lang_dirty = false;
    return true;
}

pub fn setLanguage(lang: []const u8) void {
    if (g_disabled) return;
    if (lang.len > g_lang_buf.len) return;
    const n = lang.len;
    @memcpy(g_lang_buf[0..n], lang[0..n]);
    g_lang = g_lang_buf[0..n];
    g_lang_dirty = true;
}

pub fn get(alloc: ?std.mem.Allocator, key: []const u8) ?[]const u8 {
    if (g_disabled or !priPresent()) return null;
    if (!ensureInit()) return null;
    if (!ensureLoader()) return null;

    const current = readString(alloc, key) orelse return null;

    if (g_lang_dirty) {
        if (!applyLanguage()) return current;
        if (!ensureLoader()) return current;
        return readString(alloc, key) orelse current;
    }
    return current;
}

pub fn isAvailable() bool {
    return g_init_ok;
}

pub fn resetForTests() void {
    if (g_loader) |*l| l.deinit();
    if (g_statics) |*s| s.deinit();
    if (g_ctx_statics) |*c| c.deinit();
    g_loader = null;
    g_statics = null;
    g_ctx_statics = null;
    g_init_ok = false;
    g_pri_checked = false;
    g_pri_ok = false;
    g_lang = "en-US";
    g_lang_dirty = true;
    g_disabled = true;
}

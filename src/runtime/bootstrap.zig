const std = @import("std");

const abi = @import("zig_winrt").abi;
const w = @import("win32");
const appx = w.storage.packaging.appx;
const k32 = w.kernel32;

pub const version = "2.6.5.0";
pub const framework_family = "Microsoft.WindowsAppRuntime.2_8wekyb3d8bbwe";

pub const self_contained_marker = "zigwinui-reactor-self-contained";

pub const Error = error{
    BootstrapFailed,
    LoadKernelbaseFailed,
    SymbolNotFound,
    FrameworkNotInstalled,
    SelfContainedRuntimeMissing,
};

const TryCreateFn = *const fn (
    ?*anyopaque,
    ?[*:0]const u16,
    appx.PACKAGE_VERSION,
    i32,
    appx.PackageDependencyLifetimeKind,
    ?[*:0]const u16,
    appx.CreatePackageDependencyOptions,
    ?*?[*:0]u16,
) callconv(.winapi) abi.HRESULT;

const AddFn = *const fn (
    ?[*:0]const u16,
    i32,
    appx.AddPackageDependencyOptions,
    ?*?*appx.PACKAGEDEPENDENCY_CONTEXT__,
    ?*?[*:0]u16,
) callconv(.winapi) abi.HRESULT;

var bootstrapped: bool = false;

pub fn bootstrap() Error!void {
    if (bootstrapped) return;

    if (isPackaged()) return;
    if (selfContainedManifestPresent()) {
        if (!selfContainedRuntimePresent()) {
            std.debug.print("bootstrap: self-contained manifest present but runtime DLLs are missing next to the exe\n", .{});
            return error.SelfContainedRuntimeMissing;
        }
        std.debug.print("bootstrap: self-contained WinAppSDK {s} (manifest, no framework dependency)\n", .{version});
        bootstrapped = true;
        return;
    }

    const mod = k32.LoadLibraryW(std.unicode.utf8ToUtf16LeStringLiteral("kernelbase.dll")) orelse
        return error.LoadKernelbaseFailed;
    const try_create: TryCreateFn = @ptrCast(@alignCast(
        k32.GetProcAddress(mod, "TryCreatePackageDependency") orelse
            return error.SymbolNotFound,
    ));
    const add_dep: AddFn = @ptrCast(@alignCast(
        k32.GetProcAddress(mod, "AddPackageDependency") orelse
            return error.SymbolNotFound,
    ));

    const family: [*:0]const u16 = std.unicode.utf8ToUtf16LeStringLiteral(framework_family);
    const minver = appx.PACKAGE_VERSION{ .Anonymous = .{ .Version = packVersion(version) } };

    var dep_id: ?[*:0]u16 = null;
    const arch_flags: i32 = 5;
    var hr = try_create(
        null,
        family,
        minver,
        arch_flags,
        appx.PackageDependencyLifetimeKind.Process,
        null,
        appx.CreatePackageDependencyOptions.None,
        &dep_id,
    );
    if (!succeeded(hr)) return reportFailure("TryCreatePackageDependency", hr);

    var ctx: ?*appx.PACKAGEDEPENDENCY_CONTEXT__ = null;
    var full_name: ?[*:0]u16 = null;
    hr = add_dep(dep_id.?, 0, appx.AddPackageDependencyOptions.None, &ctx, &full_name);
    if (!succeeded(hr)) return reportFailure("AddPackageDependency", hr);

    if (full_name) |n| {
        logResolved(n);
    }
    bootstrapped = true;
}

fn selfContainedManifestPresent() bool {
    const module = k32.GetModuleHandleW(null) orelse return false;
    const res = k32.FindResourceW(module, @ptrFromInt(1), @ptrFromInt(24)) orelse return false;
    const size = k32.SizeofResource(module, res);
    if (size < self_contained_marker.len) return false;
    const loaded = k32.LoadResource(module, res);
    if (loaded == 0) return false;
    const data = k32.LockResource(loaded) orelse return false;
    const bytes: [*]const u8 = @ptrCast(data);
    const slice = bytes[0..size];
    return std.mem.indexOf(u8, slice, self_contained_marker) != null;
}

fn selfContainedRuntimePresent() bool {
    var buf: [1024]u16 = undefined;
    const filename_ptr: [*:0]u16 = @ptrCast(&buf);
    const len = k32.GetModuleFileNameW(k32.GetModuleHandleW(null), filename_ptr, buf.len);
    if (len == 0 or len >= buf.len) return false;
    const exe_path = std.unicode.utf16LeToUtf8Alloc(std.heap.page_allocator, buf[0..len]) catch return false;
    defer std.heap.page_allocator.free(exe_path);
    const dir = std.fs.path.dirname(exe_path) orelse return false;
    const dll = std.fs.path.join(std.heap.page_allocator, &.{ dir, "Microsoft.WindowsAppRuntime.dll" }) catch return false;
    defer std.heap.page_allocator.free(dll);
    const dll_w = std.unicode.utf8ToUtf16LeAllocZ(std.heap.page_allocator, dll) catch return false;
    defer std.heap.page_allocator.free(dll_w);
    const attrs = k32.GetFileAttributesW(dll_w.ptr);
    return attrs != w.storage.file_system.INVALID_FILE_ATTRIBUTES;
}

fn reportFailure(what: []const u8, hr: abi.HRESULT) Error {
    const bits = abi.hrBits(hr);
    std.debug.print("bootstrap: {s} failed HRESULT=0x{X:0>8}\n", .{ what, bits });
    if (bits == 0x80073CF3 or bits == 0x80070490) return error.FrameworkNotInstalled;
    return error.BootstrapFailed;
}

fn logResolved(n: [*:0]u16) void {
    const span = std.mem.span(n);
    var buf: [512]u8 = undefined;
    var k: usize = 0;
    for (span) |c| {
        if (c < 128 and k < buf.len) {
            buf[k] = @intCast(c);
            k += 1;
        }
    }
    std.debug.print("bootstrap: resolved {s}\n", .{buf[0..k]});
}

pub fn packVersion(v: []const u8) u64 {
    var parts = @as([4]u16, @splat(0));
    var it = std.mem.splitScalar(u8, v, '.');
    var i: usize = 0;
    while (it.next()) |part| : (i += 1) {
        if (i >= 4) break;
        parts[i] = std.fmt.parseInt(u16, part, 10) catch 0;
    }
    return (@as(u64, parts[0]) << 48) |
        (@as(u64, parts[1]) << 32) |
        (@as(u64, parts[2]) << 16) |
        parts[3];
}

fn succeeded(hr: abi.HRESULT) bool {
    const bits = abi.hrBits(hr);
    return bits == abi.S_OK or bits == abi.S_FALSE;
}

fn isPackaged() bool {
    var len: u32 = 0;
    const r = k32.GetCurrentPackageFullName(&len, null);
    return r != w.foundation.APPMODEL_ERROR_NO_PACKAGE;
}

test "packVersion matches windows-rs" {
    try std.testing.expectEqual(@as(u64, 0x0002_0006_0005_0000), packVersion("2.6.5.0"));
    try std.testing.expectEqual(@as(u64, 0x0001_0008_0000_0000), packVersion("1.8"));
}

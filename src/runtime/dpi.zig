const std = @import("std");
const testing = std.testing;

pub const default_dpi: u32 = 96;

extern "user32" fn GetDpiForWindow(hwnd: ?*anyopaque) callconv(.winapi) u32;

pub fn getWindowDpi(hwnd: ?*anyopaque) u32 {
    const dpi = GetDpiForWindow(hwnd);
    if (dpi == 0) return default_dpi;
    return dpi;
}

pub const DpiWatcher = struct {
    last_dpi: u32 = 0,

    pub fn init() DpiWatcher {
        return .{};
    }

    pub fn update(self: *DpiWatcher, hwnd: ?*anyopaque) bool {
        const dpi = getWindowDpi(hwnd);
        const changed = dpi != self.last_dpi;
        self.last_dpi = dpi;
        return changed;
    }
};

pub fn readDpiForWindow(win: anytype) u32 {
    const hwnd = win.getHwnd() catch return default_dpi;
    return getWindowDpi(@ptrCast(hwnd));
}

test "getWindowDpi: null hwnd falls back to 96" {
    try testing.expectEqual(@as(u32, 96), getWindowDpi(null));
}

test "getWindowDpi: invalid non-null hwnd falls back to 96" {
    const bogus: *anyopaque = @ptrFromInt(0x1);
    try testing.expectEqual(@as(u32, 96), getWindowDpi(bogus));
}

test "DpiWatcher: delta-driven change detection" {
    var watcher = DpiWatcher.init();
    try testing.expect(watcher.update(null));
    try testing.expectEqual(@as(u32, 96), watcher.last_dpi);
    try testing.expect(!watcher.update(null));
    watcher.last_dpi = 120;
    try testing.expect(watcher.update(null));
    try testing.expectEqual(@as(u32, 96), watcher.last_dpi);
}

const FailingWindow = struct {
    fn getHwnd(_: FailingWindow) !?*anyopaque {
        return error.NoWindow;
    }
};

const NullHwndWindow = struct {
    fn getHwnd(_: NullHwndWindow) !?*anyopaque {
        return null;
    }
};

const OpaqueHwndWindow = struct {
    fn getHwnd(_: OpaqueHwndWindow) !*opaque {} {
        return @ptrFromInt(0x1);
    }
};

test "readDpiForWindow: negative case — getHwnd error falls back to 96" {
    try testing.expectEqual(@as(u32, 96), readDpiForWindow(FailingWindow{}));
}

test "readDpiForWindow: null hwnd from window falls back to 96" {
    try testing.expectEqual(@as(u32, 96), readDpiForWindow(NullHwndWindow{}));
}

test "readDpiForWindow: real-shaped HWND (*opaque) is accepted" {
    try testing.expectEqual(@as(u32, 96), readDpiForWindow(OpaqueHwndWindow{}));
}

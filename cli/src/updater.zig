const std = @import("std");

const platform = @import("platform.zig");
const version = @import("version.zig");

pub const UpdateError = error{
    NoUpdateAvailable,
    UpdateFailed,
    NoDownloadUrl,
    NoRelease,
};

const Release = struct {
    tag: []const u8,
    asset_url: []const u8,
    notes: []const u8,
};

fn stripV(tag: []const u8) []const u8 {
    return if (tag.len > 0 and (tag[0] == 'v' or tag[0] == 'V')) tag[1..] else tag;
}

fn fetchLatest(a: std.mem.Allocator, io: std.Io) ![]u8 {
    var client: std.http.Client = .{ .allocator = a, .io = io };
    defer client.deinit();

    var aw: std.Io.Writer.Allocating = .init(a);
    defer aw.deinit();
    const result = client.fetch(.{
        .location = .{ .url = version.releases_api },
        .response_writer = &aw.writer,
        .headers = .{ .user_agent = .{ .override = "zw-updater" } },
    }) catch |e| {
        std.debug.print("zw: releases check failed: {s}\n", .{@errorName(e)});
        return error.UpdateFailed;
    };
    if (result.status == .not_found) {
        std.debug.print("zw: no GitHub Release published yet — nothing to update to.\n", .{});
        return error.NoRelease;
    }
    if (result.status != .ok) {
        std.debug.print("zw: releases check HTTP status: {s}\n", .{@tagName(result.status)});
        return error.UpdateFailed;
    }
    return try a.dupe(u8, aw.written());
}

fn parseRelease(a: std.mem.Allocator, json: []const u8, environ: *const std.process.Environ.Map) !Release {
    const root = std.json.parseFromSliceLeaky(std.json.Value, a, json, .{ .allocate = .alloc_always }) catch {
        return error.UpdateFailed;
    };
    if (root != .object) return error.UpdateFailed;
    const obj = root.object;
    const tag = (obj.get("tag_name") orelse return error.UpdateFailed).string;
    const body = if (obj.get("body")) |v| v.string else "";
    const assets = (obj.get("assets") orelse return error.NoDownloadUrl).array;

    const want_name: ?[]const u8 = environ.get("ZW_RELEASE_ASSET");
    var chosen: ?[]const u8 = null;
    for (assets.items) |item| {
        const io = item.object;
        const name = (io.get("name") orelse continue).string;
        const url = (io.get("browser_download_url") orelse continue).string;
        if (want_name) |wn| {
            if (std.mem.eql(u8, name, wn)) {
                chosen = url;
                break;
            }
        } else if (std.mem.endsWith(u8, name, "-x86_64-windows.exe")) {
            chosen = url;
            break;
        }
    }
    if (chosen == null) {
        for (assets.items) |item| {
            const io = item.object;
            const name = (io.get("name") orelse continue).string;
            if (std.mem.endsWith(u8, name, ".exe")) {
                chosen = (io.get("browser_download_url") orelse continue).string;
                break;
            }
        }
    }
    const url = chosen orelse return error.NoDownloadUrl;
    return .{ .tag = tag, .asset_url = url, .notes = body };
}

fn downloadExe(a: std.mem.Allocator, io: std.Io, url: []const u8, dest: []const u8) !void {
    var client: std.http.Client = .{ .allocator = a, .io = io };
    defer client.deinit();
    var file = try std.Io.Dir.cwd().createFile(io, dest, .{ .truncate = true });
    defer file.close(io);
    var fbuf: [8192]u8 = undefined;
    var fw = std.Io.File.Writer.init(file, io, &fbuf);
    defer fw.interface.flush() catch {};
    const result = try client.fetch(.{
        .location = .{ .url = url },
        .response_writer = &fw.interface,
        .headers = .{ .user_agent = .{ .override = "zw-updater" } },
    });
    if (result.status != .ok) return error.UpdateFailed;
}

pub fn check(a: std.mem.Allocator, io: std.Io, stdout: *std.Io.Writer, environ: *const std.process.Environ.Map) !void {
    const json = fetchLatest(a, io) catch |e| {
        if (e == error.NoRelease) {
            try stdout.print("zw {s}: no GitHub Release published yet.\n", .{version.ZW_VERSION});
        } else {
            try stdout.print("zw: could not check for updates: {s}\n", .{@errorName(e)});
        }
        return;
    };
    const rel = parseRelease(a, json, environ) catch |e| {
        try stdout.print("zw: could not parse release info: {s}\n", .{@errorName(e)});
        return;
    };
    const latest = stripV(rel.tag);
    const cmp = version.compareVersions(latest, version.ZW_VERSION);
    try stdout.print("zw {s} — latest release: {s}\n", .{ version.ZW_VERSION, rel.tag });
    if (cmp > 0) {
        try stdout.print("update available: {s}\n", .{rel.tag});
    } else {
        try stdout.print("you are up to date.\n", .{});
    }
}

pub fn perform(a: std.mem.Allocator, io: std.Io, stdout: *std.Io.Writer, environ: *const std.process.Environ.Map) !bool {
    const json = fetchLatest(a, io) catch |e| {
        std.debug.print("zw: download check failed ({s}); trying git fallback\n", .{@errorName(e)});
        return try gitFallback(a, io, stdout, environ);
    };
    const rel = parseRelease(a, json, environ) catch |e| {
        std.debug.print("zw: release parse failed ({s}); trying git fallback\n", .{@errorName(e)});
        return try gitFallback(a, io, stdout, environ);
    };
    const latest = stripV(rel.tag);
    if (version.compareVersions(latest, version.ZW_VERSION) <= 0) {
        try stdout.print("zw {s} is already up to date.\n", .{version.ZW_VERSION});
        return false;
    }

    const self = try platform.selfPath(io, a);
    const tmp = try std.fmt.allocPrint(a, "{s}.zw-new", .{self});
    try stdout.print("downloading {s} ...\n", .{rel.tag});
    downloadExe(a, io, rel.asset_url, tmp) catch |e| {
        std.debug.print("zw: download failed ({s}); trying git fallback\n", .{@errorName(e)});
        std.Io.Dir.deleteFileAbsolute(io, tmp) catch {};
        return try gitFallback(a, io, stdout, environ);
    };
    try platform.replaceSelf(io, a, self, tmp);
    try stdout.print("updated to {s}. Please restart zw.\n", .{rel.tag});
    return true;
}

fn gitFallback(a: std.mem.Allocator, io: std.Io, stdout: *std.Io.Writer, environ: *const std.process.Environ.Map) !bool {
    const src = environ.get("ZW_SOURCE_DIR");
    if (src == null) {
        try stdout.writeAll(
            "zw: git fallback needs a local source checkout.\n" ++
                "     Set ZW_SOURCE_DIR to a zigwinui-reactor clone and re-run, or\n" ++
                "     publish a GitHub Release asset for automatic updates.\n",
        );
        return false;
    }
    const dir = src.?;
    try stdout.print("git fallback: pulling in {s}\n", .{dir});
    const pull = platform.runCommand(a, io, &.{ "git", "pull", "--ff-only" }, dir) catch {
        return false;
    };
    if (!pull.term.success()) {
        std.debug.print("zw: git pull failed: {s}\n", .{pull.stderr});
        return false;
    }
    const build = platform.runCommand(a, io, &.{ "zig", "build", "install" }, dir) catch {
        return false;
    };
    if (!build.term.success()) {
        std.debug.print("zw: zig build install failed: {s}\n", .{build.stderr});
        return false;
    }
    try stdout.writeAll("zw rebuilt from source. Replace your zw.exe with zig-out/bin/zw from the checkout.\n");
    return false;
}

test "stripV" {
    try std.testing.expectEqualStrings("0.2.0", stripV("v0.2.0"));
    try std.testing.expectEqualStrings("0.2.0", stripV("0.2.0"));
}

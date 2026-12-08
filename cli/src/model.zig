const std = @import("std");

pub const versions_json = @embedFile("versions.json");

fn getStr(obj: std.json.ObjectMap, key: []const u8) ?[]const u8 {
    const v = obj.get(key) orelse return null;
    return switch (v) {
        .string => |s| s,
        else => null,
    };
}

pub const Win32Dep = struct {
    url: []const u8,
    hash: []const u8,
};

pub const VersionEntry = struct {
    name: []const u8,
    url: []const u8,
    hash: []const u8,
    commit: []const u8,
    was_version: []const u8,
};

pub const VersionTable = struct {
    repo: []const u8,
    win32: Win32Dep,
    entries: []const VersionEntry,

    pub fn parseLeaky(a: std.mem.Allocator, json: []const u8) !VersionTable {
        const root = try std.json.parseFromSliceLeaky(std.json.Value, a, json, .{ .allocate = .alloc_always });
        if (root != .object) return error.MalformedVersionTable;
        const obj = root.object;

        const repo = getStr(obj, "zigwinui-reactor_repo") orelse "";
        const win32v = obj.get("win32") orelse return error.MalformedVersionTable;
        const win32obj = win32v.object;
        const win32 = Win32Dep{
            .url = getStr(win32obj, "url") orelse return error.MalformedVersionTable,
            .hash = getStr(win32obj, "hash") orelse return error.MalformedVersionTable,
        };

        var entries: std.ArrayListUnmanaged(VersionEntry) = .empty;
        if (obj.get("entries")) |ev| {
            if (ev != .array) return error.MalformedVersionTable;
            for (ev.array.items) |item| {
                const io = item.object;
                try entries.append(a, .{
                    .name = getStr(io, "name") orelse return error.MalformedVersionTable,
                    .url = getStr(io, "url") orelse return error.MalformedVersionTable,
                    .hash = getStr(io, "hash") orelse return error.MalformedVersionTable,
                    .commit = getStr(io, "commit") orelse return error.MalformedVersionTable,
                    .was_version = getStr(io, "was_version") orelse return error.MalformedVersionTable,
                });
            }
        }
        return .{ .repo = repo, .win32 = win32, .entries = try entries.toOwnedSlice(a) };
    }

    pub fn find(self: VersionTable, name: []const u8) ?VersionEntry {
        for (self.entries) |e| {
            if (std.mem.eql(u8, e.name, name)) return e;
        }
        return null;
    }
};

pub const DepConfig = union(enum) {
    local_path: struct { path: []const u8 },
    git: struct {
        url: []const u8,
        hash: []const u8,
        was_version: []const u8,
        version_name: []const u8,
    },
};

test "parse placeholder version table" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const table = try VersionTable.parseLeaky(a, versions_json);
    try std.testing.expect(table.entries.len == 0);
    try std.testing.expect(table.win32.url.len > 0);
    try std.testing.expect(table.find("nope") == null);
}

test "parse a populated table" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const sample =
        \\{"zigwinui-reactor_repo":"R","win32":{"url":"wu","hash":"wh"},
        \\ "entries":[{"name":"main","url":"gu","hash":"gh","commit":"c0","was_version":"2.6.5.0"}]}
    ;
    const table = try VersionTable.parseLeaky(a, sample);
    try std.testing.expectEqual(@as(usize, 1), table.entries.len);
    const e = table.find("main").?;
    try std.testing.expectEqualStrings("gh", e.hash);
    try std.testing.expectEqualStrings("2.6.5.0", e.was_version);
}

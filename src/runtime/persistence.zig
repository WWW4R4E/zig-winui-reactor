const std = @import("std");
const builtin = @import("builtin");

const hstring = @import("zig_winrt").hstring;
const real_log = @import("zig_winrt").log;
const w = @import("win32");

const log = if (builtin.is_test) struct {
    pub fn err(comptime fmt: []const u8, args: anytype) void {
        _ = fmt;
        _ = args;
    }
    pub fn trace(comptime fmt: []const u8, args: anytype) void {
        _ = fmt;
        _ = args;
    }
} else real_log;

pub const Placement = struct {
    x: i32 = 0,
    y: i32 = 0,
    width: i32 = 0,
    height: i32 = 0,
};

pub const Store = struct {
    allocator: std.mem.Allocator,
    io: std.Io,
    dir_path: []u8,
    file_path: []u8,

    pub fn init(
        allocator: std.mem.Allocator,
        io: std.Io,
        publisher: []const u8,
        product: []const u8,
    ) !Store {
        const base_owned = localAppData(allocator) catch |e| blk: {
            log.err("persistence: LOCALAPPDATA lookup failed: {s}, using CWD\n", .{@errorName(e)});
            break :blk try allocator.dupe(u8, "zigwinui-reactor-placements");
        };
        defer allocator.free(base_owned);

        const dir_path = try std.fs.path.join(allocator, &.{ base_owned, publisher, product });
        errdefer allocator.free(dir_path);

        const cwd = std.Io.Dir.cwd();
        cwd.createDirPath(io, dir_path) catch |e| {
            log.err("persistence: createDirPath {s} failed: {s}\n", .{ dir_path, @errorName(e) });
            return e;
        };
        const file_path = try std.fs.path.join(allocator, &.{ dir_path, "windows.json" });
        errdefer allocator.free(file_path);

        return .{
            .allocator = allocator,
            .io = io,
            .dir_path = dir_path,
            .file_path = file_path,
        };
    }

    pub fn deinit(self: *Store) void {
        self.allocator.free(self.dir_path);
        self.allocator.free(self.file_path);
    }

    pub fn load(self: *Store, id: []const u8) ?Placement {
        const cwd = std.Io.Dir.cwd();
        const data = cwd.readFileAlloc(
            self.io,
            self.file_path,
            self.allocator,
            std.Io.Limit.limited(64 * 1024),
        ) catch return null;
        defer self.allocator.free(data);

        const parsed = std.json.parseFromSliceLeaky(
            std.json.Value,
            self.allocator,
            data,
            .{ .ignore_unknown_fields = true },
        ) catch return null;
        if (parsed != .object) return null;
        const v = parsed.object.get(id) orelse return null;
        if (v != .object) return null;
        const obj = v.object;
        return .{
            .x = intField(obj, "x"),
            .y = intField(obj, "y"),
            .width = intField(obj, "width"),
            .height = intField(obj, "height"),
        };
    }

    pub fn save(self: *Store, id: []const u8, placement: Placement) !void {
        var root = try std.json.ObjectMap.init(self.allocator, &.{}, &.{});
        defer root.deinit(self.allocator);

        const cwd = std.Io.Dir.cwd();
        if (cwd.readFileAlloc(
            self.io,
            self.file_path,
            self.allocator,
            std.Io.Limit.limited(64 * 1024),
        )) |old| {
            defer self.allocator.free(old);
            if (std.json.parseFromSliceLeaky(std.json.Value, self.allocator, old, .{})) |parsed| {
                if (parsed == .object) {
                    var it = parsed.object.iterator();
                    while (it.next()) |entry| {
                        if (entry.key_ptr.*.len == 0) continue;
                        try root.put(self.allocator, entry.key_ptr.*, entry.value_ptr.*);
                    }
                }
            } else |_| {}
        } else |_| {}

        var obj = try std.json.ObjectMap.init(self.allocator, &.{}, &.{});
        try obj.put(self.allocator, "x", .{ .integer = placement.x });
        try obj.put(self.allocator, "y", .{ .integer = placement.y });
        try obj.put(self.allocator, "width", .{ .integer = placement.width });
        try obj.put(self.allocator, "height", .{ .integer = placement.height });
        try root.put(self.allocator, id, .{ .object = obj });

        var out = std.Io.Writer.Allocating.init(self.allocator);
        defer out.deinit();
        try std.json.Stringify.value(std.json.Value{ .object = root }, .{ .whitespace = .indent_2 }, &out.writer);
        try cwd.writeFile(self.io, .{ .sub_path = self.file_path, .data = out.written() });
        log.trace("persistence: saved '{s}'\n", .{id});
    }

    fn intField(obj: std.json.ObjectMap, key: []const u8) i32 {
        const v = obj.get(key) orelse return 0;
        return switch (v) {
            .integer => |n| std.math.cast(i32, n) orelse 0,
            .float => |n| @intFromFloat(n),
            else => 0,
        };
    }
};

pub const PersistedStore = struct {
    const Self = @This();

    pub const default_file_name = "state.json";
    const max_file_bytes = std.Io.Limit.limited(1024 * 1024);

    allocator: std.mem.Allocator,
    io: std.Io,
    dir_path: []u8,
    file_path: []u8,
    cache: std.StringHashMap([]u8),

    pub fn init(
        allocator: std.mem.Allocator,
        io: std.Io,
        publisher: []const u8,
        product: []const u8,
    ) !Self {
        const base_owned = localAppData(allocator) catch |e| blk: {
            log.err("PersistedStore: LOCALAPPDATA lookup failed: {s}, using CWD\n", .{@errorName(e)});
            break :blk try allocator.dupe(u8, "zigwinui-reactor-state");
        };
        defer allocator.free(base_owned);
        const dir_path = try std.fs.path.join(allocator, &.{ base_owned, publisher, product });
        errdefer allocator.free(dir_path);
        return initInDir(allocator, io, dir_path, default_file_name);
    }

    pub fn initAt(
        allocator: std.mem.Allocator,
        io: std.Io,
        dir_path: []const u8,
        file_name: []const u8,
    ) !Self {
        const owned_dir = try allocator.dupe(u8, dir_path);
        errdefer allocator.free(owned_dir);
        return initInDir(allocator, io, owned_dir, file_name);
    }

    fn initInDir(
        allocator: std.mem.Allocator,
        io: std.Io,
        owned_dir: []u8,
        file_name: []const u8,
    ) !Self {
        errdefer allocator.free(owned_dir);
        const cwd = std.Io.Dir.cwd();
        cwd.createDirPath(io, owned_dir) catch |e| {
            log.err("PersistedStore: createDirPath {s} failed: {s}\n", .{ owned_dir, @errorName(e) });
            return e;
        };
        const file_path = try std.fs.path.join(allocator, &.{ owned_dir, file_name });
        errdefer allocator.free(file_path);
        return .{
            .allocator = allocator,
            .io = io,
            .dir_path = owned_dir,
            .file_path = file_path,
            .cache = std.StringHashMap([]u8).init(allocator),
        };
    }

    pub fn deinit(self: *Self) void {
        var it = self.cache.iterator();
        while (it.next()) |entry| {
            self.allocator.free(entry.key_ptr.*);
            self.allocator.free(entry.value_ptr.*);
        }
        self.cache.deinit();
        self.allocator.free(self.dir_path);
        self.allocator.free(self.file_path);
    }

    pub fn load(self: *Self, key: []const u8, comptime T: type, initial: T) T {
        var arena = std.heap.ArenaAllocator.init(self.allocator);
        defer arena.deinit();
        const a = arena.allocator();

        if (self.cache.get(key)) |text| {
            return std.json.parseFromSliceLeaky(T, a, text, .{ .ignore_unknown_fields = true }) catch initial;
        }

        const cwd = std.Io.Dir.cwd();
        const data = cwd.readFileAlloc(self.io, self.file_path, a, max_file_bytes) catch return initial;
        const parsed = std.json.parseFromSliceLeaky(std.json.Value, a, data, .{}) catch return initial;
        if (parsed != .object) return initial;
        const v = parsed.object.get(key) orelse return initial;
        const text = std.json.Stringify.valueAlloc(a, v, .{}) catch return initial;
        const value = std.json.parseFromSliceLeaky(T, a, text, .{ .ignore_unknown_fields = true }) catch return initial;

        self.cachePut(key, text) catch |e| {
            log.err("PersistedStore.load: cache '{s}' failed: {s}\n", .{ key, @errorName(e) });
        };
        return value;
    }

    pub fn save(self: *Self, key: []const u8, comptime T: type, value: T) void {
        var arena = std.heap.ArenaAllocator.init(self.allocator);
        defer arena.deinit();
        const a = arena.allocator();

        const text = std.json.Stringify.valueAlloc(a, value, .{}) catch |e| {
            log.err("PersistedStore.save: stringify '{s}' failed: {s}\n", .{ key, @errorName(e) });
            return;
        };
        self.cachePut(key, text) catch |e| {
            log.err("PersistedStore.save: cache '{s}' failed: {s}\n", .{ key, @errorName(e) });
        };

        var root = std.json.ObjectMap.init(a, &.{}, &.{}) catch |e| {
            log.err("PersistedStore.save: init map failed: {s}\n", .{@errorName(e)});
            return;
        };
        const cwd = std.Io.Dir.cwd();
        if (cwd.readFileAlloc(self.io, self.file_path, a, max_file_bytes)) |old| {
            if (std.json.parseFromSliceLeaky(std.json.Value, a, old, .{})) |parsed| {
                if (parsed == .object) {
                    var it = parsed.object.iterator();
                    while (it.next()) |entry| {
                        if (entry.key_ptr.*.len == 0) continue;
                        root.put(a, entry.key_ptr.*, entry.value_ptr.*) catch |e| {
                            log.err("PersistedStore.save: merge '{s}' failed: {s}\n", .{ entry.key_ptr.*, @errorName(e) });
                            return;
                        };
                    }
                }
            } else |_| {}
        } else |_| {}

        const jv = std.json.parseFromSliceLeaky(std.json.Value, a, text, .{}) catch |e| {
            log.err("PersistedStore.save: encode '{s}' failed: {s}\n", .{ key, @errorName(e) });
            return;
        };
        root.put(a, key, jv) catch |e| {
            log.err("PersistedStore.save: put '{s}' failed: {s}\n", .{ key, @errorName(e) });
            return;
        };

        var out = std.Io.Writer.Allocating.init(a);
        defer out.deinit();
        std.json.Stringify.value(std.json.Value{ .object = root }, .{ .whitespace = .indent_2 }, &out.writer) catch |e| {
            log.err("PersistedStore.save: serialise failed: {s}\n", .{@errorName(e)});
            return;
        };
        cwd.writeFile(self.io, .{ .sub_path = self.file_path, .data = out.written() }) catch |e| {
            log.err("PersistedStore.save: write '{s}' failed: {s}\n", .{ key, @errorName(e) });
            return;
        };
        log.trace("PersistedStore: saved '{s}'\n", .{key});
    }

    fn cachePut(self: *Self, key: []const u8, text: []const u8) !void {
        const owned_key = try self.allocator.dupe(u8, key);
        errdefer self.allocator.free(owned_key);
        const owned_text = try self.allocator.dupe(u8, text);
        errdefer self.allocator.free(owned_text);
        const gop = try self.cache.getOrPut(owned_key);
        if (gop.found_existing) {
            self.allocator.free(owned_key);
            self.allocator.free(gop.value_ptr.*);
        }
        gop.value_ptr.* = owned_text;
    }
};

pub fn KeyedStore(comptime T: type) type {
    return struct {
        store: *PersistedStore,

        pub fn load(self: @This(), key: []const u8, initial: T) T {
            return self.store.load(key, T, initial);
        }
        pub fn save(self: @This(), key: []const u8, value: T) void {
            self.store.save(key, T, value);
        }
    };
}

pub fn formatKey(
    allocator: std.mem.Allocator,
    scope: []const u8,
    key: []const u8,
    version: []const u8,
) ![]u8 {
    return std.fmt.allocPrint(allocator, "{s}|{s}#{s}", .{ scope, key, version });
}

pub fn localAppData(allocator: std.mem.Allocator) ![]u8 {
    const name = hstring.utf8ToWide(allocator, "LOCALAPPDATA") catch |e| return e;
    defer allocator.free(name);

    const len = w.kernel32.GetEnvironmentVariableW(name.ptr, null, 0);
    if (len == 0) return error.EnvMissing;
    const wide = try allocator.allocSentinel(u16, len, 0);
    defer allocator.free(wide);
    const got = w.kernel32.GetEnvironmentVariableW(name.ptr, wide.ptr, len);
    if (got == 0 or got > len) return error.EnvReadFailed;
    return hstring.wideToUtf8(allocator, wide[0..got :0]);
}

test "Placement defaults to zeros" {
    const p = Placement{};
    try std.testing.expectEqual(@as(i32, 0), p.x);
    try std.testing.expectEqual(@as(i32, 0), p.height);
}

const Sample = struct {
    n: u32 = 0,
    flag: bool = false,
    delta: i32 = 0,
};

fn testStoreDir(a: std.mem.Allocator, tmp: *const std.testing.TmpDir) ![]u8 {
    return std.fs.path.join(a, &.{ ".zig-cache", "tmp", tmp.sub_path[0..] });
}

fn testStatePath(a: std.mem.Allocator, tmp: *const std.testing.TmpDir) ![]u8 {
    return std.fs.path.join(a, &.{ ".zig-cache", "tmp", tmp.sub_path[0..], PersistedStore.default_file_name });
}

fn makeStore(tmp: *const std.testing.TmpDir) !PersistedStore {
    const a = std.testing.allocator;
    const dir = try testStoreDir(a, tmp);
    defer a.free(dir);
    return PersistedStore.initAt(a, std.testing.io, dir, PersistedStore.default_file_name);
}

fn readRaw(a: std.mem.Allocator, tmp: *const std.testing.TmpDir) ![]u8 {
    const path = try testStatePath(a, tmp);
    defer a.free(path);
    return std.Io.Dir.cwd().readFileAlloc(std.testing.io, path, a, std.Io.Limit.limited(1024 * 1024));
}

test "PersistedStore: read/write roundtrip through disk" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();

    const key = try formatKey(std.testing.allocator, "persist", "counter", "v1");
    defer std.testing.allocator.free(key);

    const v = Sample{ .n = 42, .flag = true, .delta = -7 };
    {
        var writer = try makeStore(&tmp);
        defer writer.deinit();
        writer.save(key, Sample, v);
    }
    {
        var reader = try makeStore(&tmp);
        defer reader.deinit();
        const got = reader.load(key, Sample, .{});
        try std.testing.expectEqual(@as(u32, 42), got.n);
        try std.testing.expect(got.flag);
        try std.testing.expectEqual(@as(i32, -7), got.delta);
    }
}

test "PersistedStore: merge preserves other keys" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const a = std.testing.allocator;

    {
        var s = try makeStore(&tmp);
        defer s.deinit();
        s.save("persist|a#v1", Sample, .{ .n = 1 });
        s.save("persist|b#v1", Sample, .{ .n = 2, .flag = true });
    }
    const raw = try readRaw(a, &tmp);
    defer a.free(raw);
    const parsed = try std.json.parseFromSlice(std.json.Value, a, raw, .{});
    defer parsed.deinit();
    try std.testing.expectEqual(@as(usize, 2), parsed.value.object.count());
    try std.testing.expect(parsed.value.object.contains("persist|a#v1"));
    try std.testing.expect(parsed.value.object.contains("persist|b#v1"));

    var s2 = try makeStore(&tmp);
    defer s2.deinit();
    try std.testing.expectEqual(@as(u32, 1), s2.load("persist|a#v1", Sample, .{}).n);
    try std.testing.expectEqual(@as(u32, 2), s2.load("persist|b#v1", Sample, .{}).n);
}

test "PersistedStore: corrupt file is tolerated and not overwritten" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const a = std.testing.allocator;

    const path = try testStatePath(a, &tmp);
    defer a.free(path);
    try std.Io.Dir.cwd().writeFile(std.testing.io, .{ .sub_path = path, .data = "{ this is not json" });

    var s = try makeStore(&tmp);
    defer s.deinit();
    const got = s.load("persist|k#v1", Sample, .{ .n = 9 });
    try std.testing.expectEqual(@as(u32, 9), got.n);

    const raw = try readRaw(a, &tmp);
    defer a.free(raw);
    try std.testing.expectEqualStrings("{ this is not json", raw);
}

test "PersistedStore: failed load is not cached; failed save keeps memory value" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    const a = std.testing.allocator;

    var s = try makeStore(&tmp);
    defer s.deinit();

    try std.testing.expectEqual(@as(u32, 7), s.load("persist|missing#v1", Sample, .{ .n = 7 }).n);

    s.save("persist|other#v1", Sample, .{ .n = 3 });
    const again = s.load("persist|missing#v1", Sample, .{ .n = 99 });
    try std.testing.expectEqual(@as(u32, 99), again.n);
    const raw = try readRaw(a, &tmp);
    defer a.free(raw);
    try std.testing.expect(std.mem.indexOf(u8, raw, "persist|missing#v1") == null);

    const good_path = s.file_path;
    const bad = try std.fs.path.join(a, &.{ s.dir_path, "no-such-parent", "state.json" });
    defer a.free(bad);
    s.file_path = bad;
    s.save("persist|k#v1", Sample, .{ .n = 55 });
    s.file_path = good_path;
    try std.testing.expectEqual(@as(u32, 55), s.load("persist|k#v1", Sample, .{}).n);
}

test "PersistedStore: different keys are isolated" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();

    {
        var s = try makeStore(&tmp);
        defer s.deinit();
        s.save("persist|a#v1", Sample, .{ .n = 1, .flag = false });
        s.save("persist|b#v1", Sample, .{ .n = 2, .flag = true, .delta = 5 });
    }
    var s2 = try makeStore(&tmp);
    defer s2.deinit();
    const av = s2.load("persist|a#v1", Sample, .{});
    const bv = s2.load("persist|b#v1", Sample, .{});
    try std.testing.expectEqual(@as(u32, 1), av.n);
    try std.testing.expect(!av.flag);
    try std.testing.expectEqual(@as(i32, 0), av.delta);
    try std.testing.expectEqual(@as(u32, 2), bv.n);
    try std.testing.expect(bv.flag);
    try std.testing.expectEqual(@as(i32, 5), bv.delta);
}

test "KeyedStore: typed wrapper delegates to the host store" {
    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();

    var store = try makeStore(&tmp);
    defer store.deinit();
    const typed = KeyedStore(Sample){ .store = &store };
    typed.save("persist|typed#v1", .{ .n = 12, .flag = true });
    const got = typed.load("persist|typed#v1", .{});
    try std.testing.expectEqual(@as(u32, 12), got.n);
    try std.testing.expect(got.flag);
}

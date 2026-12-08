const std = @import("std");

pub const Edit = union(enum) {
    insert: struct { at: usize, key: []const u8 },
    remove_at: usize,
    move: struct { from: usize, to: usize },
};

pub const Reason = enum {
    duplicate_key,
    empty_key,
    high_churn,
};

pub const Result = union(enum) {
    edits: []const Edit,
    reset: Reason,
};

const churn_floor: usize = 8;
const churn_divisor: usize = 4;

fn keyEq(a: []const u8, b: []const u8) bool {
    return std.mem.eql(u8, a, b);
}

pub fn diff(
    allocator: std.mem.Allocator,
    old_keys: []const []const u8,
    new_keys: []const []const u8,
) !Result {
    var seen = std.StringHashMap(void).init(allocator);
    defer seen.deinit();
    for (old_keys) |k| {
        if (k.len == 0) return .{ .reset = .empty_key };
        if (seen.contains(k)) return .{ .reset = .duplicate_key };
        try seen.put(k, {});
    }
    seen.clearRetainingCapacity();
    for (new_keys) |k| {
        if (k.len == 0) return .{ .reset = .empty_key };
        if (seen.contains(k)) return .{ .reset = .duplicate_key };
        try seen.put(k, {});
    }

    const limit = @min(old_keys.len, new_keys.len);
    var prefix: usize = 0;
    while (prefix < limit and keyEq(old_keys[prefix], new_keys[prefix])) : (prefix += 1) {}
    var suffix: usize = 0;
    while (suffix < limit - prefix and
        keyEq(old_keys[old_keys.len - 1 - suffix], new_keys[new_keys.len - 1 - suffix])) : (suffix += 1)
    {}

    const old_diff_len = old_keys.len - prefix - suffix;
    const new_diff_len = new_keys.len - prefix - suffix;

    var survivors = std.StringHashMap(usize).init(allocator);
    defer survivors.deinit();
    for (old_keys[prefix .. old_keys.len - suffix], prefix..) |k, i| {
        try survivors.put(k, i);
    }

    var retained: usize = 0;
    for (new_keys[prefix .. new_keys.len - suffix]) |k| {
        if (survivors.contains(k)) retained += 1;
    }
    const additions = new_diff_len - retained;
    const removals = old_diff_len - retained;
    const churn = additions + removals;
    if (churn >= churn_floor and churn * churn_divisor > @max(old_keys.len, 1)) {
        return .{ .reset = .high_churn };
    }

    const cur_old = try allocator.alloc(usize, old_keys.len);
    defer allocator.free(cur_old);
    const cur_new = try allocator.alloc(usize, new_keys.len);
    defer allocator.free(cur_new);
    const placed = try allocator.alloc(bool, new_keys.len);
    defer allocator.free(placed);
    for (cur_old, 0..) |*v, i| v.* = i;
    @memset(placed, false);

    var edits: std.ArrayListUnmanaged(Edit) = .empty;
    errdefer edits.deinit(allocator);

    var desired = prefix;
    while (desired < new_keys.len - suffix) : (desired += 1) {
        const k = new_keys[desired];
        if (survivors.fetchRemove(k)) |entry| {
            const old_index = entry.value;
            const from = cur_old[old_index];
            if (from != desired) {
                try edits.append(allocator, .{ .move = .{ .from = from, .to = desired } });
                shift(cur_old, cur_new, placed, from, desired);
            }
            cur_new[desired] = desired;
            placed[desired] = true;
            cur_old[old_index] = desired;
        } else {
            try edits.append(allocator, .{ .insert = .{ .at = desired, .key = k } });
            shiftInsert(cur_old, cur_new, placed, desired);
            cur_new[desired] = desired;
            placed[desired] = true;
        }
    }

    var doomed: std.ArrayListUnmanaged(usize) = .empty;
    defer doomed.deinit(allocator);
    var it = survivors.iterator();
    while (it.next()) |entry| try doomed.append(allocator, cur_old[entry.value_ptr.*]);
    std.mem.sort(usize, doomed.items, {}, std.sort.desc(usize));
    for (doomed.items) |idx| try edits.append(allocator, .{ .remove_at = idx });

    return .{ .edits = try edits.toOwnedSlice(allocator) };
}

fn shift(cur_old: []usize, cur_new: []usize, placed: []const bool, from: usize, to: usize) void {
    if (from < to) {
        for (cur_old) |*v| {
            if (v.* > from and v.* <= to) v.* -= 1;
        }
        for (cur_new, placed) |*v, ok| {
            if (ok and v.* > from and v.* <= to) v.* -= 1;
        }
    } else {
        for (cur_old) |*v| {
            if (v.* >= to and v.* < from) v.* += 1;
        }
        for (cur_new, placed) |*v, ok| {
            if (ok and v.* >= to and v.* < from) v.* += 1;
        }
    }
}

fn shiftInsert(cur_old: []usize, cur_new: []usize, placed: []const bool, at: usize) void {
    for (cur_old) |*v| {
        if (v.* >= at) v.* += 1;
    }
    for (cur_new, placed) |*v, ok| {
        if (ok and v.* >= at) v.* += 1;
    }
}

fn expectEditsEqual(expected: []const Edit, actual: []const Edit) !void {
    try std.testing.expectEqual(expected.len, actual.len);
    for (expected, actual) |e, a| {
        switch (e) {
            .insert => |x| switch (a) {
                .insert => |y| {
                    try std.testing.expectEqual(x.at, y.at);
                    try std.testing.expectEqualStrings(x.key, y.key);
                },
                else => return error.TestUnexpectedEdit,
            },
            .remove_at => |x| switch (a) {
                .remove_at => |y| try std.testing.expectEqual(x, y),
                else => return error.TestUnexpectedEdit,
            },
            .move => |x| switch (a) {
                .move => |y| {
                    try std.testing.expectEqual(x.from, y.from);
                    try std.testing.expectEqual(x.to, y.to);
                },
                else => return error.TestUnexpectedEdit,
            },
        }
    }
}

fn expectKeysEqual(expected: []const []const u8, actual: []const []const u8) !void {
    try std.testing.expectEqual(expected.len, actual.len);
    for (expected, actual) |e, a| try std.testing.expectEqualStrings(e, a);
}

fn applyAndCheck(allocator: std.mem.Allocator, old: []const []const u8, edits: []const Edit, new: []const []const u8) !void {
    var shadow: std.ArrayListUnmanaged([]const u8) = .empty;
    defer shadow.deinit(allocator);
    try shadow.appendSlice(allocator, old);
    for (edits) |e| switch (e) {
        .insert => |ins| try shadow.insert(allocator, ins.at, ins.key),
        .remove_at => |idx| _ = shadow.orderedRemove(idx),
        .move => |mv| {
            const key = shadow.orderedRemove(mv.from);
            try shadow.insert(allocator, mv.to, key);
        },
    };
    try expectKeysEqual(new, shadow.items);
}

fn expectDiff(allocator: std.mem.Allocator, old: []const []const u8, new: []const []const u8, expected: []const Edit) !void {
    const result = try diff(allocator, old, new);
    switch (result) {
        .reset => |reason| {
            std.debug.print("unexpected reset: {s}\n", .{@tagName(reason)});
            return error.TestUnexpectedReset;
        },
        .edits => |edits| {
            defer allocator.free(edits);
            try expectEditsEqual(expected, edits);
            try applyAndCheck(allocator, old, edits, new);
        },
    }
}

fn expectReset(allocator: std.mem.Allocator, old: []const []const u8, new: []const []const u8, expected: Reason) !void {
    const result = try diff(allocator, old, new);
    switch (result) {
        .reset => |reason| try std.testing.expectEqual(expected, reason),
        .edits => |edits| {
            allocator.free(edits);
            return error.TestUnexpectedEdits;
        },
    }
}

fn expectIncremental(allocator: std.mem.Allocator, old: []const []const u8, new: []const []const u8) !void {
    const result = try diff(allocator, old, new);
    switch (result) {
        .reset => |reason| {
            std.debug.print("unexpected reset: {s}\n", .{@tagName(reason)});
            return error.TestUnexpectedReset;
        },
        .edits => |edits| {
            defer allocator.free(edits);
            try applyAndCheck(allocator, old, edits, new);
        },
    }
}

fn makeKeys(allocator: std.mem.Allocator, prefix: []const u8, count: usize) ![][]const u8 {
    const keys = try allocator.alloc([]const u8, count);
    for (keys, 0..) |*k, i| k.* = try std.fmt.allocPrint(allocator, "{s}{d}", .{ prefix, i });
    return keys;
}

fn freeKeys(allocator: std.mem.Allocator, keys: [][]const u8) void {
    for (keys) |k| allocator.free(k);
    allocator.free(keys);
}

test "head insert" {
    const a = std.testing.allocator;
    const old = [_][]const u8{ "a", "b" };
    const new = [_][]const u8{ "x", "a", "b" };
    try expectDiff(a, &old, &new, &.{.{ .insert = .{ .at = 0, .key = "x" } }});
}

test "tail insert" {
    const a = std.testing.allocator;
    const old = [_][]const u8{ "a", "b" };
    const new = [_][]const u8{ "a", "b", "x" };
    try expectDiff(a, &old, &new, &.{.{ .insert = .{ .at = 2, .key = "x" } }});
}

test "middle insert" {
    const a = std.testing.allocator;
    const old = [_][]const u8{ "a", "c" };
    const new = [_][]const u8{ "a", "b", "c" };
    try expectDiff(a, &old, &new, &.{.{ .insert = .{ .at = 1, .key = "b" } }});
}

test "delete one" {
    const a = std.testing.allocator;
    const old = [_][]const u8{ "a", "b", "c" };
    const new = [_][]const u8{ "a", "c" };
    try expectDiff(a, &old, &new, &[_]Edit{.{ .remove_at = 1 }});
}

test "reorder with one move" {
    const a = std.testing.allocator;
    const old = [_][]const u8{ "a", "b", "c" };
    const new = [_][]const u8{ "c", "a", "b" };
    try expectDiff(a, &old, &new, &.{.{ .move = .{ .from = 2, .to = 0 } }});
}

test "reorder with two moves" {
    const a = std.testing.allocator;
    const old = [_][]const u8{ "a", "b", "c", "d" };
    const new = [_][]const u8{ "b", "d", "a", "c" };
    try expectDiff(a, &old, &new, &.{
        .{ .move = .{ .from = 1, .to = 0 } },
        .{ .move = .{ .from = 3, .to = 1 } },
    });
}

test "full replace" {
    const a = std.testing.allocator;
    const old = [_][]const u8{ "a", "b" };
    const new = [_][]const u8{ "x", "y" };
    try expectDiff(a, &old, &new, &.{
        .{ .insert = .{ .at = 0, .key = "x" } },
        .{ .insert = .{ .at = 1, .key = "y" } },
        .{ .remove_at = 3 },
        .{ .remove_at = 2 },
    });
}

test "empty to non-empty" {
    const a = std.testing.allocator;
    const old = [_][]const u8{};
    const new = [_][]const u8{ "a", "b" };
    try expectDiff(a, &old, &new, &.{
        .{ .insert = .{ .at = 0, .key = "a" } },
        .{ .insert = .{ .at = 1, .key = "b" } },
    });
}

test "non-empty to empty" {
    const a = std.testing.allocator;
    const old = [_][]const u8{ "a", "b" };
    const new = [_][]const u8{};
    try expectDiff(a, &old, &new, &[_]Edit{ .{ .remove_at = 1 }, .{ .remove_at = 0 } });
}

test "both empty and no-op produce no edits" {
    const a = std.testing.allocator;
    const empty = [_][]const u8{};
    try expectDiff(a, &empty, &empty, &.{});

    const old = [_][]const u8{ "a", "b" };
    try expectDiff(a, &old, &old, &.{});
}

test "duplicate key in new bails out" {
    const a = std.testing.allocator;
    const old = [_][]const u8{ "a", "b" };
    const new = [_][]const u8{ "a", "a", "b" };
    try expectReset(a, &old, &new, .duplicate_key);
}

test "duplicate key in old bails out" {
    const a = std.testing.allocator;
    const old = [_][]const u8{ "a", "a", "b" };
    const new = [_][]const u8{ "a", "b" };
    try expectReset(a, &old, &new, .duplicate_key);
}

test "empty key in new bails out" {
    const a = std.testing.allocator;
    const old = [_][]const u8{ "a", "b" };
    const new = [_][]const u8{ "a", "", "b" };
    try expectReset(a, &old, &new, .empty_key);
}

test "empty key in old bails out" {
    const a = std.testing.allocator;
    const old = [_][]const u8{ "", "b" };
    const new = [_][]const u8{"b"};
    try expectReset(a, &old, &new, .empty_key);
}

test "high churn bails out" {
    const a = std.testing.allocator;
    const old = try makeKeys(a, "k", 16);
    defer freeKeys(a, old);
    const new = try makeKeys(a, "n", 8);
    defer freeKeys(a, new);
    try expectReset(a, old, new, .high_churn);
}

test "churn at threshold with large old list stays incremental" {
    const a = std.testing.allocator;
    const old = try makeKeys(a, "k", 100);
    defer freeKeys(a, old);
    const new = try a.alloc([]const u8, 100);
    defer a.free(new);
    for (old, 0..) |k, i| new[i] = k;
    for (0..4) |j| new[48 + j] = try std.fmt.allocPrint(a, "x{d}", .{j});
    defer for (new[48..52]) |k| a.free(k);
    try expectIncremental(a, old, new);
}

test "churn below floor stays incremental despite small old list" {
    const a = std.testing.allocator;
    const old = [_][]const u8{ "a", "b" };
    const new = [_][]const u8{ "x0", "x1", "x2", "x3", "x4", "x5", "x6", "a", "b" };
    try expectIncremental(a, &old, &new);
}

test "equal prefix and suffix are stripped" {
    const a = std.testing.allocator;
    const old = [_][]const u8{ "keep0", "a", "b", "c", "keep1" };
    const new = [_][]const u8{ "keep0", "x", "c", "keep1" };
    try expectDiff(a, &old, &new, &.{
        .{ .insert = .{ .at = 1, .key = "x" } },
        .{ .remove_at = 3 },
        .{ .remove_at = 2 },
    });
}

test "prefix/suffix items shift under inner moves" {
    const a = std.testing.allocator;
    const old = [_][]const u8{ "keep0", "a", "b", "c", "keep1" };
    const new = [_][]const u8{ "keep0", "c", "b", "x", "keep1" };
    try expectDiff(a, &old, &new, &.{
        .{ .move = .{ .from = 3, .to = 1 } },
        .{ .move = .{ .from = 3, .to = 2 } },
        .{ .insert = .{ .at = 3, .key = "x" } },
        .{ .remove_at = 4 },
    });
}

test "non-keyed index-string fallback" {
    const a = std.testing.allocator;
    const old = [_][]const u8{ "0", "1", "2" };
    const new = [_][]const u8{ "0", "1" };
    try expectDiff(a, &old, &new, &[_]Edit{.{ .remove_at = 2 }});
}

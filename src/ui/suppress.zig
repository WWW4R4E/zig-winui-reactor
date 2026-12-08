const std = @import("std");

pub const Token = struct {
    id: u64 = 0,
};

pub const EchoSuppressor = struct {
    pub const capacity: usize = 8;

    pending: [8]u64 = std.mem.zeroes([8]u64),
    count: usize = 0,
    next_id: u64 = 0,

    pub fn begin(self: *EchoSuppressor) Token {
        self.next_id +%= 1;
        const id: u64 = if (self.next_id == 0) 1 else self.next_id;
        if (self.count < capacity) {
            self.pending[self.count] = id;
            self.count += 1;
        }
        return .{ .id = id };
    }

    pub fn shouldSuppress(self: *EchoSuppressor, token: Token) bool {
        if (self.count == 0) return false;
        if (token.id == 0) {
            self.removeAt(0);
            return true;
        }
        for (self.pending[0..self.count], 0..) |id, i| {
            if (id == token.id) {
                self.removeAt(i);
                return true;
            }
        }
        return false;
    }

    pub fn pendingCount(self: *const EchoSuppressor) usize {
        return self.count;
    }

    pub fn clear(self: *EchoSuppressor) void {
        self.count = 0;
    }

    fn removeAt(self: *EchoSuppressor, index: usize) void {
        var i = index;
        while (i + 1 < self.count) : (i += 1) self.pending[i] = self.pending[i + 1];
        self.count -= 1;
    }
};

fn hashBytes(bytes: []const u8) u64 {
    return std.hash.Wyhash.hash(0, bytes);
}

pub fn valuesEqual(comptime T: type, a: T, b: T) bool {
    return switch (@typeInfo(T)) {
        .int, .float, .bool, .@"enum", .comptime_int, .comptime_float, .void => a == b,
        .pointer => |info| if (info.size == .slice)
            if (a.len == b.len)
                hashBytes(std.mem.sliceAsBytes(a)) == hashBytes(std.mem.sliceAsBytes(b))
            else
                false
        else
            a == b,
        .array, .@"struct", .@"union", .optional, .error_union, .vector => std.meta.eql(a, b),
        else => hashBytes(std.mem.asBytes(&a)) == hashBytes(std.mem.asBytes(&b)),
    };
}

pub fn valueDiff(
    comptime T: type,
    current: T,
    next: T,
    write_ctx: *anyopaque,
    write: *const fn (*anyopaque, T) void,
    suppressor: ?*EchoSuppressor,
) bool {
    if (valuesEqual(T, current, next)) return false;
    if (suppressor) |s| _ = s.begin();
    write(write_ctx, next);
    return true;
}

const Record = struct {
    writes: std.ArrayListUnmanaged(u32) = .empty,

    fn writeU32(ctx: *anyopaque, v: u32) void {
        const r: *Record = @ptrCast(@alignCast(ctx));
        r.writes.append(std.testing.allocator, v) catch unreachable;
    }
};

test "EchoSuppressor: token is consumed once, then queries return false" {
    var s = EchoSuppressor{};
    const t = s.begin();
    try std.testing.expectEqual(@as(usize, 1), s.pendingCount());
    try std.testing.expect(s.shouldSuppress(t));
    try std.testing.expectEqual(@as(usize, 0), s.pendingCount());
    try std.testing.expect(!s.shouldSuppress(t));
    try std.testing.expect(!s.shouldSuppress(.{}));
    const t1 = s.begin();
    const t2 = s.begin();
    try std.testing.expect(s.shouldSuppress(t1));
    try std.testing.expect(s.shouldSuppress(t2));
    try std.testing.expect(!s.shouldSuppress(t1));
    try std.testing.expectEqual(@as(usize, 0), s.pendingCount());
}

test "valuesEqual: scalar / composite / slice dispatch" {
    try std.testing.expect(valuesEqual(u32, 7, 7));
    try std.testing.expect(!valuesEqual(u32, 7, 8));
    try std.testing.expect(valuesEqual(bool, true, true));
    try std.testing.expect(!valuesEqual(bool, true, false));

    const Pair = struct { a: u16, b: i8 };
    try std.testing.expect(valuesEqual(Pair, .{ .a = 3, .b = -1 }, .{ .a = 3, .b = -1 }));
    try std.testing.expect(!valuesEqual(Pair, .{ .a = 3, .b = -1 }, .{ .a = 3, .b = 2 }));
    try std.testing.expect(valuesEqual([3]u8, .{ 1, 2, 3 }, .{ 1, 2, 3 }));

    const s1 = "hello";
    const s2 = "hello";
    const s3 = "world";
    try std.testing.expect(valuesEqual([]const u8, s1, s2));
    try std.testing.expect(!valuesEqual([]const u8, s1, s3));
    try std.testing.expect(!valuesEqual([]const u8, s1, "hell"));
}

test "valueDiff: equal value emits zero writes and leaves no dangling token" {
    var rec = Record{};
    defer rec.writes.deinit(std.testing.allocator);
    var sup = EchoSuppressor{};

    const emitted = valueDiff(u32, 42, 42, @ptrCast(&rec), Record.writeU32, &sup);
    try std.testing.expect(!emitted);
    try std.testing.expectEqual(@as(usize, 0), rec.writes.items.len);
    try std.testing.expectEqual(@as(usize, 0), sup.pendingCount());
}

test "valueDiff: different value emits a write and arms one token" {
    var rec = Record{};
    defer rec.writes.deinit(std.testing.allocator);
    var sup = EchoSuppressor{};

    const emitted = valueDiff(u32, 42, 43, @ptrCast(&rec), Record.writeU32, &sup);
    try std.testing.expect(emitted);
    try std.testing.expectEqual(@as(usize, 1), rec.writes.items.len);
    try std.testing.expectEqual(@as(u32, 43), rec.writes.items[0]);
    try std.testing.expectEqual(@as(usize, 1), sup.pendingCount());
    try std.testing.expect(sup.shouldSuppress(.{}));
    try std.testing.expectEqual(@as(usize, 0), sup.pendingCount());
}

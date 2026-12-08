const std = @import("std");

pub const Hasher = struct {
    h: u64 = 0xcbf29ce484222325,

    pub fn bytes(self: *Hasher, data: []const u8) void {
        for (data) |b| {
            self.h ^= b;
            self.h *%= 0x100000001b3;
        }
    }

    pub fn word(self: *Hasher, value: u64) void {
        var buf: [8]u8 = undefined;
        std.mem.writeInt(u64, &buf, value, .little);
        self.bytes(&buf);
    }

    pub fn finish(self: Hasher) u64 {
        return if (self.h == 0) 1 else self.h;
    }
};

pub fn fingerprint(comptime T: type, value: T, h: *Hasher) void {
    const ti = @typeInfo(T);
    switch (ti) {
        .void,
        .noreturn,
        .@"opaque",
        .spirv,
        .undefined,
        .null,
        .type,
        .enum_literal,
        .frame,
        .comptime_float,
        .comptime_int,
        .@"fn",
        => {},
        .bool => h.word(@intFromBool(value)),
        .int => {
            const U = @Int(.unsigned, @sizeOf(T) * 8);
            const bits: U = @bitCast(value);
            h.word(@as(u64, bits));
        },
        .float => {
            const U = @Int(.unsigned, @sizeOf(T) * 8);
            const bits: U = @bitCast(value);
            h.word(@as(u64, bits));
        },
        .@"enum" => h.bytes(@tagName(value)),
        .pointer => |p| {
            switch (p.size) {
                .slice => {
                    if (p.child == u8) h.bytes(value);
                },
                .one => switch (@typeInfo(p.child)) {
                    .@"fn" => h.word(@intFromPtr(value)),
                    .array => |arr| {
                        if (arr.child == u8) {
                            h.bytes((@as([*]const u8, @ptrCast(value)))[0..arr.len]);
                        }
                    },
                    else => {},
                },
                else => {},
            }
        },
        .array => |arr| {
            for (&value) |*item| fingerprint(arr.child, item.*, h);
        },
        .@"struct" => |s| {
            inline for (s.field_names, s.field_types, s.field_attrs) |name, FT, attrs| {
                if (!attrs.@"comptime") fingerprint(FT, @field(value, name), h);
            }
        },
        .optional => |o| {
            if (value) |inner| {
                h.bytes("1");
                fingerprint(o.child, inner, h);
            } else {
                h.bytes("0");
            }
        },
        .@"union" => |u| {
            if (u.tag_type != null) h.bytes(@tagName(value));
        },
        else => {},
    }
}

pub fn autoScope(comptime C: type, app_ctx: *const C) u64 {
    var h = Hasher{};
    h.bytes(@typeName(C));
    fingerprint(C, app_ctx.*, &h);
    return h.finish();
}

const Ctx = struct {
    tag: []const u8,
    settings: bool,
    index: usize,
    note: ?[]const u8 = null,
    state: *const u8 = undefined,
};

test "auto scope: same bytes at different addresses get the same identity" {
    var copy = "sample-page-4".*;
    const tag_a: []const u8 = "sample-page-4";
    const tag_b: []const u8 = &copy;
    const c1 = Ctx{ .tag = tag_a, .settings = false, .index = 3 };
    const c2 = Ctx{ .tag = tag_b, .settings = false, .index = 3 };
    try std.testing.expect(c1.tag.ptr != c2.tag.ptr);
    try std.testing.expectEqual(autoScope(Ctx, &c1), autoScope(Ctx, &c2));
}

test "auto scope: different content values never collide" {
    const a = Ctx{ .tag = "sample-page-1", .settings = false, .index = 0 };
    const b = Ctx{ .tag = "sample-page-4", .settings = false, .index = 0 };
    const c = Ctx{ .tag = "sample-page-1", .settings = true, .index = 0 };
    const d = Ctx{ .tag = "sample-page-1", .settings = false, .index = 1 };
    try std.testing.expect(autoScope(Ctx, &a) != autoScope(Ctx, &b));
    try std.testing.expect(autoScope(Ctx, &a) != autoScope(Ctx, &c));
    try std.testing.expect(autoScope(Ctx, &a) != autoScope(Ctx, &d));
}

test "auto scope: optional payload and builder type participate" {
    const a = Ctx{ .tag = "x", .settings = false, .index = 0 };
    const b = Ctx{ .tag = "x", .settings = false, .index = 0, .note = "hint" };
    try std.testing.expect(autoScope(Ctx, &a) != autoScope(Ctx, &b));

    const Other = struct { tag: []const u8, settings: bool, index: usize, note: ?[]const u8 = null, state: *const u8 = undefined };
    const other = Other{ .tag = "x", .settings = false, .index = 0 };
    try std.testing.expect(autoScope(Ctx, &a) != autoScope(Other, &other));
}

test "auto scope: host pointers are skipped, function addresses are not" {
    var s1: u8 = 1;
    var s2: u8 = 2;
    const a = Ctx{ .tag = "x", .settings = false, .index = 0, .state = &s1 };
    const b = Ctx{ .tag = "x", .settings = false, .index = 0, .state = &s2 };
    try std.testing.expectEqual(autoScope(Ctx, &a), autoScope(Ctx, &b));

    const FnCtx = struct { f: *const fn () void };
    const f1 = FnCtx{ .f = testFn1 };
    const f2 = FnCtx{ .f = testFn2 };
    try std.testing.expect(autoScope(FnCtx, &f1) != autoScope(FnCtx, &f2));
}

fn testFn1() void {}
fn testFn2() void {}

test "auto scope: never returns the reserved root scope" {
    const Empty = struct {};
    const empty = Empty{};
    try std.testing.expect(autoScope(Empty, &empty) != 0);
}

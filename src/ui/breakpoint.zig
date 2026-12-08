const std = @import("std");

pub const Breakpoint = struct {
    min_width: f64,
    active: bool = false,

    pub fn init(min_width: f64) Breakpoint {
        return .{ .min_width = min_width };
    }

    pub fn eval(self: *Breakpoint, width: f64) bool {
        const next = width >= self.min_width;
        const flipped = next != self.active;
        self.active = next;
        return flipped;
    }

    pub fn isActive(self: *const Breakpoint) bool {
        return self.active;
    }
};

pub const Flip = struct {
    name: []const u8,
    active: bool,
};

pub const Spec = struct {
    name: []const u8,
    min_width: f64,
};

pub const default_specs = [_]Spec{
    .{ .name = "sm", .min_width = 640 },
    .{ .name = "md", .min_width = 1024 },
    .{ .name = "lg", .min_width = 1440 },
};

pub fn BreakpointSet(comptime capacity: usize) type {
    return struct {
        const Self = @This();

        const Entry = struct {
            name: []const u8,
            bp: Breakpoint,
        };

        entries: [capacity]Entry = undefined,
        flips: [capacity]Flip = undefined,
        count: usize = 0,

        pub fn add(self: *Self, name: []const u8, min_width: f64) !void {
            if (self.count >= capacity) return error.BreakpointSetFull;
            self.entries[self.count] = .{ .name = name, .bp = Breakpoint.init(min_width) };
            self.count += 1;
        }

        pub fn addSpecs(self: *Self, specs: []const Spec) !void {
            for (specs) |spec| try self.add(spec.name, spec.min_width);
        }

        pub fn eval(self: *Self, width: f64) []const Flip {
            var n: usize = 0;
            var i: usize = 0;
            while (i < self.count) : (i += 1) {
                if (self.entries[i].bp.eval(width)) {
                    self.flips[n] = .{
                        .name = self.entries[i].name,
                        .active = self.entries[i].bp.active,
                    };
                    n += 1;
                }
            }
            return self.flips[0..n];
        }

        pub fn isActive(self: *const Self, name: []const u8) ?bool {
            var i: usize = 0;
            while (i < self.count) : (i += 1) {
                if (std.mem.eql(u8, self.entries[i].name, name)) return self.entries[i].bp.active;
            }
            return null;
        }

        pub fn len(self: *const Self) usize {
            return self.count;
        }
    };
}

test "boundary: width == min_width activates (>= is inclusive)" {
    var bp = Breakpoint.init(640);
    try std.testing.expect(!bp.isActive());
    try std.testing.expect(bp.eval(640));
    try std.testing.expect(bp.isActive());
}

test "below / above threshold: eval reports the state and flips once" {
    var bp = Breakpoint.init(640);
    try std.testing.expect(!bp.eval(639.999));
    try std.testing.expect(!bp.isActive());
    try std.testing.expect(bp.eval(640.001));
    try std.testing.expect(bp.isActive());
}

test "delta-driven: a stable width never flips again" {
    var bp = Breakpoint.init(640);
    try std.testing.expect(bp.eval(700));
    try std.testing.expect(!bp.eval(700));
    try std.testing.expect(!bp.eval(700));
    try std.testing.expect(bp.isActive());
}

test "flip detection: true -> false -> true, each crossing reported once" {
    var bp = Breakpoint.init(640);
    _ = bp.eval(700);
    try std.testing.expect(bp.eval(600));
    try std.testing.expect(!bp.isActive());
    try std.testing.expect(!bp.eval(600));
    try std.testing.expect(bp.eval(650));
    try std.testing.expect(bp.isActive());
}

test "BreakpointSet: one width drives several named breakpoints, only flips reported" {
    var set = BreakpointSet(3){};
    try set.addSpecs(&default_specs);
    try std.testing.expectEqual(@as(usize, 3), set.len());

    const first = set.eval(700);
    try std.testing.expectEqual(@as(usize, 1), first.len);
    try std.testing.expectEqualStrings("sm", first[0].name);
    try std.testing.expect(first[0].active);
    try std.testing.expectEqual(@as(?bool, true), set.isActive("sm"));
    try std.testing.expectEqual(@as(?bool, false), set.isActive("md"));
    try std.testing.expectEqual(@as(?bool, false), set.isActive("lg"));
    try std.testing.expectEqual(@as(?bool, null), set.isActive("ghost"));

    try std.testing.expectEqual(@as(usize, 0), set.eval(700).len);

    const second = set.eval(1100);
    try std.testing.expectEqual(@as(usize, 1), second.len);
    try std.testing.expectEqualStrings("md", second[0].name);
    try std.testing.expect(second[0].active);

    const third = set.eval(500);
    try std.testing.expectEqual(@as(usize, 2), third.len);
    try std.testing.expectEqualStrings("sm", third[0].name);
    try std.testing.expect(!third[0].active);
    try std.testing.expectEqualStrings("md", third[1].name);
    try std.testing.expect(!third[1].active);
}

test "NEGATIVE cases: wrong-boundary assumptions and over-capacity are observed" {
    var bp = Breakpoint.init(640);
    _ = bp.eval(640);
    try std.testing.expect(bp.isActive());
    var low = Breakpoint.init(640);
    try std.testing.expect(!low.eval(0));
    try std.testing.expect(!low.eval(std.math.nan(f64)));
    try std.testing.expect(!low.isActive());

    var set = BreakpointSet(1){};
    try set.add("only", 640);
    try std.testing.expectError(error.BreakpointSetFull, set.add("extra", 1024));
    try std.testing.expectEqual(@as(usize, 1), set.len());
    try std.testing.expectEqual(@as(?bool, null), set.isActive("extra"));
}

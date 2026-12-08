const std = @import("std");

const ir = @import("ir.zig");
const Mutation = ir.Mutation;
const MutationAdapter = ir.MutationAdapter;

pub const RecordingAdapter = struct {
    allocator: std.mem.Allocator,
    recorded: std.array_list.Managed(Mutation),
    next_obj: usize = 1,

    pub fn init(allocator: std.mem.Allocator) RecordingAdapter {
        return .{
            .allocator = allocator,
            .recorded = std.array_list.Managed(Mutation).init(allocator),
        };
    }

    pub fn deinit(self: *RecordingAdapter) void {
        self.recorded.deinit();
    }

    pub fn reset(self: *RecordingAdapter) void {
        self.recorded.clearRetainingCapacity();
    }

    pub fn asAdapter(self: *RecordingAdapter) MutationAdapter {
        return MutationAdapter.init(self, &adapter_vtbl);
    }

    const adapter_vtbl: MutationAdapter.Vtbl = .{ .apply = applyThunk };

    fn applyThunk(ptr: *anyopaque, mutations: []const Mutation) !void {
        const self: *RecordingAdapter = @ptrCast(@alignCast(ptr));
        return self.apply(mutations);
    }

    pub fn apply(self: *RecordingAdapter, mutations: []const Mutation) !void {
        for (mutations) |m| {
            switch (m) {
                .create => |c| {
                    if (c.ref) |r| {
                        r.obj = @ptrFromInt(self.next_obj);
                        self.next_obj += 1;
                    }
                },
                .destroy => |d| {
                    if (d.ref) |r| r.obj = null;
                },
                else => {},
            }
            try self.recorded.append(m);
        }
    }

    pub fn countKind(self: *const RecordingAdapter, comptime tag: std.meta.Tag(Mutation)) usize {
        var n: usize = 0;
        for (self.recorded.items) |m| {
            if (@as(std.meta.Tag(Mutation), m) == tag) n += 1;
        }
        return n;
    }
};

test "RecordingAdapter records every mutation" {
    const gpa = std.testing.allocator;
    var a = RecordingAdapter.init(gpa);
    defer a.deinit();

    const ms = [_]Mutation{
        .{ .create = .{ .id = 1, .kind = .text_block } },
        .{ .set_prop = .{ .id = 1, .prop = .text, .value = .{ .text = "hi" } } },
        .{ .destroy = .{ .id = 1 } },
    };
    try a.asAdapter().apply(&ms);
    try std.testing.expectEqual(@as(usize, 3), a.recorded.items.len);
    try std.testing.expectEqual(@as(usize, 1), a.countKind(.create));
    try std.testing.expectEqual(@as(usize, 1), a.countKind(.destroy));
}

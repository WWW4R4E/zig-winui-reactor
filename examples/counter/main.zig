const std = @import("std");

const zw = @import("zig_winui_reactor");
const View = zw.ui.view.View;
const ViewCtx = zw.ui.component.ViewCtx;

const Counter = struct {
    pub const State = struct {
        count: u32 = 0,
    };
    pub const Input = void;
    pub const Msg = enum { increment, reset };

    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }

    pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
        switch (msg) {
            .increment => s.count += 1,
            .reset => s.count = 0,
        }
    }

    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.vstack(12, &.{
            ctx.text(ctx.fmt("计数：{d}", .{s.count})).styled(.{ .font_size = 28 }),
            ctx.button("+1", .increment),
            ctx.button("重置", .reset),
        });
    }
};

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    zw.log.initFromArgs(args, init.environ_map);
    try zw.runtime.host.runComponent(Counter, .{ .title = "zig计数器", .tag = "counter" }, init.arena.allocator());
}

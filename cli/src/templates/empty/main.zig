const std = @import("std");

const zw = @import("zig_winui_reactor");
const View = zw.ui.view.View;
const ViewCtx = zw.ui.component.ViewCtx;

const App = struct {
    pub const State = struct {};
    pub const Input = void;
    pub const Msg = enum { noop };

    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }

    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}

    pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.vstack(12, &.{
            ctx.text("Hello, zigwinui-reactor!").styled(.{
                .font_size = 28,
                .h_align = .center,
                .v_align = .center,
            }),
        }).styled(.{ .h_align = .center, .v_align = .center });
    }
};

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    zw.log.initFromArgs(args, init.environ_map);
    try zw.runtime.host.runComponent(App, .{
        .title = "{{WindowTitle}}",
        .tag = "app",
        .backdrop = .mica,
    }, init.arena.allocator());
}

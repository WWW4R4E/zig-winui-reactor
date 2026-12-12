const std = @import("std");

const sk = @import("style_keys.zig");
const ds = @import("default_styles.zig");

pub fn main(init: std.process.Init) !void {
    const a = init.arena.allocator();
    const argv = try init.minimal.args.toSlice(a);
    if (argv.len < 4) {
        std.debug.print("usage: zigwinui-reactor-default-styles <xaml|auto> <out.xaml> <version>\n", .{});
        return error.BadArguments;
    }
    const io = init.io;
    const cwd = std.Io.Dir.cwd();

    const resolved = sk.resolvePath(a, io, argv[1], argv[3]) catch |e| {
        std.debug.print("default-styles: cannot resolve generic.xaml: {s}\n", .{@errorName(e)});
        return e;
    };
    const xaml = cwd.readFileAlloc(io, resolved.path, a, .limited(16 << 20)) catch |e| {
        std.debug.print("default-styles: cannot read '{s}': {s}\n", .{ resolved.path, @errorName(e) });
        return e;
    };
    const out = try ds.extract(a, xaml, &ds.RUNTIME_MISSING_DEFAULT_STYLE_KEYS);
    try cwd.writeFile(io, .{ .sub_path = argv[2], .data = out });
    std.debug.print("default-styles: wrote {s} ({d} bytes, version={s})\n", .{ argv[2], out.len, resolved.version });
}

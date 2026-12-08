const std = @import("std");

const runtime_txt = @embedFile("runtime.txt");
const required = [_][]const u8{
    "Microsoft.WindowsAppRuntime.dll",
    "Microsoft.ui.xaml.dll",
};

pub fn main(init: std.process.Init) !void {
    const a = init.arena.allocator();
    const io = init.io;

    const argv = try init.minimal.args.toSlice(a);
    if (argv.len < 4) {
        std.debug.print("usage: zigwinui-reactor-stage <framework-dir> <dest-dir> <version>\n", .{});
        return error.InvalidArguments;
    }
    const framework_dir = argv[1];
    const dest_dir = argv[2];
    const version = argv[3];

    const cwd = std.Io.Dir.cwd();
    const src_abs = try std.fs.path.resolveAlloc(a, &.{framework_dir});
    const dst_abs = try std.fs.path.resolveAlloc(a, &.{dest_dir});

    var src = std.Io.Dir.openDirAbsolute(io, src_abs, .{ .iterate = true }) catch |e| {
        std.debug.print("stage: cannot open framework dir '{s}': {s}\n", .{ src_abs, @errorName(e) });
        return e;
    };
    var dst = cwd.createDirPathOpen(io, dst_abs, .{}) catch |e| {
        std.debug.print("stage: cannot create dest dir '{s}': {s}\n", .{ dst_abs, @errorName(e) });
        return e;
    };

    const NameMap = std.StringHashMapUnmanaged([]const u8);
    var names: NameMap = .empty;
    {
        var it = src.iterate();
        while (try it.next(io)) |e| {
            const owned = try a.dupe(u8, e.name);
            const key = try std.ascii.allocLowerString(a, owned);
            try names.put(a, key, owned);
        }
    }

    var files: usize = 0;
    var dirs: usize = 0;
    var lines = std.mem.splitScalar(u8, runtime_txt, '\n');
    while (lines.next()) |raw| {
        const name = std.mem.trim(u8, raw, " \t\r");
        if (name.len == 0 or name[0] == '#') continue;
        const key = try std.ascii.allocLowerString(a, name);
        const real = names.get(key) orelse {
            std.debug.print("stage: whitelist entry '{s}' not found in {s}\n", .{ name, src_abs });
            return error.MissingRuntimeFile;
        };
        const st = src.statFile(io, real, .{}) catch |e| {
            std.debug.print("stage: cannot stat whitelist entry '{s}': {s}\n", .{ real, @errorName(e) });
            return e;
        };
        switch (st.kind) {
            .directory => {
                try copyTree(io, a, src, real, dst, real);
                dirs += 1;
            },
            .file => {
                try src.copyFile(real, dst, real, io, .{});
                files += 1;
            },
            else => {
                std.debug.print("stage: unexpected kind for '{s}': {s}\n", .{ real, @tagName(st.kind) });
                return error.UnexpectedRuntimeEntry;
            },
        }
    }

    for (required) |r| {
        const key = try std.ascii.allocLowerString(a, r);
        const real = names.get(key) orelse {
            std.debug.print("stage: required runtime file '{s}' missing\n", .{r});
            return error.MissingRuntimeFile;
        };
        const st = dst.statFile(io, real, .{}) catch {
            std.debug.print("stage: required runtime file '{s}' not staged\n", .{real});
            return error.MissingRuntimeFile;
        };
        if (st.kind != .file or st.size == 0) {
            std.debug.print("stage: required runtime file '{s}' invalid\n", .{real});
            return error.MissingRuntimeFile;
        }
    }

    try dst.writeFile(io, .{
        .sub_path = "zigwinui-reactor-runtime.txt",
        .data = std.fmt.allocPrint(a,
            \\Windows App SDK runtime staged by zigwinui-reactor
            \\version: {s}
            \\framework: {s}
            \\files: {d}, language-dirs: {d}
            \\
        , .{ version, src_abs, files, dirs }) catch return error.OutOfMemory,
    });

    std.debug.print("stage: WinAppSDK {s}: {d} files + {d} language dirs -> {s}\n", .{
        version, files, dirs, dst_abs,
    });
}

fn copyTree(
    io: std.Io,
    a: std.mem.Allocator,
    src_root: std.Io.Dir,
    src_rel: []const u8,
    dst_root: std.Io.Dir,
    dst_rel: []const u8,
) !void {
    var sub = try src_root.openDir(io, src_rel, .{ .iterate = true });
    const out = try dst_root.createDirPathOpen(io, dst_rel, .{});
    var it = sub.iterate();
    while (try it.next(io)) |e| {
        const owned = try a.dupe(u8, e.name);
        switch (e.kind) {
            .file => try sub.copyFile(owned, out, owned, io, .{}),
            .directory => try copyTree(io, a, sub, owned, out, owned),
            else => {},
        }
    }
}

test "whitelist has required sentinel files" {
    var has_war = false;
    var has_xaml = false;
    var lines = std.mem.splitScalar(u8, runtime_txt, '\n');
    while (lines.next()) |raw| {
        const name = std.mem.trim(u8, raw, " \t\r");
        if (std.ascii.eqlIgnoreCase(name, "Microsoft.WindowsAppRuntime.dll")) has_war = true;
        if (std.ascii.eqlIgnoreCase(name, "Microsoft.ui.xaml.dll")) has_xaml = true;
    }
    try std.testing.expect(has_war);
    try std.testing.expect(has_xaml);
}

const std = @import("std");

const devtools = @import("devtools/mod.zig");
const i18n_gen = @import("i18n.zig");
const model = @import("model.zig");
const scaffold = @import("scaffold.zig");
const updater = @import("updater.zig");
const vendor = @import("vendor.zig");
const version = @import("version.zig");

pub fn main(init: std.process.Init) !void {
    const a = init.arena.allocator();
    const io = init.io;
    const argv = try init.minimal.args.toSlice(a);

    var buf: [4096]u8 = undefined;
    var fw = std.Io.File.Writer.init(.stdout(), io, &buf);
    const out = &fw.interface;

    if (argv.len < 2) {
        try printHelp(out);
        try out.flush();
        return;
    }

    const cmd = argv[1];
    if (std.mem.eql(u8, cmd, "--help") or std.mem.eql(u8, cmd, "-h") or std.mem.eql(u8, cmd, "help")) {
        try printHelp(out);
    } else if (std.mem.eql(u8, cmd, "--version") or std.mem.eql(u8, cmd, "-V")) {
        try out.print("zw {s}\n", .{version.ZW_VERSION});
    } else if (std.mem.eql(u8, cmd, "versions")) {
        try cmdVersions(a, out, argv[2..]);
    } else if (std.mem.eql(u8, cmd, "new")) {
        try cmdNew(a, io, out, argv, init.environ_map);
    } else if (std.mem.eql(u8, cmd, "add")) {
        try cmdVendorAdd(a, io, out, argv);
    } else if (std.mem.eql(u8, cmd, "remove")) {
        try cmdVendorRemove(a, io, out, argv);
    } else if (std.mem.eql(u8, cmd, "vendor")) {
        try cmdVendorList(a, io, out, argv);
    } else if (std.mem.eql(u8, cmd, "devtools")) {
        try devtools.run(a, io, out, init.environ_map, argv[2..]);
    } else if (std.mem.eql(u8, cmd, "i18n")) {
        i18n_gen.run(a, io, out, argv[2..]) catch {
            try out.flush();
            std.process.exit(1);
        };
    } else if (std.mem.eql(u8, cmd, "update")) {
        const check_only = for (argv[2..]) |x| {
            if (std.mem.eql(u8, x, "--check")) break true;
        } else false;
        if (check_only) {
            try updater.check(a, io, out, init.environ_map);
        } else {
            _ = try updater.perform(a, io, out, init.environ_map);
        }
    } else {
        try out.print("zw: unknown command '{s}'\n\n", .{cmd});
        try printHelp(out);
        try out.flush();
        std.process.exit(1);
    }
    try out.flush();
}

fn printHelp(out: *std.Io.Writer) !void {
    try out.print(
        \\zw {s} — standalone zigwinui-reactor WinUI 3 project tool
        \\
        \\usage:
        \\  zw new <template> [options]   scaffold a project (default template: empty)
        \\  zw add <dir-or-nupkg> [--name N]  wire a local native WinRT component into this project
        \\  zw remove <name>           remove a previously added vendor component
        \\  zw vendor list             list vendored components in this project
        \\  zw versions [--json]          show embedded zigwinui-reactor version table
        \\  zw i18n [--strings DIR]       generate src/ui/generated_catalog.zig from Strings/**/Resources.resw
        \\  zw devtools <verb>            in-app agent devtools (spike: serve/list/call)
        \\  zw update [--check]           self-update from GitHub Releases
        \\  zw --version                  print zw's own version
        \\  zw --help                     show this help
        \\
        \\'zw add' NEVER downloads: pass a local directory or a local .nupkg/.zip.
        \\It reads the winmd, registers activatable classes in deploy/app.manifest,
        \\stages the native DLL in build.zig, and writes src/vendor_controls.zig.
        \\
        \\'zw new' options (dotnet-new style):
        \\  -n, --name <name>       project name (default: output dir name)
        \\  -o, --output <dir>      output directory (default: <name>)
        \\  --list-templates        list available templates
        \\  --force                 overwrite an existing output directory
        \\  --no-self-contained     omit deploy/ + manifest/stage wiring
        \\  --version-name <name>   select a zigwinui-reactor version from the table
        \\  --zigwinui-reactor-path <dir>   local path dependency (dev/testing)
        \\  --zigwinui-reactor-url <url>    explicit git URL (requires --hash --was)
        \\  --hash <hash>           zig package hash for the explicit URL
        \\  --commit <sha>          commit/ref note for the explicit URL
        \\  --was <version>         Windows App SDK version (e.g. 2.6.5.0)
        \\
    , .{version.ZW_VERSION});
}

fn cmdVersions(a: std.mem.Allocator, out: *std.Io.Writer, args: []const []const u8) !void {
    _ = args;
    const table = model.VersionTable.parseLeaky(a, model.versions_json) catch |e| {
        try out.print("zw: malformed version table: {s}\n", .{@errorName(e)});
        return;
    };
    defer a.free(table.entries);

    if (table.entries.len == 0) {
        try out.writeAll(
            "version table is EMPTY (placeholder).\n" ++
                "Edit cli/versions.json to add entries, then rebuild zw.\n" ++
                "Each entry: { name, url, hash, commit, was_version }.\n" ++
                "  hash = output of `zig fetch <url>`.\n" ++
                "Until then use `zw new ... --zigwinui-reactor-path <dir>` or\n" ++
                "`--zigwinui-reactor-url <url> --hash <h> --was <ver>`.\n",
        );
        return;
    }
    try out.print("{s}\n", .{table.repo});
    for (table.entries) |e| {
        try out.print("  {s}: {s} (WAS {s}, commit {s})\n", .{ e.name, e.url, e.was_version, e.commit });
    }
}

fn cmdNew(
    a: std.mem.Allocator,
    io: std.Io,
    out: *std.Io.Writer,
    argv: []const []const u8,
    environ: *const std.process.Environ.Map,
) !void {
    _ = environ;
    const o = scaffold.parseArgs(argv) catch {
        try out.writeAll("zw: invalid arguments to 'new'. Try `zw --help`.\n");
        try out.flush();
        std.process.exit(1);
    };

    const table = model.VersionTable.parseLeaky(a, model.versions_json) catch {
        try out.writeAll("zw: malformed embedded version table.\n");
        try out.flush();
        std.process.exit(1);
    };
    defer a.free(table.entries);

    scaffold.run(a, io, o, table, out) catch |e| {
        switch (e) {
            error.UnknownTemplate => try out.print("zw: unknown template '{s}'. Try --list-templates.\n", .{o.template}),
            error.OutputExists => try out.print("zw: output '{s}' exists (pass --force to overwrite).\n", .{o.output orelse o.name orelse o.template}),
            error.InvalidName => try out.writeAll("zw: invalid project name (use letters, digits, _, -).\n"),
            error.VersionNotFound => try out.print("zw: version '{s}' not in table. Try `zw versions`.\n", .{o.version_name orelse "?"}),
            error.MissingVersionInfo => try out.writeAll(
                "zw: no version selected. Version table is a placeholder, so pass one of:\n" ++
                    "  --zigwinui-reactor-path <dir>                       (dev/testing, local path dep)\n" ++
                    "  --zigwinui-reactor-url <url> --hash <h> --was <ver>  (git dep)\n" ++
                    "  --version-name <name>                        (once versions.json is filled)\n",
            ),
            else => try out.print("zw: new failed: {s}\n", .{@errorName(e)}),
        }
        try out.flush();
        std.process.exit(1);
    };
}

fn vendorErr(out: *std.Io.Writer, e: anyerror, what: []const u8) !void {
    const msg: []const u8 = switch (e) {
        error.NotFound => "input not found",
        error.BadName => "invalid vendor name (letters, digits, _, -)",
        error.AlreadyExists => "vendor already added (remove it first)",
        error.VendorNotFound => "vendor not added to this project (`zw vendor list`)",
        error.NoWinmdFound => "no .winmd found in input",
        error.NoDllFound => "no native .dll found in input",
        error.NoActivatableClasses => "no activatable classes in winmd (C# components are not supported)",
        error.UnsafePath => "unsafe path in archive",
        error.MissingMarker => "generated marker is malformed",
        else => @errorName(e),
    };
    try out.print("zw: {s} failed: {s}\n", .{ what, msg });
}

fn cmdVendorAdd(a: std.mem.Allocator, io: std.Io, out: *std.Io.Writer, argv: []const []const u8) !void {
    if (argv.len < 3) {
        try out.writeAll("usage: zw add <local-dir-or-nupkg> [--name N]\n");
        try out.flush();
        std.process.exit(1);
    }
    var name: ?[]const u8 = null;
    var i: usize = 3;
    while (i < argv.len) : (i += 1) {
        if (std.mem.eql(u8, argv[i], "--name") or std.mem.eql(u8, argv[i], "-n")) {
            if (i + 1 >= argv.len) {
                try out.writeAll("zw: --name needs a value\n");
                try out.flush();
                std.process.exit(1);
            }
            i += 1;
            name = argv[i];
        } else if (std.mem.startsWith(u8, argv[i], "--name=")) {
            name = argv[i][7..];
        } else {
            try out.print("zw: unknown option '{s}'\n", .{argv[i]});
            try out.flush();
            std.process.exit(1);
        }
    }
    vendor.add(a, io, out, .{ .input = argv[2], .name = name }) catch |e| {
        try vendorErr(out, e, "add");
        try out.flush();
        std.process.exit(1);
    };
}

fn cmdVendorRemove(a: std.mem.Allocator, io: std.Io, out: *std.Io.Writer, argv: []const []const u8) !void {
    if (argv.len < 3) {
        try out.writeAll("usage: zw remove <name>\n");
        try out.flush();
        std.process.exit(1);
    }
    vendor.remove(a, io, out, .{ .name = argv[2] }) catch |e| {
        try vendorErr(out, e, "remove");
        try out.flush();
        std.process.exit(1);
    };
}

fn cmdVendorList(a: std.mem.Allocator, io: std.Io, out: *std.Io.Writer, argv: []const []const u8) !void {
    _ = argv;
    vendor.list(a, io, out) catch |e| {
        try vendorErr(out, e, "vendor list");
        try out.flush();
        std.process.exit(1);
    };
}

test {
    _ = version;
    _ = model;
    _ = scaffold;
    _ = updater;
    _ = vendor;
    _ = i18n_gen;
    _ = devtools;
    _ = @import("devtools/mcp.zig");
    _ = @import("devtools/lockfile.zig");
    _ = @import("devtools/server.zig");
    _ = @import("template.zig");
    _ = @import("platform.zig");
}

test "zw version is a dotted string" {
    const s = version.ZW_VERSION;
    try std.testing.expect(s.len > 0);
    try std.testing.expect(std.mem.indexOfScalar(u8, s, '.') != null);
}

const std = @import("std");

const model = @import("model.zig");
const template = @import("template.zig");

const tmpl_empty_main = @embedFile("templates/empty/main.zig");
const tmpl_empty_readme = @embedFile("templates/empty/README.md");
const deploy_manifest = @embedFile("templates/deploy/app.manifest");
const deploy_runtime = @embedFile("templates/deploy/runtime.txt");
const deploy_stage = @embedFile("templates/deploy/stage.zig");

const known_templates = [_][]const u8{"empty"};

pub const NewOptions = struct {
    template: []const u8 = "empty",
    name: ?[]const u8 = null,
    output: ?[]const u8 = null,
    force: bool = false,
    self_contained: bool = true,

    version_name: ?[]const u8 = null,
    zigwinui_reactor_path: ?[]const u8 = null,
    zigwinui_reactor_url: ?[]const u8 = null,
    hash: ?[]const u8 = null,
    commit: ?[]const u8 = null,
    was_version: ?[]const u8 = null,

    list_templates: bool = false,
};

pub const ScaffoldError = error{
    InvalidArguments,
    UnknownTemplate,
    OutputExists,
    MissingVersionInfo,
    VersionNotFound,
    InvalidName,
};

pub fn parseArgs(argv: []const []const u8) !NewOptions {
    var o = NewOptions{};
    var i: usize = if (argv.len > 1 and std.mem.eql(u8, argv[1], "new")) 2 else 1;
    if (i < argv.len and !std.mem.startsWith(u8, argv[i], "-")) {
        o.template = argv[i];
        i += 1;
    }
    while (i < argv.len) : (i += 1) {
        const arg = argv[i];
        if (tryMatch(&o, arg)) continue;
        if (std.mem.eql(u8, arg, "-n") or std.mem.eql(u8, arg, "--name")) {
            o.name = try value(argv, &i, arg);
        } else if (std.mem.eql(u8, arg, "-o") or std.mem.eql(u8, arg, "--output")) {
            o.output = try value(argv, &i, arg);
        } else if (std.mem.eql(u8, arg, "--version-name")) {
            o.version_name = try value(argv, &i, arg);
        } else if (std.mem.eql(u8, arg, "--zigwinui-reactor-path")) {
            o.zig_winui_reactor_path = try value(argv, &i, arg);
        } else if (std.mem.eql(u8, arg, "--zigwinui-reactor-url")) {
            o.zig_winui_reactor_url = try value(argv, &i, arg);
        } else if (std.mem.eql(u8, arg, "--hash")) {
            o.hash = try value(argv, &i, arg);
        } else if (std.mem.eql(u8, arg, "--commit")) {
            o.commit = try value(argv, &i, arg);
        } else if (std.mem.eql(u8, arg, "--was")) {
            o.was_version = try value(argv, &i, arg);
        } else if (std.mem.eql(u8, arg, "--no-self-contained")) {
            o.self_contained = false;
        } else if (std.mem.eql(u8, arg, "--force")) {
            o.force = true;
        } else if (std.mem.eql(u8, arg, "--list-templates")) {
            o.list_templates = true;
        } else if (!std.mem.startsWith(u8, arg, "-") and std.mem.eql(u8, o.template, "empty")) {
            o.template = arg;
        } else {
            return error.InvalidArguments;
        }
    }
    return o;
}

fn value(argv: []const []const u8, i: *usize, flag: []const u8) ![]const u8 {
    if (i.* + 1 >= argv.len) return error.InvalidArguments;
    i.* += 1;
    _ = flag;
    return argv[i.*];
}

fn tryMatch(o: *NewOptions, arg: []const u8) bool {
    const pairs = [_]struct { flag: []const u8, dst: *?[]const u8 }{
        .{ .flag = "--name", .dst = &o.name },
        .{ .flag = "--output", .dst = &o.output },
        .{ .flag = "--version-name", .dst = &o.version_name },
        .{ .flag = "--zigwinui-reactor-path", .dst = &o.zig_winui_reactor_path },
        .{ .flag = "--zigwinui-reactor-url", .dst = &o.zig_winui_reactor_url },
        .{ .flag = "--hash", .dst = &o.hash },
        .{ .flag = "--commit", .dst = &o.commit },
        .{ .flag = "--was", .dst = &o.was_version },
    };
    inline for (pairs) |p| {
        if (std.mem.startsWith(u8, arg, p.flag) and arg.len > p.flag.len and arg[p.flag.len] == '=') {
            p.dst.* = arg[p.flag.len + 1 ..];
            return true;
        }
    }
    return false;
}

pub fn isKnownTemplate(name: []const u8) bool {
    for (known_templates) |t| {
        if (std.mem.eql(u8, t, name)) return true;
    }
    return false;
}

pub fn resolveDep(
    o: NewOptions,
    table: model.VersionTable,
) !struct { dep: model.DepConfig, was: []const u8, version_name: []const u8 } {
    if (o.version_name) |vn| {
        const e = table.find(vn) orelse return error.VersionNotFound;
        return .{
            .dep = .{ .git = .{
                .url = e.url,
                .hash = e.hash,
                .was_version = e.was_version,
                .version_name = e.name,
            } },
            .was = e.was_version,
            .version_name = e.name,
        };
    }
    if (o.zig_winui_reactor_path) |p| {
        const was = o.was_version orelse "2.6.5.0";
        return .{
            .dep = .{ .local_path = .{ .path = p } },
            .was = was,
            .version_name = "local",
        };
    }
    if (o.zig_winui_reactor_url) |url| {
        const h = o.hash orelse return error.MissingVersionInfo;
        const was = o.was_version orelse return error.MissingVersionInfo;
        _ = o.commit;
        return .{
            .dep = .{ .git = .{
                .url = url,
                .hash = h,
                .was_version = was,
                .version_name = "custom",
            } },
            .was = was,
            .version_name = "custom",
        };
    }
    return error.MissingVersionInfo;
}

fn validName(name: []const u8) bool {
    if (name.len == 0) return false;
    for (name) |c| {
        if (!(std.ascii.isAlphanumeric(c) or c == '_' or c == '-')) return false;
    }
    return true;
}

fn baseName(path: []const u8) []const u8 {
    return std.fs.path.basename(path);
}

fn normalizePath(a: std.mem.Allocator, path: []const u8) ![]const u8 {
    return std.mem.replaceOwned(u8, a, path, "\\", "/");
}

fn depFragments(
    a: std.mem.Allocator,
    dep: model.DepConfig,
    table: model.VersionTable,
    output_abs: []const u8,
    io: std.Io,
) !struct { zigwinui_reactor_zon: []const u8, win32_zon: []const u8, imports: []const u8 } {
    var zigwinui_reactor_zon: []const u8 = undefined;
    switch (dep) {
        .local_path => |lp| {
            const cwd_abs = try std.process.currentPathAlloc(io, a);
            const out_abs = try std.fs.path.resolveAlloc(a, &.{ cwd_abs, output_abs });
            const zw_abs = try std.fs.path.resolveAlloc(a, &.{ cwd_abs, lp.path });
            var rel = try std.fs.path.relativeAlloc(a, out_abs, null, out_abs, zw_abs);
            if (rel.len == 0) rel = try a.dupe(u8, ".");
            const norm = try normalizePath(a, rel);
            zigwinui_reactor_zon = try std.fmt.allocPrint(a, "        .zig_winui_reactor = .{{ .path = \"{s}\" }},", .{norm});
        },
        .git => |g| {
            zigwinui_reactor_zon = try std.fmt.allocPrint(a, "        .zig_winui_reactor = .{{ .url = \"{s}\", .hash = \"{s}\" }},", .{ g.url, g.hash });
        },
    }
    const win32_zon = try std.fmt.allocPrint(a, "        .win32 = .{{ .url = \"{s}\", .hash = \"{s}\" }},", .{ table.win32.url, table.win32.hash });

    const imports =
        \\            .{ .name = "zig_winui_reactor", .module = zw_mod },
        \\            .{ .name = "win32", .module = win32_mod },
    ;
    return .{ .zig_winui_reactor_zon = zigwinui_reactor_zon, .win32_zon = win32_zon, .imports = imports };
}

pub fn run(
    a: std.mem.Allocator,
    io: std.Io,
    o: NewOptions,
    table: model.VersionTable,
    stdout: *std.Io.Writer,
) !void {
    if (o.list_templates) {
        try stdout.writeAll("available templates:\n");
        for (known_templates) |t| try stdout.print("  - {s}\n", .{t});
        return;
    }
    if (!isKnownTemplate(o.template)) return error.UnknownTemplate;

    const name = o.name orelse baseName(o.output orelse o.template);
    if (!validName(name)) return error.InvalidName;
    const output = o.output orelse name;

    const resolved = try resolveDep(o, table);
    const frags = try depFragments(a, resolved.dep, table, output, io);

    const ctx = template.RenderCtx{
        .allocator = a,
        .project_name = name,
        .window_title = name,
        .was_version = resolved.was,
        .version_name = resolved.version_name,
        .zig_winui_reactor_dep_zon = frags.zig_winui_reactor_zon,
        .win32_dep_zon = frags.win32_zon,
        .module_imports = frags.imports,
        .self_contained = o.self_contained,
    };

    const cwd = std.Io.Dir.cwd();
    if (cwd.access(io, output, .{})) |_| {
        if (!o.force) return error.OutputExists;
        try cwd.deleteTree(io, output);
    } else |_| {}
    var out_dir = try cwd.createDirPathOpen(io, output, .{});
    defer out_dir.close(io);
    var src_dir = try out_dir.createDirPathOpen(io, "src", .{});
    defer src_dir.close(io);

    try src_dir.writeFile(io, .{ .sub_path = "main.zig", .data = try template.render(a, tmpl_empty_main, ctx) });
    try out_dir.writeFile(io, .{ .sub_path = "README.md", .data = try template.render(a, tmpl_empty_readme, ctx) });
    try out_dir.writeFile(io, .{ .sub_path = "build.zig", .data = try template.render(a, template.build_zig_fmt, ctx) });
    try out_dir.writeFile(io, .{ .sub_path = "build.zig.zon", .data = try template.render(a, template.zon_fmt, ctx) });
    try out_dir.writeFile(io, .{ .sub_path = ".gitignore", .data = template.gitignore });

    if (o.self_contained) {
        var dep_dir = try out_dir.createDirPathOpen(io, "deploy", .{});
        defer dep_dir.close(io);
        try dep_dir.writeFile(io, .{ .sub_path = "app.manifest", .data = deploy_manifest });
        try dep_dir.writeFile(io, .{ .sub_path = "runtime.txt", .data = deploy_runtime });
        try dep_dir.writeFile(io, .{ .sub_path = "stage.zig", .data = deploy_stage });
    }

    try stdout.print("created zigwinui-reactor project '{s}' in '{s}'\n", .{ name, output });
    try stdout.print("  template      : {s}\n", .{o.template});
    try stdout.print("  zigwinui-reactor      : {s}\n", .{switch (resolved.dep) {
        .local_path => |lp| try std.fmt.allocPrint(a, "path {s}", .{lp.path}),
        .git => |g| g.url,
    }});
    try stdout.print("  Windows App SDK: {s}\n", .{resolved.was});
    try stdout.print("  self-contained: {}\n", .{o.self_contained});
}

test "parse new args" {
    const argv = [_][]const u8{
        "zw",             "new",  "empty",               "-n", "Demo", "-o", "out",
        "--version-name", "main", "--no-self-contained",
    };
    const o = try parseArgs(&argv);
    try std.testing.expectEqualStrings("empty", o.template);
    try std.testing.expectEqualStrings("Demo", o.name.?);
    try std.testing.expectEqualStrings("main", o.version_name.?);
    try std.testing.expect(!o.self_contained);
}

test "parse --flag=value" {
    const argv = [_][]const u8{ "zw", "new", "--name=Demo", "--was=2.6.5.0" };
    const o = try parseArgs(&argv);
    try std.testing.expectEqualStrings("Demo", o.name.?);
    try std.testing.expectEqualStrings("2.6.5.0", o.was_version.?);
}

test "known templates" {
    try std.testing.expect(isKnownTemplate("empty"));
    try std.testing.expect(!isKnownTemplate("nope"));
}

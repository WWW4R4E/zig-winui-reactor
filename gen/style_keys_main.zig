const std = @import("std");

const cm = @import("controls_main.zig");
const sk = @import("style_keys.zig");

fn shortOfKey(key: []const u8) []const u8 {
    return key["Default".len .. key.len - "Style".len];
}

fn controlHasName(controls: []const cm.ControlDecl, name: []const u8) ?[]const u8 {
    for (controls) |c| {
        if (std.mem.eql(u8, c.zig_short, name) or std.mem.eql(u8, c.target_type, name)) return c.zig_short;
    }
    return null;
}

fn declaredKey(a: std.mem.Allocator, c: cm.ControlDecl) ?[]const u8 {
    if (c.default_style_key_override) |k| return k;
    if (!c.default_style) return null;
    return std.fmt.allocPrint(a, "Default{s}Style", .{c.zig_short}) catch null;
}

pub fn main(init: std.process.Init) !void {
    const a = init.arena.allocator();
    const argv = try init.minimal.args.toSlice(a);
    if (argv.len < 7) {
        std.debug.print("usage: zigwinui-reactor-style-keys-report <xaml|auto> <graph.json> <controls.txt> <out.md> <version> --facts=<path>\n", .{});
        return error.BadArguments;
    }
    const io = init.io;
    const cwd = std.Io.Dir.cwd();

    const resolved = sk.resolvePath(a, io, argv[1], argv[5]) catch |e| {
        std.debug.print("style-keys-report: cannot resolve generic.xaml: {s}\n", .{@errorName(e)});
        return e;
    };
    const xaml_bytes = cwd.readFileAlloc(io, resolved.path, a, .limited(16 << 20)) catch |e| {
        std.debug.print("style-keys-report: cannot read '{s}': {s}\n", .{ resolved.path, @errorName(e) });
        return e;
    };
    const facts = try sk.parse(a, xaml_bytes);
    const fact_set = try sk.keySet(a, facts);
    std.debug.print("style-keys-report: generic.xaml version={s} path={s} keys={d}\n", .{
        resolved.version, resolved.path, facts.len,
    });

    const graph = cwd.readFileAlloc(io, argv[2], a, .limited(64 << 20)) catch "";

    const manifest_bytes = try cwd.readFileAlloc(io, argv[3], a, .limited(1 << 20));
    var facts_path: ?[]const u8 = null;
    for (argv[6..]) |arg| {
        if (std.mem.startsWith(u8, arg, "--facts=")) facts_path = arg[8..];
    }
    var controls = if (facts_path) |fp| blk: {
        const fd = try cwd.readFileAlloc(io, fp, a, .limited(1 << 20));
        break :blk try cm.readManifestLayered(a, fd, manifest_bytes, null);
    } else try cm.readManifest(a, manifest_bytes);
    defer controls.deinit(a);
    std.debug.print("style-keys-report: manifest controls={d}\n", .{controls.items.len});

    var manifest_keys: std.StringHashMapUnmanaged([]const u8) = .empty;
    for (controls.items) |c| {
        if (declaredKey(a, c)) |k| try manifest_keys.put(a, k, c.zig_short);
    }

    var keep: std.ArrayListUnmanaged(struct { key: []const u8, control: []const u8, target: []const u8 }) = .empty;
    var pseudo: std.ArrayListUnmanaged(struct { key: []const u8, control: []const u8 }) = .empty;
    var mi = manifest_keys.iterator();
    while (mi.next()) |entry| {
        const key = entry.key_ptr.*;
        const control = entry.value_ptr.*;
        if (fact_set.contains(key)) {
            var target: []const u8 = "";
            for (facts) |f| if (std.mem.eql(u8, f.key, key)) {
                target = f.target_type;
                break;
            };
            try keep.append(a, .{ .key = key, .control = control, .target = target });
        } else {
            try pseudo.append(a, .{ .key = key, .control = control });
        }
    }
    std.mem.sort(@TypeOf(keep.items[0]), keep.items, {}, struct {
        fn less(_: void, x: @TypeOf(keep.items[0]), y: @TypeOf(keep.items[0])) bool {
            return std.mem.lessThan(u8, x.key, y.key);
        }
    }.less);
    std.mem.sort(@TypeOf(pseudo.items[0]), pseudo.items, {}, struct {
        fn less(_: void, x: @TypeOf(pseudo.items[0]), y: @TypeOf(pseudo.items[0])) bool {
            return std.mem.lessThan(u8, x.key, y.key);
        }
    }.less);

    const Candidate = struct {
        key: []const u8,
        target: []const u8,
        in_82: ?[]const u8,
        in_graph: bool,
    };
    var candidates: std.ArrayListUnmanaged(Candidate) = .empty;
    for (facts) |f| {
        if (manifest_keys.contains(f.key)) continue;
        const name = shortOfKey(f.key);
        const match = controlHasName(controls.items, name);
        const probe = std.fmt.allocPrint(a, "\"full\": \"Microsoft.UI.Xaml.Controls.{s}\"", .{f.target_type}) catch "";
        const in_graph = std.mem.indexOf(u8, graph, probe) != null;
        try candidates.append(a, .{ .key = f.key, .target = f.target_type, .in_82 = match, .in_graph = in_graph });
    }
    std.mem.sort(Candidate, candidates.items, {}, struct {
        fn less(_: void, x: Candidate, y: Candidate) bool {
            return std.mem.lessThan(u8, x.key, y.key);
        }
    }.less);

    var out = std.Io.Writer.Allocating.init(a);
    const w = &out.writer;
    try w.print("# Default style key cross-check report (docs/23 phase 2)\n\n", .{});
    try w.print("- generic.xaml: version **{s}** (`{s}`)\n", .{ resolved.version, resolved.path });
    try w.print("- explicit `Default*Style` keys: **{d}**\n", .{facts.len});
    try w.print("- manifest controls: **{d}**, declared default-style keys: **{d}**\n", .{ controls.items.len, manifest_keys.count() });
    try w.print("- A keep = **{d}**, B pseudo = **{d}**, C candidates = **{d}**\n\n", .{ keep.items.len, pseudo.items.len, candidates.items.len });
    try w.writeAll("> Generated file (gitignored). Expected by docs/23 §0.4: A=25, B=13, C=41.\n\n");

    try w.writeAll("## A. manifest ∩ xaml — keep (emit key)\n\n");
    try w.writeAll("| key | control | xaml TargetType |\n|---|---|---|\n");
    for (keep.items) |r| try w.print("| `{s}` | {s} | {s} |\n", .{ r.key, r.control, r.target });

    try w.writeAll("\n## B. manifest \\ xaml — pseudo keys (delete / comment out)\n\n");
    try w.writeAll("| key | control |\n|---|---|\n");
    for (pseudo.items) |r| try w.print("| `{s}` | {s} |\n", .{ r.key, r.control });

    try w.writeAll("\n## C. xaml \\ manifest — candidates (NOT wired for now, docs/23 §2 table 3)\n\n");
    try w.writeAll("| key | xaml TargetType | in 82 controls | in WinMD graph |\n|---|---|---|---|\n");
    for (candidates.items) |c| {
        try w.print("| `{s}` | {s} | {s} | {s} |\n", .{
            c.key,                           c.target,
            c.in_82 orelse "—",
            if (c.in_graph) "yes" else "no",
        });
    }

    try w.writeAll("\n## Alias / open-question notes\n\n");
    try w.writeAll("- `GridViewPanel`: `zig_short=GridViewPanel`, `target_type=GridView`; no default_style line, so its key stays null (docs/16 §1).\n");
    try w.writeAll("- `DefaultScrollViewerStyle`: present in generic.xaml and verified usable at runtime on the pinned WinAppSDK (2026-11-24 device probe). ScrollViewer is hand-written (not one of the 82 generated controls); its key is emitted by `adapter.zig::defaultStyleKey`.\n");

    try cwd.writeFile(io, .{ .sub_path = argv[4], .data = out.written() });
    std.debug.print("style-keys-report: wrote {s}\n", .{argv[4]});
}

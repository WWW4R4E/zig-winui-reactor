const std = @import("std");

const vm = @import("vendor_model.zig");
const vw = @import("vendor_winmd.zig");

pub const VendorError = error{
    NotFound,
    InvalidInput,
    BadName,
    AlreadyExists,
    NoVendorFile,
    VendorNotFound,
    NoDllFound,
    NoWinmdFound,
    NoActivatableClasses,
    InvalidZip,
    UnsafePath,
    MissingMarker,
    ParseFailed,
};

pub const AddOptions = struct {
    input: []const u8,
    name: ?[]const u8 = null,
};

pub const RemoveOptions = struct {
    name: []const u8,
};

const project_root = ".";
const vendor_dir = "deploy/vendor";
const vendor_json_path = "deploy/vendor.json";
const build_zig_path = "build.zig";
const manifest_path = "deploy/app.manifest";
const controls_path = "src/vendor_controls.zig";

const build_begin = "    // >>> zw-vendor-generated";
const build_end = "    // <<< zw-vendor-generated";
const manifest_begin = "    <!-- >>> zw-vendor-generated -->";
const manifest_end = "    <!-- <<< zw-vendor-generated -->";

const DeployFile = struct {
    from: []const u8,
    to: []const u8,
};

const Vendor = struct {
    name: []const u8,
    source: []const u8,
    dll: []const u8,
    files: []DeployFile,
    classes: []const []const u8,
};

const Store = struct {
    vendors: std.ArrayListUnmanaged(Vendor) = .empty,
};

fn validName(name: []const u8) bool {
    if (name.len == 0) return false;
    for (name) |c| {
        if (!(std.ascii.isAlphanumeric(c) or c == '_' or c == '-')) return false;
    }
    return true;
}

fn hasExt(path: []const u8, ext: []const u8) bool {
    return std.ascii.eqlIgnoreCase(std.fs.path.extension(path), ext);
}

fn collectFiles(
    a: std.mem.Allocator,
    io: std.Io,
    dir: *std.Io.Dir,
    prefix: []const u8,
    out: *std.ArrayListUnmanaged([]const u8),
) !void {
    var it = dir.iterate();
    while (try it.next(io)) |entry| {
        if (entry.kind == .directory) {
            const sub_rel = if (prefix.len == 0)
                try a.dupe(u8, entry.name)
            else
                try std.fmt.allocPrint(a, "{s}/{s}", .{ prefix, entry.name });
            var sub = try dir.openDir(io, sub_rel, .{ .iterate = true });
            defer sub.close(io);
            try collectFiles(a, io, &sub, sub_rel, out);
        } else if (entry.kind == .file) {
            const rel = if (prefix.len == 0)
                try a.dupe(u8, entry.name)
            else
                try std.fmt.allocPrint(a, "{s}/{s}", .{ prefix, entry.name });
            if (hasExt(rel, ".winmd") or hasExt(rel, ".dll") or
                hasExt(rel, ".pri") or hasExt(rel, ".xbf"))
            {
                try out.append(a, rel);
            }
        }
    }
}

fn extractClasses(a: std.mem.Allocator, data: []const u8) ![]const []const u8 {
    var reader = try vw.Reader.init(a, data);
    const model = try vm.Model.init(a, &reader);
    var classes: std.ArrayListUnmanaged([]const u8) = .empty;
    for (model.types, 0..) |t, i| {
        const attrs = model.attrs.get(i);
        const activated = if (attrs) |x| (x.activatable or x.composable) else false;
        if (!activated) continue;
        try classes.append(a, try a.dupe(u8, t.full));
    }
    if (classes.items.len == 0) return error.NoActivatableClasses;
    return classes.toOwnedSlice(a);
}

fn shortName(a: std.mem.Allocator, full: []const u8) ![]const u8 {
    if (std.mem.lastIndexOfScalar(u8, full, '.')) |dot| return full[dot + 1 ..];
    return a.dupe(u8, full);
}

fn jsonStringArray(a: std.mem.Allocator, items: []const []const u8) !std.json.Value {
    var arr = std.json.Array.init(a);
    for (items) |s| try arr.append(.{ .string = try a.dupe(u8, s) });
    return .{ .array = arr };
}

fn saveStore(a: std.mem.Allocator, io: std.Io, store: *const Store) !void {
    var root = try std.json.ObjectMap.init(a, &.{}, &.{});
    for (store.vendors.items) |v| {
        var obj = try std.json.ObjectMap.init(a, &.{}, &.{});
        try obj.put(a, "name", .{ .string = v.name });
        try obj.put(a, "source", .{ .string = v.source });
        try obj.put(a, "dll", .{ .string = v.dll });
        try obj.put(a, "classes", try jsonStringArray(a, v.classes));
        var files = std.json.Array.init(a);
        for (v.files) |f| {
            var fo = try std.json.ObjectMap.init(a, &.{}, &.{});
            try fo.put(a, "from", .{ .string = f.from });
            try fo.put(a, "to", .{ .string = f.to });
            try files.append(.{ .object = fo });
        }
        try obj.put(a, "files", .{ .array = files });
        try root.put(a, v.name, .{ .object = obj });
    }
    var out = std.Io.Writer.Allocating.init(a);
    defer out.deinit();
    const root_value: std.json.Value = .{ .object = root };
    try std.json.Stringify.value(root_value, .{ .whitespace = .indent_2 }, &out.writer);
    const cwd = std.Io.Dir.cwd();
    try cwd.writeFile(io, .{ .sub_path = vendor_json_path, .data = out.written() });
}

fn loadStore(a: std.mem.Allocator, io: std.Io) !Store {
    var store = Store{};
    const cwd = std.Io.Dir.cwd();
    const data = cwd.readFileAlloc(io, vendor_json_path, a, std.Io.Limit.limited(16 * 1024 * 1024)) catch |e| switch (e) {
        error.FileNotFound => return store,
        else => return e,
    };
    defer a.free(data);
    const parsed = try std.json.parseFromSliceLeaky(std.json.Value, a, data, .{});
    if (parsed != .object) return error.ParseFailed;
    var it = parsed.object.iterator();
    while (it.next()) |entry| {
        if (entry.value_ptr.* != .object) continue;
        const obj = entry.value_ptr.object;
        const getStr = struct {
            fn f(o: std.json.ObjectMap, key: []const u8) ?[]const u8 {
                const v = o.get(key) orelse return null;
                return if (v == .string) v.string else null;
            }
        }.f;
        var classes: std.ArrayListUnmanaged([]const u8) = .empty;
        if (obj.get("classes")) |cv| {
            if (cv == .array) for (cv.array.items) |item| {
                if (item == .string) try classes.append(a, item.string);
            };
        }
        var files: std.ArrayListUnmanaged(DeployFile) = .empty;
        if (obj.get("files")) |fv| {
            if (fv == .array) for (fv.array.items) |item| {
                if (item != .object) continue;
                const fo = item.object;
                try files.append(a, .{
                    .from = getStr(fo, "from") orelse continue,
                    .to = getStr(fo, "to") orelse continue,
                });
            };
        }
        try store.vendors.append(a, .{
            .name = getStr(obj, "name") orelse entry.key_ptr.*,
            .source = getStr(obj, "source") orelse "",
            .dll = getStr(obj, "dll") orelse "",
            .classes = try classes.toOwnedSlice(a),
            .files = try files.toOwnedSlice(a),
        });
    }
    return store;
}

fn patchBetween(
    a: std.mem.Allocator,
    data: []const u8,
    begin: []const u8,
    end: []const u8,
    anchor: []const u8,
    body: []const u8,
) ![]const u8 {
    var out: std.ArrayListUnmanaged(u8) = .empty;
    if (std.mem.indexOf(u8, data, begin)) |b| {
        const rest = data[b + begin.len ..];
        const e = std.mem.indexOf(u8, rest, end) orelse return error.MissingMarker;
        try out.appendSlice(a, data[0 .. b + begin.len]);
        try out.append(a, '\n');
        try out.appendSlice(a, body);
        try out.appendSlice(a, data[b + begin.len + e ..]);
        return out.toOwnedSlice(a);
    }
    const pos = if (std.mem.indexOf(u8, data, anchor)) |p| p + anchor.len else data.len;
    try out.appendSlice(a, data[0..pos]);
    try out.append(a, '\n');
    try out.appendSlice(a, begin);
    try out.append(a, '\n');
    try out.appendSlice(a, body);
    try out.appendSlice(a, end);
    try out.append(a, '\n');
    try out.appendSlice(a, data[pos..]);
    return out.toOwnedSlice(a);
}

fn removeBetween(
    a: std.mem.Allocator,
    data: []const u8,
    begin: []const u8,
    end: []const u8,
) ![]const u8 {
    const b = std.mem.indexOf(u8, data, begin) orelse return a.dupe(u8, data);
    const rest = data[b..];
    const e = std.mem.indexOf(u8, rest, end) orelse return error.MissingMarker;
    var after = e + end.len;
    if (after < rest.len and rest[after] == '\r') after += 1;
    if (after < rest.len and rest[after] == '\n') after += 1;
    var out: std.ArrayListUnmanaged(u8) = .empty;
    try out.appendSlice(a, data[0..b]);
    try out.appendSlice(a, rest[after..]);
    return out.toOwnedSlice(a);
}

fn regenBuildZig(a: std.mem.Allocator, io: std.Io, store: *const Store) !void {
    const cwd = std.Io.Dir.cwd();
    const data = try cwd.readFileAlloc(io, build_zig_path, a, std.Io.Limit.limited(8 * 1024 * 1024));
    defer a.free(data);
    var body: std.ArrayListUnmanaged(u8) = .empty;
    for (store.vendors.items) |v| {
        for (v.files) |f| {
            if (!hasExt(f.to, ".dll")) continue;
            const line = try std.fmt.allocPrint(a, "    b.installBinFile(\"deploy/vendor/{s}/{s}\", \"{s}\");\n", .{ v.name, f.from, f.to });
            try body.appendSlice(a, line);
        }
    }
    const patched = try patchBetween(a, data, build_begin, build_end, "    b.installArtifact(exe);", body.items);
    defer a.free(patched);
    try cwd.writeFile(io, .{ .sub_path = build_zig_path, .data = patched });
}

fn regenManifest(a: std.mem.Allocator, io: std.Io, store: *const Store) !void {
    const cwd = std.Io.Dir.cwd();
    const data = try cwd.readFileAlloc(io, manifest_path, a, std.Io.Limit.limited(16 * 1024 * 1024));
    defer a.free(data);
    var body: std.ArrayListUnmanaged(u8) = .empty;
    for (store.vendors.items) |v| {
        if (v.classes.len == 0) continue;
        try body.appendSlice(a, try std.fmt.allocPrint(a, "    <asmv3:file name=\"{s}\">\n", .{v.dll}));
        for (v.classes) |cls| {
            try body.appendSlice(a, try std.fmt.allocPrint(
                a,
                "        <winrtv1:activatableClass name=\"{s}\" threadingModel=\"both\"></winrtv1:activatableClass>\n",
                .{cls},
            ));
        }
        try body.appendSlice(a, "    </asmv3:file>\n");
    }
    const patched = try patchBetween(a, data, manifest_begin, manifest_end, "</assembly>", body.items);
    defer a.free(patched);
    try cwd.writeFile(io, .{ .sub_path = manifest_path, .data = patched });
}

fn regenControls(a: std.mem.Allocator, io: std.Io, store: *const Store) !void {
    const cwd = std.Io.Dir.cwd();
    var out: std.ArrayListUnmanaged(u8) = .empty;
    try out.appendSlice(a,
        \\// Generated by `zw add` — do not edit.
        \\// Runtime class name constants for vendored WinRT components.
        \\// Use with zw.ui.factories.foreignClass(vendor_controls.<Class>).
        \\
    );
    for (store.vendors.items) |v| {
        try out.appendSlice(a, try std.fmt.allocPrint(a, "// vendor: {s}\n", .{v.name}));
        for (v.classes) |cls| {
            const sn = try shortName(a, cls);
            try out.appendSlice(a, try std.fmt.allocPrint(a, "pub const {s} = \"{s}\";\n", .{ sn, cls }));
        }
    }
    try cwd.writeFile(io, .{ .sub_path = controls_path, .data = out.items });
}

fn regenAll(a: std.mem.Allocator, io: std.Io, store: *const Store) !void {
    try regenBuildZig(a, io, store);
    try regenManifest(a, io, store);
    try regenControls(a, io, store);
}

const Discovered = struct {
    files: []DeployFile,
    dll: []const u8,
    winmd_data: []const u8,
};

fn discoverDir(a: std.mem.Allocator, io: std.Io, path: []const u8) !Discovered {
    var dir = std.Io.Dir.cwd().openDir(io, path, .{ .iterate = true }) catch |e| switch (e) {
        error.FileNotFound => return error.NotFound,
        else => return e,
    };
    defer dir.close(io);
    var rels: std.ArrayListUnmanaged([]const u8) = .empty;
    try collectFiles(a, io, &dir, "", &rels);
    return buildDiscovered(a, io, &dir, rels.items);
}

fn buildDiscovered(
    a: std.mem.Allocator,
    io: std.Io,
    dir: *std.Io.Dir,
    rels: []const []const u8,
) !Discovered {
    var files: std.ArrayListUnmanaged(DeployFile) = .empty;
    var winmd_rel: ?[]const u8 = null;
    var winmd_score: i32 = -1;
    var dll_rel: ?[]const u8 = null;
    var dll_score: i32 = -1;
    for (rels) |rel| {
        if (hasExt(rel, ".winmd")) {
            const score: i32 = if (std.mem.indexOf(u8, rel, "uap10.0") != null) 3 else if (std.mem.indexOf(u8, rel, "windows10") != null) 2 else 0;
            if (score > winmd_score) {
                winmd_score = score;
                winmd_rel = rel;
            }
            try files.append(a, .{ .from = rel, .to = rel });
        } else if (hasExt(rel, ".dll")) {
            const score: i32 = if (std.mem.indexOf(u8, rel, "win-x64") != null) 4 else if (std.mem.indexOf(u8, rel, "native") != null) 2 else 0;
            if (score > dll_score) {
                dll_score = score;
                dll_rel = rel;
            }
        } else {
            try files.append(a, .{ .from = rel, .to = rel });
        }
    }
    if (winmd_rel == null) return error.NoWinmdFound;
    if (dll_rel == null) return error.NoDllFound;
    const dll_base = std.fs.path.basename(dll_rel.?);
    try files.append(a, .{ .from = dll_rel.?, .to = try a.dupe(u8, dll_base) });
    const winmd_data = try dir.readFileAlloc(io, winmd_rel.?, a, std.Io.Limit.limited(32 * 1024 * 1024));
    return .{ .files = try files.toOwnedSlice(a), .dll = try a.dupe(u8, dll_base), .winmd_data = winmd_data };
}

fn discoverNupkg(a: std.mem.Allocator, io: std.Io, path: []const u8, name: []const u8) !Discovered {
    var file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);
    var rbuf: [8192]u8 = undefined;
    var reader = file.reader(io, &rbuf);
    var iter = try std.zip.Iterator.init(&reader);

    const dest_root = try std.fmt.allocPrint(a, "{s}/{s}", .{ vendor_dir, name });
    var dest = try std.Io.Dir.cwd().createDirPathOpen(io, dest_root, .{});
    defer dest.close(io);

    var fname_buf: [std.fs.max_path_bytes]u8 = undefined;
    var rels: std.ArrayListUnmanaged([]const u8) = .empty;
    while (try iter.next()) |entry| {
        const fname = try entry.getFilename(&reader, &fname_buf, .{ .allow_backslashes = true });
        if (fname.len >= 2 and fname[1] == ':') return error.UnsafePath;
        if (fname.len == 0 or fname[fname.len - 1] == '/') continue;
        const wanted = hasExt(fname, ".winmd") or hasExt(fname, ".dll") or
            hasExt(fname, ".pri") or hasExt(fname, ".xbf");
        if (!wanted) continue;
        const rel = try a.dupe(u8, fname);
        try entry.extract(&reader, .{}, &fname_buf, dest);
        try rels.append(a, rel);
    }
    return buildDiscovered(a, io, &dest, rels.items);
}

fn copyFilesIntoVendor(a: std.mem.Allocator, io: std.Io, name: []const u8, src_dir: std.Io.Dir, files: []const DeployFile) !void {
    const dest_root = try std.fmt.allocPrint(a, "{s}/{s}", .{ vendor_dir, name });
    var dest = try std.Io.Dir.cwd().createDirPathOpen(io, dest_root, .{});
    defer dest.close(io);
    for (files) |f| {
        if (std.fs.path.dirname(f.from)) |d| {
            _ = try dest.createDirPathOpen(io, d, .{});
        }
        try src_dir.copyFile(f.from, dest, f.from, io, .{});
    }
}

pub fn add(a: std.mem.Allocator, io: std.Io, out: *std.Io.Writer, opts: AddOptions) !void {
    var is_dir = false;
    {
        var d = std.Io.Dir.cwd().openDir(io, opts.input, .{}) catch null;
        if (d) |*dir| {
            dir.close(io);
            is_dir = true;
        }
    }
    const base = std.fs.path.basename(opts.input);
    const name = opts.name orelse blk: {
        var n = base;
        if (!is_dir and (hasExt(base, ".nupkg") or hasExt(base, ".zip"))) {
            n = base[0 .. base.len - std.fs.path.extension(base).len];
        }
        break :blk try a.dupe(u8, n);
    };
    if (!validName(name)) return error.BadName;

    var store = try loadStore(a, io);
    for (store.vendors.items) |v| {
        if (std.mem.eql(u8, v.name, name)) return error.AlreadyExists;
    }

    var discovered: Discovered = undefined;
    var src_dir: ?std.Io.Dir = null;
    defer if (src_dir) |*d| d.close(io);
    if (is_dir) {
        src_dir = try std.Io.Dir.cwd().openDir(io, opts.input, .{ .iterate = true });
        var collected: std.ArrayListUnmanaged([]const u8) = .empty;
        try collectFiles(a, io, &src_dir.?, "", &collected);
        discovered = try buildDiscovered(a, io, &src_dir.?, collected.items);
        try copyFilesIntoVendor(a, io, name, src_dir.?, discovered.files);
    } else {
        discovered = try discoverNupkg(a, io, opts.input, name);
    }
    defer a.free(discovered.winmd_data);

    const classes = try extractClasses(a, discovered.winmd_data);
    try store.vendors.append(a, .{
        .name = try a.dupe(u8, name),
        .source = try a.dupe(u8, opts.input),
        .dll = try a.dupe(u8, discovered.dll),
        .files = discovered.files,
        .classes = classes,
    });

    try saveStore(a, io, &store);
    try regenAll(a, io, &store);

    try out.print("zw: added vendor '{s}' ({d} class(es), dll {s})\n", .{ name, classes.len, discovered.dll });
    try out.writeAll("zw: regenerated build.zig, deploy/app.manifest, src/vendor_controls.zig\n");
    if (classes.len == 0)
        try out.writeAll("zw: warning: no activatable classes found; manifest has no entries for this vendor\n");
}

pub fn remove(a: std.mem.Allocator, io: std.Io, out: *std.Io.Writer, opts: RemoveOptions) !void {
    var store = try loadStore(a, io);
    var found: ?usize = null;
    for (store.vendors.items, 0..) |v, i| {
        if (std.mem.eql(u8, v.name, opts.name)) {
            found = i;
            break;
        }
    }
    const idx = found orelse return error.VendorNotFound;
    _ = store.vendors.orderedRemove(idx);

    try saveStore(a, io, &store);
    try regenAll(a, io, &store);

    const dir_path = try std.fmt.allocPrint(a, "{s}/{s}", .{ vendor_dir, opts.name });
    std.Io.Dir.cwd().deleteTree(io, dir_path) catch {};
    try out.print("zw: removed vendor '{s}'\n", .{opts.name});
}

pub fn list(a: std.mem.Allocator, io: std.Io, out: *std.Io.Writer) !void {
    const store = try loadStore(a, io);
    if (store.vendors.items.len == 0) {
        try out.writeAll("no vendors added. Use `zw add <dir-or-nupkg>`.\n");
        return;
    }
    try out.writeAll("vendored WinRT components:\n");
    for (store.vendors.items) |v| {
        try out.print("  {s}: {s} ({d} classes, dll {s})\n", .{ v.name, v.source, v.classes.len, v.dll });
    }
}

test "patchBetween inserts marker pair after anchor" {
    const a = std.testing.allocator;
    const src = "fn build() void {\n    b.installArtifact(exe);\n}\n";
    const outp = try patchBetween(a, src, build_begin, build_end, "    b.installArtifact(exe);", "    BODY\n");
    defer a.free(outp);
    try std.testing.expect(std.mem.indexOf(u8, outp, build_begin) != null);
    try std.testing.expect(std.mem.indexOf(u8, outp, "    BODY\n") != null);
    try std.testing.expect(std.mem.indexOf(u8, outp, build_end) != null);
}

test "patchBetween replaces existing body idempotently" {
    const a = std.testing.allocator;
    const src = try std.fmt.allocPrint(a, "{s}\nOLD\n{s}\n", .{ build_begin, build_end });
    defer a.free(src);
    const outp = try patchBetween(a, src, build_begin, build_end, "anchor", "NEW\n");
    defer a.free(outp);
    try std.testing.expect(std.mem.indexOf(u8, outp, "OLD") == null);
    try std.testing.expect(std.mem.indexOf(u8, outp, "NEW") != null);
    try std.testing.expectEqual(@as(usize, 1), std.mem.count(u8, outp, build_begin));
}

test "removeBetween removes marker pair" {
    const a = std.testing.allocator;
    const src = try std.fmt.allocPrint(a, "A\n{s}\nOLD\n{s}\nB\n", .{ build_begin, build_end });
    defer a.free(src);
    const outp = try removeBetween(a, src, build_begin, build_end);
    defer a.free(outp);
    try std.testing.expect(std.mem.indexOf(u8, outp, "OLD") == null);
    try std.testing.expect(std.mem.indexOf(u8, outp, "A\nB\n") != null);
}

test "validName rejects bad names" {
    try std.testing.expect(validName("Win2D"));
    try std.testing.expect(validName("winui-essentials"));
    try std.testing.expect(!validName(""));
    try std.testing.expect(!validName("a/b"));
    try std.testing.expect(!validName("a.b"));
}

test "shortName extracts the type name" {
    const a = std.testing.allocator;
    try std.testing.expectEqualStrings("CanvasControl", try shortName(a, "Microsoft.Graphics.Canvas.UI.Xaml.CanvasControl"));
}

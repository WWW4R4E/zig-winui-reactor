const std = @import("std");

const SOURCES = [_][]const u8{
    "src/ui/component.zig",
    "src/ui/view.zig",
    "src/ui/generated_controls.zig",
    "src/ui/ir.zig",
};

pub fn main(init: std.process.Init) !void {
    const a = init.arena.allocator();
    const argv = try init.minimal.args.toSlice(a);
    if (argv.len < 2) return usage();
    const out_path = argv[1];

    const io = init.io;
    const cwd = std.Io.Dir.cwd();

    var docs: [SOURCES.len][]const u8 = undefined;
    for (SOURCES, 0..) |path, i| {
        docs[i] = try cwd.readFileAlloc(io, path, a, .limited(8 * 1024 * 1024));
    }

    var ctx_fns: std.ArrayListUnmanaged([]const u8) = .empty;
    try extractFactoryFns(a, splitLines(a, docs[0]), "pub fn ViewCtx(", &ctx_fns);
    var host_fns: std.ArrayListUnmanaged([]const u8) = .empty;
    try extractFactoryFns(a, splitLines(a, docs[0]), "pub fn ComponentHost(", &host_fns);

    var view_tags: std.ArrayListUnmanaged([]const u8) = .empty;
    try extractUnionTags(a, splitLines(a, docs[1]), "pub const View = union(enum) {", &view_tags);

    var descriptors: std.ArrayListUnmanaged([]const u8) = .empty;
    try extractDescriptors(a, splitLines(a, docs[2]), &descriptors);

    var props: std.ArrayListUnmanaged([]const u8) = .empty;
    try extractEnumMembers(a, splitLines(a, docs[3]), "PropertyId", &props);
    var rels: std.ArrayListUnmanaged([]const u8) = .empty;
    try extractEnumMembers(a, splitLines(a, docs[3]), "RelationId", &rels);
    var events: std.ArrayListUnmanaged([]const u8) = .empty;
    try extractEnumMembers(a, splitLines(a, docs[3]), "EventId", &events);

    sortStrings(ctx_fns.items);
    sortStrings(host_fns.items);
    sortStrings(view_tags.items);
    sortStrings(descriptors.items);
    sortStrings(props.items);
    sortStrings(rels.items);
    sortStrings(events.items);

    var file = try cwd.createFile(io, out_path, .{ .truncate = true });
    defer file.close(io);
    var buf: [8192]u8 = undefined;
    var fw = file.writer(io, &buf);
    const w = &fw.interface;

    try w.print(
        \\# zigwinui-reactor public API index -- GENERATED, DO NOT EDIT.
        \\# Regenerate after any src/ui/*.zig change: zig build gen-api
        \\# One symbol per line; sections sorted alphabetically. Grep it, don't read end-to-end.
        \\# Signature source of truth for app authors (see zigwinui-reactor-app-api skill).
        \\
    , .{});

    try writeSection(w, "ViewCtx methods (ctx.*)", ctx_fns.items);
    try writeSection(w, "ComponentHost methods", host_fns.items);
    try writeSection(w, "View tags", view_tags.items);
    try writeSection(w, "Generated descriptors", descriptors.items);
    try writeSection(w, "PropertyId", props.items);
    try writeSection(w, "RelationId", rels.items);
    try writeSection(w, "EventId", events.items);

    try w.flush();
    std.debug.print("gen-api: wrote {s} ({d} ctx methods, {d} view tags, {d} descriptors)\n", .{
        out_path, ctx_fns.items.len, view_tags.items.len, descriptors.items.len,
    });
}

fn writeSection(w: anytype, name: []const u8, items: []const []const u8) !void {
    try w.print("\n## {s}\n", .{name});
    for (items) |item| try w.print("{s}\n", .{item});
}

fn splitLines(a: std.mem.Allocator, data: []const u8) [][]const u8 {
    var list: std.ArrayListUnmanaged([]const u8) = .empty;
    var it = std.mem.splitScalar(u8, data, '\n');
    while (it.next()) |line| list.append(a, line) catch unreachable;
    return list.items;
}

fn codePart(line: []const u8) []const u8 {
    var in_str = false;
    var i: usize = 0;
    while (i < line.len) : (i += 1) {
        const c = line[i];
        if (c == '"' and (i == 0 or line[i - 1] != '\\')) in_str = !in_str;
        if (!in_str and c == '/' and i + 1 < line.len and line[i + 1] == '/') return line[0..i];
    }
    return line;
}

fn countChar(s: []const u8, ch: u8) isize {
    var n: isize = 0;
    for (s) |c| if (c == ch) {
        n += 1;
    };
    return n;
}

fn findLine(lines: []const []const u8, needle: []const u8) ?usize {
    for (lines, 0..) |line, i| {
        if (std.mem.indexOf(u8, line, needle) != null) return i;
    }
    return null;
}

fn appendCollapsed(a: std.mem.Allocator, buf: *std.ArrayListUnmanaged(u8), frag: []const u8) !void {
    const t = std.mem.trim(u8, frag, " \t\r");
    if (t.len == 0) return;
    var pending_space = buf.items.len != 0;
    for (t) |c| {
        if (c == ' ' or c == '\t' or c == '\r') {
            pending_space = true;
            continue;
        }
        if (pending_space) {
            if (buf.items.len == 0 or
                (buf.items[buf.items.len - 1] != '(' and
                    buf.items[buf.items.len - 1] != '['))
            {
                try buf.append(a, ' ');
            }
            pending_space = false;
        }
        try buf.append(a, c);
    }
}

fn firstIdentifier(s: []const u8) []const u8 {
    var i: usize = 0;
    while (i < s.len) : (i += 1) {
        const c = s[i];
        if (!((c >= 'a' and c <= 'z') or (c >= 'A' and c <= 'Z') or
            (c >= '0' and c <= '9') or c == '_')) break;
    }
    return s[0..i];
}

fn sortStrings(items: [][]const u8) void {
    var i: usize = 1;
    while (i < items.len) : (i += 1) {
        const key = items[i];
        var j = i;
        while (j > 0 and std.mem.order(u8, items[j - 1], key) == .gt) : (j -= 1) {
            items[j] = items[j - 1];
        }
        items[j] = key;
    }
}

fn extractFactoryFns(a: std.mem.Allocator, lines: [][]const u8, factory: []const u8, out: *std.ArrayListUnmanaged([]const u8)) !void {
    const fstart = findLine(lines, factory) orelse return;
    var i = fstart + 1;
    var depth: isize = 0;
    var entered = false;
    while (i < lines.len) : (i += 1) {
        const code = codePart(lines[i]);
        const trimmed = std.mem.trim(u8, code, " \t\r");
        if (!entered) {
            if (std.mem.indexOf(u8, trimmed, "struct {") != null) {
                depth = countChar(trimmed, '{') - countChar(trimmed, '}');
                entered = true;
            }
            continue;
        }
        if (depth == 1 and std.mem.startsWith(u8, trimmed, "pub fn ")) {
            var sig: std.ArrayListUnmanaged(u8) = .empty;
            var open: isize = 0;
            var j = i;
            while (j < lines.len) : (j += 1) {
                const frag = std.mem.trim(u8, codePart(lines[j]), " \t\r");
                if (frag.len == 0 or std.mem.startsWith(u8, frag, "//")) continue;
                try appendCollapsed(a, &sig, frag);
                open += countChar(frag, '(') - countChar(frag, ')');
                if (open <= 0) break;
            }
            const s = std.mem.trim(u8, sig.items, " ");
            try out.append(a, try a.dupe(u8, s));
            var k = i;
            while (k <= j) : (k += 1) {
                const c = codePart(lines[k]);
                depth += countChar(c, '{') - countChar(c, '}');
            }
            i = j;
            continue;
        }
        depth += countChar(code, '{') - countChar(code, '}');
        if (depth <= 0) break;
    }
}

fn extractUnionTags(a: std.mem.Allocator, lines: [][]const u8, header: []const u8, out: *std.ArrayListUnmanaged([]const u8)) !void {
    const start = findLine(lines, header) orelse return;
    var depth: isize = countChar(codePart(lines[start]), '{') - countChar(codePart(lines[start]), '}');
    var i = start + 1;
    while (i < lines.len) : (i += 1) {
        const code = codePart(lines[i]);
        const trimmed = std.mem.trim(u8, code, " \t\r");
        if (depth == 1 and trimmed.len != 0 and
            !std.mem.startsWith(u8, trimmed, "//") and
            !std.mem.startsWith(u8, trimmed, "pub ") and
            !std.mem.startsWith(u8, trimmed, "};"))
        {
            if (std.mem.indexOfScalar(u8, trimmed, ':')) |colon| {
                const name = firstIdentifier(std.mem.trim(u8, trimmed[0..colon], " \t"));
                if (name.len != 0) try out.append(a, try a.dupe(u8, name));
            }
        }
        depth += countChar(code, '{') - countChar(code, '}');
        if (depth <= 0) break;
    }
}

fn extractDescriptors(a: std.mem.Allocator, lines: [][]const u8, out: *std.ArrayListUnmanaged([]const u8)) !void {
    const start = findLine(lines, "pub fn descriptor(index:") orelse return;
    const stop = findLine(lines[start + 1 ..], "pub fn create(") orelse lines.len;
    const end = start + 1 + stop;
    const marker = ".name = \"";
    var i = start;
    while (i < end) : (i += 1) {
        const code = codePart(lines[i]);
        var off: usize = 0;
        while (std.mem.indexOfPos(u8, code, off, marker)) |p| {
            const beg = p + marker.len;
            if (std.mem.indexOfScalarPos(u8, code, beg, '"')) |q| {
                const name = code[beg..q];
                if (name.len != 0) try out.append(a, try a.dupe(u8, name));
                off = q + 1;
            } else break;
        }
    }
}

fn extractEnumMembers(a: std.mem.Allocator, lines: [][]const u8, enum_name: []const u8, out: *std.ArrayListUnmanaged([]const u8)) !void {
    var header_buf: [128]u8 = undefined;
    const header = std.fmt.bufPrint(&header_buf, "pub const {s} = enum", .{enum_name}) catch return;
    const start = findLine(lines, header) orelse return;
    var depth: isize = countChar(codePart(lines[start]), '{') - countChar(codePart(lines[start]), '}');
    var i = start + 1;
    while (i < lines.len) : (i += 1) {
        const code = codePart(lines[i]);
        const trimmed = std.mem.trim(u8, code, " \t\r");
        if (depth == 1 and trimmed.len != 0 and
            !std.mem.startsWith(u8, trimmed, "//") and
            !std.mem.startsWith(u8, trimmed, "pub ") and
            !std.mem.startsWith(u8, trimmed, "};"))
        {
            const name = firstIdentifier(trimmed);
            if (name.len != 0) try out.append(a, try a.dupe(u8, name));
        }
        depth += countChar(code, '{') - countChar(code, '}');
        if (depth <= 0) break;
    }
}

fn usage() error{InvalidArguments} {
    std.debug.print(
        \\usage: zigwinui-reactor-gen-api <out.txt>
        \\
        \\  out.txt   generated API index (docs/api-index.txt)
        \\
    , .{});
    return error.InvalidArguments;
}

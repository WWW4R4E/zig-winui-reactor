const std = @import("std");

const Entry = struct {
    k: []const u8,
    v: []const u8,
};

const Bundle = struct {
    lang: []const u8,
    entries: std.ArrayListUnmanaged(Entry) = .empty,
};

const Options = struct {
    strings_dir: []const u8 = "Strings",
    out_path: []const u8 = "src/ui/generated_catalog.zig",
    default_locale: []const u8 = "en-US",
    scan_dirs: std.ArrayListUnmanaged([]const u8) = .empty,
    scan_dirs_explicit: bool = false,
    allow_missing: bool = false,
    pseudo_locale: []const u8 = "qps-ploc",
};

pub fn main(init: std.process.Init) !void {
    const a = init.arena.allocator();
    const argv = try init.minimal.args.toSlice(a);
    var buf: [8192]u8 = undefined;
    var fw = std.Io.File.Writer.init(.stdout(), init.io, &buf);
    const out = &fw.interface;
    run(a, init.io, out, argv[1..]) catch {
        try out.flush();
        std.process.exit(1);
    };
    try out.flush();
}

pub fn run(
    a: std.mem.Allocator,
    io: std.Io,
    out: *std.Io.Writer,
    args: []const []const u8,
) !void {
    var opts = Options{};
    var i: usize = 0;
    while (i < args.len) : (i += 1) {
        const arg = args[i];
        if (eq(arg, "--help") or eq(arg, "-h")) {
            try printHelp(out);
            return;
        } else if (eq(arg, "--allow-missing")) {
            opts.allow_missing = true;
        } else if (eq(arg, "--no-pseudo")) {
            opts.pseudo_locale = "";
        } else if (eq(arg, "--strings") or eq(arg, "--out") or
            eq(arg, "--default-locale") or eq(arg, "--scan-dir") or eq(arg, "--pseudo-locale"))
        {
            if (i + 1 >= args.len) return fail("--{s} needs a value", .{arg[2..]});
            i += 1;
            try setOption(a, &opts, arg, args[i]);
        } else if (std.mem.startsWith(u8, arg, "--strings=")) {
            opts.strings_dir = arg[10..];
        } else if (std.mem.startsWith(u8, arg, "--out=")) {
            opts.out_path = arg[6..];
        } else if (std.mem.startsWith(u8, arg, "--default-locale=")) {
            opts.default_locale = arg[17..];
        } else if (std.mem.startsWith(u8, arg, "--scan-dir=")) {
            if (!opts.scan_dirs_explicit) {
                opts.scan_dirs = .empty;
                opts.scan_dirs_explicit = true;
            }
            try opts.scan_dirs.append(a, arg[11..]);
        } else if (std.mem.startsWith(u8, arg, "--pseudo-locale=")) {
            opts.pseudo_locale = arg[16..];
        } else {
            return fail("unknown option '{s}' (try `zw i18n --help`)", .{arg});
        }
    }
    if (!opts.scan_dirs_explicit) {
        try opts.scan_dirs.append(a, "src");
        try opts.scan_dirs.append(a, "examples");
    }

    const cwd = std.Io.Dir.cwd();

    var dir = cwd.openDir(io, opts.strings_dir, .{ .iterate = true }) catch |e| {
        std.debug.print("zw i18n: cannot open resw root '{s}' ({s})\n", .{ opts.strings_dir, @errorName(e) });
        return error.I18nStringsRootMissing;
    };
    defer dir.close(io);

    var bundles: std.ArrayListUnmanaged(Bundle) = .empty;
    var it = dir.iterate();
    while (try it.next(io)) |entry| {
        if (entry.kind != .directory or entry.name.len == 0 or entry.name[0] == '.') continue;
        const path = try std.fmt.allocPrint(a, "{s}/{s}/Resources.resw", .{ opts.strings_dir, entry.name });
        const data = cwd.readFileAlloc(io, path, a, .limited(8 << 20)) catch |e| {
            if (e == error.FileNotFound) {
                std.debug.print("zw i18n: WARN locale dir '{s}' has no Resources.resw — skipped\n", .{entry.name});
                continue;
            }
            std.debug.print("zw i18n: cannot read {s} ({s})\n", .{ path, @errorName(e) });
            return error.I18nReswReadFailed;
        };
        try bundles.append(a, try parseResw(a, try a.dupe(u8, entry.name), data, path));
    }
    if (bundles.items.len == 0) {
        return fail("no Strings/<locale>/Resources.resw found under '{s}'", .{opts.strings_dir});
    }
    std.mem.sort(Bundle, bundles.items, {}, lessBundle);

    var default_bundle: ?*const Bundle = null;
    for (bundles.items) |*b| {
        if (eq(b.lang, opts.default_locale)) default_bundle = b;
    }
    if (default_bundle == null) {
        return fail("default locale '{s}' has no Resources.resw under '{s}'", .{ opts.default_locale, opts.strings_dir });
    }

    var keys: std.ArrayListUnmanaged([]const u8) = .empty;
    for (default_bundle.?.entries.items) |e| try keys.append(a, e.k);
    std.mem.sort([]const u8, keys.items, {}, lessStr);

    try validate(a, bundles.items, default_bundle.?, keys.items, opts.allow_missing);
    try validateKeyIdents(a, keys.items);
    try scanSourceKeys(a, io, cwd, opts.scan_dirs.items, keys.items);

    if (opts.pseudo_locale.len != 0) {
        const def_entries = default_bundle.?.entries.items;
        var pseudo = Bundle{ .lang = try a.dupe(u8, opts.pseudo_locale) };
        for (def_entries) |e| {
            try pseudo.entries.append(a, .{ .k = e.k, .v = try pseudolocalize(a, e.v) });
        }
        std.mem.sort(Entry, pseudo.entries.items, {}, lessEntry);
        try bundles.append(a, pseudo);
        std.mem.sort(Bundle, bundles.items, {}, lessBundle);
    }

    var file = cwd.createFile(io, opts.out_path, .{ .truncate = true }) catch |e| {
        std.debug.print("zw i18n: cannot create {s} ({s})\n", .{ opts.out_path, @errorName(e) });
        return error.I18nOutputWriteFailed;
    };
    defer file.close(io);
    var buf: [16384]u8 = undefined;
    var fw = file.writer(io, &buf);
    const w = &fw.interface;

    try w.writeAll(
        \\//! GENERATED FILE — DO NOT EDIT.
        \\//! Regenerate with: zw i18n   (or: zig build i18n)
        \\//! Source of truth: Strings/<locale>/Resources.resw
        \\//! Generator: cli/src/i18n.zig
        \\//!
        \\//! Dot-namespaced keys only (App.Title); no x:Uid attribute injection.
        \\
    );
    try w.print("pub const default_locale = ", .{});
    try writeZigStr(w, opts.default_locale);
    try w.writeAll(";\n");
    try w.print("pub const locale_count: usize = {d};\n\n", .{bundles.items.len});

    try w.writeAll("/// Every key defined by the default locale bundle, sorted.\n");
    try w.writeAll("pub const keys = [_][]const u8{\n");
    for (keys.items) |k| {
        try w.writeAll("    ");
        try writeZigStr(w, k);
        try w.writeAll(",\n");
    }
    try w.writeAll("};\n\n");

    try w.writeAll(
        \\/// Compile-time key enum (phase C1). Variants are the dotted keys
        \\/// lowercased with separators collapsed to `_` (App.Count -> app_count).
        \\/// The usize discriminant indexes `keys` and every bundle's `entries`.
        \\pub const Key = enum(usize) {
        \\
    );
    for (keys.items, 0..) |k, idx| {
        const ident = try keyIdent(a, k);
        try w.print("    {s} = {d},\n", .{ ident, idx });
    }
    try w.writeAll(
        \\    /// Index into `keys` / every bundle's `entries`.
        \\    pub fn index(self: Key) usize {
        \\        return @intFromEnum(self);
        \\    }
        \\    /// Dotted key string — used for missing-key markers / diagnostics.
        \\    pub fn str(self: Key) []const u8 {
        \\        return keys[@intFromEnum(self)];
        \\    }
        \\};
        \\
        \\/// Key -> index mapping (same discriminant, no instance needed).
        \\pub fn keyIndex(k: Key) usize {
        \\    return @intFromEnum(k);
        \\}
        \\
    );

    try w.writeAll(
        \\/// Build an i18n.Catalog from any module instance of i18n.zig.
        \\///
        \\/// Generic on purpose: this generated file is not reachable from
        \\/// src/root.zig, so importing `i18n.zig` here would create a second
        \\/// module instance with a distinct Catalog type. Pass the caller's
        \\/// type in to keep type identity intact:
        \\///
        \\///   const i18n = zw.ui.i18n;
        \\///   const catalog = generated_catalog.buildCatalog(i18n.Catalog);
        \\///   i18n.install(&catalog, "zh-CN");
        \\///
        \\/// The `Catalog` / `Bundle` / `Entry` shapes are the public i18n API;
        \\/// do not edit this file — edit the resw sources instead.
        \\pub fn buildCatalog(comptime CatalogT: type) CatalogT {
        \\    return .{
        \\        .default_locale = default_locale,
        \\        .bundles = &.{
        \\
    );
    for (bundles.items) |b| {
        try w.writeAll("            .{ .lang = ");
        try writeZigStr(w, b.lang);
        try w.writeAll(", .entries = &.{\n");
        for (b.entries.items) |e| {
            try w.writeAll("                .{ .k = ");
            try writeZigStr(w, e.k);
            try w.writeAll(", .v = ");
            try writeZigStr(w, e.v);
            try w.writeAll(" },\n");
        }
        try w.writeAll("            } },\n");
    }
    try w.writeAll(
        \\        },
        \\    };
        \\}
        \\
    );
    try w.flush();
    std.debug.print("zw i18n: wrote {s} ({d} locales, {d} keys)\n", .{ opts.out_path, bundles.items.len, keys.items.len });
}

fn setOption(a: std.mem.Allocator, opts: *Options, flag: []const u8, value: []const u8) !void {
    if (eq(flag, "--strings")) {
        opts.strings_dir = value;
    } else if (eq(flag, "--out")) {
        opts.out_path = value;
    } else if (eq(flag, "--default-locale")) {
        opts.default_locale = value;
    } else if (eq(flag, "--scan-dir")) {
        if (!opts.scan_dirs_explicit) {
            opts.scan_dirs = .empty;
            opts.scan_dirs_explicit = true;
        }
        try opts.scan_dirs.append(a, value);
    } else if (eq(flag, "--pseudo-locale")) {
        opts.pseudo_locale = value;
    }
}

fn printHelp(out: *std.Io.Writer) !void {
    try out.writeAll(
        \\zw i18n — generate the i18n catalog from .resw translation sources
        \\
        \\usage: zw i18n [options]
        \\  --strings <dir>        resw root (default: Strings)
        \\  --out <file>           generated Zig file (default: src/ui/generated_catalog.zig)
        \\  --default-locale <id>  fallback locale (default: en-US)
        \\  --scan-dir <dir>       tr("...")/tr(.key) scan root, repeatable (default: src, examples)
        \\  --allow-missing        warn instead of error on missing translations
        \\  --pseudo-locale <id>   pseudo-localized bundle id (default: qps-ploc;
        \\                          pass "" or --no-pseudo to disable)
        \\  --no-pseudo            do not emit the pseudo-locale bundle
        \\  --help                 show this help
        \\
        \\Layout: Strings/<locale>/Resources.resw. Keys are dot-namespaced
        \\(App.Title); no x:Uid attribute injection. Emits a compile-time Key
        \\enum + keyIndex map. Errors on duplicate keys, colliding Key variants,
        \\missing keys, placeholder mismatches and undefined tr keys/literals.
        \\
    );
}

fn fail(comptime fmt: []const u8, args: anytype) anyerror {
    std.debug.print("zw i18n: " ++ fmt ++ "\n", args);
    return error.I18nInvalidArguments;
}

fn parseResw(a: std.mem.Allocator, lang: []const u8, data: []const u8, path: []const u8) !Bundle {
    var out = Bundle{ .lang = lang };
    var seen: std.StringHashMapUnmanaged(void) = .empty;
    var cursor: usize = 0;

    while (std.mem.indexOfPos(u8, data, cursor, "<data")) |at| {
        if (at + 5 < data.len and !isSpace(data[at + 5]) and data[at + 5] != '>' and data[at + 5] != '/') {
            cursor = at + 5;
            continue;
        }
        const tag_end = std.mem.indexOfScalarPos(u8, data, at + 5, '>') orelse
            return parseErr(path, "unterminated <data> tag", at);
        const open_tag = data[at .. tag_end + 1];
        if (open_tag.len >= 2 and open_tag[open_tag.len - 2] == '/') {
            cursor = tag_end + 1;
            continue;
        }
        const key = parseNameAttr(open_tag) orelse
            return parseErr(path, "<data> without a name attribute", at);
        if (key.len == 0) return parseErr(path, "empty data name", at);

        const data_close = std.mem.indexOfPos(u8, data, tag_end + 1, "</data>") orelse
            return parseErr(path, "unterminated <data> element", at);
        const vopen = std.mem.indexOfPos(u8, data, tag_end + 1, "<value") orelse
            return parseErr(path, "<data> without <value>", at);
        if (vopen >= data_close or !isTagBoundary(data, vopen + 6)) {
            return parseErr(path, "<data> without <value>", at);
        }
        const vgt = std.mem.indexOfScalarPos(u8, data, vopen + 6, '>') orelse
            return parseErr(path, "unterminated <value> tag", vopen);
        if (vgt >= data_close) return parseErr(path, "unterminated <value> tag", vopen);
        const value_start = vgt + 1;
        const value_close = std.mem.indexOfPos(u8, data, value_start, "</value>") orelse
            return parseErr(path, "unterminated <value> element", vopen);
        if (value_close > data_close) return parseErr(path, "unterminated <value> element", vopen);

        const value = try decodeXml(a, data[value_start..value_close], path, value_start);
        if (seen.contains(key)) {
            std.debug.print("zw i18n: ERROR {s}: duplicate key '{s}' in locale {s}\n", .{ path, key, lang });
            return error.I18nDuplicateKey;
        }
        try seen.put(a, key, {});
        try out.entries.append(a, .{ .k = key, .v = value });
        cursor = data_close + "</data>".len;
    }
    std.mem.sort(Entry, out.entries.items, {}, lessEntry);
    return out;
}

fn parseErr(path: []const u8, msg: []const u8, off: usize) anyerror {
    std.debug.print("zw i18n: ERROR {s}:{d}: {s}\n", .{ path, off, msg });
    return error.I18nBadResw;
}

fn isTagBoundary(data: []const u8, i: usize) bool {
    return i >= data.len or isSpace(data[i]) or data[i] == '>' or data[i] == '/';
}

fn parseNameAttr(tag: []const u8) ?[]const u8 {
    var from: usize = 0;
    while (from < tag.len) {
        const at = std.mem.indexOfPos(u8, tag, from, "name") orelse return null;
        const boundary = at == 0 or isSpace(tag[at - 1]);
        var j = at + 4;
        while (j < tag.len and isSpace(tag[j])) : (j += 1) {}
        if (boundary and j < tag.len and tag[j] == '=') {
            j += 1;
            while (j < tag.len and isSpace(tag[j])) : (j += 1) {}
            if (j < tag.len and (tag[j] == '"' or tag[j] == '\'')) {
                const quote = tag[j];
                const begin = j + 1;
                const end = std.mem.indexOfScalarPos(u8, tag, begin, quote) orelse return null;
                return tag[begin..end];
            }
        }
        from = at + 4;
    }
    return null;
}

fn decodeXml(a: std.mem.Allocator, raw: []const u8, path: []const u8, off: usize) ![]const u8 {
    var out: std.ArrayListUnmanaged(u8) = .empty;
    var i: usize = 0;
    while (i < raw.len) {
        if (std.mem.startsWith(u8, raw[i..], "<![CDATA[")) {
            const end = std.mem.indexOfPos(u8, raw, i + 9, "]]>") orelse
                return parseErr(path, "unterminated CDATA section", off + i);
            try out.appendSlice(a, raw[i + 9 .. end]);
            i = end + 3;
            continue;
        }
        if (raw[i] == '&') {
            const semi = std.mem.indexOfScalarPos(u8, raw, i + 1, ';') orelse {
                try out.append(a, '&');
                i += 1;
                continue;
            };
            if (decodeEntity(a, &out, raw[i + 1 .. semi])) {
                i = semi + 1;
                continue;
            }
            try out.append(a, '&');
            i += 1;
            continue;
        }
        try out.append(a, raw[i]);
        i += 1;
    }
    return out.toOwnedSlice(a);
}

fn decodeEntity(a: std.mem.Allocator, out: *std.ArrayListUnmanaged(u8), ent: []const u8) bool {
    if (eq(ent, "amp")) {
        out.append(a, '&') catch {};
        return true;
    }
    if (eq(ent, "lt")) {
        out.append(a, '<') catch {};
        return true;
    }
    if (eq(ent, "gt")) {
        out.append(a, '>') catch {};
        return true;
    }
    if (eq(ent, "quot")) {
        out.append(a, '"') catch {};
        return true;
    }
    if (eq(ent, "apos")) {
        out.append(a, '\'') catch {};
        return true;
    }
    if (ent.len >= 2 and ent[0] == '#') {
        const hex = ent.len >= 3 and (ent[1] == 'x' or ent[1] == 'X');
        const digits = if (hex) ent[2..] else ent[1..];
        const cp = std.fmt.parseInt(u21, digits, if (hex) 16 else 10) catch return false;
        var buf: [4]u8 = undefined;
        const n = std.unicode.utf8Encode(cp, &buf) catch return false;
        out.appendSlice(a, buf[0..n]) catch {};
        return true;
    }
    return false;
}

fn validate(
    a: std.mem.Allocator,
    bundles: []const Bundle,
    default_bundle: *const Bundle,
    keys: []const []const u8,
    allow_missing: bool,
) !void {
    for (bundles) |b| {
        if (eq(b.lang, default_bundle.lang)) continue;
        var missing: std.ArrayListUnmanaged([]const u8) = .empty;
        var extra: std.ArrayListUnmanaged([]const u8) = .empty;
        for (keys) |k| {
            if (findEntry(&b, k) == null) try missing.append(a, k);
        }
        for (b.entries.items) |e| {
            if (findEntry(default_bundle, e.k) == null) try extra.append(a, e.k);
        }
        if (missing.items.len != 0 or extra.items.len != 0) {
            std.debug.print("zw i18n: key diff {s} vs {s}:\n", .{ b.lang, default_bundle.lang });
            if (missing.items.len != 0) {
                std.debug.print("zw i18n:   MISSING in {s}:", .{b.lang});
                for (missing.items) |k| std.debug.print(" {s}", .{k});
                std.debug.print("\n", .{});
            }
            if (extra.items.len != 0) {
                std.debug.print("zw i18n:   extra in {s} (not in default):", .{b.lang});
                for (extra.items) |k| std.debug.print(" {s}", .{k});
                std.debug.print("\n", .{});
            }
            if (missing.items.len != 0 and !allow_missing) {
                std.debug.print("zw i18n: ERROR missing translation(s) in {s}; pass --allow-missing to downgrade\n", .{b.lang});
                return error.I18nMissingTranslation;
            }
        }
    }

    for (keys) |k| {
        const ref = findEntry(default_bundle, k).?.v;
        const ref_ph = try placeholders(a, ref);
        for (bundles) |b| {
            if (eq(b.lang, default_bundle.lang)) continue;
            const e = findEntry(&b, k) orelse continue;
            const ph = try placeholders(a, e.v);
            if (!sameSet(ref_ph.items, ph.items)) {
                std.debug.print(
                    "zw i18n: ERROR placeholder mismatch for '{s}' in {s}: default {{{s}}} vs {{{s}}}\n",
                    .{ k, b.lang, joinNames(a, ref_ph.items), joinNames(a, ph.items) },
                );
                return error.I18nPlaceholderMismatch;
            }
        }
    }

    for (keys) |k| {
        var ref_cats: ?[]const []const u8 = null;
        var ref_lang: []const u8 = "";
        for (bundles) |b| {
            const e = findEntry(&b, k) orelse continue;
            const cats = (try pluralCategories(a, e.v)).items;
            if (cats.len == 0) continue;
            if (!icuContains(cats, "other")) {
                std.debug.print(
                    "zw i18n: ERROR plural for '{s}' in {s} is missing the required 'other' category: {{{s}}}\n",
                    .{ k, b.lang, joinNames(a, cats) },
                );
                return error.I18nPluralCategoryMismatch;
            }
            if (ref_cats) |rc| {
                if (!icuSubset(rc, cats) and !icuSubset(cats, rc)) {
                    std.debug.print(
                        "zw i18n: ERROR plural category mismatch for '{s}': {s} {{{s}}} vs {s} {{{s}}}\n",
                        .{ k, ref_lang, joinNames(a, rc), b.lang, joinNames(a, cats) },
                    );
                    return error.I18nPluralCategoryMismatch;
                }
            } else {
                ref_cats = cats;
                ref_lang = b.lang;
            }
        }
    }
}

fn icuIsWsp(c: u8) bool {
    return c == ' ' or c == '\t' or c == '\r' or c == '\n';
}

fn icuTrim(s: []const u8) []const u8 {
    return std.mem.trim(u8, s, " \t\r\n");
}

fn icuClose(s: []const u8, open: usize) ?usize {
    var depth: usize = 0;
    var i = open;
    while (i < s.len) : (i += 1) {
        const c = s[i];
        if (c == '{') {
            depth += 1;
        } else if (c == '}') {
            if (depth == 0) return null;
            depth -= 1;
            if (depth == 0) return i;
        }
    }
    return null;
}

fn icuTopComma(s: []const u8) ?usize {
    var depth: usize = 0;
    var i: usize = 0;
    while (i < s.len) : (i += 1) {
        const c = s[i];
        if (c == '{') {
            depth += 1;
        } else if (c == '}') {
            if (depth > 0) depth -= 1;
        } else if (c == ',' and depth == 0) {
            return i;
        }
    }
    return null;
}

fn isKnownIcuKind(kind: []const u8) bool {
    return eq(kind, "plural") or eq(kind, "select") or eq(kind, "number") or
        eq(kind, "currency") or eq(kind, "date") or eq(kind, "list");
}

fn scanIcu(
    a: std.mem.Allocator,
    s: []const u8,
    ph: ?*std.ArrayListUnmanaged([]const u8),
    cats: ?*std.ArrayListUnmanaged([]const u8),
) !void {
    var i: usize = 0;
    while (i < s.len) {
        if (s[i] == '{') {
            if (i + 1 < s.len and s[i + 1] == '{') {
                i += 2;
                continue;
            }
            const close = icuClose(s, i) orelse break;
            const expr = s[i + 1 .. close];
            const c1 = icuTopComma(expr);
            if (c1) |x| {
                const name = icuTrim(expr[0..x]);
                if (name.len != 0) if (ph) |p| try p.append(a, name);
                const rest = expr[x + 1 ..];
                const c2 = icuTopComma(rest);
                const kind = icuTrim(if (c2) |y| rest[0..y] else rest);
                if (eq(kind, "plural") or eq(kind, "select")) {
                    const body = if (c2) |y| rest[y + 1 ..] else "";
                    var j: usize = 0;
                    while (j < body.len) {
                        while (j < body.len and icuIsWsp(body[j])) j += 1;
                        if (j >= body.len) break;
                        const ks = j;
                        while (j < body.len and body[j] != '{' and !icuIsWsp(body[j])) j += 1;
                        const kw = body[ks..j];
                        while (j < body.len and icuIsWsp(body[j])) j += 1;
                        if (j >= body.len or body[j] != '{') break;
                        const bclose = icuClose(body, j) orelse break;
                        if (eq(kind, "plural") and kw.len != 0 and kw[0] != '=') {
                            if (cats) |cs| try cs.append(a, kw);
                        }
                        try scanIcu(a, body[j + 1 .. bclose], ph, cats);
                        j = bclose + 1;
                    }
                } else if (isKnownIcuKind(kind)) {
                    if (c2) |y| try scanIcu(a, rest[y + 1 ..], ph, null);
                }
            } else {
                const name = icuTrim(expr);
                if (name.len != 0) if (ph) |p| try p.append(a, name);
            }
            i = close + 1;
        } else if (s[i] == '}') {
            i += if (i + 1 < s.len and s[i + 1] == '}') @as(usize, 2) else 1;
        } else {
            i += 1;
        }
    }
}

fn pseudoAccent(c: u8) ?[]const u8 {
    return switch (c) {
        'a' => "á",
        'b' => "ḃ",
        'c' => "ć",
        'd' => "ď",
        'e' => "é",
        'f' => "ƒ",
        'g' => "ǵ",
        'h' => "ḣ",
        'i' => "í",
        'j' => "ĵ",
        'k' => "ḱ",
        'l' => "ĺ",
        'm' => "ḿ",
        'n' => "ń",
        'o' => "ó",
        'p' => "ṕ",
        'q' => "q",
        'r' => "ŕ",
        's' => "ś",
        't' => "ť",
        'u' => "ú",
        'v' => "ṽ",
        'w' => "ẃ",
        'x' => "ẋ",
        'y' => "ý",
        'z' => "ź",
        'A' => "Á",
        'B' => "Ḃ",
        'C' => "Ć",
        'D' => "Ď",
        'E' => "É",
        'F' => "Ƒ",
        'G' => "Ǵ",
        'H' => "Ḣ",
        'I' => "Í",
        'J' => "Ĵ",
        'K' => "Ḱ",
        'L' => "Ĺ",
        'M' => "Ḿ",
        'N' => "Ń",
        'O' => "Ó",
        'P' => "Ṕ",
        'Q' => "Q",
        'R' => "Ŕ",
        'S' => "Ś",
        'T' => "Ť",
        'U' => "Ú",
        'V' => "Ṽ",
        'W' => "Ẃ",
        'X' => "Ẋ",
        'Y' => "Ý",
        'Z' => "Ź",
        else => null,
    };
}

fn appendAccented(a: std.mem.Allocator, out: *std.ArrayListUnmanaged(u8), c: u8) !void {
    if (pseudoAccent(c)) |accented| {
        try out.appendSlice(a, accented);
    } else {
        try out.append(a, c);
    }
}

fn pseudoTagEnd(s: []const u8, i: usize) ?usize {
    if (s[i] != '<') return null;
    var j = i + 1;
    if (j < s.len and s[j] == '/') j += 1;
    const ns = j;
    while (j < s.len and s[j] != '>' and std.ascii.isAlphabetic(s[j])) : (j += 1) {}
    if (j == ns or j >= s.len or s[j] != '>') return null;
    const name = s[ns..j];
    if (eq(name, "b") or eq(name, "i") or eq(name, "link")) return j + 1;
    return null;
}

fn pseudoBody(a: std.mem.Allocator, body: []const u8, out: *std.ArrayListUnmanaged(u8)) std.mem.Allocator.Error!void {
    var j: usize = 0;
    while (j < body.len) {
        while (j < body.len and icuIsWsp(body[j])) : (j += 1) try out.append(a, body[j]);
        if (j >= body.len) break;
        const ks = j;
        while (j < body.len and body[j] != '{' and !icuIsWsp(body[j])) : (j += 1) {}
        if (j > ks) try out.appendSlice(a, body[ks..j]);
        while (j < body.len and icuIsWsp(body[j])) : (j += 1) try out.append(a, body[j]);
        if (j >= body.len or body[j] != '{') break;
        const bclose = icuClose(body, j) orelse break;
        try out.append(a, '{');
        try pseudoInto(a, body[j + 1 .. bclose], out);
        try out.append(a, '}');
        j = bclose + 1;
    }
}

fn pseudoInto(a: std.mem.Allocator, s: []const u8, out: *std.ArrayListUnmanaged(u8)) std.mem.Allocator.Error!void {
    var i: usize = 0;
    while (i < s.len) {
        const c = s[i];
        if (c == '{' and i + 1 < s.len and s[i + 1] == '{') {
            try out.appendSlice(a, "{{");
            i += 2;
            continue;
        }
        if (c == '}' and i + 1 < s.len and s[i + 1] == '}') {
            try out.appendSlice(a, "}}");
            i += 2;
            continue;
        }
        if (c == '<') {
            if (pseudoTagEnd(s, i)) |end| {
                try out.appendSlice(a, s[i..end]);
                i = end;
                continue;
            }
        }
        if (c == '#') {
            try out.append(a, '#');
            i += 1;
            continue;
        }
        if (c == '{') {
            const close = icuClose(s, i) orelse {
                try appendAccented(a, out, c);
                i += 1;
                continue;
            };
            const expr = s[i + 1 .. close];
            const c1 = icuTopComma(expr);
            if (c1 == null) {
                try out.appendSlice(a, s[i .. close + 1]);
            } else {
                const name = icuTrim(expr[0..c1.?]);
                const rest = expr[c1.? + 1 ..];
                const c2 = icuTopComma(rest);
                const kind = icuTrim(if (c2) |y| rest[0..y] else rest);
                try out.append(a, '{');
                try out.appendSlice(a, name);
                try out.appendSlice(a, ", ");
                try out.appendSlice(a, kind);
                if (c2) |y| {
                    if (eq(kind, "plural") or eq(kind, "select")) {
                        try out.append(a, ',');
                        try pseudoBody(a, rest[y + 1 ..], out);
                    } else if (isKnownIcuKind(kind)) {
                        try out.appendSlice(a, rest[y..]);
                    } else {
                        try out.append(a, ',');
                        try pseudoBody(a, rest[y + 1 ..], out);
                    }
                }
                try out.append(a, '}');
            }
            i = close + 1;
            continue;
        }
        try appendAccented(a, out, c);
        i += 1;
    }
}

fn pseudolocalize(a: std.mem.Allocator, v: []const u8) ![]const u8 {
    var out: std.ArrayListUnmanaged(u8) = .empty;
    try out.appendSlice(a, "«");
    try pseudoInto(a, v, &out);
    try out.appendSlice(a, "»");
    const pad = @min(@max(v.len / 3, 3), 24);
    for (0..pad) |_| try out.append(a, '!');
    return out.toOwnedSlice(a);
}

fn icuSortUnique(items: [][]const u8) usize {
    std.mem.sort([]const u8, items, {}, lessStr);
    var w: usize = 0;
    for (items) |name| {
        if (w == 0 or !eq(name, items[w - 1])) {
            items[w] = name;
            w += 1;
        }
    }
    return w;
}

fn placeholders(a: std.mem.Allocator, v: []const u8) !std.ArrayListUnmanaged([]const u8) {
    var out: std.ArrayListUnmanaged([]const u8) = .empty;
    try scanIcu(a, v, &out, null);
    out.items.len = icuSortUnique(out.items);
    return out;
}

fn pluralCategories(a: std.mem.Allocator, v: []const u8) !std.ArrayListUnmanaged([]const u8) {
    var out: std.ArrayListUnmanaged([]const u8) = .empty;
    try scanIcu(a, v, null, &out);
    out.items.len = icuSortUnique(out.items);
    return out;
}

fn icuContains(names: []const []const u8, name: []const u8) bool {
    for (names) |n| if (eq(n, name)) return true;
    return false;
}

fn icuSubset(x: []const []const u8, y: []const []const u8) bool {
    for (x) |n| if (!icuContains(y, n)) return false;
    return true;
}

fn sameSet(x: []const []const u8, y: []const []const u8) bool {
    if (x.len != y.len) return false;
    for (x, y) |a, b| if (!eq(a, b)) return false;
    return true;
}

fn joinNames(a: std.mem.Allocator, names: []const []const u8) []const u8 {
    var out: std.ArrayListUnmanaged(u8) = .empty;
    for (names, 0..) |n, i| {
        if (i != 0) out.append(a, ',') catch {};
        out.appendSlice(a, n) catch {};
    }
    return out.toOwnedSlice(a) catch "";
}

fn findEntry(b: *const Bundle, key: []const u8) ?*const Entry {
    for (b.entries.items) |*e| if (eq(e.k, key)) return e;
    return null;
}

fn keyIdent(a: std.mem.Allocator, key: []const u8) ![]const u8 {
    var body: std.ArrayListUnmanaged(u8) = .empty;
    var prev_sep = true;
    for (key) |c| {
        if (std.ascii.isAlphanumeric(c)) {
            try body.append(a, std.ascii.toLower(c));
            prev_sep = false;
        } else if (!prev_sep) {
            try body.append(a, '_');
            prev_sep = true;
        }
    }
    const needs_prefix = body.items.len != 0 and
        (std.ascii.isDigit(body.items[0]) or isZigKeyword(body.items));
    if (needs_prefix) return std.fmt.allocPrint(a, "k_{s}", .{body.items});
    return body.toOwnedSlice(a);
}

fn isZigKeyword(s: []const u8) bool {
    const words = [_][]const u8{
        "align",       "allowzero",      "and",       "anyerror", "asm",
        "async",       "await",          "break",     "callconv", "catch",
        "comptime",    "const",          "continue",  "defer",    "else",
        "enum",        "errdefer",       "error",     "export",   "extern",
        "false",       "fn",             "for",       "if",       "inline",
        "noalias",     "nosuspend",      "null",      "opaque",   "or",
        "out",         "packed",         "pub",       "return",   "linksection",
        "struct",      "suspend",        "switch",    "test",     "threadlocal",
        "true",        "try",            "undefined", "union",    "unaligned",
        "unreachable", "usingnamespace", "var",       "volatile", "while",
    };
    for (words) |w| if (eq(w, s)) return true;
    return false;
}

fn validateKeyIdents(a: std.mem.Allocator, keys: []const []const u8) !void {
    var seen: std.StringHashMapUnmanaged([]const u8) = .empty;
    for (keys) |k| {
        const ident = try keyIdent(a, k);
        if (ident.len == 0) {
            std.debug.print("zw i18n: ERROR key '{s}' produces an empty enum variant\n", .{k});
            return error.I18nKeyIdentCollision;
        }
        if (seen.get(ident)) |other| {
            std.debug.print(
                "zw i18n: ERROR keys '{s}' and '{s}' collapse to the same enum variant '{s}'\n",
                .{ other, k, ident },
            );
            return error.I18nKeyIdentCollision;
        }
        try seen.put(a, ident, k);
    }
}

fn isVariantOf(a: std.mem.Allocator, keys: []const []const u8, variant: []const u8) !bool {
    for (keys) |k| {
        if (eq(try keyIdent(a, k), variant)) return true;
    }
    return false;
}

fn scanSourceKeys(
    a: std.mem.Allocator,
    io: std.Io,
    cwd: std.Io.Dir,
    dirs: []const []const u8,
    keys: []const []const u8,
) !void {
    var checked: usize = 0;
    for (dirs) |dir_path| {
        var dir = cwd.openDir(io, dir_path, .{ .iterate = true }) catch |e| {
            std.debug.print("zw i18n: WARN cannot open scan dir '{s}' ({s})\n", .{ dir_path, @errorName(e) });
            continue;
        };
        defer dir.close(io);
        var walker = try dir.walk(a);
        defer walker.deinit();
        while (try walker.next(io)) |entry| {
            if (entry.kind != .file or !std.mem.endsWith(u8, entry.basename, ".zig")) continue;
            const data = entry.dir.readFileAlloc(io, entry.basename, a, .limited(8 << 20)) catch continue;
            const full_path = try std.fmt.allocPrint(a, "{s}/{s}", .{ dir_path, entry.path });
            var lines = std.mem.splitScalar(u8, data, '\n');
            var line_no: usize = 0;
            while (lines.next()) |raw_line| {
                line_no += 1;
                const line = codePart(raw_line);
                var i: usize = 0;
                while (i + 2 < line.len) : (i += 1) {
                    const is_fmt = std.mem.startsWith(u8, line[i..], "trFmt(");
                    const is_plain = std.mem.startsWith(u8, line[i..], "tr(");
                    const is_rich = std.mem.startsWith(u8, line[i..], "richMessage(");
                    const is_safe_fmt = std.mem.startsWith(u8, line[i..], "trFmtSafe(");
                    const is_safe = std.mem.startsWith(u8, line[i..], "trSafe(");
                    if (!is_fmt and !is_plain and !is_rich and !is_safe_fmt and !is_safe) continue;
                    if (i != 0 and isIdent(line[i - 1])) continue;
                    const prefix_len: usize = if (is_fmt)
                        6
                    else if (is_plain)
                        3
                    else if (is_rich)
                        12
                    else if (is_safe_fmt)
                        10
                    else
                        7;
                    var j = i + prefix_len;
                    while (j < line.len and isSpace(line[j])) : (j += 1) {}
                    if (j >= line.len) continue;
                    if (line[j] == '"') {
                        const parsed = parseZigString(a, line, j) orelse continue;
                        checked += 1;
                        if (!containsStr(keys, parsed.key)) {
                            std.debug.print(
                                "zw i18n: ERROR undefined key '{s}' at {s}:{d} (not in catalog)\n",
                                .{ parsed.key, full_path, line_no },
                            );
                            return error.I18nUndefinedKey;
                        }
                        i = parsed.end - 1;
                    } else if (line[j] == '.') {
                        var e = j + 1;
                        while (e < line.len and isIdent(line[e])) : (e += 1) {}
                        if (e == j + 1) continue;
                        const variant = line[j + 1 .. e];
                        checked += 1;
                        if (!try isVariantOf(a, keys, variant)) {
                            std.debug.print(
                                "zw i18n: ERROR undefined key variant '.{s}' at {s}:{d} (not a generated Key variant)\n",
                                .{ variant, full_path, line_no },
                            );
                            return error.I18nUndefinedKey;
                        }
                        i = e - 1;
                    }
                }
            }
        }
    }
    std.debug.print("zw i18n: source scan OK ({d} tr/trFmt literal(s) checked)\n", .{checked});
}

fn codePart(line: []const u8) []const u8 {
    var in_str = false;
    var i: usize = 0;
    while (i < line.len) : (i += 1) {
        const c = line[i];
        if (c == '\\' and in_str) {
            i += 1;
            continue;
        }
        if (c == '"') {
            in_str = !in_str;
            continue;
        }
        if (!in_str and c == '/' and i + 1 < line.len and line[i + 1] == '/') return line[0..i];
    }
    return line;
}

const ZigString = struct { key: []const u8, end: usize };

fn parseZigString(a: std.mem.Allocator, s: []const u8, start: usize) ?ZigString {
    var out: std.ArrayListUnmanaged(u8) = .empty;
    var i = start + 1;
    while (i < s.len) {
        const c = s[i];
        if (c == '"') return .{ .key = out.toOwnedSlice(a) catch return null, .end = i + 1 };
        if (c == '\\' and i + 1 < s.len) {
            const e = s[i + 1];
            switch (e) {
                'n' => out.append(a, '\n') catch {},
                'r' => out.append(a, '\r') catch {},
                't' => out.append(a, '\t') catch {},
                '\\' => out.append(a, '\\') catch {},
                '"' => out.append(a, '"') catch {},
                'x' => {
                    if (i + 3 < s.len) {
                        const hi = std.fmt.charToDigit(s[i + 2], 16) catch 0;
                        const lo = std.fmt.charToDigit(s[i + 3], 16) catch 0;
                        out.append(a, (hi << 4) | lo) catch {};
                        i += 2;
                    }
                },
                else => out.append(a, e) catch {},
            }
            i += 2;
            continue;
        }
        out.append(a, c) catch {};
        i += 1;
    }
    return null;
}

fn writeZigStr(w: *std.Io.Writer, s: []const u8) !void {
    try w.writeByte('"');
    for (s) |c| {
        switch (c) {
            '"' => try w.writeAll("\\\""),
            '\\' => try w.writeAll("\\\\"),
            '\n' => try w.writeAll("\\n"),
            '\r' => try w.writeAll("\\r"),
            '\t' => try w.writeAll("\\t"),
            0...8, 11, 12, 14...31, 127 => try w.print("\\x{x:0>2}", .{c}),
            else => try w.writeByte(c),
        }
    }
    try w.writeByte('"');
}

fn eq(a: []const u8, b: []const u8) bool {
    return std.mem.eql(u8, a, b);
}

fn isSpace(c: u8) bool {
    return c == ' ' or c == '\t' or c == '\r' or c == '\n';
}

fn isIdent(c: u8) bool {
    return std.ascii.isAlphanumeric(c) or c == '_';
}

fn containsStr(list: []const []const u8, needle: []const u8) bool {
    for (list) |s| if (eq(s, needle)) return true;
    return false;
}

fn lessStr(_: void, a: []const u8, b: []const u8) bool {
    return std.mem.order(u8, a, b) == .lt;
}

fn lessEntry(_: void, a: Entry, b: Entry) bool {
    return std.mem.order(u8, a.k, b.k) == .lt;
}

fn lessBundle(_: void, a: Bundle, b: Bundle) bool {
    return std.mem.order(u8, a.lang, b.lang) == .lt;
}

test "resw: name/value, entities, CDATA and comment skipping" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const xml =
        \\<root>
        \\  <data name="A.B" xml:space="preserve">
        \\    <value>Tom &amp; Jerry "q" \back</value>
        \\    <comment>not a &lt;value&gt;</comment>
        \\  </data>
        \\  <data name="C.D">
        \\    <value><![CDATA[raw <tag> & text]]></value>
        \\  </data>
        \\</root>
    ;
    const b = try parseResw(a, "en-US", xml, "test.resw");
    try std.testing.expectEqual(@as(usize, 2), b.entries.items.len);
    try std.testing.expectEqualStrings("A.B", b.entries.items[0].k);
    try std.testing.expectEqualStrings("Tom & Jerry \"q\" \\back", b.entries.items[0].v);
    try std.testing.expectEqualStrings("C.D", b.entries.items[1].k);
    try std.testing.expectEqualStrings("raw <tag> & text", b.entries.items[1].v);
}

test "placeholders are sorted and compared as a set" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const x = try placeholders(a, "Hi {name}, {n} items ({{literal}})");
    try std.testing.expectEqual(@as(usize, 2), x.items.len);
    try std.testing.expectEqualStrings("n", x.items[0]);
    try std.testing.expectEqualStrings("name", x.items[1]);
    const y = try placeholders(a, "名字 {name}，数量 {n}");
    try std.testing.expect(sameSet(x.items, y.items));
    const z = try placeholders(a, "名字 {name}，数量 {count}");
    try std.testing.expect(!sameSet(x.items, z.items));
}

test "D71: ICU placeholders ignore category keywords and # but keep nested args" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    const en = try placeholders(a, "{n, plural, one{# item} other{# items}}");
    try std.testing.expectEqual(@as(usize, 1), en.items.len);
    try std.testing.expectEqualStrings("n", en.items[0]);

    const nested = try placeholders(a, "{n, plural, one{# item for {name}} other{# items for {name}}}");
    try std.testing.expectEqual(@as(usize, 2), nested.items.len);
    try std.testing.expectEqualStrings("n", nested.items[0]);
    try std.testing.expectEqualStrings("name", nested.items[1]);

    const zh = try placeholders(a, "{n} 个项目");
    try std.testing.expect(sameSet(en.items, zh.items));
    const bad = try placeholders(a, "{count} 个项目");
    try std.testing.expect(!sameSet(en.items, bad.items));
}

test "D71: pluralCategories extracts one/other (and =N is not a category)" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    const en = try pluralCategories(a, "{n, plural, one{# item} other{# items}}");
    try std.testing.expectEqual(@as(usize, 2), en.items.len);
    try std.testing.expectEqualStrings("one", en.items[0]);
    try std.testing.expectEqualStrings("other", en.items[1]);

    const zh = try pluralCategories(a, "{n, plural, other{# 个项目}}");
    try std.testing.expectEqual(@as(usize, 1), zh.items.len);
    try std.testing.expectEqualStrings("other", zh.items[0]);

    const exact = try pluralCategories(a, "{n, plural, =0{none} one{# item} other{# items}}");
    try std.testing.expectEqual(@as(usize, 2), exact.items.len);
    try std.testing.expect(!icuContains(exact.items, "=0"));

    const plain = try pluralCategories(a, "{n} items");
    try std.testing.expectEqual(@as(usize, 0), plain.items.len);

    try std.testing.expect(icuSubset(zh.items, en.items));
    const two = try pluralCategories(a, "{n, plural, two{# x} other{# xs}}");
    try std.testing.expect(!icuSubset(two.items, en.items) and !icuSubset(en.items, two.items));
}

test "keyIdent: dotted keys map to unique, valid enum variants" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    try std.testing.expectEqualStrings("app_count", try keyIdent(a, "App.Count"));
    try std.testing.expectEqualStrings("common_on", try keyIdent(a, "Common.On"));
    try std.testing.expectEqualStrings("app_timertick", try keyIdent(a, "App.TimerTick"));
    try std.testing.expectEqualStrings("k_9_lives", try keyIdent(a, "9.Lives"));
    try std.testing.expectEqualStrings("k_error", try keyIdent(a, "Error"));
    const keys = [_][]const u8{ "App.Count", "Common.On" };
    try std.testing.expect(try isVariantOf(a, &keys, "app_count"));
    try std.testing.expect(try isVariantOf(a, &keys, "common_on"));
    try std.testing.expect(!try isVariantOf(a, &keys, "app_nope"));
}

test "validateKeyIdents: collapsed collisions are rejected" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const keys = [_][]const u8{ "App.Count", "App_Count" };
    try std.testing.expectError(error.I18nKeyIdentCollision, validateKeyIdents(a, &keys));
}

test "D72: pseudolocalize accents + wraps + expands plain text" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    const out = try pseudolocalize(a, "Hello");
    try std.testing.expectEqualStrings("«Ḣéĺĺó»!!!", out);

    const mixed = try pseudolocalize(a, "123 !? 世界");
    try std.testing.expect(std.mem.startsWith(u8, mixed, "«123 !? 世界»"));
    try std.testing.expect(std.mem.endsWith(u8, mixed, "!!!"));
}

test "D72: pseudolocalize protects {name}, ICU structure and # / category names" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    const simple = try pseudolocalize(a, "Count: {n}");
    try std.testing.expect(std.mem.indexOf(u8, simple, "{n}") != null);
    try std.testing.expect(std.mem.indexOf(u8, simple, "Ćóúńť") != null);

    const plural = try pseudolocalize(a, "{n, plural, one{# item} other{# items}}");
    try std.testing.expect(std.mem.indexOf(u8, plural, "{n, plural, one{# íťéḿ} other{# íťéḿś}}") != null);

    const src_ph = try placeholders(a, "{n, plural, one{# item} other{# items}}");
    const pseudo_ph = try placeholders(a, plural);
    try std.testing.expect(sameSet(src_ph.items, pseudo_ph.items));
    const src_cats = try pluralCategories(a, "{n, plural, one{# item} other{# items}}");
    const pseudo_cats = try pluralCategories(a, plural);
    try std.testing.expect(sameSet(src_cats.items, pseudo_cats.items));
}

test "D72: pseudolocalize protects RichMessage <b>/<i>/<link> tags" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    const out = try pseudolocalize(a, "Hello <b>{name}</b>, tap <link>here</link>");
    for ([_][]const u8{ "<b>", "</b>", "<link>", "</link>", "{name}" }) |protected| {
        try std.testing.expect(std.mem.indexOf(u8, out, protected) != null);
    }
    try std.testing.expect(std.mem.indexOf(u8, out, "ḣéŕé") != null);
}

test "D72: escaped braces survive pseudo-generation (the text inside accents)" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const out = try pseudolocalize(a, "a {{literal}} b");
    try std.testing.expect(std.mem.indexOf(u8, out, "{{ĺíťéŕáĺ}}") != null);
}

test "D71: ICU number/currency/date/list placeholders + pseudo skeleton protection" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    try std.testing.expect(sameSet(
        (try placeholders(a, "{n, number, ::.00}")).items,
        (try placeholders(a, "{n}")).items,
    ));
    try std.testing.expect(sameSet(
        (try placeholders(a, "{p, currency, USD}")).items,
        (try placeholders(a, "{p}")).items,
    ));
    try std.testing.expect(sameSet(
        (try placeholders(a, "{d, date, ::yyyy-MM-dd}")).items,
        (try placeholders(a, "{d}")).items,
    ));
    try std.testing.expect(sameSet(
        (try placeholders(a, "{xs, list, or}")).items,
        (try placeholders(a, "{xs}")).items,
    ));

    for ([_][]const u8{
        "{n, number}", "{p, currency, USD}", "{d, date, short}", "{xs, list}",
    }) |pattern| {
        try std.testing.expectEqual(@as(usize, 0), (try pluralCategories(a, pattern)).items.len);
    }

    for ([_][]const u8{
        "{n, number, ::.00}", "{p, currency, USD}", "{d, date, ::yyyyMMdd}", "{xs, list, or}",
    }) |src| {
        const pseudo = try pseudolocalize(a, src);
        try std.testing.expect(std.mem.indexOf(u8, pseudo, src) != null);
        try std.testing.expect(sameSet(
            (try placeholders(a, src)).items,
            (try placeholders(a, pseudo)).items,
        ));
    }
}

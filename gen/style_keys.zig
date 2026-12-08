const std = @import("std");

pub const StyleKeyFact = struct {
    key: []const u8,
    target_type: []const u8,
};

pub const NUGET_ROOT = "C:\\Users\\123\\.nuget\\packages\\microsoft.windowsappsdk.winui\\";
pub const XAML_REL = "lib\\native\\Microsoft.UI\\Themes\\generic.xaml";

pub const Error = anyerror;

pub const Resolved = struct {
    path: []const u8,
    version: []const u8,
};

fn isSpace(ch: u8) bool {
    return ch == ' ' or ch == '\t' or ch == '\r' or ch == '\n';
}

fn isNameChar(ch: u8) bool {
    return std.ascii.isAlphanumeric(ch) or ch == ':' or ch == '-' or ch == '_' or ch == '.';
}

pub fn isDefaultStyleKey(key: []const u8) bool {
    const head = "Default".len;
    const tail = "Style".len;
    if (key.len <= head + tail) return false;
    if (!std.mem.startsWith(u8, key, "Default")) return false;
    if (!std.mem.endsWith(u8, key, "Style")) return false;
    for (key[head .. key.len - tail]) |ch| {
        if (!std.ascii.isAlphanumeric(ch)) return false;
    }
    return true;
}

fn attrValue(tag: []const u8, wanted: []const u8) ?[]const u8 {
    var i: usize = 0;
    while (i < tag.len) : (i += 1) {
        if (tag[i] != '=') continue;
        var end = i;
        while (end > 0 and isSpace(tag[end - 1])) end -= 1;
        var start = end;
        while (start > 0 and isNameChar(tag[start - 1])) start -= 1;
        const name = tag[start..end];
        const matched = std.mem.eql(u8, name, wanted) or
            (std.mem.endsWith(u8, name, wanted) and name.len > wanted.len and
                name[name.len - wanted.len - 1] == ':');
        if (!matched) continue;

        var j = i + 1;
        while (j < tag.len and isSpace(tag[j])) j += 1;
        if (j >= tag.len or (tag[j] != '"' and tag[j] != '\'')) continue;
        const quote = tag[j];
        j += 1;
        const vstart = j;
        while (j < tag.len and tag[j] != quote) j += 1;
        if (j >= tag.len) continue;
        return tag[vstart..j];
    }
    return null;
}

fn targetShort(raw: []const u8) []const u8 {
    var s = std.mem.trim(u8, raw, " \t\r\n");
    if (s.len == 0) return s;
    if (s[0] == '{') {
        if (std.mem.lastIndexOfScalar(u8, s, '}')) |e| s = s[0..e];
    }
    if (std.mem.lastIndexOfScalar(u8, s, ':')) |c| s = s[c + 1 ..];
    return std.mem.trim(u8, s, " \t\r\n{}");
}

pub fn parse(a: std.mem.Allocator, xaml_bytes: []const u8) ![]StyleKeyFact {
    var out: std.ArrayListUnmanaged(StyleKeyFact) = .empty;
    var i: usize = 0;
    while (i < xaml_bytes.len) {
        if (i + 4 <= xaml_bytes.len and std.mem.eql(u8, xaml_bytes[i .. i + 4], "<!--")) {
            if (std.mem.indexOfPos(u8, xaml_bytes, i + 4, "-->")) |end| {
                i = end + 3;
                continue;
            }
            break;
        }
        if (i + 6 > xaml_bytes.len or !std.mem.eql(u8, xaml_bytes[i .. i + 6], "<Style")) {
            i += 1;
            continue;
        }
        const after: u8 = if (i + 6 < xaml_bytes.len) xaml_bytes[i + 6] else 0;
        if (after != 0 and !isSpace(after) and after != '>' and after != '/') {
            i += 1;
            continue;
        }

        var j = i + 6;
        var quote: u8 = 0;
        while (j < xaml_bytes.len) : (j += 1) {
            const ch = xaml_bytes[j];
            if (quote != 0) {
                if (ch == quote) quote = 0;
                continue;
            }
            if (ch == '"' or ch == '\'') {
                quote = ch;
                continue;
            }
            if (ch == '>') break;
        }
        const tag_end = @min(j + 1, xaml_bytes.len);
        const tag = xaml_bytes[i..tag_end];

        if (attrValue(tag, "Key")) |key| {
            if (isDefaultStyleKey(key)) {
                const tt = attrValue(tag, "TargetType") orelse "";
                try out.append(a, .{
                    .key = try a.dupe(u8, key),
                    .target_type = try a.dupe(u8, targetShort(tt)),
                });
            }
        }
        i = if (j < xaml_bytes.len) j + 1 else j;
    }
    return out.toOwnedSlice(a);
}

pub fn keySet(a: std.mem.Allocator, facts: []const StyleKeyFact) !std.StringHashMapUnmanaged(void) {
    var set: std.StringHashMapUnmanaged(void) = .empty;
    for (facts) |f| try set.put(a, f.key, {});
    return set;
}

fn parseVersionDigits(v: []const u8) ?[4]u32 {
    var parts = [4]u32{ 0, 0, 0, 0 };
    var it = std.mem.splitScalar(u8, v, '.');
    var idx: usize = 0;
    while (it.next()) |part| {
        if (idx >= 4) return null;
        var n: usize = 0;
        while (n < part.len and std.ascii.isDigit(part[n])) n += 1;
        if (n != part.len) break;
        parts[idx] = std.fmt.parseInt(u32, part[0..n], 10) catch return null;
        idx += 1;
    }
    return parts;
}

fn isPrerelease(v: []const u8) bool {
    return !std.ascii.isDigit(v[v.len - 1]) or std.mem.indexOfScalar(u8, v, '-') != null;
}

fn dist(a: [4]u32, b: [4]u32) u64 {
    var d: u64 = 0;
    for (a, b) |x, y| {
        const diff: u64 = if (x > y) x - y else y - x;
        d += diff;
    }
    return d;
}

fn lessParts(a: [4]u32, b: [4]u32) bool {
    for (a, b) |x, y| {
        if (x != y) return x < y;
    }
    return false;
}

pub fn resolvePath(a: std.mem.Allocator, io: std.Io, explicit: ?[]const u8, pinned: []const u8) Error!Resolved {
    if (explicit) |p| {
        if (p.len != 0 and !std.mem.eql(u8, p, "auto")) {
            return .{ .path = try a.dupe(u8, p), .version = "explicit" };
        }
    }

    const pinned_parts = parseVersionDigits(pinned) orelse .{ 0, 0, 0, 0 };
    var dir = std.Io.Dir.openDirAbsolute(io, NUGET_ROOT, .{ .iterate = true }) catch |e| {
        std.debug.print("style_keys: cannot open nuget root '{s}': {s}\n", .{ NUGET_ROOT, @errorName(e) });
        return error.GenericXamlNotFound;
    };
    defer dir.close(io);

    var best_dist: u64 = std.math.maxInt(u64);
    var best_ver: ?[]const u8 = null;
    var best_parts: [4]u32 = .{ 0, 0, 0, 0 };
    var best_pre = true;
    var it = dir.iterate();
    while (try it.next(io)) |entry| {
        if (entry.kind != .directory) continue;
        const name = try a.dupe(u8, entry.name);
        const parts = parseVersionDigits(name) orelse continue;
        const d = dist(parts, pinned_parts);
        const pre = isPrerelease(name);
        const better = best_ver == null or d < best_dist or (d == best_dist and
            ((!pre and best_pre) or (pre == best_pre and lessParts(parts, best_parts))));
        if (better) {
            best_dist = d;
            best_ver = name;
            best_parts = parts;
            best_pre = pre;
        }
    }
    const ver = best_ver orelse {
        std.debug.print("style_keys: no WinAppSDK version folder under '{s}'\n", .{NUGET_ROOT});
        return error.GenericXamlNotFound;
    };
    const path = try std.fmt.allocPrint(a, "{s}{s}\\{s}", .{ NUGET_ROOT, ver, XAML_REL });
    return .{ .path = path, .version = ver };
}

const fixture =
    \\<ResourceDictionary>
    \\  <!-- <Style x:Key="DefaultCommentedStyle" TargetType="Button"/> -->
    \\  <Style x:Key="DefaultButtonStyle" TargetType="Button">
    \\    <Setter Property="CornerRadius" Value="4"/>
    \\  </Style>
    \\  <Style TargetType="NumberBox">
    \\    <Setter Property="Padding" Value="4"/>
    \\  </Style>
    \\  <Style
    \\     x:Key="DefaultGridViewStyle"
    \\     TargetType="controls:GridView" >
    \\  </Style>
    \\  <Style x:Key='DefaultToolTipStyle' TargetType='ToolTip' />
    \\  <Style x:Key="NotADefaultKey" TargetType="Button" />
    \\  <StyleSetter x:Key="DefaultNotAStyleTag" TargetType="Button" />
    \\</ResourceDictionary>
;

test "parse: explicit keys only, implicit + comments + lookalikes ignored" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const facts = try parse(a, fixture);
    try std.testing.expectEqual(@as(usize, 3), facts.len);
    try std.testing.expectEqualStrings("DefaultButtonStyle", facts[0].key);
    try std.testing.expectEqualStrings("Button", facts[0].target_type);
    try std.testing.expectEqualStrings("DefaultGridViewStyle", facts[1].key);
    try std.testing.expectEqualStrings("GridView", facts[1].target_type);
    try std.testing.expectEqualStrings("DefaultToolTipStyle", facts[2].key);
    try std.testing.expectEqualStrings("ToolTip", facts[2].target_type);
}

test "parse: implicit style never fabricates a key (anti 13-pseudo regression)" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const xaml = "<Style TargetType=\"NumberBox\"><Setter Property=\"Padding\" Value=\"4\"/></Style>";
    const facts = try parse(a, xaml);
    try std.testing.expectEqual(@as(usize, 0), facts.len);
}

test "isDefaultStyleKey boundary cases" {
    try std.testing.expect(isDefaultStyleKey("DefaultButtonStyle"));
    try std.testing.expect(!isDefaultStyleKey("DefaultStyle"));
    try std.testing.expect(!isDefaultStyleKey("DefaultButtonStyles"));
    try std.testing.expect(!isDefaultStyleKey("ButtonStyle"));
    try std.testing.expect(!isDefaultStyleKey("DefaultButton_Style"));
}

test "keySet builds a lookup of all fact keys" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const facts = try parse(a, fixture);
    const set = try keySet(a, facts);
    try std.testing.expect(set.contains("DefaultButtonStyle"));
    try std.testing.expect(set.contains("DefaultGridViewStyle"));
    try std.testing.expect(!set.contains("DefaultScrollViewerStyle"));
}

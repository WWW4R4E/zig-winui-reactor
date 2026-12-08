const std = @import("std");

const ir = @import("ir.zig");

pub const AppBarKind = enum(i32) {
    button = 0,
    separator = 1,
    toggle = 2,
};

pub fn parseKind(raw: i32) error{InvalidKind}!AppBarKind {
    if (raw < 0 or raw > @as(i32, @backingInt(AppBarKind.toggle)))
        return error.InvalidKind;
    return @fromBackingInt(@intCast(raw));
}

pub fn isCommandTarget(name: []const u8) bool {
    return std.mem.eql(u8, name, "CommandBar") or
        std.mem.eql(u8, name, "CommandBarFlyout");
}

pub fn plan(spec: ir.MenuItemSpec) ?AppBarKind {
    return switch (spec.kind) {
        .plain => .button,
        .separator => .separator,
        .toggle => .toggle,
        .radio, .submenu, .split => null,
    };
}

pub fn forEachVector(specs: []const ir.MenuItemSpec, secondary: bool, ctx: *anyopaque, visit: *const fn (*anyopaque, ir.MenuItemSpec) anyerror!void) anyerror!void {
    for (specs) |s| {
        if (s.is_secondary != secondary) continue;
        try visit(ctx, s);
    }
}

pub fn buildCommandBarXaml(a: std.mem.Allocator, specs: []const ir.MenuItemSpec, is_flyout: bool) ![]u8 {
    var out: std.ArrayListUnmanaged(u8) = .empty;
    errdefer out.deinit(a);
    const root: []const u8 = if (is_flyout) "CommandBarFlyout" else "CommandBar";
    try out.appendSlice(a, "<");
    try out.appendSlice(a, root);
    try out.appendSlice(a, " xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation' xmlns:x='http://schemas.microsoft.com/winfx/2006/xaml'>");
    var name_counter: usize = 0;
    try appendCommandVector(a, &out, root, specs, false, &name_counter);
    try appendCommandVector(a, &out, root, specs, true, &name_counter);
    try out.appendSlice(a, "</");
    try out.appendSlice(a, root);
    try out.appendSlice(a, ">");
    return out.toOwnedSlice(a);
}

fn appendCommandVector(a: std.mem.Allocator, out: *std.ArrayListUnmanaged(u8), root: []const u8, specs: []const ir.MenuItemSpec, secondary: bool, name_counter: *usize) !void {
    var has_any = false;
    for (specs) |s| {
        if (s.is_secondary == secondary) {
            has_any = true;
            break;
        }
    }
    if (!has_any) return;
    try out.appendSlice(a, "<");
    try out.appendSlice(a, root);
    try out.appendSlice(a, ".");
    try out.appendSlice(a, if (secondary) "SecondaryCommands" else "PrimaryCommands");
    try out.appendSlice(a, ">");
    for (specs) |s| {
        if (s.is_secondary != secondary) continue;
        try appendAppBarItem(a, out, s, name_counter);
    }
    try out.appendSlice(a, "</");
    try out.appendSlice(a, root);
    try out.appendSlice(a, ".");
    try out.appendSlice(a, if (secondary) "SecondaryCommands" else "PrimaryCommands");
    try out.appendSlice(a, ">");
}

fn appendAppBarItem(a: std.mem.Allocator, out: *std.ArrayListUnmanaged(u8), spec: ir.MenuItemSpec, name_counter: *usize) !void {
    var nbuf: [32]u8 = undefined;
    const name_attr = std.fmt.bufPrint(&nbuf, " x:Name='cmd{d}'", .{name_counter.*}) catch unreachable;
    name_counter.* += 1;
    switch (plan(spec) orelse .separator) {
        .separator => {
            try out.appendSlice(a, "<AppBarSeparator");
            try out.appendSlice(a, name_attr);
            try out.appendSlice(a, "/>");
        },
        .toggle => {
            try out.appendSlice(a, "<AppBarToggleButton Label=\"");
            try escapeXmlAttr(a, out, spec.text);
            try out.appendSlice(a, "\"");
            try out.appendSlice(a, name_attr);
            if (spec.is_checked) try out.appendSlice(a, " IsChecked=\"True\"");
            try out.appendSlice(a, "/>");
        },
        .button => {
            const glyph: ?[]const u8 = if (spec.glyph) |g|
                (if (g.len != 0) g else null)
            else if (spec.icon.value.len != 0) spec.icon.value else null;
            try out.appendSlice(a, "<AppBarButton Label=\"");
            try escapeXmlAttr(a, out, spec.text);
            try out.appendSlice(a, "\"");
            try out.appendSlice(a, name_attr);
            if (glyph) |g| {
                try out.appendSlice(a, "><AppBarButton.Icon><FontIcon Glyph=\"");
                try escapeXmlAttr(a, out, g);
                try out.appendSlice(a, "\"/></AppBarButton.Icon></AppBarButton>");
            } else {
                try out.appendSlice(a, "/>");
            }
        },
    }
}

fn escapeXmlAttr(a: std.mem.Allocator, out: *std.ArrayListUnmanaged(u8), text: []const u8) !void {
    for (text) |ch| {
        switch (ch) {
            '&' => try out.appendSlice(a, "&amp;"),
            '<' => try out.appendSlice(a, "&lt;"),
            '>' => try out.appendSlice(a, "&gt;"),
            '"' => try out.appendSlice(a, "&quot;"),
            '\'' => try out.appendSlice(a, "&apos;"),
            else => try out.append(a, ch),
        }
    }
}

pub fn deepCopy(a: std.mem.Allocator, specs: []const ir.MenuItemSpec) ![]ir.MenuItemSpec {
    const out = try a.alloc(ir.MenuItemSpec, specs.len);
    errdefer a.free(out);
    for (specs, 0..) |s, i| {
        out[i] = s;
        out[i].text = try a.dupe(u8, s.text);
        if (s.glyph) |g| out[i].glyph = try a.dupe(u8, g);
        out[i].group_name = try a.dupe(u8, s.group_name);
        if (s.icon.value.len != 0) out[i].icon.value = try a.dupe(u8, s.icon.value);
        if (s.children.len != 0) out[i].children = try deepCopy(a, s.children);
    }
    return out;
}

pub fn freeCopy(a: std.mem.Allocator, specs: []ir.MenuItemSpec) void {
    for (specs) |s| {
        a.free(s.text);
        if (s.glyph) |g| a.free(g);
        a.free(s.group_name);
        if (s.icon.value.len != 0) a.free(s.icon.value);
        if (s.children.len != 0) freeCopy(a, @constCast(s.children));
    }
    a.free(specs);
}

pub const Gate = struct {
    ready: bool = false,
    flushed: bool = false,

    pub fn mustDefer(self: *const Gate) bool {
        return !self.ready;
    }

    pub fn markReady(self: *Gate) void {
        self.ready = true;
    }

    pub fn flush(self: *Gate, specs: []const ir.MenuItemSpec, ctx: *anyopaque, writer: *const fn (*anyopaque, []const ir.MenuItemSpec) anyerror!void) !bool {
        if (!self.ready) return false;
        try writer(ctx, specs);
        self.flushed = true;
        return true;
    }
};

test "W7: parseKind rejects out-of-range native item tags (negative case)" {
    try std.testing.expectError(error.InvalidKind, parseKind(-1));
    try std.testing.expectError(error.InvalidKind, parseKind(3));
    try std.testing.expectEqual(AppBarKind.button, try parseKind(0));
    try std.testing.expectEqual(AppBarKind.separator, try parseKind(1));
    try std.testing.expectEqual(AppBarKind.toggle, try parseKind(2));
}

test "W7: non-command targets soft-skip (negative case)" {
    try std.testing.expect(isCommandTarget("CommandBar"));
    try std.testing.expect(isCommandTarget("CommandBarFlyout"));
    try std.testing.expect(!isCommandTarget("Button"));
    try std.testing.expect(!isCommandTarget("MenuFlyout"));
    try std.testing.expect(!isCommandTarget("MenuBarItem"));
    try std.testing.expect(!isCommandTarget(""));
}

test "W7: unsupported menu kinds fall back to a separator before any COM call (negative case)" {
    try std.testing.expectEqual(AppBarKind.button, plan(.{ .text = "Add" }).?);
    try std.testing.expectEqual(AppBarKind.separator, plan(.{ .text = "—", .kind = .separator }).?);
    try std.testing.expectEqual(AppBarKind.toggle, plan(.{ .text = "Shuffle", .kind = .toggle }).?);
    try std.testing.expect(plan(.{ .text = "x", .kind = .radio }) == null);
    try std.testing.expect(plan(.{ .text = "x", .kind = .submenu }) == null);
    try std.testing.expect(plan(.{ .text = "x", .kind = .split }) == null);
}

test "W7: gate refuses pre-Loaded writes (negative case)" {
    const writes = try std.testing.allocator.create(usize);
    defer std.testing.allocator.destroy(writes);
    writes.* = 0;
    const Writer = struct {
        fn count(p: *anyopaque, _: []const ir.MenuItemSpec) anyerror!void {
            const n: *usize = @ptrCast(@alignCast(p));
            n.* += 1;
        }
    };
    const specs = [_]ir.MenuItemSpec{.{ .text = "Add" }};
    var gate = Gate{};
    try std.testing.expect(!try gate.flush(&specs, writes, Writer.count));
    try std.testing.expectEqual(@as(usize, 0), writes.*);
    try std.testing.expect(gate.mustDefer());

    gate.markReady();
    try std.testing.expect(try gate.flush(&specs, writes, Writer.count));
    try std.testing.expectEqual(@as(usize, 1), writes.*);
    try std.testing.expect(gate.flushed);
}

test "W7: primary/secondary partition filters by is_secondary" {
    const specs = [_]ir.MenuItemSpec{
        .{ .text = "Add" },
        .{ .text = "Settings", .is_secondary = true },
        .{ .text = "Share" },
    };
    var primary: usize = 0;
    var secondary: usize = 0;
    const PC = struct {
        fn p(c: *anyopaque, _: ir.MenuItemSpec) anyerror!void {
            const n: *usize = @ptrCast(@alignCast(c));
            n.* += 1;
        }
    };
    try forEachVector(&specs, false, &primary, PC.p);
    try forEachVector(&specs, true, &secondary, PC.p);
    try std.testing.expectEqual(@as(usize, 2), primary);
    try std.testing.expectEqual(@as(usize, 1), secondary);
}

test "#285 r19: declarative XAML puts items in the right command collections" {
    const specs = [_]ir.MenuItemSpec{
        .{ .text = "Attach Camera", .glyph = "\u{E12D}" },
        .{ .text = "", .kind = .separator },
        .{ .text = "Shuffle", .kind = .toggle, .is_checked = true },
        .{ .text = "Settings", .is_secondary = true },
    };
    const xml = try buildCommandBarXaml(std.testing.allocator, &specs, false);
    defer std.testing.allocator.free(xml);
    try std.testing.expect(std.mem.startsWith(u8, xml, "<CommandBar xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation' xmlns:x='http://schemas.microsoft.com/winfx/2006/xaml'>"));
    try std.testing.expect(std.mem.indexOf(u8, xml, "<CommandBar.PrimaryCommands>") != null);
    try std.testing.expect(std.mem.indexOf(u8, xml, "<AppBarButton Label=\"Attach Camera\" x:Name='cmd0'><AppBarButton.Icon><FontIcon Glyph=\"\u{E12D}\"/></AppBarButton.Icon></AppBarButton>") != null);
    try std.testing.expect(std.mem.indexOf(u8, xml, "<AppBarSeparator x:Name='cmd1'/>") != null);
    try std.testing.expect(std.mem.indexOf(u8, xml, "<CommandBar.SecondaryCommands>") != null);
    try std.testing.expect(std.mem.indexOf(u8, xml, "<AppBarToggleButton Label=\"Shuffle\" x:Name='cmd2' IsChecked=\"True\"/>") != null);
    try std.testing.expect(std.mem.indexOf(u8, xml, "<AppBarButton Label=\"Settings\" x:Name='cmd3'/>") != null);
    const sec = std.mem.indexOf(u8, xml, "<CommandBar.SecondaryCommands>").?;
    try std.testing.expect(std.mem.indexOf(u8, xml[sec..], "Attach Camera") == null);

    const flyout = try buildCommandBarXaml(std.testing.allocator, &specs, true);
    defer std.testing.allocator.free(flyout);
    try std.testing.expect(std.mem.startsWith(u8, flyout, "<CommandBarFlyout xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation' xmlns:x='http://schemas.microsoft.com/winfx/2006/xaml'>"));
    try std.testing.expect(std.mem.indexOf(u8, flyout, "<CommandBarFlyout.PrimaryCommands>") != null);
}

test "#285 r19: buildCommandBarXaml XML-escapes attribute text" {
    const specs = [_]ir.MenuItemSpec{.{ .text = "A&B <x> \"q\" 's'" }};
    const xml = try buildCommandBarXaml(std.testing.allocator, &specs, false);
    defer std.testing.allocator.free(xml);
    try std.testing.expect(std.mem.indexOf(u8, xml, "A&amp;B &lt;x&gt; &quot;q&quot; &apos;s&apos;") != null);
    try std.testing.expect(std.mem.indexOf(u8, xml, "<x>") == null);
}

test "#285 r19: empty spec list emits no property elements" {
    const xml = try buildCommandBarXaml(std.testing.allocator, &.{}, false);
    defer std.testing.allocator.free(xml);
    try std.testing.expectEqualStrings("<CommandBar xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation' xmlns:x='http://schemas.microsoft.com/winfx/2006/xaml'></CommandBar>", xml);
}

test "W7: deepCopy snapshots strings and nested children, freeCopy balances" {
    const kids = [_]ir.MenuItemSpec{.{ .text = "Child" }};
    const src = [_]ir.MenuItemSpec{.{
        .text = "New",
        .glyph = "\u{E714}",
        .group_name = "Group",
        .icon = .{ .kind = .symbol, .value = "Save" },
        .children = &kids,
    }};
    const copy = try deepCopy(std.testing.allocator, &src);
    defer freeCopy(std.testing.allocator, copy);
    try std.testing.expectEqualStrings("New", copy[0].text);
    try std.testing.expectEqualStrings("\u{E714}", copy[0].glyph.?);
    try std.testing.expectEqualStrings("Group", copy[0].group_name);
    try std.testing.expectEqualStrings("Save", copy[0].icon.value);
    try std.testing.expectEqual(@as(usize, 1), copy[0].children.len);
    try std.testing.expectEqualStrings("Child", copy[0].children[0].text);
    var mutable_src = src;
    mutable_src[0].text = "Changed";
    mutable_src[0].children = &.{};
    try std.testing.expectEqualStrings("New", copy[0].text);
    try std.testing.expectEqual(@as(usize, 1), copy[0].children.len);
}

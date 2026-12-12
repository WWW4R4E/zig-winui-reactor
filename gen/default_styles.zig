const std = @import("std");

pub const RUNTIME_MISSING_DEFAULT_STYLE_KEYS = [_][]const u8{
    "DefaultColorPickerStyle",
    "DefaultDropDownButtonStyle",
    "DefaultMenuBarStyle",
    "DefaultRadioButtonsStyle",
    "DefaultSelectorBarStyle",
    "DefaultSwipeControlStyle",
    "DefaultTabViewStyle",
    "DefaultTitleBarStyle",
};

const root_open = "<ResourceDictionary xmlns:x=\"http://schemas.microsoft.com/winfx/2006/xaml\" xmlns:controls=\"using:Microsoft.UI.Xaml.Controls\" xmlns:primitives=\"using:Microsoft.UI.Xaml.Controls.Primitives\" xmlns:animatedvisuals=\"using:Microsoft.UI.Xaml.Controls.AnimatedVisuals\" xmlns:media=\"using:Microsoft.UI.Xaml.Media\" xmlns=\"http://schemas.microsoft.com/winfx/2006/xaml/presentation\">\n";
const root_close = "</ResourceDictionary>\n";

fn openTagEnd(text: []const u8, open: usize) ?usize {
    const gt = std.mem.indexOfPos(u8, text, open, ">") orelse return null;
    var i = gt;
    while (i > open and (text[i - 1] == ' ' or text[i - 1] == '\t' or text[i - 1] == '\r' or text[i - 1] == '\n')) i -= 1;
    return if (i > open and text[i - 1] == '/') null else gt + 1;
}

fn findStyleEnd(text: []const u8, start: usize) ?usize {
    var depth: usize = 0;
    var pos = start;
    while (pos < text.len) {
        const open_rel = std.mem.indexOfPos(u8, text, pos, "<Style");
        const close_rel = std.mem.indexOfPos(u8, text, pos, "</Style>");
        if (close_rel == null) return null;
        if (open_rel != null and open_rel.? < close_rel.?) {
            const open = open_rel.?;
            if (openTagEnd(text, open)) |after| {
                depth += 1;
                pos = after;
            } else {
                pos = (std.mem.indexOfPos(u8, text, open, ">") orelse return null) + 1;
            }
            continue;
        }
        if (depth == 0) return null;
        depth -= 1;
        pos = close_rel.? + "</Style>".len;
        if (depth == 0) return pos;
    }
    return null;
}

pub fn extract(a: std.mem.Allocator, xaml: []const u8, keys: []const []const u8) ![]u8 {
    var out: std.ArrayListUnmanaged(u8) = .empty;
    errdefer out.deinit(a);
    try out.appendSlice(a, root_open);
    for (keys) |key| {
        const needle = try std.fmt.allocPrint(a, "<Style x:Key=\"{s}\"", .{key});
        defer a.free(needle);
        const start = std.mem.indexOf(u8, xaml, needle) orelse return error.StyleKeyNotFound;
        const end = findStyleEnd(xaml, start) orelse return error.StyleUnterminated;
        try out.appendSlice(a, xaml[start..end]);
        try out.append(a, '\n');
    }
    try out.appendSlice(a, root_close);
    return out.toOwnedSlice(a);
}

test "extract wraps keyed styles in a ResourceDictionary" {
    const a = std.testing.allocator;
    const src =
        \\<ResourceDictionary>
        \\  <Style x:Key="DefaultFooStyle" TargetType="controls:Foo"><Setter Property="Background" Value="Red"/></Style>
        \\  <Style TargetType="controls:Bar"/>
        \\</ResourceDictionary>
        \\
    ;
    const out = try extract(a, src, &.{"DefaultFooStyle"});
    defer a.free(out);
    try std.testing.expect(std.mem.indexOf(u8, out, "<Style x:Key=\"DefaultFooStyle\"") != null);
    try std.testing.expect(std.mem.indexOf(u8, out, "controls:Bar") == null);
    try std.testing.expect(std.mem.startsWith(u8, out, "<ResourceDictionary xmlns:x="));
}

test "extract handles nested Style inside a template" {
    const a = std.testing.allocator;
    const src =
        \\<Style x:Key="DefaultFooStyle" TargetType="controls:Foo">
        \\  <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="controls:Foo">
        \\    <ControlTemplate.Resources><Style x:Key="Inner" TargetType="controls:Foo"/></ControlTemplate.Resources>
        \\  </ControlTemplate></Setter.Value></Setter>
        \\</Style>
        \\<Style TargetType="controls:Other"/>
        \\
    ;
    const out = try extract(a, src, &.{"DefaultFooStyle"});
    defer a.free(out);
    try std.testing.expect(std.mem.indexOf(u8, out, "Inner") != null);
    try std.testing.expect(std.mem.indexOf(u8, out, "controls:Other") == null);
}

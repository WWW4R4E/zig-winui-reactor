const std = @import("std");

const gen_full = @import("generated_viewctx_full.zig");
pub const TextConfig = gen_full.TextFullConfig;
pub const ButtonFullConfig = gen_full.ButtonFullConfig;
pub const TextBoxFullConfig = gen_full.TextBoxFullConfig;
pub const CheckBoxFullConfig = gen_full.CheckBoxFullConfig;
pub const ToggleSwitchFullConfig = gen_full.ToggleSwitchFullConfig;
pub const RadioButtonFullConfig = gen_full.RadioButtonFullConfig;
pub const SliderFullConfig = gen_full.SliderFullConfig;
pub const GridFullConfig = gen_full.GridFullConfig;
pub const ImageFullConfig = gen_full.ImageFullConfig;
pub const ListViewFullConfig = gen_full.ListViewFullConfig;
const ir = @import("ir.zig");
const view_mod = @import("view.zig");
const View = view_mod.View;
const Key = view_mod.Key;
const Action = view_mod.Action;
const TextWrapping = view_mod.TextWrapping;

pub const Click = struct {
    key: Key = null,
    action: ?Action = null,
};

pub fn text(value: []const u8) View {
    return .{ .text = .{ .value = value } };
}

pub fn textFull(cfg: TextConfig) View {
    return .{ .text = .{
        .key = cfg.key,
        .value = cfg.value,
        .on_is_text_trimmed_changed = cfg.on_is_text_trimmed_changed,
        .style = gen_full.fillTextStyle(cfg),
    } };
}

pub fn foreign(xaml: []const u8) View {
    return .{ .foreign = .{ .xaml = xaml } };
}

pub fn foreignClass(class_name: []const u8) View {
    return .{ .foreign = .{ .class_name = class_name } };
}

pub fn button(content: *const View, click: ?Click) View {
    return .{ .button = .{
        .content = content,
        .on_click = if (click) |c| c.action else null,
    } };
}

pub fn buttonFull(content: *const View, cfg: ButtonFullConfig) View {
    return .{ .button = .{
        .key = cfg.key,
        .content = content,
        .on_click = if (cfg.on_click) |c| c.action else null,
        .style = gen_full.fillButtonStyle(cfg),
    } };
}

pub fn buttonWithFlyout(content: *const View, flyout: *const View, click: ?Click) View {
    return .{ .button = .{
        .content = content,
        .flyout = flyout,
        .on_click = if (click) |c| c.action else null,
    } };
}

pub fn textBox(value: []const u8, on_text_changed: ?Click) View {
    return .{ .text_box = .{
        .text = value,
        .on_text_changed = if (on_text_changed) |c| c.action else null,
    } };
}

pub const TextBoxConfig = struct {
    key: Key = null,
    text: []const u8 = "",
    on_text_changed: ?Click = null,
    accepts_return: ?bool = null,
    text_wrapping: ?TextWrapping = null,
    max_length: ?i32 = null,
    header: ?[]const u8 = null,
};

pub fn textBoxConfig(cfg: TextBoxConfig) View {
    return .{ .text_box = .{
        .key = cfg.key,
        .text = cfg.text,
        .on_text_changed = if (cfg.on_text_changed) |c| c.action else null,
        .accepts_return = cfg.accepts_return,
        .text_wrapping = cfg.text_wrapping,
        .max_length = cfg.max_length,
        .header = cfg.header,
    } };
}

pub fn textBoxFull(cfg: TextBoxFullConfig) View {
    return .{
        .text_box = .{
            .key = cfg.key,
            .text = cfg.value,
            .on_text_changed = if (cfg.on_text_changed) |c| c.action else null,
            .accepts_return = cfg.accepts_return,
            .text_wrapping = cfg.text_wrapping,
            .max_length = cfg.max_length,
            .header = cfg.header,
            .style = gen_full.fillTextBoxStyle(cfg),
        },
    };
}

pub fn checkBox(content: *const View, on_checked: ?Click, on_unchecked: ?Click) View {
    return .{ .check_box = .{
        .content = content,
        .on_checked = if (on_checked) |c| c.action else null,
        .on_unchecked = if (on_unchecked) |c| c.action else null,
    } };
}

pub fn checkBoxFull(content: *const View, cfg: CheckBoxFullConfig) View {
    return .{ .check_box = .{
        .key = cfg.key,
        .content = content,
        .on_checked = if (cfg.on_checked) |c| c.action else null,
        .on_unchecked = if (cfg.on_unchecked) |c| c.action else null,
        .on_indeterminate = if (cfg.on_indeterminate) |c| c.action else null,
        .style = gen_full.fillCheckBoxStyle(cfg),
    } };
}

pub fn toggleSwitch(on_toggled: ?Click) View {
    return .{ .toggle_switch = .{
        .on_toggled = if (on_toggled) |c| c.action else null,
    } };
}

pub fn toggleSwitchWith(on_toggled: ?Click, cfg: view_mod.ToggleSwitchConfig) View {
    return .{ .toggle_switch = .{
        .on_toggled = if (on_toggled) |c| c.action else null,
        .header = cfg.header,
        .on_content = cfg.on_content,
        .off_content = cfg.off_content,
    } };
}

pub fn toggleSwitchFull(cfg: ToggleSwitchFullConfig) View {
    return .{ .toggle_switch = .{
        .key = cfg.key,
        .on_toggled = if (cfg.on_toggled) |c| c.action else null,
        .header = cfg.header,
        .on_content = cfg.on_content,
        .off_content = cfg.off_content,
        .style = gen_full.fillToggleSwitchStyle(cfg),
    } };
}

pub fn radioButton(content: *const View, on_checked: ?Click, on_unchecked: ?Click) View {
    return .{ .radio_button = .{
        .content = content,
        .on_checked = if (on_checked) |c| c.action else null,
        .on_unchecked = if (on_unchecked) |c| c.action else null,
    } };
}

pub fn radioButtonFull(content: *const View, cfg: RadioButtonFullConfig) View {
    return .{ .radio_button = .{
        .key = cfg.key,
        .content = content,
        .on_checked = if (cfg.on_checked) |c| c.action else null,
        .on_unchecked = if (cfg.on_unchecked) |c| c.action else null,
        .style = gen_full.fillRadioButtonStyle(cfg),
    } };
}

pub fn slider(on_value_changed: ?Click) View {
    return .{ .slider = .{
        .on_value_changed = if (on_value_changed) |c| c.action else null,
    } };
}

pub fn sliderFull(cfg: SliderFullConfig) View {
    var style = gen_full.fillSliderStyle(cfg);
    if (cfg.header) |h| style.header = h;
    return .{ .slider = .{
        .key = cfg.key,
        .on_value_changed = if (cfg.on_value_changed) |c| c.action else null,
        .style = style,
    } };
}

pub fn grid(rows: []const view_mod.GridLength, columns: []const view_mod.GridLength, children: []const View) View {
    return .{ .grid = .{
        .rows = rows,
        .columns = columns,
        .children = children,
        .style = .{ .h_align = .stretch, .v_align = .stretch },
    } };
}

pub fn gridTemplate(comptime rows: []const u8, comptime columns: []const u8, children: []const View) View {
    return grid(view_mod.gridTracks(rows), view_mod.gridTracks(columns), children);
}

pub fn gridFull(rows: []const view_mod.GridLength, columns: []const view_mod.GridLength, children: []const View, cfg: GridFullConfig) View {
    var style = gen_full.fillGridStyle(cfg);
    if (style.h_align == null) style.h_align = .stretch;
    if (style.v_align == null) style.v_align = .stretch;
    return .{ .grid = .{
        .key = cfg.key,
        .rows = rows,
        .columns = columns,
        .children = children,
        .style = style,
    } };
}

pub fn scrollViewer(child: *const View) View {
    return .{ .scroll_viewer = .{ .child = child } };
}

pub const ScrollViewerFullConfig = struct {
    key: Key = null,
    scroll_horizontal_bar: ?view_mod.ScrollBarVisibility = null,
    scroll_vertical_bar: ?view_mod.ScrollBarVisibility = null,
    is_vertical_scroll_chaining_enabled: ?bool = null,
    scroll_horizontal_mode: ?view_mod.ScrollMode = null,
    scroll_vertical_mode: ?view_mod.ScrollMode = null,
    zoom_mode: ?view_mod.ZoomMode = null,
    background: ?view_mod.Brush = null,
    border_brush: ?view_mod.Brush = null,
    padding: ?view_mod.Four = null,
    margin: ?view_mod.Four = null,
    h_align: ?view_mod.HAlign = null,
    v_align: ?view_mod.VAlign = null,
    opacity: ?f64 = null,
    on_view_changed: ?Action = null,
    on_view_changed_intermediate: ?Action = null,
    on_manipulation_completed: ?Action = null,
};

pub fn scrollViewerFull(child: *const View, cfg: ScrollViewerFullConfig) View {
    return .{ .scroll_viewer = .{
        .key = cfg.key,
        .child = child,
        .style = gen_full.fillScrollViewerStyle(.{
            .key = cfg.key,
            .scroll_horizontal_bar = cfg.scroll_horizontal_bar,
            .scroll_vertical_bar = cfg.scroll_vertical_bar,
            .is_vertical_scroll_chaining_enabled = cfg.is_vertical_scroll_chaining_enabled,
            .scroll_horizontal_mode = cfg.scroll_horizontal_mode,
            .scroll_vertical_mode = cfg.scroll_vertical_mode,
            .zoom_mode = cfg.zoom_mode,
            .background = cfg.background,
            .border_brush = cfg.border_brush,
            .padding = cfg.padding,
            .margin = cfg.margin,
            .h_align = cfg.h_align,
            .v_align = cfg.v_align,
            .opacity = cfg.opacity,
        }),
        .on_view_changed = cfg.on_view_changed,
        .on_view_changed_intermediate = cfg.on_view_changed_intermediate,
        .on_manipulation_completed = cfg.on_manipulation_completed,
    } };
}

pub fn comboBox(items: []const []const u8, on_selection_changed: ?Click) View {
    return .{ .combo_box = .{
        .items = items,
        .on_selection_changed = if (on_selection_changed) |c| c.action else null,
    } };
}

pub fn comboBoxWith(items: []const []const u8, on_selection_changed: ?Click, cfg: view_mod.ComboBoxConfig) View {
    return .{ .combo_box = .{
        .items = items,
        .on_selection_changed = if (on_selection_changed) |c| c.action else null,
        .on_text_submitted = cfg.on_text_submitted,
        .header = cfg.header,
        .placeholder_text = cfg.placeholder_text,
        .is_editable = cfg.is_editable,
        .display_member_path = cfg.display_member_path,
        .selected_value_path = cfg.selected_value_path,
    } };
}

pub fn comboBoxWithCells(
    items: []const []const u8,
    builder: ir.CellBuildRef,
    on_selection_changed: ?Click,
    cfg: view_mod.ComboBoxConfig,
) View {
    return .{ .combo_box = .{
        .items = items,
        .builder = builder,
        .on_selection_changed = if (on_selection_changed) |c| c.action else null,
        .on_text_submitted = cfg.on_text_submitted,
        .header = cfg.header,
        .placeholder_text = cfg.placeholder_text,
        .is_editable = cfg.is_editable,
        .display_member_path = cfg.display_member_path,
        .selected_value_path = cfg.selected_value_path,
    } };
}

pub fn image(source: []const u8) View {
    return .{ .image = .{ .source = source } };
}

pub fn imageFull(cfg: ImageFullConfig) View {
    return .{ .image = .{
        .key = cfg.key,
        .source = cfg.source,
        .style = gen_full.fillImageStyle(cfg),
    } };
}

pub fn listView(items: []const []const u8) View {
    return .{ .list_view = .{ .items = items } };
}

pub fn listViewFull(items: []const []const u8, cfg: ListViewFullConfig) View {
    return .{ .list_view = .{
        .key = cfg.key,
        .items = items,
        .items_panel = cfg.items_panel,
        .groups = cfg.group_items,
        .group_header_builder = cfg.group_header_builder,
        .sticky_group_headers = cfg.sticky_group_headers,
        .items_updating_scroll_mode = cfg.items_updating_scroll_mode,
        .item_container_style = cfg.item_container_style,
        .style = gen_full.fillListViewStyle(cfg),
    } };
}

pub fn itemsRepeater(items: []const []const u8) View {
    return .{ .items_repeater = .{ .items = items } };
}

pub fn forEach(comptime Item: type, items: []const Item, comptime build: fn (*const Item, std.mem.Allocator) anyerror!View, arena: std.mem.Allocator) []const View {
    const views = arena.alloc(View, items.len) catch return &.{};
    var i: usize = 0;
    for (items) |*item| {
        views[i] = build(item, arena) catch .{ .empty = {} };
        i += 1;
    }
    return views;
}

pub fn filterEmpty(children: []const View, out: []View) []View {
    var n: usize = 0;
    for (children) |c| {
        if (c == .empty) continue;
        out[n] = c;
        n += 1;
    }
    return out[0..n];
}

pub fn when(cond: bool, v: View) View {
    return if (cond) v else .{ .empty = {} };
}

pub fn generated(comptime N: usize, descriptor: usize, props: *const [N]view_mod.GeneratedProp) View {
    return .{ .generated = .{ .descriptor = descriptor, .props = props } };
}

pub fn generatedWithChildren(
    comptime NP: usize,
    comptime NC: usize,
    descriptor: usize,
    props: *const [NP]view_mod.GeneratedProp,
    children: *const [NC]view_mod.GeneratedChild,
) View {
    return .{ .generated = .{ .descriptor = descriptor, .props = props, .children = children } };
}

pub fn textCell(_: *anyopaque, index: i32, row_text: []const u8, arena: std.mem.Allocator) anyerror!View {
    const label = if (index >= 0)
        try std.fmt.allocPrint(arena, "#{d}  {s}", .{ index + 1, row_text })
    else
        try arena.dupe(u8, row_text);
    const palette = [_]u32{ 0xFF60CDFF, 0xFF7EE787, 0xFFFFD866, 0xFFFF9E9E };
    const color = palette[@intCast(@mod(index, @as(i32, @intCast(palette.len))))];
    return text(label).styled(.{ .foreground = .{ .solid = color }, .font_size = 15 });
}

pub fn fontIconCell(_: *anyopaque, _: i32, row_text: []const u8, arena: std.mem.Allocator) anyerror!View {
    const bar = std.mem.indexOfScalar(u8, row_text, '|');
    const glyph = if (bar) |b| row_text[0..b] else row_text;
    const name = if (bar) |b| row_text[b + 1 ..] else row_text;
    const glyph_owned = try arena.dupe(u8, glyph);
    const name_owned = try arena.dupe(u8, name);

    const icon_props = try arena.create([2]view_mod.GeneratedProp);
    icon_props.* = .{
        .{ .slot = 0, .value = .{ .text = glyph_owned } },
        .{ .slot = 1, .value = .{ .number = 28 } },
    };
    const icon = generated(2, @import("generated_controls.zig").Desc.font_icon, icon_props).styled(.{
        .foreground = .{ .theme = view_mod.Theme.primary_text },
        .h_align = .center,
    });
    const label = text(name_owned).styled(.{
        .font_size = 11,
        .foreground = .{ .theme = view_mod.Theme.secondary_text },
        .h_align = .center,
        .text_trimming = .character_ellipsis,
        .max_lines = 1,
        .width = 88,
    });

    const panel_props = try arena.create([2]view_mod.GeneratedProp);
    panel_props.* = .{
        .{ .slot = 0, .value = .{ .number = 8 } },
        .{ .slot = 1, .value = .{ .flag = 0 } },
    };
    const kids = try arena.create([2]View);
    kids.* = .{ icon, label };
    const child = try arena.create([1]view_mod.GeneratedChild);
    child.* = .{.{ .slot = 0, .views = kids }};
    return generatedWithChildren(2, 1, @import("generated_controls.zig").Desc.stack_panel, panel_props, child).styled(.{
        .width = 96,
        .height = 96,
        .background = .{ .theme = view_mod.Theme.card_background },
        .border_thickness = .{ 1, 1, 1, 1 },
        .border_brush = .{ .theme = view_mod.Theme.card_stroke },
        .corner_radius = .{ 4, 4, 4, 4 },
        .padding = .{ 8, 8, 8, 8 },
        .v_align = .top,
    });
}

pub fn fontIconCellRebind(
    _: *anyopaque,
    tree: *view_mod.View,
    _: i32,
    row_text: []const u8,
    arena: std.mem.Allocator,
) anyerror!void {
    const bar = std.mem.indexOfScalar(u8, row_text, '|');
    const glyph = if (bar) |b| row_text[0..b] else row_text;
    const name = if (bar) |b| row_text[b + 1 ..] else row_text;
    const glyph_owned = try arena.dupe(u8, glyph);
    const name_owned = try arena.dupe(u8, name);

    if (tree.* != .generated) return error.TemplateShapeMismatch;
    const children = @constCast(tree.generated.children);
    if (children.len == 0 or children[0].views.len < 2) return error.TemplateShapeMismatch;
    const views = @constCast(children[0].views);
    const icon = &views[0];
    const label = &views[1];
    if (icon.* != .generated or label.* != .text) return error.TemplateShapeMismatch;
    const props = @constCast(icon.generated.props);
    if (props.len == 0) return error.TemplateShapeMismatch;
    props[0].value = .{ .text = glyph_owned };
    label.text.value = name_owned;
}

test "fontIconCellRebind updates glyph and label in place" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var dummy: u8 = 0;
    const ctx: *anyopaque = @ptrCast(&dummy);
    var tree = try fontIconCell(ctx, 0, "\u{E701}|Wi-Fi", arena.allocator());
    try fontIconCellRebind(ctx, &tree, 1, "\u{E702}|Bluetooth", arena.allocator());

    const children = @constCast(tree.generated.children);
    const views = @constCast(children[0].views);
    const icon_props = @constCast(views[0].generated.props);
    try std.testing.expectEqualStrings("\u{E702}", icon_props[0].value.text);
    try std.testing.expectEqualStrings("Bluetooth", views[1].text.value);
}

test "factories produce the expected View kinds" {
    const t = text("hi");
    try std.testing.expect(t == .text);
    try std.testing.expectEqualStrings("hi", t.text.value);

    const plus = text("+");
    const b = button(&plus, null);
    try std.testing.expect(b == .button);
    try std.testing.expectEqualStrings("+", b.button.content.text.value);

    const kids = [_]View{ t, b };
    const g = generatedWithChildren(2, 1, @import("generated_controls.zig").Desc.stack_panel, &.{
        .{ .slot = 0, .value = .{ .number = 12 } },
        .{ .slot = 1, .value = .{ .flag = 0 } },
    }, &.{.{ .slot = 0, .views = &kids }});
    try std.testing.expect(g == .generated);
    try std.testing.expectEqual(@import("generated_controls.zig").Desc.stack_panel, g.generated.descriptor);
    try std.testing.expectEqual(@as(usize, 2), g.generated.props.len);
    try std.testing.expectEqual(@as(usize, 2), g.generated.children[0].views.len);
}

test "#260: textBoxConfig forwards Header into the TextBox header channel" {
    const v = textBoxConfig(.{ .header = "First Name:" });
    try std.testing.expect(v == .text_box);
    try std.testing.expectEqualStrings("First Name:", v.text_box.header.?);
    const bare = textBoxConfig(.{});
    try std.testing.expect(bare == .text_box);
    try std.testing.expectEqual(@as(?[]const u8, null), bare.text_box.header);
}

fn takesView(v: View) View {
    return v.styled(.{ .font_size = 20 });
}

test "textFull returns a bare View usable by View helpers (no .view() unwrap)" {
    const v = textFull(.{
        .key = "title",
        .value = "Hello",
        .font_size = 18,
        .font_weight = 700,
        .foreground = .{ .solid = 0xFF2563EB },
        .text_alignment = .center,
        .text_wrapping = .wrap,
        .max_lines = 2,
    });
    try std.testing.expect(v == .text);
    try std.testing.expectEqualStrings("title", v.text.key.?);
    try std.testing.expectEqualStrings("Hello", v.text.value);
    try std.testing.expectEqual(@as(?f64, 18), v.text.style.font_size);
    try std.testing.expectEqual(@as(?u16, 700), v.text.style.font_weight);
    try std.testing.expect(v.text.style.foreground != null);
    try std.testing.expectEqual(@as(?view_mod.TextAlignment, .center), v.text.style.text_alignment);
    try std.testing.expectEqual(@as(?view_mod.TextWrapping, .wrap), v.text.style.text_wrapping);
    try std.testing.expectEqual(@as(?i32, 2), v.text.style.max_lines);

    const out = takesView(v);
    try std.testing.expectEqual(@as(?f64, 20), out.text.style.font_size);
    try std.testing.expectEqualStrings("Hello", out.text.value);
    const kids = [_]View{ textFull(.{ .value = "a" }), text("b") };
    var buf: [2]View = undefined;
    const kept = filterEmpty(&kids, &buf);
    try std.testing.expectEqual(@as(usize, 2), kept.len);
}

fn noopInvoke(_: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) u32 {
    return 0;
}

test "buttonFull/checkBoxFull carry key, events and style on the hand-written variants" {
    var dummy: u8 = 0;
    const click = Click{ .key = "save", .action = .{ .ctx = &dummy, .invoke = noopInvoke } };

    const label = textFull(.{ .value = "OK", .font_size = 14 });
    const b = buttonFull(&label, .{
        .key = "btn-ok",
        .on_click = click,
        .background = .{ .solid = 0xFF2563EB },
        .padding = .{ 8, 4, 8, 4 },
    });
    try std.testing.expect(b == .button);
    try std.testing.expectEqualStrings("btn-ok", b.button.key.?);
    try std.testing.expect(b.button.on_click != null);
    try std.testing.expect(b.button.style.background != null);
    try std.testing.expectEqual(@as(?f64, 14), b.button.content.text.style.font_size);

    const cb = checkBoxFull(&label, .{
        .key = "cb-1",
        .on_checked = click,
        .on_indeterminate = click,
        .font_size = 16,
    });
    try std.testing.expect(cb == .check_box);
    try std.testing.expectEqualStrings("cb-1", cb.check_box.key.?);
    try std.testing.expect(cb.check_box.on_checked != null);
    try std.testing.expect(cb.check_box.on_indeterminate != null);
    try std.testing.expectEqual(@as(?f64, 16), cb.check_box.style.font_size);
}

test "filterEmpty drops empty and when yields empty" {
    const kids = [_]View{ text("a"), when(false, text("hidden")), text("b") };
    var buf: [3]View = undefined;
    const kept = filterEmpty(&kids, &buf);
    try std.testing.expectEqual(@as(usize, 2), kept.len);
    try std.testing.expectEqualStrings("a", kept[0].text.value);
    try std.testing.expectEqualStrings("b", kept[1].text.value);
    try std.testing.expect(when(false, text("x")) == .empty);
    try std.testing.expect(when(true, text("x")) == .text);
}

test "grid/scrollViewer/comboBox/image factories produce expected kinds" {
    const defs = [_]view_mod.GridLength{
        .{ .pixel = 120 },
        .{ .star = 1 },
    };
    const child = text("cell");
    const kids = [_]View{child};
    const g = grid(&defs, &.{}, &kids);
    try std.testing.expect(g == .grid);
    try std.testing.expectEqual(@as(usize, 2), g.grid.rows.len);

    const sv = scrollViewer(&child);
    try std.testing.expect(sv == .scroll_viewer);

    const items = [_][]const u8{ "a", "b" };
    const cb = comboBox(&items, null);
    try std.testing.expect(cb == .combo_box);
    try std.testing.expectEqual(@as(usize, 2), cb.combo_box.items.len);

    const im = image("ms-appx:///x.png");
    try std.testing.expect(im == .image);
}

test "#280: grid defaults to WinUI Stretch; explicit alignment wins" {
    const kids = [_]View{text("cell")};
    const g = grid(&.{}, &.{}, &kids);
    try std.testing.expectEqual(view_mod.HAlign.stretch, g.grid.style.h_align.?);
    try std.testing.expectEqual(view_mod.VAlign.stretch, g.grid.style.v_align.?);

    const full = gridFull(&.{}, &.{}, &kids, .{ .h_align = .left, .v_align = .top });
    try std.testing.expectEqual(view_mod.HAlign.left, full.grid.style.h_align.?);
    try std.testing.expectEqual(view_mod.VAlign.top, full.grid.style.v_align.?);

    const full_default = gridFull(&.{}, &.{}, &kids, .{});
    try std.testing.expectEqual(view_mod.HAlign.stretch, full_default.grid.style.h_align.?);
    try std.testing.expectEqual(view_mod.VAlign.stretch, full_default.grid.style.v_align.?);
}

test "foreign factories produce the foreign View kind" {
    const f = foreign("<Border/>");
    try std.testing.expect(f == .foreign);
    try std.testing.expectEqualStrings("<Border/>", f.foreign.xaml);
    const c = foreignClass("Microsoft.Graphics.Canvas.UI.Xaml.CanvasControl");
    try std.testing.expect(c == .foreign);
    try std.testing.expectEqualStrings("Microsoft.Graphics.Canvas.UI.Xaml.CanvasControl", c.foreign.class_name);
}

const ListEntry = struct { id: []const u8, label: []const u8 };

fn buildItem(item: *const ListEntry, _: std.mem.Allocator) anyerror!View {
    return .{ .text = .{ .key = item.id, .value = item.label } };
}

test "forEach builds one keyed View per item" {
    const items = [_]ListEntry{
        .{ .id = "a", .label = "A" },
        .{ .id = "b", .label = "B" },
    };
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const views = forEach(ListEntry, &items, buildItem, arena.allocator());
    try std.testing.expectEqual(@as(usize, 2), views.len);
    try std.testing.expectEqualStrings("a", views[0].text.key.?);
    try std.testing.expectEqualStrings("B", views[1].text.value);
}

test "fontIconCell builds a StackPanel(FontIcon, label) from glyph|name" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var ctx: u8 = 0;
    const v = try fontIconCell(&ctx, 0, "\u{E80F}|Home", arena.allocator());
    try std.testing.expect(v == .generated);
    try std.testing.expectEqual(@import("generated_controls.zig").Desc.stack_panel, v.generated.descriptor); // StackPanel
    const kids = v.generated.children[0].views;
    try std.testing.expectEqual(@as(usize, 2), kids.len);
    try std.testing.expect(kids[0] == .generated);
    try std.testing.expectEqual(@import("generated_controls.zig").Desc.font_icon, kids[0].generated.descriptor); // FontIcon
    try std.testing.expectEqualStrings("\u{E80F}", kids[0].generated.props[0].value.text);
    try std.testing.expect(kids[1] == .text);
    try std.testing.expectEqualStrings("Home", kids[1].text.value);
}

test "fontIconCell tolerates a token with no separator" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var ctx: u8 = 0;
    const v = try fontIconCell(&ctx, -1, "just-glyph", arena.allocator());
    const kids = v.generated.children[0].views;
    try std.testing.expectEqualStrings("just-glyph", kids[0].generated.props[0].value.text);
}

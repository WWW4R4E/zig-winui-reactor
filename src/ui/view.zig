const std = @import("std");

const component_instance = @import("component_instance.zig");
pub const ComponentInstance = component_instance.ComponentInstance;
pub const ComponentVTable = component_instance.ComponentVTable;
const ir = @import("ir.zig");
const ObjectKind = ir.ObjectKind;
const PropertyId = ir.PropertyId;
const RelationId = ir.RelationId;
const EventId = ir.EventId;
const Value = ir.Value;
const HandlerRef = ir.HandlerRef;
pub const ToolTipAttach = ir.ToolTipAttach;
pub const ShadowAttach = ir.ShadowAttach;
pub const ToolTipPlacement = ir.ToolTipPlacement;
pub const RichInlineSpec = ir.RichInlineSpec;
pub const RichParagraphSpec = ir.RichParagraphSpec;
pub const RichRunSpec = ir.RichRunSpec;
pub const RichLinkSpec = ir.RichLinkSpec;
pub const RichInlineImageSpec = ir.RichInlineImageSpec;
pub const SwipeItemSpec = ir.SwipeItemSpec;
pub const SwipeItemsSpec = ir.SwipeItemsSpec;
pub const GradientSpec = ir.GradientSpec;
pub const GradientStopSpec = ir.GradientStopSpec;
pub const CellPayload = ir.CellPayload;
pub const CellField = ir.CellField;
pub const CellFieldValue = ir.CellFieldValue;
pub const NavItemSpec = ir.NavItemSpec;
pub const NavIconSpec = ir.NavIconSpec;
pub const MenuItemKind = ir.MenuItemKind;
pub const KeyboardAcceleratorData = ir.KeyboardAcceleratorData;
pub const GeneratedProp = ir.GeneratedProp;

pub const Key = ?[]const u8;

pub const InstanceScope = u64;

pub const EventRole = union(enum) {
    primary,
    secondary,
    on,
    off,
    confirm,
    cancel,
    custom: []const u8,

    pub fn name(self: EventRole) []const u8 {
        return switch (self) {
            .primary => "primary",
            .secondary => "secondary",
            .on => "on",
            .off => "off",
            .confirm => "confirm",
            .cancel => "cancel",
            .custom => |s| s,
        };
    }
};

pub const Brush = union(enum) {
    solid: u32,
    theme: ThemeRef,
    gradient: GradientSpec,
};

pub fn brushValue(b: Brush) Value {
    return switch (b) {
        .solid => |c| .{ .color = c },
        .theme => |t| .{ .theme = t.key },
        .gradient => |g| .{ .gradient = g },
    };
}

pub const ThemeRef = struct {
    key: []const u8,
};

pub const Theme = struct {
    pub const accent = ThemeRef{ .key = "AccentFillColorDefaultBrush" };
    pub const accent_text = ThemeRef{ .key = "AccentTextFillColorPrimaryBrush" };
    pub const primary_text = ThemeRef{ .key = "TextFillColorPrimaryBrush" };
    pub const secondary_text = ThemeRef{ .key = "TextFillColorSecondaryBrush" };
    pub const card_background = ThemeRef{ .key = "CardBackgroundFillColorDefaultBrush" };
    pub const control_background = ThemeRef{ .key = "ControlFillColorDefaultBrush" };
    pub const application_background = ThemeRef{ .key = "ApplicationBackgroundThemeBrush" };

    pub const accent_secondary = ThemeRef{ .key = "AccentFillColorSecondaryBrush" };
    pub const accent_tertiary = ThemeRef{ .key = "AccentFillColorTertiaryBrush" };
    pub const accent_disabled = ThemeRef{ .key = "AccentFillColorDisabledBrush" };
    pub const disabled_text = ThemeRef{ .key = "TextFillColorDisabledBrush" };
    pub const tertiary_text = ThemeRef{ .key = "TextFillColorTertiaryBrush" };
    pub const control_fill = ThemeRef{ .key = "ControlFillColorDefaultBrush" };
    pub const control_fill_secondary = ThemeRef{ .key = "ControlFillColorSecondaryBrush" };
    pub const control_fill_tertiary = ThemeRef{ .key = "ControlFillColorTertiaryBrush" };
    pub const control_fill_disabled = ThemeRef{ .key = "ControlFillColorDisabledBrush" };
    pub const control_fill_input_active = ThemeRef{ .key = "ControlFillColorInputActiveBrush" };
    pub const solid_background = ThemeRef{ .key = "SolidBackgroundFillColorBaseBrush" };
    pub const layer_fill = ThemeRef{ .key = "LayerFillColorDefaultBrush" };
    pub const subtle_fill = ThemeRef{ .key = "SubtleFillColorSecondaryBrush" };
    pub const smoke_fill = ThemeRef{ .key = "SmokeFillColorDefaultBrush" };
    pub const card_stroke = ThemeRef{ .key = "CardStrokeColorDefaultBrush" };
    pub const surface_stroke = ThemeRef{ .key = "SurfaceStrokeColorDefaultBrush" };
    pub const divider_stroke = ThemeRef{ .key = "DividerStrokeColorDefaultBrush" };
    pub const control_stroke = ThemeRef{ .key = "ControlStrokeColorDefaultBrush" };
    pub const control_stroke_secondary = ThemeRef{ .key = "ControlStrokeColorSecondaryBrush" };
    pub const system_attention = ThemeRef{ .key = "SystemFillColorAttentionBrush" };
    pub const system_success = ThemeRef{ .key = "SystemFillColorSuccessBrush" };
    pub const system_caution = ThemeRef{ .key = "SystemFillColorCautionBrush" };
    pub const system_critical = ThemeRef{ .key = "SystemFillColorCriticalBrush" };
    pub const system_neutral = ThemeRef{ .key = "SystemFillColorNeutralBrush" };
    pub const system_solid_neutral = ThemeRef{ .key = "SystemFillColorSolidNeutralBrush" };
    pub const system_attention_background = ThemeRef{ .key = "SystemFillColorAttentionBackgroundBrush" };
    pub const system_success_background = ThemeRef{ .key = "SystemFillColorSuccessBackgroundBrush" };
    pub const system_caution_background = ThemeRef{ .key = "SystemFillColorCautionBackgroundBrush" };
    pub const system_critical_background = ThemeRef{ .key = "SystemFillColorCriticalBackgroundBrush" };
    pub const system_neutral_background = ThemeRef{ .key = "SystemFillColorNeutralBackgroundBrush" };
    pub const system_solid_attention = ThemeRef{ .key = "SystemFillColorSolidAttentionBackgroundBrush" };

    pub fn ref(key: []const u8) ThemeRef {
        return .{ .key = key };
    }
};

pub const Four = [4]f32;

pub fn all4(v: f32) Four {
    return .{ v, v, v, v };
}

pub const Transform = struct {
    center_x: f64 = 0,
    center_y: f64 = 0,
    scale_x: f64 = 1,
    scale_y: f64 = 1,
    skew_x: f64 = 0,
    skew_y: f64 = 0,
    rotation: f64 = 0,
    translate_x: f64 = 0,
    translate_y: f64 = 0,
};

pub const Rect = struct {
    x: f64 = 0,
    y: f64 = 0,
    width: f64 = 0,
    height: f64 = 0,
};

pub const Visibility = enum(i32) {
    visible = 0,
    collapsed = 1,
};

pub const HAlign = enum(i32) { left = 0, center = 1, right = 2, stretch = 3 };

pub const VAlign = enum(i32) { top = 0, center = 1, bottom = 2, stretch = 3 };

pub const FlowDirection = enum(i32) { left_to_right = 0, right_to_left = 1 };

pub const SliderOrientation = enum(i32) { vertical = 0, horizontal = 1 };

pub const SliderTickPlacement = enum(i32) {
    none = 0,
    top_left = 1,
    bottom_right = 2,
    outside = 3,
    @"inline" = 4,
};

pub const ElementTheme = enum(i32) { default = 0, light = 1, dark = 2 };

pub const CheckState = enum(i32) {
    unchecked = 0,
    checked = 1,
    indeterminate = 2,
};

pub const BackgroundSizing = enum(i32) { inner_border_edge = 0, outer_border_edge = 1 };

pub const TextWrapping = enum(i32) { no_wrap = 1, wrap = 2, wrap_whole_words = 3 };

pub const TextAlignment = enum(i32) {
    center = 0,
    left = 1,
    right = 2,
    justify = 3,
    detect_from_content = 4,
};

pub const LineStackingStrategy = enum(i32) {
    max_height = 0,
    block_line_height = 1,
    baseline_to_baseline = 2,
};

pub const TextTrimming = enum(i32) {
    none = 0,
    character_ellipsis = 1,
    word_ellipsis = 2,
    clip = 3,
};

pub const TextReadingOrder = enum(i32) { default = 0, detect_from_content = 1 };

pub const FontStyle = enum(i32) { normal = 0, oblique = 1, italic = 2 };

pub const FontStretch = enum(i32) {
    undefined = 0,
    ultra_condensed = 1,
    extra_condensed = 2,
    condensed = 3,
    semi_condensed = 4,
    normal = 5,
    semi_expanded = 6,
    expanded = 7,
    extra_expanded = 8,
    ultra_expanded = 9,
};

pub const OpticalMarginAlignment = enum(i32) { none = 0, trim_side_bearings = 1 };

pub const TextDecorations = enum(i32) {
    none = 0,
    underline = 1,
    strikethrough = 2,
    underline_strikethrough = 3,
};

pub const TextLineBounds = enum(i32) {
    full = 0,
    trim_to_cap_height = 1,
    trim_to_baseline = 2,
    tight = 3,
};

pub const ElementCompositeMode = enum(i32) { inherit = 0, source_over = 1, min_blend = 2 };

pub const HighContrastAdjustment = enum(i32) {
    none = 0,
    auto = -1,
    application = std.math.minInt(i32),
};

pub const ElementSoundMode = enum(i32) { default = 0, focus_only = 1, off = 2 };

pub const RequiresPointer = enum(i32) { never = 0, when_engaged = 1, when_focused = 2 };

pub const GridLength = union(GridLenUnit) {
    auto: void,
    pixel: f64,
    star: f64,

    pub const GridLenUnit = enum(i32) { auto = 0, pixel = 1, star = 2 };

    pub fn toWire(self: GridLength) [2]f64 {
        return switch (self) {
            .auto => .{ 0, 0 },
            .pixel => |v| .{ v, 1 },
            .star => |v| .{ v, 2 },
        };
    }
};

pub const GridCell = struct {
    row: ?i32 = null,
    column: ?i32 = null,
    row_span: ?i32 = null,
    column_span: ?i32 = null,
};

pub const track = struct {
    pub const auto: GridLength = .{ .auto = {} };
    pub fn px(v: f64) GridLength {
        return .{ .pixel = v };
    }
    pub fn star(v: f64) GridLength {
        return .{ .star = v };
    }
};

pub fn gridTracks(comptime s: []const u8) []const GridLength {
    const arr = comptime blk: {
        var list: []const GridLength = &.{};
        var it = std.mem.tokenizeAny(u8, s, " \t\r\n");
        while (it.next()) |tok| {
            const len: GridLength = if (std.mem.eql(u8, tok, "auto"))
                .{ .auto = {} }
            else if (std.mem.eql(u8, tok, "*"))
                .{ .star = 1 }
            else if (tok[tok.len - 1] == '*') blk2: {
                const v = std.fmt.parseFloat(f64, tok[0 .. tok.len - 1]) catch
                    @compileError("gridTracks: bad star token '" ++ tok ++ "'");
                break :blk2 .{ .star = v };
            } else blk2: {
                const num = if (std.mem.endsWith(u8, tok, "px")) tok[0 .. tok.len - 2] else tok;
                const v = std.fmt.parseFloat(f64, num) catch
                    @compileError("gridTracks: bad token '" ++ tok ++ "' (expected auto | * | N* | Npx | N)");
                break :blk2 .{ .pixel = v };
            };
            list = list ++ [_]GridLength{len};
        }
        if (list.len == 0) @compileError("gridTracks: empty track list");
        break :blk list;
    };
    return arr[0..];
}

pub const ScrollBarVisibility = enum(i32) {
    disabled = 0,
    auto = 1,
    hidden = 2,
    visible = 3,
};

pub const ScrollMode = enum(i32) {
    disabled = 0,
    enabled = 1,
    auto = 2,
};

pub const ZoomMode = enum(i32) {
    disabled = 0,
    enabled = 1,
};

pub const ImageStretch = enum(i32) { none = 0, fill = 1, uniform = 2, uniform_to_fill = 3 };

pub const LandmarkType = enum(i32) {
    none = 0,
    custom = 1,
    form = 2,
    main = 3,
    navigation = 4,
    search = 5,
};

pub const AccessibilityView = enum(i32) {
    raw = 0,
    control = 1,
    content = 2,
};

pub const LiveSetting = enum(i32) {
    off = 0,
    polite = 1,
    assertive = 2,
};

pub const DragRegion = enum(i32) {
    auto = 0,
    on = 1,
    off = 2,
};

pub const AutomationControlType = enum(i32) {
    button = 0,
    calendar = 1,
    check_box = 2,
    combo_box = 3,
    edit = 4,
    hyperlink = 5,
    image = 6,
    list_item = 7,
    list = 8,
    menu = 9,
    menu_bar = 10,
    menu_item = 11,
    progress_bar = 12,
    radio_button = 13,
    scroll_bar = 14,
    slider = 15,
    spinner = 16,
    status_bar = 17,
    tab = 18,
    tab_item = 19,
    text = 20,
    tool_bar = 21,
    tool_tip = 22,
    tree = 23,
    tree_item = 24,
    custom = 25,
    group = 26,
    thumb = 27,
    data_grid = 28,
    data_item = 29,
    document = 30,
    split_button = 31,
    window = 32,
    pane = 33,
    header = 34,
    header_item = 35,
    table = 36,
    title_bar = 37,
    separator = 38,
    semantic_zoom = 39,
    app_bar = 40,
    flip_view = 41,
};

pub const Style = struct {
    width: ?f64 = null,
    height: ?f64 = null,
    opacity: ?f64 = null,
    font_size: ?f64 = null,
    font_weight: ?u16 = null,
    font_style: ?FontStyle = null,
    font_stretch: ?FontStretch = null,
    background: ?Brush = null,
    foreground: ?Brush = null,
    pane_background: ?Brush = null,
    fill: ?Brush = null,
    stroke: ?Brush = null,
    margin: ?Four = null,
    padding: ?Four = null,
    corner_radius: ?Four = null,
    border_thickness: ?Four = null,
    margin_ref: ?ThemeRef = null,
    padding_ref: ?ThemeRef = null,
    corner_radius_ref: ?ThemeRef = null,
    border_thickness_ref: ?ThemeRef = null,
    apply_style: ?[]const u8 = null,
    visibility: ?Visibility = null,
    h_align: ?HAlign = null,
    v_align: ?VAlign = null,
    min_width: ?f64 = null,
    max_width: ?f64 = null,
    min_height: ?f64 = null,
    max_height: ?f64 = null,
    flow_direction: ?FlowDirection = null,
    requested_theme: ?ElementTheme = null,
    focus_visual_margin: ?Four = null,
    focus_visual_primary_thickness: ?Four = null,
    focus_visual_secondary_thickness: ?Four = null,
    allow_drop: ?bool = null,
    can_drag_items: ?bool = null,
    can_reorder_items: ?bool = null,
    is_hit_test_visible: ?bool = null,
    is_tap_enabled: ?bool = null,
    is_double_tap_enabled: ?bool = null,
    is_right_tap_enabled: ?bool = null,
    is_holding_enabled: ?bool = null,
    use_layout_rounding: ?bool = null,
    is_enabled: ?bool = null,
    is_tab_stop: ?bool = null,
    tab_index: ?i32 = null,
    character_spacing: ?i32 = null,
    border_brush: ?Brush = null,
    horizontal_content_alignment: ?HAlign = null,
    vertical_content_alignment: ?VAlign = null,
    background_sizing: ?BackgroundSizing = null,
    is_text_scale_factor_enabled: ?bool = null,
    text_alignment: ?TextAlignment = null,
    text_wrapping: ?TextWrapping = null,
    line_height: ?f64 = null,
    max_lines: ?i32 = null,
    line_stacking_strategy: ?LineStackingStrategy = null,
    text_trimming: ?TextTrimming = null,
    text_reading_order: ?TextReadingOrder = null,
    optical_margin_alignment: ?OpticalMarginAlignment = null,
    is_text_selection_enabled: ?bool = null,
    is_color_font_enabled: ?bool = null,
    text_decorations: ?TextDecorations = null,
    text_line_bounds: ?TextLineBounds = null,
    selection_highlight_color: ?Brush = null,
    focus_visual_primary_brush: ?Brush = null,
    focus_visual_secondary_brush: ?Brush = null,
    composite_mode: ?ElementCompositeMode = null,
    high_contrast_adjustment: ?HighContrastAdjustment = null,
    use_system_focus_visuals: ?bool = null,
    rotation: ?f64 = null,
    rasterization_scale: ?f64 = null,
    allow_focus_on_interaction: ?bool = null,
    allow_focus_when_disabled: ?bool = null,
    element_sound_mode: ?ElementSoundMode = null,
    requires_pointer: ?RequiresPointer = null,
    font_family: ?[]const u8 = null,
    language: ?[]const u8 = null,
    render_transform: ?Transform = null,
    clip: ?Rect = null,
    is_checked: ?CheckState = null,
    is_three_state: ?bool = null,
    is_on: ?bool = null,
    group_name: ?[]const u8 = null,
    value: ?f64 = null,
    minimum: ?f64 = null,
    maximum: ?f64 = null,
    tick_frequency: ?f64 = null,
    step_frequency: ?f64 = null,
    small_change: ?f64 = null,
    snaps_to: ?bool = null,
    slider_orientation: ?SliderOrientation = null,
    tick_placement: ?SliderTickPlacement = null,
    header: ?[]const u8 = null,
    is_direction_reversed: ?bool = null,
    is_indeterminate: ?bool = null,
    is_active: ?bool = null,
    placeholder_text: ?[]const u8 = null,
    is_read_only: ?bool = null,
    grid_row: ?i32 = null,
    grid_column: ?i32 = null,
    grid_row_span: ?i32 = null,
    grid_column_span: ?i32 = null,
    canvas_left: ?f64 = null,
    canvas_top: ?f64 = null,
    canvas_z_index: ?i32 = null,
    relative_right_of: ?[]const u8 = null,
    relative_left_of: ?[]const u8 = null,
    relative_below: ?[]const u8 = null,
    relative_align_right_with_panel: ?bool = null,
    relative_align_left_with_panel: ?bool = null,
    relative_align_top_with_panel: ?bool = null,
    relative_align_horizontal_center_with: ?[]const u8 = null,
    relative_align_left_with: ?[]const u8 = null,
    relative_align_vertical_center_with: ?[]const u8 = null,
    element_name: ?[]const u8 = null,
    wrap_grid_row_span: ?i32 = null,
    wrap_grid_column_span: ?i32 = null,
    scroll_horizontal_bar: ?ScrollBarVisibility = null,
    scroll_vertical_bar: ?ScrollBarVisibility = null,
    is_vertical_scroll_chaining_enabled: ?bool = null,
    scroll_horizontal_mode: ?ScrollMode = null,
    scroll_vertical_mode: ?ScrollMode = null,
    zoom_mode: ?ZoomMode = null,
    selected_index: ?i32 = null,
    image_source: ?[]const u8 = null,
    image_source_ref: ?ThemeRef = null,
    image_stretch: ?ImageStretch = null,
    nine_grid: ?Four = null,
    decode_pixel_height: ?i32 = null,
    auto_play: ?bool = null,
    tool_tip: ?[]const u8 = null,
    full_description: ?[]const u8 = null,
    heading_level: ?i32 = null,
    automation_name: ?[]const u8 = null,
    tool_tip_object: ?ToolTipAttach = null,
    rich_inline: ?RichInlineSpec = null,
    shadow: ?ShadowAttach = null,
    context_flyout: ?[]const ir.MenuItemSpec = null,
    share_menu: ?bool = null,
    labeled_by_ref: ?*ir.RefSlot = null,
    overflow_target_ref: ?*ir.RefSlot = null,
    access_key: ?[]const u8 = null,
    landmark_type: ?LandmarkType = null,
    localized_landmark_type: ?[]const u8 = null,
    help_text: ?[]const u8 = null,
    accessibility_view: ?AccessibilityView = null,
    position_in_set: ?i32 = null,
    size_of_set: ?i32 = null,
    automation_control_type: ?AutomationControlType = null,
    drag_region: ?DragRegion = null,
    localized_control_type: ?[]const u8 = null,
    live_setting: ?LiveSetting = null,
    automation_id: ?[]const u8 = null,
};

pub const Action = struct {
    ctx: *anyopaque,
    invoke: *const fn (ctx: *anyopaque, sender: ?*anyopaque, args: ?*anyopaque) callconv(.winapi) u32,
};

pub const ViewBuilderEx = *const fn (
    ctx: *anyopaque,
    index: i32,
    text: []const u8,
    arena: std.mem.Allocator,
    vctx: *anyopaque,
    payload: CellPayload,
) anyerror!View;

pub const SelectedTemplate = struct {
    ctx: *anyopaque,
    build_ex: ViewBuilderEx,
};

pub const TemplateSelector = struct {
    ctx: *anyopaque,
    select: *const fn (ctx: *anyopaque, index: i32, payload: CellPayload, arena: std.mem.Allocator) ?SelectedTemplate,
};

pub const CellRebinder = *const fn (
    ctx: *anyopaque,
    tree: *View,
    index: i32,
    text: []const u8,
    arena: std.mem.Allocator,
) anyerror!void;

pub const CellBuilder = struct {
    ctx: *anyopaque,
    build: *const fn (ctx: *anyopaque, index: i32, text: []const u8, arena: std.mem.Allocator) anyerror!View,
    build_ex: ?ViewBuilderEx = null,
    selector: ?TemplateSelector = null,
    payloads: ?[]const CellPayload = null,
    rebind: ?CellRebinder = null,

    pub fn erase(self: CellBuilder) ir.CellBuildRef {
        return .{
            .build = @ptrCast(self.build),
            .ctx = self.ctx,
            .build_ex = if (self.build_ex) |e| @ptrCast(e) else null,
            .select = if (self.selector) |s| @ptrCast(s.select) else null,
            .select_ctx = if (self.selector) |s| s.ctx else null,
            .payloads = self.payloads,
            .rebind = if (self.rebind) |r| @ptrCast(r) else null,
            .ex = self.build_ex != null,
        };
    }
};

pub const KeySelector = struct {
    ctx: *anyopaque,
    select: *const fn (ctx: *anyopaque, index: usize, display: []const u8, arena: std.mem.Allocator) anyerror![]const u8,
};

pub const ItemsRepeaterLayout = struct {
    pub const Orientation = enum { vertical, horizontal };

    pub fn stack(orientation: Orientation, spacing: f64, buf: []u8) []const u8 {
        return std.fmt.bufPrint(buf, "stack:{c}:{d}", .{
            if (orientation == .vertical) @as(u8, 'v') else @as(u8, 'h'),
            spacing,
        }) catch "stack";
    }

    pub fn uniformGrid(min_col: f64, item_size: f64, min_row: f64, max_rows: i32, buf: []u8) []const u8 {
        return std.fmt.bufPrint(buf, "uniform_grid:{d}:{d}:{d}:{d}", .{ min_col, item_size, min_row, max_rows }) catch "uniform_grid";
    }

    pub fn activityFeed(col: f64, min_w: f64, min_h: f64, row: f64, buf: []u8) []const u8 {
        return std.fmt.bufPrint(buf, "activity_feed:{d}:{d}:{d}:{d}", .{ col, min_w, min_h, row }) catch "activity_feed";
    }
};

pub const GroupSpec = struct {
    key: []const u8,
    items: []const []const u8 = &.{},
};

pub const MenuItemSpec = struct {
    text: []const u8,
    click: ?Action = null,
    glyph: ?[]const u8 = null,
    is_secondary: bool = false,
    kind: MenuItemKind = .plain,
    is_checked: bool = false,
    group_name: []const u8 = "",
    children: []const MenuItemSpec = &.{},
    icon: NavIconSpec = .{},
    accelerators: []const KeyboardAcceleratorData = &.{},
    access_key: []const u8 = "",
};

pub const CommandSpec = struct {
    label: []const u8,
    description: []const u8 = "",
    icon: NavIconSpec = .{},
    accelerators: []const KeyboardAcceleratorData = &.{},
    on_execute: ?Action = null,
};

pub const SelectorRule = struct {
    token: []const u8,
    template: []const u8,
};

pub const SelectorSpec = struct {
    rules: []const SelectorRule = &.{},
    default_template: ?[]const u8 = null,
};

pub const ComboBoxConfig = struct {
    header: ?[]const u8 = null,
    placeholder_text: ?[]const u8 = null,
    is_editable: ?bool = null,
    display_member_path: ?[]const u8 = null,
    selected_value_path: ?[]const u8 = null,
    on_text_submitted: ?Action = null,
};

pub const ToggleSwitchConfig = struct {
    header: ?[]const u8 = null,
    on_content: ?[]const u8 = null,
    off_content: ?[]const u8 = null,
};

pub const ItemsUpdatingScrollMode = enum(i32) {
    keep_items_in_view = 0,
    keep_scroll_offset = 1,
    keep_last_item_in_view = 2,
};

pub const ItemContainerStyleSpec = struct {
    margin: ?Four = null,
    h_align: ?HAlign = null,
};

pub const PipStyleSpec = struct {
    width: ?f64 = null,
    height: ?f64 = null,
    margin: ?Four = null,
    foreground: ?u32 = null,
};

pub const View = union(enum) {
    empty: void,

    text: Text,
    button: Button,
    text_box: TextBox,
    check_box: CheckBox,
    toggle_switch: ToggleSwitch,
    radio_button: RadioButton,
    slider: Slider,
    grid: Grid,
    scroll_viewer: ScrollViewer,
    combo_box: ComboBox,
    image: Image,
    items_repeater: ItemsRepeater,
    list_view: ListView,
    foreign: Foreign,
    generated: Generated,
    component: ComponentView,

    pub const ComponentView = struct {
        key: Key = null,
        scope: InstanceScope = 0,
        ref: ?*ir.RefSlot = null,
        style: Style = .{},
        instance: *ComponentInstance,
        vtable: *const ComponentVTable,
    };

    pub const Generated = struct {
        key: Key = null,
        scope: InstanceScope = 0,
        ref: ?*ir.RefSlot = null,
        style: Style = .{},
        descriptor: usize = 0,
        props: []const ir.GeneratedProp = &.{},
        children: []const GeneratedChild = &.{},
        events: []const GeneratedEvent = &.{},
        flyout: ?*const View = null,
    };

    pub const GeneratedEvent = struct {
        event: ir.EventId,
        action: ?Action = null,
    };

    pub const NavItem = ir.NavItem;

    pub const ListView = struct {
        key: Key = null,
        scope: InstanceScope = 0,
        ref: ?*ir.RefSlot = null,
        items: []const []const u8 = &.{},
        selection_mode: i32 = 1,
        template: ?[]const u8 = null,
        builder: ?CellBuilder = null,
        items_panel: ?[]const u8 = null,
        groups: []const GroupSpec = &.{},
        group_header_builder: ?CellBuilder = null,
        sticky_group_headers: bool = false,
        items_updating_scroll_mode: ?ItemsUpdatingScrollMode = null,
        item_container_style: ?ItemContainerStyleSpec = null,
        events: []const GeneratedEvent = &.{},
        style: Style = .{},
    };

    pub const ItemsRepeater = struct {
        key: Key = null,
        scope: InstanceScope = 0,
        ref: ?*ir.RefSlot = null,
        items: []const []const u8 = &.{},
        builder: u8 = 0,
        on_element_prepared: ?Action = null,
        on_element_clearing: ?Action = null,
        style: Style = .{},
    };

    pub const Text = struct {
        key: Key = null,
        scope: InstanceScope = 0,
        ref: ?*ir.RefSlot = null,
        value: []const u8,
        on_is_text_trimmed_changed: ?Action = null,
        style: Style = .{},
    };

    pub const Button = struct {
        key: Key = null,
        scope: InstanceScope = 0,
        ref: ?*ir.RefSlot = null,
        content: *const View,
        flyout: ?*const View = null,
        on_click: ?Action = null,
        style: Style = .{},
    };

    pub const TextBox = struct {
        key: Key = null,
        scope: InstanceScope = 0,
        ref: ?*ir.RefSlot = null,
        text: []const u8 = "",
        on_text_changed: ?Action = null,
        accepts_return: ?bool = null,
        text_wrapping: ?TextWrapping = null,
        max_length: ?i32 = null,
        header: ?[]const u8 = null,
        header_view: ?*const View = null,
        style: Style = .{},
    };

    pub const CheckBox = struct {
        key: Key = null,
        scope: InstanceScope = 0,
        ref: ?*ir.RefSlot = null,
        content: *const View,
        on_checked: ?Action = null,
        on_unchecked: ?Action = null,
        on_indeterminate: ?Action = null,
        style: Style = .{},
    };

    pub const RadioButton = struct {
        key: Key = null,
        scope: InstanceScope = 0,
        ref: ?*ir.RefSlot = null,
        content: *const View,
        on_checked: ?Action = null,
        on_unchecked: ?Action = null,
        style: Style = .{},
    };

    pub const ToggleSwitch = struct {
        key: Key = null,
        scope: InstanceScope = 0,
        ref: ?*ir.RefSlot = null,
        on_toggled: ?Action = null,
        header: ?[]const u8 = null,
        on_content: ?[]const u8 = null,
        off_content: ?[]const u8 = null,
        style: Style = .{},
    };

    pub const Slider = struct {
        key: Key = null,
        scope: InstanceScope = 0,
        ref: ?*ir.RefSlot = null,
        on_value_changed: ?Action = null,
        header_view: ?*const View = null,
        style: Style = .{},
    };

    pub const Grid = struct {
        key: Key = null,
        scope: InstanceScope = 0,
        ref: ?*ir.RefSlot = null,
        rows: []const GridLength = &.{},
        columns: []const GridLength = &.{},
        row_spacing: f64 = 0,
        column_spacing: f64 = 0,
        children: []const View = &.{},
        events: []const GeneratedEvent = &.{},
        style: Style = .{},
    };

    pub const ScrollViewer = struct {
        key: Key = null,
        scope: InstanceScope = 0,
        ref: ?*ir.RefSlot = null,
        child: *const View,
        on_view_changed: ?Action = null,
        on_view_changed_intermediate: ?Action = null,
        on_manipulation_completed: ?Action = null,
        style: Style = .{},
    };

    pub const ComboBox = struct {
        key: Key = null,
        scope: InstanceScope = 0,
        ref: ?*ir.RefSlot = null,
        items: []const []const u8 = &.{},
        builder: ?ir.CellBuildRef = null,
        on_selection_changed: ?Action = null,
        on_text_submitted: ?Action = null,
        header: ?[]const u8 = null,
        header_view: ?*const View = null,
        placeholder_text: ?[]const u8 = null,
        is_editable: ?bool = null,
        display_member_path: ?[]const u8 = null,
        selected_value_path: ?[]const u8 = null,
        style: Style = .{},
    };

    pub const Image = struct {
        key: Key = null,
        scope: InstanceScope = 0,
        ref: ?*ir.RefSlot = null,
        source: []const u8 = "",
        style: Style = .{},
    };

    pub const Foreign = struct {
        key: Key = null,
        scope: InstanceScope = 0,
        ref: ?*ir.RefSlot = null,
        xaml: []const u8 = "",
        class_name: []const u8 = "",
        style: Style = .{},
    };

    pub fn styled(self: View, s: Style) View {
        @setEvalBranchQuota(20_000);
        var v = self;
        switch (v) {
            .empty => {},
            inline else => |*node| {
                const style_info = @typeInfo(Style).@"struct";
                inline for (style_info.field_names) |field_name| {
                    const incoming = @field(s, field_name);
                    if (incoming != null) @field(node.style, field_name) = incoming;
                }
            },
        }
        return v;
    }

    pub fn styledReplace(self: View, s: Style) View {
        var v = self;
        switch (v) {
            .empty => {},
            inline else => |*node| node.style = s,
        }
        return v;
    }

    pub fn withSelectionMode(self: View, mode: i32) View {
        var v = self;
        if (v == .list_view) v.list_view.selection_mode = mode;
        return v;
    }

    pub fn withToolTip(self: View, spec: ToolTipAttach) View {
        return self.styled(.{ .tool_tip_object = spec });
    }

    pub fn withRichInline(self: View, spec: RichInlineSpec) View {
        return self.styled(.{ .rich_inline = spec });
    }

    pub fn withShadow(self: View, spec: ShadowAttach) View {
        return self.styled(.{ .shadow = spec });
    }

    pub fn withContextFlyout(self: View, items: []const ir.MenuItemSpec) View {
        return self.styled(.{ .context_flyout = items });
    }

    pub fn withHeader(self: View, header: *const View) View {
        var v = self;
        if (v == .slider) {
            v.slider.header_view = header;
        } else if (v == .combo_box) {
            v.combo_box.header_view = header;
        } else if (v == .text_box) {
            v.text_box.header_view = header;
        }
        return v;
    }

    pub fn at(self: View, row: ?i32, column: ?i32) View {
        return self.styled(.{ .grid_row = row, .grid_column = column });
    }

    pub fn cell(self: View, o: GridCell) View {
        return self.styled(.{
            .grid_row = o.row,
            .grid_column = o.column,
            .grid_row_span = o.row_span,
            .grid_column_span = o.column_span,
        });
    }

    pub fn canvasAt(self: View, left: ?f64, top: ?f64, z_index: ?i32) View {
        return self.styled(.{
            .canvas_left = left,
            .canvas_top = top,
            .canvas_z_index = z_index,
        });
    }

    pub fn named(self: View, name: []const u8) View {
        return self.styled(.{ .element_name = name });
    }

    pub fn rightOf(self: View, name: []const u8) View {
        return self.styled(.{ .relative_right_of = name });
    }

    pub fn leftOf(self: View, name: []const u8) View {
        return self.styled(.{ .relative_left_of = name });
    }

    pub fn below(self: View, name: []const u8) View {
        return self.styled(.{ .relative_below = name });
    }

    pub fn alignRightWithPanel(self: View, on: bool) View {
        return self.styled(.{ .relative_align_right_with_panel = on });
    }

    pub fn alignLeftWithPanel(self: View, on: bool) View {
        return self.styled(.{ .relative_align_left_with_panel = on });
    }

    pub fn alignTopWithPanel(self: View, on: bool) View {
        return self.styled(.{ .relative_align_top_with_panel = on });
    }

    pub fn alignHorizontalCenterWith(self: View, name: []const u8) View {
        return self.styled(.{ .relative_align_horizontal_center_with = name });
    }

    pub fn alignLeftWith(self: View, name: []const u8) View {
        return self.styled(.{ .relative_align_left_with = name });
    }

    pub fn alignVerticalCenterWith(self: View, name: []const u8) View {
        return self.styled(.{ .relative_align_vertical_center_with = name });
    }

    pub fn rowSpan(self: View, n: i32) View {
        return self.styled(.{ .wrap_grid_row_span = n });
    }

    pub fn columnSpan(self: View, n: i32) View {
        return self.styled(.{ .wrap_grid_column_span = n });
    }

    pub fn kind(self: View) ObjectKind {
        return switch (self) {
            .empty => unreachable,
            .text => .text_block,
            .button => .button,
            .text_box => .text_box,
            .check_box => .check_box,
            .toggle_switch => .toggle_switch,
            .radio_button => .radio_button,
            .slider => .slider,
            .grid => .grid,
            .scroll_viewer => .scroll_viewer,
            .combo_box => .combo_box,
            .image => .image,
            .items_repeater => .items_repeater,
            .list_view => .list_view,
            .foreign => .foreign,
            .generated => .generated,
            .component => .component,
        };
    }

    pub fn keyOrNull(self: View) Key {
        return switch (self) {
            .empty => null,
            inline else => |node| node.key,
        };
    }

    pub fn scopeOrNull(self: View) InstanceScope {
        return switch (self) {
            .empty => 0,
            inline else => |node| node.scope,
        };
    }

    pub fn setKey(self: *View, key: []const u8) void {
        switch (self.*) {
            .empty => {},
            inline else => |*v| {
                if (v.key == null) v.key = key;
            },
        }
    }

    pub fn withKey(self: View, key: Key) View {
        var v = self;
        switch (v) {
            .empty => {},
            inline else => |*node| node.key = key,
        }
        return v;
    }

    pub fn refOrNull(self: View) ?*ir.RefSlot {
        return switch (self) {
            .empty => null,
            inline else => |node| node.ref,
        };
    }

    pub fn withRef(self: View, slot: *ir.RefSlot) View {
        var v = self;
        switch (v) {
            .empty => {},
            inline else => |*node| node.ref = slot,
        }
        return v;
    }

    pub fn withListViewScrollRef(self: View, slot: *ir.RefSlot) View {
        return self.withRef(slot);
    }

    pub fn styleOf(self: View) Style {
        return switch (self) {
            .empty => .{},
            inline else => |node| node.style,
        };
    }
};

pub const GeneratedChild = struct {
    slot: usize = 0,
    view: ?*const View = null,
    views: []const View = &.{},
    value: ?Value = null,
};

pub fn toHandlerRef(action: Action) HandlerRef {
    return .{ .ctx = action.ctx, .invoke = action.invoke };
}

pub fn toIRMenuItem(a: std.mem.Allocator, it: MenuItemSpec) ir.MenuItemSpec {
    var kids: []ir.MenuItemSpec = &.{};
    if (it.children.len != 0) {
        kids = a.alloc(ir.MenuItemSpec, it.children.len) catch &.{};
        for (it.children, 0..) |c, i| kids[i] = toIRMenuItem(a, c);
    }
    return .{
        .text = it.text,
        .click = if (it.click) |act| toHandlerRef(act) else null,
        .glyph = it.glyph,
        .is_secondary = it.is_secondary,
        .kind = it.kind,
        .is_checked = it.is_checked,
        .group_name = it.group_name,
        .children = kids,
        .icon = it.icon,
        .accelerators = it.accelerators,
        .access_key = it.access_key,
    };
}

pub fn toIRCommand(a: std.mem.Allocator, spec: CommandSpec) ir.CommandSpec {
    var accels: []ir.KeyboardAcceleratorData = &.{};
    if (spec.accelerators.len != 0) {
        accels = a.alloc(ir.KeyboardAcceleratorData, spec.accelerators.len) catch &.{};
        for (spec.accelerators, 0..) |acc, i| accels[i] = acc;
    }
    return .{
        .label = spec.label,
        .description = spec.description,
        .icon = spec.icon,
        .accelerators = accels,
        .on_execute = if (spec.on_execute) |act| toHandlerRef(act) else null,
    };
}

pub fn toIRSelector(a: std.mem.Allocator, spec: SelectorSpec) ir.SelectorSpec {
    var rules: []ir.SelectorRule = &.{};
    if (spec.rules.len != 0) {
        rules = a.alloc(ir.SelectorRule, spec.rules.len) catch &.{};
        for (spec.rules, 0..) |r, i| rules[i] = .{ .token = r.token, .template = r.template };
    }
    return .{ .rules = rules, .default_template = spec.default_template };
}

test "View.kind maps nodes to ObjectKind" {
    const plus: View = .{ .text = .{ .value = "+" } };
    try std.testing.expectEqual(ObjectKind.text_block, (View{ .text = .{ .value = "x" } }).kind());
    try std.testing.expectEqual(ObjectKind.button, (View{ .button = .{ .content = &plus } }).kind());
    try std.testing.expectEqual(ObjectKind.grid, (View{ .grid = .{ .children = &.{} } }).kind());
    try std.testing.expectEqual(ObjectKind.scroll_viewer, (View{ .scroll_viewer = .{ .child = undefined } }).kind());
    try std.testing.expectEqual(ObjectKind.combo_box, (View{ .combo_box = .{} }).kind());
    try std.testing.expectEqual(ObjectKind.image, (View{ .image = .{} }).kind());
}

test "WP9: .component variant satisfies kind() and inline-else helper readback" {
    const ci = @import("component_instance.zig");

    const noop_render = struct {
        fn f(inst: *ci.ComponentInstance, out: *anyopaque) void {
            _ = inst;
            _ = out;
        }
    }.f;
    const noop_update = struct {
        fn f(inst: *ci.ComponentInstance, env: ci.Envelope) void {
            _ = inst;
            _ = env;
        }
    }.f;
    const noop_should = struct {
        fn f(inst: *ci.ComponentInstance, new_props: *const anyopaque) bool {
            _ = inst;
            _ = new_props;
            return false;
        }
    }.f;
    const noop_unmount = struct {
        fn f(inst: *ci.ComponentInstance) void {
            _ = inst;
        }
    }.f;

    const vt: ci.ComponentVTable = .{
        .render = noop_render,
        .update = noop_update,
        .should_update = noop_should,
        .unmount = noop_unmount,
    };

    var state_cell: u8 = 0;
    var props_cell: u8 = 0;
    var hooks_cell: u8 = 0;
    var inst: ci.ComponentInstance = .{
        .id = 1,
        .scope = 7,
        .key_hash = 0,
        .component_type = 42,
        .state = @ptrCast(&state_cell),
        .props = @ptrCast(&props_cell),
        .hooks = @ptrCast(&hooks_cell),
        .arena = std.heap.ArenaAllocator.init(std.testing.allocator),
        .vtable = &vt,
    };
    defer inst.arena.deinit();

    var ref_slot = ir.RefSlot{};
    const style: Style = .{ .opacity = 0.5 };
    const v: View = .{ .component = .{
        .key = "counter",
        .scope = 7,
        .ref = &ref_slot,
        .style = style,
        .instance = &inst,
        .vtable = &vt,
    } };

    try std.testing.expectEqual(ObjectKind.component, v.kind());
    try std.testing.expectEqualStrings("counter", v.keyOrNull().?);
    try std.testing.expectEqual(@as(InstanceScope, 7), v.scopeOrNull());
    try std.testing.expectEqual(@as(*ir.RefSlot, &ref_slot), v.refOrNull().?);
    try std.testing.expectEqual(@as(?f64, 0.5), v.styleOf().opacity);

    const rekeyed = v.withKey("next");
    try std.testing.expectEqualStrings("next", rekeyed.component.key.?);
    try std.testing.expectEqualStrings("counter", v.component.key.?);
}

test "GridLength wire form matches WinUI GridUnitType values" {
    try std.testing.expectEqual([2]f64{ 0, 0 }, (GridLength{ .auto = {} }).toWire());
    try std.testing.expectEqual([2]f64{ 120, 1 }, (GridLength{ .pixel = 120 }).toWire());
    try std.testing.expectEqual([2]f64{ 1, 2 }, (GridLength{ .star = 1 }).toWire());
}

test "gridTracks comptime-parses XAML/CSS-style track lists" {
    const tracks = gridTracks("auto 120px 2* *");
    try std.testing.expectEqual(@as(usize, 4), tracks.len);
    try std.testing.expectEqual(GridLength.GridLenUnit.auto, std.meta.activeTag(tracks[0]));
    try std.testing.expectEqual(@as(f64, 120), tracks[1].pixel);
    try std.testing.expectEqual(@as(f64, 2), tracks[2].star);
    try std.testing.expectEqual(@as(f64, 1), tracks[3].star);

    const bare = gridTracks("48\n*");
    try std.testing.expectEqual(@as(usize, 2), bare.len);
    try std.testing.expectEqual(@as(f64, 48), bare[0].pixel);
    try std.testing.expectEqual(@as(f64, 1), bare[1].star);
}

test "View.at and View.cell patch grid placement without clobbering style" {
    const t: View = .{ .text = .{ .value = "hi" } };
    const placed = t.styled(.{ .font_size = 14 }).at(1, 0);
    try std.testing.expectEqual(@as(?i32, 1), placed.text.style.grid_row);
    try std.testing.expectEqual(@as(?i32, 0), placed.text.style.grid_column);
    try std.testing.expectEqual(@as(?f64, 14), placed.text.style.font_size);
    try std.testing.expectEqual(@as(?i32, null), t.text.style.grid_row);

    const spanned = t.at(2, null).cell(.{ .row_span = 3, .column_span = 2 });
    try std.testing.expectEqual(@as(?i32, 2), spanned.text.style.grid_row);
    try std.testing.expectEqual(@as(?i32, null), spanned.text.style.grid_column);
    try std.testing.expectEqual(@as(?i32, 3), spanned.text.style.grid_row_span);
    try std.testing.expectEqual(@as(?i32, 2), spanned.text.style.grid_column_span);
}

test "Key null means unstable" {
    const v: View = .{ .text = .{ .value = "hi" } };
    try std.testing.expectEqual(@as(Key, null), v.text.key);
}

test "styled copies the node and sets the shared style" {
    const t: View = .{ .text = .{ .value = "hi" } };
    const s: Style = .{ .font_size = 18, .foreground = .{ .solid = 0xFF2563EB } };
    const styled_view = t.styled(s);
    try std.testing.expect(styled_view == .text);
    try std.testing.expectEqual(@as(?f64, 18), styled_view.text.style.font_size);
    try std.testing.expectEqual(@as(?f64, null), t.text.style.font_size);

    const plus: View = .{ .text = .{ .value = "+" } };
    const b: View = .{ .button = .{ .content = &plus } };
    const bs = b.styled(.{ .background = .{ .solid = 0xFF000000 } });
    try std.testing.expectEqual(@as(?f64, null), bs.button.style.width);
    try std.testing.expect(bs.button.style.background != null);
}

test "styled is an incremental patch: chained calls preserve both fields" {
    const t: View = .{ .text = .{ .value = "hi" } };
    const patched = t
        .styled(.{ .font_size = 18 })
        .styled(.{ .foreground = .{ .solid = 0xFF2563EB } });
    try std.testing.expectEqual(@as(?f64, 18), patched.text.style.font_size);
    try std.testing.expect(patched.text.style.foreground != null);
    try std.testing.expectEqual(@as(?f64, null), patched.text.style.width);
    try std.testing.expectEqual(@as(?f64, null), t.text.style.font_size);
    try std.testing.expect(t.text.style.foreground == null);

    const placed = patched.at(2, 1).canvasAt(10, 20, null);
    try std.testing.expectEqual(@as(?f64, 18), placed.text.style.font_size);
    try std.testing.expectEqual(@as(?i32, 2), placed.text.style.grid_row);
    try std.testing.expectEqual(@as(?i32, 1), placed.text.style.grid_column);
    try std.testing.expectEqual(@as(?f64, 10), placed.text.style.canvas_left);
    try std.testing.expectEqual(@as(?f64, 20), placed.text.style.canvas_top);
    try std.testing.expectEqual(@as(?i32, null), placed.text.style.canvas_z_index);
}

test "alignVerticalCenterWith sets the RelativePanel attach target" {
    const t: View = .{ .text = .{ .value = "hi" } };
    const placed = t.alignHorizontalCenterWith("H").alignVerticalCenterWith("V");
    try std.testing.expectEqualStrings("H", placed.text.style.relative_align_horizontal_center_with.?);
    try std.testing.expectEqualStrings("V", placed.text.style.relative_align_vertical_center_with.?);
    try std.testing.expect(t.text.style.relative_align_vertical_center_with == null);
}

test "leftOf / alignLeftWith set the RelativePanel attach targets" {
    const t: View = .{ .text = .{ .value = "hi" } };
    const placed = t.leftOf("italicButton").alignLeftWith("editor");
    try std.testing.expectEqualStrings("italicButton", placed.text.style.relative_left_of.?);
    try std.testing.expectEqualStrings("editor", placed.text.style.relative_align_left_with.?);
    try std.testing.expect(t.text.style.relative_left_of == null);
    try std.testing.expect(t.text.style.relative_align_left_with == null);
}

test "styledReplace keeps the old full-replace semantics (escape hatch)" {
    const t: View = .{ .text = .{ .value = "hi" } };
    const styled = t.styled(.{ .font_size = 18, .width = 100 });
    const replaced = styled.styledReplace(.{ .foreground = .{ .solid = 0xFF000000 } });
    try std.testing.expect(replaced.text.style.foreground != null);
    try std.testing.expectEqual(@as(?f64, null), replaced.text.style.font_size);
    try std.testing.expectEqual(@as(?f64, null), replaced.text.style.width);
}

test "setKey stamps identity on every non-empty variant; explicit key wins" {
    const props = [_]ir.GeneratedProp{.{ .slot = 0, .value = .{ .text = "x" } }};
    var gen: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.font_icon, .props = &props } };
    gen.setKey("row-A");
    try std.testing.expectEqualStrings("row-A", gen.keyOrNull().?);

    var txt: View = .{ .text = .{ .value = "hi" } };
    txt.setKey("row-B");
    try std.testing.expectEqualStrings("row-B", txt.keyOrNull().?);

    var explicit: View = .{ .text = .{ .key = "author", .value = "hi" } };
    explicit.setKey("selector");
    try std.testing.expectEqualStrings("author", explicit.keyOrNull().?);
}

test "withKey chains and overrides (Reactor WithKey semantics)" {
    const base: View = .{ .text = .{ .key = "old", .value = "hi" } };
    const rekeyed = base.withKey("new");
    try std.testing.expectEqualStrings("new", rekeyed.keyOrNull().?);
    try std.testing.expectEqualStrings("old", base.keyOrNull().?);
    const props = [_]ir.GeneratedProp{.{ .slot = 0, .value = .{ .text = "x" } }};
    const gen: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.font_icon, .props = &props } };
    const chained = gen.withKey("row-7").styled(.{ .font_size = 14 });
    try std.testing.expectEqualStrings("row-7", chained.keyOrNull().?);
    try std.testing.expectEqual(@as(f64, 14), chained.generated.style.font_size.?);
    try std.testing.expectEqual(@as(Key, null), gen.withKey(null).keyOrNull());
}

fn testBuild(_: *anyopaque, _: i32, _: []const u8, _: std.mem.Allocator) anyerror!View {
    return .{ .text = .{ .value = "plain" } };
}

fn testBuildEx(
    _: *anyopaque,
    _: i32,
    _: []const u8,
    _: std.mem.Allocator,
    _: *anyopaque,
    _: CellPayload,
) anyerror!View {
    return .{ .text = .{ .value = "ex" } };
}

fn testSelect(
    _: *anyopaque,
    _: i32,
    payload: CellPayload,
    _: std.mem.Allocator,
) ?SelectedTemplate {
    if (payload.tag == 7) return .{ .ctx = undefined, .build_ex = testBuildEx };
    return null;
}

test "CellBuilder.erase legacy shape is byte-for-byte unchanged" {
    var ctx: i32 = 0;
    const ref = (CellBuilder{ .ctx = &ctx, .build = testBuild }).erase();
    try std.testing.expectEqual(@as(*const anyopaque, @ptrCast(&testBuild)), ref.build);
    try std.testing.expectEqual(@as(*anyopaque, &ctx), ref.ctx);
    try std.testing.expectEqual(@as(?*const anyopaque, null), ref.build_ex);
    try std.testing.expectEqual(@as(?*const anyopaque, null), ref.select);
    try std.testing.expectEqual(@as(?*anyopaque, null), ref.select_ctx);
    try std.testing.expect(!ref.ex);
    try std.testing.expectEqual(@as(?[]const CellPayload, null), ref.payloads);
}

test "CellBuilder.erase round-trips ex/selector/payload identities" {
    var ctx: i32 = 0;
    var sel_ctx: i32 = 9;
    const payloads = [_]CellPayload{.{ .tag = 7, .fields = &.{} }};
    const ref = (CellBuilder{
        .ctx = &ctx,
        .build = testBuild,
        .build_ex = testBuildEx,
        .selector = .{ .ctx = &sel_ctx, .select = testSelect },
        .payloads = &payloads,
    }).erase();
    try std.testing.expectEqual(@as(*const anyopaque, @ptrCast(&testBuild)), ref.build);
    try std.testing.expectEqual(@as(*const anyopaque, @ptrCast(&testBuildEx)), ref.build_ex.?);
    try std.testing.expectEqual(@as(*const anyopaque, @ptrCast(&testSelect)), ref.select.?);
    try std.testing.expectEqual(@as(*anyopaque, &sel_ctx), ref.select_ctx.?);
    try std.testing.expect(ref.ex);
    try std.testing.expectEqual(@as(usize, 1), ref.payloads.?.len);
    try std.testing.expectEqual(@as(u32, 7), ref.payloads.?[0].tag);
}

test "#220: selector returns null for an unregistered tag (soft fallback)" {
    var sel_ctx: i32 = 0;
    try std.testing.expect(testSelect(&sel_ctx, 0, .{ .tag = 999 }, undefined) == null);
    try std.testing.expect(testSelect(&sel_ctx, 0, .{ .tag = 7 }, undefined) != null);
}

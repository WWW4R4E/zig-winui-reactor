const std = @import("std");

const item_style = @import("item_style.zig");

pub const ObjectId = u32;

pub const ObjectKind = enum {
    text_block,
    button,
    text_box,
    check_box,
    toggle_switch,
    radio_button,
    slider,
    grid,
    row_definition,
    column_definition,
    scroll_viewer,
    combo_box,
    image,
    items_repeater,
    list_view,
    foreign,
    generated,
    component,
};

pub const PropertyId = enum {
    text,
    width,
    height,
    opacity,
    font_size,
    font_weight,
    font_style,
    font_stretch,
    background,
    foreground,
    pane_background,
    margin,
    padding,
    corner_radius,
    border_thickness,
    visibility,
    h_align,
    v_align,
    min_width,
    max_width,
    min_height,
    max_height,
    flow_direction,
    requested_theme,
    focus_visual_margin,
    focus_visual_primary_thickness,
    focus_visual_secondary_thickness,
    allow_drop,
    is_hit_test_visible,
    is_tap_enabled,
    is_double_tap_enabled,
    is_right_tap_enabled,
    is_holding_enabled,
    use_layout_rounding,
    is_enabled,
    is_tab_stop,
    tab_index,
    character_spacing,
    border_brush,
    horizontal_content_alignment,
    vertical_content_alignment,
    background_sizing,
    is_text_scale_factor_enabled,
    text_alignment,
    text_wrapping,
    line_height,
    max_lines,
    line_stacking_strategy,
    text_trimming,
    text_reading_order,
    optical_margin_alignment,
    is_text_selection_enabled,
    is_color_font_enabled,
    text_decorations,
    text_line_bounds,
    selection_highlight_color,
    focus_visual_primary_brush,
    focus_visual_secondary_brush,
    composite_mode,
    high_contrast_adjustment,
    use_system_focus_visuals,
    rotation,
    rasterization_scale,
    allow_focus_on_interaction,
    allow_focus_when_disabled,
    element_sound_mode,
    requires_pointer,
    font_family,
    render_transform,
    clip,
    is_checked,
    is_three_state,
    is_on,
    group_name,
    value,
    minimum,
    maximum,
    tick_frequency,
    step_frequency,
    small_change,
    snaps_to,
    slider_orientation,
    tick_placement,
    is_indeterminate,
    is_active,
    placeholder_text,
    is_read_only,
    combo_header,
    combo_placeholder_text,
    combo_is_editable,
    combo_display_member_path,
    combo_selected_value_path,
    toggle_header,
    toggle_on_content,
    toggle_off_content,
    grid_row,
    grid_column,
    grid_row_span,
    grid_column_span,
    grid_lengths,
    grid_row_spacing,
    grid_column_spacing,
    scroll_horizontal_bar,
    scroll_vertical_bar,
    is_vertical_scroll_chaining_enabled,
    scroll_horizontal_mode,
    scroll_vertical_mode,
    zoom_mode,
    selected_index,
    image_source,
    image_stretch,
    items,
    nav_items,
    nav_display_mode,
    is_settings_visible,
    nav_selected,
    selection_mode,
    tool_tip,
    heading_level,
    apply_style,
    generated,
    fill,
    stroke,
    language,
    text_box_accepts_return,
    text_box_text_wrapping,
    text_box_max_length,
    image_source_ref,
    canvas_left,
    canvas_top,
    canvas_z_index,
    automation_name,
    list_view_template,
    list_view_builder,
    items_host_builder,
    full_description,
    tool_tip_object,
    rich_inline,
    shadow,
    labeled_by_ref,
    access_key,
    landmark_type,
    localized_landmark_type,
    slider_header,
    is_direction_reversed,
    element_name,
    relative_right_of,
    relative_left_of,
    relative_below,
    relative_align_right_with_panel,
    relative_align_horizontal_center_with,
    relative_align_left_with,
    relative_align_vertical_center_with,
    wrap_grid_row_span,
    wrap_grid_column_span,
    help_text,
    accessibility_view,
    position_in_set,
    size_of_set,
    automation_control_type,
    drag_region,
    localized_control_type,
    live_setting,
    can_drag_items,
    can_reorder_items,
    text_box_header,
    list_view_items_panel,
    tree_nodes,
    tree_selected_key,
    automation_id,
    relative_align_left_with_panel,
    relative_align_top_with_panel,
    list_view_group_source,
    list_view_group_header_builder,
    list_view_sticky_group_headers,
    list_view_item_container_style,
    context_flyout,
    share_menu,
    overflow_target_ref,
    semantic_zoom_views,
    image_nine_grid,
    image_decode_pixel_height,
    image_auto_play,
};

pub fn isGeneratedProperty(prop: PropertyId) bool {
    return prop == .generated;
}

pub const GeometryPoint = [2]f64;
pub const GeometryRect = struct {
    rect: [4]f64,
};

pub const GeometryChild = union(enum) {
    rect: [4]f64,
    line_geometry: struct {
        start: GeometryPoint,
        end: GeometryPoint,
    },
    ellipse_geometry: struct {
        center: GeometryPoint,
        radius_x: f64,
        radius_y: f64,
    },
    rectangle_geometry: GeometryRect,
};

pub const geometry_coord_limit: f64 = 1.0e6;

pub fn finiteGeometryPoint(p: GeometryPoint) bool {
    return std.math.isFinite(p[0]) and std.math.isFinite(p[1]) and
        @abs(p[0]) <= geometry_coord_limit and @abs(p[1]) <= geometry_coord_limit;
}

pub fn validGeometryRadius(r: f64) bool {
    return std.math.isFinite(r) and r >= 0 and r <= geometry_coord_limit;
}

pub fn validGeometryRect(r: [4]f64) bool {
    return finiteGeometryPoint(.{ r[0], r[1] }) and
        std.math.isFinite(r[2]) and std.math.isFinite(r[3]) and
        r[2] >= 0 and r[3] >= 0 and
        r[2] <= geometry_coord_limit and r[3] <= geometry_coord_limit;
}

pub fn validGeometryChild(child: GeometryChild) bool {
    return switch (child) {
        .rect => |r| validGeometryRect(r),
        .rectangle_geometry => |g| validGeometryRect(g.rect),
        .line_geometry => |l| finiteGeometryPoint(l.start) and finiteGeometryPoint(l.end),
        .ellipse_geometry => |e| finiteGeometryPoint(e.center) and
            validGeometryRadius(e.radius_x) and validGeometryRadius(e.radius_y),
    };
}

pub const ToolTipPlacement = enum(i32) {
    bottom = 2,
    right = 4,
    left = 9,
    top = 10,
    mouse = 7,
};

pub const ScrollIntoViewAlignment = enum(i32) {
    default = 0,
    leading = 1,
};

pub const ScrollSnapshot = struct {
    item_key: []const u8,
    position: []const u8,
};

pub const ToolTipAttach = struct {
    content: []const u8,
    vertical_offset: ?f64 = null,
    placement: ?i32 = null,
    placement_rect: ?[4]f64 = null,
    full_description: ?[]const u8 = null,
};

pub const RichInlineImageSpec = struct {
    uri: []const u8,
    width: f64 = 0,
    height: f64 = 0,
};

pub const RichLinkSpec = struct {
    uri: []const u8,
    underline_style: i32 = 1,
    click: ?HandlerRef = null,
};

pub const RichRunSpec = struct {
    text: []const u8,
    bold: bool = false,
    semi_bold: bool = false,
    italic: bool = false,
    underline: bool = false,
    font_family: ?[]const u8 = null,
    link: ?RichLinkSpec = null,
    image: ?RichInlineImageSpec = null,
};

pub const RichParagraphSpec = struct {
    runs: []const RichRunSpec = &.{},
    margin: ?[4]f32 = null,
};

pub const RichInlineSpec = struct {
    paragraphs: []const RichParagraphSpec = &.{},
};

pub const ShadowAttach = struct {
    receivers: []const *RefSlot = &.{},
    translation: f64 = 0,
};

pub const ScrollControllerLink = struct {
    pub const Direction = enum { bar_to_scroll_view, scroll_view_to_bar };

    bar_name: []const u8 = "",
    scroll_view_name: []const u8 = "",
    direction: Direction = .bar_to_scroll_view,
};

pub const TabStripSlot = struct {
    is_header: bool,
    build: CellBuildRef,
};

pub const AnnotatedScrollBarLabelSpec = struct {
    name: []const u8,
    offset: f64,
};

pub const PipStyleWire = struct {
    width: ?f64 = null,
    height: ?f64 = null,
    margin: ?[4]f32 = null,
    foreground: ?u32 = null,
};

pub const GroupedItems = struct {
    pub const Group = struct {
        key: []const u8,
        items: []const []const u8,
    };
    groups: []const Group,
};

pub const SemanticZoomViews = struct {
    zoomed_in: *RefSlot,
    zoomed_out: *RefSlot,
    zoomed_in_groups: ?GroupedItems = null,
    zoomed_out_groups: ?GroupedItems = null,
};

pub fn hashGroupedItems(g: GroupedItems) u64 {
    var h: u64 = 0xA11CE_DEAD_BEEF;
    for (g.groups) |grp| {
        h = mixHash(h, std.hash.Wyhash.hash(0, grp.key));
        for (grp.items) |s| h = mixHash(h, std.hash.Wyhash.hash(0, s));
    }
    return h;
}

pub fn hashSemanticZoomGroups(v: SemanticZoomViews) u64 {
    var h: u64 = 0x5E4A1DEADBEEF000;
    h = mixHash(h, if (v.zoomed_in_groups) |g| hashGroupedItems(g) else 0x51DE_0000_DEAD_BEEF);
    h = mixHash(h, if (v.zoomed_out_groups) |g| hashGroupedItems(g) else 0x52DE_0000_DEAD_BEEF);
    return h;
}

pub const StyledItems = struct {
    items: []const []const u8,
    apply_styles: []const ?[]const u8 = &.{},
};

pub const Value = union(enum) {
    text: []const u8,
    number: f64,
    color: u32,
    four: [4]f32,
    container_margin: [4]f32,
    pip_style: PipStyleWire,
    flag: i32,
    theme: []const u8,
    font_family: []const u8,
    str: []const u8,
    transform: [9]f64,
    clip_rect: [4]f64,
    rect: [4]f64,
    tool_tip: ToolTipAttach,
    rich_inline: RichInlineSpec,
    shadow: ShadowAttach,
    ref_slot: *RefSlot,
    opt_bool: ?bool,
    items: []const []const u8,
    styled_items: StyledItems,
    grid_lengths: GridDefs,
    nav_items: []const NavItem,
    nav_tabs: []const NavItemSpec,
    nav_item_specs: []const NavItemSpec,
    menu_items: []const MenuItemSpec,
    cell_builder: CellBuildRef,
    keyed_items: KeyedItems,
    datetime: i64,
    timespan: i64,
    geometry_children: []const GeometryChild,
    geometry_group: []const GeometryChild,
    tree_nodes: []const TreeNodeSpec,
    groups: GroupedItems,
    annotated_scroll_controller_link: ScrollControllerLink,
    annotated_labels: []const AnnotatedScrollBarLabelSpec,
    semantic_zoom_views: SemanticZoomViews,
    tab_strip: TabStripSlot,
    command_object: CommandSpec,
    command_accelerators: []const KeyboardAcceleratorData,
    icon_element: NavIconSpec,
    swipe_items: SwipeItemsSpec,
    gradient: GradientSpec,
    selector: SelectorSpec,
};

pub const GeneratedProp = struct {
    slot: usize,
    value: Value,
};

pub fn hashGeneratedValue(v: Value) u64 {
    var h: u64 = @backingInt(std.meta.activeTag(v));
    switch (v) {
        .text, .theme, .font_family, .str => |s| h = mixHash(h, std.hash.Wyhash.hash(0, s)),
        .number => |n| h = mixHash(h, @bitCast(n)),
        .color => |c| h = mixHash(h, @as(u64, c)),
        .four => |f| {
            for (f) |x| h = mixHash(h, @as(u64, @as(u32, @bitCast(x))));
        },
        .container_margin => |f| {
            for (f) |x| h = mixHash(h, @as(u64, @as(u32, @bitCast(x))));
        },
        .pip_style => |s| {
            h = mixHash(h, if (s.width) |w| @bitCast(w) else 0x1234_5678_9ABC_DEF0);
            h = mixHash(h, if (s.height) |hgt| @bitCast(hgt) else 0x0F0F_0F0F_F0F0_F0F0);
            if (s.margin) |m| {
                for (m) |x| h = mixHash(h, @as(u64, @as(u32, @bitCast(x))));
            } else h = mixHash(h, 0x5A5A_5A5A_DEAD_BEEF);
            h = mixHash(h, if (s.foreground) |c| @as(u64, c) else 0xDEAD_0000_BEEF_0000);
        },
        .flag => |n| h = mixHash(h, @as(u64, @as(u32, @bitCast(n)))),
        .transform => |t| {
            for (t) |x| h = mixHash(h, @bitCast(x));
        },
        .clip_rect => |r| {
            for (r) |x| h = mixHash(h, @bitCast(x));
        },
        .rect => |r| {
            for (r) |x| h = mixHash(h, @bitCast(x));
        },
        .tool_tip => |t| {
            h = mixHash(h, std.hash.Wyhash.hash(0, t.content));
            h = mixHash(h, if (t.vertical_offset) |vo| @as(u64, @bitCast(vo)) else 0xA5A5_5A5A_DEAD_BEEF);
            h = mixHash(h, if (t.placement) |pl| @as(u64, @as(u32, @bitCast(pl))) else 0x1234_5678_9ABC_DEF0);
            if (t.placement_rect) |r| {
                for (r) |x| h = mixHash(h, @bitCast(x));
            } else h = mixHash(h, 0x0F0F_0F0F_F0F0_F0F0);
            h = mixHash(h, if (t.full_description) |fd| std.hash.Wyhash.hash(0, fd) else 0xDEAD_0000_BEEF_0000);
        },
        .rich_inline => |spec| {
            h = mixHash(h, 0x5249_4348_0049_4E4C);
            for (spec.paragraphs) |para| {
                for (para.runs) |run| {
                    h = mixHash(h, std.hash.Wyhash.hash(0, run.text));
                    h = mixHash(h, @as(u64, @intFromBool(run.bold)) |
                        (@as(u64, @intFromBool(run.semi_bold)) << 1) |
                        (@as(u64, @intFromBool(run.italic)) << 2) |
                        (@as(u64, @intFromBool(run.underline)) << 3));
                    if (run.font_family) |ff| h = mixHash(h, std.hash.Wyhash.hash(0, ff)) else h = mixHash(h, 0x464F_4E54_0000_0000);
                    if (run.link) |link| {
                        h = mixHash(h, std.hash.Wyhash.hash(0, link.uri));
                        h = mixHash(h, @as(u64, @as(u32, @bitCast(link.underline_style))));
                        h = mixHash(h, if (link.click) |c| @intFromPtr(c.ctx) else 0x434C_4943_4B00_0000);
                    } else h = mixHash(h, 0x4C49_4E4B_0000_0000);
                    if (run.image) |img| {
                        h = mixHash(h, std.hash.Wyhash.hash(0, img.uri));
                        h = mixHash(h, @bitCast(img.width));
                        h = mixHash(h, @bitCast(img.height));
                    } else h = mixHash(h, 0x494D_4147_4500_0000);
                }
                if (para.margin) |m| {
                    for (m) |x| h = mixHash(h, @as(u64, @as(u32, @bitCast(x))));
                } else h = mixHash(h, 0x4D41_5247_494E_0000);
            }
        },
        .shadow => |s| {
            for (s.receivers) |r| h = mixHash(h, @intFromPtr(r));
            h = mixHash(h, @bitCast(s.translation));
        },
        .geometry_children, .geometry_group => |items| {
            for (items) |it| {
                h = mixHash(h, @backingInt(std.meta.activeTag(it)));
                switch (it) {
                    .rect => |r| {
                        for (r) |x| h = mixHash(h, @bitCast(x));
                    },
                    .rectangle_geometry => |g| {
                        for (g.rect) |x| h = mixHash(h, @bitCast(x));
                    },
                    .line_geometry => |l| {
                        for (l.start) |x| h = mixHash(h, @bitCast(x));
                        for (l.end) |x| h = mixHash(h, @bitCast(x));
                    },
                    .ellipse_geometry => |e| {
                        for (e.center) |x| h = mixHash(h, @bitCast(x));
                        h = mixHash(h, @bitCast(e.radius_x));
                        h = mixHash(h, @bitCast(e.radius_y));
                    },
                }
            }
        },
        .ref_slot => |s| h = mixHash(h, @intFromPtr(s)),
        .opt_bool => |b| h = mixHash(h, @as(u64, @intFromBool(b orelse false)) ^ @as(u64, if (b == null) 2 else 0)),
        .items => |items| {
            for (items) |s| h = mixHash(h, std.hash.Wyhash.hash(0, s));
        },
        .styled_items => |s| {
            h = mixHash(h, 0x5354_594C_4544_0000);
            for (s.items) |text| h = mixHash(h, std.hash.Wyhash.hash(0, text));
            h = mixHash(h, 0x5A1D_0000_5354_594C);
            for (s.apply_styles) |k| h = item_style.mixKey(h, k);
        },
        .nav_items => |items| {
            for (items) |it| h = mixHash(h, hashNavItem(it));
        },
        .nav_tabs => |items| {
            h = mixHash(h, 0x5A1D_0000_4E41_5601);
            for (items) |it| h = mixHash(h, hashNavItemSpec(it));
        },
        .nav_item_specs => |items| {
            h = mixHash(h, 0x5A1D_0000_4E41_4E56);
            for (items) |it| h = mixHash(h, hashNavItemSpec(it));
        },
        .menu_items => |items| {
            h = mixHash(h, 0x4D45_4E55_5F49_544D);
            for (items) |it| h = mixHash(h, hashMenuItemSpec(it));
        },
        .grid_lengths => |g| {
            for (g.rows) |r| h = mixHash(h, @as(u64, @bitCast(r.value)) ^ @as(u64, @intCast(@backingInt(r.unit))));
            for (g.columns) |c| h = mixHash(h, @as(u64, @bitCast(c.value)) ^ @as(u64, @intCast(@backingInt(c.unit))));
        },
        .tree_nodes => |nodes| {
            h = mixHash(h, 0x7EE5_0000_DEAD_BEEF);
            for (nodes) |n| h = mixHash(h, hashTreeNode(n));
        },
        .cell_builder => |b| {
            h = mixHash(h, @intFromPtr(b.build));
            h = mixHash(h, @intFromPtr(b.ctx));
            h = mixHash(h, if (b.build_ex) |p| @intFromPtr(p) else 0);
            h = mixHash(h, if (b.select) |p| @intFromPtr(p) else 0);
            h = mixHash(h, if (b.select_ctx) |p| @intFromPtr(p) else 0);
            h = mixHash(h, @intFromBool(b.ex));
            h = mixHash(h, if (b.rebind) |p| @intFromPtr(p) else 0);
            h = hashPayloads(h, b.payloads);
        },
        .keyed_items => |items| {
            for (items.items, items.keys) |s, k| {
                h = mixHash(h, std.hash.Wyhash.hash(0, s));
                h = mixHash(h, std.hash.Wyhash.hash(0, k));
            }
            h = hashPayloads(h, items.payloads);
        },
        .groups => |g| h = mixHash(h, hashGroupedItems(g)),
        .datetime => |t| h = mixHash(h, @bitCast(t)),
        .timespan => |t| h = mixHash(h, @bitCast(t)),
        .annotated_scroll_controller_link => |l| {
            h = mixHash(h, 0x5C201_1E0_DEAD_BEEF);
            h = mixHash(h, std.hash.Wyhash.hash(0, l.bar_name));
            h = mixHash(h, std.hash.Wyhash.hash(0, l.scroll_view_name));
            h = mixHash(h, @backingInt(l.direction));
        },
        .annotated_labels => |labels| {
            h = mixHash(h, 0x1ABE1_DEAD_BEEF);
            for (labels) |l| {
                h = mixHash(h, std.hash.Wyhash.hash(0, l.name));
                h = mixHash(h, @bitCast(l.offset));
            }
        },
        .semantic_zoom_views => |sz| {
            h = mixHash(h, 0x5E4A1_DEAD_BEEF);
            h = mixHash(h, @intFromPtr(sz.zoomed_in));
            h = mixHash(h, @intFromPtr(sz.zoomed_out));
            h = mixHash(h, if (sz.zoomed_in_groups) |g| hashGroupedItems(g) else 0x51DE_0000_DEAD_BEEF);
            h = mixHash(h, if (sz.zoomed_out_groups) |g| hashGroupedItems(g) else 0x52DE_0000_DEAD_BEEF);
        },
        .tab_strip => |s| {
            h = mixHash(h, 0x7A41_0000_5354_5249);
            h = mixHash(h, @as(u64, @intFromBool(s.is_header)));
            h = mixHash(h, @intFromPtr(s.build.build));
            h = mixHash(h, @intFromPtr(s.build.ctx));
            h = mixHash(h, if (s.build.build_ex) |p| @intFromPtr(p) else 0);
            h = mixHash(h, if (s.build.select) |p| @intFromPtr(p) else 0);
            h = mixHash(h, if (s.build.select_ctx) |p| @intFromPtr(p) else 0);
            h = mixHash(h, @intFromBool(s.build.ex));
            h = hashPayloads(h, s.build.payloads);
        },
        .command_object => |s| h = hashCommandSpec(h, s),
        .command_accelerators => |items| {
            h = mixHash(h, 0x4143_454C_0000_0000);
            for (items) |a| {
                h = mixHash(h, @as(u64, @intCast(a.key)));
                h = mixHash(h, @as(u64, @intCast(a.modifiers)));
                h = mixHash(h, @as(u64, @intFromBool(a.is_enabled)));
            }
        },
        .icon_element => |s| h = mixHash(h, hashNavIconSpec(s)),
        .swipe_items => |s| {
            h = mixHash(h, 0x5719_0000_5357_4950);
            h = mixHash(h, @as(u64, @as(u32, @bitCast(s.mode))));
            for (s.items) |it| {
                h = mixHash(h, std.hash.Wyhash.hash(0, it.text));
                h = mixHash(h, @as(u64, @as(u32, @bitCast(it.behavior))));
                h = mixHash(h, @intFromBool(it.icon.kind != .none));
                h = mixHash(h, std.hash.Wyhash.hash(0, it.icon.value));
                h = mixHash(h, if (it.invoked) |fnref| @intFromPtr(fnref.ctx) else 0);
                h = mixHash(h, if (it.invoked) |fnref| @intFromPtr(fnref.invoke) else 0);
                h = mixHash(h, @intFromBool(it.command != null));
                if (it.command) |c| h = hashCommandSpec(h, c);
                h = mixHash(h, if (it.command_ref) |ref| @intFromPtr(ref) else 0);
                h = mixHash(h, std.hash.Wyhash.hash(0, it.command_parameter orelse ""));
                h = hashGradient(h, it.background);
                h = hashGradient(h, it.foreground);
                h = item_style.mixKey(h, it.apply_style);
            }
        },
        .gradient => |g| h = hashGradient(h, g),
        .selector => |s| {
            h = mixHash(h, 0x5E1E_C701_0000_0000);
            for (s.rules) |r| {
                h = mixHash(h, std.hash.Wyhash.hash(0, r.token));
                h = mixHash(h, std.hash.Wyhash.hash(0, r.template));
            }
            h = mixHash(h, if (s.default_template) |d| std.hash.Wyhash.hash(0, d) else 0xDEF4_0170_DEAD_BEEF);
        },
    }
    return h;
}

fn hashCommandSpec(h0: u64, s: CommandSpec) u64 {
    var h = mixHash(h0, 0x5748_0043_4F4D_4D41);
    h = mixHash(h, std.hash.Wyhash.hash(0, s.label));
    h = mixHash(h, std.hash.Wyhash.hash(0, s.description));
    h = mixHash(h, hashNavIconSpec(s.icon));
    for (s.accelerators) |acc| {
        h = mixHash(h, @as(u64, @intCast(acc.key)));
        h = mixHash(h, @as(u64, @intCast(acc.modifiers)));
        h = mixHash(h, @intFromBool(acc.is_enabled));
    }
    return mixHash(h, s.accelerators.len);
}

fn hashGradient(h0: u64, g: ?GradientSpec) u64 {
    var h = h0;
    const spec = g orelse return mixHash(h, 0x4752_0000_4E55_4C4C);
    h = mixHash(h, 0x4752_0001_4E55_4C4C);
    for (spec.start_point) |x| h = mixHash(h, @as(u64, @as(u32, @bitCast(x))));
    for (spec.end_point) |x| h = mixHash(h, @as(u64, @as(u32, @bitCast(x))));
    for (spec.stops) |s| {
        h = mixHash(h, @as(u64, s.color));
        h = mixHash(h, @bitCast(s.offset));
    }
    return h;
}

fn mixHash(a: u64, b: u64) u64 {
    return (a ^ b) *% 0x9E3779B97F4A7C15;
}

pub fn hashPayloads(h0: u64, payloads: ?[]const CellPayload) u64 {
    var h = h0;
    if (payloads) |ps| {
        h = mixHash(h, 0x7A0A_0001_CE11);
        for (ps) |p| {
            h = mixHash(h, p.tag);
            for (p.fields) |f| {
                h = mixHash(h, std.hash.Wyhash.hash(0, f.name));
                switch (f.value) {
                    .text => |s| {
                        h = mixHash(h, 1);
                        h = mixHash(h, std.hash.Wyhash.hash(0, s));
                    },
                    .number => |n| {
                        h = mixHash(h, 2);
                        h = mixHash(h, @bitCast(n));
                    },
                    .flag => |b| {
                        h = mixHash(h, 3);
                        h = mixHash(h, @intFromBool(b));
                    },
                }
            }
        }
    } else h = mixHash(h, 0x7A0A_0000_D00D);
    return h;
}

fn hashNavItem(item: NavItem) u64 {
    var h: u64 = 0xcbf29ce484222325;
    h = (h ^ std.hash.Wyhash.hash(0, item.label)) *% 0x100000001b3;
    h = (h ^ std.hash.Wyhash.hash(0, item.tag)) *% 0x100000001b3;
    if (item.content) |b| {
        h = (h ^ 0xA1) *% 0x100000001b3;
        h = (h ^ @intFromPtr(b.build)) *% 0x100000001b3;
        h = (h ^ @intFromPtr(b.ctx)) *% 0x100000001b3;
        h = (h ^ (if (b.build_ex) |p| @intFromPtr(p) else 0)) *% 0x100000001b3;
        h = (h ^ (if (b.select) |p| @intFromPtr(p) else 0)) *% 0x100000001b3;
        h = (h ^ (if (b.select_ctx) |p| @intFromPtr(p) else 0)) *% 0x100000001b3;
        h = (h ^ @intFromBool(b.ex)) *% 0x100000001b3;
        h = mixHash(h, hashPayloads(0, b.payloads));
    } else h = (h ^ 0xA0) *% 0x100000001b3;
    h = (h ^ @as(u64, @as(u32, @bitCast(item.icon)))) *% 0x100000001b3;
    h = (h ^ std.hash.Wyhash.hash(0, item.tooltip)) *% 0x100000001b3;
    h = (h ^ @as(u64, @intFromBool(item.is_header))) *% 0x100000001b3;
    h = (h ^ @as(u64, @intFromBool(item.separator))) *% 0x100000001b3;
    h = item_style.mixKey(h, item.apply_style);
    h = (h ^ @as(u64, if (item.selects_on_invoked) |s| @intFromBool(s) else 2)) *% 0x100000001b3;
    h = (h ^ std.hash.Wyhash.hash(0, item.automation_name)) *% 0x100000001b3;
    h = (h ^ std.hash.Wyhash.hash(0, item.icon_animated)) *% 0x100000001b3;
    h = (h ^ std.hash.Wyhash.hash(0, item.fallback_glyph)) *% 0x100000001b3;
    if (item.badge) |b| {
        h = (h ^ 0xAB) *% 0x100000001b3;
        h = (h ^ @as(u64, @as(u32, @bitCast(b.value)))) *% 0x100000001b3;
        h = (h ^ std.hash.Wyhash.hash(0, b.style_key)) *% 0x100000001b3;
        h = (h ^ @as(u64, @intFromBool(b.opacity != null))) *% 0x100000001b3;
        if (b.opacity) |o| h = (h ^ @as(u64, @bitCast(o))) *% 0x100000001b3;
    }
    if (item.children.len != 0) {
        h = (h ^ 0xEE) *% 0x100000001b3;
        for (item.children) |c| h = mixHash(h, hashNavItem(c));
        h = (h ^ 0xFF) *% 0x100000001b3;
    }
    return h;
}

pub fn hashNavItemSpec(it: NavItemSpec) u64 {
    var h: u64 = 0xC0FF_EE00_4E41_5601;
    h = (h ^ std.hash.Wyhash.hash(0, it.header)) *% 0x100000001b3;
    h = (h ^ std.hash.Wyhash.hash(0, it.key)) *% 0x100000001b3;
    if (it.content) |b| {
        h = (h ^ 0xA1) *% 0x100000001b3;
        h = (h ^ @intFromPtr(b.build)) *% 0x100000001b3;
        h = (h ^ @intFromPtr(b.ctx)) *% 0x100000001b3;
        h = (h ^ (if (b.build_ex) |p| @intFromPtr(p) else 0)) *% 0x100000001b3;
        h = (h ^ (if (b.select) |p| @intFromPtr(p) else 0)) *% 0x100000001b3;
        h = (h ^ (if (b.select_ctx) |p| @intFromPtr(p) else 0)) *% 0x100000001b3;
        h = (h ^ @intFromBool(b.ex)) *% 0x100000001b3;
        h = mixHash(h, hashPayloads(0, b.payloads));
    } else h = (h ^ 0xA0) *% 0x100000001b3;
    h = (h ^ @as(u64, @backingInt(it.icon.kind))) *% 0x100000001b3;
    h = (h ^ std.hash.Wyhash.hash(0, it.icon.value)) *% 0x100000001b3;
    h = (h ^ @intFromBool(it.icon.monochrome)) *% 0x100000001b3;
    h = (h ^ @as(u64, if (it.is_closable) |c| @intFromBool(c) else 2)) *% 0x100000001b3;
    h = (h ^ std.hash.Wyhash.hash(0, it.automation_name)) *% 0x100000001b3;
    h = item_style.mixKey(h, it.apply_style);
    h = (h ^ std.hash.Wyhash.hash(0, it.tag)) *% 0x100000001b3;
    h = (h ^ @as(u64, @intFromBool(it.is_header))) *% 0x100000001b3;
    h = (h ^ @as(u64, @intFromBool(it.separator))) *% 0x100000001b3;
    h = (h ^ @as(u64, if (it.selects_on_invoked) |s| @intFromBool(s) else 2)) *% 0x100000001b3;
    h = (h ^ std.hash.Wyhash.hash(0, it.tooltip)) *% 0x100000001b3;
    if (it.badge) |b| {
        h = (h ^ 0xAB) *% 0x100000001b3;
        h = (h ^ @as(u64, @as(u32, @bitCast(b.value)))) *% 0x100000001b3;
        h = (h ^ std.hash.Wyhash.hash(0, b.style_key)) *% 0x100000001b3;
        h = (h ^ @as(u64, @intFromBool(b.opacity != null))) *% 0x100000001b3;
        if (b.opacity) |o| h = (h ^ @as(u64, @bitCast(o))) *% 0x100000001b3;
    } else h = (h ^ 0xA9) *% 0x100000001b3;
    if (it.children.len != 0) {
        h = (h ^ 0xEE) *% 0x100000001b3;
        for (it.children) |c| h = mixHash(h, hashNavItemSpec(c));
        h = (h ^ 0xFF) *% 0x100000001b3;
    }
    return h;
}

pub fn hashNavIconSpec(spec: NavIconSpec) u64 {
    var h: u64 = 0xC0FF_EE00_4943_4F4E;
    h = (h ^ @as(u64, @backingInt(spec.kind))) *% 0x100000001b3;
    h = (h ^ std.hash.Wyhash.hash(0, spec.value)) *% 0x100000001b3;
    h = (h ^ @as(u64, @intFromBool(spec.monochrome))) *% 0x100000001b3;
    return h;
}

pub fn validateNavItemSpec(it: NavItemSpec) error{ EmptyHeader, IconValueRequired }!void {
    if (it.header.len == 0 and it.key.len == 0 and !it.separator and !it.is_header)
        return error.EmptyHeader;
    if (it.icon.kind != .none and it.icon.value.len == 0)
        return error.IconValueRequired;
}

pub fn hashMenuItemSpec(it: MenuItemSpec) u64 {
    var h: u64 = 0x4D45_4E55_5F49_544D;
    h = (h ^ @as(u64, @intCast(@backingInt(it.kind)))) *% 0x100000001b3;
    h = (h ^ std.hash.Wyhash.hash(0, it.text)) *% 0x100000001b3;
    h = (h ^ @as(u64, @intFromBool(it.is_checked))) *% 0x100000001b3;
    h = (h ^ std.hash.Wyhash.hash(0, it.group_name)) *% 0x100000001b3;
    h = (h ^ @as(u64, @intFromBool(it.is_secondary))) *% 0x100000001b3;
    h = (h ^ @as(u64, @intFromBool(it.glyph != null))) *% 0x100000001b3;
    if (it.glyph) |g| h = (h ^ std.hash.Wyhash.hash(0, g)) *% 0x100000001b3;
    h = (h ^ hashNavIconSpec(it.icon)) *% 0x100000001b3;
    if (it.accelerators.len != 0) {
        h = (h ^ 0xAC) *% 0x100000001b3;
        for (it.accelerators) |acc| {
            h = (h ^ @as(u64, @intCast(@as(u32, @bitCast(acc.key))))) *% 0x100000001b3;
            h = (h ^ @as(u64, @intCast(@as(u32, @bitCast(acc.modifiers))))) *% 0x100000001b3;
            h = (h ^ @as(u64, @intFromBool(acc.is_enabled))) *% 0x100000001b3;
        }
        h = (h ^ 0xCE) *% 0x100000001b3;
    }
    if (it.access_key.len != 0)
        h = (h ^ std.hash.Wyhash.hash(0, it.access_key)) *% 0x100000001b3;
    h = item_style.mixKey(h, it.apply_style);
    if (it.children.len != 0) {
        h = (h ^ 0xEE) *% 0x100000001b3;
        for (it.children) |c| h = mixHash(h, hashMenuItemSpec(c));
        h = (h ^ 0xFF) *% 0x100000001b3;
    }
    return h;
}

pub fn validateMenuItemSpec(it: MenuItemSpec) error{ InvalidKind, IconValueRequired, EmptySubmenu }!void {
    const kind_int: i32 = @backingInt(it.kind);
    if (kind_int < 0 or kind_int > @as(i32, @backingInt(MenuItemKind.split)))
        return error.InvalidKind;
    if ((it.kind == .submenu or it.kind == .split) and it.children.len == 0)
        return error.EmptySubmenu;
    if (it.icon.kind != .none and it.icon.value.len == 0)
        return error.IconValueRequired;
}

fn hashTreeNode(node: TreeNodeSpec) u64 {
    var h: u64 = 0x9E3779B97F4A7C15;
    h = (h ^ std.hash.Wyhash.hash(0, node.key)) *% 0x100000001b3;
    h = (h ^ std.hash.Wyhash.hash(0, node.token)) *% 0x100000001b3;
    h = (h ^ @as(u64, @intFromBool(node.is_expanded))) *% 0x100000001b3;
    h = (h ^ @as(u64, @intFromBool(node.has_unrealized_children))) *% 0x100000001b3;
    if (node.children.len != 0) {
        h = (h ^ 0xE1) *% 0x100000001b3;
        for (node.children) |c| h = mixHash(h, hashTreeNode(c));
        h = (h ^ 0xF2) *% 0x100000001b3;
    }
    return h;
}

pub const TreeNodeSpec = struct {
    key: []const u8,
    token: []const u8,
    children: []const TreeNodeSpec = &.{},
    is_expanded: bool = false,
    has_unrealized_children: bool = false,
};

pub const NavIcon = i32;

pub const nav_settings_tag = "__zigwinui-reactor.navigationview.settings__";

pub const nav_settings_selected_ordinal: i32 = -2;

pub const NavItem = struct {
    label: []const u8,
    tag: []const u8,
    content: ?CellBuildRef = null,
    children: []const NavItem = &.{},
    icon: NavIcon = 0,
    tooltip: []const u8 = "",
    selects_on_invoked: ?bool = null,
    is_header: bool = false,
    separator: bool = false,
    badge: ?NavBadge = null,
    automation_name: []const u8 = "",
    icon_animated: []const u8 = "",
    fallback_glyph: []const u8 = "",
    apply_style: ?[]const u8 = null,
};

pub const NavBadge = struct {
    value: i32 = 0,
    style_key: []const u8 = "",
    opacity: ?f64 = null,
};

pub const NavIconSpec = struct {
    pub const Kind = enum { none, symbol, bitmap, font };
    kind: Kind = .none,
    value: []const u8 = "",
    monochrome: bool = false,
};

pub const NavItemSpec = struct {
    header: []const u8,
    key: []const u8 = "",
    content: ?CellBuildRef = null,
    icon: NavIconSpec = .{},
    is_closable: ?bool = null,
    automation_name: []const u8 = "",
    apply_style: ?[]const u8 = null,
    tag: []const u8 = "",
    children: []const NavItemSpec = &.{},
    badge: ?NavBadge = null,
    tooltip: []const u8 = "",
    selects_on_invoked: ?bool = null,
    is_header: bool = false,
    separator: bool = false,
};

pub const MenuItemKind = enum(i32) {
    plain = 0,
    separator = 1,
    toggle = 2,
    radio = 3,
    submenu = 4,
    split = 5,
};

pub const MenuItemSpec = struct {
    text: []const u8,
    click: ?HandlerRef = null,
    glyph: ?[]const u8 = null,
    is_secondary: bool = false,
    kind: MenuItemKind = .plain,
    is_checked: bool = false,
    group_name: []const u8 = "",
    children: []const MenuItemSpec = &.{},
    icon: NavIconSpec = .{},
    accelerators: []const KeyboardAcceleratorData = &.{},
    access_key: []const u8 = "",
    apply_style: ?[]const u8 = null,
};

pub const GradientStopSpec = struct {
    color: u32,
    offset: f64,
};

pub const GradientSpec = struct {
    start_point: [2]f32 = .{ 0, 0 },
    end_point: [2]f32 = .{ 0, 1 },
    stops: []const GradientStopSpec = &.{},
};

pub const SwipeItemSpec = struct {
    text: []const u8 = "",
    behavior: i32 = 0,
    icon: NavIconSpec = .{},
    background: ?GradientSpec = null,
    foreground: ?GradientSpec = null,
    invoked: ?HandlerRef = null,
    command: ?CommandSpec = null,
    command_ref: ?*RefSlot = null,
    command_parameter: ?[]const u8 = null,
    apply_style: ?[]const u8 = null,
};

pub const SwipeItemsSpec = struct {
    mode: i32 = 0,
    items: []const SwipeItemSpec = &.{},
};

pub fn parseSwipeMode(raw: i32) error{InvalidSwipeMode}!i32 {
    if (raw < 0 or raw > 1) return error.InvalidSwipeMode;
    return raw;
}

pub fn parseSwipeBehavior(raw: i32) error{InvalidSwipeBehavior}!i32 {
    if (raw < 0 or raw > 2) return error.InvalidSwipeBehavior;
    return raw;
}

pub fn validateSwipeItems(spec: SwipeItemsSpec) !void {
    _ = try parseSwipeMode(spec.mode);
    for (spec.items) |it| {
        _ = try parseSwipeBehavior(it.behavior);
        if (it.command) |c| try validateCommandSpec(c);
        if (it.background) |g| try validateGradient(g);
        if (it.foreground) |g| try validateGradient(g);
    }
}

pub fn validateGradient(g: GradientSpec) !void {
    if (g.stops.len == 0) return error.EmptyGradient;
    for (g.stops) |s| {
        if (!std.math.isFinite(s.offset) or s.offset < 0 or s.offset > 1)
            return error.InvalidGradientOffset;
    }
    for (g.start_point) |x| if (!std.math.isFinite(x)) return error.InvalidGradientPoint;
    for (g.end_point) |x| if (!std.math.isFinite(x)) return error.InvalidGradientPoint;
}

pub const GridDefs = struct {
    rows: []const GridLength,
    columns: []const GridLength,
};

pub const GridLength = struct {
    value: f64,
    unit: GridUnit,
    pub const GridUnit = enum(i32) { auto = 0, pixel = 1, star = 2 };
};

pub const RelationId = enum {
    content,
    child,
    generated,
    header,
    flyout,
};

pub fn isGeneratedRelation(rel: RelationId) bool {
    return rel == .generated;
}

pub const EventId = enum {
    click,
    checked,
    unchecked,
    toggled,
    text_changed,
    value_changed,
    selection_changed,
    item_invoked,
    got_focus,
    lost_focus,
    selector_bar_selection_changed,
    nav_back_requested,
    title_back_requested,
    pivot_selection_changed,
    tab_view_selection_changed,
    rating_value_changed,
    radio_buttons_selection_changed,
    tsb_is_checked_changed,
    indeterminate,
    color_picker_color_changed,
    date_changed,
    items_view_selection_changed,
    items_view_item_invoked,
    rich_edit_text_changed,
    number_box_value_changed,
    info_bar_closing,
    info_bar_closed,
    key_down,
    key_up,
    item_click,
    loaded,
    text_submitted,
    is_text_trimmed_changed,
    tree_view_item_invoked,
    tree_view_expanding,
    grid_view_selection_changed,
    drag_items_starting,
    drag_enter,
    drag_over,
    drop,
    popup_closed,
    element_prepared,
    element_clearing,
    password_changed,
    asb_suggestion_chosen,
    asb_query_submitted,
    annotated_scroll_bar_detail_label_requested,
    pips_pager_selected_index_changed,
    scroll_animation_starting,
    scroll_viewer_view_changed,
    manipulation_completed,
    pointer_entered,
    pointer_exited,
    semantic_zoom_view_change_started,
    semantic_zoom_view_change_completed,
    breadcrumb_bar_item_clicked,
    tab_view_add_tab_button_click,
    tab_view_tab_close_requested,
    navigation_view_selection_changed,
    bring_into_view_requested,
    keyboard_accelerator_invoked,
    xaml_ui_command_execute,
    teaching_tip_closed,
    tab_view_tab_tear_out_requested,
    tab_view_tab_tear_out_window_requested,
    tab_view_external_torn_out_tabs_dropping,
    tab_view_external_torn_out_tabs_dropped,
    tab_view_tab_dropped_outside,
    context_requested,
    swipe_item_invoked,
    container_content_changing,
    access_key_invoked,
    access_key_display_requested,
    title_pane_toggle_requested,
    items_repeater_size_changed,
    scroll_viewer_view_changed_intermediate,
    flyout_opening,
    tree_view_item_drag_starting,
};

pub const KeyboardAcceleratorData = struct {
    key: i32,
    modifiers: i32 = 0,
    is_enabled: bool = true,
};

pub fn accelerator(key: i32, modifiers: i32) KeyboardAcceleratorData {
    return .{ .key = key, .modifiers = modifiers };
}

pub const CommandSpec = struct {
    label: []const u8,
    description: []const u8 = "",
    icon: NavIconSpec = .{},
    accelerators: []const KeyboardAcceleratorData = &.{},
    on_execute: ?HandlerRef = null,
};

pub const SelectorRule = struct {
    token: []const u8,
    template: []const u8,
};

pub const SelectorSpec = struct {
    rules: []const SelectorRule = &.{},
    default_template: ?[]const u8 = null,
};

pub fn validateCommandSpec(spec: CommandSpec) error{InvalidCommandSpec}!void {
    if (spec.label.len == 0) return error.InvalidCommandSpec;
}

pub const NavChrome = struct {
    ctx: *anyopaque,
    can_go_back: *const fn (ctx: *anyopaque) bool,
    go_back: *const fn (ctx: *anyopaque) bool,
    navigate_tag: ?*const fn (ctx: *anyopaque, tag: []const u8) bool = null,
    is_pane_open: ?*const fn (ctx: *anyopaque) bool = null,
    toggle_pane: ?*const fn (ctx: *anyopaque) bool = null,
};

pub const RefSlot = struct {
    obj: ?*anyopaque = null,
};

pub const FocusState = enum(i32) {
    unfocused = 0,
    pointer = 1,
    keyboard = 2,
    programmatic = 3,
};

pub const ImageCommand = enum { play, stop };

pub const Mutation = union(enum) {
    create: struct {
        id: ObjectId,
        kind: ObjectKind,
        ref: ?*RefSlot = null,
        xaml: []const u8 = "",
        class_name: []const u8 = "",
        descriptor: ?usize = null,
        command_specs: ?[]const MenuItemSpec = null,
    },
    set_prop: struct {
        id: ObjectId,
        prop: PropertyId,
        value: Value,
        gen_slot: ?usize = null,
    },
    set_relation: struct {
        id: ObjectId,
        rel: RelationId,
        child: ?ObjectId,
        gen_slot: ?usize = null,
    },
    insert_child: struct { parent: ObjectId, index: usize, child: ObjectId },
    remove_child: struct { parent: ObjectId, child: ObjectId },
    add_event: struct { id: ObjectId, event: EventId, handler: HandlerRef },
    focus: struct { ref: *RefSlot, state: FocusState },
    image_command: struct { ref: *RefSlot, action: ImageCommand },
    remove_event: struct { id: ObjectId, event: EventId },
    destroy: struct { id: ObjectId, ref: ?*RefSlot = null },
};

pub const HandlerRef = struct {
    ctx: *anyopaque,
    invoke: *const fn (
        ctx: *anyopaque,
        sender: ?*anyopaque,
        args: ?*anyopaque,
    ) callconv(.winapi) u32,
};

pub const CellBuildRef = struct {
    build: *const anyopaque,
    ctx: *anyopaque,
    build_ex: ?*const anyopaque = null,
    select: ?*const anyopaque = null,
    select_ctx: ?*anyopaque = null,
    payloads: ?[]const CellPayload = null,
    rebind: ?*const anyopaque = null,
    ex: bool = false,
};

pub const CellFieldValue = union(enum) {
    text: []const u8,
    number: f64,
    flag: bool,
};
pub const CellField = struct {
    name: []const u8,
    value: CellFieldValue,
};
pub const CellPayload = struct {
    tag: u32 = 0,
    fields: []const CellField = &.{},
};

pub const PayloadView = struct {
    items: []const CellPayload = &.{},

    pub fn at(self: *const PayloadView, index: i32) CellPayload {
        if (index < 0) return .{};
        const i: usize = @intCast(index);
        if (i >= self.items.len) return .{};
        return self.items[i];
    }
};

pub const KeyedItems = struct {
    items: []const []const u8,
    keys: []const []const u8,
    payloads: ?[]const CellPayload = null,
};

pub const MutationAdapter = struct {
    ptr: *anyopaque,
    vtbl: *const Vtbl,

    pub const Vtbl = struct {
        apply: *const fn (self: *anyopaque, mutations: []const Mutation) anyerror!void,
    };

    pub fn apply(self: MutationAdapter, mutations: []const Mutation) !void {
        return self.vtbl.apply(self.ptr, mutations);
    }

    pub fn init(ptr: *anyopaque, vtbl: *const Vtbl) MutationAdapter {
        return .{ .ptr = ptr, .vtbl = vtbl };
    }
};

test "Mutation size and tag sanity" {
    try std.testing.expectEqual(@as(usize, 4), @sizeOf(ObjectId));
    try std.testing.expectEqual(@as(usize, 1), @sizeOf(PropertyId));
    try std.testing.expect(@sizeOf(EventId) <= 1);
    try std.testing.expect(@bitSizeOf(EventId) <= 128);
}

test "pip_style hashes by setter content (no pointer, no slot alias)" {
    const a = Value{ .pip_style = .{ .width = 10, .height = 10 } };
    const same = Value{ .pip_style = .{ .width = 10, .height = 10 } };
    try std.testing.expectEqual(hashGeneratedValue(a), hashGeneratedValue(same));
    const wider = Value{ .pip_style = .{ .width = 12, .height = 10 } };
    try std.testing.expect(hashGeneratedValue(a) != hashGeneratedValue(wider));
    const with_margin = Value{ .pip_style = .{ .width = 10, .height = 10, .margin = .{ 2, 2, 2, 2 } } };
    try std.testing.expect(hashGeneratedValue(a) != hashGeneratedValue(with_margin));
    const with_brush = Value{ .pip_style = .{ .width = 10, .height = 10, .foreground = 0xFFFF0000 } };
    try std.testing.expect(hashGeneratedValue(a) != hashGeneratedValue(with_brush));
    try std.testing.expect(hashGeneratedValue(a) != hashGeneratedValue(Value{ .pip_style = .{} }));
    try std.testing.expect(hashGeneratedValue(Value{ .pip_style = .{} }) !=
        hashGeneratedValue(Value{ .container_margin = .{ 0, 0, 0, 0 } }));
}

test "geometry object-DP values hash by content across all child variants" {
    const a = Value{ .geometry_children = &.{.{ .rect = .{ 0, 0, 10, 10 } }} };
    const b = Value{ .geometry_children = &.{.{ .rect = .{ 0, 0, 10, 10 } }} };
    const c = Value{ .geometry_children = &.{.{ .rect = .{ 0, 0, 20, 10 } }} };
    try std.testing.expectEqual(hashGeneratedValue(a), hashGeneratedValue(b));
    try std.testing.expect(hashGeneratedValue(a) != hashGeneratedValue(c));
    const g = Value{ .geometry_group = &.{.{ .rect = .{ 1, 2, 3, 4 } }} };
    const g2 = Value{ .geometry_group = &.{.{ .rect = .{ 1, 2, 3, 5 } }} };
    try std.testing.expect(hashGeneratedValue(g) != hashGeneratedValue(g2));
    try std.testing.expect(hashGeneratedValue(a) != hashGeneratedValue(g));

    const line = Value{ .geometry_children = &.{.{ .line_geometry = .{
        .start = .{ 10, 10 },
        .end = .{ 50, 30 },
    } }} };
    const line_moved_end = Value{ .geometry_children = &.{.{ .line_geometry = .{
        .start = .{ 10, 10 },
        .end = .{ 50, 31 },
    } }} };
    try std.testing.expect(hashGeneratedValue(line) != hashGeneratedValue(line_moved_end));

    const ellipse = Value{ .geometry_children = &.{.{ .ellipse_geometry = .{
        .center = .{ 40, 70 },
        .radius_x = 12,
        .radius_y = 6,
    } }} };
    const ellipse_rx = Value{ .geometry_children = &.{.{ .ellipse_geometry = .{
        .center = .{ 40, 70 },
        .radius_x = 13,
        .radius_y = 6,
    } }} };
    const ellipse_ry = Value{ .geometry_children = &.{.{ .ellipse_geometry = .{
        .center = .{ 40, 70 },
        .radius_x = 12,
        .radius_y = 7,
    } }} };
    try std.testing.expect(hashGeneratedValue(ellipse) != hashGeneratedValue(ellipse_rx));
    try std.testing.expect(hashGeneratedValue(ellipse) != hashGeneratedValue(ellipse_ry));

    const rect_variant = Value{ .geometry_children = &.{.{ .rectangle_geometry = .{
        .rect = .{ 30, 55, 100, 30 },
    } }} };
    try std.testing.expect(hashGeneratedValue(rect_variant) !=
        hashGeneratedValue(.{ .geometry_children = &.{.{ .rectangle_geometry = .{
            .rect = .{ 30, 55, 100, 31 },
        } }} }));

    const zero_ellipse = Value{ .geometry_children = &.{.{ .ellipse_geometry = .{
        .center = .{ 0, 0 },
        .radius_x = 0,
        .radius_y = 0,
    } }} };
    const zero_rect = Value{ .geometry_children = &.{.{ .rectangle_geometry = .{
        .rect = .{ 0, 0, 0, 0 },
    } }} };
    try std.testing.expect(hashGeneratedValue(zero_ellipse) != hashGeneratedValue(zero_rect));
}

test "#271 negative: invalid geometry children are rejected before COM" {
    try std.testing.expect(!validGeometryChild(.{ .line_geometry = .{
        .start = .{ std.math.nan(f64), 0 },
        .end = .{ 50, 30 },
    } }));
    try std.testing.expect(!validGeometryChild(.{ .ellipse_geometry = .{
        .center = .{ 40, std.math.inf(f64) },
        .radius_x = 12,
        .radius_y = 6,
    } }));
    try std.testing.expect(!validGeometryChild(.{ .ellipse_geometry = .{
        .center = .{ 40, 70 },
        .radius_x = -1,
        .radius_y = 6,
    } }));
    try std.testing.expect(!validGeometryChild(.{ .ellipse_geometry = .{
        .center = .{ 40, 70 },
        .radius_x = 12,
        .radius_y = geometry_coord_limit + 1,
    } }));
    try std.testing.expect(validGeometryChild(.{ .ellipse_geometry = .{
        .center = .{ 40, 70 },
        .radius_x = 0,
        .radius_y = 0,
    } }));
    try std.testing.expect(validGeometryChild(.{ .line_geometry = .{
        .start = .{ 10, 10 },
        .end = .{ 50, 30 },
    } }));
    try std.testing.expect(validGeometryChild(.{ .rectangle_geometry = .{
        .rect = .{ 30, 55, 100, 30 },
    } }));
    try std.testing.expect(validGeometryChild(.{ .rect = .{ 0, 0, 10, 10 } }));
    try std.testing.expect(!validGeometryChild(.{ .rect = .{ 0, 0, -5, 10 } }));
}

test "semantic_zoom_views hashes by ref identity, not transient obj pointers" {
    var in_a = RefSlot{};
    var out_a = RefSlot{};
    var in_b = RefSlot{};
    const a = Value{ .semantic_zoom_views = .{ .zoomed_in = &in_a, .zoomed_out = &out_a } };
    const same = Value{ .semantic_zoom_views = .{ .zoomed_in = &in_a, .zoomed_out = &out_a } };
    try std.testing.expectEqual(hashGeneratedValue(a), hashGeneratedValue(same));
    const other = Value{ .semantic_zoom_views = .{ .zoomed_in = &in_b, .zoomed_out = &out_a } };
    try std.testing.expect(hashGeneratedValue(a) != hashGeneratedValue(other));
    const swapped = Value{ .semantic_zoom_views = .{ .zoomed_in = &out_a, .zoomed_out = &in_a } };
    try std.testing.expect(hashGeneratedValue(a) != hashGeneratedValue(swapped));
    in_a.obj = @ptrFromInt(0x1234);
    try std.testing.expectEqual(hashGeneratedValue(a), hashGeneratedValue(same));
}

test "semantic_zoom_views hashes the two grouped sources by content (memo)" {
    var in_a = RefSlot{};
    var out_a = RefSlot{};
    const g_in = [_]GroupedItems.Group{.{ .key = "A", .items = &.{
        "A-0", "A-1",
    } }};
    const g_out = [_]GroupedItems.Group{.{ .key = "B", .items = &.{"B-0"} }};
    const base = Value{ .semantic_zoom_views = .{
        .zoomed_in = &in_a,
        .zoomed_out = &out_a,
        .zoomed_in_groups = .{ .groups = &g_in },
        .zoomed_out_groups = .{ .groups = &g_out },
    } };
    const g_in_copy = [_]GroupedItems.Group{.{ .key = "A", .items = &.{
        "A-0", "A-1",
    } }};
    const g_out_copy = [_]GroupedItems.Group{.{ .key = "B", .items = &.{"B-0"} }};
    const same = Value{ .semantic_zoom_views = .{
        .zoomed_in = &in_a,
        .zoomed_out = &out_a,
        .zoomed_in_groups = .{ .groups = &g_in_copy },
        .zoomed_out_groups = .{ .groups = &g_out_copy },
    } };
    try std.testing.expectEqual(hashGeneratedValue(base), hashGeneratedValue(same));

    const g_in_changed = [_]GroupedItems.Group{.{ .key = "A", .items = &.{
        "A-0", "A-2",
    } }};
    const changed_in = Value{ .semantic_zoom_views = .{
        .zoomed_in = &in_a,
        .zoomed_out = &out_a,
        .zoomed_in_groups = .{ .groups = &g_in_changed },
        .zoomed_out_groups = .{ .groups = &g_out },
    } };
    try std.testing.expect(hashGeneratedValue(base) != hashGeneratedValue(changed_in));
    const g_out_changed = [_]GroupedItems.Group{.{ .key = "B", .items = &.{"B-1"} }};
    const changed_out = Value{ .semantic_zoom_views = .{
        .zoomed_in = &in_a,
        .zoomed_out = &out_a,
        .zoomed_in_groups = .{ .groups = &g_in },
        .zoomed_out_groups = .{ .groups = &g_out_changed },
    } };
    try std.testing.expect(hashGeneratedValue(base) != hashGeneratedValue(changed_out));

    const nil_groups = Value{ .semantic_zoom_views = .{
        .zoomed_in = &in_a,
        .zoomed_out = &out_a,
    } };
    const empty_groups = Value{ .semantic_zoom_views = .{
        .zoomed_in = &in_a,
        .zoomed_out = &out_a,
        .zoomed_in_groups = .{ .groups = &.{} },
        .zoomed_out_groups = .{ .groups = &.{} },
    } };
    try std.testing.expect(hashGeneratedValue(nil_groups) != hashGeneratedValue(empty_groups));
    try std.testing.expect(hashGeneratedValue(base) != hashGeneratedValue(nil_groups));
}

test "shadow attach hashes by receivers and translation" {
    var r1: RefSlot = .{};
    var r2: RefSlot = .{};
    const base = Value{ .shadow = .{ .receivers = &.{&r1}, .translation = 32 } };
    const same = Value{ .shadow = .{ .receivers = &.{&r1}, .translation = 32 } };
    const other_z = Value{ .shadow = .{ .receivers = &.{&r1}, .translation = 48 } };
    const other_r = Value{ .shadow = .{ .receivers = &.{&r2}, .translation = 32 } };
    try std.testing.expectEqual(hashGeneratedValue(base), hashGeneratedValue(same));
    try std.testing.expect(hashGeneratedValue(base) != hashGeneratedValue(other_z));
    try std.testing.expect(hashGeneratedValue(base) != hashGeneratedValue(other_r));
}

test "object-attached tool_tip construction params hash by content" {
    const spec = ToolTipAttach{
        .content = "Offset information.",
        .vertical_offset = -80,
        .placement = @backingInt(ToolTipPlacement.right),
        .placement_rect = .{ 0, 0, 400, 266 },
        .full_description = "Offset tooltip",
    };
    const dup_content = "Offset information.";
    const spec_copy = ToolTipAttach{
        .content = dup_content,
        .vertical_offset = -80,
        .placement = @backingInt(ToolTipPlacement.right),
        .placement_rect = .{ 0, 0, 400, 266 },
        .full_description = "Offset tooltip",
    };
    const a = Value{ .tool_tip = spec };
    const b = Value{ .tool_tip = spec_copy };
    try std.testing.expectEqual(hashGeneratedValue(a), hashGeneratedValue(b));

    var changed = spec;
    changed.content = "Other text.";
    try std.testing.expect(hashGeneratedValue(.{ .tool_tip = changed }) != hashGeneratedValue(a));
    changed = spec;
    changed.vertical_offset = null;
    try std.testing.expect(hashGeneratedValue(.{ .tool_tip = changed }) != hashGeneratedValue(a));
    changed = spec;
    changed.placement = @backingInt(ToolTipPlacement.bottom);
    try std.testing.expect(hashGeneratedValue(.{ .tool_tip = changed }) != hashGeneratedValue(a));
    changed = spec;
    changed.placement_rect = .{ 0, 0, 400, 267 };
    try std.testing.expect(hashGeneratedValue(.{ .tool_tip = changed }) != hashGeneratedValue(a));
    changed = spec;
    changed.full_description = null;
    try std.testing.expect(hashGeneratedValue(.{ .tool_tip = changed }) != hashGeneratedValue(a));

    try std.testing.expect(hashGeneratedValue(.{ .text = spec.content }) != hashGeneratedValue(a));
}

test "declarative rich_inline hashes by runs, styles, links, images and margin" {
    const runs = [_]RichRunSpec{
        .{ .text = "Hello", .bold = true },
        .{ .text = "world", .link = .{ .uri = "https://example.com" } },
    };
    const paras = [_]RichParagraphSpec{.{ .runs = &runs, .margin = .{ 0, 0, 0, 4 } }};
    const base = Value{ .rich_inline = .{ .paragraphs = &paras } };
    const copy = Value{ .rich_inline = .{ .paragraphs = &paras } };
    try std.testing.expectEqual(hashGeneratedValue(base), hashGeneratedValue(copy));

    const other_runs = [_]RichRunSpec{
        .{ .text = "Hello", .bold = false },
        .{ .text = "world", .link = .{ .uri = "https://example.com" } },
    };
    const other_paras = [_]RichParagraphSpec{.{ .runs = &other_runs, .margin = .{ 0, 0, 0, 4 } }};
    try std.testing.expect(hashGeneratedValue(.{ .rich_inline = .{ .paragraphs = &other_paras } }) != hashGeneratedValue(base));

    const other_text = [_]RichRunSpec{
        .{ .text = "Hello!", .bold = true },
        .{ .text = "world", .link = .{ .uri = "https://example.com" } },
    };
    const text_paras = [_]RichParagraphSpec{.{ .runs = &other_text, .margin = .{ 0, 0, 0, 4 } }};
    try std.testing.expect(hashGeneratedValue(.{ .rich_inline = .{ .paragraphs = &text_paras } }) != hashGeneratedValue(base));

    const no_margin = [_]RichParagraphSpec{.{ .runs = &runs }};
    try std.testing.expect(hashGeneratedValue(.{ .rich_inline = .{ .paragraphs = &no_margin } }) != hashGeneratedValue(base));

    try std.testing.expect(hashGeneratedValue(.{ .text = "Hello world" }) != hashGeneratedValue(base));
}

test "nav badge opacity hashes by content (null distinct from any f64)" {
    const base = Value{ .nav_items = &.{.{
        .label = "Inbox",
        .tag = "inbox",
        .badge = .{ .value = 3, .opacity = 0.5 },
    }} };
    const same = Value{ .nav_items = &.{.{
        .label = "Inbox",
        .tag = "inbox",
        .badge = .{ .value = 3, .opacity = 0.5 },
    }} };
    try std.testing.expectEqual(hashGeneratedValue(base), hashGeneratedValue(same));

    const changed = Value{ .nav_items = &.{.{
        .label = "Inbox",
        .tag = "inbox",
        .badge = .{ .value = 3, .opacity = 0.25 },
    }} };
    try std.testing.expect(hashGeneratedValue(changed) != hashGeneratedValue(base));

    const unset = Value{ .nav_items = &.{.{
        .label = "Inbox",
        .tag = "inbox",
        .badge = .{ .value = 3 },
    }} };
    try std.testing.expect(hashGeneratedValue(unset) != hashGeneratedValue(base));
    const full = Value{ .nav_items = &.{.{
        .label = "Inbox",
        .tag = "inbox",
        .badge = .{ .value = 3, .opacity = 1.0 },
    }} };
    try std.testing.expect(hashGeneratedValue(full) != hashGeneratedValue(unset));
    const nan = Value{ .nav_items = &.{.{
        .label = "Inbox",
        .tag = "inbox",
        .badge = .{ .value = 3, .opacity = std.math.nan(f64) },
    }} };
    try std.testing.expect(hashGeneratedValue(nan) != hashGeneratedValue(unset));
}

test "#259 nav item icon_animated/fallback_glyph participate in content hash" {
    const base = Value{ .nav_items = &.{.{
        .label = "Game Settings",
        .tag = "game-settings",
        .icon_animated = "AnimatedSettingsVisualSource",
        .fallback_glyph = "\u{E713}",
    }} };
    const same = Value{ .nav_items = &.{.{
        .label = "Game Settings",
        .tag = "game-settings",
        .icon_animated = "AnimatedSettingsVisualSource",
        .fallback_glyph = "\u{E713}",
    }} };
    try std.testing.expectEqual(hashGeneratedValue(base), hashGeneratedValue(same));

    const other_source = Value{ .nav_items = &.{.{
        .label = "Game Settings",
        .tag = "game-settings",
        .icon_animated = "AnimatedFindVisualSource",
        .fallback_glyph = "\u{E713}",
    }} };
    try std.testing.expect(hashGeneratedValue(other_source) != hashGeneratedValue(base));

    const other_fallback = Value{ .nav_items = &.{.{
        .label = "Game Settings",
        .tag = "game-settings",
        .icon_animated = "AnimatedSettingsVisualSource",
        .fallback_glyph = "\u{E790}",
    }} };
    try std.testing.expect(hashGeneratedValue(other_fallback) != hashGeneratedValue(base));

    const symbol_only = Value{ .nav_items = &.{.{
        .label = "Game Settings",
        .tag = "game-settings",
        .icon = 1,
    }} };
    try std.testing.expect(hashGeneratedValue(symbol_only) != hashGeneratedValue(base));
}

test "tree_nodes hashes by content; key/token/topology/expanded all participate" {
    const flat = Value{ .tree_nodes = &.{
        .{ .key = "a", .token = "folder" },
        .{ .key = "b", .token = "file" },
    } };
    const same = Value{ .tree_nodes = &.{
        .{ .key = "a", .token = "folder" },
        .{ .key = "b", .token = "file" },
    } };
    try std.testing.expectEqual(hashGeneratedValue(flat), hashGeneratedValue(same));

    const nested = Value{ .tree_nodes = &.{.{
        .key = "a",
        .token = "folder",
        .children = &.{.{ .key = "b", .token = "file" }},
    }} };
    try std.testing.expect(hashGeneratedValue(nested) != hashGeneratedValue(flat));

    const other_key = Value{ .tree_nodes = &.{
        .{ .key = "z", .token = "folder" },
        .{ .key = "b", .token = "file" },
    } };
    const other_token = Value{ .tree_nodes = &.{
        .{ .key = "a", .token = "file" },
        .{ .key = "b", .token = "file" },
    } };
    const expanded = Value{ .tree_nodes = &.{
        .{ .key = "a", .token = "folder", .is_expanded = true },
        .{ .key = "b", .token = "file" },
    } };
    try std.testing.expect(hashGeneratedValue(other_key) != hashGeneratedValue(flat));
    try std.testing.expect(hashGeneratedValue(other_token) != hashGeneratedValue(flat));
    try std.testing.expect(hashGeneratedValue(expanded) != hashGeneratedValue(flat));
    try std.testing.expect(hashGeneratedValue(Value{ .text = "" }) != hashGeneratedValue(flat));
}

test "hashPayloads is stable, tag/value sensitive, nil distinct from empty" {
    const a = [_]CellPayload{.{
        .tag = 1,
        .fields = &.{
            .{ .name = "title", .value = .{ .text = "x" } },
            .{ .name = "n", .value = .{ .number = 2.5 } },
            .{ .name = "ok", .value = .{ .flag = true } },
        },
    }};
    const same = [_]CellPayload{.{
        .tag = 1,
        .fields = &.{
            .{ .name = "title", .value = .{ .text = "x" } },
            .{ .name = "n", .value = .{ .number = 2.5 } },
            .{ .name = "ok", .value = .{ .flag = true } },
        },
    }};
    const other_tag = [_]CellPayload{.{ .tag = 2, .fields = a[0].fields }};
    const other_num = [_]CellPayload{.{
        .tag = 1,
        .fields = &.{
            .{ .name = "title", .value = .{ .text = "x" } },
            .{ .name = "n", .value = .{ .number = 3.5 } },
            .{ .name = "ok", .value = .{ .flag = true } },
        },
    }};
    try std.testing.expectEqual(hashPayloads(0, &a), hashPayloads(0, &same));
    try std.testing.expect(hashPayloads(0, &a) != hashPayloads(0, &other_tag));
    try std.testing.expect(hashPayloads(0, &a) != hashPayloads(0, &other_num));
    try std.testing.expect(hashPayloads(0, null) != hashPayloads(0, &.{}));
}

test "cell_builder and keyed_items values hash their typed payloads" {
    var ctx: i32 = 0;
    const base = CellBuildRef{ .build = @ptrCast(&hashPayloads), .ctx = &ctx };
    const with_payloads = CellBuildRef{
        .build = base.build,
        .ctx = base.ctx,
        .payloads = &.{.{ .tag = 5 }},
    };
    try std.testing.expect(
        hashGeneratedValue(Value{ .cell_builder = base }) !=
            hashGeneratedValue(Value{ .cell_builder = with_payloads }),
    );
    const items = [_][]const u8{"a"};
    const keys = [_][]const u8{"k"};
    const plain = Value{ .keyed_items = .{ .items = &items, .keys = &keys } };
    const typed = Value{ .keyed_items = .{ .items = &items, .keys = &keys, .payloads = &.{.{ .tag = 9 }} } };
    try std.testing.expect(hashGeneratedValue(plain) != hashGeneratedValue(typed));
}

test "annotated_scroll_controller_link hashes both ends and direction (reconcile memo)" {
    const base = Value{ .annotated_scroll_controller_link = .{
        .bar_name = "bar",
        .scroll_view_name = "scroller",
    } };
    const same = Value{ .annotated_scroll_controller_link = .{
        .bar_name = "bar",
        .scroll_view_name = "scroller",
    } };
    try std.testing.expectEqual(hashGeneratedValue(base), hashGeneratedValue(same));
    const other_bar = Value{ .annotated_scroll_controller_link = .{
        .bar_name = "other",
        .scroll_view_name = "scroller",
    } };
    const other_view = Value{ .annotated_scroll_controller_link = .{
        .bar_name = "bar",
        .scroll_view_name = "other",
    } };
    const other_dir = Value{ .annotated_scroll_controller_link = .{
        .bar_name = "bar",
        .scroll_view_name = "scroller",
        .direction = .scroll_view_to_bar,
    } };
    try std.testing.expect(hashGeneratedValue(base) != hashGeneratedValue(other_bar));
    try std.testing.expect(hashGeneratedValue(base) != hashGeneratedValue(other_view));
    try std.testing.expect(hashGeneratedValue(base) != hashGeneratedValue(other_dir));
    try std.testing.expect(hashGeneratedValue(base) != hashGeneratedValue(.{ .str = "bar" }));
}

test "annotated_labels content hash: name/offset edits and empty set are distinct" {
    const base = Value{ .annotated_labels = &.{
        .{ .name = "Jan", .offset = 0 },
        .{ .name = "Jun", .offset = 150 },
    } };
    const same = Value{ .annotated_labels = &.{
        .{ .name = "Jan", .offset = 0 },
        .{ .name = "Jun", .offset = 150 },
    } };
    try std.testing.expectEqual(hashGeneratedValue(base), hashGeneratedValue(same));
    const other_name = Value{ .annotated_labels = &.{
        .{ .name = "Jan", .offset = 0 },
        .{ .name = "July", .offset = 150 },
    } };
    const other_offset = Value{ .annotated_labels = &.{
        .{ .name = "Jan", .offset = 0 },
        .{ .name = "Jun", .offset = 151 },
    } };
    try std.testing.expect(hashGeneratedValue(base) != hashGeneratedValue(other_name));
    try std.testing.expect(hashGeneratedValue(base) != hashGeneratedValue(other_offset));
    const empty = Value{ .annotated_labels = &.{} };
    try std.testing.expect(hashGeneratedValue(empty) != hashGeneratedValue(base));
    try std.testing.expect(hashGeneratedValue(empty) != hashGeneratedValue(.{ .text = "" }));
}

test "PayloadView.at returns the indexed payload and soft-fails out of range" {
    const payloads = [_]CellPayload{ .{ .tag = 11 }, .{ .tag = 22 } };
    const pv = PayloadView{ .items = &payloads };
    try std.testing.expectEqual(@as(u32, 11), pv.at(0).tag);
    try std.testing.expectEqual(@as(u32, 22), pv.at(1).tag);
    try std.testing.expectEqual(@as(u32, 0), pv.at(-1).tag);
    try std.testing.expectEqual(@as(u32, 0), pv.at(2).tag);
    const short = PayloadView{ .items = payloads[0..1] };
    try std.testing.expectEqual(@as(u32, 0), short.at(1).tag);
}

test "nav_tabs Value hashes by content: stable same, any per-item field change re-emits" {
    const a = [_]NavItemSpec{
        .{ .header = "Inbox", .key = "inbox", .is_closable = false, .automation_name = "Inbox tab" },
        .{ .header = "Sent", .key = "sent", .icon = .{ .kind = .symbol, .value = "Send" } },
    };
    const same = [_]NavItemSpec{
        .{ .header = "Inbox", .key = "inbox", .is_closable = false, .automation_name = "Inbox tab" },
        .{ .header = "Sent", .key = "sent", .icon = .{ .kind = .symbol, .value = "Send" } },
    };
    try std.testing.expectEqual(
        hashGeneratedValue(Value{ .nav_tabs = &a }),
        hashGeneratedValue(Value{ .nav_tabs = &same }),
    );

    const other_header = [_]NavItemSpec{ a[0], .{ .header = "Drafts", .key = "sent", .icon = a[1].icon } };
    const other_key = [_]NavItemSpec{ .{ .header = "Inbox", .key = "other", .is_closable = false, .automation_name = "Inbox tab" }, a[1] };
    const other_closable = [_]NavItemSpec{ .{ .header = "Inbox", .key = "inbox", .is_closable = true, .automation_name = "Inbox tab" }, a[1] };
    const other_auto = [_]NavItemSpec{ .{ .header = "Inbox", .key = "inbox", .is_closable = false, .automation_name = "Other" }, a[1] };
    const other_icon = [_]NavItemSpec{ a[0], .{ .header = "Sent", .key = "sent", .icon = .{ .kind = .font, .value = "Send" } } };
    const base = hashGeneratedValue(Value{ .nav_tabs = &a });
    try std.testing.expect(base != hashGeneratedValue(Value{ .nav_tabs = &other_header }));
    try std.testing.expect(base != hashGeneratedValue(Value{ .nav_tabs = &other_key }));
    try std.testing.expect(base != hashGeneratedValue(Value{ .nav_tabs = &other_closable }));
    try std.testing.expect(base != hashGeneratedValue(Value{ .nav_tabs = &other_auto }));
    try std.testing.expect(base != hashGeneratedValue(Value{ .nav_tabs = &other_icon }));
    try std.testing.expect(base != hashGeneratedValue(Value{ .nav_tabs = &.{} }));
    try std.testing.expect(hashGeneratedValue(Value{ .nav_tabs = &.{} }) != hashGeneratedValue(Value{ .text = "" }));
}

test "nav_tabs content builder identity participates in the hash" {
    var ctx_a: i32 = 0;
    var ctx_b: i32 = 0;
    const b1 = CellBuildRef{ .build = @ptrCast(&hashPayloads), .ctx = &ctx_a };
    const b2 = CellBuildRef{ .build = @ptrCast(&hashPayloads), .ctx = &ctx_b };
    const with_a = [_]NavItemSpec{.{ .header = "P", .content = b1 }};
    const with_b = [_]NavItemSpec{.{ .header = "P", .content = b2 }};
    const without = [_]NavItemSpec{.{ .header = "P" }};
    try std.testing.expect(hashGeneratedValue(Value{ .nav_tabs = &with_a }) != hashGeneratedValue(Value{ .nav_tabs = &with_b }));
    try std.testing.expect(hashGeneratedValue(Value{ .nav_tabs = &with_a }) != hashGeneratedValue(Value{ .nav_tabs = &without }));
}

test "nav_item_specs Value hashes by content and never aliases nav_tabs" {
    const a = [_]NavItemSpec{
        .{ .header = "Inbox", .key = "inbox", .automation_name = "Inbox" },
        .{ .header = "Sent", .key = "sent" },
    };
    const same = [_]NavItemSpec{
        .{ .header = "Inbox", .key = "inbox", .automation_name = "Inbox" },
        .{ .header = "Sent", .key = "sent" },
    };
    try std.testing.expectEqual(
        hashGeneratedValue(Value{ .nav_item_specs = &a }),
        hashGeneratedValue(Value{ .nav_item_specs = &same }),
    );
    const base = hashGeneratedValue(Value{ .nav_item_specs = &a });
    const changed = [_]NavItemSpec{ a[0], .{ .header = "Drafts", .key = "sent" } };
    try std.testing.expect(base != hashGeneratedValue(Value{ .nav_item_specs = &changed }));
    try std.testing.expect(base != hashGeneratedValue(Value{ .nav_item_specs = &.{} }));
    try std.testing.expect(base != hashGeneratedValue(Value{ .nav_tabs = &a }));
    try std.testing.expect(hashGeneratedValue(Value{ .nav_item_specs = &.{} }) != hashGeneratedValue(Value{ .text = "" }));
}

test "fix-navitem-hash-tag: unset/empty tag hashes stably, never dereferences 0" {
    const base = NavItemSpec{ .header = "Inbox", .key = "inbox" };
    try std.testing.expectEqual(@as(usize, 0), base.tag.len);

    const h1 = hashNavItemSpec(base);
    try std.testing.expectEqual(h1, hashNavItemSpec(.{ .header = "Inbox", .key = "inbox", .tag = "" }));

    var tag_copy = [_]u8{};
    try std.testing.expectEqual(h1, hashNavItemSpec(.{ .header = "Inbox", .key = "inbox", .tag = &tag_copy }));

    try std.testing.expect(h1 != hashNavItemSpec(.{ .header = "Inbox", .key = "inbox", .tag = "nv-inbox" }));

    const list = [_]NavItemSpec{ base, .{ .header = "Sent", .key = "sent" } };
    try std.testing.expectEqual(
        hashGeneratedValue(Value{ .nav_item_specs = &list }),
        hashGeneratedValue(Value{ .nav_item_specs = &list }),
    );
}

test "validateNavItemSpec rejects invalid specs (negative cases)" {
    try std.testing.expectError(error.EmptyHeader, validateNavItemSpec(.{ .header = "", .key = "", .content = null }));
    try std.testing.expectError(error.IconValueRequired, validateNavItemSpec(.{
        .header = "Music",
        .icon = .{ .kind = .bitmap },
    }));
    try validateNavItemSpec(.{ .header = "", .key = "k", .content = null });
    try validateNavItemSpec(.{ .header = "Inbox", .icon = .{ .kind = .symbol, .value = "Mail" } });
}

test "#279 phase 2: every nav-specific spec field participates in the hash" {
    const base = NavItemSpec{ .header = "Inbox", .key = "inbox" };
    const cases = [_]NavItemSpec{
        .{ .header = "Inbox", .key = "inbox", .tag = "other" },
        .{ .header = "Inbox", .key = "inbox", .tooltip = "tip" },
        .{ .header = "Inbox", .key = "inbox", .selects_on_invoked = false },
        .{ .header = "Inbox", .key = "inbox", .badge = .{ .value = 3 } },
        .{ .header = "Inbox", .key = "inbox", .is_header = true },
        .{ .header = "Inbox", .key = "inbox", .separator = true },
        .{ .header = "Inbox", .key = "inbox", .children = &.{.{ .header = "Child", .key = "child" }} },
    };
    const h0 = hashNavItemSpec(base);
    for (cases) |c| try std.testing.expect(h0 != hashNavItemSpec(c));
}

test "#279 phase 2: visual-only rows need no header/key (negative control)" {
    try validateNavItemSpec(.{ .header = "", .separator = true });
    try validateNavItemSpec(.{ .header = "", .is_header = true });
    try std.testing.expectError(error.EmptyHeader, validateNavItemSpec(.{ .header = "" }));
}

test "W6: hashMenuItemSpec is recursive and excludes click (Tag-equivalent)" {
    const plain = MenuItemSpec{ .text = "Save" };
    try std.testing.expectEqual(hashMenuItemSpec(plain), hashMenuItemSpec(.{ .text = "Save" }));
    try std.testing.expect(hashMenuItemSpec(plain) != hashMenuItemSpec(.{ .text = "Open" }));
    try std.testing.expect(hashMenuItemSpec(plain) != hashMenuItemSpec(.{ .text = "Save", .kind = .toggle }));
    try std.testing.expect(hashMenuItemSpec(.{ .text = "Save", .kind = .toggle }) !=
        hashMenuItemSpec(.{ .text = "Save", .kind = .toggle, .is_checked = true }));
    try std.testing.expect(hashMenuItemSpec(.{ .text = "Portrait", .kind = .radio, .group_name = "Orientation" }) !=
        hashMenuItemSpec(.{ .text = "Portrait", .kind = .radio, .group_name = "Size" }));

    const kids = [_]MenuItemSpec{.{ .text = "Child" }};
    const leaf = MenuItemSpec{ .text = "New" };
    const sub = MenuItemSpec{ .text = "New", .kind = .submenu, .children = &kids };
    try std.testing.expect(hashMenuItemSpec(leaf) != hashMenuItemSpec(sub));
    const kids2 = [_]MenuItemSpec{.{ .text = "Child changed" }};
    const sub2 = MenuItemSpec{ .text = "New", .kind = .submenu, .children = &kids2 };
    try std.testing.expect(hashMenuItemSpec(sub) != hashMenuItemSpec(sub2));
    const list1 = [_]MenuItemSpec{sub};
    const list2 = [_]MenuItemSpec{sub2};
    try std.testing.expect(hashGeneratedValue(Value{ .menu_items = &list1 }) !=
        hashGeneratedValue(Value{ .menu_items = &list2 }));
    try std.testing.expect(hashMenuItemSpec(plain) != hashMenuItemSpec(.{
        .text = "Save",
        .icon = .{ .kind = .symbol, .value = "Save" },
    }));
}

test "W6: validateMenuItemSpec rejects invalid specs (negative cases)" {
    try std.testing.expectError(error.EmptySubmenu, validateMenuItemSpec(.{ .text = "New", .kind = .submenu }));
    try std.testing.expectError(error.EmptySubmenu, validateMenuItemSpec(.{ .text = "Save", .kind = .split }));
    try std.testing.expectError(error.IconValueRequired, validateMenuItemSpec(.{
        .text = "Save",
        .icon = .{ .kind = .bitmap },
    }));
    try validateMenuItemSpec(.{ .text = "Save" });
    try validateMenuItemSpec(.{ .text = "—", .kind = .separator });
    try validateMenuItemSpec(.{ .text = "Shuffle", .kind = .toggle, .is_checked = true });
    const kids = [_]MenuItemSpec{.{ .text = "Child" }};
    try validateMenuItemSpec(.{ .text = "New", .kind = .submenu, .children = &kids });
}

test "W4/D1: NavItem.separator participates in the nav_items content hash" {
    const plain = [_]NavItem{.{ .label = "Inbox", .tag = "inbox" }};
    const separated = [_]NavItem{.{ .label = "Inbox", .tag = "inbox", .separator = true }};
    const base = hashGeneratedValue(Value{ .nav_items = &plain });
    try std.testing.expect(base != hashGeneratedValue(Value{ .nav_items = &separated }));
    const header = [_]NavItem{.{ .label = "Inbox", .tag = "inbox", .is_header = true }};
    try std.testing.expect(base != hashGeneratedValue(Value{ .nav_items = &header }));
    try std.testing.expect(hashGeneratedValue(Value{ .nav_items = &separated }) !=
        hashGeneratedValue(Value{ .nav_items = &header }));
}

fn navContentTestBuild(_: *anyopaque, _: i32, _: []const u8, _: std.mem.Allocator) anyerror!void {}

test "NavItem.content participates in the nav_items content hash" {
    var c1: u8 = 0;
    var c2: u8 = 0;
    const b1 = CellBuildRef{ .build = @ptrCast(&navContentTestBuild), .ctx = &c1 };
    const b2 = CellBuildRef{ .build = @ptrCast(&navContentTestBuild), .ctx = &c2 };
    const plain = [_]NavItem{.{ .label = "Media", .tag = "media" }};
    const with_a = [_]NavItem{.{ .label = "Media", .tag = "media", .content = b1 }};
    const with_b = [_]NavItem{.{ .label = "Media", .tag = "media", .content = b2 }};
    const base = hashGeneratedValue(Value{ .nav_items = &plain });
    try std.testing.expect(base != hashGeneratedValue(Value{ .nav_items = &with_a }));
    try std.testing.expect(hashGeneratedValue(Value{ .nav_items = &with_a }) !=
        hashGeneratedValue(Value{ .nav_items = &with_b }));
    try std.testing.expectEqual(hashGeneratedValue(Value{ .nav_items = &with_a }), hashGeneratedValue(Value{ .nav_items = &with_a }));
}

fn w4TestBuild(_: *anyopaque, _: i32, _: []const u8, _: std.mem.Allocator) anyerror!void {}

test "W4/E4: tab_strip Value hashes header vs footer and builder identity" {
    var c1: u8 = 0;
    var c2: u8 = 0;
    const b1 = CellBuildRef{ .build = @ptrCast(&w4TestBuild), .ctx = &c1 };
    const b2 = CellBuildRef{ .build = @ptrCast(&w4TestBuild), .ctx = &c2 };
    const header = Value{ .tab_strip = .{ .is_header = true, .build = b1 } };
    const footer = Value{ .tab_strip = .{ .is_header = false, .build = b1 } };
    const other_ctx = Value{ .tab_strip = .{ .is_header = true, .build = b2 } };
    try std.testing.expect(hashGeneratedValue(header) != hashGeneratedValue(footer));
    try std.testing.expect(hashGeneratedValue(header) != hashGeneratedValue(other_ctx));
    try std.testing.expect(hashGeneratedValue(header) != hashGeneratedValue(Value{ .text = "" }));
}

test "W8: validateCommandSpec rejects an empty label (negative case)" {
    try std.testing.expectError(error.InvalidCommandSpec, validateCommandSpec(.{ .label = "" }));
    try validateCommandSpec(.{ .label = "Favorite" });
}

test "W8: command_object Value hashes visible fields but not on_execute identity" {
    var c1: u8 = 0;
    var c2: u8 = 0;
    const h1 = HandlerRef{ .ctx = &c1, .invoke = undefined };
    const h2 = HandlerRef{ .ctx = &c2, .invoke = undefined };
    const base = Value{ .command_object = .{
        .label = "Save",
        .description = "Save the document",
        .accelerators = &.{accelerator(83, 2)},
    } };
    const same = Value{ .command_object = .{
        .label = "Save",
        .description = "Save the document",
        .accelerators = &.{accelerator(83, 2)},
        .on_execute = h1,
    } };
    const other_handler = Value{ .command_object = .{
        .label = "Save",
        .description = "Save the document",
        .accelerators = &.{accelerator(83, 2)},
        .on_execute = h2,
    } };
    try std.testing.expectEqual(hashGeneratedValue(base), hashGeneratedValue(same));
    try std.testing.expectEqual(hashGeneratedValue(same), hashGeneratedValue(other_handler));
    const other_label = Value{ .command_object = .{ .label = "Open" } };
    const other_desc = Value{ .command_object = .{ .label = "Save", .description = "Open" } };
    const other_accel = Value{ .command_object = .{
        .label = "Save",
        .accelerators = &.{accelerator(79, 2)},
    } };
    try std.testing.expect(hashGeneratedValue(base) != hashGeneratedValue(other_label));
    try std.testing.expect(hashGeneratedValue(base) != hashGeneratedValue(other_desc));
    try std.testing.expect(hashGeneratedValue(base) != hashGeneratedValue(other_accel));
    try std.testing.expect(hashGeneratedValue(base) != hashGeneratedValue(Value{ .text = "Save" }));
}

test "AppBarButton icon_element Value hashes by icon content (reconciler memo)" {
    const home = Value{ .icon_element = .{ .kind = .symbol, .value = "Home" } };
    const home_again = Value{ .icon_element = .{ .kind = .symbol, .value = "Home" } };
    const mail = Value{ .icon_element = .{ .kind = .symbol, .value = "Mail" } };
    const font = Value{ .icon_element = .{ .kind = .font, .value = "Home" } };
    const mono = Value{ .icon_element = .{ .kind = .font, .value = "Home", .monochrome = true } };
    const none = Value{ .icon_element = .{ .kind = .none } };
    try std.testing.expectEqual(hashGeneratedValue(home), hashGeneratedValue(home_again));
    try std.testing.expect(hashGeneratedValue(home) != hashGeneratedValue(mail));
    try std.testing.expect(hashGeneratedValue(home) != hashGeneratedValue(font));
    try std.testing.expect(hashGeneratedValue(font) != hashGeneratedValue(mono));
    try std.testing.expect(hashGeneratedValue(none) != hashGeneratedValue(home));
    try std.testing.expect(hashGeneratedValue(home) != hashGeneratedValue(Value{ .text = "Home" }));
}

test "W9: swipe_items / gradient values hash by content (reconciler memo)" {
    const stops_a = [_]GradientStopSpec{.{ .color = 0xFF800080, .offset = 0 }};
    const stops_b = [_]GradientStopSpec{.{ .color = 0xFF800080, .offset = 1 }};
    const items_a = [_]SwipeItemSpec{.{ .text = "Delete", .behavior = 1 }};
    const items_b = [_]SwipeItemSpec{.{ .text = "Flag", .behavior = 1 }};
    const a = hashGeneratedValue(Value{ .swipe_items = .{ .mode = 1, .items = &items_a } });
    const same = hashGeneratedValue(Value{ .swipe_items = .{ .mode = 1, .items = &items_a } });
    try std.testing.expectEqual(a, same);
    try std.testing.expect(a != hashGeneratedValue(Value{ .swipe_items = .{ .mode = 0, .items = &items_a } }));
    try std.testing.expect(a != hashGeneratedValue(Value{ .swipe_items = .{ .mode = 1, .items = &items_b } }));
    try std.testing.expect(a != hashGeneratedValue(Value{ .swipe_items = .{} }));
    const with_bg = [_]SwipeItemSpec{.{
        .text = "Delete",
        .behavior = 1,
        .background = .{ .stops = &stops_a },
    }};
    try std.testing.expect(a != hashGeneratedValue(Value{ .swipe_items = .{ .mode = 1, .items = &with_bg } }));
    const g_a = hashGeneratedValue(Value{ .gradient = .{ .stops = &stops_a } });
    const g_b = hashGeneratedValue(Value{ .gradient = .{ .stops = &stops_b } });
    try std.testing.expect(g_a != g_b);
    try std.testing.expect(g_a != hashGeneratedValue(Value{ .text = "" }));
    try std.testing.expect(g_a != hashGeneratedValue(Value{ .color = 0xFF800080 }));
}

test "W8+W9 integration: SwipeItemSpec.command hashes by content and validates (negative case)" {
    const items_a = [_]SwipeItemSpec{.{
        .text = "Delete",
        .command = .{ .label = "Delete", .description = "Remove row" },
    }};
    const items_same = [_]SwipeItemSpec{.{
        .text = "Delete",
        .command = .{ .label = "Delete", .description = "Remove row" },
    }};
    const items_other = [_]SwipeItemSpec{.{
        .text = "Delete",
        .command = .{ .label = "Delete", .description = "Erase row" },
    }};
    const a = hashGeneratedValue(Value{ .swipe_items = .{ .items = &items_a } });
    try std.testing.expectEqual(a, hashGeneratedValue(Value{ .swipe_items = .{ .items = &items_same } }));
    try std.testing.expect(a != hashGeneratedValue(Value{ .swipe_items = .{ .items = &items_other } }));
    const bad = [_]SwipeItemSpec{.{ .text = "Delete", .command = .{ .label = "" } }};
    try std.testing.expectError(error.InvalidCommandSpec, validateSwipeItems(.{ .items = &bad }));
}

test "W9: swipe/gradient spec validators reject invalid wire values (negative case)" {
    try std.testing.expectError(error.InvalidSwipeMode, parseSwipeMode(-1));
    try std.testing.expectError(error.InvalidSwipeMode, parseSwipeMode(2));
    try std.testing.expectEqual(@as(i32, 0), try parseSwipeMode(0));
    try std.testing.expectEqual(@as(i32, 1), try parseSwipeMode(1));
    try std.testing.expectError(error.InvalidSwipeBehavior, parseSwipeBehavior(-1));
    try std.testing.expectError(error.InvalidSwipeBehavior, parseSwipeBehavior(3));
    try std.testing.expectError(error.EmptyGradient, validateGradient(.{}));
}

test "per-item apply_style participates in every spec hash (one style edit = one re-emit)" {
    const nav_none = [_]NavItemSpec{.{ .header = "A", .key = "a" }};
    const nav_styled = [_]NavItemSpec{.{ .header = "A", .key = "a", .apply_style = "ItemStyle" }};
    const nav_other = [_]NavItemSpec{.{ .header = "A", .key = "a", .apply_style = "OtherStyle" }};
    try std.testing.expect(hashGeneratedValue(.{ .nav_tabs = &nav_none }) !=
        hashGeneratedValue(.{ .nav_tabs = &nav_styled }));
    try std.testing.expect(hashGeneratedValue(.{ .nav_tabs = &nav_styled }) !=
        hashGeneratedValue(.{ .nav_tabs = &nav_other }));

    const rows_none = [_]NavItem{.{ .label = "A", .tag = "a" }};
    const rows_styled = [_]NavItem{.{ .label = "A", .tag = "a", .apply_style = "ItemStyle" }};
    try std.testing.expect(hashGeneratedValue(.{ .nav_items = &rows_none }) !=
        hashGeneratedValue(.{ .nav_items = &rows_styled }));

    const menu_none = [_]MenuItemSpec{.{ .text = "A" }};
    const menu_styled = [_]MenuItemSpec{.{ .text = "A", .apply_style = "ItemStyle" }};
    try std.testing.expect(hashMenuItemSpec(menu_none[0]) != hashMenuItemSpec(menu_styled[0]));

    const swipe_none = [_]SwipeItemSpec{.{ .text = "A" }};
    const swipe_styled = [_]SwipeItemSpec{.{ .text = "A", .apply_style = "ItemStyle" }};
    try std.testing.expect(hashGeneratedValue(.{ .swipe_items = .{ .items = &swipe_none } }) !=
        hashGeneratedValue(.{ .swipe_items = .{ .items = &swipe_styled } }));

    const plain = [_][]const u8{"A"};
    const no_style = [_]?[]const u8{null};
    const with_style = [_]?[]const u8{"ItemStyle"};
    const h0 = hashGeneratedValue(.{ .styled_items = .{ .items = &plain, .apply_styles = &no_style } });
    const h1 = hashGeneratedValue(.{ .styled_items = .{ .items = &plain, .apply_styles = &with_style } });
    try std.testing.expect(h0 != h1);
    try std.testing.expect(h1 != hashGeneratedValue(.{ .items = &plain }));
}

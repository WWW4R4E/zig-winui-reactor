pub const ChildrenStrategy = enum {
    none,
    single_content,
    panel,
    named_slots,
    items_host,
    native_items,
};

pub const max_slots: usize = 8;

pub const StyleDps = packed struct {
    background: bool = true,
    foreground: bool = true,
    fill: bool = false,
    stroke: bool = false,
    border_brush: bool = true,
    selection_highlight: bool = false,
    image_source: bool = false,
    focus_primary: bool = true,
    focus_secondary: bool = true,
    margin: bool = true,
    padding: bool = true,
    corner_radius: bool = true,
    border_thickness: bool = true,
};

pub const VirtualizationSpec = struct {
    pub const RootKind = enum { border, item_container };
    pub const LayoutKind = enum { stack };
    root_kind: RootKind = .border,
    layout: LayoutKind = .stack,
    orientation: i32 = 0,
    spacing: i32 = 8,
    layout_guard: bool = false,
    factory_before_items: bool = true,
};

pub const Descriptor = struct {
    name: []const u8,
    target_type: []const u8,
    prop_count: usize,
    children: ChildrenStrategy = .none,
    child_slots: []const []const u8 = &.{},
    items_prop_slot: ?usize = null,
    default_style_key: ?[]const u8 = null,
    style_dps: StyleDps = .{},
};

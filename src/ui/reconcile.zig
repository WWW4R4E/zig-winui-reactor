const std = @import("std");

const auto_scope = @import("auto_scope.zig");
const desc_mod = @import("generated_descriptor.zig");
const generated_controls = @import("generated_controls.zig");
const hooks_mod = @import("hooks.zig");
const instance_mod = @import("component_instance.zig");
const ir = @import("ir.zig");
const Mutation = ir.Mutation;
const ObjectId = ir.ObjectId;
const ObjectKind = ir.ObjectKind;
const PropertyId = ir.PropertyId;
const RelationId = ir.RelationId;
const EventId = ir.EventId;
const Value = ir.Value;
const HandlerRef = ir.HandlerRef;
const MutationAdapter = ir.MutationAdapter;
const view_mod = @import("view.zig");
const View = view_mod.View;
const GeneratedChild = view_mod.GeneratedChild;
const Key = view_mod.Key;
const Action = view_mod.Action;
const Style = view_mod.Style;
const Brush = view_mod.Brush;
const Four = view_mod.Four;
const Transform = view_mod.Transform;
const Rect = view_mod.Rect;
const CheckState = view_mod.CheckState;
const GridLength = view_mod.GridLength;

const MutationList = std.array_list.Managed(Mutation);
const ElementList = std.array_list.Managed(Element);

const Element = struct {
    kind: ObjectKind,
    key: Key,
    path: u64,
    id: ObjectId,
    ref: ?*ir.RefSlot = null,
    component_instance: ?*view_mod.ComponentInstance = null,
    subtree_start: usize = 0,
    subtree_end: usize = 0,
    subtree_root: ObjectId = 0,
    number: ?f64 = null,
    text_hash: ?u64 = null,
    font_family_hash: ?u64 = null,
    placeholder_hash: ?u64 = null,
    text_box_accepts_return: ?i32 = null,
    text_box_text_wrapping: ?i32 = null,
    text_box_max_length: ?i32 = null,
    text_box_header_hash: ?u64 = null,
    group_name_hash: ?u64 = null,
    combo_header_hash: ?u64 = null,
    combo_placeholder_hash: ?u64 = null,
    combo_display_member_path_hash: ?u64 = null,
    combo_selected_value_path_hash: ?u64 = null,
    combo_is_editable: ?i32 = null,
    toggle_header_hash: ?u64 = null,
    toggle_on_content_hash: ?u64 = null,
    toggle_off_content_hash: ?u64 = null,
    language_hash: ?u64 = null,
    image_source_hash: ?u64 = null,
    image_source_ref_hash: ?u64 = null,
    margin_ref_hash: ?u64 = null,
    padding_ref_hash: ?u64 = null,
    corner_radius_ref_hash: ?u64 = null,
    border_thickness_ref_hash: ?u64 = null,
    focus_visual_margin_ref_hash: ?u64 = null,
    focus_visual_primary_thickness_ref_hash: ?u64 = null,
    focus_visual_secondary_thickness_ref_hash: ?u64 = null,
    apply_style_hash: ?u64 = null,
    items_hash: ?u64 = null,
    selection_mode: ?i32 = null,
    list_view_template: ?u64 = null,
    list_view_builder: ?u64 = null,
    list_view_items_panel: ?u64 = null,
    list_view_item_container_style: ?u64 = null,
    items_host_builder: ?u64 = null,
    gen_prop_hashes: ?[]?u64 = null,
    gen_descriptor: ?usize = null,
    generated_relation_children: [desc_mod.max_slots]?ObjectId = std.mem.zeroes([desc_mod.max_slots]?ObjectId),
    generated_items_hash: ?u64 = null,
    list_view_groups: ?u64 = null,
    list_view_group_header_builder: ?u64 = null,
    list_view_sticky_group_headers: ?bool = null,
    tool_tip_hash: ?u64 = null,
    tool_tip_object_hash: ?u64 = null,
    rich_inline_hash: ?u64 = null,
    shadow_hash: ?u64 = null,
    context_flyout_hash: ?u64 = null,
    share_menu_prev: ?i32 = null,
    automation_name_hash: ?u64 = null,
    automation_id_hash: ?u64 = null,
    full_description_hash: ?u64 = null,
    labeled_by_ref_hash: ?u64 = null,
    overflow_target_ref_hash: ?u64 = null,
    access_key_hash: ?u64 = null,
    localized_landmark_type_hash: ?u64 = null,
    help_text_hash: ?u64 = null,
    localized_control_type_hash: ?u64 = null,
    slider_header_hash: ?u64 = null,
    element_name_hash: ?u64 = null,
    relative_right_of_hash: ?u64 = null,
    relative_left_of_hash: ?u64 = null,
    relative_below_hash: ?u64 = null,
    relative_align_horizontal_center_with_hash: ?u64 = null,
    relative_align_left_with_hash: ?u64 = null,
    relative_align_vertical_center_with_hash: ?u64 = null,
    grid_lengths: ?GridDefs = null,
    grid_row_spacing: ?f64 = null,
    grid_column_spacing: ?f64 = null,
    style: ?Style = null,
    flag: ?i32 = null,
    events_mask: u128 = 0,
    event_handler_ctx: ?[]?*anyopaque = null,
    relation_child: ?ObjectId = null,
    flyout_child: ?ObjectId = null,
    children: ?[]ObjectId = null,
    children_len: usize = 0,
};

const GridDefs = struct {
    rows: []const ir.GridLength,
    columns: []const ir.GridLength,

    fn eql(a: GridDefs, b: GridDefs) bool {
        if (a.rows.len != b.rows.len or a.columns.len != b.columns.len) return false;
        for (a.rows, b.rows) |x, y| {
            if (x.value != y.value or x.unit != y.unit) return false;
        }
        for (a.columns, b.columns) |x, y| {
            if (x.value != y.value or x.unit != y.unit) return false;
        }
        return true;
    }
};

pub const Frame = struct {
    allocator: std.mem.Allocator,
    elements: ElementList,
    next_id: ObjectId,
    current_component_id: instance_mod.InstanceId = 0,
    rendered_instances: std.ArrayListUnmanaged(*instance_mod.ComponentInstance) = .empty,

    pub fn init(allocator: std.mem.Allocator) Frame {
        return .{
            .allocator = allocator,
            .elements = ElementList.init(allocator),
            .next_id = 1,
        };
    }

    pub fn deinit(self: *Frame) void {
        for (self.elements.items) |*e| self.freeChildren(e);
        self.elements.deinit();
        self.rendered_instances.deinit(self.allocator);
    }

    fn freeChildren(self: *Frame, e: *Element) void {
        if (e.children) |c| self.allocator.free(c);
        if (e.gen_prop_hashes) |h| self.allocator.free(h);
        if (e.event_handler_ctx) |c| self.allocator.free(c);
        if (e.grid_lengths) |g| {
            self.allocator.free(g.rows);
            self.allocator.free(g.columns);
            e.grid_lengths = null;
        }
        e.children = null;
    }

    fn allocId(self: *Frame) ObjectId {
        const id = self.next_id;
        self.next_id += 1;
        return id;
    }

    fn findPath(self: *const Frame, path: u64) ?Element {
        for (self.elements.items) |e| {
            if (e.path == path) return e;
        }
        return null;
    }

    pub fn renderInto(self: *Frame, new_tree: View, adapter: MutationAdapter) !void {
        var mutations = MutationList.init(self.allocator);
        defer mutations.deinit();
        try self.reconcile(new_tree, &mutations);
        if (mutations.items.len != 0) {
            try adapter.apply(mutations.items);
        }
        for (self.rendered_instances.items) |inst| {
            const hs: *hooks_mod.HookState = @ptrCast(@alignCast(inst.hooks));
            hs.flushEffects();
        }
    }

    pub fn rootId(self: *const Frame) ?ObjectId {
        for (self.elements.items) |e| {
            if (e.path == ROOT_HASH) return e.id;
        }
        return null;
    }

    pub fn setRootId(self: *Frame, id: ObjectId) void {
        self.next_id = @max(self.next_id, id + 1);
        for (self.elements.items) |*e| {
            if (e.path == ROOT_HASH) e.id = id;
        }
    }

    pub fn reconcile(
        self: *Frame,
        new_tree: View,
        dest: *MutationList,
    ) !void {
        self.rendered_instances.clearRetainingCapacity();
        var next = ElementList.init(self.allocator);
        errdefer {
            for (next.items) |*e| self.freeChildren(e);
            next.deinit();
        }
        _ = try self.walk(new_tree, ROOT_HASH, &next, dest);

        for (self.elements.items) |old| {
            var present = false;
            for (next.items) |n| {
                if (n.id == old.id) {
                    present = true;
                    break;
                }
            }
            if (!present) {
                if (old.kind == .component) {
                    if (old.component_instance) |inst| inst.unmount();
                } else {
                    try dest.append(.{ .destroy = .{ .id = old.id, .ref = old.ref } });
                }
            }
        }

        for (self.elements.items) |*e| self.freeChildren(e);
        self.elements.deinit();
        self.elements = next;
    }

    fn walk(
        self: *Frame,
        v: View,
        path: u64,
        next: *ElementList,
        dest: *MutationList,
    ) anyerror!ObjectId {
        if (v == .empty) return 0;

        if (v == .component) return self.walkComponent(v, path, next, dest);

        const kind = v.kind();
        const key = v.keyOrNull();
        const ref_slot = v.refOrNull();
        const found = self.findPath(path);
        const reused: ?Element = if (found) |f|
            (if (f.kind == kind and (kind != .generated or f.gen_descriptor == v.generated.descriptor)) f else null)
        else
            null;
        const id = if (reused) |r| r.id else self.allocId();
        const is_new = reused == null;

        const my = next.items.len;
        try next.append(.{
            .kind = kind,
            .key = key,
            .path = path,
            .id = id,
            .ref = ref_slot,
            .gen_descriptor = if (v == .generated) v.generated.descriptor else null,
        });

        if (reused) |r| {
            next.items[my].text_hash = r.text_hash;
            next.items[my].font_family_hash = r.font_family_hash;
            next.items[my].placeholder_hash = r.placeholder_hash;
            next.items[my].text_box_accepts_return = r.text_box_accepts_return;
            next.items[my].text_box_text_wrapping = r.text_box_text_wrapping;
            next.items[my].text_box_max_length = r.text_box_max_length;
            next.items[my].text_box_header_hash = r.text_box_header_hash;
            next.items[my].group_name_hash = r.group_name_hash;
            next.items[my].combo_header_hash = r.combo_header_hash;
            next.items[my].combo_placeholder_hash = r.combo_placeholder_hash;
            next.items[my].combo_display_member_path_hash = r.combo_display_member_path_hash;
            next.items[my].combo_selected_value_path_hash = r.combo_selected_value_path_hash;
            next.items[my].combo_is_editable = r.combo_is_editable;
            next.items[my].toggle_header_hash = r.toggle_header_hash;
            next.items[my].toggle_on_content_hash = r.toggle_on_content_hash;
            next.items[my].toggle_off_content_hash = r.toggle_off_content_hash;
            next.items[my].language_hash = r.language_hash;
            next.items[my].image_source_hash = r.image_source_hash;
            next.items[my].image_source_ref_hash = r.image_source_ref_hash;
            next.items[my].margin_ref_hash = r.margin_ref_hash;
            next.items[my].padding_ref_hash = r.padding_ref_hash;
            next.items[my].corner_radius_ref_hash = r.corner_radius_ref_hash;
            next.items[my].border_thickness_ref_hash = r.border_thickness_ref_hash;
            next.items[my].apply_style_hash = r.apply_style_hash;
            next.items[my].items_hash = r.items_hash;
            next.items[my].selection_mode = r.selection_mode;
            next.items[my].list_view_template = r.list_view_template;
            next.items[my].list_view_builder = r.list_view_builder;
            next.items[my].list_view_items_panel = r.list_view_items_panel;
            next.items[my].list_view_item_container_style = r.list_view_item_container_style;
            next.items[my].list_view_groups = r.list_view_groups;
            next.items[my].list_view_group_header_builder = r.list_view_group_header_builder;
            next.items[my].list_view_sticky_group_headers = r.list_view_sticky_group_headers;
            next.items[my].items_host_builder = r.items_host_builder;
            if (r.gen_prop_hashes) |prev_h| {
                next.items[my].gen_prop_hashes = try self.allocator.dupe(?u64, prev_h);
            }
            next.items[my].generated_relation_children = r.generated_relation_children;
            next.items[my].generated_items_hash = r.generated_items_hash;
            next.items[my].tool_tip_hash = r.tool_tip_hash;
            next.items[my].tool_tip_object_hash = r.tool_tip_object_hash;
            next.items[my].rich_inline_hash = r.rich_inline_hash;
            next.items[my].shadow_hash = r.shadow_hash;
            next.items[my].context_flyout_hash = r.context_flyout_hash;
            next.items[my].share_menu_prev = r.share_menu_prev;
            next.items[my].automation_name_hash = r.automation_name_hash;
            next.items[my].automation_id_hash = r.automation_id_hash;
            next.items[my].full_description_hash = r.full_description_hash;
            next.items[my].labeled_by_ref_hash = r.labeled_by_ref_hash;
            next.items[my].overflow_target_ref_hash = r.overflow_target_ref_hash;
            next.items[my].access_key_hash = r.access_key_hash;
            next.items[my].localized_landmark_type_hash = r.localized_landmark_type_hash;
            next.items[my].help_text_hash = r.help_text_hash;
            next.items[my].localized_control_type_hash = r.localized_control_type_hash;
            next.items[my].slider_header_hash = r.slider_header_hash;
            next.items[my].element_name_hash = r.element_name_hash;
            next.items[my].relative_right_of_hash = r.relative_right_of_hash;
            next.items[my].relative_left_of_hash = r.relative_left_of_hash;
            next.items[my].relative_below_hash = r.relative_below_hash;
            next.items[my].relative_align_horizontal_center_with_hash = r.relative_align_horizontal_center_with_hash;
            next.items[my].relative_align_left_with_hash = r.relative_align_left_with_hash;
            next.items[my].relative_align_vertical_center_with_hash = r.relative_align_vertical_center_with_hash;
            if (r.grid_lengths) |g| {
                next.items[my].grid_lengths = .{
                    .rows = try self.allocator.dupe(ir.GridLength, g.rows),
                    .columns = try self.allocator.dupe(ir.GridLength, g.columns),
                };
            } else {
                next.items[my].grid_lengths = null;
            }
            next.items[my].number = r.number;
            next.items[my].events_mask = r.events_mask;
            if (r.event_handler_ctx) |prev_ctx| {
                next.items[my].event_handler_ctx = try self.allocator.dupe(?*anyopaque, prev_ctx);
            }
            next.items[my].relation_child = r.relation_child;
            next.items[my].flyout_child = r.flyout_child;
            next.items[my].style = r.style;
            next.items[my].flag = r.flag;
            if (r.children) |prev| {
                next.items[my].children = try self.allocator.dupe(ObjectId, prev);
                next.items[my].children_len = r.children_len;
            }
        }

        var command_specs: ?[]const ir.MenuItemSpec = null;
        if (is_new and v == .generated) {
            for (v.generated.props) |p| {
                if (p.value == .menu_items) {
                    command_specs = p.value.menu_items;
                    break;
                }
            }
        }

        if (is_new) {
            try dest.append(.{
                .create = .{
                    .id = id,
                    .kind = kind,
                    .ref = ref_slot,
                    .xaml = if (v == .foreign) v.foreign.xaml else "",
                    .class_name = if (v == .foreign) v.foreign.class_name else "",
                    .descriptor = if (v == .generated) v.generated.descriptor else null,
                    .command_specs = command_specs,
                },
            });
        }

        switch (v) {
            .text => |t| try diffProp(dest, next, my, is_new, .text, .{ .text = t.value }),
            .text_box => |t| {
                try diffStr(dest, next, my, .text_box_header, t.header, &next.items[my].text_box_header_hash);
                const ar: ?i32 = if (t.accepts_return) |x| @intFromBool(x) else null;
                try diffFlag(dest, next, my, is_new, .text_box_accepts_return, ar, next.items[my].text_box_accepts_return);
                if (ar) |av| next.items[my].text_box_accepts_return = av;
                const tw: ?i32 = if (t.text_wrapping) |x| @backingInt(x) else null;
                try diffFlag(dest, next, my, is_new, .text_box_text_wrapping, tw, next.items[my].text_box_text_wrapping);
                if (tw) |tv| next.items[my].text_box_text_wrapping = tv;
                const ml = t.max_length;
                try diffFlag(dest, next, my, is_new, .text_box_max_length, ml, next.items[my].text_box_max_length);
                if (ml) |mv| next.items[my].text_box_max_length = mv;
                try diffProp(dest, next, my, is_new, .text, .{ .text = t.text });
            },
            .grid => |g| try diffGridDefs(dest, next, my, is_new, g),
            .combo_box => |cb| {
                try diffStr(dest, next, my, .combo_header, cb.header, &next.items[my].combo_header_hash);
                try diffStr(dest, next, my, .combo_placeholder_text, cb.placeholder_text, &next.items[my].combo_placeholder_hash);
                const ie: ?i32 = if (cb.is_editable) |x| @intFromBool(x) else null;
                try diffFlag(dest, next, my, is_new, .combo_is_editable, ie, next.items[my].combo_is_editable);
                if (ie) |iev| next.items[my].combo_is_editable = iev;
                try diffStr(dest, next, my, .combo_display_member_path, cb.display_member_path, &next.items[my].combo_display_member_path_hash);
                try diffStr(dest, next, my, .combo_selected_value_path, cb.selected_value_path, &next.items[my].combo_selected_value_path_hash);
                if (cb.builder) |ref| {
                    var bh: u64 = @intFromPtr(ref.build);
                    bh ^= @intFromPtr(ref.ctx) *% 0x9E3779B97F4A7C15;
                    bh ^= (if (ref.build_ex) |p| @intFromPtr(p) else 0) *% 0x9E3779B97F4A7C15;
                    bh ^= (if (ref.select) |p| @intFromPtr(p) else 0) *% 0x85EBCA6B;
                    bh ^= (if (ref.select_ctx) |p| @intFromPtr(p) else 0) *% 0xC2B2AE35;
                    bh ^= @as(u64, @intFromBool(ref.ex));
                    bh = ir.hashPayloads(bh, ref.payloads);
                    if (next.items[my].items_host_builder == null or next.items[my].items_host_builder.? != bh) {
                        try dest.append(.{ .set_prop = .{
                            .id = next.items[my].id,
                            .prop = .items_host_builder,
                            .value = .{ .cell_builder = ref },
                        } });
                        next.items[my].items_host_builder = bh;
                    }
                } else if (next.items[my].items_host_builder != null) {
                    try dest.append(.{ .set_prop = .{
                        .id = next.items[my].id,
                        .prop = .items_host_builder,
                        .value = .{ .flag = 0 },
                    } });
                    next.items[my].items_host_builder = null;
                    next.items[my].items_hash = null;
                }
                const h = hashItems(cb.items);
                if (is_new or next.items[my].items_hash == null or next.items[my].items_hash.? != h) {
                    try dest.append(.{ .set_prop = .{
                        .id = next.items[my].id,
                        .prop = .items,
                        .value = .{ .items = cb.items },
                    } });
                    next.items[my].items_hash = h;
                }
            },
            .toggle_switch => |t| {
                try diffStr(dest, next, my, .toggle_header, t.header, &next.items[my].toggle_header_hash);
                try diffStr(dest, next, my, .toggle_on_content, t.on_content, &next.items[my].toggle_on_content_hash);
                try diffStr(dest, next, my, .toggle_off_content, t.off_content, &next.items[my].toggle_off_content_hash);
            },
            .items_repeater => |r| {
                const h = hashItems(r.items);
                if (is_new or next.items[my].items_hash == null or next.items[my].items_hash.? != h) {
                    try dest.append(.{ .set_prop = .{
                        .id = next.items[my].id,
                        .prop = .items,
                        .value = .{ .items = r.items },
                    } });
                    next.items[my].items_hash = h;
                }
            },
            .image => |im| {
                if (im.style.image_source_ref == null) {
                    const h = hashBytes(im.source);
                    if (is_new or next.items[my].image_source_hash == null or next.items[my].image_source_hash.? != h) {
                        try dest.append(.{ .set_prop = .{
                            .id = next.items[my].id,
                            .prop = .image_source,
                            .value = .{ .str = im.source },
                        } });
                        next.items[my].image_source_hash = h;
                    }
                }
            },
            .list_view => |lv| {
                if (lv.template) |tmpl| {
                    const tmpl_hash = std.hash.Wyhash.hash(0, tmpl);
                    if (next.items[my].list_view_template == null or next.items[my].list_view_template.? != tmpl_hash) {
                        try dest.append(.{ .set_prop = .{
                            .id = next.items[my].id,
                            .prop = .list_view_template,
                            .value = .{ .str = tmpl },
                        } });
                        next.items[my].list_view_template = tmpl_hash;
                    }
                }
                if (lv.items_panel) |spec| {
                    const panel_hash = std.hash.Wyhash.hash(0, spec);
                    if (next.items[my].list_view_items_panel == null or next.items[my].list_view_items_panel.? != panel_hash) {
                        try dest.append(.{ .set_prop = .{
                            .id = next.items[my].id,
                            .prop = .list_view_items_panel,
                            .value = .{ .str = spec },
                        } });
                        next.items[my].list_view_items_panel = panel_hash;
                    }
                }
                if (lv.item_container_style) |ics| {
                    if (ics.h_align) |ha| {
                        const token: []const u8 = switch (ha) {
                            .left => "halign:left",
                            .center => "halign:center",
                            .right => "halign:right",
                            .stretch => "halign:stretch",
                        };
                        const ics_hash = std.hash.Wyhash.hash(0, token);
                        if (next.items[my].list_view_item_container_style == null or next.items[my].list_view_item_container_style.? != ics_hash) {
                            try dest.append(.{ .set_prop = .{
                                .id = next.items[my].id,
                                .prop = .list_view_item_container_style,
                                .value = .{ .str = token },
                            } });
                            next.items[my].list_view_item_container_style = ics_hash;
                        }
                    } else if (ics.margin) |margin| {
                        const ics_hash = ir.hashGeneratedValue(.{ .container_margin = margin });
                        if (next.items[my].list_view_item_container_style == null or next.items[my].list_view_item_container_style.? != ics_hash) {
                            try dest.append(.{ .set_prop = .{
                                .id = next.items[my].id,
                                .prop = .list_view_item_container_style,
                                .value = .{ .container_margin = margin },
                            } });
                            next.items[my].list_view_item_container_style = ics_hash;
                        }
                    }
                }
                if (lv.builder) |b| {
                    const ref = b.erase();
                    var bh: u64 = @intFromPtr(ref.build);
                    bh ^= @intFromPtr(ref.ctx) *% 0x9E3779B97F4A7C15;
                    bh ^= (if (ref.build_ex) |p| @intFromPtr(p) else 0) *% 0x9E3779B97F4A7C15;
                    bh ^= (if (ref.select) |p| @intFromPtr(p) else 0) *% 0x85EBCA6B;
                    bh ^= (if (ref.select_ctx) |p| @intFromPtr(p) else 0) *% 0xC2B2AE35;
                    bh ^= @as(u64, @intFromBool(ref.ex));
                    bh = ir.hashPayloads(bh, ref.payloads);
                    if (next.items[my].list_view_builder == null or next.items[my].list_view_builder.? != bh) {
                        try dest.append(.{ .set_prop = .{
                            .id = next.items[my].id,
                            .prop = .list_view_builder,
                            .value = .{ .cell_builder = ref },
                        } });
                        next.items[my].list_view_builder = bh;
                        next.items[my].items_hash = null;
                    }
                }
                if (lv.group_header_builder) |b| {
                    const ref = b.erase();
                    var bh: u64 = @intFromPtr(ref.build);
                    bh ^= @intFromPtr(ref.ctx) *% 0x9E3779B97F4A7C15;
                    bh = ir.hashPayloads(bh, ref.payloads);
                    if (next.items[my].list_view_group_header_builder == null or
                        next.items[my].list_view_group_header_builder.? != bh)
                    {
                        try dest.append(.{ .set_prop = .{
                            .id = next.items[my].id,
                            .prop = .list_view_group_header_builder,
                            .value = .{ .cell_builder = ref },
                        } });
                        next.items[my].list_view_group_header_builder = bh;
                    }
                }
                const sticky: bool = lv.sticky_group_headers;
                const prev_sticky = next.items[my].list_view_sticky_group_headers;
                if ((prev_sticky == null and sticky) or (prev_sticky != null and prev_sticky.? != sticky)) {
                    try dest.append(.{ .set_prop = .{
                        .id = next.items[my].id,
                        .prop = .list_view_sticky_group_headers,
                        .value = .{ .flag = @intFromBool(sticky) },
                    } });
                    next.items[my].list_view_sticky_group_headers = sticky;
                }
                const h = hashItems(lv.items);
                if (is_new or next.items[my].items_hash == null or next.items[my].items_hash.? != h) {
                    try dest.append(.{ .set_prop = .{
                        .id = next.items[my].id,
                        .prop = .items,
                        .value = .{ .items = lv.items },
                    } });
                    next.items[my].items_hash = h;
                }
                if (is_new or next.items[my].selection_mode == null or next.items[my].selection_mode.? != lv.selection_mode) {
                    try dest.append(.{ .set_prop = .{ .id = next.items[my].id, .prop = .selection_mode, .value = .{ .flag = lv.selection_mode } } });
                    next.items[my].selection_mode = lv.selection_mode;
                }
                if (lv.groups.len != 0) {
                    const grouped = try groupsToIR(self.allocator, lv.groups);
                    const gh = hashGroups(grouped);
                    if (next.items[my].list_view_groups == null or next.items[my].list_view_groups.? != gh) {
                        try dest.append(.{ .set_prop = .{
                            .id = next.items[my].id,
                            .prop = .list_view_group_source,
                            .value = .{ .groups = grouped },
                        } });
                        next.items[my].list_view_groups = gh;
                    }
                }
            },
            else => {},
        }
        if (v == .generated) {
            const g = v.generated;
            const need: usize = g.props.len;
            if (next.items[my].gen_prop_hashes == null or next.items[my].gen_prop_hashes.?.len < need) {
                const old_hashes = next.items[my].gen_prop_hashes;
                const hashes = try self.allocator.alloc(?u64, need);
                @memset(hashes, null);
                if (old_hashes) |prev| {
                    @memcpy(hashes[0..prev.len], prev);
                    self.allocator.free(prev);
                }
                next.items[my].gen_prop_hashes = hashes;
            }
            const hashes = next.items[my].gen_prop_hashes.?;
            var force_items = false;
            for (g.props, 0..) |gp, pi| {
                const h = ir.hashGeneratedValue(gp.value);
                const memo = hashes[pi];
                const changed = is_new or memo == null or memo.? != h;
                const is_items_prop = gp.value == .items or gp.value == .keyed_items;
                if (changed or (force_items and is_items_prop)) {
                    try dest.append(.{ .set_prop = .{
                        .id = next.items[my].id,
                        .prop = .generated,
                        .value = gp.value,
                        .gen_slot = gp.slot,
                    } });
                    hashes[pi] = h;
                    if (changed and gp.value == .cell_builder) {
                        next.items[my].generated_items_hash = null;
                        force_items = true;
                    }
                }
            }
        }

        try diffStyle(dest, next, my, is_new, v.styleOf());

        switch (v) {
            .grid => |g| {
                const new_ids = try self.allocator.alloc(ObjectId, g.children.len);
                var wrote: usize = 0;
                for (g.children, 0..) |child, i| {
                    const cp = childListHash(path, child, i);
                    const cid = try self.walk(child, cp, next, dest);
                    if (cid != 0) {
                        new_ids[wrote] = cid;
                        wrote += 1;
                    }
                }
                const current = new_ids[0..wrote];
                const prev: []const ObjectId = if (next.items[my].children) |p| p[0..next.items[my].children_len] else &.{};

                for (prev) |old_id| {
                    if (!containsId(current, old_id)) {
                        try dest.append(.{ .remove_child = .{ .parent = id, .child = old_id } });
                    }
                }
                for (current, 0..) |cid, i| {
                    if (!containsId(prev, cid)) {
                        try dest.append(.{ .insert_child = .{ .parent = id, .index = i, .child = cid } });
                    }
                }
                var k: usize = current.len;
                while (k > 0) {
                    k -= 1;
                    const cid = current[k];
                    if (!containsId(prev, cid)) continue;
                    if (prevIndexOf(prev, cid) == k) continue;
                    try dest.append(.{ .insert_child = .{ .parent = id, .index = k, .child = cid } });
                }

                if (next.items[my].children) |old| self.allocator.free(old);
                next.items[my].children = new_ids;
                next.items[my].children_len = wrote;
            },
            .button => |b| {
                const cp = childPath(path, b.content.*, "content");
                const cid = try self.walk(b.content.*, cp, next, dest);
                if (cid != 0) {
                    const prev = next.items[my].relation_child;
                    if (is_new or prev == null or prev.? != cid) {
                        try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.content, .child = cid } });
                        next.items[my].relation_child = cid;
                    }
                } else if (next.items[my].relation_child != null) {
                    try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.content, .child = null } });
                    next.items[my].relation_child = null;
                }
                if (b.flyout) |fv| {
                    const fp = childPath(path, fv.*, "flyout");
                    const fcid = try self.walk(fv.*, fp, next, dest);
                    if (fcid != 0) {
                        const prev = next.items[my].flyout_child;
                        if (is_new or prev == null or prev.? != fcid) {
                            try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.flyout, .child = fcid } });
                            next.items[my].flyout_child = fcid;
                        }
                    } else if (next.items[my].flyout_child != null) {
                        try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.flyout, .child = null } });
                        next.items[my].flyout_child = null;
                    }
                } else if (next.items[my].flyout_child != null) {
                    try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.flyout, .child = null } });
                    next.items[my].flyout_child = null;
                }
            },
            .check_box => |cb| try self.walkContent(id, path, cb.content, my, is_new, next, dest),
            .radio_button => |rb| try self.walkContent(id, path, rb.content, my, is_new, next, dest),
            .slider => |sl| {
                if (sl.header_view) |hv| {
                    const cp = childPath(path, hv.*, "header");
                    const cid = try self.walk(hv.*, cp, next, dest);
                    if (cid != 0) {
                        const prev = next.items[my].relation_child;
                        if (is_new or prev == null or prev.? != cid) {
                            try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.header, .child = cid } });
                            next.items[my].relation_child = cid;
                        }
                    } else if (next.items[my].relation_child != null) {
                        try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.header, .child = null } });
                        next.items[my].relation_child = null;
                    }
                } else if (next.items[my].relation_child != null) {
                    try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.header, .child = null } });
                    next.items[my].relation_child = null;
                }
            },
            .combo_box => |cb| {
                if (cb.header_view) |hv| {
                    const cp = childPath(path, hv.*, "header");
                    const cid = try self.walk(hv.*, cp, next, dest);
                    if (cid != 0) {
                        const prev = next.items[my].relation_child;
                        if (is_new or prev == null or prev.? != cid) {
                            try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.header, .child = cid } });
                            next.items[my].relation_child = cid;
                        }
                    } else if (next.items[my].relation_child != null) {
                        try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.header, .child = null } });
                        next.items[my].relation_child = null;
                    }
                } else if (next.items[my].relation_child != null) {
                    try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.header, .child = null } });
                    next.items[my].relation_child = null;
                }
            },
            .text_box => |tb| {
                if (tb.header_view) |hv| {
                    const cp = childPath(path, hv.*, "header");
                    const cid = try self.walk(hv.*, cp, next, dest);
                    if (cid != 0) {
                        const prev = next.items[my].relation_child;
                        if (is_new or prev == null or prev.? != cid) {
                            try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.header, .child = cid } });
                            next.items[my].relation_child = cid;
                        }
                    } else if (next.items[my].relation_child != null) {
                        try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.header, .child = null } });
                        next.items[my].relation_child = null;
                    }
                } else if (next.items[my].relation_child != null) {
                    try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.header, .child = null } });
                    next.items[my].relation_child = null;
                }
            },
            .scroll_viewer => |sv| {
                const cp = childPath(path, sv.child.*, "child");
                const cid = try self.walk(sv.child.*, cp, next, dest);
                if (cid != 0) {
                    const prev = next.items[my].relation_child;
                    if (is_new or prev == null or prev.? != cid) {
                        try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.child, .child = cid } });
                        next.items[my].relation_child = cid;
                    }
                } else if (next.items[my].relation_child != null) {
                    try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.child, .child = null } });
                    next.items[my].relation_child = null;
                }
            },
            .generated => |g| try self.walkGeneratedChildren(id, path, g, my, is_new, next, dest),
            else => {},
        }

        switch (v) {
            .button => |b| try diffEvent(self, dest, next, my, .click, b.on_click),
            .text => |t| try diffEvent(self, dest, next, my, .is_text_trimmed_changed, t.on_is_text_trimmed_changed),
            .text_box => |t| try diffEvent(self, dest, next, my, .text_changed, t.on_text_changed),
            .check_box => |cb| {
                try diffEvent(self, dest, next, my, .checked, cb.on_checked);
                try diffEvent(self, dest, next, my, .unchecked, cb.on_unchecked);
                try diffEvent(self, dest, next, my, .indeterminate, cb.on_indeterminate);
            },
            .radio_button => |rb| {
                try diffEvent(self, dest, next, my, .checked, rb.on_checked);
                try diffEvent(self, dest, next, my, .unchecked, rb.on_unchecked);
            },
            .toggle_switch => |t| try diffEvent(self, dest, next, my, .toggled, t.on_toggled),
            .slider => |s| try diffEvent(self, dest, next, my, .value_changed, s.on_value_changed),
            .scroll_viewer => |sv| {
                try diffEvent(self, dest, next, my, .scroll_viewer_view_changed, sv.on_view_changed);
                try diffEvent(self, dest, next, my, .scroll_viewer_view_changed_intermediate, sv.on_view_changed_intermediate);
                try diffEvent(self, dest, next, my, .manipulation_completed, sv.on_manipulation_completed);
            },
            .combo_box => |cb| {
                try diffEvent(self, dest, next, my, .selection_changed, cb.on_selection_changed);
                try diffEvent(self, dest, next, my, .text_submitted, cb.on_text_submitted);
            },
            .items_repeater => |r| {
                try diffEvent(self, dest, next, my, .element_prepared, r.on_element_prepared);
                try diffEvent(self, dest, next, my, .element_clearing, r.on_element_clearing);
            },
            .list_view => |lv| {
                for (lv.events) |ev| try diffEvent(self, dest, next, my, ev.event, ev.action);
            },
            .generated => |g| {
                for (g.events) |ev| try diffEvent(self, dest, next, my, ev.event, ev.action);
            },
            .grid => |g| {
                for (g.events) |ev| try diffEvent(self, dest, next, my, ev.event, ev.action);
            },
            else => {},
        }

        return id;
    }

    fn walkComponent(
        self: *Frame,
        v: View,
        parent_path: u64,
        next: *ElementList,
        dest: *MutationList,
    ) anyerror!ObjectId {
        const comp = v.component;
        const path = componentPath(parent_path, comp);

        const found = self.findPath(path);
        const reused: ?Element = if (found) |f|
            (if (f.kind == .component and f.component_instance == comp.instance) f else null)
        else
            null;
        const id = if (reused) |r| r.id else self.allocId();

        comp.instance.parent_id = self.current_component_id;
        const saved_parent = self.current_component_id;
        self.current_component_id = comp.instance.id;
        defer self.current_component_id = saved_parent;

        const my = next.items.len;
        try next.append(.{
            .kind = .component,
            .key = comp.key,
            .path = path,
            .id = id,
            .ref = comp.ref,
            .component_instance = comp.instance,
        });

        if (!comp.instance.dirty) {
            if (reused) |r| {
                if (r.subtree_end > r.subtree_start) {
                    const carried_start = next.items.len;
                    const shift = carried_start -% r.subtree_start;
                    for (self.elements.items[r.subtree_start..r.subtree_end]) |*old| {
                        try self.carryElement(old, next, shift);
                    }
                    next.items[my].subtree_start = carried_start;
                    next.items[my].subtree_end = next.items.len;
                    next.items[my].subtree_root = r.subtree_root;
                    return r.subtree_root;
                }
            }
        }

        const subtree_start = next.items.len;
        var subtree: View = .empty;
        comp.vtable.render(comp.instance, &subtree);
        try self.rendered_instances.append(self.allocator, comp.instance);
        const root_path = childPath(path, subtree, "component-root");
        const root_id = try self.walk(subtree, root_path, next, dest);
        comp.instance.dirty = false;
        next.items[my].subtree_start = subtree_start;
        next.items[my].subtree_end = next.items.len;
        next.items[my].subtree_root = root_id;
        return root_id;
    }

    fn carryElement(self: *Frame, old: *const Element, next: *ElementList, shift: usize) !void {
        var e = old.*;
        if (e.kind == .component) {
            e.subtree_start +%= shift;
            e.subtree_end +%= shift;
        }
        e.children = null;
        e.gen_prop_hashes = null;
        e.event_handler_ctx = null;
        e.grid_lengths = null;
        errdefer {
            if (e.children) |c| self.allocator.free(c);
            if (e.gen_prop_hashes) |h| self.allocator.free(h);
            if (e.event_handler_ctx) |c| self.allocator.free(c);
            if (e.grid_lengths) |g| {
                self.allocator.free(g.rows);
                self.allocator.free(g.columns);
            }
        }
        if (old.children) |prev| e.children = try self.allocator.dupe(ObjectId, prev);
        if (old.gen_prop_hashes) |prev| e.gen_prop_hashes = try self.allocator.dupe(?u64, prev);
        if (old.event_handler_ctx) |prev| e.event_handler_ctx = try self.allocator.dupe(?*anyopaque, prev);
        if (old.grid_lengths) |g| {
            e.grid_lengths = .{
                .rows = try self.allocator.dupe(ir.GridLength, g.rows),
                .columns = try self.allocator.dupe(ir.GridLength, g.columns),
            };
        }
        try next.append(e);
    }

    fn walkContent(
        self: *Frame,
        id: ObjectId,
        path: u64,
        content: *const View,
        my: usize,
        is_new: bool,
        next: *ElementList,
        dest: *MutationList,
    ) !void {
        const cp = childPath(path, content.*, "content");
        const cid = try self.walk(content.*, cp, next, dest);
        if (cid != 0) {
            const prev = next.items[my].relation_child;
            if (is_new or prev == null or prev.? != cid) {
                try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.content, .child = cid } });
                next.items[my].relation_child = cid;
            }
        } else if (next.items[my].relation_child != null) {
            try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.content, .child = null } });
            next.items[my].relation_child = null;
        }
    }

    fn walkGeneratedChildren(
        self: *Frame,
        id: ObjectId,
        path: u64,
        g: View.Generated,
        my: usize,
        is_new: bool,
        next: *ElementList,
        dest: *MutationList,
    ) !void {
        if (g.flyout) |fv| {
            const fp = childPath(path, fv.*, "flyout");
            const fcid = try self.walk(fv.*, fp, next, dest);
            if (fcid != 0) {
                const prev = next.items[my].flyout_child;
                if (is_new or prev == null or prev.? != fcid) {
                    try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.flyout, .child = fcid } });
                    next.items[my].flyout_child = fcid;
                }
            } else if (next.items[my].flyout_child != null) {
                try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.flyout, .child = null } });
                next.items[my].flyout_child = null;
            }
        } else if (next.items[my].flyout_child != null) {
            try dest.append(.{ .set_relation = .{ .id = id, .rel = RelationId.flyout, .child = null } });
            next.items[my].flyout_child = null;
        }
        const d = generated_controls.descriptor(g.descriptor);
        switch (d.children) {
            .none => {},

            .single_content, .named_slots => {
                for (g.children) |gc| {
                    const view = gc.view orelse continue;
                    const slot = gc.slot;
                    if (slot >= desc_mod.max_slots) continue;
                    const seg = if (slot < d.child_slots.len) d.child_slots[slot] else fmtIndex(slot);
                    const cp = childPath(path, view.*, seg);
                    const cid = try self.walk(view.*, cp, next, dest);
                    if (cid != 0) {
                        const prev = next.items[my].generated_relation_children[slot];
                        if (is_new or prev == null or prev.? != cid) {
                            try dest.append(.{ .set_relation = .{
                                .id = id,
                                .rel = .generated,
                                .child = cid,
                                .gen_slot = slot,
                            } });
                            next.items[my].generated_relation_children[slot] = cid;
                        }
                    } else if (next.items[my].generated_relation_children[slot] != null) {
                        try dest.append(.{ .set_relation = .{
                            .id = id,
                            .rel = .generated,
                            .child = null,
                            .gen_slot = slot,
                        } });
                        next.items[my].generated_relation_children[slot] = null;
                    }
                }
            },

            .panel => {
                var panel_views: []const View = &.{};
                for (g.children) |gc| {
                    if (gc.views.len != 0) {
                        panel_views = gc.views;
                        break;
                    }
                }
                const new_ids = try self.allocator.alloc(ObjectId, panel_views.len);
                var wrote: usize = 0;
                for (panel_views, 0..) |child, i| {
                    const cp = childListHash(path, child, i);
                    const cid = try self.walk(child, cp, next, dest);
                    if (cid != 0) {
                        new_ids[wrote] = cid;
                        wrote += 1;
                    }
                }
                const current = new_ids[0..wrote];
                const prev: []const ObjectId = if (next.items[my].children) |p| p[0..next.items[my].children_len] else &.{};
                for (prev) |old_id| {
                    if (!containsId(current, old_id)) {
                        try dest.append(.{ .remove_child = .{ .parent = id, .child = old_id } });
                    }
                }
                for (current, 0..) |cid, i| {
                    if (!containsId(prev, cid)) {
                        try dest.append(.{ .insert_child = .{ .parent = id, .index = i, .child = cid } });
                    }
                }
                var k: usize = current.len;
                while (k > 0) {
                    k -= 1;
                    const cid = current[k];
                    if (!containsId(prev, cid)) continue;
                    if (prevIndexOf(prev, cid) == k) continue;
                    try dest.append(.{ .insert_child = .{ .parent = id, .index = k, .child = cid } });
                }
                if (next.items[my].children) |old| self.allocator.free(old);
                next.items[my].children = new_ids;
                next.items[my].children_len = wrote;
            },

            .items_host, .native_items => {
                if (d.items_prop_slot) |ps| {
                    var value: ?Value = null;
                    for (g.children) |gc| {
                        if (gc.value) |v| {
                            value = v;
                            break;
                        }
                    }
                    if (value) |v| {
                        const h = ir.hashGeneratedValue(v);
                        if (is_new or next.items[my].generated_items_hash == null or next.items[my].generated_items_hash.? != h) {
                            try dest.append(.{ .set_prop = .{
                                .id = id,
                                .prop = .generated,
                                .value = v,
                                .gen_slot = ps,
                            } });
                            next.items[my].generated_items_hash = h;
                        }
                    }
                }
            },
        }
    }
};

const ROOT_HASH: u64 = 0xcbf29ce484222325;
fn childHash(parent: u64, segment: []const u8) u64 {
    var h = parent;
    for (segment) |b| {
        h ^= b;
        h *%= 0x100000001b3;
    }
    return h;
}

fn childPath(parent: u64, child: View, relation_segment: []const u8) u64 {
    var h = childHash(parent, relation_segment);
    h = foldScope(h, child.scopeOrNull());
    if (child.keyOrNull()) |k| return childHash(h, k);
    return h;
}

fn childListHash(parent: u64, child: View, index: usize) u64 {
    const seg = if (child.keyOrNull()) |k| k else fmtIndex(index);
    return foldScope(childHash(parent, seg), child.scopeOrNull());
}

fn foldScope(h: u64, scope: u64) u64 {
    if (scope == 0) return h;
    var buf: [24]u8 = undefined;
    const seg = std.fmt.bufPrint(&buf, "s{x}", .{scope}) catch "";
    return childHash(h, seg);
}

fn componentPath(parent: u64, comp: view_mod.View.ComponentView) u64 {
    var h = childHash(parent, "<component>");
    h = foldScope(h, comp.scope);
    if (comp.key) |k| h = childHash(h, k);
    return h;
}

fn hashBytes(bytes: []const u8) u64 {
    var h: u64 = ROOT_HASH;
    for (bytes) |b| {
        h ^= b;
        h *%= 0x100000001b3;
    }
    return h;
}

fn hashItems(items: []const []const u8) u64 {
    var h: u64 = ROOT_HASH;
    for (items) |s| {
        h ^= 0xFF;
        h *%= 0x100000001b3;
        for (s) |b| {
            h ^= b;
            h *%= 0x100000001b3;
        }
    }
    return h;
}

fn groupsToIR(allocator: std.mem.Allocator, specs: []const view_mod.GroupSpec) !ir.GroupedItems {
    const groups = try allocator.alloc(ir.GroupedItems.Group, specs.len);
    for (specs, 0..) |s, i| groups[i] = .{ .key = s.key, .items = s.items };
    return .{ .groups = groups };
}

fn hashGroups(groups: ir.GroupedItems) u64 {
    var h: u64 = ROOT_HASH;
    for (groups.groups) |g| {
        h ^= 0xFE;
        h *%= 0x100000001b3;
        for (g.key) |b| {
            h ^= b;
            h *%= 0x100000001b3;
        }
        h = hashItems(g.items) *% 0x9E3779B97F4A7C15 ^ h;
    }
    return h;
}

fn diffGridDefs(
    dest: *MutationList,
    next: *ElementList,
    my: usize,
    is_new: bool,
    g: View.Grid,
) !void {
    const a = dest.allocator;
    var rows = try a.alloc(ir.GridLength, g.rows.len);
    for (g.rows, 0..) |r, i| rows[i] = wireOf(r);
    var columns = try a.alloc(ir.GridLength, g.columns.len);
    for (g.columns, 0..) |c, i| columns[i] = wireOf(c);

    const new_defs = GridDefs{ .rows = rows, .columns = columns };
    const changed = blk: {
        if (is_new or next.items[my].grid_lengths == null) break :blk true;
        if (GridDefs.eql(new_defs, next.items[my].grid_lengths.?)) {
            a.free(rows);
            a.free(columns);
            break :blk false;
        }
        break :blk true;
    };
    if (changed) {
        errdefer {
            a.free(rows);
            a.free(columns);
        }
        try dest.append(.{ .set_prop = .{
            .id = next.items[my].id,
            .prop = .grid_lengths,
            .value = .{ .grid_lengths = .{ .rows = rows, .columns = columns } },
        } });
        if (next.items[my].grid_lengths) |old| {
            a.free(old.rows);
            a.free(old.columns);
        }
        next.items[my].grid_lengths = new_defs;
    }

    if (g.row_spacing != 0 and (is_new or next.items[my].grid_row_spacing != g.row_spacing)) {
        try dest.append(.{ .set_prop = .{
            .id = next.items[my].id,
            .prop = .grid_row_spacing,
            .value = .{ .number = g.row_spacing },
        } });
        next.items[my].grid_row_spacing = g.row_spacing;
    }
    if (g.column_spacing != 0 and (is_new or next.items[my].grid_column_spacing != g.column_spacing)) {
        try dest.append(.{ .set_prop = .{
            .id = next.items[my].id,
            .prop = .grid_column_spacing,
            .value = .{ .number = g.column_spacing },
        } });
        next.items[my].grid_column_spacing = g.column_spacing;
    }
}

fn wireOf(v: GridLength) ir.GridLength {
    return switch (v) {
        .auto => .{ .value = 0, .unit = .auto },
        .pixel => |x| .{ .value = x, .unit = .pixel },
        .star => |x| .{ .value = x, .unit = .star },
    };
}

fn diffProp(
    dest: *MutationList,
    next: *ElementList,
    my: usize,
    is_new: bool,
    prop: PropertyId,
    value: Value,
) !void {
    const new_text_hash: ?u64 = switch (prop) {
        .text => hashBytes(value.text),
        else => null,
    };
    const changed = switch (prop) {
        .text => blk: {
            if (next.items[my].text_hash) |h| break :blk h != new_text_hash.?;
            break :blk true;
        },
        else => false,
    };
    if (is_new or changed) {
        try dest.append(.{ .set_prop = .{ .id = next.items[my].id, .prop = prop, .value = value } });
        switch (prop) {
            .text => next.items[my].text_hash = new_text_hash,
            else => {},
        }
    }
}

fn diffStyle(
    dest: *MutationList,
    next: *ElementList,
    my: usize,
    is_new: bool,
    style: Style,
) !void {
    const prev: ?Style = next.items[my].style;
    const p: Style = prev orelse .{};

    try diffNum(dest, next, my, is_new, .width, style.width, p.width);
    try diffNum(dest, next, my, is_new, .height, style.height, p.height);
    try diffNum(dest, next, my, is_new, .opacity, style.opacity, p.opacity);
    try diffNum(dest, next, my, is_new, .font_size, style.font_size, p.font_size);
    try diffFlag(dest, next, my, is_new, .font_weight, if (style.font_weight) |x| @as(i32, x) else null, if (p.font_weight) |x| @as(i32, x) else null);
    try diffFlag(dest, next, my, is_new, .font_style, if (style.font_style) |x| @backingInt(x) else null, if (p.font_style) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .font_stretch, if (style.font_stretch) |x| @backingInt(x) else null, if (p.font_stretch) |x| @backingInt(x) else null);
    try diffColor(dest, next, my, is_new, .background, style.background, p.background);
    try diffColor(dest, next, my, is_new, .foreground, style.foreground, p.foreground);
    try diffColor(dest, next, my, is_new, .pane_background, style.pane_background, p.pane_background);
    try diffColor(dest, next, my, is_new, .fill, style.fill, p.fill);
    try diffColor(dest, next, my, is_new, .stroke, style.stroke, p.stroke);
    if (style.margin_ref == null)
        try diffFour(dest, next, my, is_new, .margin, style.margin, p.margin, &next.items[my].margin_ref_hash);
    if (style.padding_ref == null)
        try diffFour(dest, next, my, is_new, .padding, style.padding, p.padding, &next.items[my].padding_ref_hash);
    if (style.corner_radius_ref == null)
        try diffFour(dest, next, my, is_new, .corner_radius, style.corner_radius, p.corner_radius, &next.items[my].corner_radius_ref_hash);
    if (style.border_thickness_ref == null)
        try diffFour(dest, next, my, is_new, .border_thickness, style.border_thickness, p.border_thickness, &next.items[my].border_thickness_ref_hash);
    try diffFourRef(dest, next, my, is_new, .margin, style.margin_ref, &next.items[my].margin_ref_hash);
    try diffFourRef(dest, next, my, is_new, .padding, style.padding_ref, &next.items[my].padding_ref_hash);
    try diffFourRef(dest, next, my, is_new, .corner_radius, style.corner_radius_ref, &next.items[my].corner_radius_ref_hash);
    try diffFourRef(dest, next, my, is_new, .border_thickness, style.border_thickness_ref, &next.items[my].border_thickness_ref_hash);
    try diffApplyStyle(dest, next, my, is_new, style.apply_style, &next.items[my].apply_style_hash);
    try diffFlag(dest, next, my, is_new, .visibility, if (style.visibility) |x| @backingInt(x) else null, if (p.visibility) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .h_align, if (style.h_align) |x| @backingInt(x) else null, if (p.h_align) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .v_align, if (style.v_align) |x| @backingInt(x) else null, if (p.v_align) |x| @backingInt(x) else null);

    try diffNum(dest, next, my, is_new, .min_width, style.min_width, p.min_width);
    try diffNum(dest, next, my, is_new, .max_width, style.max_width, p.max_width);
    try diffNum(dest, next, my, is_new, .min_height, style.min_height, p.min_height);
    try diffNum(dest, next, my, is_new, .max_height, style.max_height, p.max_height);
    try diffFlag(dest, next, my, is_new, .flow_direction, if (style.flow_direction) |x| @backingInt(x) else null, if (p.flow_direction) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .requested_theme, if (style.requested_theme) |x| @backingInt(x) else null, if (p.requested_theme) |x| @backingInt(x) else null);
    try diffFour(dest, next, my, is_new, .focus_visual_margin, style.focus_visual_margin, p.focus_visual_margin, &next.items[my].focus_visual_margin_ref_hash);
    try diffFour(dest, next, my, is_new, .focus_visual_primary_thickness, style.focus_visual_primary_thickness, p.focus_visual_primary_thickness, &next.items[my].focus_visual_primary_thickness_ref_hash);
    try diffFour(dest, next, my, is_new, .focus_visual_secondary_thickness, style.focus_visual_secondary_thickness, p.focus_visual_secondary_thickness, &next.items[my].focus_visual_secondary_thickness_ref_hash);
    try diffFlag(dest, next, my, is_new, .allow_drop, if (style.allow_drop) |x| @intFromBool(x) else null, if (p.allow_drop) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .can_drag_items, if (style.can_drag_items) |x| @intFromBool(x) else null, if (p.can_drag_items) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .can_reorder_items, if (style.can_reorder_items) |x| @intFromBool(x) else null, if (p.can_reorder_items) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .is_hit_test_visible, if (style.is_hit_test_visible) |x| @intFromBool(x) else null, if (p.is_hit_test_visible) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .is_tap_enabled, if (style.is_tap_enabled) |x| @intFromBool(x) else null, if (p.is_tap_enabled) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .is_double_tap_enabled, if (style.is_double_tap_enabled) |x| @intFromBool(x) else null, if (p.is_double_tap_enabled) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .is_right_tap_enabled, if (style.is_right_tap_enabled) |x| @intFromBool(x) else null, if (p.is_right_tap_enabled) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .is_holding_enabled, if (style.is_holding_enabled) |x| @intFromBool(x) else null, if (p.is_holding_enabled) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .use_layout_rounding, if (style.use_layout_rounding) |x| @intFromBool(x) else null, if (p.use_layout_rounding) |x| @intFromBool(x) else null);

    try diffFlag(dest, next, my, is_new, .is_enabled, if (style.is_enabled) |x| @intFromBool(x) else null, if (p.is_enabled) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .is_tab_stop, if (style.is_tab_stop) |x| @intFromBool(x) else null, if (p.is_tab_stop) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .tab_index, style.tab_index, p.tab_index);
    try diffFlag(dest, next, my, is_new, .character_spacing, style.character_spacing, p.character_spacing);
    try diffColor(dest, next, my, is_new, .border_brush, style.border_brush, p.border_brush);
    try diffFlag(dest, next, my, is_new, .horizontal_content_alignment, if (style.horizontal_content_alignment) |x| @backingInt(x) else null, if (p.horizontal_content_alignment) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .vertical_content_alignment, if (style.vertical_content_alignment) |x| @backingInt(x) else null, if (p.vertical_content_alignment) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .background_sizing, if (style.background_sizing) |x| @backingInt(x) else null, if (p.background_sizing) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .is_text_scale_factor_enabled, if (style.is_text_scale_factor_enabled) |x| @intFromBool(x) else null, if (p.is_text_scale_factor_enabled) |x| @intFromBool(x) else null);

    try diffFlag(dest, next, my, is_new, .text_alignment, if (style.text_alignment) |x| @backingInt(x) else null, if (p.text_alignment) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .text_wrapping, if (style.text_wrapping) |x| @backingInt(x) else null, if (p.text_wrapping) |x| @backingInt(x) else null);
    try diffNum(dest, next, my, is_new, .line_height, style.line_height, p.line_height);
    try diffFlag(dest, next, my, is_new, .max_lines, style.max_lines, p.max_lines);
    try diffFlag(dest, next, my, is_new, .line_stacking_strategy, if (style.line_stacking_strategy) |x| @backingInt(x) else null, if (p.line_stacking_strategy) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .text_trimming, if (style.text_trimming) |x| @backingInt(x) else null, if (p.text_trimming) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .text_reading_order, if (style.text_reading_order) |x| @backingInt(x) else null, if (p.text_reading_order) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .optical_margin_alignment, if (style.optical_margin_alignment) |x| @backingInt(x) else null, if (p.optical_margin_alignment) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .is_text_selection_enabled, if (style.is_text_selection_enabled) |x| @intFromBool(x) else null, if (p.is_text_selection_enabled) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .is_color_font_enabled, if (style.is_color_font_enabled) |x| @intFromBool(x) else null, if (p.is_color_font_enabled) |x| @intFromBool(x) else null);

    try diffFlag(dest, next, my, is_new, .text_decorations, if (style.text_decorations) |x| @backingInt(x) else null, if (p.text_decorations) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .text_line_bounds, if (style.text_line_bounds) |x| @backingInt(x) else null, if (p.text_line_bounds) |x| @backingInt(x) else null);
    try diffColor(dest, next, my, is_new, .selection_highlight_color, style.selection_highlight_color, p.selection_highlight_color);
    try diffColor(dest, next, my, is_new, .focus_visual_primary_brush, style.focus_visual_primary_brush, p.focus_visual_primary_brush);
    try diffColor(dest, next, my, is_new, .focus_visual_secondary_brush, style.focus_visual_secondary_brush, p.focus_visual_secondary_brush);
    try diffFlag(dest, next, my, is_new, .composite_mode, if (style.composite_mode) |x| @backingInt(x) else null, if (p.composite_mode) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .high_contrast_adjustment, if (style.high_contrast_adjustment) |x| @backingInt(x) else null, if (p.high_contrast_adjustment) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .use_system_focus_visuals, if (style.use_system_focus_visuals) |x| @intFromBool(x) else null, if (p.use_system_focus_visuals) |x| @intFromBool(x) else null);
    try diffNum(dest, next, my, is_new, .rotation, style.rotation, p.rotation);
    try diffNum(dest, next, my, is_new, .rasterization_scale, style.rasterization_scale, p.rasterization_scale);
    try diffFlag(dest, next, my, is_new, .allow_focus_on_interaction, if (style.allow_focus_on_interaction) |x| @intFromBool(x) else null, if (p.allow_focus_on_interaction) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .allow_focus_when_disabled, if (style.allow_focus_when_disabled) |x| @intFromBool(x) else null, if (p.allow_focus_when_disabled) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .element_sound_mode, if (style.element_sound_mode) |x| @backingInt(x) else null, if (p.element_sound_mode) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .requires_pointer, if (style.requires_pointer) |x| @backingInt(x) else null, if (p.requires_pointer) |x| @backingInt(x) else null);

    try diffFontFamily(dest, next, my, is_new, style.font_family);
    try diffTransform(dest, next, my, is_new, .render_transform, style.render_transform, p.render_transform);
    try diffRect(dest, next, my, is_new, .clip, style.clip, p.clip);

    try diffCheckState(dest, next, my, style.is_checked, p.is_checked);
    try diffFlag(dest, next, my, is_new, .is_three_state, if (style.is_three_state) |x| @intFromBool(x) else null, if (p.is_three_state) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .is_on, if (style.is_on) |x| @intFromBool(x) else null, if (p.is_on) |x| @intFromBool(x) else null);
    try diffStr(dest, next, my, .group_name, style.group_name, &next.items[my].group_name_hash);
    try diffStr(dest, next, my, .language, style.language, &next.items[my].language_hash);
    try diffNum(dest, next, my, is_new, .value, style.value, p.value);
    try diffNum(dest, next, my, is_new, .minimum, style.minimum, p.minimum);
    try diffNum(dest, next, my, is_new, .maximum, style.maximum, p.maximum);
    try diffNum(dest, next, my, is_new, .tick_frequency, style.tick_frequency, p.tick_frequency);
    try diffNum(dest, next, my, is_new, .step_frequency, style.step_frequency, p.step_frequency);
    try diffNum(dest, next, my, is_new, .small_change, style.small_change, p.small_change);
    try diffFlag(dest, next, my, is_new, .snaps_to, if (style.snaps_to) |x| @intFromBool(x) else null, if (p.snaps_to) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .slider_orientation, if (style.slider_orientation) |x| @backingInt(x) else null, if (p.slider_orientation) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .tick_placement, if (style.tick_placement) |x| @backingInt(x) else null, if (p.tick_placement) |x| @backingInt(x) else null);
    try diffStr(dest, next, my, .slider_header, style.header, &next.items[my].slider_header_hash);
    try diffFlag(dest, next, my, is_new, .is_direction_reversed, if (style.is_direction_reversed) |x| @intFromBool(x) else null, if (p.is_direction_reversed) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .is_indeterminate, if (style.is_indeterminate) |x| @intFromBool(x) else null, if (p.is_indeterminate) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .is_active, if (style.is_active) |x| @intFromBool(x) else null, if (p.is_active) |x| @intFromBool(x) else null);
    try diffStr(dest, next, my, .placeholder_text, style.placeholder_text, &next.items[my].placeholder_hash);
    try diffFlag(dest, next, my, is_new, .is_read_only, if (style.is_read_only) |x| @intFromBool(x) else null, if (p.is_read_only) |x| @intFromBool(x) else null);

    try diffFlag(dest, next, my, is_new, .grid_row, style.grid_row, p.grid_row);
    try diffFlag(dest, next, my, is_new, .grid_column, style.grid_column, p.grid_column);
    try diffFlag(dest, next, my, is_new, .grid_row_span, style.grid_row_span, p.grid_row_span);
    try diffFlag(dest, next, my, is_new, .grid_column_span, style.grid_column_span, p.grid_column_span);
    try diffNum(dest, next, my, is_new, .canvas_left, style.canvas_left, p.canvas_left);
    try diffNum(dest, next, my, is_new, .canvas_top, style.canvas_top, p.canvas_top);
    try diffFlag(dest, next, my, is_new, .canvas_z_index, style.canvas_z_index, p.canvas_z_index);
    try diffStr(dest, next, my, .element_name, style.element_name, &next.items[my].element_name_hash);
    try diffStr(dest, next, my, .relative_right_of, style.relative_right_of, &next.items[my].relative_right_of_hash);
    try diffStr(dest, next, my, .relative_left_of, style.relative_left_of, &next.items[my].relative_left_of_hash);
    try diffStr(dest, next, my, .relative_below, style.relative_below, &next.items[my].relative_below_hash);
    try diffFlag(dest, next, my, is_new, .relative_align_right_with_panel, if (style.relative_align_right_with_panel) |x| @intFromBool(x) else null, if (p.relative_align_right_with_panel) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .relative_align_left_with_panel, if (style.relative_align_left_with_panel) |x| @intFromBool(x) else null, if (p.relative_align_left_with_panel) |x| @intFromBool(x) else null);
    try diffFlag(dest, next, my, is_new, .relative_align_top_with_panel, if (style.relative_align_top_with_panel) |x| @intFromBool(x) else null, if (p.relative_align_top_with_panel) |x| @intFromBool(x) else null);
    try diffStr(dest, next, my, .relative_align_horizontal_center_with, style.relative_align_horizontal_center_with, &next.items[my].relative_align_horizontal_center_with_hash);
    try diffStr(dest, next, my, .relative_align_left_with, style.relative_align_left_with, &next.items[my].relative_align_left_with_hash);
    try diffStr(dest, next, my, .relative_align_vertical_center_with, style.relative_align_vertical_center_with, &next.items[my].relative_align_vertical_center_with_hash);
    try diffFlag(dest, next, my, is_new, .wrap_grid_row_span, style.wrap_grid_row_span, p.wrap_grid_row_span);
    try diffFlag(dest, next, my, is_new, .wrap_grid_column_span, style.wrap_grid_column_span, p.wrap_grid_column_span);
    try diffFlag(dest, next, my, is_new, .scroll_horizontal_bar, if (style.scroll_horizontal_bar) |x| @backingInt(x) else null, if (p.scroll_horizontal_bar) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .scroll_vertical_bar, if (style.scroll_vertical_bar) |x| @backingInt(x) else null, if (p.scroll_vertical_bar) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .scroll_horizontal_mode, if (style.scroll_horizontal_mode) |x| @backingInt(x) else null, if (p.scroll_horizontal_mode) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .scroll_vertical_mode, if (style.scroll_vertical_mode) |x| @backingInt(x) else null, if (p.scroll_vertical_mode) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .zoom_mode, if (style.zoom_mode) |x| @backingInt(x) else null, if (p.zoom_mode) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .selected_index, style.selected_index, p.selected_index);
    try diffFourRef(dest, next, my, is_new, .image_source_ref, style.image_source_ref, &next.items[my].image_source_ref_hash);
    try diffFlag(dest, next, my, is_new, .image_stretch, if (style.image_stretch) |x| @backingInt(x) else null, if (p.image_stretch) |x| @backingInt(x) else null);
    try diffFour(dest, next, my, is_new, .image_nine_grid, style.nine_grid, p.nine_grid, null);
    try diffFlag(dest, next, my, is_new, .image_decode_pixel_height, style.decode_pixel_height, p.decode_pixel_height);
    try diffFlag(dest, next, my, is_new, .image_auto_play, if (style.auto_play) |x| @intFromBool(x) else null, if (p.auto_play) |x| @intFromBool(x) else null);

    try diffStr(dest, next, my, .tool_tip, style.tool_tip, &next.items[my].tool_tip_hash);
    try diffValue(dest, next, my, is_new, .tool_tip_object, if (style.tool_tip_object) |s| Value{ .tool_tip = s } else null, &next.items[my].tool_tip_object_hash);
    try diffValue(dest, next, my, is_new, .rich_inline, if (style.rich_inline) |s| Value{ .rich_inline = s } else null, &next.items[my].rich_inline_hash);
    try diffValue(dest, next, my, is_new, .shadow, if (style.shadow) |s| Value{ .shadow = s } else null, &next.items[my].shadow_hash);
    try diffValue(dest, next, my, is_new, .context_flyout, if (style.context_flyout) |items| Value{ .menu_items = items } else null, &next.items[my].context_flyout_hash);
    const share_menu_v: ?i32 = if (style.share_menu) |x| @intFromBool(x) else null;
    try diffFlag(dest, next, my, is_new, .share_menu, share_menu_v, next.items[my].share_menu_prev);
    next.items[my].share_menu_prev = share_menu_v;
    try diffStr(dest, next, my, .full_description, style.full_description, &next.items[my].full_description_hash);
    try diffStr(dest, next, my, .automation_name, style.automation_name, &next.items[my].automation_name_hash);
    try diffStr(dest, next, my, .automation_id, style.automation_id, &next.items[my].automation_id_hash);
    try diffFlag(dest, next, my, is_new, .heading_level, style.heading_level, p.heading_level);
    try diffValue(dest, next, my, is_new, .labeled_by_ref, if (style.labeled_by_ref) |s| Value{ .ref_slot = s } else null, &next.items[my].labeled_by_ref_hash);
    try diffValue(dest, next, my, is_new, .overflow_target_ref, if (style.overflow_target_ref) |s| Value{ .ref_slot = s } else null, &next.items[my].overflow_target_ref_hash);
    try diffStr(dest, next, my, .access_key, style.access_key, &next.items[my].access_key_hash);
    try diffFlag(dest, next, my, is_new, .landmark_type, if (style.landmark_type) |x| @backingInt(x) else null, if (p.landmark_type) |x| @backingInt(x) else null);
    try diffStr(dest, next, my, .localized_landmark_type, style.localized_landmark_type, &next.items[my].localized_landmark_type_hash);
    try diffStr(dest, next, my, .help_text, style.help_text, &next.items[my].help_text_hash);
    try diffFlag(dest, next, my, is_new, .accessibility_view, if (style.accessibility_view) |x| @backingInt(x) else null, if (p.accessibility_view) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .position_in_set, style.position_in_set, p.position_in_set);
    try diffFlag(dest, next, my, is_new, .size_of_set, style.size_of_set, p.size_of_set);
    try diffFlag(dest, next, my, is_new, .automation_control_type, if (style.automation_control_type) |x| @backingInt(x) else null, if (p.automation_control_type) |x| @backingInt(x) else null);
    try diffFlag(dest, next, my, is_new, .drag_region, if (style.drag_region) |x| @backingInt(x) else null, if (p.drag_region) |x| @backingInt(x) else null);
    try diffStr(dest, next, my, .localized_control_type, style.localized_control_type, &next.items[my].localized_control_type_hash);
    try diffFlag(dest, next, my, is_new, .live_setting, if (style.live_setting) |x| @backingInt(x) else null, if (p.live_setting) |x| @backingInt(x) else null);

    next.items[my].style = style;
}

fn diffNum(
    dest: *MutationList,
    next: *ElementList,
    my: usize,
    is_new: bool,
    prop: PropertyId,
    new_v: ?f64,
    prev_v: ?f64,
) !void {
    const v = new_v orelse return;
    if (!is_new and prev_v != null and v == prev_v.?) return;
    try dest.append(.{ .set_prop = .{ .id = next.items[my].id, .prop = prop, .value = .{ .number = v } } });
}

fn diffValue(
    dest: *MutationList,
    next: *ElementList,
    my: usize,
    is_new: bool,
    prop: PropertyId,
    v: ?Value,
    memo: *?u64,
) !void {
    const value = v orelse return;
    const h = ir.hashGeneratedValue(value);
    if (!is_new and memo.* != null and memo.*.? == h) return;
    memo.* = h;
    try dest.append(.{ .set_prop = .{ .id = next.items[my].id, .prop = prop, .value = value } });
}

fn brushFingerprint(b: Brush) u64 {
    return switch (b) {
        .solid => |c| @as(u64, c),
        .theme => |t| @as(u64, 1) << 63 | (hashBytes(t.key) & (@as(u64, 1) << 63) -% 1),
        .gradient => |g| @as(u64, 2) << 62 | (ir.hashGeneratedValue(.{ .gradient = g }) & ((@as(u64, 1) << 62) -% 1)),
    };
}

fn diffColor(
    dest: *MutationList,
    next: *ElementList,
    my: usize,
    is_new: bool,
    prop: PropertyId,
    new_v: ?Brush,
    prev_v: ?Brush,
) !void {
    const b = new_v orelse return;
    if (!is_new and prev_v != null and brushFingerprint(b) == brushFingerprint(prev_v.?)) return;
    const value: Value = switch (b) {
        .solid => |c| .{ .color = c },
        .theme => |t| .{ .theme = t.key },
        .gradient => |g| .{ .gradient = g },
    };
    try dest.append(.{ .set_prop = .{ .id = next.items[my].id, .prop = prop, .value = value } });
}

fn diffFour(
    dest: *MutationList,
    next: *ElementList,
    my: usize,
    is_new: bool,
    prop: PropertyId,
    new_v: ?Four,
    prev_v: ?Four,
    ref_hash_slot: ?*?u64,
) !void {
    const v = new_v orelse {
        if (!is_new and prev_v != null and
            (ref_hash_slot == null or ref_hash_slot.?.* == null))
        {
            try dest.append(.{ .set_prop = .{
                .id = next.items[my].id,
                .prop = prop,
                .value = .{ .four = .{ 0, 0, 0, 0 } },
            } });
        }
        return;
    };
    if (!is_new and prev_v != null and std.meta.eql(v, prev_v.?)) return;
    try dest.append(.{ .set_prop = .{ .id = next.items[my].id, .prop = prop, .value = .{ .four = v } } });
}

fn diffApplyStyle(
    dest: *MutationList,
    next: *ElementList,
    my: usize,
    is_new: bool,
    new_v: ?[]const u8,
    hash_slot: *?u64,
) !void {
    const k = new_v orelse {
        hash_slot.* = null;
        return;
    };
    const h = hashBytes(k);
    if (!is_new and hash_slot.* != null and hash_slot.*.? == h) return;
    try dest.append(.{ .set_prop = .{
        .id = next.items[my].id,
        .prop = .apply_style,
        .value = .{ .theme = k },
    } });
    hash_slot.* = h;
}

fn diffFourRef(
    dest: *MutationList,
    next: *ElementList,
    my: usize,
    is_new: bool,
    prop: PropertyId,
    new_v: ?view_mod.ThemeRef,
    hash_slot: *?u64,
) !void {
    const t = new_v orelse {
        hash_slot.* = null;
        return;
    };
    const h = hashBytes(t.key);
    if (!is_new and hash_slot.* != null and hash_slot.*.? == h) return;
    try dest.append(.{ .set_prop = .{
        .id = next.items[my].id,
        .prop = prop,
        .value = .{ .theme = t.key },
    } });
    hash_slot.* = h;
}

fn diffFontFamily(
    dest: *MutationList,
    next: *ElementList,
    my: usize,
    is_new: bool,
    new_v: ?[]const u8,
) !void {
    const s = new_v orelse return;
    const h = hashBytes(s);
    if (!is_new and next.items[my].font_family_hash != null and next.items[my].font_family_hash.? == h) return;
    try dest.append(.{ .set_prop = .{
        .id = next.items[my].id,
        .prop = .font_family,
        .value = .{ .font_family = s },
    } });
    next.items[my].font_family_hash = h;
}

fn diffTransform(
    dest: *MutationList,
    next: *ElementList,
    my: usize,
    is_new: bool,
    prop: PropertyId,
    new_v: ?Transform,
    prev_v: ?Transform,
) !void {
    const v = new_v orelse return;
    if (!is_new and prev_v != null and std.meta.eql(v, prev_v.?)) return;
    const a: [9]f64 = .{
        v.center_x, v.center_y, v.scale_x,     v.scale_y,     v.skew_x,
        v.skew_y,   v.rotation, v.translate_x, v.translate_y,
    };
    try dest.append(.{ .set_prop = .{ .id = next.items[my].id, .prop = prop, .value = .{ .transform = a } } });
}

fn diffRect(
    dest: *MutationList,
    next: *ElementList,
    my: usize,
    is_new: bool,
    prop: PropertyId,
    new_v: ?Rect,
    prev_v: ?Rect,
) !void {
    const v = new_v orelse return;
    if (!is_new and prev_v != null and std.meta.eql(v, prev_v.?)) return;
    const a: [4]f64 = .{ v.x, v.y, v.width, v.height };
    try dest.append(.{ .set_prop = .{ .id = next.items[my].id, .prop = prop, .value = .{ .clip_rect = a } } });
}

fn diffFlag(
    dest: *MutationList,
    next: *ElementList,
    my: usize,
    is_new: bool,
    prop: PropertyId,
    new_v: ?i32,
    prev_v: ?i32,
) !void {
    const v = new_v orelse return;
    if (!is_new and prev_v != null and v == prev_v.?) return;
    try dest.append(.{ .set_prop = .{ .id = next.items[my].id, .prop = prop, .value = .{ .flag = v } } });
}

fn diffCheckState(
    dest: *MutationList,
    next: *ElementList,
    my: usize,
    new_v: ?CheckState,
    prev_v: ?CheckState,
) !void {
    const v = new_v orelse return;
    if (prev_v != null and v == prev_v.?) return;
    const b: ?bool = switch (v) {
        .unchecked => false,
        .checked => true,
        .indeterminate => null,
    };
    try dest.append(.{ .set_prop = .{
        .id = next.items[my].id,
        .prop = .is_checked,
        .value = .{ .opt_bool = b },
    } });
}

fn diffStr(
    dest: *MutationList,
    next: *ElementList,
    my: usize,
    prop: PropertyId,
    new_v: ?[]const u8,
    hash_ptr: *?u64,
) !void {
    const s = new_v orelse return;
    const h = hashBytes(s);
    if (hash_ptr.* != null and hash_ptr.*.? == h) return;
    try dest.append(.{ .set_prop = .{
        .id = next.items[my].id,
        .prop = prop,
        .value = .{ .str = s },
    } });
    hash_ptr.* = h;
}

fn diffEvent(
    self: *Frame,
    dest: *MutationList,
    next: *ElementList,
    my: usize,
    event: EventId,
    act: ?Action,
) !void {
    const idx = @backingInt(event);
    const bit: u128 = @as(u128, 1) << @as(u7, @intCast(idx));
    const attached = (next.items[my].events_mask & bit) != 0;
    if (act) |a| {
        const ctx_new = toHandlerRef(a).ctx;

        const need = idx + 1;
        if (next.items[my].event_handler_ctx) |old| {
            if (old.len < need) {
                const grown = try self.allocator.alloc(?*anyopaque, need);
                @memcpy(grown[0..old.len], old);
                @memset(grown[old.len..], null);
                self.allocator.free(old);
                next.items[my].event_handler_ctx = grown;
            }
        } else {
            const fresh = try self.allocator.alloc(?*anyopaque, need);
            @memset(fresh, null);
            next.items[my].event_handler_ctx = fresh;
        }
        const slots = next.items[my].event_handler_ctx.?;
        const ctx_old = slots[idx];

        if (!attached or ctx_old == null or ctx_old.? != ctx_new) {
            if (attached) {
                try dest.append(.{ .remove_event = .{ .id = next.items[my].id, .event = event } });
            }
            try dest.append(.{ .add_event = .{
                .id = next.items[my].id,
                .event = event,
                .handler = toHandlerRef(a),
            } });
            next.items[my].events_mask |= bit;
            slots[idx] = ctx_new;
        }
    } else if (attached) {
        try dest.append(.{ .remove_event = .{ .id = next.items[my].id, .event = event } });
        next.items[my].events_mask &= ~bit;
        if (next.items[my].event_handler_ctx) |slots| {
            if (idx < slots.len) slots[idx] = null;
        }
    }
}

fn containsId(ids: []const ObjectId, id: ObjectId) bool {
    for (ids) |x| if (x == id) return true;
    return false;
}

fn prevIndexOf(ids: []const ObjectId, id: ObjectId) ?usize {
    for (ids, 0..) |x, i| if (x == id) return i;
    return null;
}

fn fmtIndex(i: usize) []const u8 {
    const table = [_][]const u8{
        "0",  "1",  "2",  "3",  "4",  "5",  "6",  "7",  "8",  "9",
        "10", "11", "12", "13", "14", "15", "16", "17", "18", "19",
        "20", "21", "22", "23", "24", "25", "26", "27", "28", "29",
        "30", "31", "32", "33", "34", "35", "36", "37", "38", "39",
        "40", "41", "42", "43", "44", "45", "46", "47", "48", "49",
        "50", "51", "52", "53", "54", "55", "56", "57", "58", "59",
        "60", "61", "62", "63",
    };
    return if (i < table.len) table[i] else "64+";
}

fn toHandlerRef(action: Action) HandlerRef {
    return view_mod.toHandlerRef(action);
}

fn makeAction() Action {
    return .{ .ctx = @ptrFromInt(@as(usize, 0x1)), .invoke = dummyInvoke };
}
fn dummyInvoke(_: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) u32 {
    return 0;
}

fn countTag(items: []const Mutation, comptime tag: std.meta.Tag(Mutation)) usize {
    var n: usize = 0;
    for (items) |m| {
        if (@as(std.meta.Tag(Mutation), m) == tag) n += 1;
    }
    return n;
}

fn fakeListViewCell(_: *anyopaque, _: i32, _: []const u8, _: std.mem.Allocator) anyerror!View {
    return .empty;
}

fn countGridLengths(items: []const Mutation) usize {
    var n: usize = 0;
    for (items) |m| switch (m) {
        .set_prop => |s| if (s.prop == .grid_lengths) {
            n += 1;
        },
        else => {},
    };
    return n;
}

fn findGridLengths(items: []const Mutation) ?ir.GridDefs {
    for (items) |m| switch (m) {
        .set_prop => |s| if (s.prop == .grid_lengths) return s.value.grid_lengths,
        else => {},
    };
    return null;
}

fn testStack(_: std.mem.Allocator, children: []const View, spacing: f64, orientation: i32, style: Style) !View {
    const a = std.heap.page_allocator;
    const props = try a.dupe(ir.GeneratedProp, &.{
        .{ .slot = 0, .value = .{ .number = spacing } },
        .{ .slot = 1, .value = .{ .flag = orientation } },
    });
    const kids = try a.dupe(GeneratedChild, &.{.{ .slot = 0, .views = children }});
    return .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.stack_panel, .props = props, .children = kids, .style = style } };
}

fn testBorder(_: std.mem.Allocator, child: *const View, style: Style) !View {
    const a = std.heap.page_allocator;
    const kids = try a.dupe(GeneratedChild, &.{.{ .slot = 0, .view = child }});
    return .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.border, .children = kids, .style = style } };
}

test "first render creates the tree; click emits only set_prop(Text)" {
    const gpa = std.testing.allocator;

    var count_text: [32]u8 = undefined;
    _ = std.fmt.bufPrint(&count_text, "Count: {d}", .{0}) catch unreachable;

    const text_node: View = .{ .text = .{ .value = &count_text } };
    const plus_label: View = .{ .text = .{ .value = "+" } };
    const button_node: View = .{ .button = .{ .content = &plus_label, .on_click = makeAction() } };
    const children = [_]View{ text_node, button_node };
    const stack = try testStack(gpa, &children, 12, 0, .{});
    const border = try testBorder(gpa, &stack, .{});

    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(border, &first);

    try std.testing.expectEqual(@as(usize, 5), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .insert_child));
    try std.testing.expectEqual(@as(usize, 4), countTag(first.items, .set_prop));
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_relation));
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .add_event));

    _ = std.fmt.bufPrint(&count_text, "Count: {d}", .{1}) catch unreachable;
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(border, &second);

    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .create));
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .destroy));
    try std.testing.expectEqual(@as(usize, 1), countTag(second.items, .set_prop));
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .insert_child));
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));
}

test "native Grid events emit add_event and memoize on the next render" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const ev = [_]View.GeneratedEvent{.{
        .event = .keyboard_accelerator_invoked,
        .action = makeAction(),
    }};
    const grid: View = .{ .grid = .{ .events = &ev } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(grid, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .add_event));

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(grid, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));
}

test "#251: reused node whose handler ctx changed rebinds (remove_event + add_event)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const ctx_a: *anyopaque = @ptrFromInt(@as(usize, 0xA1));
    const ctx_b: *anyopaque = @ptrFromInt(@as(usize, 0xB2));
    const action_a: Action = .{ .ctx = ctx_a, .invoke = dummyInvoke };
    const action_b: Action = .{ .ctx = ctx_b, .invoke = dummyInvoke };

    const empty_content: View = .empty;
    const view_a: View = .{ .button = .{ .content = &empty_content, .on_click = action_a } };
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(view_a, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .add_event));
    try std.testing.expectEqual(@as(usize, 0), countTag(first.items, .remove_event));

    const view_b: View = .{ .button = .{ .content = &empty_content, .on_click = action_b } };
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(view_b, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .create));
    try std.testing.expectEqual(@as(usize, 1), countTag(second.items, .remove_event));
    try std.testing.expectEqual(@as(usize, 1), countTag(second.items, .add_event));

    var saw_remove = false;
    for (second.items) |m| switch (m) {
        .remove_event => {
            try std.testing.expect(!saw_remove);
            saw_remove = true;
            try std.testing.expectEqual(EventId.click, m.remove_event.event);
        },
        .add_event => {
            try std.testing.expect(saw_remove);
            try std.testing.expectEqual(EventId.click, m.add_event.event);
            try std.testing.expectEqual(ctx_b, m.add_event.handler.ctx);
        },
        else => {},
    };

    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(view_b, &third);
    try std.testing.expectEqual(@as(usize, 0), countTag(third.items, .remove_event));
    try std.testing.expectEqual(@as(usize, 0), countTag(third.items, .add_event));
}

test "unmount destroys all live nodes" {
    const gpa = std.testing.allocator;
    const node: View = .{ .text = .{ .value = "x" } };
    var frame = Frame.init(gpa);
    defer frame.deinit();
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), frame.elements.items.len);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(.{ .empty = {} }, &second);
    try std.testing.expectEqual(@as(usize, 1), countTag(second.items, .destroy));
    try std.testing.expectEqual(@as(usize, 0), frame.elements.items.len);
}

test "#179: single-child slot becoming .empty emits set_relation(null) BEFORE destroy" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const child: View = .{ .text = .{ .value = "old page" } };
    const kids1 = [_]GeneratedChild{.{ .slot = 0, .view = &child }};
    const page1: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.border, .children = &kids1 } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(page1, &first);
    var had_child_slot = false;
    for (first.items) |m| {
        if (m == .set_relation and m.set_relation.rel == .generated)
            had_child_slot = m.set_relation.child != null;
    }
    try std.testing.expect(had_child_slot);

    const empty: View = .{ .empty = {} };
    const kids2 = [_]GeneratedChild{.{ .slot = 0, .view = &empty }};
    const page2: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.border, .children = &kids2 } };

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(page2, &second);

    var clear_idx: ?usize = null;
    var destroy_idx: ?usize = null;
    for (second.items, 0..) |m, i| {
        if (m == .set_relation and m.set_relation.rel == .generated and m.set_relation.child == null)
            clear_idx = i;
        if (m == .destroy) destroy_idx = i;
    }
    try std.testing.expect(clear_idx != null);
    try std.testing.expect(destroy_idx != null);
    try std.testing.expect(clear_idx.? < destroy_idx.?);
    try std.testing.expectEqual(@as(usize, 1), frame.elements.items.len);
}

test "grid defs leak (issue #4): memo + borrowed wire slices freed on deinit, change, removal" {
    const gpa = std.testing.allocator;

    const rows1 = [_]GridLength{.{ .star = 1 }};
    const cols1 = [_]GridLength{.{ .pixel = 100 }};
    const grid1: View = .{ .grid = .{ .rows = &rows1, .columns = &cols1 } };

    var frame = Frame.init(gpa);
    defer frame.deinit();

    {
        var ms = MutationList.init(gpa);
        defer ms.deinit();
        try frame.reconcile(grid1, &ms);
        try std.testing.expectEqual(@as(usize, 1), countGridLengths(ms.items));
        const defs = findGridLengths(ms.items).?;
        try std.testing.expectEqual(@as(usize, 1), defs.rows.len);
        try std.testing.expectEqual(@as(f64, 1), defs.rows[0].value);
        try std.testing.expectEqual(ir.GridLength.GridUnit.star, defs.rows[0].unit);
        try std.testing.expectEqual(@as(f64, 100), defs.columns[0].value);
        try std.testing.expectEqual(ir.GridLength.GridUnit.pixel, defs.columns[0].unit);
    }

    const rows2 = [_]GridLength{ .{ .pixel = 40 }, .{ .star = 2 } };
    const cols2 = [_]GridLength{.{ .auto = {} }};
    const grid2: View = .{ .grid = .{ .rows = &rows2, .columns = &cols2 } };
    {
        var ms = MutationList.init(gpa);
        defer ms.deinit();
        try frame.reconcile(grid2, &ms);
        try std.testing.expectEqual(@as(usize, 1), countGridLengths(ms.items));
    }

    {
        var ms = MutationList.init(gpa);
        defer ms.deinit();
        try frame.reconcile(grid2, &ms);
        try std.testing.expectEqual(@as(usize, 0), countGridLengths(ms.items));
    }

    {
        var ms = MutationList.init(gpa);
        defer ms.deinit();
        try frame.reconcile(.{ .empty = {} }, &ms);
        try std.testing.expectEqual(@as(usize, 1), countTag(ms.items, .destroy));
        try std.testing.expectEqual(@as(usize, 0), frame.elements.items.len);
    }
}

test "keyed single-child page swap destroys stale subtree (All page bug)" {
    const gpa = std.testing.allocator;
    const a = std.heap.page_allocator;
    const makePage = struct {
        fn call(key: []const u8, title: []const u8, card_count: usize) !View {
            var cards = std.ArrayListUnmanaged(View).empty;
            try cards.append(a, .{ .text = .{ .value = title } });
            for (0..card_count) |i| {
                try cards.append(a, .{ .text = .{ .value = try std.fmt.allocPrint(a, "card {d}", .{i}) } });
            }
            var page = try testStack(a, cards.items, 8, 0, .{});
            page.generated.key = key;
            return page;
        }
    }.call;

    const all_page = try a.create(View);
    all_page.* = try makePage("all", "All", 8);
    const all_view = try a.create(View);
    all_view.* = .{ .scroll_viewer = .{ .child = all_page } };

    var frame = Frame.init(gpa);
    defer frame.deinit();
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(all_view.*, &first);

    var old_page_id: ?ObjectId = null;
    for (frame.elements.items) |e| {
        if (e.key) |k| {
            if (std.mem.eql(u8, k, "all")) old_page_id = e.id;
        }
    }
    try std.testing.expect(old_page_id != null);

    const button_page = try a.create(View);
    button_page.* = try makePage("button", "Button", 1);
    const button_view = try a.create(View);
    button_view.* = .{ .scroll_viewer = .{ .child = button_page } };

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(button_view.*, &second);

    var destroyed_old = false;
    var created_new = false;
    for (second.items) |m| {
        if (m == .destroy and m.destroy.id == old_page_id.?) destroyed_old = true;
        if (m == .create and m.create.kind == .generated) created_new = true;
    }
    try std.testing.expect(destroyed_old);
    try std.testing.expect(created_new);
    for (frame.elements.items) |e| {
        if (e.key) |k| try std.testing.expect(!std.mem.eql(u8, k, "all"));
    }

    const button_page2 = try a.create(View);
    button_page2.* = try makePage("button", "Button", 2);
    const button_view2 = try a.create(View);
    button_view2.* = .{ .scroll_viewer = .{ .child = button_page2 } };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(button_view2.*, &third);
    var new_page_id: ?ObjectId = null;
    for (frame.elements.items) |e| {
        if (e.key) |k| {
            if (std.mem.eql(u8, k, "button")) new_page_id = e.id;
        }
    }
    try std.testing.expect(new_page_id != null);
    var fourth = MutationList.init(gpa);
    defer fourth.deinit();
    try frame.reconcile(button_view2.*, &fourth);
    for (fourth.items) |m| {
        if (m == .destroy) try std.testing.expect(m.destroy.id != new_page_id.?);
    }
}

test "scope folds into childPath: same key in two instances never shares a path" {
    const a = View{ .text = .{ .value = "x", .key = "same", .scope = 0x111 } };
    const b = View{ .text = .{ .value = "x", .key = "same", .scope = 0x222 } };
    const root = View{ .text = .{ .value = "x", .key = "same" } };

    const pa = childPath(ROOT_HASH, a, "child");
    const pb = childPath(ROOT_HASH, b, "child");
    const p0 = childPath(ROOT_HASH, root, "child");
    try std.testing.expect(pa != pb);
    try std.testing.expect(pa != p0);
    try std.testing.expect(pb != p0);

    try std.testing.expectEqual(childHash(childHash(ROOT_HASH, "child"), "same"), p0);

    try std.testing.expect(childListHash(ROOT_HASH, a, 0) != childListHash(ROOT_HASH, b, 0));
}

test "#277: auto content scope remounts a swapped page instead of reusing its slots" {
    const Page = struct { tag: []const u8, index: usize };
    var page1 = Page{ .tag = "sample-page-1", .index = 0 };
    var page4 = Page{ .tag = "sample-page-4", .index = 1 };
    const s1 = auto_scope.autoScope(Page, &page1);
    const s4 = auto_scope.autoScope(Page, &page4);
    try std.testing.expect(s1 != s4);

    var page1_copy = Page{ .tag = "sample-page-1", .index = 0 };
    try std.testing.expectEqual(s1, auto_scope.autoScope(Page, &page1_copy));

    const v1 = View{ .text = .{ .value = "x", .scope = @intCast(s1) } };
    const v4 = View{ .text = .{ .value = "x", .scope = @intCast(s4) } };
    try std.testing.expect(childPath(ROOT_HASH, v1, "content") != childPath(ROOT_HASH, v4, "content"));
    try std.testing.expect(childListHash(ROOT_HASH, v1, 0) != childListHash(ROOT_HASH, v4, 0));
}

const Wp11State = struct {
    text: []const u8,
    renders: usize = 0,
    unmounts: usize = 0,
};

const Wp11Ops = struct {
    fn render(inst: *instance_mod.ComponentInstance, out: *anyopaque) void {
        const s: *Wp11State = @ptrCast(@alignCast(inst.state));
        s.renders += 1;
        const v: *View = @ptrCast(@alignCast(out));
        v.* = .{ .text = .{ .value = s.text } };
    }
    fn update(inst: *instance_mod.ComponentInstance, env: instance_mod.Envelope) void {
        _ = inst;
        _ = env;
    }
    fn shouldUpdate(inst: *instance_mod.ComponentInstance, new_props: *const anyopaque) bool {
        _ = inst;
        _ = new_props;
        return true;
    }
    fn unmount(inst: *instance_mod.ComponentInstance) void {
        const s: *Wp11State = @ptrCast(@alignCast(inst.state));
        s.unmounts += 1;
    }
};

fn wp11VTable() instance_mod.ComponentVTable {
    return .{
        .render = Wp11Ops.render,
        .update = Wp11Ops.update,
        .should_update = Wp11Ops.shouldUpdate,
        .unmount = Wp11Ops.unmount,
    };
}

fn wp11Instance(state: *Wp11State, vt: *instance_mod.ComponentVTable) instance_mod.ComponentInstance {
    return .{
        .id = 1,
        .scope = 0,
        .key_hash = 1,
        .component_type = 7,
        .state = @ptrCast(state),
        .props = @ptrCast(state),
        .hooks = @ptrCast(state),
        .arena = std.heap.ArenaAllocator.init(std.testing.allocator),
        .vtable = vt,
    };
}

fn wp11View(inst: *instance_mod.ComponentInstance, vt: *instance_mod.ComponentVTable, key: []const u8, scope: u64) View {
    return .{ .component = .{
        .key = key,
        .scope = scope,
        .instance = inst,
        .vtable = vt,
    } };
}

test "WP11: componentPath folds scope so same-named root components do not collide" {
    const pa = componentPath(ROOT_HASH, .{ .key = "k", .scope = 0x111, .instance = undefined, .vtable = undefined });
    const pb = componentPath(ROOT_HASH, .{ .key = "k", .scope = 0x222, .instance = undefined, .vtable = undefined });
    const p0 = componentPath(ROOT_HASH, .{ .key = "k", .scope = 0, .instance = undefined, .vtable = undefined });
    try std.testing.expect(pa != pb);
    try std.testing.expect(pa != p0);
    try std.testing.expect(pb != p0);
    try std.testing.expectEqual(childHash(childHash(ROOT_HASH, "<component>"), "k"), p0);
}

test "WP11: .component emits no native create and reuses subtree ObjectIds" {
    const gpa = std.testing.allocator;
    var state = Wp11State{ .text = "hello" };
    var vt = wp11VTable();
    var inst = wp11Instance(&state, &vt);
    defer inst.arena.deinit();
    const tree = wp11View(&inst, &vt, "c", 0);

    var frame = Frame.init(gpa);
    defer frame.deinit();
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(tree, &first);

    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .create));
    for (first.items) |m| {
        if (m == .create) try std.testing.expectEqual(ObjectKind.text_block, m.create.kind);
    }
    try std.testing.expectEqual(@as(usize, 1), state.renders);

    var component_elems: usize = 0;
    for (frame.elements.items) |e| {
        if (e.kind == .component) {
            component_elems += 1;
            try std.testing.expectEqual(@as(?*instance_mod.ComponentInstance, &inst), e.component_instance);
        }
    }
    try std.testing.expectEqual(@as(usize, 1), component_elems);

    var subtree_id: ?ObjectId = null;
    for (frame.elements.items) |e| {
        if (e.kind == .text_block) subtree_id = e.id;
    }
    try std.testing.expect(subtree_id != null);

    inst.dirty = true;
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(tree, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .create));
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .destroy));
    var subtree_id2: ?ObjectId = null;
    for (frame.elements.items) |e| {
        if (e.kind == .text_block) subtree_id2 = e.id;
    }
    try std.testing.expectEqual(subtree_id, subtree_id2);
    try std.testing.expectEqual(@as(usize, 2), state.renders);
}

test "WP11: removing a component unmounts its instance without a native destroy" {
    const gpa = std.testing.allocator;
    var state = Wp11State{ .text = "bye" };
    var vt = wp11VTable();
    var inst = wp11Instance(&state, &vt);
    defer inst.arena.deinit();
    const tree = wp11View(&inst, &vt, "c", 0);

    var frame = Frame.init(gpa);
    defer frame.deinit();
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(tree, &first);

    var component_id: ?ObjectId = null;
    for (frame.elements.items) |e| {
        if (e.kind == .component) component_id = e.id;
    }
    try std.testing.expect(component_id != null);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(.{ .empty = {} }, &second);

    try std.testing.expectEqual(@as(usize, 1), state.unmounts);
    try std.testing.expectEqual(@as(usize, 1), countTag(second.items, .destroy));
    for (second.items) |m| {
        if (m == .destroy) try std.testing.expect(m.destroy.id != component_id.?);
    }
    try std.testing.expectEqual(@as(usize, 0), frame.elements.items.len);
}

test "WP14: dirty=false skips view()/diff but keeps subtree identity and instance" {
    const gpa = std.testing.allocator;
    var state = Wp11State{ .text = "stable" };
    var vt = wp11VTable();
    var inst = wp11Instance(&state, &vt);
    defer inst.arena.deinit();
    const tree = wp11View(&inst, &vt, "wp14", 0);

    var frame = Frame.init(gpa);
    defer frame.deinit();
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(tree, &first);
    try std.testing.expectEqual(@as(usize, 1), state.renders);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .create));

    var subtree_id: ?ObjectId = null;
    for (frame.elements.items) |e| {
        if (e.kind == .text_block) subtree_id = e.id;
    }
    try std.testing.expect(subtree_id != null);

    inst.dirty = false;
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(tree, &second);
    try std.testing.expectEqual(@as(usize, 1), state.renders);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .create));
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .destroy));
    var subtree_id2: ?ObjectId = null;
    var component_elems: usize = 0;
    for (frame.elements.items) |e| {
        if (e.kind == .text_block) subtree_id2 = e.id;
        if (e.kind == .component) component_elems += 1;
    }
    try std.testing.expectEqual(subtree_id, subtree_id2);
    try std.testing.expectEqual(@as(usize, 1), component_elems);
    try std.testing.expectEqual(@as(usize, 0), state.unmounts);

    inst.dirty = true;
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(tree, &third);
    try std.testing.expectEqual(@as(usize, 2), state.renders);
}

test "keyed list reorder moves, does not recreate" {
    const gpa = std.testing.allocator;
    const a_node: View = .{ .text = .{ .key = "a", .value = "A" } };
    const b_node: View = .{ .text = .{ .key = "b", .value = "B" } };
    const children1 = [_]View{ a_node, b_node };
    const stack1 = try testStack(gpa, &children1, 0, 0, .{});

    var frame = Frame.init(gpa);
    defer frame.deinit();
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(stack1, &first);

    var id_a: ?ObjectId = null;
    var id_b: ?ObjectId = null;
    for (frame.elements.items) |e| {
        if (e.key) |k| {
            if (std.mem.eql(u8, k, "a")) id_a = e.id;
            if (std.mem.eql(u8, k, "b")) id_b = e.id;
        }
    }
    try std.testing.expect(id_a != null and id_b != null);

    const children2 = [_]View{ b_node, a_node };
    const stack2 = try testStack(gpa, &children2, 0, 0, .{});
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(stack2, &second);

    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .create));
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .destroy));

    for (frame.elements.items) |e| {
        if (e.key) |k| {
            if (std.mem.eql(u8, k, "a")) try std.testing.expectEqual(id_a.?, e.id);
            if (std.mem.eql(u8, k, "b")) try std.testing.expectEqual(id_b.?, e.id);
        }
    }
}

test "conditional rendering inserts then removes" {
    const gpa = std.testing.allocator;
    const child: View = .{ .text = .{ .key = "tip", .value = "show" } };
    const with_children = [_]View{child};
    const with_child = try testStack(gpa, &with_children, 0, 0, .{});
    const without = try testStack(gpa, &.{}, 0, 0, .{});

    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(with_child, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .create));

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(without, &second);
    try std.testing.expectEqual(@as(usize, 1), countTag(second.items, .destroy));
    try std.testing.expectEqual(@as(usize, 1), frame.elements.items.len);
}

test "equal prop values are skipped across renders" {
    const gpa = std.testing.allocator;
    const node: View = .{ .text = .{ .value = "same" } };
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_prop));

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));
}

test "style diffs field-wise: only changed style fields emit set_prop" {
    const gpa = std.testing.allocator;
    const s1: Style = .{ .width = 120, .opacity = 0.5, .background = .{ .solid = 0xFF2563EB } };
    const node1 = try testBorder(gpa, &empty_view, s1);
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node1, &first);
    try std.testing.expectEqual(@as(usize, 3), countTag(first.items, .set_prop));

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node1, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    const s2: Style = .{ .width = 120, .opacity = 0.9, .background = .{ .solid = 0xFFFF0000 } };
    const node2 = try testBorder(gpa, &empty_view, s2);
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node2, &third);
    try std.testing.expectEqual(@as(usize, 2), countTag(third.items, .set_prop));
}

const empty_view: View = .{ .empty = {} };

test "four-sided and enum style props diff by value" {
    const gpa = std.testing.allocator;
    const s1: Style = .{
        .margin = .{ 8, 4, 8, 4 },
        .padding = view_mod.all4(16),
        .visibility = .visible,
    };
    const node1 = try testBorder(gpa, &empty_view, s1);
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node1, &first);
    try std.testing.expectEqual(@as(usize, 3), countTag(first.items, .set_prop));

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node1, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    const s2: Style = .{
        .margin = .{ 16, 4, 8, 4 },
        .padding = view_mod.all4(16),
        .visibility = .visible,
    };
    const node2 = try testBorder(gpa, &empty_view, s2);
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node2, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) {
            try std.testing.expectEqual(ir.PropertyId.margin, m.set_prop.prop);
            try std.testing.expectEqual(@as(f32, 16), m.set_prop.value.four[0]);
        }
    }
}

test "new style props diff by value and stay memoized" {
    const gpa = std.testing.allocator;
    const s: Style = .{
        .min_width = 120,
        .max_height = 80,
        .is_enabled = false,
        .tab_index = 2,
        .text_wrapping = .wrap,
    };
    const node: View = .{ .text = .{ .value = "x", .style = s } };
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 6), countTag(first.items, .set_prop));

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));
}

test "third-batch style props diff by value and stay memoized" {
    const gpa = std.testing.allocator;
    const s: Style = .{
        .text_decorations = .underline,
        .text_line_bounds = .tight,
        .selection_highlight_color = .{ .solid = 0xFFFF0000 },
        .composite_mode = .source_over,
        .rotation = 0,
        .rasterization_scale = 1.5,
        .element_sound_mode = .off,
        .requires_pointer = .never,
    };
    const node: View = .{ .text = .{ .value = "x", .style = s } };
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 9), countTag(first.items, .set_prop));

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));
}

test "ScrollViewer scroll/zoom mode style props diff by value and stay memoized" {
    const gpa = std.testing.allocator;
    var child: View = .{ .text = .{ .value = "x" } };
    const node: View = .{
        .scroll_viewer = .{
            .child = &child,
            .style = .{
                .scroll_horizontal_mode = .enabled,
                .scroll_vertical_mode = .disabled,
                .zoom_mode = .enabled,
            },
        },
    };
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    var modes: usize = 0;
    for (first.items) |m| {
        if (m != .set_prop) continue;
        switch (m.set_prop.prop) {
            .scroll_horizontal_mode => {
                try std.testing.expect(m.set_prop.value == .flag);
                try std.testing.expectEqual(@as(i32, 1), m.set_prop.value.flag);
                modes += 1;
            },
            .scroll_vertical_mode => {
                try std.testing.expectEqual(@as(i32, 0), m.set_prop.value.flag);
                modes += 1;
            },
            .zoom_mode => {
                try std.testing.expectEqual(@as(i32, 1), m.set_prop.value.flag);
                modes += 1;
            },
            else => {},
        }
    }
    try std.testing.expectEqual(@as(usize, 3), modes);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    const node2: View = .{
        .scroll_viewer = .{
            .child = &child,
            .style = .{
                .scroll_horizontal_mode = .auto,
                .scroll_vertical_mode = .disabled,
                .zoom_mode = .disabled,
            },
        },
    };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node2, &third);
    try std.testing.expectEqual(@as(usize, 2), countTag(third.items, .set_prop));
}

test "object-valued style props (font family, transform) diff and memoize" {
    const gpa = std.testing.allocator;
    const s: Style = .{
        .font_family = "Segoe UI",
        .render_transform = .{ .rotation = 15, .scale_x = 1.5 },
    };
    const node: View = .{ .text = .{ .value = "x", .style = s } };
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 3), countTag(first.items, .set_prop));

    var scratch = [_]u8{ 'S', 'e', 'g', 'o', 'e', ' ', 'U', 'I' };
    const s2: Style = .{
        .font_family = scratch[0..],
        .render_transform = .{ .rotation = 15, .scale_x = 1.5 },
    };
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(.{ .text = .{ .value = "x", .style = s2 } }, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));
    scratch[0] = 'X';
}

test "clip (RectangleGeometry) diff and memoize by value" {
    const gpa = std.testing.allocator;
    const node: View = .{ .text = .{
        .value = "x",
        .style = .{ .clip = .{ .x = 0, .y = 0, .width = 100, .height = 400 } },
    } };
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_prop));
    var saw_clip = false;
    for (first.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .clip) {
            saw_clip = true;
            try std.testing.expectEqual([4]f64{ 0, 0, 100, 400 }, m.set_prop.value.clip_rect);
        }
    }
    try std.testing.expect(saw_clip);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));
}

test "theme brush props diff by key content and emit Value.theme" {
    const gpa = std.testing.allocator;
    const node: View = .{ .text = .{
        .value = "x",
        .style = .{ .foreground = .{ .theme = view_mod.Theme.accent } },
    } };
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_prop));
    for (first.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .foreground) {
            try std.testing.expectEqualStrings(
                view_mod.Theme.accent.key,
                m.set_prop.value.theme,
            );
        }
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(.{ .text = .{
        .value = "x",
        .style = .{ .foreground = .{ .theme = view_mod.Theme.ref("AccentFillColorDefaultBrush") } },
    } }, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .text = .{
        .value = "x",
        .style = .{ .foreground = .{ .solid = 0xFF000000 } },
    } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
}

test "generated control emits create + one set_prop per prop slot, then memoizes" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const props = [_]ir.GeneratedProp{
        .{ .slot = 0, .value = .{ .flag = 1 } },
        .{ .slot = 1, .value = .{ .flag = 0 } },
        .{ .slot = 2, .value = .{ .flag = 0 } },
    };
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.progress_bar, .props = &props } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 3), countTag(first.items, .set_prop));
    for (first.items) |m| {
        if (m == .create) {
            try std.testing.expect(m.create.kind == .generated);
            try std.testing.expectEqual(@import("generated_controls.zig").Desc.progress_bar, m.create.descriptor.?);
        }
        if (m == .set_prop) try std.testing.expect(ir.isGeneratedProperty(m.set_prop.prop));
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);

    const props2 = [_]ir.GeneratedProp{
        .{ .slot = 0, .value = .{ .flag = 0 } },
        .{ .slot = 1, .value = .{ .flag = 0 } },
        .{ .slot = 2, .value = .{ .flag = 0 } },
    };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.progress_bar, .props = &props2 } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) try std.testing.expectEqual(@as(usize, 0), m.set_prop.gen_slot.?);
    }
}

test "W1 nav_tabs: one typed-item edit emits exactly one set_prop, then memoizes" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const specs = [_]ir.NavItemSpec{
        .{ .header = "Inbox", .key = "inbox", .automation_name = "Inbox tab" },
        .{ .header = "Sent", .key = "sent", .is_closable = true },
    };
    const props = [_]ir.GeneratedProp{.{ .slot = 7, .value = .{ .nav_tabs = &specs } }};
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.progress_bar, .props = &props } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_prop));

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);

    const changed = [_]ir.NavItemSpec{
        specs[0],
        .{ .header = "Sent", .key = "sent", .is_closable = false },
    };
    const props2 = [_]ir.GeneratedProp{.{ .slot = 7, .value = .{ .nav_tabs = &changed } }};
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.progress_bar, .props = &props2 } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) try std.testing.expectEqual(@as(usize, 7), m.set_prop.gen_slot.?);
    }
}

test "#279 nav_item_specs: one typed NavigationView item edit emits exactly one set_prop, then memoizes" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const specs = [_]ir.NavItemSpec{
        .{ .header = "Inbox", .key = "inbox", .automation_name = "Inbox" },
        .{ .header = "Sent", .key = "sent" },
    };
    const props = [_]ir.GeneratedProp{.{ .slot = 12, .value = .{ .nav_item_specs = &specs } }};
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.progress_bar, .props = &props } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_prop));

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);

    const changed = [_]ir.NavItemSpec{
        specs[0],
        .{ .header = "Drafts", .key = "sent" },
    };
    const props2 = [_]ir.GeneratedProp{.{ .slot = 12, .value = .{ .nav_item_specs = &changed } }};
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.progress_bar, .props = &props2 } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) try std.testing.expectEqual(@as(usize, 12), m.set_prop.gen_slot.?);
    }
}

test "fix-navitem-hash-tag: empty-tag nav items keep stable identity across frames" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const specs = [_]ir.NavItemSpec{
        .{ .header = "A", .key = "a" },
        .{ .header = "B", .key = "b", .tag = "" },
    };
    const props = [_]ir.GeneratedProp{.{ .slot = 12, .value = .{ .nav_item_specs = &specs } }};
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.progress_bar, .props = &props } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_prop));

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);

    const changed = [_]ir.NavItemSpec{
        specs[0],
        .{ .header = "B", .key = "b", .tag = "nv-b" },
    };
    const props2 = [_]ir.GeneratedProp{.{ .slot = 12, .value = .{ .nav_item_specs = &changed } }};
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.progress_bar, .props = &props2 } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) try std.testing.expectEqual(@as(usize, 12), m.set_prop.gen_slot.?);
    }
}

test "W5 per-control resources slot emits one set_prop and memoizes (TabView slot 10)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const xaml_a = "<ResourceDictionary><SolidColorBrush x:Key=\"TabViewBackground\" Color=\"#FF000000\"/></ResourceDictionary>";
    const props = [_]ir.GeneratedProp{.{ .slot = 10, .value = .{ .text = xaml_a } }};
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.progress_bar, .props = &props } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_prop));
    for (first.items) |m| {
        if (m == .set_prop) try std.testing.expectEqual(@as(usize, 10), m.set_prop.gen_slot.?);
    }
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);

    const xaml_b = "<ResourceDictionary><SolidColorBrush x:Key=\"TabViewBackground\" Color=\"#FFFFFFFF\"/></ResourceDictionary>";
    const props2 = [_]ir.GeneratedProp{.{ .slot = 10, .value = .{ .text = xaml_b } }};
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.progress_bar, .props = &props2 } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
}

test "ScrollController link Value re-emits on name/direction change, memoizes otherwise (2026-11-29)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const props = [_]ir.GeneratedProp{.{
        .slot = 1,
        .value = .{ .annotated_scroll_controller_link = .{
            .bar_name = "bar",
            .scroll_view_name = "scroller",
        } },
    }};
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.annotated_scroll_bar, .props = &props } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_prop));
    for (first.items) |m| {
        if (m == .set_prop) {
            try std.testing.expectEqual(@as(usize, 1), m.set_prop.gen_slot.?);
            try std.testing.expect(m.set_prop.value == .annotated_scroll_controller_link);
        }
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);

    const changed = [_]ir.GeneratedProp{.{
        .slot = 1,
        .value = .{ .annotated_scroll_controller_link = .{
            .bar_name = "bar",
            .scroll_view_name = "other_scroller",
        } },
    }};
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.annotated_scroll_bar, .props = &changed } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
}

test "AnnotatedScrollBar labels re-emit on content change, memoized otherwise (2026-11-29)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const props = [_]ir.GeneratedProp{.{
        .slot = 2,
        .value = .{ .annotated_labels = &.{
            .{ .name = "Jan", .offset = 0 },
            .{ .name = "Jun", .offset = 150 },
        } },
    }};
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.annotated_scroll_bar, .props = &props } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_prop));
    for (first.items) |m| {
        if (m == .set_prop) {
            try std.testing.expectEqual(@as(usize, 2), m.set_prop.gen_slot.?);
            try std.testing.expect(m.set_prop.value == .annotated_labels);
        }
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);

    const changed = [_]ir.GeneratedProp{.{
        .slot = 2,
        .value = .{ .annotated_labels = &.{
            .{ .name = "Jan", .offset = 0 },
            .{ .name = "Jun", .offset = 151 },
        } },
    }};
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.annotated_scroll_bar, .props = &changed } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
}

test "full-config helper: styled + GeneratedProp equals inline-built view (plan §4)" {
    const gpa = std.testing.allocator;
    const props = [_]ir.GeneratedProp{
        .{ .slot = 0, .value = .{ .flag = 1 } },
        .{ .slot = 1, .value = .{ .text = "abc" } },
    };
    const style: view_mod.Style = .{
        .width = 120,
        .font_size = 14,
        .background = .{ .solid = 0xFF112233 },
        .visibility = .collapsed,
    };

    const old_base: View = .{ .generated = .{
        .descriptor = @import("generated_controls.zig").Desc.progress_bar,
        .props = &props,
        .style = .{},
    } };
    const old_view: View = old_base.styled(style);
    const new_view: View = .{ .generated = .{
        .descriptor = @import("generated_controls.zig").Desc.progress_bar,
        .props = &props,
        .style = style,
    } };

    var old_frame = Frame.init(gpa);
    defer old_frame.deinit();
    var new_frame = Frame.init(gpa);
    defer new_frame.deinit();

    var old_m = MutationList.init(gpa);
    defer old_m.deinit();
    var new_m = MutationList.init(gpa);
    defer new_m.deinit();
    try old_frame.reconcile(old_view, &old_m);
    try new_frame.reconcile(new_view, &new_m);

    try std.testing.expectEqual(old_m.items.len, new_m.items.len);
    for (old_m.items, new_m.items) |a, b| {
        try std.testing.expectEqual(@as(std.meta.Tag(ir.Mutation), a), @as(std.meta.Tag(ir.Mutation), b));
        if (a == .set_prop and b == .set_prop) {
            try std.testing.expectEqual(a.set_prop.prop, b.set_prop.prop);
            try std.testing.expectEqual(a.set_prop.gen_slot, b.set_prop.gen_slot);
            try std.testing.expectEqual(ir.hashGeneratedValue(a.set_prop.value), ir.hashGeneratedValue(b.set_prop.value));
        }
    }
    try std.testing.expect(old_m.items.len >= props.len);

    var old_m2 = MutationList.init(gpa);
    defer old_m2.deinit();
    var new_m2 = MutationList.init(gpa);
    defer new_m2.deinit();
    try old_frame.reconcile(old_view, &old_m2);
    try new_frame.reconcile(new_view, &new_m2);
    try std.testing.expectEqual(@as(usize, 0), old_m2.items.len);
    try std.testing.expectEqual(@as(usize, 0), new_m2.items.len);
}

test "PipsPager pip-style slots memoize per spec and re-emit only on change" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const spec_a: ir.PipStyleWire = .{ .width = 10, .height = 10 };
    const props_a = [_]ir.GeneratedProp{
        .{ .slot = 7, .value = .{ .pip_style = spec_a } },
        .{ .slot = 8, .value = .{ .pip_style = .{ .width = 6, .foreground = 0xFF00FF00 } } },
    };
    const node_a: View = .{ .generated = .{ .descriptor = generated_controls.Desc.pips_pager, .props = &props_a } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node_a, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_prop));

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node_a, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);

    const props_b = [_]ir.GeneratedProp{
        .{ .slot = 7, .value = .{ .pip_style = .{ .width = 10, .height = 14 } } },
        .{ .slot = 8, .value = .{ .pip_style = .{ .width = 6, .foreground = 0xFF00FF00 } } },
    };
    const node_b: View = .{ .generated = .{ .descriptor = generated_controls.Desc.pips_pager, .props = &props_b } };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node_b, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    var changed_slot: ?usize = null;
    for (third.items) |m| {
        if (m == .set_prop) {
            changed_slot = m.set_prop.gen_slot;
            try std.testing.expect(m.set_prop.value == .pip_style);
        }
    }
    try std.testing.expectEqual(@as(?usize, 7), changed_slot);
}

test "standalone InfoBadge opacity rides the generated-node Style path" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();
    var m = MutationList.init(gpa);
    defer m.deinit();

    const base: View = .{ .generated = .{
        .descriptor = generated_controls.Desc.info_badge,
        .props = &.{.{ .slot = 0, .value = .{ .flag = 3 } }},
    } };
    const faded = base.styled(.{ .opacity = 0.4 });
    try frame.reconcile(faded, &m);

    var found = false;
    for (m.items) |mut| {
        if (mut == .set_prop and mut.set_prop.prop == .opacity) {
            try std.testing.expectEqual(@as(f64, 0.4), mut.set_prop.value.number);
            found = true;
        }
    }
    try std.testing.expect(found);

    var m2 = MutationList.init(gpa);
    defer m2.deinit();
    try frame.reconcile(faded, &m2);
    try std.testing.expectEqual(@as(usize, 0), m2.items.len);
}

test "generated duplicate slots memoize per prop position, not per slot" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const props = [_]ir.GeneratedProp{
        .{ .slot = 0, .value = .{ .flag = 1 } },
        .{ .slot = 0, .value = .{ .items = &.{ "A", "B" } } },
    };
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.progress_bar, .props = &props } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_prop));

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);

    const changed = [_]ir.GeneratedProp{
        .{ .slot = 0, .value = .{ .flag = 3 } },
        .{ .slot = 0, .value = .{ .items = &.{ "A", "B" } } },
    };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.progress_bar, .props = &changed } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) try std.testing.expect(m.set_prop.value == .flag);
    }
}

test "generated single_content sets one child relation and memoizes it" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const child: View = .{ .text = .{ .value = "inside" } };
    const cptr = &child;
    const kids = [_]GeneratedChild{.{ .slot = 0, .view = cptr }};
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.border, .children = &kids } };
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_relation));
    for (first.items) |m| {
        if (m == .set_relation) {
            try std.testing.expect(ir.isGeneratedRelation(m.set_relation.rel));
            try std.testing.expectEqual(@as(usize, 0), m.set_relation.gen_slot.?);
        }
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);
}

test "generated named_slots sets each slot relation independently" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const pane: View = .{ .text = .{ .value = "pane" } };
    const content: View = .{ .text = .{ .value = "content" } };
    const kids = [_]GeneratedChild{
        .{ .slot = 0, .view = &pane },
        .{ .slot = 1, .view = &content },
    };
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.split_view, .children = &kids } };
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 3), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_relation));

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);
}

test "W7: AppBarButton slot-1 flyout child emits a second generated relation" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const label: View = .{ .text = .{ .value = "Edit" } };
    const flyout: View = .{ .text = .{ .value = "flyout" } };
    const kids = [_]GeneratedChild{
        .{ .slot = 0, .view = &label },
        .{ .slot = 1, .view = &flyout },
    };
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.app_bar_button, .children = &kids } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_relation));
    var saw_content = false;
    var saw_flyout = false;
    for (first.items) |m| {
        if (m != .set_relation) continue;
        try std.testing.expectEqual(ir.RelationId.generated, m.set_relation.rel);
        const slot = m.set_relation.gen_slot orelse continue;
        if (slot == 0) saw_content = true;
        if (slot == 1) saw_flyout = true;
    }
    try std.testing.expect(saw_content);
    try std.testing.expect(saw_flyout);
}

test "AppBarButton icon slot-6: icon-only edit emits one set_prop, then memoizes" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const props = [_]ir.GeneratedProp{.{
        .slot = 6,
        .value = .{ .icon_element = .{ .kind = .none } },
    }};
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.app_bar_button, .props = &props } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_prop));
    for (first.items) |m| {
        if (m != .set_prop) continue;
        try std.testing.expectEqual(@as(usize, 6), m.set_prop.gen_slot.?);
        try std.testing.expect(m.set_prop.value == .icon_element);
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);

    const props2 = [_]ir.GeneratedProp{.{
        .slot = 6,
        .value = .{ .icon_element = .{ .kind = .symbol, .value = "Home" } },
    }};
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.app_bar_button, .props = &props2 } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) try std.testing.expectEqual(@as(usize, 6), m.set_prop.gen_slot.?);
    }
}

test "generated control emits add_event/remove_event through the generic path" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const evs1 = [_]View.GeneratedEvent{.{ .event = .selection_changed, .action = makeAction() }};
    const node1: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.combo_box, .events = &evs1 } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node1, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .add_event));
    for (first.items) |m| {
        if (m == .add_event) try std.testing.expectEqual(EventId.selection_changed, m.add_event.event);
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node1, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));

    const evs2 = [_]View.GeneratedEvent{.{ .event = .selection_changed, .action = null }};
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.combo_box, .events = &evs2 } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .remove_event));
    for (third.items) |m| {
        if (m == .remove_event) try std.testing.expectEqual(EventId.selection_changed, m.remove_event.event);
    }
}

test "#207: GridView SelectionChanged event flows through add/remove diff" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const evs1 = [_]View.GeneratedEvent{.{ .event = .grid_view_selection_changed, .action = makeAction() }};
    const node1: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.grid_view, .events = &evs1 } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node1, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .add_event));
    for (first.items) |m| {
        if (m == .add_event) try std.testing.expectEqual(EventId.grid_view_selection_changed, m.add_event.event);
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node1, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));

    const evs2 = [_]View.GeneratedEvent{.{ .event = .grid_view_selection_changed, .action = null }};
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.grid_view, .events = &evs2 } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .remove_event));
    for (third.items) |m| {
        if (m == .remove_event) try std.testing.expectEqual(EventId.grid_view_selection_changed, m.remove_event.event);
    }
}

test "AnnotatedScrollBar.DetailLabelRequested flows through add/remove diff (2026-11-29)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const evs1 = [_]View.GeneratedEvent{.{ .event = .annotated_scroll_bar_detail_label_requested, .action = makeAction() }};
    const node1: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.annotated_scroll_bar, .events = &evs1 } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node1, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .add_event));
    for (first.items) |m| {
        if (m == .add_event) try std.testing.expectEqual(EventId.annotated_scroll_bar_detail_label_requested, m.add_event.event);
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node1, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));

    const evs2 = [_]View.GeneratedEvent{.{ .event = .annotated_scroll_bar_detail_label_requested, .action = null }};
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.annotated_scroll_bar, .events = &evs2 } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .remove_event));
    for (third.items) |m| {
        if (m == .remove_event) try std.testing.expectEqual(EventId.annotated_scroll_bar_detail_label_requested, m.remove_event.event);
    }
}

test "PipsPager.SelectedIndexChanged flows through add/remove diff (2026-11-29)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const evs1 = [_]View.GeneratedEvent{.{ .event = .pips_pager_selected_index_changed, .action = makeAction() }};
    const node1: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.pips_pager, .events = &evs1 } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node1, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .add_event));
    for (first.items) |m| {
        if (m == .add_event) try std.testing.expectEqual(EventId.pips_pager_selected_index_changed, m.add_event.event);
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node1, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));

    const evs2 = [_]View.GeneratedEvent{.{ .event = .pips_pager_selected_index_changed, .action = null }};
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.pips_pager, .events = &evs2 } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .remove_event));
    for (third.items) |m| {
        if (m == .remove_event) try std.testing.expectEqual(EventId.pips_pager_selected_index_changed, m.remove_event.event);
    }
}

test "ScrollView.ScrollAnimationStarting flows through add/remove diff (2026-11-29)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const evs1 = [_]View.GeneratedEvent{.{ .event = .scroll_animation_starting, .action = makeAction() }};
    const node1: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.scroll_view, .events = &evs1 } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node1, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .add_event));
    for (first.items) |m| {
        if (m == .add_event) try std.testing.expectEqual(EventId.scroll_animation_starting, m.add_event.event);
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node1, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));

    const evs2 = [_]View.GeneratedEvent{.{ .event = .scroll_animation_starting, .action = null }};
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.scroll_view, .events = &evs2 } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .remove_event));
    for (third.items) |m| {
        if (m == .remove_event) try std.testing.expectEqual(EventId.scroll_animation_starting, m.remove_event.event);
    }
}

test "ScrollViewer.ViewChanged event flows through the generic path (events_mask memo)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const child: View = .{ .text = .{ .value = "content" } };
    const node1: View = .{ .scroll_viewer = .{
        .child = &child,
        .on_view_changed = makeAction(),
    } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node1, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .add_event));
    for (first.items) |m| {
        if (m == .add_event) try std.testing.expectEqual(EventId.scroll_viewer_view_changed, m.add_event.event);
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node1, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));

    const node2: View = .{ .scroll_viewer = .{ .child = &child, .on_view_changed = null } };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node2, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .remove_event));
    for (third.items) |m| {
        if (m == .remove_event) try std.testing.expectEqual(EventId.scroll_viewer_view_changed, m.remove_event.event);
    }
}

test "ScrollViewer.ViewChanged intermediate binding uses a distinct events_mask bit" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const child: View = .{ .text = .{ .value = "content" } };
    const node1: View = .{ .scroll_viewer = .{
        .child = &child,
        .on_view_changed = makeAction(),
        .on_view_changed_intermediate = makeAction(),
    } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node1, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .add_event));
    var saw_zoom = false;
    var saw_intermediate = false;
    for (first.items) |m| {
        if (m != .add_event) continue;
        if (m.add_event.event == .scroll_viewer_view_changed) saw_zoom = true;
        if (m.add_event.event == .scroll_viewer_view_changed_intermediate) saw_intermediate = true;
    }
    try std.testing.expect(saw_zoom);
    try std.testing.expect(saw_intermediate);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node1, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));

    const node2: View = .{ .scroll_viewer = .{
        .child = &child,
        .on_view_changed = makeAction(),
    } };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node2, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .remove_event));
    for (third.items) |m| {
        if (m == .remove_event) try std.testing.expectEqual(EventId.scroll_viewer_view_changed_intermediate, m.remove_event.event);
    }
}

test "ItemsRepeater.SizeChanged event flows through the generic generated path" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const evs = [_]View.GeneratedEvent{.{ .event = .items_repeater_size_changed, .action = makeAction() }};
    const node1: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.items_repeater, .events = &evs } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node1, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .add_event));
    for (first.items) |m| {
        if (m == .add_event) try std.testing.expectEqual(EventId.items_repeater_size_changed, m.add_event.event);
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node1, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));
}

test "ScrollViewer.ManipulationCompleted event flows through the generic path (kanzo #252, events_mask memo)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const child: View = .{ .text = .{ .value = "content" } };
    const node1: View = .{ .scroll_viewer = .{
        .child = &child,
        .on_manipulation_completed = makeAction(),
    } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node1, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .add_event));
    for (first.items) |m| {
        if (m == .add_event) try std.testing.expectEqual(EventId.manipulation_completed, m.add_event.event);
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node1, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));

    const node2: View = .{ .scroll_viewer = .{ .child = &child, .on_manipulation_completed = null } };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node2, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .remove_event));
    for (third.items) |m| {
        if (m == .remove_event) try std.testing.expectEqual(EventId.manipulation_completed, m.remove_event.event);
    }
}

test "W7: ContextRequested binds only to the target node (non-target negative case)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const evs = [_]View.GeneratedEvent{.{ .event = .context_requested, .action = makeAction() }};
    const target: View = .{ .generated = .{ .key = "target", .descriptor = @import("generated_controls.zig").Desc.title_bar, .events = &evs } };
    const other: View = .{ .generated = .{ .key = "other", .descriptor = @import("generated_controls.zig").Desc.title_bar } };
    var arena = std.heap.ArenaAllocator.init(gpa);
    defer arena.deinit();
    const kids = try arena.allocator().alloc(View, 2);
    kids[0] = target;
    kids[1] = other;
    const tree: View = .{ .grid = .{ .children = kids } };

    var m = MutationList.init(gpa);
    defer m.deinit();
    try frame.reconcile(tree, &m);
    try std.testing.expectEqual(@as(usize, 1), countTag(m.items, .add_event));
    for (m.items) |mut| {
        if (mut == .add_event) {
            try std.testing.expectEqual(EventId.context_requested, mut.add_event.event);
        }
    }
}

test "ToggleButton Click event flows through the generic path (kanzo #205)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const evs1 = [_]View.GeneratedEvent{.{ .event = .click, .action = makeAction() }};
    const node1: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.toggle_button, .events = &evs1 } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node1, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .add_event));
    for (first.items) |m| {
        if (m == .add_event) try std.testing.expectEqual(EventId.click, m.add_event.event);
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node1, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));

    const evs2 = [_]View.GeneratedEvent{.{ .event = .click, .action = null }};
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.toggle_button, .events = &evs2 } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .remove_event));
    for (third.items) |m| {
        if (m == .remove_event) try std.testing.expectEqual(EventId.click, m.remove_event.event);
    }
}

test "InfoBar Closing/Closed events flow through the generic path (28 IBAR-4)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const evs = [_]View.GeneratedEvent{
        .{ .event = .info_bar_closing, .action = makeAction() },
        .{ .event = .info_bar_closed, .action = makeAction() },
    };
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.info_bar, .events = &evs } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .add_event));
    for (first.items) |m| {
        if (m == .add_event) {
            const ok = m.add_event.event == .info_bar_closing or m.add_event.event == .info_bar_closed;
            try std.testing.expect(ok);
        }
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));
}

test "Popup.Closed flows through the generic event path (#212)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const evs = [_]View.GeneratedEvent{
        .{ .event = .popup_closed, .action = makeAction() },
    };
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.popup, .events = &evs } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .add_event));
    for (first.items) |m| {
        if (m == .add_event) {
            try std.testing.expectEqual(EventId.popup_closed, m.add_event.event);
        }
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));
}

test "full_description attached prop diff and memoize (28 TT-4)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const base: View = .{ .text = .{ .value = "x" } };
    const styled1 = base.styled(.{ .full_description = "desc A" });

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(styled1, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_prop));
    for (first.items) |m| {
        if (m != .set_prop) continue;
        if (m.set_prop.prop == .full_description) {
            try std.testing.expectEqualStrings("desc A", m.set_prop.value.str);
        }
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(styled1, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);

    const styled2 = base.styled(.{ .full_description = "desc B" });
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(styled2, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
}

test "got_focus/lost_focus events flow through the generic path" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const evs = [_]View.GeneratedEvent{
        .{ .event = .got_focus, .action = makeAction() },
        .{ .event = .lost_focus, .action = makeAction() },
    };
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.border, .events = &evs } };
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .add_event));
}

test "key_down/key_up events flow through the generic path" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const evs = [_]View.GeneratedEvent{
        .{ .event = .key_down, .action = makeAction() },
        .{ .event = .key_up, .action = makeAction() },
    };
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.border, .events = &evs } };
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .add_event));
}

test "generated panel diffs keyed children by insert/remove/move" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const a: View = .{ .text = .{ .key = "a", .value = "a" } };
    const b: View = .{ .text = .{ .key = "b", .value = "b" } };
    const kids1 = [_]View{ a, b };
    const kids = [_]GeneratedChild{.{ .slot = 0, .views = &kids1 }};
    const node1: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.stack_panel, .children = &kids } };
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node1, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .insert_child));

    const kids2 = [_]View{ b, a };
    const kids_rev = [_]GeneratedChild{.{ .slot = 0, .views = &kids2 }};
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.stack_panel, .children = &kids_rev } }, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .create));
    try std.testing.expectEqual(@as(usize, 2), countTag(second.items, .insert_child));
}

test "generated items_host writes a generated items prop and memoizes it" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const items = [_][]const u8{ "one", "two" };
    const kids = [_]GeneratedChild{.{ .value = .{ .items = &items } }};
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.combo_box, .children = &kids } };
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_prop));
    for (first.items) |m| {
        if (m == .set_prop) {
            try std.testing.expect(ir.isGeneratedProperty(m.set_prop.prop));
            try std.testing.expectEqual(@as(usize, 0), m.set_prop.gen_slot.?);
        }
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);
}

test "generated StackPanel spacing/orientation props diff and memoize" {
    const gpa = std.testing.allocator;
    const kids = [_]View{.{ .text = .{ .value = "a" } }};
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(try testStack(gpa, &kids, 4, 0, .{}), &first);
    try std.testing.expectEqual(@as(usize, 3), countTag(first.items, .set_prop));

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(try testStack(gpa, &kids, 4, 0, .{}), &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(try testStack(gpa, &kids, 4, 1, .{}), &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) {
            try std.testing.expect(ir.isGeneratedProperty(m.set_prop.prop));
            try std.testing.expectEqual(@as(usize, 1), m.set_prop.gen_slot.?);
        }
    }
}

test "path hash is stable and distinct" {
    const h1 = childHash(ROOT_HASH, "0");
    const h2 = childHash(ROOT_HASH, "0");
    const h3 = childHash(ROOT_HASH, "1");
    try std.testing.expectEqual(h1, h2);
    try std.testing.expect(h1 != h3);
}

test "list removal emits remove_child and destroy, keeps survivors" {
    const gpa = std.testing.allocator;
    const a: View = .{ .text = .{ .key = "a", .value = "A" } };
    const b: View = .{ .text = .{ .key = "b", .value = "B" } };
    const c: View = .{ .text = .{ .key = "c", .value = "C" } };
    const three = [_]View{ a, b, c };
    const s1 = try testStack(gpa, &three, 0, 0, .{});

    var frame = Frame.init(gpa);
    defer frame.deinit();
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(s1, &first);
    try std.testing.expectEqual(@as(usize, 4), countTag(first.items, .create));

    const two = [_]View{ a, c };
    const s2 = try testStack(gpa, &two, 0, 0, .{});
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(s2, &second);

    try std.testing.expectEqual(@as(usize, 1), countTag(second.items, .remove_child));
    try std.testing.expectEqual(@as(usize, 1), countTag(second.items, .destroy));
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .create));
    try std.testing.expectEqual(@as(usize, 1), countTag(second.items, .insert_child));
}

test "list reorder emits moves but no create/destroy" {
    const gpa = std.testing.allocator;
    const a: View = .{ .text = .{ .key = "a", .value = "A" } };
    const b: View = .{ .text = .{ .key = "b", .value = "B" } };
    const c: View = .{ .text = .{ .key = "c", .value = "C" } };
    const abc = [_]View{ a, b, c };
    const s1 = try testStack(gpa, &abc, 0, 0, .{});

    var frame = Frame.init(gpa);
    defer frame.deinit();
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(s1, &first);

    const cba = [_]View{ c, b, a };
    const s2 = try testStack(gpa, &cba, 0, 0, .{});
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(s2, &second);

    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .create));
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .destroy));
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .remove_child));
    try std.testing.expect(countTag(second.items, .insert_child) > 0);
}

test "check box attaches checked and unchecked independently" {
    const gpa = std.testing.allocator;
    const label: View = .{ .text = .{ .value = "x" } };
    const both: View = .{ .check_box = .{
        .content = &label,
        .on_checked = makeAction(),
        .on_unchecked = makeAction(),
    } };

    var frame = Frame.init(gpa);
    defer frame.deinit();
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(both, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .add_event));
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_relation));

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(both, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .remove_event));

    const checked_only: View = .{ .check_box = .{ .content = &label, .on_checked = makeAction() } };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(checked_only, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .remove_event));
    for (third.items) |m| {
        if (m == .remove_event) try std.testing.expectEqual(EventId.unchecked, m.remove_event.event);
    }
}

test "check box indeterminate event attaches independently" {
    const gpa = std.testing.allocator;
    const label: View = .{ .text = .{ .value = "x" } };
    const v: View = .{ .check_box = .{
        .content = &label,
        .on_indeterminate = makeAction(),
    } };

    var frame = Frame.init(gpa);
    defer frame.deinit();
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(v, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .add_event));
    for (first.items) |m| {
        if (m == .add_event) try std.testing.expectEqual(EventId.indeterminate, m.add_event.event);
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(v, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));

    const none: View = .{ .check_box = .{ .content = &label } };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(none, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .remove_event));
    for (third.items) |m| {
        if (m == .remove_event) try std.testing.expectEqual(EventId.indeterminate, m.remove_event.event);
    }
}

test "input-control style props diff and tri-state memoize" {
    const gpa = std.testing.allocator;
    const s1: Style = .{
        .is_checked = .checked,
        .is_three_state = true,
        .value = 3,
        .minimum = 0,
        .maximum = 10,
        .group_name = "g",
        .placeholder_text = "ph",
    };
    const node: View = .{ .slider = .{ .style = s1 } };
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 7), countTag(first.items, .set_prop));

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    const s2: Style = .{
        .is_checked = .indeterminate,
        .is_three_state = true,
        .value = 3,
        .minimum = 0,
        .maximum = 10,
        .group_name = "g",
        .placeholder_text = "ph",
    };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .slider = .{ .style = s2 } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) {
            try std.testing.expectEqual(PropertyId.is_checked, m.set_prop.prop);
            try std.testing.expectEqual(@as(?bool, null), m.set_prop.value.opt_bool);
        }
    }
}

test "richeditbox document bridge slots and text_changed event emit" {
    const gpa = std.testing.allocator;
    const node: View = .{ .generated = .{
        .descriptor = @import("generated_controls.zig").Desc.rich_edit_box,
        .props = &.{
            .{ .slot = 21, .value = .{ .text = "Lorem ipsum" } },
            .{ .slot = 23, .value = .{ .color = 0xFFFF0000 } },
            .{ .slot = 24, .value = .{ .flag = 2 } },
        },
        .events = &.{.{ .event = .rich_edit_text_changed, .action = makeAction() }},
    } };
    var frame = Frame.init(gpa);
    defer frame.deinit();
    var m = MutationList.init(gpa);
    defer m.deinit();
    try frame.reconcile(node, &m);
    try std.testing.expectEqual(@as(usize, 3), countTag(m.items, .set_prop));
    try std.testing.expectEqual(@as(usize, 1), countTag(m.items, .add_event));
    for (m.items) |mut| {
        if (mut == .set_prop) {
            const slot = mut.set_prop.gen_slot orelse return error.TestUnexpectedResult;
            try std.testing.expect(slot == 21 or slot == 23 or slot == 24);
        }
        if (mut == .add_event) try std.testing.expectEqual(EventId.rich_edit_text_changed, mut.add_event.event);
    }
}

test "combobox and toggleswitch config props diff and memoize" {
    const gpa = std.testing.allocator;
    const cb: View = .{ .combo_box = .{
        .items = &.{"a"},
        .header = "Colors",
        .placeholder_text = "pick",
        .is_editable = true,
        .display_member_path = "Name",
        .selected_value_path = "Id",
    } };
    const ts: View = .{ .toggle_switch = .{
        .header = "Toggle work",
        .on_content = "Working",
        .off_content = "Do work",
    } };
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(cb, &first);
    try std.testing.expectEqual(@as(usize, 6), countTag(first.items, .set_prop));
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(cb, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    var t_first = MutationList.init(gpa);
    defer t_first.deinit();
    try frame.reconcile(ts, &t_first);
    try std.testing.expectEqual(@as(usize, 3), countTag(t_first.items, .set_prop));
    var t_second = MutationList.init(gpa);
    defer t_second.deinit();
    try frame.reconcile(ts, &t_second);
    try std.testing.expectEqual(@as(usize, 0), countTag(t_second.items, .set_prop));
}

test "#191 ComboBox TextSubmitted wires add_event/remove_event through the generic path" {
    const gpa = std.testing.allocator;
    const with_event: View = .{ .combo_box = .{
        .items = &.{"12"},
        .is_editable = true,
        .on_text_submitted = makeAction(),
    } };
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(with_event, &first);
    var saw = false;
    for (first.items) |m| {
        if (m == .add_event) {
            try std.testing.expectEqual(EventId.text_submitted, m.add_event.event);
            saw = true;
        }
    }
    try std.testing.expect(saw);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(with_event, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));

    const no_event: View = .{ .combo_box = .{ .items = &.{"12"}, .is_editable = true } };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(no_event, &third);
    var removed = false;
    for (third.items) |m| {
        if (m == .remove_event) {
            try std.testing.expectEqual(EventId.text_submitted, m.remove_event.event);
            removed = true;
        }
    }
    try std.testing.expect(removed);
}

test "slider advanced style props diff and memoize" {
    const gpa = std.testing.allocator;
    const s1: Style = .{
        .tick_frequency = 10,
        .step_frequency = 1,
        .small_change = 0.5,
        .snaps_to = true,
        .slider_orientation = .vertical,
        .tick_placement = .outside,
    };
    const node: View = .{ .slider = .{ .style = s1 } };
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 6), countTag(first.items, .set_prop));
    var saw_small_change = false;
    for (first.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .small_change) {
            saw_small_change = true;
            try std.testing.expectEqual(@as(f64, 0.5), m.set_prop.value.number);
        }
    }
    try std.testing.expect(saw_small_change);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    var s2 = s1;
    s2.slider_orientation = .horizontal;
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .slider = .{ .style = s2 } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) {
            try std.testing.expectEqual(PropertyId.slider_orientation, m.set_prop.prop);
            try std.testing.expectEqual(@as(i32, 1), m.set_prop.value.flag);
        }
    }
}

test "slider header + is_direction_reversed style props diff and memoize (#185)" {
    const gpa = std.testing.allocator;
    const s1: Style = .{
        .header = "ColumnSpacing",
        .is_direction_reversed = true,
    };
    const node: View = .{ .slider = .{ .style = s1 } };
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_prop));
    for (first.items) |m| {
        if (m == .set_prop) switch (m.set_prop.prop) {
            .slider_header => try std.testing.expectEqualStrings("ColumnSpacing", m.set_prop.value.str),
            .is_direction_reversed => try std.testing.expectEqual(@as(i32, 1), m.set_prop.value.flag),
            else => return error.TestUnexpectedProp,
        };
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    var s2 = s1;
    s2.header = "Grid.Column";
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .slider = .{ .style = s2 } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) try std.testing.expectEqual(PropertyId.slider_header, m.set_prop.prop);
    }

    var s3 = s2;
    s3.is_direction_reversed = false;
    var fourth = MutationList.init(gpa);
    defer fourth.deinit();
    try frame.reconcile(.{ .slider = .{ .style = s3 } }, &fourth);
    try std.testing.expectEqual(@as(usize, 1), countTag(fourth.items, .set_prop));
    for (fourth.items) |m| {
        if (m == .set_prop) {
            try std.testing.expectEqual(PropertyId.is_direction_reversed, m.set_prop.prop);
            try std.testing.expectEqual(@as(i32, 0), m.set_prop.value.flag);
        }
    }
}

test "SplitView.PaneBackground brush diff/memo/switch (#189)" {
    const gpa = std.testing.allocator;
    const Theme = view_mod.Theme;
    const s1: Style = .{
        .pane_background = .{ .theme = Theme.ref("SystemControlBackgroundChromeMediumLowBrush") },
    };
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.split_view, .style = s1 } };
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_prop));
    for (first.items) |m| {
        if (m == .set_prop) {
            try std.testing.expectEqual(PropertyId.pane_background, m.set_prop.prop);
            try std.testing.expectEqualStrings("SystemControlBackgroundChromeMediumLowBrush", m.set_prop.value.theme);
        }
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));
    const colors = [_]u32{ 0xFFFF0000, 0xFF0000FF, 0xFF008000 };
    for (colors) |argb| {
        const s: Style = .{ .pane_background = .{ .solid = argb } };
        var m = MutationList.init(gpa);
        defer m.deinit();
        try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.split_view, .style = s } }, &m);
        try std.testing.expectEqual(@as(usize, 1), countTag(m.items, .set_prop));
        for (m.items) |mut| {
            if (mut == .set_prop) {
                try std.testing.expectEqual(PropertyId.pane_background, mut.set_prop.prop);
                try std.testing.expectEqual(argb, mut.set_prop.value.color);
            }
        }
    }
}

test "slider header element form mounts child and clears on drop (#185)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const header_child: View = .{ .text = .{ .value = "RowSpacing" } };
    const node: View = .{ .slider = .{ .header_view = &header_child } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_relation));
    for (first.items) |m| {
        if (m == .set_relation) try std.testing.expectEqual(RelationId.header, m.set_relation.rel);
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_relation));

    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .slider = .{} }, &third);
    var saw_clear = false;
    for (third.items) |m| {
        if (m == .set_relation) {
            try std.testing.expectEqual(RelationId.header, m.set_relation.rel);
            try std.testing.expectEqual(@as(?ObjectId, null), m.set_relation.child);
            saw_clear = true;
        }
    }
    try std.testing.expect(saw_clear);
}

test "combobox header element form mounts child and clears on drop (#185 parity)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const header_child: View = .{ .text = .{ .value = "Pick one" } };
    const node: View = .{ .combo_box = .{ .header_view = &header_child } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_relation));
    for (first.items) |m| {
        if (m == .set_relation) try std.testing.expectEqual(RelationId.header, m.set_relation.rel);
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_relation));

    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .combo_box = .{} }, &third);
    var saw_clear = false;
    for (third.items) |m| {
        if (m == .set_relation) {
            try std.testing.expectEqual(RelationId.header, m.set_relation.rel);
            try std.testing.expectEqual(@as(?ObjectId, null), m.set_relation.child);
            saw_clear = true;
        }
    }
    try std.testing.expect(saw_clear);
}

test "text box text is a node prop and memoizes" {
    const gpa = std.testing.allocator;
    const node: View = .{ .text_box = .{ .text = "hello", .on_text_changed = makeAction() } };
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_prop));
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .add_event));
    for (first.items) |m| {
        if (m == .add_event) try std.testing.expectEqual(EventId.text_changed, m.add_event.event);
        if (m == .set_prop) try std.testing.expectEqual(PropertyId.text, m.set_prop.prop);
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .text_box = .{ .text = "hello!", .on_text_changed = makeAction() } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
}

test "TextBlock IsTextTrimmedChanged wires add_event/remove_event through the generic path" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const with_event: View = .{ .text = .{
        .value = "a very long line",
        .on_is_text_trimmed_changed = makeAction(),
    } };
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(with_event, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .add_event));
    var added = false;
    for (first.items) |m| {
        if (m == .add_event) {
            try std.testing.expectEqual(EventId.is_text_trimmed_changed, m.add_event.event);
            added = true;
        }
    }
    try std.testing.expect(added);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(with_event, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .remove_event));

    const no_event: View = .{ .text = .{ .value = "a very long line" } };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(no_event, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .remove_event));
    var removed = false;
    for (third.items) |m| {
        if (m == .remove_event) {
            try std.testing.expectEqual(EventId.is_text_trimmed_changed, m.remove_event.event);
            removed = true;
        }
    }
    try std.testing.expect(removed);
}

test "ItemsRepeater ElementPrepared/ElementClearing wire add_event/remove_event through the generic path" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const items = [_][]const u8{ "0", "1", "2" };
    const with_events: View = .{ .items_repeater = .{
        .items = &items,
        .on_element_prepared = makeAction(),
        .on_element_clearing = makeAction(),
    } };
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(with_events, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .add_event));
    var prepared = false;
    var clearing = false;
    for (first.items) |m| {
        if (m == .add_event) {
            if (m.add_event.event == .element_prepared) prepared = true;
            if (m.add_event.event == .element_clearing) clearing = true;
        }
    }
    try std.testing.expect(prepared);
    try std.testing.expect(clearing);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(with_events, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .add_event));
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .remove_event));

    const no_events: View = .{ .items_repeater = .{ .items = &items } };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(no_events, &third);
    try std.testing.expectEqual(@as(usize, 2), countTag(third.items, .remove_event));
}

test "text box header boxed string diffs and memoizes (#192)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const node: View = .{ .text_box = .{ .text = "x", .header = "Name" } };
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    var saw_header = false;
    for (first.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .text_box_header) {
            try std.testing.expectEqualStrings("Name", m.set_prop.value.str);
            saw_header = true;
        }
    }
    try std.testing.expect(saw_header);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .text_box = .{ .text = "x", .header = "Email" } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) try std.testing.expectEqual(PropertyId.text_box_header, m.set_prop.prop);
    }
}

test "text box header element form mounts child and clears on drop (#179/#192)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const header_child: View = .{ .text = .{ .value = "Name" } };
    const node: View = .{ .text_box = .{ .text = "", .header_view = &header_child } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_relation));
    for (first.items) |m| {
        if (m == .set_relation) try std.testing.expectEqual(RelationId.header, m.set_relation.rel);
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_relation));

    const empty: View = .{ .empty = {} };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .text_box = .{ .text = "", .header_view = &empty } }, &third);
    var saw_empty_clear = false;
    for (third.items) |m| {
        if (m == .set_relation) {
            try std.testing.expectEqual(RelationId.header, m.set_relation.rel);
            try std.testing.expectEqual(@as(?ObjectId, null), m.set_relation.child);
            saw_empty_clear = true;
        }
    }
    try std.testing.expect(saw_empty_clear);

    var fourth = MutationList.init(gpa);
    defer fourth.deinit();
    try frame.reconcile(node, &fourth);
    try std.testing.expectEqual(@as(usize, 1), countTag(fourth.items, .set_relation));
    var fifth = MutationList.init(gpa);
    defer fifth.deinit();
    try frame.reconcile(.{ .text_box = .{ .text = "" } }, &fifth);
    var saw_drop_clear = false;
    for (fifth.items) |m| {
        if (m == .set_relation) {
            try std.testing.expectEqual(RelationId.header, m.set_relation.rel);
            try std.testing.expectEqual(@as(?ObjectId, null), m.set_relation.child);
            saw_drop_clear = true;
        }
    }
    try std.testing.expect(saw_drop_clear);
}

test "button flyout element form mounts content+flyout and clears on drop (#193)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const label: View = .{ .text = .{ .value = "APIDetails" } };
    const flyout_child: View = .{ .text = .{ .value = "flyout" } };
    const node: View = .{ .button = .{
        .content = &label,
        .flyout = &flyout_child,
    } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 3), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_relation));
    var saw_content = false;
    var saw_flyout = false;
    for (first.items) |m| {
        if (m == .set_relation) {
            if (m.set_relation.rel == .content) saw_content = true;
            if (m.set_relation.rel == .flyout) saw_flyout = true;
        }
    }
    try std.testing.expect(saw_content);
    try std.testing.expect(saw_flyout);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_relation));

    const empty: View = .{ .empty = {} };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .button = .{ .content = &label, .flyout = &empty } }, &third);
    var saw_empty_clear = false;
    for (third.items) |m| {
        if (m == .set_relation) {
            try std.testing.expectEqual(RelationId.flyout, m.set_relation.rel);
            try std.testing.expectEqual(@as(?ObjectId, null), m.set_relation.child);
            saw_empty_clear = true;
        }
    }
    try std.testing.expect(saw_empty_clear);

    var fourth = MutationList.init(gpa);
    defer fourth.deinit();
    try frame.reconcile(node, &fourth);
    try std.testing.expectEqual(@as(usize, 1), countTag(fourth.items, .set_relation));
    var fifth = MutationList.init(gpa);
    defer fifth.deinit();
    try frame.reconcile(.{ .button = .{ .content = &label } }, &fifth);
    var saw_drop_clear = false;
    for (fifth.items) |m| {
        if (m == .set_relation) {
            try std.testing.expectEqual(RelationId.flyout, m.set_relation.rel);
            try std.testing.expectEqual(@as(?ObjectId, null), m.set_relation.child);
            saw_drop_clear = true;
        }
    }
    try std.testing.expect(saw_drop_clear);
}

test "text box multiline props are emitted before text" {
    const gpa = std.testing.allocator;
    const node: View = .{ .text_box = .{
        .text = "line1\nline2",
        .accepts_return = true,
        .text_wrapping = .wrap,
        .max_length = 512,
    } };
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var out = MutationList.init(gpa);
    defer out.deinit();
    try frame.reconcile(node, &out);

    var seen_accepts = false;
    var seen_wrapping = false;
    var seen_max = false;
    var seen_text = false;
    for (out.items) |m| {
        if (m != .set_prop) continue;
        switch (m.set_prop.prop) {
            .text_box_accepts_return => {
                try std.testing.expect(!seen_text);
                seen_accepts = true;
            },
            .text_box_text_wrapping => {
                try std.testing.expect(!seen_text);
                seen_wrapping = true;
            },
            .text_box_max_length => {
                try std.testing.expect(!seen_text);
                seen_max = true;
            },
            .text => {
                try std.testing.expect(seen_accepts and seen_wrapping and seen_max);
                seen_text = true;
            },
            else => {},
        }
    }
    try std.testing.expect(seen_accepts and seen_wrapping and seen_max and seen_text);
}

test "more than ten unkeyed siblings keep distinct identities" {
    const gpa = std.testing.allocator;
    var views: [12]View = undefined;
    for (&views, 0..) |*v, i| v.* = .{ .text = .{ .value = if (i == 11) "a" else "b" } };
    const stack = try testStack(gpa, &views, 0, 0, .{});

    var frame = Frame.init(gpa);
    defer frame.deinit();
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(stack, &first);
    try std.testing.expectEqual(@as(usize, 13), countTag(first.items, .create));

    views[11] = .{ .text = .{ .value = "c" } };
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(stack, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .create));
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .destroy));
    try std.testing.expectEqual(@as(usize, 1), countTag(second.items, .set_prop));
}

test "descriptor 9 FontIcon emits two generated props and memoizes" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const props = [_]ir.GeneratedProp{
        .{ .slot = 0, .value = .{ .text = "\u{E7BA}" } },
        .{ .slot = 1, .value = .{ .number = 14 } },
    };
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.font_icon, .props = &props } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_prop));
    for (first.items) |m| {
        if (m == .create)
            try std.testing.expectEqual(@import("generated_controls.zig").Desc.font_icon, m.create.descriptor.?);
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);
}

test "#270: stroke_thickness-only change emits one set_prop and memoizes" {
    const gpa = std.testing.allocator;
    const poly_slot = generated_controls.Prop.polyline.stroke_thickness;
    const path_slot = generated_controls.Prop.path.stroke_thickness;

    var frame = Frame.init(gpa);
    defer frame.deinit();
    const before = [_]ir.GeneratedProp{
        .{ .slot = poly_slot, .value = .{ .number = 1.5 } },
    };
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.polyline, .props = &before } };
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_prop));
    for (first.items) |m| {
        if (m == .set_prop) {
            try std.testing.expectEqual(poly_slot, m.set_prop.gen_slot.?);
            try std.testing.expectEqual(@as(f64, 1.5), m.set_prop.value.number);
        }
    }

    var same = MutationList.init(gpa);
    defer same.deinit();
    try frame.reconcile(node, &same);
    try std.testing.expectEqual(@as(usize, 0), same.items.len);

    const after = [_]ir.GeneratedProp{
        .{ .slot = poly_slot, .value = .{ .number = 3.25 } },
    };
    var changed = MutationList.init(gpa);
    defer changed.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.polyline, .props = &after } }, &changed);
    try std.testing.expectEqual(@as(usize, 1), countTag(changed.items, .set_prop));
    for (changed.items) |m| {
        if (m == .set_prop) {
            try std.testing.expectEqual(poly_slot, m.set_prop.gen_slot.?);
            try std.testing.expectEqual(@as(f64, 3.25), m.set_prop.value.number);
        }
    }

    var path_frame = Frame.init(gpa);
    defer path_frame.deinit();
    const path_before = [_]ir.GeneratedProp{
        .{ .slot = path_slot, .value = .{ .number = 2 } },
    };
    const path_node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.path, .props = &path_before } };
    var path_first = MutationList.init(gpa);
    defer path_first.deinit();
    try path_frame.reconcile(path_node, &path_first);
    try std.testing.expectEqual(@as(usize, 1), countTag(path_first.items, .set_prop));
    for (path_first.items) |m| {
        if (m == .set_prop) try std.testing.expectEqual(path_slot, m.set_prop.gen_slot.?);
    }
    const path_after = [_]ir.GeneratedProp{
        .{ .slot = path_slot, .value = .{ .number = 4.5 } },
    };
    var path_changed = MutationList.init(gpa);
    defer path_changed.deinit();
    try path_frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.path, .props = &path_after } }, &path_changed);
    try std.testing.expectEqual(@as(usize, 1), countTag(path_changed.items, .set_prop));
    for (path_changed.items) |m| {
        if (m == .set_prop) try std.testing.expectEqual(@as(f64, 4.5), m.set_prop.value.number);
    }
}

test "grouped list_view emits group source + header builder mutations and memoizes" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const aa = arena.allocator();
    var frame = Frame.init(aa);
    defer frame.deinit();

    const items = [_][]const u8{ "a", "b" };
    var ctx: u8 = 0;
    const groups = [_]view_mod.GroupSpec{.{ .key = "A", .items = &items }};
    const node: View = .{ .list_view = .{
        .items = &items,
        .groups = &groups,
        .group_header_builder = .{ .ctx = &ctx, .build = fakeListViewCell },
        .sticky_group_headers = true,
    } };

    var first = MutationList.init(aa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    var source: usize = 0;
    var builder: usize = 0;
    var sticky: usize = 0;
    var source_idx: usize = 0;
    var items_idx: usize = 0;
    for (first.items, 0..) |m, i| {
        if (m != .set_prop) continue;
        switch (m.set_prop.prop) {
            .list_view_group_source => {
                source += 1;
                source_idx = i;
                try std.testing.expectEqual(@as(usize, 1), m.set_prop.value.groups.groups.len);
                try std.testing.expectEqualStrings("A", m.set_prop.value.groups.groups[0].key);
            },
            .list_view_group_header_builder => {
                builder += 1;
                try std.testing.expect(m.set_prop.value == .cell_builder);
            },
            .list_view_sticky_group_headers => {
                sticky += 1;
                try std.testing.expectEqual(@as(i32, 1), m.set_prop.value.flag);
            },
            .items => items_idx = i,
            else => {},
        }
    }
    try std.testing.expectEqual(@as(usize, 1), source);
    try std.testing.expectEqual(@as(usize, 1), builder);
    try std.testing.expectEqual(@as(usize, 1), sticky);
    try std.testing.expect(source_idx > items_idx);

    var second = MutationList.init(aa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));
}

test "list_view selection_mode emits exactly one flag set_prop and memoizes" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const items = [_][]const u8{ "a", "b" };
    const node_single: View = .{ .list_view = .{ .items = &items, .selection_mode = 1 } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node_single, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_prop));
    var sel_seen: usize = 0;
    for (first.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .selection_mode) {
            sel_seen += 1;
            try std.testing.expectEqual(@as(i32, 1), m.set_prop.value.flag);
        }
    }
    try std.testing.expectEqual(@as(usize, 1), sel_seen);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node_single, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    const node_multi: View = .{ .list_view = .{ .items = &items, .selection_mode = 2 } };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node_multi, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    var sel2: usize = 0;
    for (third.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .selection_mode) {
            sel2 += 1;
            try std.testing.expectEqual(@as(i32, 2), m.set_prop.value.flag);
        }
    }
    try std.testing.expectEqual(@as(usize, 1), sel2);
}

test "list_view cell builder change re-emits items (placement flip refresh)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const items = [_][]const u8{ "57637|People", "57643|Globe" };
    var left_ctx: u8 = 0;
    var right_ctx: u8 = 1;

    const node_left: View = .{ .list_view = .{ .items = &items, .selection_mode = 1, .builder = .{ .ctx = &left_ctx, .build = fakeListViewCell } } };
    const node_right: View = .{ .list_view = .{ .items = &items, .selection_mode = 1, .builder = .{ .ctx = &right_ctx, .build = fakeListViewCell } } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node_left, &first);
    var builder_idx: ?usize = null;
    var items_idx: ?usize = null;
    for (first.items, 0..) |m, i| {
        if (m == .set_prop and m.set_prop.prop == .list_view_builder) builder_idx = i;
        if (m == .set_prop and m.set_prop.prop == .items) items_idx = i;
    }
    try std.testing.expect(builder_idx != null);
    try std.testing.expect(items_idx != null);
    try std.testing.expect(builder_idx.? < items_idx.?);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node_left, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);

    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node_right, &third);
    builder_idx = null;
    items_idx = null;
    for (third.items, 0..) |m, i| {
        if (m == .set_prop and m.set_prop.prop == .list_view_builder) builder_idx = i;
        if (m == .set_prop and m.set_prop.prop == .items) items_idx = i;
    }
    try std.testing.expect(builder_idx != null);
    try std.testing.expect(items_idx != null);
    try std.testing.expect(builder_idx.? < items_idx.?);

    var fourth = MutationList.init(gpa);
    defer fourth.deinit();
    try frame.reconcile(node_left, &fourth);
    try std.testing.expectEqual(@as(usize, 2), countTag(fourth.items, .set_prop));
}

test "grid_view generated item_template change re-emits items after template" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const items = [_][]const u8{ "1|People", "2|Globe" };
    var ctx_a: u8 = 0;
    var ctx_b: u8 = 1;
    const cb_a = view_mod.CellBuilder{ .ctx = &ctx_a, .build = fakeListViewCell };
    const cb_b = view_mod.CellBuilder{ .ctx = &ctx_b, .build = fakeListViewCell };
    const ref_a = cb_a.erase();
    const ref_b = cb_b.erase();

    const props_a = [_]ir.GeneratedProp{.{ .slot = 2, .value = .{ .cell_builder = ref_a } }};
    const props_b = [_]ir.GeneratedProp{.{ .slot = 2, .value = .{ .cell_builder = ref_b } }};
    const kids = [_]GeneratedChild{.{ .value = .{ .items = &items } }};
    const node_a: View = .{ .generated = .{ .descriptor = generated_controls.Desc.grid_view, .props = &props_a, .children = &kids } };
    const node_b: View = .{ .generated = .{ .descriptor = generated_controls.Desc.grid_view, .props = &props_b, .children = &kids } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node_a, &first);
    var template_idx: ?usize = null;
    var items_idx: ?usize = null;
    for (first.items, 0..) |m, i| {
        if (m == .set_prop and m.set_prop.prop == .generated) {
            if (m.set_prop.gen_slot.? == 2) template_idx = i;
            if (m.set_prop.gen_slot.? == 1) items_idx = i;
        }
    }
    try std.testing.expect(template_idx != null);
    try std.testing.expect(items_idx != null);
    try std.testing.expect(template_idx.? < items_idx.?);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node_a, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);

    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node_b, &third);
    try std.testing.expectEqual(@as(usize, 2), countTag(third.items, .set_prop));
    template_idx = null;
    items_idx = null;
    for (third.items, 0..) |m, i| {
        if (m == .set_prop and m.set_prop.prop == .generated) {
            if (m.set_prop.gen_slot.? == 2) template_idx = i;
            if (m.set_prop.gen_slot.? == 1) items_idx = i;
        }
    }
    try std.testing.expect(template_idx != null);
    try std.testing.expect(items_idx != null);
    try std.testing.expect(template_idx.? < items_idx.?);

    var fourth = MutationList.init(gpa);
    defer fourth.deinit();
    try frame.reconcile(node_a, &fourth);
    try std.testing.expectEqual(@as(usize, 2), countTag(fourth.items, .set_prop));

    var fifth = MutationList.init(gpa);
    defer fifth.deinit();
    try frame.reconcile(node_a, &fifth);
    try std.testing.expectEqual(@as(usize, 0), fifth.items.len);
}

test "grid_view generated item_template change re-emits prop-based items" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const items = [_][]const u8{ "1|People", "2|Globe" };
    var ctx_a: u8 = 0;
    var ctx_b: u8 = 1;
    const cb_a = view_mod.CellBuilder{ .ctx = &ctx_a, .build = fakeListViewCell };
    const cb_b = view_mod.CellBuilder{ .ctx = &ctx_b, .build = fakeListViewCell };
    const ref_a = cb_a.erase();
    const ref_b = cb_b.erase();

    const props_a = [_]ir.GeneratedProp{
        .{ .slot = 0, .value = .{ .flag = 1 } },
        .{ .slot = 2, .value = .{ .cell_builder = ref_a } },
        .{ .slot = 1, .value = .{ .items = &items } },
    };
    const props_b = [_]ir.GeneratedProp{
        .{ .slot = 0, .value = .{ .flag = 1 } },
        .{ .slot = 2, .value = .{ .cell_builder = ref_b } },
        .{ .slot = 1, .value = .{ .items = &items } },
    };
    const node_a: View = .{ .generated = .{ .descriptor = generated_controls.Desc.grid_view, .props = &props_a } };
    const node_b: View = .{ .generated = .{ .descriptor = generated_controls.Desc.grid_view, .props = &props_b } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node_a, &first);
    var template_idx: ?usize = null;
    var items_idx: ?usize = null;
    for (first.items, 0..) |m, i| {
        if (m == .set_prop and m.set_prop.prop == .generated) {
            if (m.set_prop.gen_slot.? == 2) template_idx = i;
            if (m.set_prop.gen_slot.? == 1) items_idx = i;
        }
    }
    try std.testing.expect(template_idx != null);
    try std.testing.expect(items_idx != null);
    try std.testing.expect(template_idx.? < items_idx.?);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node_a, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);

    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node_b, &third);
    try std.testing.expectEqual(@as(usize, 2), countTag(third.items, .set_prop));
    template_idx = null;
    items_idx = null;
    for (third.items, 0..) |m, i| {
        if (m == .set_prop and m.set_prop.prop == .generated) {
            if (m.set_prop.gen_slot.? == 2) template_idx = i;
            if (m.set_prop.gen_slot.? == 1) items_idx = i;
        }
    }
    try std.testing.expect(template_idx != null);
    try std.testing.expect(items_idx != null);
    try std.testing.expect(template_idx.? < items_idx.?);

    var fourth = MutationList.init(gpa);
    defer fourth.deinit();
    try frame.reconcile(node_a, &fourth);
    try std.testing.expectEqual(@as(usize, 2), countTag(fourth.items, .set_prop));

    var fifth = MutationList.init(gpa);
    defer fifth.deinit();
    try frame.reconcile(node_a, &fifth);
    try std.testing.expectEqual(@as(usize, 0), fifth.items.len);
}

test "items_repeater generated item_template change re-emits keyed items" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const items = [_][]const u8{ "cat|People", "cat|Globe" };
    const keys = [_][]const u8{ "People", "Globe" };
    var ctx_a: u8 = 0;
    var ctx_b: u8 = 1;
    const cb_a = view_mod.CellBuilder{ .ctx = &ctx_a, .build = fakeListViewCell };
    const cb_b = view_mod.CellBuilder{ .ctx = &ctx_b, .build = fakeListViewCell };
    const ref_a = cb_a.erase();
    const ref_b = cb_b.erase();
    const ka: ir.KeyedItems = .{ .items = &items, .keys = &keys };
    const kb: ir.KeyedItems = .{ .items = &items, .keys = &keys };

    const props_a = [_]ir.GeneratedProp{
        .{ .slot = 4, .value = .{ .text = "stack:v:8" } },
        .{ .slot = 3, .value = .{ .cell_builder = ref_a } },
        .{ .slot = 2, .value = .{ .keyed_items = ka } },
    };
    const props_b = [_]ir.GeneratedProp{
        .{ .slot = 4, .value = .{ .text = "stack:v:8" } },
        .{ .slot = 3, .value = .{ .cell_builder = ref_b } },
        .{ .slot = 2, .value = .{ .keyed_items = kb } },
    };
    const node_a: View = .{ .generated = .{ .descriptor = generated_controls.Desc.items_repeater, .props = &props_a } };
    const node_b: View = .{ .generated = .{ .descriptor = generated_controls.Desc.items_repeater, .props = &props_b } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node_a, &first);
    var template_idx: ?usize = null;
    var items_idx: ?usize = null;
    for (first.items, 0..) |m, i| {
        if (m == .set_prop and m.set_prop.prop == .generated) {
            if (m.set_prop.gen_slot.? == 3) template_idx = i;
            if (m.set_prop.gen_slot.? == 2) items_idx = i;
        }
    }
    try std.testing.expect(template_idx != null);
    try std.testing.expect(items_idx != null);
    try std.testing.expect(template_idx.? < items_idx.?);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node_a, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);

    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node_b, &third);
    try std.testing.expectEqual(@as(usize, 2), countTag(third.items, .set_prop));
    template_idx = null;
    items_idx = null;
    for (third.items, 0..) |m, i| {
        if (m == .set_prop and m.set_prop.prop == .generated) {
            if (m.set_prop.gen_slot.? == 3) template_idx = i;
            if (m.set_prop.gen_slot.? == 2) items_idx = i;
        }
    }
    try std.testing.expect(template_idx != null);
    try std.testing.expect(items_idx != null);
    try std.testing.expect(template_idx.? < items_idx.?);

    var fourth = MutationList.init(gpa);
    defer fourth.deinit();
    try frame.reconcile(node_a, &fourth);
    try std.testing.expectEqual(@as(usize, 2), countTag(fourth.items, .set_prop));

    var fifth = MutationList.init(gpa);
    defer fifth.deinit();
    try frame.reconcile(node_a, &fifth);
    try std.testing.expectEqual(@as(usize, 0), fifth.items.len);
}

test "list_view items_panel spec memoizes and only re-emits on spec change" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const items_a = [_][]const u8{ "page1-a", "page1-b" };
    const items_b = [_][]const u8{ "page2-a", "page2-b" };
    const node_v: View = .{ .list_view = .{
        .items = &items_a,
        .items_panel = "virtualizing_stack:v",
    } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node_v, &first);
    var panel_count: usize = 0;
    for (first.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .list_view_items_panel) {
            panel_count += 1;
            try std.testing.expectEqual(.str, std.meta.activeTag(m.set_prop.value));
            try std.testing.expectEqualStrings("virtualizing_stack:v", m.set_prop.value.str);
        }
    }
    try std.testing.expectEqual(@as(usize, 1), panel_count);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node_v, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    const node_page: View = .{ .list_view = .{
        .items = &items_b,
        .items_panel = "virtualizing_stack:v",
    } };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node_page, &third);
    var panel_after_flip: usize = 0;
    for (third.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .list_view_items_panel) panel_after_flip += 1;
    }
    try std.testing.expectEqual(@as(usize, 0), panel_after_flip);

    const node_h: View = .{ .list_view = .{
        .items = &items_b,
        .items_panel = "virtualizing_stack:h",
    } };
    var fourth = MutationList.init(gpa);
    defer fourth.deinit();
    try frame.reconcile(node_h, &fourth);
    var panel_flipped: usize = 0;
    for (fourth.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .list_view_items_panel) {
            panel_flipped += 1;
            try std.testing.expectEqualStrings("virtualizing_stack:h", m.set_prop.value.str);
        }
    }
    try std.testing.expectEqual(@as(usize, 1), panel_flipped);
}

test "#219 list_view item_container_style emits container_margin and memoizes" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const items = [_][]const u8{ "a", "b" };
    const node_a: View = .{ .list_view = .{
        .items = &items,
        .item_container_style = .{ .margin = .{ 4, 2, 4, 2 } },
    } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node_a, &first);
    var ics_count: usize = 0;
    for (first.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .list_view_item_container_style) {
            ics_count += 1;
            try std.testing.expectEqual(.container_margin, std.meta.activeTag(m.set_prop.value));
            try std.testing.expectEqual([4]f32{ 4, 2, 4, 2 }, m.set_prop.value.container_margin);
        }
    }
    try std.testing.expectEqual(@as(usize, 1), ics_count);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node_a, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    const node_b: View = .{ .list_view = .{
        .items = &items,
        .item_container_style = .{ .margin = .{ 5, 1, 5, 1 } },
    } };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node_b, &third);
    var flipped: usize = 0;
    for (third.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .list_view_item_container_style) {
            flipped += 1;
            try std.testing.expectEqual([4]f32{ 5, 1, 5, 1 }, m.set_prop.value.container_margin);
        }
    }
    try std.testing.expectEqual(@as(usize, 1), flipped);

    const node_none: View = .{ .list_view = .{
        .items = &items,
        .item_container_style = .{},
    } };
    var fourth = MutationList.init(gpa);
    defer fourth.deinit();
    try frame.reconcile(node_none, &fourth);
    for (fourth.items) |m| {
        if (m == .set_prop)
            try std.testing.expect(m.set_prop.prop != .list_view_item_container_style);
    }
}

test "descriptor 11 Expander named_slots sets header and content relations" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const header: View = .{ .text = .{ .value = "EXPERIMENTAL" } };
    const content: View = .{ .text = .{ .value = "body" } };
    const props = [_]ir.GeneratedProp{
        .{ .slot = 0, .value = .{ .flag = 1 } },
        .{ .slot = 1, .value = .{ .flag = 0 } },
    };
    const kids = [_]GeneratedChild{
        .{ .slot = 0, .view = &header },
        .{ .slot = 1, .view = &content },
    };
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.expander, .props = &props, .children = &kids } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 3), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 4), countTag(first.items, .set_prop));
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_relation));
    var seen: [2]bool = .{ false, false };
    for (first.items) |m| {
        if (m == .set_relation and ir.isGeneratedRelation(m.set_relation.rel))
            seen[m.set_relation.gen_slot.?] = true;
    }
    try std.testing.expect(seen[0] and seen[1]);
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);
}

test "descriptor 13 NavigationView auto_suggest_box/content_overlay child slots emit relations 5/6" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const suggest: View = .{ .text = .{ .value = "search" } };
    const overlay: View = .{ .text = .{ .value = "overlay" } };
    const kids = [_]GeneratedChild{
        .{ .slot = 5, .view = &suggest },
        .{ .slot = 6, .view = &overlay },
    };
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.navigation_view, .children = &kids } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 3), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_relation));
    var seen: [8]bool = .{ false, false, false, false, false, false, false, false };
    for (first.items) |m| {
        if (m == .set_relation and ir.isGeneratedRelation(m.set_relation.rel)) {
            const idx = m.set_relation.gen_slot.?;
            try std.testing.expect(idx < seen.len);
            seen[idx] = true;
        }
    }
    try std.testing.expect(seen[5]);
    try std.testing.expect(seen[6]);
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);
}

test "descriptor 12 SelectorBar native_items carries the items payload" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const items = [_][]const u8{ "概览", "细节" };
    const kids = [_]GeneratedChild{.{ .slot = 0, .value = .{ .items = &items } }};
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.selector_bar, .children = &kids } };
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_prop));
    try std.testing.expectEqual(@as(usize, 0), countTag(first.items, .set_relation));
    for (first.items) |m| {
        if (m == .set_prop) {
            try std.testing.expect(ir.isGeneratedProperty(m.set_prop.prop));
            try std.testing.expectEqual(@as(usize, 0), m.set_prop.gen_slot.?);
            try std.testing.expectEqual(@as(usize, 2), m.set_prop.value.items.len);
        }
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);
}

test "descriptors 49-51 (navigation batch) emit create + items/props, no silent drop" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const items = [_][]const u8{ "主页", "库", "文档" };
    const item_payload = [_]GeneratedChild{.{ .slot = 0, .value = .{ .items = &items } }};

    const bb: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.breadcrumb_bar, .props = &.{
        .{ .slot = 0, .value = .{ .items = &items } },
    } } };
    var m1 = MutationList.init(gpa);
    defer m1.deinit();
    try frame.reconcile(bb, &m1);
    try std.testing.expectEqual(@as(usize, 1), countTag(m1.items, .create));
    try std.testing.expectEqual(@as(usize, 1), countTag(m1.items, .set_prop));
    var again = MutationList.init(gpa);
    defer again.deinit();
    try frame.reconcile(bb, &again);
    try std.testing.expectEqual(@as(usize, 0), again.items.len);
    const pivot_props = [_]ir.GeneratedProp{
        .{ .slot = 1, .value = .{ .flag = 0 } },
    };
    const pv: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.pivot, .props = &pivot_props, .children = &item_payload } };
    var m2 = MutationList.init(gpa);
    defer m2.deinit();
    try frame.reconcile(pv, &m2);
    try std.testing.expectEqual(@as(usize, 1), countTag(m2.items, .create));
    try std.testing.expectEqual(@as(usize, 2), countTag(m2.items, .set_prop));
    var again2 = MutationList.init(gpa);
    defer again2.deinit();
    try frame.reconcile(pv, &again2);
    try std.testing.expectEqual(@as(usize, 0), again2.items.len);
    const tv_props = [_]ir.GeneratedProp{
        .{ .slot = 0, .value = .{ .flag = 1 } },
        .{ .slot = 2, .value = .{ .flag = 1 } },
    };
    const tv: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.tab_view, .props = &tv_props, .children = &item_payload } };
    var m3 = MutationList.init(gpa);
    defer m3.deinit();
    try frame.reconcile(tv, &m3);
    try std.testing.expectEqual(@as(usize, 1), countTag(m3.items, .create));
    try std.testing.expectEqual(@as(usize, 3), countTag(m3.items, .set_prop));
    var again3 = MutationList.init(gpa);
    defer again3.deinit();
    try frame.reconcile(tv, &again3);
    try std.testing.expectEqual(@as(usize, 0), again3.items.len);
}

test "attached tool_tip and heading_level style props diff and memoize" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const s1: Style = .{ .tool_tip = "实验性控件", .heading_level = 2 };
    const node: View = .{ .text = .{ .value = "title", .style = s1 } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 3), countTag(first.items, .set_prop));
    var saw_tip = false;
    var saw_level = false;
    for (first.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .tool_tip) {
            saw_tip = true;
            try std.testing.expectEqualStrings("实验性控件", m.set_prop.value.str);
        }
        if (m == .set_prop and m.set_prop.prop == .heading_level) {
            saw_level = true;
            try std.testing.expectEqual(@as(i32, 2), m.set_prop.value.flag);
        }
    }
    try std.testing.expect(saw_tip and saw_level);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));
    const s2: Style = .{ .tool_tip = "其它提示", .heading_level = 2 };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .text = .{ .value = "title", .style = s2 } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) try std.testing.expectEqual(PropertyId.tool_tip, m.set_prop.prop);
    }
}

test "object-attached tool_tip diffs and memoizes by construction params" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const spec: view_mod.ToolTipAttach = .{
        .content = "Offset information.",
        .vertical_offset = -80,
        .placement = @backingInt(view_mod.ToolTipPlacement.right),
        .placement_rect = .{ 0, 0, 400, 266 },
        .full_description = "Offset tooltip",
    };
    const node: View = .{ .text = .{ .value = "title", .style = .{ .tool_tip_object = spec } } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_prop));
    var saw = false;
    for (first.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .tool_tip_object) {
            saw = true;
            try std.testing.expect(m.set_prop.value == .tool_tip);
            try std.testing.expectEqualStrings(spec.content, m.set_prop.value.tool_tip.content);
            try std.testing.expectEqual(@as(f64, -80), m.set_prop.value.tool_tip.vertical_offset.?);
            try std.testing.expectEqual(@as(i32, 4), m.set_prop.value.tool_tip.placement.?);
        }
    }
    try std.testing.expect(saw);

    const spec2: view_mod.ToolTipAttach = .{
        .content = "Offset information.",
        .vertical_offset = -80,
        .placement = @backingInt(view_mod.ToolTipPlacement.right),
        .placement_rect = .{ 0, 0, 400, 266 },
        .full_description = "Offset tooltip",
    };
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(.{ .text = .{ .value = "title", .style = .{ .tool_tip_object = spec2 } } }, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    var spec3 = spec;
    spec3.vertical_offset = -120;
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .text = .{ .value = "title", .style = .{ .tool_tip_object = spec3 } } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) try std.testing.expectEqual(PropertyId.tool_tip_object, m.set_prop.prop);
    }

    var fourth = MutationList.init(gpa);
    defer fourth.deinit();
    try frame.reconcile(.{ .text = .{ .value = "title", .style = .{
        .tool_tip = "plain",
        .tool_tip_object = spec,
    } } }, &fourth);
    var str_order: usize = 0;
    var obj_order: usize = 0;
    for (fourth.items, 0..) |m, i| {
        if (m == .set_prop and m.set_prop.prop == .tool_tip) str_order = i + 1;
        if (m == .set_prop and m.set_prop.prop == .tool_tip_object) obj_order = i + 1;
    }
    try std.testing.expect(str_order != 0 and obj_order != 0);
    try std.testing.expect(str_order < obj_order);
}

test "declarative rich_inline diffs and memoizes by content" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const runs = [_]view_mod.RichRunSpec{.{ .text = "bold", .bold = true }};
    const paras = [_]view_mod.RichParagraphSpec{.{ .runs = &runs }};
    const spec: view_mod.RichInlineSpec = .{ .paragraphs = &paras };
    const node: View = .{ .text = .{ .value = "rich", .style = .{ .rich_inline = spec } } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    var saw = false;
    for (first.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .rich_inline) {
            saw = true;
            try std.testing.expect(m.set_prop.value == .rich_inline);
        }
    }
    try std.testing.expect(saw);

    var again = MutationList.init(gpa);
    defer again.deinit();
    try frame.reconcile(node, &again);
    try std.testing.expectEqual(@as(usize, 0), again.items.len);

    const other_runs = [_]view_mod.RichRunSpec{.{ .text = "bold", .bold = false }};
    const other_paras = [_]view_mod.RichParagraphSpec{.{ .runs = &other_runs }};
    const other: view_mod.RichInlineSpec = .{ .paragraphs = &other_paras };
    var changed = MutationList.init(gpa);
    defer changed.deinit();
    try frame.reconcile(.{ .text = .{ .value = "rich", .style = .{ .rich_inline = other } } }, &changed);
    var saw_change = false;
    for (changed.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .rich_inline) saw_change = true;
    }
    try std.testing.expect(saw_change);
}

test "theme shadow attach diffs and memoizes by receiver and translation" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var receiver: ir.RefSlot = .{};
    const spec: view_mod.ShadowAttach = .{
        .receivers = &.{&receiver},
        .translation = 32,
    };
    const node: View = .{ .text = .{ .value = "title", .style = .{ .shadow = spec } } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    var saw = false;
    for (first.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .shadow) {
            saw = true;
            try std.testing.expect(m.set_prop.value == .shadow);
            try std.testing.expectEqual(@as(f64, 32), m.set_prop.value.shadow.translation);
            try std.testing.expectEqual(@as(usize, 1), m.set_prop.value.shadow.receivers.len);
        }
    }
    try std.testing.expect(saw);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    var changed = spec;
    changed.translation = 48;
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .text = .{ .value = "title", .style = .{ .shadow = changed } } }, &third);
    var saw_change = false;
    for (third.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .shadow) {
            saw_change = true;
            try std.testing.expectEqual(@as(f64, 48), m.set_prop.value.shadow.translation);
        }
    }
    try std.testing.expect(saw_change);
}

test "4-sided theme refs emit Value.theme, memoize, and suppress the literal twin" {
    const gpa = std.testing.allocator;
    const ref1 = view_mod.ThemeRef{ .key = "TestBrandThickness" };

    const s1: Style = .{ .border_thickness_ref = ref1 };
    const node1 = try testBorder(gpa, &empty_view, s1);
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node1, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_prop));
    for (first.items) |m| {
        if (m == .set_prop) {
            try std.testing.expectEqual(ir.PropertyId.border_thickness, m.set_prop.prop);
            try std.testing.expectEqualStrings("TestBrandThickness", m.set_prop.value.theme);
        }
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node1, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    const s2: Style = .{ .border_thickness_ref = .{ .key = "OtherThickness" } };
    const node2 = try testBorder(gpa, &empty_view, s2);
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node2, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) try std.testing.expectEqualStrings("OtherThickness", m.set_prop.value.theme);
    }

    const s3: Style = .{
        .border_thickness = .{ 1, 1, 1, 1 },
        .border_thickness_ref = ref1,
    };
    const node3 = try testBorder(gpa, &empty_view, s3);
    var fourth = MutationList.init(gpa);
    defer fourth.deinit();
    try frame.reconcile(node3, &fourth);
    try std.testing.expectEqual(@as(usize, 1), countTag(fourth.items, .set_prop));
    for (fourth.items) |m| {
        if (m == .set_prop) try std.testing.expect(m.set_prop.value == .theme);
    }

    const s4: Style = .{ .margin = .{ 8, 8, 8, 8 } };
    const node4 = try testBorder(gpa, &empty_view, s4);
    var fifth = MutationList.init(gpa);
    defer fifth.deinit();
    try frame.reconcile(node4, &fifth);
    try std.testing.expectEqual(@as(usize, 1), countTag(fifth.items, .set_prop));
    for (fifth.items) |m| {
        if (m == .set_prop) try std.testing.expect(m.set_prop.value == .four);
    }
}

test "image_source_ref emits Value.theme, memoizes, and suppresses the literal source" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const node1: View = .{ .image = .{
        .source = "ms-appx:///ignored.png",
        .style = .{ .image_source_ref = .{ .key = "StoreIcon" } },
    } };
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node1, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_prop));
    for (first.items) |m| {
        if (m == .set_prop) {
            try std.testing.expectEqual(PropertyId.image_source_ref, m.set_prop.prop);
            try std.testing.expect(m.set_prop.value == .theme);
            try std.testing.expectEqualStrings("StoreIcon", m.set_prop.value.theme);
        }
    }

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node1, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    const node2: View = .{ .image = .{
        .source = "ms-appx:///ignored.png",
        .style = .{ .image_source_ref = .{ .key = "OtherIcon" } },
    } };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node2, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) try std.testing.expectEqualStrings("OtherIcon", m.set_prop.value.theme);
    }

    const node3: View = .{ .image = .{ .source = "ms-appx:///Header-WinUI.png" } };
    var fourth = MutationList.init(gpa);
    defer fourth.deinit();
    try frame.reconcile(node3, &fourth);
    try std.testing.expectEqual(@as(usize, 1), countTag(fourth.items, .set_prop));
    for (fourth.items) |m| {
        if (m == .set_prop) {
            try std.testing.expectEqual(PropertyId.image_source, m.set_prop.prop);
            try std.testing.expectEqualStrings("ms-appx:///Header-WinUI.png", m.set_prop.value.str);
        }
    }
}

test "corner_radius_ref carries OverlayCornerRadius as Value.theme (docs/22 §5 item 2)" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const s1: Style = .{ .corner_radius_ref = .{ .key = "OverlayCornerRadius" } };
    const node1 = try testBorder(gpa, &empty_view, s1);
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node1, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_prop));
    for (first.items) |m| {
        if (m == .set_prop) {
            try std.testing.expectEqual(PropertyId.corner_radius, m.set_prop.prop);
            try std.testing.expectEqualStrings("OverlayCornerRadius", m.set_prop.value.theme);
        }
    }

    const s2: Style = .{ .corner_radius_ref = .{ .key = "OtherOverlayRadius" } };
    const node2 = try testBorder(gpa, &empty_view, s2);
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node2, &second);
    try std.testing.expectEqual(@as(usize, 1), countTag(second.items, .set_prop));
    for (second.items) |m| {
        if (m == .set_prop) try std.testing.expectEqualStrings("OtherOverlayRadius", m.set_prop.value.theme);
    }

    const s3: Style = .{
        .corner_radius = .{ 8, 8, 8, 8 },
        .corner_radius_ref = .{ .key = "OverlayCornerRadius" },
    };
    const node3 = try testBorder(gpa, &empty_view, s3);
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node3, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) try std.testing.expect(m.set_prop.value == .theme);
    }
}

test "descriptor 13 NavigationView emits manual nav slots 12/13 via generated PropertyIds" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const items = [_]ir.NavItem{
        .{ .label = "Home", .tag = "home" },
        .{ .label = "组", .tag = "group", .children = &.{.{ .label = "子", .tag = "child", .selects_on_invoked = false }} },
    };
    const footer = [_]ir.NavItem{.{ .label = "Settings", .tag = "settings" }};
    const props = [_]ir.GeneratedProp{
        .{ .slot = 1, .value = .{ .flag = 0 } },  .{ .slot = 3, .value = .{ .flag = 1 } },             .{ .slot = 12, .value = .{ .nav_items = &items } },
        .{ .slot = 13, .value = .{ .flag = 1 } }, .{ .slot = 14, .value = .{ .nav_items = &footer } },
    };
    const page: View = .{ .text = .{ .value = "page" } };
    const kids = [_]GeneratedChild{.{ .slot = 0, .view = &page }};
    const node: View = .{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.navigation_view, .props = &props, .children = &kids } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 6), countTag(first.items, .set_prop));
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .set_relation));
    var saw_items = false;
    var saw_selected = false;
    for (first.items) |m| {
        if (m == .set_prop and ir.isGeneratedProperty(m.set_prop.prop)) {
            const slot = m.set_prop.gen_slot.?;
            switch (slot) {
                12 => {
                    saw_items = true;
                    try std.testing.expect(m.set_prop.value == .nav_items);
                    try std.testing.expectEqual(@as(usize, 2), m.set_prop.value.nav_items.len);
                },
                13 => {
                    saw_selected = true;
                    try std.testing.expectEqual(@as(i32, 1), m.set_prop.value.flag);
                },
                14 => {
                    try std.testing.expect(m.set_prop.value == .nav_items);
                    try std.testing.expectEqual(@as(usize, 1), m.set_prop.value.nav_items.len);
                },
                else => {},
            }
        }
    }
    try std.testing.expect(saw_items and saw_selected);

    const items2 = [_]ir.NavItem{
        .{ .label = "Home", .tag = "home" },
        .{ .label = "组", .tag = "group", .children = &.{.{ .label = "子改", .tag = "child", .selects_on_invoked = false }} },
    };
    const props2 = [_]ir.GeneratedProp{
        .{ .slot = 1, .value = .{ .flag = 0 } },
        .{ .slot = 3, .value = .{ .flag = 1 } },
        .{ .slot = 12, .value = .{ .nav_items = &items2 } },
        .{ .slot = 13, .value = .{ .flag = 1 } },
        .{ .slot = 14, .value = .{ .nav_items = &footer } },
    };
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.navigation_view, .props = &props2, .children = &kids } }, &second);
    var reemitted_items = false;
    for (second.items) |m| {
        if (m == .set_prop and ir.isGeneratedProperty(m.set_prop.prop) and
            m.set_prop.gen_slot.? == 12) reemitted_items = true;
    }
    try std.testing.expect(reemitted_items);

    const props3 = [_]ir.GeneratedProp{
        .{ .slot = 1, .value = .{ .flag = 0 } },
        .{ .slot = 3, .value = .{ .flag = 1 } },
        .{ .slot = 12, .value = .{ .nav_items = &items2 } },
        .{ .slot = 13, .value = .{ .flag = 2 } },
        .{ .slot = 14, .value = .{ .nav_items = &footer } },
    };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(.{ .generated = .{ .descriptor = @import("generated_controls.zig").Desc.navigation_view, .props = &props3, .children = &kids } }, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) {
            try std.testing.expectEqual(@as(usize, 13), m.set_prop.gen_slot.?);
            try std.testing.expectEqual(@as(i32, 2), m.set_prop.value.flag);
        }
    }
}

test "apply_style emits the key once, memoizes, and recomposes on change" {
    const gpa = std.testing.allocator;

    const s1: Style = .{
        .apply_style = "BodyStrongTextBlockStyle",
        .foreground = .{ .theme = view_mod.Theme.accent_text },
    };
    const node1 = try testBorder(gpa, &empty_view, s1);
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node1, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_prop));
    var saw_apply = false;
    var saw_brush = false;
    for (first.items) |m| {
        if (m == .set_prop) switch (m.set_prop.prop) {
            .apply_style => {
                saw_apply = true;
                try std.testing.expectEqualStrings("BodyStrongTextBlockStyle", m.set_prop.value.theme);
            },
            .foreground => saw_brush = true,
            else => {},
        };
    }
    try std.testing.expect(saw_apply and saw_brush);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node1, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    const s2: Style = .{
        .apply_style = "TitleTextBlockStyle",
        .foreground = .{ .theme = view_mod.Theme.accent_text },
    };
    const node2 = try testBorder(gpa, &empty_view, s2);
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node2, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| {
        if (m == .set_prop) {
            try std.testing.expectEqual(ir.PropertyId.apply_style, m.set_prop.prop);
            try std.testing.expectEqualStrings("TitleTextBlockStyle", m.set_prop.value.theme);
        }
    }
}

test "button/picker descriptors 15-20 map ObjectKind index and emit props" {
    const gpa = std.testing.allocator;

    const Case = struct {
        descriptor: usize,
        props: []const ir.GeneratedProp,
    };
    const uri = "https://example.com/";
    const hyper_props = [_]ir.GeneratedProp{.{ .slot = 0, .value = .{ .text = uri } }};
    const repeat_props = [_]ir.GeneratedProp{
        .{ .slot = 0, .value = .{ .flag = 250 } },
        .{ .slot = 1, .value = .{ .flag = 100 } },
    };
    const toggle_props = [_]ir.GeneratedProp{
        .{ .slot = 0, .value = .{ .flag = 0 } },
        .{ .slot = 1, .value = .{ .opt_bool = null } },
    };
    const split_props = [_]ir.GeneratedProp{
        .{ .slot = 0, .value = .{ .text = "flyout" } },
        .{ .slot = 1, .value = .{ .text = "command" } },
        .{ .slot = 2, .value = .{ .text = "param" } },
    };
    const tsplit_props = [_]ir.GeneratedProp{.{ .slot = 0, .value = .{ .flag = 1 } }};
    const cases = [_]Case{
        .{ .descriptor = @import("generated_controls.zig").Desc.drop_down_button, .props = &.{} },
        .{ .descriptor = @import("generated_controls.zig").Desc.hyperlink_button, .props = &hyper_props },
        .{ .descriptor = @import("generated_controls.zig").Desc.repeat_button, .props = &repeat_props },
        .{ .descriptor = @import("generated_controls.zig").Desc.toggle_button, .props = &toggle_props },
        .{ .descriptor = @import("generated_controls.zig").Desc.split_button, .props = &split_props },
        .{ .descriptor = @import("generated_controls.zig").Desc.toggle_split_button, .props = &tsplit_props },
    };
    for (cases) |c| {
        var frame = Frame.init(gpa);
        defer frame.deinit();
        var out = MutationList.init(gpa);
        defer out.deinit();
        try frame.reconcile(.{ .generated = .{ .descriptor = c.descriptor, .props = c.props } }, &out);
        try std.testing.expectEqual(@as(usize, 1), countTag(out.items, .create));
        try std.testing.expectEqual(c.props.len, countTag(out.items, .set_prop));
        for (out.items) |m| {
            if (m == .create) {
                try std.testing.expect(m.create.kind == .generated);
                try std.testing.expectEqual(c.descriptor, m.create.descriptor.?);
            }
            if (m == .set_prop) try std.testing.expect(ir.isGeneratedProperty(m.set_prop.prop));
        }
    }
}

test "GridViewPanel descriptor 61 slot 3 (ItemClick) survives reconcile (kanzo #184)" {
    const gen_ctrl = @import("generated_controls.zig");
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var props = [_]ir.GeneratedProp{
        .{ .slot = 0, .value = .{ .flag = 3 } },
        .{ .slot = gen_ctrl.Prop.grid_view_panel.is_item_click_enabled, .value = .{ .opt_bool = true } },
    };
    const node: View = .{ .generated = .{ .descriptor = gen_ctrl.Desc.grid_view_panel, .props = &props } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 1), countTag(first.items, .create));
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_prop));
    var seen_slot_3 = false;
    for (first.items) |m| {
        if (m == .create) try std.testing.expectEqual(gen_ctrl.Desc.grid_view_panel, m.create.descriptor.?);
        if (m == .set_prop and m.set_prop.gen_slot.? == gen_ctrl.Prop.grid_view_panel.is_item_click_enabled) {
            seen_slot_3 = true;
            try std.testing.expect(m.set_prop.value.opt_bool == true);
        }
    }
    try std.testing.expect(seen_slot_3);
    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);
}

test "canvas attached props emit set_prop for left/top/z_index, memoize, and react to change" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const node: View = (View{ .text = .{ .value = "x" } }).canvasAt(10.5, 20.25, 3);
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    var canvas_count: usize = 0;
    for (first.items) |m| {
        if (m != .set_prop) continue;
        switch (m.set_prop.prop) {
            .canvas_left => {
                try std.testing.expect(m.set_prop.value == .number);
                try std.testing.expectEqual(@as(f64, 10.5), m.set_prop.value.number);
                canvas_count += 1;
            },
            .canvas_top => {
                try std.testing.expect(m.set_prop.value == .number);
                try std.testing.expectEqual(@as(f64, 20.25), m.set_prop.value.number);
                canvas_count += 1;
            },
            .canvas_z_index => {
                try std.testing.expect(m.set_prop.value == .flag);
                try std.testing.expectEqual(@as(i32, 3), m.set_prop.value.flag);
                canvas_count += 1;
            },
            else => {},
        }
    }
    try std.testing.expectEqual(@as(usize, 3), canvas_count);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    const node2: View = (View{ .text = .{ .value = "x" } }).canvasAt(10.5, 40, 7);
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node2, &third);
    try std.testing.expectEqual(@as(usize, 2), countTag(third.items, .set_prop));
}

test "relative panel relations + element name emit set_prop, memoize, and react to change" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const node: View = (View{ .text = .{ .value = "x" } })
        .named("Rectangle2")
        .rightOf("Rectangle1")
        .leftOf("Rectangle0")
        .below("Rectangle3")
        .alignRightWithPanel(false)
        .alignHorizontalCenterWith("Rectangle3")
        .alignLeftWith("Rectangle4")
        .alignVerticalCenterWith("Rectangle3");
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);

    var seen: usize = 0;
    var flag_ok = false;
    for (first.items) |m| {
        if (m != .set_prop) continue;
        switch (m.set_prop.prop) {
            .element_name => {
                try std.testing.expect(m.set_prop.value == .str);
                try std.testing.expectEqualStrings("Rectangle2", m.set_prop.value.str);
                seen += 1;
            },
            .relative_right_of => {
                try std.testing.expect(m.set_prop.value == .str);
                try std.testing.expectEqualStrings("Rectangle1", m.set_prop.value.str);
                seen += 1;
            },
            .relative_left_of => {
                try std.testing.expect(m.set_prop.value == .str);
                try std.testing.expectEqualStrings("Rectangle0", m.set_prop.value.str);
                seen += 1;
            },
            .relative_below => {
                try std.testing.expect(m.set_prop.value == .str);
                try std.testing.expectEqualStrings("Rectangle3", m.set_prop.value.str);
                seen += 1;
            },
            .relative_align_right_with_panel => {
                try std.testing.expect(m.set_prop.value == .flag);
                try std.testing.expectEqual(@as(i32, 0), m.set_prop.value.flag);
                flag_ok = true;
                seen += 1;
            },
            .relative_align_horizontal_center_with => {
                try std.testing.expect(m.set_prop.value == .str);
                try std.testing.expectEqualStrings("Rectangle3", m.set_prop.value.str);
                seen += 1;
            },
            .relative_align_left_with => {
                try std.testing.expect(m.set_prop.value == .str);
                try std.testing.expectEqualStrings("Rectangle4", m.set_prop.value.str);
                seen += 1;
            },
            .relative_align_vertical_center_with => {
                try std.testing.expect(m.set_prop.value == .str);
                try std.testing.expectEqualStrings("Rectangle3", m.set_prop.value.str);
                seen += 1;
            },
            else => {},
        }
    }
    try std.testing.expectEqual(@as(usize, 8), seen);
    try std.testing.expect(flag_ok);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    const node2: View = (View{ .text = .{ .value = "x" } })
        .named("Rectangle2")
        .rightOf("Rectangle3")
        .leftOf("Rectangle5")
        .below("Rectangle3")
        .alignRightWithPanel(true)
        .alignHorizontalCenterWith("Rectangle3")
        .alignLeftWith("Rectangle6")
        .alignVerticalCenterWith("Rectangle3");
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node2, &third);
    try std.testing.expectEqual(@as(usize, 4), countTag(third.items, .set_prop));
}

test "wrap grid spans emit set_prop, memoize, and react to change" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const node: View = (View{ .text = .{ .value = "x" } }).rowSpan(2).columnSpan(2);
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);

    var spans: usize = 0;
    for (first.items) |m| {
        if (m != .set_prop) continue;
        switch (m.set_prop.prop) {
            .wrap_grid_row_span => {
                try std.testing.expect(m.set_prop.value == .flag);
                try std.testing.expectEqual(@as(i32, 2), m.set_prop.value.flag);
                spans += 1;
            },
            .wrap_grid_column_span => {
                try std.testing.expect(m.set_prop.value == .flag);
                try std.testing.expectEqual(@as(i32, 2), m.set_prop.value.flag);
                spans += 1;
            },
            else => {},
        }
    }
    try std.testing.expectEqual(@as(usize, 2), spans);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));

    const node2: View = (View{ .text = .{ .value = "x" } }).rowSpan(1).columnSpan(3);
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node2, &third);
    try std.testing.expectEqual(@as(usize, 2), countTag(third.items, .set_prop));
}

test "#280: XAML-copy grid row/column spans emit faithful, distinct set_props" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const rows = [_]GridLength{.{ .star = 1 }};
    const cols = [_]GridLength{ .{ .star = 1 }, .{ .star = 1 }, .{ .star = 1 } };
    const tile_row: View = (View{ .text = .{ .value = "tile" } }).cell(.{ .row = 1, .row_span = 2 });
    const tile_col: View = (View{ .text = .{ .value = "lorem" } }).cell(.{ .column = 0, .column_span = 3 });
    const kids = [_]View{ tile_row, tile_col };
    const grid_view: View = .{ .grid = .{ .rows = &rows, .columns = &cols, .children = &kids } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(grid_view, &first);

    var row: ?i32 = null;
    var col: ?i32 = null;
    var row_span: ?i32 = null;
    var col_span: ?i32 = null;
    for (first.items) |m| {
        if (m != .set_prop) continue;
        switch (m.set_prop.prop) {
            .grid_row => row = m.set_prop.value.flag,
            .grid_column => col = m.set_prop.value.flag,
            .grid_row_span => row_span = m.set_prop.value.flag,
            .grid_column_span => col_span = m.set_prop.value.flag,
            else => {},
        }
    }
    try std.testing.expectEqual(@as(i32, 1), row.?);
    try std.testing.expectEqual(@as(i32, 0), col.?);
    try std.testing.expectEqual(@as(i32, 2), row_span.?);
    try std.testing.expectEqual(@as(i32, 3), col_span.?);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(grid_view, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));
}

test "automation_name attached prop diffs by content hash and memoizes" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const node: View = .{ .text = .{ .value = "x", .style = .{ .automation_name = "图标按钮" } } };
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_prop));
    var saw = false;
    for (first.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .automation_name) {
            saw = true;
            try std.testing.expectEqualStrings("图标按钮", m.set_prop.value.str);
        }
    }
    try std.testing.expect(saw);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));
    const changed: View = .{ .text = .{ .value = "x", .style = .{ .automation_name = "新名称" } } };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(changed, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| try std.testing.expectEqual(PropertyId.automation_name, m.set_prop.prop);
}

test "automation_id attached prop diffs by content hash and memoizes" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const node: View = .{ .text = .{ .value = "x", .style = .{ .automation_id = "PageHeader" } } };
    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expectEqual(@as(usize, 2), countTag(first.items, .set_prop));
    var saw = false;
    for (first.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .automation_id) {
            saw = true;
            try std.testing.expectEqualStrings("PageHeader", m.set_prop.value.str);
        }
    }
    try std.testing.expect(saw);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), countTag(second.items, .set_prop));
    const changed: View = .{ .text = .{ .value = "x", .style = .{ .automation_id = "ButtonHeader" } } };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(changed, &third);
    try std.testing.expectEqual(@as(usize, 1), countTag(third.items, .set_prop));
    for (third.items) |m| try std.testing.expectEqual(PropertyId.automation_id, m.set_prop.prop);
}

test "44-scrolling swatch payloads: stable keyed table memoizes; rgba edit re-emits items" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    const items = [_][]const u8{ "32", "50", "8", "70", "90" };
    const keys = [_][]const u8{ "c32", "c50", "c8", "c70", "c90" };
    const plds = [_]ir.CellPayload{
        .{ .tag = 1, .fields = &.{.{ .name = "rgba", .value = .{ .number = @floatFromInt(@as(u32, 0xFFEF4444)) } }} },
        .{ .tag = 1, .fields = &.{.{ .name = "rgba", .value = .{ .number = @floatFromInt(@as(u32, 0xFFF59E0B)) } }} },
        .{ .tag = 1, .fields = &.{.{ .name = "rgba", .value = .{ .number = @floatFromInt(@as(u32, 0xFF10B981)) } }} },
        .{ .tag = 1, .fields = &.{.{ .name = "rgba", .value = .{ .number = @floatFromInt(@as(u32, 0xFF3B82F6)) } }} },
        .{ .tag = 1, .fields = &.{.{ .name = "rgba", .value = .{ .number = @floatFromInt(@as(u32, 0xFFA855F7)) } }} },
    };
    var ctx_a: u8 = 0;
    const cb = view_mod.CellBuilder{ .ctx = &ctx_a, .build = fakeListViewCell };
    const ref = cb.erase();
    const k = ir.KeyedItems{ .items = &items, .keys = &keys, .payloads = &plds };

    const props = [_]ir.GeneratedProp{
        .{ .slot = 4, .value = .{ .text = "stack:v:8" } },
        .{ .slot = 3, .value = .{ .cell_builder = ref } },
        .{ .slot = 2, .value = .{ .keyed_items = k } },
    };
    const node: View = .{ .generated = .{ .descriptor = generated_controls.Desc.items_repeater, .props = &props } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node, &first);
    try std.testing.expect(first.items.len >= 2);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);

    const edited_fields = [_]ir.CellField{.{ .name = "rgba", .value = .{ .number = @floatFromInt(@as(u32, 0xFF22C55E)) } }};
    var plds_edited = plds;
    plds_edited[2] = .{ .tag = 1, .fields = &edited_fields };
    const k_edited = ir.KeyedItems{ .items = &items, .keys = &keys, .payloads = &plds_edited };
    const props_edited = [_]ir.GeneratedProp{
        .{ .slot = 4, .value = .{ .text = "stack:v:8" } },
        .{ .slot = 3, .value = .{ .cell_builder = ref } },
        .{ .slot = 2, .value = .{ .keyed_items = k_edited } },
    };
    const node_edited: View = .{ .generated = .{ .descriptor = generated_controls.Desc.items_repeater, .props = &props_edited } };
    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node_edited, &third);
    var items_emits: usize = 0;
    var template_emits: usize = 0;
    for (third.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .generated) {
            if (m.set_prop.gen_slot.? == 2) items_emits += 1;
            if (m.set_prop.gen_slot.? == 3) template_emits += 1;
        }
    }
    try std.testing.expectEqual(@as(usize, 1), items_emits);
    try std.testing.expectEqual(@as(usize, 0), template_emits);

    const no_pld = ir.KeyedItems{ .items = &items, .keys = &keys };
    const props_nil = [_]ir.GeneratedProp{
        .{ .slot = 4, .value = .{ .text = "stack:v:8" } },
        .{ .slot = 3, .value = .{ .cell_builder = ref } },
        .{ .slot = 2, .value = .{ .keyed_items = no_pld } },
    };
    const node_nil: View = .{ .generated = .{ .descriptor = generated_controls.Desc.items_repeater, .props = &props_nil } };
    var fourth = MutationList.init(gpa);
    defer fourth.deinit();
    try frame.reconcile(node_nil, &fourth);
    var nil_items_emits: usize = 0;
    for (fourth.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .generated and m.set_prop.gen_slot.? == 2) nil_items_emits += 1;
    }
    try std.testing.expectEqual(@as(usize, 1), nil_items_emits);
}

test "semantic_zoom_views: identical render emits no mutation, changed ref emits exactly one set_prop" {
    const gpa = std.testing.allocator;
    var frame = Frame.init(gpa);
    defer frame.deinit();

    var in_a = ir.RefSlot{};
    var out_a = ir.RefSlot{};
    var in_b = ir.RefSlot{};
    const props_a = [_]ir.GeneratedProp{.{
        .slot = 3,
        .value = .{ .semantic_zoom_views = .{ .zoomed_in = &in_a, .zoomed_out = &out_a } },
    }};
    const props_b = [_]ir.GeneratedProp{.{
        .slot = 3,
        .value = .{ .semantic_zoom_views = .{ .zoomed_in = &in_b, .zoomed_out = &out_a } },
    }};
    const node_a: View = .{ .generated = .{ .descriptor = generated_controls.Desc.semantic_zoom, .props = &props_a } };
    const node_b: View = .{ .generated = .{ .descriptor = generated_controls.Desc.semantic_zoom, .props = &props_b } };

    var first = MutationList.init(gpa);
    defer first.deinit();
    try frame.reconcile(node_a, &first);
    var first_emits: usize = 0;
    for (first.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .generated and m.set_prop.gen_slot.? == 3) first_emits += 1;
    }
    try std.testing.expectEqual(@as(usize, 1), first_emits);

    var second = MutationList.init(gpa);
    defer second.deinit();
    try frame.reconcile(node_a, &second);
    try std.testing.expectEqual(@as(usize, 0), second.items.len);

    var third = MutationList.init(gpa);
    defer third.deinit();
    try frame.reconcile(node_b, &third);
    var third_emits: usize = 0;
    for (third.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .generated and m.set_prop.gen_slot.? == 3) third_emits += 1;
    }
    try std.testing.expectEqual(@as(usize, 1), third_emits);
}

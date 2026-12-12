const std = @import("std");

const gir = @import("zigwinui_core").graph_ir;
const model_mod = @import("zigwinui_core").model;
const Model = model_mod.Model;
const name_util = @import("zigwinui_core").name_util;
const sigmod = @import("zigwinui_core").sig;
const winmd = @import("zigwinui_core").winmd;

const sk = @import("style_keys.zig");

pub const Error = error{ BadManifest, WriteFailed } || model_mod.Error || winmd.Error || std.mem.Allocator.Error;

pub const ValueShape = enum {
    bool_,
    number,
    flag,
    enum_,
    text,
    content,
    brush,
    struct_,
    iref_bool,
    items_source,
    template,
    uri,
    command,
    font_family,
    icon,
    icon_source,
    element_ref,
    selector,

    pub fn name(self: ValueShape) []const u8 {
        return switch (self) {
            .bool_ => "bool",
            .number => "number",
            .flag => "flag",
            .enum_ => "enum",
            .text => "text",
            .content => "content",
            .brush => "brush",
            .struct_ => "struct",
            .iref_bool => "iref_bool",
            .items_source => "items_source",
            .template => "template",
            .uri => "uri",
            .command => "command",
            .font_family => "font_family",
            .icon => "icon",
            .icon_source => "icon_source",
            .element_ref => "element_ref",
            .selector => "selector",
        };
    }
};
pub const ChildrenStrategy = enum { none, single_content, panel, named_slots, items_host, native_items };

pub const WireKind = enum { text, opt_bool, timespan, datetime, rect, color, enum_, flag, container_margin, pip_style, brush, four, font_weight, items_source, template, uri, command, accelerators, font_family, icon, icon_source, element_ref, selector };

pub const StructKind = enum { thickness, corner_radius, font_weight, color };

pub const EventDecl = struct {
    pub const From = enum { action, click };
    cfg_field: []const u8,
    event_id: []const u8,
    from: From = .action,
};

pub const RequiredField = struct {
    field: []const u8,
    zero: ?[]const u8 = null,
};

pub const FieldAlias = struct {
    from: []const u8,
    to: []const u8,
};

pub const PayloadOrder = enum { asc, desc };

pub const OrderDecl = struct {
    fields: std.ArrayListUnmanaged([]const u8) = .empty,
};

pub const PayloadKind = enum { items_str, keyed_items, menu_items, cell_builder, nav_items, views, tree_nodes, text };

pub const PayloadDecl = struct {
    slot: usize,
    kind: PayloadKind,
    cfg_field: []const u8,
    selector_field: ?[]const u8 = null,
};

pub const ManualValueDecl = struct {
    slot: usize,
    wire: WireKind,
    cfg_field: []const u8,
};

pub const manual_op_base: usize = 1 << 20;

pub const ManualOpDecl = struct {
    slot: usize,
    cfg_field: []const u8,
};

pub const VirtualizationDecl = struct {
    pub const RootKind = enum { border, item_container };
    pub const LayoutKind = enum { stack };
    root_kind: RootKind,
    layout: LayoutKind,
    orientation: i32,
    spacing: i32,
    layout_guard: bool,
};

pub const ChildSlot = struct {
    slot: usize,
    name: []const u8,
    iface: []const u8,
    method: []const u8,
};

pub const PropDecl = struct {
    slot: usize,
    name: []const u8,
    shape: ValueShape,
    iface: ?[]const u8 = null,
    manual: bool = false,
    enum_full: ?[]const u8 = null,
    struct_kind: ?StructKind = null,
};

pub const ControlDecl = struct {
    full_name: []const u8,
    zig_short: []const u8,
    target_type: []const u8,
    factory_name: ?[]const u8 = null,
    composable: bool = false,
    activation_override: ?bool = null,
    props: std.ArrayListUnmanaged(PropDecl) = .empty,
    children: ChildrenStrategy = .none,
    child_slots: std.ArrayListUnmanaged(ChildSlot) = .empty,
    items_prop_slot: ?usize = null,
    default_style: bool = false,
    default_style_key_override: ?[]const u8 = null,
    style_shape: bool = false,
    style_no_foreground: bool = false,
    style_no_four: bool = false,
    style_selection_highlight: bool = false,
    manual_control: bool = false,
    manual_values: std.ArrayListUnmanaged(ManualValueDecl) = .empty,
    manual_ops: std.ArrayListUnmanaged(ManualOpDecl) = .empty,
    events: std.ArrayListUnmanaged(EventDecl) = .empty,
    payloads: std.ArrayListUnmanaged(PayloadDecl) = .empty,
    required_fields: std.ArrayListUnmanaged(RequiredField) = .empty,
    key_field: ?[]const u8 = null,
    payload_order: ?PayloadOrder = null,
    order: ?OrderDecl = null,
    field_aliases: std.ArrayListUnmanaged(FieldAlias) = .empty,
    virtualization: ?VirtualizationDecl = null,
};

const TypeHit = struct { mi: usize, ti: usize };
fn findType(models: []const Model, full: []const u8) ?TypeHit {
    for (models, 0..) |*m, mi| if (m.find(full)) |ti| return .{ .mi = mi, .ti = ti };
    return null;
}

fn findMethod(m: *const Model, ti: usize, name: []const u8) Error!?model_mod.Method {
    const methods = try m.methods(ti);
    for (methods) |mt| if (std.mem.eql(u8, mt.name, name)) return mt;
    return null;
}

pub fn enumTypeOfGetter(m: *const Model, sig: []const u8) ?[]const u8 {
    const tok = sigmod.valuetypeToken(sig) orelse return null;
    return sigmod.resolveCodedToken(m, tok);
}

pub fn findTypePub(models: []const Model, full: []const u8) ?TypeHit {
    return findType(models, full);
}

pub fn resolveEnumTypes(a: std.mem.Allocator, models: []const Model, controls: []ControlDecl) Error!void {
    for (controls) |*c| {
        const hit = findType(models, c.full_name) orelse continue;
        const m = &models[hit.mi];
        const ti = hit.ti;
        var check_ti = ti;
        const ifaces = try m.interfaces(ti);
        if (ifaces.len > 0) {
            if (winmd.Reader.decodeTag(.TypeDefOrRef, ifaces[0].value)) |dd| {
                if (dd.table == 0x02 and dd.rid >= 1 and dd.rid <= m.types.len) check_ti = dd.rid - 1;
            }
        }
        for (c.props.items) |*p| {
            if (p.shape != .enum_) continue;
            const getter_name = try std.fmt.allocPrint(a, "get_{s}", .{p.name});
            var verify_model = m;
            var verify_ti = check_ti;
            if (p.iface) |full| {
                if (findType(models, full)) |ihit| {
                    verify_model = &models[ihit.mi];
                    verify_ti = ihit.ti;
                }
            }
            const getter = (try findMethod(verify_model, verify_ti, getter_name)) orelse
                (try findMethod(m, ti, getter_name)) orelse continue;
            p.enum_full = enumTypeOfGetter(verify_model, getter.sig) orelse enumTypeOfGetter(m, getter.sig);
        }
    }
}

pub const EnumHit = TypeHit;

fn shapeMatches(shape: ValueShape, elem: u8) bool {
    const E = sigmod.Element;
    return switch (shape) {
        .bool_ => elem == @backingInt(E.boolean),
        .number => elem == @backingInt(E.r8) or elem == @backingInt(E.r4),
        .flag => elem == @backingInt(E.i4) or elem == @backingInt(E.u4) or elem == @backingInt(E.i2) or elem == @backingInt(E.u2),
        .enum_ => elem == @backingInt(E.valuetype) or elem == @backingInt(E.i4) or elem == @backingInt(E.u4) or elem == @backingInt(E.i2) or elem == @backingInt(E.u2),
        .text => elem == @backingInt(E.string),
        .content, .brush, .items_source, .template, .uri, .command, .font_family, .icon, .icon_source => elem == @backingInt(E.object),
        .struct_ => elem == @backingInt(E.valuetype),
        .iref_bool => elem == 0x15,
        .element_ref => elem == 0x12,
        .selector => elem == 0x12,
    };
}

fn upperFirst(allocator: std.mem.Allocator, s: []const u8) ![]const u8 {
    const out = try allocator.dupe(u8, s);
    if (out.len != 0) out[0] = std.ascii.toUpper(out[0]);
    return out;
}

fn parseShape(s: []const u8) ?ValueShape {
    if (spec.fromName(s)) |sd| return specShape(sd.name);
    if (std.mem.eql(u8, s, "bool")) return .bool_;
    if (std.mem.eql(u8, s, "number")) return .number;
    if (std.mem.eql(u8, s, "flag")) return .flag;
    if (std.mem.eql(u8, s, "enum")) return .enum_;
    if (std.mem.eql(u8, s, "text")) return .text;
    if (std.mem.eql(u8, s, "content")) return .content;
    if (std.mem.eql(u8, s, "brush")) return .brush;
    if (std.mem.eql(u8, s, "struct")) return .struct_;
    if (std.mem.eql(u8, s, "iref_bool")) return .iref_bool;
    if (std.mem.eql(u8, s, "items_source")) return .items_source;
    if (std.mem.eql(u8, s, "template")) return .template;
    if (std.mem.eql(u8, s, "uri")) return .uri;
    if (std.mem.eql(u8, s, "command")) return .command;
    if (std.mem.eql(u8, s, "font_family")) return .font_family;
    if (std.mem.eql(u8, s, "icon")) return .icon;
    if (std.mem.eql(u8, s, "icon_source")) return .icon_source;
    return null;
}

fn parseStrategy(s: []const u8) ?ChildrenStrategy {
    if (std.mem.eql(u8, s, "none")) return .none;
    if (std.mem.eql(u8, s, "single_content")) return .single_content;
    if (std.mem.eql(u8, s, "panel")) return .panel;
    if (std.mem.eql(u8, s, "named_slots")) return .named_slots;
    if (std.mem.eql(u8, s, "items_host")) return .items_host;
    if (std.mem.eql(u8, s, "native_items")) return .native_items;
    return null;
}

fn parseWire(s: []const u8) ?WireKind {
    if (spec.fromName(s)) |sd| {
        if (sd.wire.len != 0) return std.meta.stringToEnum(WireKind, sd.wire).?;
    }
    if (std.mem.eql(u8, s, "text")) return .text;
    if (std.mem.eql(u8, s, "opt_bool")) return .opt_bool;
    if (std.mem.eql(u8, s, "timespan")) return .timespan;
    if (std.mem.eql(u8, s, "datetime")) return .datetime;
    if (std.mem.eql(u8, s, "rect")) return .rect;
    if (std.mem.eql(u8, s, "color")) return .color;
    if (std.mem.eql(u8, s, "enum")) return .enum_;
    if (std.mem.eql(u8, s, "flag")) return .flag;
    if (std.mem.eql(u8, s, "container_margin")) return .container_margin;
    if (std.mem.eql(u8, s, "pip_style")) return .pip_style;
    if (std.mem.eql(u8, s, "brush")) return .brush;
    if (std.mem.eql(u8, s, "four")) return .four;
    if (std.mem.eql(u8, s, "font_weight")) return .font_weight;
    if (std.mem.eql(u8, s, "items_source")) return .items_source;
    if (std.mem.eql(u8, s, "template")) return .template;
    if (std.mem.eql(u8, s, "uri")) return .uri;
    if (std.mem.eql(u8, s, "command")) return .command;
    if (std.mem.eql(u8, s, "accelerators")) return .accelerators;
    if (std.mem.eql(u8, s, "font_family")) return .font_family;
    if (std.mem.eql(u8, s, "icon")) return .icon;
    if (std.mem.eql(u8, s, "icon_source")) return .icon_source;
    return null;
}

fn parsePayload(s: []const u8) ?PayloadKind {
    if (std.mem.eql(u8, s, "items_str")) return .items_str;
    if (std.mem.eql(u8, s, "keyed_items")) return .keyed_items;
    if (std.mem.eql(u8, s, "menu_items")) return .menu_items;
    if (std.mem.eql(u8, s, "cell_builder")) return .cell_builder;
    if (std.mem.eql(u8, s, "nav_items")) return .nav_items;
    if (std.mem.eql(u8, s, "views")) return .views;
    if (std.mem.eql(u8, s, "tree_nodes")) return .tree_nodes;
    if (std.mem.eql(u8, s, "text")) return .text;
    return null;
}

fn isEventId(s: []const u8) bool {
    return @import("events_main.zig").isEventId(s);
}

fn controlIndex(controls: []const ControlDecl, short: []const u8) ?usize {
    for (controls, 0..) |c, i| if (std.mem.eql(u8, c.zig_short, short)) return i;
    return null;
}

fn splitIfaceProp(s: []const u8) ?struct { iface: []const u8, prop: []const u8 } {
    const dot = std.mem.lastIndexOfScalar(u8, s, '.') orelse return null;
    if (dot == 0 or dot + 1 >= s.len) return null;
    return .{ .iface = s[0..dot], .prop = s[dot + 1 ..] };
}

fn badManifest(line_no: usize, bad_line: ?*usize, line: []const u8) Error {
    if (bad_line) |out| out.* = line_no;
    std.debug.print("gen-controls: manifest line {d}: {s}\n", .{ line_no, line });
    return error.BadManifest;
}

pub fn readManifest(a: std.mem.Allocator, data: []const u8) Error!std.ArrayListUnmanaged(ControlDecl) {
    return readManifestDiag(a, data, null);
}

pub fn readManifestDiag(a: std.mem.Allocator, data: []const u8, bad_line: ?*usize) Error!std.ArrayListUnmanaged(ControlDecl) {
    var controls: std.ArrayListUnmanaged(ControlDecl) = .empty;
    try readManifestInto(a, data, &controls, bad_line, false);
    return controls;
}

pub fn readManifestLayered(a: std.mem.Allocator, facts_data: []const u8, decisions_data: []const u8, bad_line: ?*usize) Error!std.ArrayListUnmanaged(ControlDecl) {
    var controls: std.ArrayListUnmanaged(ControlDecl) = .empty;
    try readManifestInto(a, facts_data, &controls, bad_line, false);
    try readManifestInto(a, decisions_data, &controls, bad_line, true);
    return controls;
}

fn readManifestInto(a: std.mem.Allocator, data: []const u8, controls: *std.ArrayListUnmanaged(ControlDecl), bad_line: ?*usize, skip_facts: bool) Error!void {
    var current: ?usize = null;
    var lines = std.mem.splitScalar(u8, data, '\n');
    var line_no: usize = 0;
    while (lines.next()) |raw| {
        line_no += 1;
        const line = std.mem.trim(u8, raw, " \t\r");
        if (line.len == 0 or line[0] == '#') continue;
        var words = std.mem.tokenizeAny(u8, line, " \t");
        const kind = words.next() orelse return badManifest(line_no, bad_line, line);

        if (skip_facts and (std.mem.eql(u8, kind, "control") or
            std.mem.eql(u8, kind, "prop") or std.mem.eql(u8, kind, "manual"))) continue;

        if (std.mem.eql(u8, kind, "control")) {
            const full = words.next() orelse return badManifest(line_no, bad_line, line);
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const target = words.next() orelse return badManifest(line_no, bad_line, line);
            try controls.append(a, .{
                .full_name = try a.dupe(u8, full),
                .zig_short = try a.dupe(u8, short),
                .target_type = try a.dupe(u8, target),
            });
            current = controls.items.len - 1;
        } else if (std.mem.eql(u8, kind, "prop")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            const slot_s = words.next() orelse return badManifest(line_no, bad_line, line);
            const name_tok = words.next() orelse return badManifest(line_no, bad_line, line);
            const shape_s = words.next() orelse return badManifest(line_no, bad_line, line);
            const slot = std.fmt.parseInt(usize, slot_s, 10) catch return badManifest(line_no, bad_line, line);
            const shape = parseShape(shape_s) orelse return badManifest(line_no, bad_line, line);
            var iface: ?[]const u8 = null;
            var name = name_tok;
            if (splitIfaceProp(name_tok)) |sp| {
                iface = try a.dupe(u8, sp.iface);
                name = sp.prop;
            }
            var struct_kind: ?StructKind = null;
            if (shape == .struct_) {
                const tag_s = words.next() orelse return badManifest(line_no, bad_line, line);
                struct_kind = if (std.mem.eql(u8, tag_s, "thickness")) .thickness
                    else if (std.mem.eql(u8, tag_s, "corner_radius")) .corner_radius
                    else if (std.mem.eql(u8, tag_s, "font_weight")) .font_weight
                    else if (std.mem.eql(u8, tag_s, "color")) .color
                    else return badManifest(line_no, bad_line, line);
            }
            try controls.items[ci].props.append(a, .{
                .slot = slot,
                .name = try a.dupe(u8, name),
                .shape = shape,
                .iface = iface,
                .struct_kind = struct_kind,
            });
            current = ci;
        } else if (std.mem.eql(u8, kind, "children")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            const strat_s = words.next() orelse return badManifest(line_no, bad_line, line);
            controls.items[ci].children = parseStrategy(strat_s) orelse return badManifest(line_no, bad_line, line);
            current = ci;
        } else if (std.mem.eql(u8, kind, "slot")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            const slot_s = words.next() orelse return badManifest(line_no, bad_line, line);
            const name = words.next() orelse return badManifest(line_no, bad_line, line);
            const target = words.next() orelse return badManifest(line_no, bad_line, line);
            const slot = std.fmt.parseInt(usize, slot_s, 10) catch return badManifest(line_no, bad_line, line);
            const colon = std.mem.indexOfScalar(u8, target, ':') orelse return badManifest(line_no, bad_line, line);
            if (colon == 0 or colon + 1 >= target.len) return badManifest(line_no, bad_line, line);
            try controls.items[ci].child_slots.append(a, .{
                .slot = slot,
                .name = try a.dupe(u8, name),
                .iface = try a.dupe(u8, target[0..colon]),
                .method = try a.dupe(u8, target[colon + 1 ..]),
            });
            current = ci;
        } else if (std.mem.eql(u8, kind, "items")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            const slot_s = words.next() orelse return badManifest(line_no, bad_line, line);
            controls.items[ci].items_prop_slot = std.fmt.parseInt(usize, slot_s, 10) catch return badManifest(line_no, bad_line, line);
            current = ci;
        } else if (std.mem.eql(u8, kind, "manual")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            const slot_s = words.next() orelse return badManifest(line_no, bad_line, line);
            const slot = std.fmt.parseInt(usize, slot_s, 10) catch return badManifest(line_no, bad_line, line);
            var found = false;
            for (controls.items[ci].props.items) |*p| {
                if (p.slot == slot) {
                    p.manual = true;
                    const wire: ?WireKind = if (p.shape == .struct_)
                        switch (p.struct_kind.?) {
                            .thickness, .corner_radius => .four,
                            .font_weight => .font_weight,
                            .color => .color,
                        }
                    else if (spec.fromName(p.shape.name())) |sd| blk: {
                        if (sd.wire.len == 0) break :blk null;
                        break :blk std.meta.stringToEnum(WireKind, sd.wire);
                    } else null;
                    if (wire) |w| {
                        try controls.items[ci].manual_values.append(a, .{
                            .slot = slot,
                            .wire = w,
                            .cfg_field = try snakeIdent(a, p.name),
                        });
                    }
                    found = true;
                    break;
                }
            }
            if (!found) return badManifest(line_no, bad_line, line);
            current = ci;
        } else if (std.mem.eql(u8, kind, "activation")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            const mode = words.next() orelse return badManifest(line_no, bad_line, line);
            if (std.mem.eql(u8, mode, "instance")) {
                controls.items[ci].activation_override = false;
            } else if (std.mem.eql(u8, mode, "composable")) {
                controls.items[ci].activation_override = true;
            } else return badManifest(line_no, bad_line, line);
            current = ci;
        } else if (std.mem.eql(u8, kind, "default_style")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            controls.items[ci].default_style = true;
            current = ci;
        } else if (std.mem.eql(u8, kind, "default_style_key")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const key = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            controls.items[ci].default_style = true;
            controls.items[ci].default_style_key_override = key;
            current = ci;
        } else if (std.mem.eql(u8, kind, "style")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            const flag = words.next() orelse return badManifest(line_no, bad_line, line);
            if (std.mem.eql(u8, flag, "shape")) {
                controls.items[ci].style_shape = true;
            } else if (std.mem.eql(u8, flag, "no_foreground")) {
                controls.items[ci].style_no_foreground = true;
            } else if (std.mem.eql(u8, flag, "no_four")) {
                controls.items[ci].style_no_four = true;
            } else if (std.mem.eql(u8, flag, "selection_highlight")) {
                controls.items[ci].style_selection_highlight = true;
            } else return badManifest(line_no, bad_line, line);
            current = ci;
        } else if (std.mem.eql(u8, kind, "manual-control")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            controls.items[ci].manual_control = true;
            current = ci;
        } else if (std.mem.eql(u8, kind, "manual-value")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            const slot_s = words.next() orelse return badManifest(line_no, bad_line, line);
            const wire_s = words.next() orelse return badManifest(line_no, bad_line, line);
            const slot = std.fmt.parseInt(usize, slot_s, 10) catch return badManifest(line_no, bad_line, line);
            const wire = parseWire(wire_s) orelse return badManifest(line_no, bad_line, line);
            const field = words.next() orelse return badManifest(line_no, bad_line, line);
            try controls.items[ci].manual_values.append(a, .{ .slot = slot, .wire = wire, .cfg_field = try a.dupe(u8, field) });
            current = ci;
        } else if (std.mem.eql(u8, kind, "manual-op")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            const field = words.next() orelse return badManifest(line_no, bad_line, line);
            const wire_s = words.next() orelse return badManifest(line_no, bad_line, line);
            const wire = parseWire(wire_s) orelse return badManifest(line_no, bad_line, line);
            for (controls.items[ci].manual_ops.items) |op| {
                if (std.mem.eql(u8, op.cfg_field, field)) return badManifest(line_no, bad_line, line);
            }
            const slot = manual_op_base + controls.items[ci].manual_ops.items.len;
            try controls.items[ci].manual_ops.append(a, .{ .slot = slot, .cfg_field = try a.dupe(u8, field) });
            try controls.items[ci].manual_values.append(a, .{ .slot = slot, .wire = wire, .cfg_field = try a.dupe(u8, field) });
            current = ci;
        } else if (std.mem.eql(u8, kind, "event")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            const field = words.next() orelse return badManifest(line_no, bad_line, line);
            const event_id = words.next() orelse return badManifest(line_no, bad_line, line);
            if (!isEventId(event_id)) return badManifest(line_no, bad_line, line);
            const from_s = words.next() orelse return badManifest(line_no, bad_line, line);
            const from: EventDecl.From = if (std.mem.eql(u8, from_s, "click")) .click else if (std.mem.eql(u8, from_s, "action")) .action else return badManifest(line_no, bad_line, line);
            try controls.items[ci].events.append(a, .{
                .cfg_field = try a.dupe(u8, field),
                .event_id = try a.dupe(u8, event_id),
                .from = from,
            });
            current = ci;
        } else if (std.mem.eql(u8, kind, "payload")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            const slot_s = words.next() orelse return badManifest(line_no, bad_line, line);
            const kind_s = words.next() orelse return badManifest(line_no, bad_line, line);
            const field = words.next() orelse return badManifest(line_no, bad_line, line);
            const slot = std.fmt.parseInt(usize, slot_s, 10) catch return badManifest(line_no, bad_line, line);
            const pk = parsePayload(kind_s) orelse return badManifest(line_no, bad_line, line);
            const selector_field = words.next();
            try controls.items[ci].payloads.append(a, .{
                .slot = slot,
                .kind = pk,
                .cfg_field = try a.dupe(u8, field),
                .selector_field = if (selector_field) |s| try a.dupe(u8, s) else null,
            });
            current = ci;
        } else if (std.mem.eql(u8, kind, "required")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            const field = words.next() orelse return badManifest(line_no, bad_line, line);
            const zero_tok = words.next();
            try controls.items[ci].required_fields.append(a, .{
                .field = try a.dupe(u8, field),
                .zero = if (zero_tok) |z| try a.dupe(u8, z) else null,
            });
            current = ci;
        } else if (std.mem.eql(u8, kind, "key-field")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            const field = words.next() orelse return badManifest(line_no, bad_line, line);
            controls.items[ci].key_field = try a.dupe(u8, field);
            current = ci;
        } else if (std.mem.eql(u8, kind, "payload-order")) {
            const sub = words.next() orelse return badManifest(line_no, bad_line, line);
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            const order: PayloadOrder = if (std.mem.eql(u8, sub, "asc")) .asc else if (std.mem.eql(u8, sub, "desc")) .desc else return badManifest(line_no, bad_line, line);
            controls.items[ci].payload_order = order;
            current = ci;
        } else if (std.mem.eql(u8, kind, "order")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            if (controls.items[ci].order == null) controls.items[ci].order = .{};
            var od = &controls.items[ci].order.?;
            while (words.next()) |field| {
                try od.fields.append(a, try a.dupe(u8, field));
            }
            current = ci;
        } else if (std.mem.eql(u8, kind, "virtualization")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            const root_s = words.next() orelse return badManifest(line_no, bad_line, line);
            const layout_s = words.next() orelse return badManifest(line_no, bad_line, line);
            const orientation_s = words.next() orelse return badManifest(line_no, bad_line, line);
            const spacing_s = words.next() orelse return badManifest(line_no, bad_line, line);
            const guard_s = words.next() orelse return badManifest(line_no, bad_line, line);
            if (words.next() != null) return badManifest(line_no, bad_line, line);
            const root: VirtualizationDecl.RootKind = if (std.mem.eql(u8, root_s, "border")) .border else if (std.mem.eql(u8, root_s, "item_container")) .item_container else return badManifest(line_no, bad_line, line);
            const layout: VirtualizationDecl.LayoutKind = if (std.mem.eql(u8, layout_s, "stack")) .stack else return badManifest(line_no, bad_line, line);
            const orientation = std.fmt.parseInt(i32, orientation_s, 10) catch return badManifest(line_no, bad_line, line);
            const spacing = std.fmt.parseInt(i32, spacing_s, 10) catch return badManifest(line_no, bad_line, line);
            const guard = if (std.mem.eql(u8, guard_s, "true")) true else if (std.mem.eql(u8, guard_s, "false")) false else return badManifest(line_no, bad_line, line);
            if (controls.items[ci].virtualization != null) return badManifest(line_no, bad_line, line);
            controls.items[ci].virtualization = .{
                .root_kind = root,
                .layout = layout,
                .orientation = orientation,
                .spacing = spacing,
                .layout_guard = guard,
            };
            current = ci;
        } else if (std.mem.eql(u8, kind, "field-alias")) {
            const short = words.next() orelse return badManifest(line_no, bad_line, line);
            const ci = controlIndex(controls.items, short) orelse return badManifest(line_no, bad_line, line);
            const from = words.next() orelse return badManifest(line_no, bad_line, line);
            const to = words.next() orelse return badManifest(line_no, bad_line, line);
            try controls.items[ci].field_aliases.append(a, .{
                .from = try a.dupe(u8, from),
                .to = try a.dupe(u8, to),
            });
            current = ci;
        } else return badManifest(line_no, bad_line, line);
    }
}

fn ifaceShort(a: std.mem.Allocator, full: []const u8) ![]const u8 {
    return shortName(a, full);
}

fn emitStrategy(s: ChildrenStrategy) []const u8 {
    return switch (s) {
        .none => ".none",
        .single_content => ".single_content",
        .panel => ".panel",
        .named_slots => ".named_slots",
        .items_host => ".items_host",
        .native_items => ".native_items",
    };
}

const spec = @import("shape_spec.zig");

fn specShape(name: []const u8) ValueShape {
    if (std.mem.eql(u8, name, "struct")) return .struct_;
    return std.meta.stringToEnum(ValueShape, name).?;
}

fn payloadOwns(a: std.mem.Allocator, c: ControlDecl, p: *const PropDecl) !bool {
    for (c.payloads.items) |pl| {
        if (pl.slot != p.slot) continue;
        if (std.mem.eql(u8, pl.cfg_field, try snakeIdent(a, p.name))) return true;
    }
    return false;
}

fn emitSetterTable(
    a: std.mem.Allocator,
    w: *std.Io.Writer,
    controls: []const ControlDecl,
    shape: ValueShape,
    fn_name: []const u8,
) !void {
    try w.print("pub fn {s}(index: usize, slot: usize) ?[]const u8 {{\n    return switch (index) {{\n", .{fn_name});
    for (controls, 0..) |c, ci| {
        var has = false;
        for (c.props.items) |p| {
            if (p.shape != shape) continue;
            if (try payloadOwns(a, c, &p)) continue;
            has = true;
            break;
        }
        if (!has) continue;
        try w.print("        {d} => switch (slot) {{\n", .{ci});
        for (c.props.items) |p| {
            if (p.shape != shape) continue;
            if (try payloadOwns(a, c, &p)) continue;
            try w.print("            {d} => \"{s}\",\n", .{ p.slot, p.name });
        }
        try w.writeAll("            else => null,\n        },\n");
    }
    try w.writeAll("        else => null,\n    };\n}\n\n");
}

fn emitPutterTable(
    a: std.mem.Allocator,
    w: *std.Io.Writer,
    controls: []const ControlDecl,
    shape: ValueShape,
    fn_name: []const u8,
    arg_name: []const u8,
    arg_optional: bool,
) !void {
    try w.print("pub fn {s}(obj: *anyopaque, index: usize, slot: usize, {s}: {s}*anyopaque) !void {{\n    switch (index) {{\n", .{ fn_name, arg_name, if (arg_optional) "?" else "" });
    for (controls, 0..) |c, ci| {
        var has = false;
        for (c.props.items) |p| if (p.shape == shape) { has = true; break; };
        if (!has) continue;
        try w.print("        {d} => switch (slot) {{\n", .{ci});
        for (c.props.items) |p| if (p.shape == shape) {
            const iface = if (p.iface) |f| try ifaceShort(a, f) else try std.fmt.allocPrint(a, "I{s}", .{c.zig_short});
            const cap = try upperFirst(a, p.name);
            try w.print("            {d} => try putOn(obj, &gen.IID_{s}, gen.{s}_Vtbl, \"put_{s}\", {s}),\n", .{ p.slot, iface, iface, cap, arg_name });
        };
        try w.writeAll("            else => {},\n        },\n");
    }
    try w.writeAll("        else => {},\n    }\n}\n\n");
}

fn emitSpecTables(
    a: std.mem.Allocator,
    w: *std.Io.Writer,
    controls: []const ControlDecl,
) !void {
    for (spec.defs) |sd| {
        if (sd.bridge == .struct_ or sd.bridge == .bool_box) continue;
        const shape = specShape(sd.name);
        if (sd.setter_fn.len != 0) try emitSetterTable(a, w, controls, shape, sd.setter_fn);
        if (sd.put_fn.len != 0) try emitPutterTable(a, w, controls, shape, sd.put_fn, sd.put_arg, sd.put_arg_optional);
    }
}

fn emit(
    a: std.mem.Allocator,
    out: *std.Io.Writer,
    controls: []const ControlDecl,
    graph_index: *const std.StringHashMapUnmanaged(*const gir.TypeNode),
    style_key_set: *const std.StringHashMapUnmanaged(void),
) Error!void {
    const w = out;
    try w.writeAll(
        \\const std = @import("std");
        \\const abi = @import("zig_winrt").abi;
        \\const gen = @import("zig_winui").gen;
        \\const ir = @import("ir.zig");
        \\const desc = @import("generated_descriptor.zig");
        \\const hstring = @import("zig_winrt").hstring;
        \\const w = @import("win32");
        \\
        \\const core = w.api_ms_win.core_winrt;
        \\const Value = ir.Value;
        \\
        \\
    );

    try w.print("pub const count: usize = {d};\n\n", .{controls.len});

    try w.writeAll("pub const StructKind = enum { thickness, corner_radius, font_weight, color };\n\n");

    try w.writeAll("pub const Desc = struct {\n");
    for (controls, 0..) |c, ci| {
        try w.print("    pub const {s}: usize = {d};\n", .{ try snakeIdent(a, c.zig_short), ci });
    }
    try w.writeAll("};\n\npub const Prop = struct {\n");
    for (controls) |c| {
        if (c.props.items.len == 0 and c.items_prop_slot == null) continue;
        try w.print("    pub const {s} = struct {{\n", .{try snakeIdent(a, c.zig_short)});
        for (c.props.items) |p| {
            try w.print("        pub const {s}: usize = {d};\n", .{ try snakeIdent(a, p.name), p.slot });
        }
        if (c.items_prop_slot) |s| {
            try w.print("        pub const items: usize = {d};\n", .{s});
        }
        try w.writeAll("    };\n");
    }
    try w.writeAll("};\n\npub const ManualOp = struct {\n");
    for (controls) |c| {
        if (c.manual_ops.items.len == 0) continue;
        try w.print("    pub const {s} = struct {{\n", .{try snakeIdent(a, c.zig_short)});
        for (c.manual_ops.items) |op| {
            try w.print("        pub const {s}: usize = {d};\n", .{ op.cfg_field, op.slot });
        }
        try w.writeAll("    };\n");
    }
    try w.writeAll("};\n\n");

    {
        var seen = std.StringHashMapUnmanaged(void).empty;
        defer seen.deinit(a);
        for (controls) |c| {
            for (c.props.items) |p| {
                const full = p.enum_full orelse continue;
                if (seen.contains(full)) continue;
                try seen.put(a, full, {});
                const node = graph_index.get(full) orelse return error.TypeNotFound;
                const members = node.enumMembers orelse &.{};
                const short = try shortName(a, full);
                try w.print("pub const {s} = enum(i32) {{\n", .{short});
                var emitted_values = std.AutoHashMap(i32, void).init(a);
                defer emitted_values.deinit();
                for (members) |v| {
                    if (emitted_values.contains(v.value)) continue;
                    try emitted_values.put(v.value, {});
                    try w.print("    {s} = {d},\n", .{ try snakeIdent(a, v.name), v.value });
                }
                try w.writeAll("};\n\n");
            }
        }
    }

    try w.writeAll("pub fn descriptor(index: usize) desc.Descriptor {\n");
    try w.writeAll("    return switch (index) {\n");
    for (controls, 0..) |c, ci| {
        try w.print("        {d} => .{{ .name = \"{s}\", .target_type = \"{s}\", .prop_count = {d}, .children = {s}, .child_slots = ", .{
            ci, c.zig_short, c.target_type, c.props.items.len, emitStrategy(c.children),
        });
        if (c.child_slots.items.len == 0) {
            try w.writeAll("&.{}, ");
        } else {
            try w.writeAll("&.{ ");
            for (c.child_slots.items) |cs| try w.print("\"{s}\", ", .{cs.name});
            try w.writeAll("}, ");
        }
        if (c.items_prop_slot) |s| {
            try w.print(".items_prop_slot = {d}, ", .{s});
        } else {
            try w.writeAll(".items_prop_slot = null, ");
        }
        const style_key: ?[]const u8 = blk: {
            if (c.default_style_key_override) |k| {
                if (style_key_set.contains(k)) break :blk k;
                std.debug.print("gen-controls: '{s}' explicit style key '{s}' not in generic.xaml; emitting null\n", .{ c.zig_short, k });
                break :blk null;
            }
            if (!c.default_style) break :blk null;
            const k = try std.fmt.allocPrint(a, "Default{s}Style", .{c.zig_short});
            if (style_key_set.contains(k)) break :blk k;
            std.debug.print("gen-controls: '{s}' default style key '{s}' not in generic.xaml; emitting null (docs/23)\n", .{ c.zig_short, k });
            break :blk null;
        };
        if (style_key) |k| {
            try w.print(".default_style_key = \"{s}\", ", .{k});
        } else {
            try w.writeAll(".default_style_key = null, ");
        }
        try w.print(".style_dps = .{{ .fill = {s}, .stroke = {s}, .foreground = {s}, .padding = {s}, .corner_radius = {s}, .border_thickness = {s}, .selection_highlight = {s} }} }},\n", .{
            if (c.style_shape) "true" else "false",
            if (c.style_shape) "true" else "false",
            if (c.style_no_foreground) "false" else "true",
            if (c.style_no_four) "false" else "true",
            if (c.style_no_four) "false" else "true",
            if (c.style_no_four) "false" else "true",
            if (c.style_selection_highlight) "true" else "false",
        });
    }
    try w.writeAll("        else => .{ .name = \"\", .target_type = \"\", .prop_count = 0, .children = .none },\n    };\n}\n\n");

    try w.writeAll("/// Virtualization strategy for a generated descriptor, or null.\n");
    try w.writeAll("/// Hand-written assembler in adapter.zig interprets this DATA (docs/19 §2.5).\n");
    try w.writeAll("pub fn virtualization(index: usize) ?desc.VirtualizationSpec {\n");
    try w.writeAll("    return switch (index) {\n");
    for (controls, 0..) |c, ci| {
        const v = c.virtualization orelse continue;
        try w.print("        {d} => .{{ .root_kind = .{s}, .layout = .{s}, .orientation = {d}, .spacing = {d}, .layout_guard = {s}, .factory_before_items = true }},\n", .{
            ci,
            @tagName(v.root_kind),
            @tagName(v.layout),
            v.orientation,
            v.spacing,
            if (v.layout_guard) "true" else "false",
        });
    }
    try w.writeAll("        else => null,\n    };\n}\n\n");

    try w.writeAll("pub fn create(allocator: std.mem.Allocator, index: usize) !*anyopaque {\n");
    try w.writeAll("    return switch (index) {\n");
    for (controls, 0..) |c, ci| {
        const cshort = try shortName(a, c.full_name);
        if (c.composable) {
            const factory = c.factory_name orelse return error.BadManifest;
            const fshort = try shortName(a, factory);
            try w.print("        {d} => try activateComposable(allocator, gen.class_id_{s}, &gen.IID_{s}, gen.{s}_Vtbl),\n", .{ ci, cshort, fshort, fshort });
        } else {
            try w.print("        {d} => try activateInstance(allocator, gen.class_id_{s}),\n", .{ ci, cshort });
        }
    }
    try w.writeAll("        else => error.UnknownGeneratedControl,\n    };\n}\n\n");

    try w.writeAll("pub fn setProp(obj: *anyopaque, allocator: std.mem.Allocator, index: usize, slot: usize, value: Value) !void {\n");
    var uses_alloc = false;
    for (controls) |c| for (c.props.items) |p| {
        if (!p.manual and (p.shape == .text or p.shape == .content)) uses_alloc = true;
    };
    if (!uses_alloc) try w.writeAll("    _ = allocator; // no prop consumes the allocator\n");
    try w.writeAll("    switch (index) {\n");
    for (controls, 0..) |c, ci| {
        const cshort = try shortName(a, c.full_name);
        try w.print("        {d} => {{\n            switch (slot) {{\n", .{ci});
        for (c.props.items) |p| {
            if (p.manual) continue;
            const cap = try upperFirst(a, p.name);
            const iface = if (p.iface) |f| try ifaceShort(a, f) else try std.fmt.allocPrint(a, "I{s}", .{cshort});
            switch (p.shape) {
                .bool_ => try w.print("                {d} => try putOn(obj, &gen.IID_{s}, gen.{s}_Vtbl, \"put_{s}\", value.flag != 0),\n", .{ p.slot, iface, iface, cap }),
                .number => try w.print("                {d} => try putOn(obj, &gen.IID_{s}, gen.{s}_Vtbl, \"put_{s}\", value.number),\n", .{ p.slot, iface, iface, cap }),
                .flag, .enum_ => try w.print("                {d} => try putOn(obj, &gen.IID_{s}, gen.{s}_Vtbl, \"put_{s}\", value.flag),\n", .{ p.slot, iface, iface, cap }),
                .text => try w.print("                {d} => {{\n                    var hs = try hstring.HString.initUtf8(allocator, value.text);\n                    defer hs.deinit();\n                    try putOn(obj, &gen.IID_{s}, gen.{s}_Vtbl, \"put_{s}\", hs.handle);\n                }},\n", .{ p.slot, iface, iface, cap }),
                .content => try w.print("                {d} => {{\n                    const boxed = try boxString(allocator, value.text);\n                    defer releaseObject(boxed);\n                    try putOn(obj, &gen.IID_{s}, gen.{s}_Vtbl, \"put_{s}\", boxed);\n                }},\n", .{ p.slot, iface, iface, cap }),
                .brush, .struct_, .iref_bool, .items_source, .template, .uri, .command, .font_family, .icon, .icon_source, .element_ref, .selector => unreachable,
            }
        }
        try w.writeAll("                else => return error.UnknownGeneratedProperty,\n            }\n        },\n");
    }
    try w.writeAll("        else => return error.UnknownGeneratedControl,\n    }\n}\n\n");

    try w.writeAll("pub fn setChild(obj: *anyopaque, allocator: std.mem.Allocator, index: usize, slot: usize, child: ?*anyopaque) !void {\n");
    try w.writeAll("    _ = allocator; // child is already a native pointer; no boxing needed\n");
    try w.writeAll("    switch (index) {\n");
    for (controls, 0..) |c, ci| {
        if (c.children != .single_content and c.children != .named_slots) continue;
        if (c.child_slots.items.len == 0) continue;
        try w.print("        {d} => {{\n            switch (slot) {{\n", .{ci});
        for (c.child_slots.items) |cs| {
            const ishort = try ifaceShort(a, cs.iface);
            try w.print("                {d} => try putOn(obj, &gen.IID_{s}, gen.{s}_Vtbl, \"{s}\", child),\n", .{ cs.slot, ishort, ishort, cs.method });
        }
        try w.writeAll("                else => return error.UnknownGeneratedChildSlot,\n            }\n        },\n");
    }
    try w.writeAll("        else => return error.UnknownGeneratedControl,\n    }\n}\n\n");

    try w.writeAll("pub fn themeTargetType(index: usize) []const u8 {\n    return switch (index) {\n");
    for (controls, 0..) |c, ci|
        try w.print("        {d} => \"{s}\",\n", .{ ci, c.target_type });
    try w.writeAll("        else => \"\",\n    };\n}\n\n");

    try w.writeAll("pub const StructSpec = struct { kind: StructKind, setter: *const fn (*anyopaque, Value) anyerror!void };\n");
    try w.writeAll("pub fn structSetter(index: usize, slot: usize) ?StructSpec {\n    return switch (index) {\n");
    for (controls, 0..) |c, ci| {
        var has = false;
        for (c.props.items) |p| if (p.shape == .struct_) { has = true; break; };
        if (!has) continue;
        try w.print("        {d} => switch (slot) {{\n", .{ci});
        for (c.props.items) |p| if (p.shape == .struct_) {
            const kname = @tagName(p.struct_kind.?);
            const fnn = try std.fmt.allocPrint(a, "struct_set_{d}_{d}", .{ ci, p.slot });
            try w.print("            {d} => .{{ .kind = .{s}, .setter = {s} }},\n", .{ p.slot, kname, fnn });
        };
        try w.writeAll("            else => null,\n        },\n");
    }
    try w.writeAll("        else => null,\n    };\n}\n\n");
    for (controls, 0..) |c, ci| for (c.props.items) |p| if (p.shape == .struct_) {
        const iface = if (p.iface) |f| try ifaceShort(a, f) else try std.fmt.allocPrint(a, "I{s}", .{c.zig_short});
        const cap = try upperFirst(a, p.name);
        const fnn = try std.fmt.allocPrint(a, "struct_set_{d}_{d}", .{ ci, p.slot });
        const expr: []const u8 = switch (p.struct_kind.?) {
            .thickness => try std.fmt.allocPrint(a, "gen.Thickness{{ .Left = @floatCast(value.four[0]), .Top = @floatCast(value.four[1]), .Right = @floatCast(value.four[2]), .Bottom = @floatCast(value.four[3]) }}", .{}),
            .corner_radius => try std.fmt.allocPrint(a, "gen.CornerRadius{{ .TopLeft = @floatCast(value.four[0]), .TopRight = @floatCast(value.four[1]), .BottomLeft = @floatCast(value.four[2]), .BottomRight = @floatCast(value.four[3]) }}", .{}),
            .font_weight => "gen.FontWeight{ .Weight = @intCast(value.flag) }",
            .color => "gen.Color{ .A = @intCast((value.color >> 24) & 0xff), .R = @intCast((value.color >> 16) & 0xff), .G = @intCast((value.color >> 8) & 0xff), .B = @intCast(value.color & 0xff) }",
        };
        try w.print("fn {s}(obj: *anyopaque, value: Value) anyerror!void {{\n    try putOn(obj, &gen.IID_{s}, gen.{s}_Vtbl, \"put_{s}\", {s});\n}}\n", .{ fnn, iface, iface, cap, expr });
    };

    try w.writeAll("pub fn putIrefBoolProp(obj: *anyopaque, allocator: std.mem.Allocator, index: usize, slot: usize, value: Value) !bool {\n    switch (index) {\n");
    for (controls, 0..) |c, ci| {
        var has = false;
        for (c.props.items) |p| if (p.shape == .iref_bool) { has = true; break; };
        if (!has) continue;
        try w.print("        {d} => switch (slot) {{\n", .{ci});
        for (c.props.items) |p| if (p.shape == .iref_bool) {
            const iface = if (p.iface) |f| try ifaceShort(a, f) else try std.fmt.allocPrint(a, "I{s}", .{c.zig_short});
            const cap = try upperFirst(a, p.name);
            try w.print("            {d} => {{\n                const b: ?bool = switch (value) {{ .opt_bool => |v| v, .flag => |v| v != 0, else => null }};\n                const boxed: ?*anyopaque = if (b) |v| try boxBool(allocator, v) else null;\n                defer if (boxed) |p| releaseObject(p);\n                try putOn(obj, &gen.IID_{s}, gen.{s}_Vtbl, \"put_{s}\", boxed);\n                return true;\n            }},\n", .{ p.slot, iface, iface, cap });
        };
        try w.writeAll("            else => {},\n        },\n");
    }
    try w.writeAll("        else => {},\n    }\n    return false;\n}\n\n");

    try emitSpecTables(a, w, controls);

    try w.writeAll("pub fn descriptorByName(name: []const u8) ?usize {\n    const names = [_][]const u8{\n");
    for (controls) |c| try w.print("        \"{s}\",\n", .{c.zig_short});
    try w.writeAll("    };\n    for (names, 0..) |n, i| if (std.mem.eql(u8, n, name)) return i;\n    return null;\n}\n\n");

    try w.writeAll(
        \\fn activateInstance(allocator: std.mem.Allocator, class_id: []const u8) !*anyopaque {
        \\    var hs = try hstring.HString.initUtf8(allocator, class_id);
        \\    defer hs.deinit();
        \\    var raw: *w.system.win_rt.IInspectable = undefined;
        \\    try abi.check(core.RoActivateInstance(hs.handle, &raw));
        \\    return @ptrCast(raw);
        \\}
        \\
        \\fn activateComposable(allocator: std.mem.Allocator, class_id: []const u8, factory_iid: *const abi.Guid, comptime FactoryVtbl: type) !*anyopaque {
        \\    var hs = try hstring.HString.initUtf8(allocator, class_id);
        \\    defer hs.deinit();
        \\    var factory_raw: *anyopaque = undefined;
        \\    try abi.check(core.RoGetActivationFactory(hs.handle, factory_iid, &factory_raw));
        \\    var factory = abi.ComPtr(FactoryVtbl).init(factory_raw, abi.currentThreadId());
        \\    defer factory.deinit();
        \\    var inner: ?*anyopaque = null;
        \\    var instance: ?*anyopaque = null;
        \\    try abi.check(factory.vtbl.CreateInstance(factory.ptr, null, @ptrCast(&inner), &instance));
        \\    return instance.?;
        \\}
        \\
        \\fn queryInterface(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type) !abi.ComPtr(Vtbl) {
        \\    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
        \\    var out: *anyopaque = undefined;
        \\    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
        \\    return abi.ComPtr(Vtbl).init(out, abi.currentThreadId());
        \\}
        \\
        \\fn putOn(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type, comptime name: []const u8, arg: anytype) !void {
        \\    var iface = try queryInterface(obj, iid, Vtbl);
        \\    defer iface.deinit();
        \\    const f = @field(iface.vtbl, name);
        \\    try abi.check(f(iface.ptr, arg));
        \\}
        \\
        \\fn releaseObject(ptr: *anyopaque) void {
        \\    const slot: *const *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(ptr));
        \\    const unknown: *const abi.IUnknown_Vtbl = @ptrCast(slot.*);
        \\    _ = unknown.Release(ptr);
        \\}
        \\
        \\const IID_IPropertyValueStatics = abi.Guid.initString("629bdbc8-d932-4ff4-96b9-8d96c5c1e858");
        \\const PropertyValueStaticsVtbl = extern struct {
        \\    base: abi.IInspectable_Vtbl,
        \\    CreateEmpty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        \\    CreateUInt8: *const fn (*anyopaque, u8, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        \\    CreateInt16: *const fn (*anyopaque, i16, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        \\    CreateUInt16: *const fn (*anyopaque, u16, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        \\    CreateInt32: *const fn (*anyopaque, i32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        \\    CreateUInt32: *const fn (*anyopaque, u32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        \\    CreateInt64: *const fn (*anyopaque, i64, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        \\    CreateUInt64: *const fn (*anyopaque, u64, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        \\    CreateSingle: *const fn (*anyopaque, f32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        \\    CreateDouble: *const fn (*anyopaque, f64, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        \\    CreateChar16: *const fn (*anyopaque, u16, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        \\    CreateBoolean: *const fn (*anyopaque, bool, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        \\    CreateString: *const fn (*anyopaque, ?abi.HSTRING, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        \\};
        \\fn boxString(allocator: std.mem.Allocator, s: []const u8) !*anyopaque {
        \\    var cid = try hstring.HString.initUtf8(allocator, "Windows.Foundation.PropertyValue");
        \\    defer cid.deinit();
        \\    var raw: *anyopaque = undefined;
        \\    try abi.check(core.RoGetActivationFactory(cid.handle, &IID_IPropertyValueStatics, &raw));
        \\    var f = abi.ComPtr(PropertyValueStaticsVtbl).init(raw, abi.currentThreadId());
        \\    defer f.deinit();
        \\    var hs = try hstring.HString.initUtf8(allocator, s);
        \\    defer hs.deinit();
        \\    var out: ?*anyopaque = null;
        \\    try abi.check(f.vtbl.CreateString(f.ptr, hs.handle, &out));
        \\    return out.?;
        \\}
        \\fn boxBool(allocator: std.mem.Allocator, v: bool) !*anyopaque {
        \\    var cid = try hstring.HString.initUtf8(allocator, "Windows.Foundation.PropertyValue");
        \\    defer cid.deinit();
        \\    var raw: *anyopaque = undefined;
        \\    try abi.check(core.RoGetActivationFactory(cid.handle, &IID_IPropertyValueStatics, &raw));
        \\    var f = abi.ComPtr(PropertyValueStaticsVtbl).init(raw, abi.currentThreadId());
        \\    defer f.deinit();
        \\    var out: ?*anyopaque = null;
        \\    try abi.check(f.vtbl.CreateBoolean(f.ptr, v, &out));
        \\    return out.?;
        \\}
        \\
    );
}

fn shortName(a: std.mem.Allocator, full: []const u8) ![]const u8 {
    return a.dupe(u8, name_util.shortName(full));
}

pub fn snakeIdent(a: std.mem.Allocator, name: []const u8) ![]const u8 {
    var out = try a.alloc(u8, name.len * 2);
    var n: usize = 0;
    for (name, 0..) |ch, i| {
        if (std.ascii.isUpper(ch)) {
            if (i > 0 and (std.ascii.isLower(name[i - 1]) or std.ascii.isDigit(name[i - 1]) or
                (std.ascii.isUpper(name[i - 1]) and i + 1 < name.len and std.ascii.isLower(name[i + 1]))))
            {
                out[n] = '_';
                n += 1;
            }
            out[n] = std.ascii.toLower(ch);
        } else {
            out[n] = ch;
        }
        n += 1;
    }
    const id = out[0..n];
    if (isZigKeyword(id)) {
        const escaped = try std.fmt.allocPrint(a, "@\"{s}\"", .{id});
        return escaped;
    }
    return a.dupe(u8, id);
}

fn isZigKeyword(id: []const u8) bool {
    const keywords = [_][]const u8{
        "error",    "type",           "return", "if",     "else",        "for",      "while", "switch",
        "const",    "var",            "fn",     "pub",    "and",         "or",       "not",   "test",
        "struct",   "enum",           "union",  "defer",  "errdefer",    "catch",    "try",   "break",
        "continue", "usingnamespace", "align",  "extern", "inline",      "noalias",  "async", "await",
        "suspend",  "resume",         "export", "opaque", "unreachable", "comptime",
    };
    for (keywords) |k| if (std.mem.eql(u8, id, k)) return true;
    return false;
}

fn verifyIfaceMethod(
    graph_index: *const std.StringHashMapUnmanaged(*const gir.TypeNode),
    full: []const u8,
    method: []const u8,
) Error!void {
    const node = graph_index.get(full) orelse {
        std.debug.print("gen-controls: interface '{s}' NOT FOUND in graph\n", .{full});
        return error.TypeNotFound;
    };
    if (!gir.hasMethod(node, method)) {
        std.debug.print("gen-controls: interface '{s}' has no method '{s}'\n", .{ full, method });
        return error.BadManifest;
    }
}

fn verifyVirtualization(graph_index: *const std.StringHashMapUnmanaged(*const gir.TypeNode), c: *const ControlDecl) Error!void {
    const v = c.virtualization orelse return;
    try verifyIfaceMethod(graph_index, "Microsoft.UI.Xaml.Controls.IStackLayoutFactory", "CreateInstance");
    try verifyIfaceMethod(graph_index, "Microsoft.UI.Xaml.Controls.IStackLayout", "put_Orientation");
    try verifyIfaceMethod(graph_index, "Microsoft.UI.Xaml.Controls.IStackLayout", "put_Spacing");
    const target = if (std.mem.indexOf(u8, c.full_name, "ItemsView") != null)
        "Microsoft.UI.Xaml.Controls.IItemsView"
    else if (std.mem.indexOf(u8, c.full_name, "ItemsRepeater") != null)
        "Microsoft.UI.Xaml.Controls.IItemsRepeater"
    else {
        std.debug.print("gen-controls: virtualization on unsupported control '{s}'\n", .{c.full_name});
        return error.BadManifest;
    };
    try verifyIfaceMethod(graph_index, target, "put_Layout");
    try verifyIfaceMethod(graph_index, target, "put_ItemTemplate");
    try verifyIfaceMethod(graph_index, target, "put_ItemsSource");
    _ = v;
}

fn resolveEnumTypesGraph(a: std.mem.Allocator, graph_index: *const std.StringHashMapUnmanaged(*const gir.TypeNode), controls: []ControlDecl) Error!void {
    for (controls) |*c| {
        for (c.props.items) |*p| {
            if (p.shape != .enum_) continue;
            var node: ?*const gir.TypeNode = null;
            if (p.iface) |full| node = graph_index.get(full);
            if (node == null) node = graph_index.get(c.full_name);
            const n = node orelse continue;
            const prop = gir.propertyOn(n, p.iface orelse "", p.name) orelse continue;
            if (prop.returnElem != null and prop.returnElem.? == 17 and prop.typeRef.len != 0) {
                p.enum_full = prop.typeRef;
            }
        }
    }
    _ = a;
}

pub fn main(init: std.process.Init) !void {
    const a = init.arena.allocator();
    const argv = try init.minimal.args.toSlice(a);
    if (argv.len < 5) {
        std.debug.print("usage: zigwinui-reactor-gen-controls <graph.json> <manifest> <out.zig> <version> [xaml|auto] [facts.txt]\n", .{});
        return error.BadArguments;
    }
    const io = init.io;
    const cwd = std.Io.Dir.cwd();

    const xaml_arg: ?[]const u8 = if (argv.len >= 6) argv[5] else null;
    const resolved = sk.resolvePath(a, io, xaml_arg, argv[4]) catch |e| {
        std.debug.print("gen-controls: cannot resolve generic.xaml: {s}\n", .{@errorName(e)});
        return e;
    };
    const xaml_bytes = cwd.readFileAlloc(io, resolved.path, a, .limited(16 << 20)) catch |e| {
        std.debug.print("gen-controls: cannot read generic.xaml '{s}': {s}\n", .{ resolved.path, @errorName(e) });
        return e;
    };
    const style_facts = try sk.parse(a, xaml_bytes);
    const style_key_set = try sk.keySet(a, style_facts);
    std.debug.print("gen-controls: generic.xaml version={s} keys={d} (fact source for default_style_key)\n", .{
        resolved.version, style_facts.len,
    });

    const graph = try gir.load(a, io, cwd, argv[1]);
    try gir.requireVersion(graph, argv[4]);
    const graph_index = try gir.byFull(a, graph);

    const manifest_data = try cwd.readFileAlloc(io, argv[2], a, .limited(1 << 20));
    const controls = if (argv.len >= 7) blk: {
        const facts_data = try cwd.readFileAlloc(io, argv[6], a, .limited(1 << 20));
        break :blk try readManifestLayered(a, facts_data, manifest_data, null);
    } else try readManifest(a, manifest_data);

    for (controls.items) |*c| {
        const node = graph_index.get(c.full_name) orelse {
            std.debug.print("gen-controls: class '{s}' NOT FOUND in graph\n", .{c.full_name});
            return error.TypeNotFound;
        };
        c.composable = node.composable;
        const factory = if (node.factory.len != 0) node.factory else null;
        c.factory_name = factory;
        const activated = node.activatable or node.composable;
        if (!activated and c.activation_override == null) {
            std.debug.print("gen-controls: '{s}' is neither activatable nor composable\n", .{c.full_name});
            return error.BadManifest;
        }
        if (c.activation_override) |comp| c.composable = comp;
        if (c.composable and c.factory_name == null) {
            std.debug.print("gen-controls: composable '{s}' has no factory in graph\n", .{c.full_name});
            return error.BadManifest;
        }

        var check_node: *const gir.TypeNode = node;
        if (node.interfaces.len > 0) {
            if (graph_index.get(node.interfaces[0])) |iface_node| {
                if (std.mem.eql(u8, iface_node.assembly, node.assembly)) check_node = iface_node;
            }
        }

        for (c.props.items) |*p| {
            const getter_name = try std.fmt.allocPrint(a, "get_{s}", .{p.name});
            const setter_name = try std.fmt.allocPrint(a, "put_{s}", .{p.name});
            var verify_node: *const gir.TypeNode = check_node;
            if (p.iface) |full| {
                verify_node = graph_index.get(full) orelse {
                    std.debug.print("gen-controls: prop interface '{s}' NOT FOUND for '{s}.{s}'\n", .{ full, c.full_name, p.name });
                    return error.TypeNotFound;
                };
            } else if (p.shape == .content) {
                verify_node = graph_index.get("Microsoft.UI.Xaml.Controls.IContentControl") orelse return error.TypeNotFound;
            }
            if (!gir.hasMethod(verify_node, getter_name) and !gir.hasMethod(node, getter_name)) {
                std.debug.print("gen-controls: '{s}.{s}' has no getter\n", .{ c.full_name, p.name });
                return error.BadManifest;
            }
            if (!gir.hasMethod(verify_node, setter_name) and !gir.hasMethod(node, setter_name)) {
                std.debug.print("gen-controls: '{s}.{s}' has no setter\n", .{ c.full_name, p.name });
                return error.BadManifest;
            }
            if (!p.manual) {
                var elem: ?u8 = null;
                if (gir.propertyOn(verify_node, p.iface orelse "", p.name)) |pf| elem = pf.returnElem;
                if (elem == null) {
                    if (gir.propertyOn(node, p.iface orelse "", p.name)) |pf| elem = pf.returnElem;
                }
                if (elem) |e| {
                    if (!shapeMatches(p.shape, e)) {
                        std.debug.print("gen-controls: '{s}.{s}' getter elem 0x{x} incompatible with shape {s}\n", .{ c.full_name, p.name, e, @tagName(p.shape) });
                        return error.BadManifest;
                    }
                }
            }
            if (p.shape == .enum_) {
                var pf: ?*const gir.PropertyFact = gir.propertyOn(verify_node, p.iface orelse "", p.name);
                if (pf == null) pf = gir.propertyOn(node, p.iface orelse "", p.name);
                if (pf) |prop| {
                    if (prop.returnElem != null and prop.returnElem.? == 17 and prop.typeRef.len != 0) p.enum_full = prop.typeRef;
                }
            }
        }

        for (c.child_slots.items) |cs| try verifyIfaceMethod(&graph_index, cs.iface, cs.method);
        switch (c.children) {
            .none, .single_content, .named_slots => {},
            .panel => try verifyIfaceMethod(&graph_index, "Microsoft.UI.Xaml.Controls.IPanel", "get_Children"),
            .items_host => {
                try verifyIfaceMethod(&graph_index, "Microsoft.UI.Xaml.Controls.IItemsControl", "put_ItemsSource");
                if (c.items_prop_slot == null) {
                    std.debug.print("gen-controls: items_host '{s}' has no `items` slot\n", .{c.full_name});
                    return error.BadManifest;
                }
            },
            .native_items => {
                if (c.items_prop_slot == null) {
                    std.debug.print("gen-controls: native_items '{s}' has no `items` slot\n", .{c.full_name});
                    return error.BadManifest;
                }
            },
        }

        try verifyVirtualization(&graph_index, c);

        std.debug.print("gen-controls: verified {s}: {s}, {d} props, children={s}\n", .{
            c.full_name, if (c.composable) "composable" else "activatable", c.props.items.len, @tagName(c.children),
        });
    }

    var file = try cwd.createFile(io, argv[3], .{ .truncate = true });
    defer file.close(io);
    var buf: [8192]u8 = undefined;
    var fw = file.writer(io, &buf);
    try emit(a, &fw.interface, controls.items, &graph_index, &style_key_set);
    try fw.interface.flush();
    std.debug.print("gen-controls: wrote {s} ({d} controls)\n", .{ argv[3], controls.items.len });
}

test "readManifest parses default_style and style directives" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const manifest =
        \\control Microsoft.UI.Xaml.Controls.ProgressBar ProgressBar ProgressBar
        \\prop ProgressBar 0 IsIndeterminate bool
        \\control Microsoft.UI.Xaml.Shapes.Line Line Line
        \\control Microsoft.UI.Xaml.Controls.StackPanel StackPanel StackPanel
        \\default_style ProgressBar
        \\style Line shape
        \\style StackPanel no_foreground
        \\style ProgressBar no_four
        \\
    ;
    var controls = try readManifest(a, manifest);
    defer controls.deinit(a);
    try std.testing.expectEqual(@as(usize, 3), controls.items.len);
    try std.testing.expect(controls.items[0].default_style);
    try std.testing.expect(!controls.items[0].style_shape);
    try std.testing.expect(controls.items[0].style_no_four);
    try std.testing.expect(controls.items[1].style_shape);
    try std.testing.expect(!controls.items[1].default_style);
    try std.testing.expect(controls.items[2].style_no_foreground);
}

test "readManifest rejects unknown style shorts and flags" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    try std.testing.expectError(error.BadManifest, readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.ProgressBar ProgressBar ProgressBar
        \\default_style NoSuchControl
        \\
    ));
    try std.testing.expectError(error.BadManifest, readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.ProgressBar ProgressBar ProgressBar
        \\style ProgressBar no_such_flag
        \\
    ));
}

test "readManifestDiag reports the exact offending line" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const manifest =
        \\# header comment
        \\
        \\control Microsoft.UI.Xaml.Controls.ProgressBar ProgressBar ProgressBar
        \\unknown_directive foo bar
        \\
    ;
    var bad_line: usize = 0;
    try std.testing.expectError(error.BadManifest, readManifestDiag(a, manifest, &bad_line));
    try std.testing.expectEqual(@as(usize, 4), bad_line);

    const manifest2 =
        \\control Microsoft.UI.Xaml.Controls.ProgressBar ProgressBar ProgressBar
        \\prop ProgressBar 0
        \\
    ;
    var bad_line2: usize = 0;
    try std.testing.expectError(error.BadManifest, readManifestDiag(a, manifest2, &bad_line2));
    try std.testing.expectEqual(@as(usize, 2), bad_line2);
}

test "emit writes named constants and descriptor metadata" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.ProgressBar ProgressBar ProgressBar
        \\prop ProgressBar 0 IsIndeterminate bool
        \\prop ProgressBar 1 ShowError bool
        \\default_style ProgressBar
        \\
    );
    defer controls.deinit(a);
    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    var empty_index: std.StringHashMapUnmanaged(*const gir.TypeNode) = .empty;
    var keys_present: std.StringHashMapUnmanaged(void) = .empty;
    try keys_present.put(a, "DefaultProgressBarStyle", {});
    try emit(a, &out.writer, controls.items, &empty_index, &keys_present);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const Desc = struct {") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const progress_bar: usize = 0;") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const Prop = struct {") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const show_error: usize = 1;") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".default_style_key = \"DefaultProgressBarStyle\"") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".style_dps = .{") != null);
}

test "manual-op allocates reserved slots and emits named constants" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.RichEditBox RichEditBox RichEditBox
        \\manual-op RichEditBox document_text text
        \\manual-op RichEditBox math_mode flag
        \\
    );
    defer controls.deinit(a);
    try std.testing.expectEqual(manual_op_base, controls.items[0].manual_values.items[0].slot);
    try std.testing.expectEqual(manual_op_base + 1, controls.items[0].manual_values.items[1].slot);

    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    var empty_index: std.StringHashMapUnmanaged(*const gir.TypeNode) = .empty;
    var empty_keys: std.StringHashMapUnmanaged(void) = .empty;
    try emit(a, &out.writer, controls.items, &empty_index, &empty_keys);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const ManualOp = struct {") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const rich_edit_box = struct {") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const document_text: usize = 1048576;") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const math_mode: usize = 1048577;") != null);
}

test "manual-op rejects a duplicate field" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    try std.testing.expectError(error.BadManifest, readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.RichEditBox RichEditBox RichEditBox
        \\manual-op RichEditBox document_text text
        \\manual-op RichEditBox document_text flag
        \\
    ));
}

test "#237: style selection_highlight flag parses and emits into StyleDps" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.RichTextBlock RichTextBlock RichTextBlock
        \\control Microsoft.UI.Xaml.Controls.ProgressBar ProgressBar ProgressBar
        \\style RichTextBlock selection_highlight
        \\
    );
    defer controls.deinit(a);
    try std.testing.expect(controls.items[0].style_selection_highlight);
    try std.testing.expect(!controls.items[1].style_selection_highlight);

    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    var empty_index: std.StringHashMapUnmanaged(*const gir.TypeNode) = .empty;
    var empty_keys: std.StringHashMapUnmanaged(void) = .empty;
    try emit(a, &out.writer, controls.items, &empty_index, &empty_keys);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, ".selection_highlight = true") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".selection_highlight = false") != null);
}

test "emit drops default_style_key absent from generic.xaml (docs/23)" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.NumberBox NumberBox NumberBox
        \\default_style NumberBox
        \\
    );
    defer controls.deinit(a);
    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    var empty_index: std.StringHashMapUnmanaged(*const gir.TypeNode) = .empty;
    var empty_keys: std.StringHashMapUnmanaged(void) = .empty;
    try emit(a, &out.writer, controls.items, &empty_index, &empty_keys);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, ".default_style_key = null") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "DefaultNumberBoxStyle") == null);
}

test "readManifest parses explicit default_style_key override" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.Button Button Button
        \\default_style_key Button DefaultButtonStyle
        \\
    );
    defer controls.deinit(a);
    try std.testing.expect(controls.items[0].default_style);
    try std.testing.expectEqualStrings("DefaultButtonStyle", controls.items[0].default_style_key_override.?);
}

test "readManifest parses virtualization strategy data (docs/19 §2.5)" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.ItemsRepeater ItemsRepeater ItemsRepeater
        \\virtualization ItemsRepeater border stack 0 8 false
        \\
    );
    defer controls.deinit(a);
    const v = controls.items[0].virtualization.?;
    try std.testing.expectEqual(VirtualizationDecl.RootKind.border, v.root_kind);
    try std.testing.expectEqual(VirtualizationDecl.LayoutKind.stack, v.layout);
    try std.testing.expectEqual(@as(i32, 0), v.orientation);
    try std.testing.expectEqual(@as(i32, 8), v.spacing);
    try std.testing.expect(!v.layout_guard);
}

test "readManifest rejects malformed virtualization strategy" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const bad = [_][]const u8{
        \\control Microsoft.UI.Xaml.Controls.ItemsRepeater ItemsRepeater ItemsRepeater
        \\virtualization ItemsRepeater border stack 0 8 maybe
        \\
        ,
        \\control Microsoft.UI.Xaml.Controls.ItemsRepeater ItemsRepeater ItemsRepeater
        \\virtualization ItemsRepeater tree stack 0 8 false
        \\
        ,
        \\control Microsoft.UI.Xaml.Controls.ItemsRepeater ItemsRepeater ItemsRepeater
        \\virtualization ItemsRepeater border stack 0 8
        \\
    };
    for (bad) |m| try std.testing.expectError(error.BadManifest, readManifest(a, m));
}

test "readManifestLayered ignores decision-layer facts and rejects stale decisions" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const facts =
        \\control Microsoft.UI.Xaml.Controls.ProgressBar ProgressBar ProgressBar
        \\prop ProgressBar 0 IsIndeterminate bool
        \\
    ;
    const decisions =
        \\control Microsoft.UI.Xaml.Controls.Border Border Border
        \\manual ProgressBar 0
        \\children ProgressBar none
        \\
    ;
    var controls = try readManifestLayered(a, facts, decisions, null);
    defer controls.deinit(a);
    try std.testing.expectEqual(@as(usize, 1), controls.items.len);
    try std.testing.expectEqualStrings("ProgressBar", controls.items[0].zig_short);
    try std.testing.expectEqual(@as(usize, 1), controls.items[0].props.items.len);
    try std.testing.expect(!controls.items[0].props.items[0].manual);
    try std.testing.expectEqual(ChildrenStrategy.none, controls.items[0].children);

    const stale = "children NoSuchControl none\n";
    try std.testing.expectError(error.BadManifest, readManifestLayered(a, facts, stale, null));
}

test "emit writes the virtualization data table (no ABI assembly)" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.ItemsRepeater ItemsRepeater ItemsRepeater
        \\virtualization ItemsRepeater item_container stack 1 4 true
        \\
    );
    defer controls.deinit(a);
    var out = std.Io.Writer.Allocating.init(a);
    defer out.deinit();
    const empty_index = std.StringHashMapUnmanaged(*const gir.TypeNode).empty;
    const empty_keys = std.StringHashMapUnmanaged(void).empty;
    try emit(a, &out.writer, controls.items, &empty_index, &empty_keys);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "pub fn virtualization(index: usize) ?desc.VirtualizationSpec") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".root_kind = .item_container, .layout = .stack, .orientation = 1, .spacing = 4, .layout_guard = true, .factory_before_items = true") != null);
}

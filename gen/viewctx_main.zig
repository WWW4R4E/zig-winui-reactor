const std = @import("std");

const gir = @import("zigwinui_core").graph_ir;

const cm = @import("controls_main.zig");
const facts = @import("property_facts.zig");
const spec = @import("shape_spec.zig");

const Error = cm.Error || error{ WriteFailed, ManualValueSlotCollision };

fn resolveEnumTypesFromGraph(a: std.mem.Allocator, g: gir.Graph, controls: []cm.ControlDecl) !void {
    const idx = try gir.byFull(a, g);
    for (controls) |*c| {
        for (c.props.items) |*p| {
            if (p.shape != .enum_) continue;
            var node: ?*const gir.TypeNode = null;
            if (p.iface) |full| node = idx.get(full);
            if (node == null) node = idx.get(c.full_name);
            const n = node orelse continue;
            const prop = gir.propertyOn(n, p.iface orelse "", p.name) orelse continue;
            if (prop.returnElem != null and prop.returnElem.? == 17 and prop.typeRef.len != 0) {
                p.enum_full = prop.typeRef;
            }
        }
    }
}

fn lowerFirst(a: std.mem.Allocator, s: []const u8) ![]const u8 {
    const out = try a.dupe(u8, s);
    if (out.len != 0) out[0] = std.ascii.toLower(out[0]);
    return out;
}

fn configName(a: std.mem.Allocator, zig_short: []const u8) ![]const u8 {
    return std.fmt.allocPrint(a, "{s}Config", .{zig_short});
}

fn fieldType(a: std.mem.Allocator, p: *const cm.PropDecl) !struct { text: []const u8, backing: bool } {
    if (spec.fromName(p.shape.name())) |sd| {
        if (sd.config_type.len != 0) return .{ .text = sd.config_type, .backing = false };
    }
    return switch (p.shape) {
        .bool_ => .{ .text = "?bool", .backing = false },
        .number => .{ .text = "?f64", .backing = false },
        .flag => .{ .text = "?i32", .backing = false },
        .text, .content => .{ .text = "?[]const u8", .backing = false },
        .enum_ => if (p.enum_full) |full| .{
            .text = try std.fmt.allocPrint(a, "?gen_ctrl.{s}", .{
                if (std.mem.lastIndexOfScalar(u8, full, '.')) |d| full[d + 1 ..] else full,
            }),
            .backing = true,
        } else .{ .text = "?i32", .backing = false },
        .brush => .{ .text = "?vm.Brush", .backing = false },
        .struct_ => .{ .text = "?vm.Four", .backing = false },
        .iref_bool => .{ .text = "?bool", .backing = false },
        .items_source => .{ .text = "?[]const []const u8", .backing = false },
        .template, .uri => .{ .text = "?[]const u8", .backing = false },
        .command => .{ .text = "?vm.CommandSpec", .backing = false },
        .font_family => .{ .text = "?[]const u8", .backing = false },
        .icon, .icon_source => .{ .text = "?vm.NavIconSpec", .backing = false },
        .element_ref => .{ .text = "?[]const u8", .backing = false },
        .selector => .{ .text = "?vm.SelectorSpec", .backing = false },
    };
}

fn valueExpr(shape: cm.ValueShape) []const u8 {
    if (spec.fromName(shape.name())) |sd| {
        if (sd.value_expr.len != 0) return sd.value_expr;
    }
    return switch (shape) {
        .bool_ => ".{ .flag = if (v) 1 else 0 }",
        .number => ".{ .number = v }",
        .flag => ".{ .flag = v }",
        .text, .content, .template, .uri, .font_family, .element_ref => ".{ .text = v }",
        .command => ".{ .command_object = vm.toIRCommand(ctx.aa(), v) }",
        .icon, .icon_source => ".{ .icon_element = v }",
        .enum_ => ".{ .flag = @backingInt(v) }",
        .brush => "vm.brushValue(v)",
        .struct_ => ".{ .four = v }",
        .iref_bool => ".{ .opt_bool = v }",
        .items_source => ".{ .items = v }",
        .selector => ".{ .selector = vm.toIRSelector(ctx.aa(), v) }",
    };
}

fn wireType(a: std.mem.Allocator, wire: cm.WireKind, enum_short: []const u8) ![]const u8 {
    if (spec.fromName(@tagName(wire))) |sd| {
        if (sd.config_type.len != 0) return sd.config_type;
    }
    return switch (wire) {
        .text => "?[]const u8",
        .opt_bool => "?bool",
        .timespan, .datetime => "?i64",
        .rect => "?[4]f64",
        .color => "?u32",
        .flag => "?i32",
        .enum_ => try std.fmt.allocPrint(a, "?gen_ctrl.{s}", .{enum_short}),
        .container_margin => "?vm.ItemContainerStyleSpec",
        .pip_style => "?vm.PipStyleSpec",
        .brush => "?vm.Brush",
        .four => "?vm.Four",
        .font_weight => "?u16",
        .items_source => "?[]const []const u8",
        .template, .uri => "?[]const u8",
        .command => "?vm.CommandSpec",
        .accelerators => "?[]const ir.KeyboardAcceleratorData",
        .font_family => "?[]const u8",
        .icon, .icon_source => "?vm.NavIconSpec",
        .element_ref => "?[]const u8",
        .selector => "?vm.SelectorSpec",
    };
}

fn wireExpr(wire: cm.WireKind) []const u8 {
    if (spec.fromName(@tagName(wire))) |sd| {
        if (sd.value_expr.len != 0) return sd.value_expr;
    }
    return switch (wire) {
        .text => ".{ .text = v }",
        .opt_bool => ".{ .opt_bool = v }",
        .timespan => ".{ .timespan = v }",
        .datetime => ".{ .datetime = v }",
        .rect => ".{ .rect = v }",
        .color => ".{ .color = v }",
        .flag => ".{ .flag = v }",
        .enum_ => ".{ .flag = @backingInt(v) }",
        .container_margin => ".{ .container_margin = v.margin orelse .{ 0, 0, 0, 0 } }",
        .pip_style => ".{ .pip_style = .{ .width = v.width, .height = v.height, .margin = v.margin, .foreground = v.foreground } }",
        .brush => "vm.brushValue(v)",
        .four => ".{ .four = v }",
        .font_weight => ".{ .flag = @intCast(v) }",
        .items_source => ".{ .items = v }",
        .template, .uri => ".{ .text = v }",
        .command => ".{ .command_object = vm.toIRCommand(ctx.aa(), v) }",
        .accelerators => ".{ .command_accelerators = v }",
        .font_family => ".{ .text = v }",
        .icon, .icon_source => ".{ .icon_element = v }",
        .element_ref => ".{ .text = v }",
        .selector => ".{ .selector = vm.toIRSelector(ctx.aa(), v) }",
    };
}

fn manualValueFor(c: cm.ControlDecl, slot: usize) ?cm.ManualValueDecl {
    for (c.manual_values.items) |mv| if (mv.slot == slot) return mv;
    return null;
}

fn payloadType(kind: cm.PayloadKind) []const u8 {
    return switch (kind) {
        .items_str, .keyed_items, .nav_items => "[]const []const u8",
        .menu_items => "[]const vm.MenuItemSpec",
        .cell_builder => "?vm.CellBuilder",
        .views => "[]const View",
        .tree_nodes => "[]const ir.TreeNodeSpec",
        .text => "?[]const u8",
    };
}

fn payloadDefault(kind: cm.PayloadKind) []const u8 {
    return switch (kind) {
        .cell_builder, .text => " = null",
        else => " = &.{}",
    };
}

fn fieldTypeForEntry(a: std.mem.Allocator, c: cm.ControlDecl, e: anytype) ![]const u8 {
    for (c.props.items) |*p| {
        if (std.mem.eql(u8, cfgFieldName(c, try cm.snakeIdent(a, p.name)), e.field) and !p.manual) {
            return (try fieldType(a, p)).text;
        }
    }
    for (c.manual_values.items) |mv| {
        if (std.mem.eql(u8, mv.cfg_field, e.field)) return wireType(a, mv.wire, enumShortForSlot(c, mv.slot));
    }
    return "?[]const u8";
}

const PropEntry = struct {
    field: []const u8,
    slot_expr: []const u8,
    expr: []const u8,
    slot_num: usize = 0,
    zero: ?[]const u8 = null,
    is_payload: bool = false,
    payload_kind: cm.PayloadKind = .items_str,
    payload_slot: usize = 0,
    selector_field: ?[]const u8 = null,
};

fn isRequired(c: cm.ControlDecl, field: []const u8) bool {
    for (c.required_fields.items) |r| if (std.mem.eql(u8, r.field, field)) return true;
    return false;
}

fn requiredZero(c: cm.ControlDecl, field: []const u8) ?[]const u8 {
    for (c.required_fields.items) |r| if (std.mem.eql(u8, r.field, field)) return r.zero;
    return null;
}

fn fieldInEntries(entries: []const PropEntry, field: []const u8) bool {
    for (entries) |e| if (std.mem.eql(u8, e.field, field)) return true;
    return false;
}

fn enumShortForSlot(c: cm.ControlDecl, slot: usize) []const u8 {
    for (c.props.items) |*p| {
        if (p.slot == slot and p.shape == .enum_ and p.enum_full != null) {
            const full = p.enum_full.?;
            return if (std.mem.lastIndexOfScalar(u8, full, '.')) |d| full[d + 1 ..] else full;
        }
    }
    return "";
}

fn cfgFieldName(c: cm.ControlDecl, prop_snake: []const u8) []const u8 {
    for (c.field_aliases.items) |al| if (std.mem.eql(u8, al.from, prop_snake)) return al.to;
    return prop_snake;
}

fn zeroForShape(a: std.mem.Allocator, p: *const cm.PropDecl, explicit: ?[]const u8) ![]const u8 {
    if (explicit) |z| return z;
    if (spec.fromName(p.shape.name())) |sd| {
        if (sd.zero_shape.len != 0) return sd.zero_shape;
    }
    return switch (p.shape) {
        .bool_ => "false",
        .number => "0",
        .flag => "0",
        .text, .content => "\"\"",
        .brush, .struct_, .iref_bool, .items_source, .template, .uri, .command, .font_family, .icon, .icon_source, .element_ref, .selector => "null",
        .enum_ => if (p.enum_full) |full|
            try std.fmt.allocPrint(a, "@as(gen_ctrl.{s}, @enumFromInt(0))", .{
                if (std.mem.lastIndexOfScalar(u8, full, '.')) |d| full[d + 1 ..] else full,
            })
        else
            "0",
    };
}

fn zeroForWire(a: std.mem.Allocator, wire: cm.WireKind, enum_short: []const u8) ![]const u8 {
    if (spec.fromName(@tagName(wire))) |sd| {
        if (sd.zero_wire.len != 0) return sd.zero_wire;
    }
    return switch (wire) {
        .text => "\"\"",
        .opt_bool => "null",
        .timespan, .datetime => "0",
        .rect => ".{ 0, 0, 0, 0 }",
        .color => "0",
        .flag => "0",
        .enum_ => try std.fmt.allocPrint(a, "@as(gen_ctrl.{s}, @enumFromInt(0))", .{enum_short}),
        .container_margin => "null",
        .pip_style => "null",
        .brush, .items_source, .template, .uri, .command, .accelerators, .font_family, .icon, .icon_source, .element_ref, .selector => "null",
        .four => ".{ 0, 0, 0, 0 }",
        .font_weight => "0",
    };
}

fn childParamName(
    a: std.mem.Allocator,
    slot_name: []const u8,
    reserved: *const std.StringHashMapUnmanaged(void),
) ![]const u8 {
    const snake = try cm.snakeIdent(a, slot_name);
    if (reserved.contains(snake)) return try std.fmt.allocPrint(a, "child_{s}", .{snake});
    return snake;
}

fn helperNames(a: std.mem.Allocator, controls: []const cm.ControlDecl) !std.StringHashMapUnmanaged(void) {
    var set: std.StringHashMapUnmanaged(void) = .empty;
    for (controls) |c| try set.put(a, try lowerFirst(a, c.zig_short), {});
    return set;
}

fn lessThanAsc(_: void, lhs: PropEntry, rhs: PropEntry) bool {
    return lhs.slot_num < rhs.slot_num;
}

fn lessThanDesc(_: void, lhs: PropEntry, rhs: PropEntry) bool {
    return lhs.slot_num > rhs.slot_num;
}

fn buildCuratedEntries(a: std.mem.Allocator, c: cm.ControlDecl) !std.ArrayListUnmanaged(PropEntry) {
    var entries: std.ArrayListUnmanaged(PropEntry) = .empty;
    const ctrl_id = try cm.snakeIdent(a, c.zig_short);
    for (c.props.items) |*p| {
        if (!p.manual) {
            const prop_snake = try cm.snakeIdent(a, p.name);
            const field = cfgFieldName(c, prop_snake);
            const slot_expr = try std.fmt.allocPrint(a, "gen_ctrl.Prop.{s}.{s}", .{ ctrl_id, prop_snake });
            try entries.append(a, .{
                .field = field,
                .slot_expr = slot_expr,
                .expr = valueExpr(p.shape),
                .slot_num = p.slot,
                .zero = if (isRequired(c, field)) try zeroForShape(a, p, requiredZero(c, field)) else null,
            });
        } else if (manualValueFor(c, p.slot)) |mv| {
            const slot_expr = try std.fmt.allocPrint(a, "gen_ctrl.Prop.{s}.{s}", .{ ctrl_id, try cm.snakeIdent(a, p.name) });
            try entries.append(a, .{
                .field = mv.cfg_field,
                .slot_expr = slot_expr,
                .expr = wireExpr(mv.wire),
                .slot_num = p.slot,
                .zero = if (isRequired(c, mv.cfg_field)) (requiredZero(c, mv.cfg_field) orelse try zeroForWire(a, mv.wire, enumShortForSlot(c, mv.slot))) else null,
            });
        }
    }
    for (c.manual_values.items) |mv| {
        var found = false;
        for (c.props.items) |*p| if (p.slot == mv.slot) {
            if (!p.manual) {
                std.debug.print("viewctx: {s}.{s} manual-value slot {d} collides with non-manual prop {s}\n", .{ c.zig_short, mv.cfg_field, mv.slot, p.name });
                return error.ManualValueSlotCollision;
            }
            found = true;
            break;
        };
        if (!found) {
            const slot_expr = try std.fmt.allocPrint(a, "{d}", .{mv.slot});
            try entries.append(a, .{
                .field = mv.cfg_field,
                .slot_expr = slot_expr,
                .expr = wireExpr(mv.wire),
                .slot_num = mv.slot,
                .zero = if (isRequired(c, mv.cfg_field)) (requiredZero(c, mv.cfg_field) orelse try zeroForWire(a, mv.wire, enumShortForSlot(c, mv.slot))) else null,
            });
        }
    }
    for (c.payloads.items) |pl| {
        const slot_expr = try std.fmt.allocPrint(a, "{d}", .{pl.slot});
        try entries.append(a, .{
            .field = pl.cfg_field,
            .slot_expr = slot_expr,
            .expr = "",
            .slot_num = pl.slot,
            .is_payload = true,
            .payload_kind = pl.kind,
            .payload_slot = pl.slot,
            .selector_field = pl.selector_field,
            .zero = if (pl.kind == .cell_builder or pl.kind == .text) null else if (isRequired(c, pl.cfg_field)) (requiredZero(c, pl.cfg_field) orelse "") else null,
        });
    }
    if (c.payloads.items.len > 0) {
        var deduped: std.ArrayListUnmanaged(PropEntry) = .empty;
        for (entries.items) |e| {
            var shadowed = false;
            if (!e.is_payload) {
                for (c.payloads.items) |pl| if (pl.slot == e.slot_num and std.mem.eql(u8, pl.cfg_field, e.field)) {
                    shadowed = true;
                    break;
                };
            }
            if (!shadowed) try deduped.append(a, e);
        }
        entries = deduped;
    }
    if (c.order) |ord| {
        var ordered: std.ArrayListUnmanaged(PropEntry) = .empty;
        for (ord.fields.items) |f| {
            for (entries.items) |e| if (std.mem.eql(u8, e.field, f)) {
                try ordered.append(a, e);
                break;
            };
        }
        for (entries.items) |e| {
            var named = false;
            for (ord.fields.items) |f| if (std.mem.eql(u8, e.field, f)) {
                named = true;
                break;
            };
            if (!named) try ordered.append(a, e);
        }
        entries = ordered;
    } else if (c.payload_order) |order| {
        if (order == .asc) {
            std.mem.sort(PropEntry, entries.items, {}, lessThanAsc);
        } else {
            std.mem.sort(PropEntry, entries.items, {}, lessThanDesc);
        }
    }
    return entries;
}

fn emitCuratedConfigFields(w: *std.Io.Writer, a: std.mem.Allocator, c: cm.ControlDecl, entries: []const PropEntry) !void {
    if (c.key_field) |f| {
        if (!isRequired(c, f) and !fieldInEntries(entries, f)) {
            try w.print("    {s}: vm.Key = null,\n", .{f});
        }
    }
    for (entries) |e| {
        if (e.is_payload) {
            try w.print("    {s}: {s}{s},\n", .{ e.field, payloadType(e.payload_kind), payloadDefault(e.payload_kind) });
            if (e.selector_field) |sf| {
                try w.print("    {s}: ?vm.KeySelector = null,\n", .{sf});
            }
        } else {
            const ty = try fieldTypeForEntry(a, c, e);
            try w.print("    {s}: {s} = null,\n", .{ e.field, ty });
        }
    }
    for (c.events.items) |ev| {
        const ty = if (ev.from == .click) "?factories.Click" else "?vm.Action";
        try w.print("    {s}: {s} = null,\n", .{ ev.cfg_field, ty });
    }
}

fn emit(w: *std.Io.Writer, a: std.mem.Allocator, controls: []const cm.ControlDecl) Error!void {
    try w.writeAll(
        \\//! Generated typed ctx helpers — PURELY ADDITIVE (docs/16 §4/§7).
        \\//! Generated by `zig build gen-viewctx` from `gen/controls.txt`; do not edit.
        \\//! Regenerate with: zig build gen-viewctx
        \\//!
        \\//! Pure functions taking a ViewCtx-like `ctx`; `component.zig` forwards
        \\//! `ctx.<name>(...)` to these via one-line methods.
        \\
        \\const std = @import("std");
        \\const ir = @import("ir.zig");
        \\const vm = @import("view.zig");
        \\const gen_ctrl = @import("generated_controls.zig");
        \\const factories = @import("factories.zig");
        \\
        \\const View = vm.View;
        \\
    );

    const reserved = try helperNames(a, controls);
    for (controls) |c| {
        if (c.manual_control) continue;
        const fn_name = try lowerFirst(a, c.zig_short);
        const cfg_name = try configName(a, c.zig_short);
        const ctrl_id = try cm.snakeIdent(a, c.zig_short);

        const entries = try buildCuratedEntries(a, c);

        try w.print("pub const {s} = struct {{\n", .{cfg_name});
        try emitCuratedConfigFields(w, a, c, entries.items);
        try w.writeAll("};\n\n");

        try w.print("pub fn {s}(ctx: anytype", .{fn_name});
        switch (c.children) {
            .none => {},
            .single_content => try w.writeAll(", content: View"),
            .panel => try w.writeAll(", children: anytype"),
            .named_slots => for (c.child_slots.items) |cs| {
                try w.print(", {s}: View", .{try childParamName(a, cs.name, &reserved)});
            },
            .items_host, .native_items => {},
        }
        try w.print(", cfg: {s}) View {{\n", .{cfg_name});

        if (entries.items.len == 0) {
            try w.writeAll("    _ = cfg;\n    const p = [_]ir.GeneratedProp{};\n    const n: usize = 0;\n");
        } else {
            try w.print("    var p: [{d}]ir.GeneratedProp = undefined;\n    var n: usize = 0;\n", .{entries.items.len});
            for (entries.items) |e| {
                if (e.is_payload) {
                    const guarded = e.payload_kind == .cell_builder or e.payload_kind == .text;
                    if (guarded) {
                        try w.print("    if (cfg.{s}) |v| {{\n", .{e.field});
                    } else {
                        try w.writeAll("    {\n        const v = cfg.");
                        try w.writeAll(e.field);
                        try w.writeAll(";\n");
                    }
                    try w.writeAll("        const pv: ir.Value = ");
                    switch (e.payload_kind) {
                        .items_str => try w.writeAll(".{ .items = ctx.listStr(v) }"),
                        .keyed_items => if (e.selector_field) |sf|
                            try w.print("ctx.keyedItemsValue(v, cfg.{s})", .{sf})
                        else
                            try w.writeAll("ctx.keyedItemsValue(v, null)"),
                        .nav_items => try w.writeAll(".{ .nav_items = ctx.aa().dupe(ir.NavItem, v) catch &.{} }"),
                        .menu_items => {
                            try w.writeAll("blk: {\n            var specs: []ir.MenuItemSpec = ctx.aa().alloc(ir.MenuItemSpec, v.len) catch &.{};\n            for (v, 0..) |it, i| specs[i] = vm.toIRMenuItem(ctx.aa(), it);\n            break :blk .{ .menu_items = specs };\n        }");
                        },
                        .cell_builder => try w.writeAll(".{ .cell_builder = v.erase() }"),
                        .tree_nodes => try w.writeAll(".{ .tree_nodes = ctx.treeNodes(v) }"),
                        .text => try w.writeAll(".{ .str = v }"),
                        .views => try w.writeAll(".{ .text = \"\" }"),
                    }
                    try w.print(";\n        p[n] = .{{ .slot = {s}, .value = pv }};\n        n += 1;\n    }}\n", .{e.slot_expr});
                } else if (e.zero) |zero| {
                    try w.print("    {{\n        const v = cfg.{s} orelse {s};\n        p[n] = .{{ .slot = {s}, .value = {s} }};\n        n += 1;\n    }}\n", .{
                        e.field, zero, e.slot_expr, e.expr,
                    });
                } else {
                    try w.print("    if (cfg.{s}) |v| {{\n        p[n] = .{{ .slot = {s}, .value = {s} }};\n        n += 1;\n    }}\n", .{
                        e.field, e.slot_expr, e.expr,
                    });
                }
            }
        }

        switch (c.children) {
            .none => try w.writeAll("    const kids: []const vm.GeneratedChild = &.{};\n"),
            .single_content => try w.writeAll("    const kids: []const vm.GeneratedChild = &.{.{ .slot = 0, .view = ctx.child(content) }};\n"),
            .panel => try w.writeAll("    const kids: []const vm.GeneratedChild = &.{.{ .slot = 0, .views = ctx.asChildren(children) }};\n"),
            .named_slots => {
                try w.print("    var kids_buf: [{d}]vm.GeneratedChild = undefined;\n    var kn: usize = 0;\n", .{c.child_slots.items.len});
                for (c.child_slots.items) |cs| {
                    const field = try childParamName(a, cs.name, &reserved);
                    try w.print("    kids_buf[kn] = .{{ .slot = {d}, .view = ctx.child({s}) }}; kn += 1;\n", .{ cs.slot, field });
                }
                try w.writeAll("    const kids = kids_buf[0..kn];\n");
            },
            .items_host, .native_items => try w.writeAll("    const kids: []const vm.GeneratedChild = &.{};\n"),
        }

        const key_expr = if (c.key_field) |f| try std.fmt.allocPrint(a, "cfg.{s}", .{f}) else "null";
        const has_events = c.events.items.len != 0;
        if (has_events) {
            try w.print("    var v = ctx.generatedNode({s}, gen_ctrl.Desc.{s}, p[0..n], kids);\n", .{ key_expr, ctrl_id });
            try w.print("    var evs: [{d}]View.GeneratedEvent = undefined;\n    var en: usize = 0;\n", .{c.events.items.len});
            for (c.events.items) |ev| {
                if (ev.from == .click) {
                    try w.print("    if (cfg.{s}) |b| {{\n        if (b.action) |act| {{\n            evs[en] = .{{ .event = .{s}, .action = act }};\n            en += 1;\n        }}\n    }}\n", .{
                        ev.cfg_field, ev.event_id,
                    });
                } else {
                    try w.print("    if (cfg.{s}) |b| {{\n        evs[en] = .{{ .event = .{s}, .action = b }};\n        en += 1;\n    }}\n", .{
                        ev.cfg_field, ev.event_id,
                    });
                }
            }
            try w.writeAll("    v = ctx.withEvents(v, evs[0..en]);\n    return v;\n}\n\n");
        } else {
            try w.print("    return ctx.generatedNode({s}, gen_ctrl.Desc.{s}, p[0..n], kids);\n}}\n\n", .{ key_expr, ctrl_id });
        }
    }

    try w.writeAll("// === ViewCtx forwarders (paste into the marked region in component.zig) ===\n");
    for (controls) |c| {
        if (c.manual_control) continue;
        const fn_name = try lowerFirst(a, c.zig_short);
        const cfg_name = try configName(a, c.zig_short);
        try w.print("// pub fn {s}(self: *Self, [children..., ]cfg: {s}) View {{ return gen_viewctx.{s}(self, [children..., ]cfg); }}\n", .{ fn_name, cfg_name, fn_name });
    }
}

pub fn emitConfigAliases(
    w: *std.Io.Writer,
    a: std.mem.Allocator,
    controls: []const cm.ControlDecl,
) !void {
    try w.writeAll("// @gen-viewctx-aliases-begin — generated by `zig build gen-viewctx`; DO NOT EDIT\n");
    for (controls) |c| {
        if (c.manual_control) continue;
        const cfg_name = try configName(a, c.zig_short);
        try w.print("pub const {s} = gen_viewctx_full.{s};\n", .{ cfg_name, cfg_name });
    }
    try w.writeAll("// @gen-viewctx-aliases-end\n");
}

const DateTimeDefault = struct {
    language: bool = false,
    gregorian: bool = false,
    gregorian_comment: bool = false,
};

fn dateTimeDefault(zig_short: []const u8) DateTimeDefault {
    if (std.mem.eql(u8, zig_short, "CalendarDatePicker")) return .{ .language = true, .gregorian = true, .gregorian_comment = true };
    if (std.mem.eql(u8, zig_short, "DatePicker")) return .{ .language = true, .gregorian = true };
    if (std.mem.eql(u8, zig_short, "CalendarView")) return .{ .language = true };
    if (std.mem.eql(u8, zig_short, "TimePicker")) return .{ .language = true };
    return .{};
}

pub fn emitForwarderMethods(
    w: *std.Io.Writer,
    a: std.mem.Allocator,
    controls: []const cm.ControlDecl,
    skip: []const []const u8,
) !void {
    try w.writeAll("        // @gen-viewctx-methods-begin — generated by `zig build gen-viewctx`; DO NOT EDIT\n        const gen_viewctx_glue = @import(\"generated_viewctx_glue.zig\");\n");
    const reserved = try helperNames(a, controls);
    for (controls) |c| {
        if (c.manual_control) continue;
        var skipped = false;
        for (skip) |s| if (std.mem.eql(u8, s, c.zig_short)) {
            skipped = true;
            break;
        };
        if (skipped) continue;
        const fn_name = try lowerFirst(a, c.zig_short);
        const cfg_name = try configName(a, c.zig_short);
        try w.print("        pub fn {s}(self: *Self", .{fn_name});
        var kids: std.ArrayListUnmanaged([]const u8) = .empty;
        switch (c.children) {
            .none => {},
            .single_content => {
                try w.writeAll(", content: View");
                try kids.append(a, "content");
            },
            .panel => {
                try w.writeAll(", children: anytype");
                try kids.append(a, "children");
            },
            .named_slots => for (c.child_slots.items) |cs| {
                const nm = try childParamName(a, cs.name, &reserved);
                try w.print(", {s}: View", .{nm});
                try kids.append(a, nm);
            },
            .items_host, .native_items => {},
        }
        try w.print(", cfg: {s}) View {{\n", .{cfg_name});
        const dt = dateTimeDefault(c.zig_short);
        if (dt.language) {
            try w.writeAll("            var c = cfg;\n");
            try w.writeAll("            if (c.language == null) c.language = self.dateTimeLanguage();\n");
            if (dt.gregorian_comment) {
                try w.writeAll("            // Gregorian by default: without it a zh-CN system renders the\n            // lunar calendar's oversized-circle placeholder (date-time skill).\n");
            }
            if (dt.gregorian) {
                try w.writeAll("            if (c.calendar_identifier == null) c.calendar_identifier = \"GregorianCalendar\";\n");
            }
        }
        try w.print("            return gen_viewctx_glue.{s}(self", .{fn_name});
        for (kids.items) |k| try w.print(", {s}", .{k});
        try w.writeAll(if (dt.language) ", c); }\n" else ", cfg); }\n");
    }
    try w.writeAll("        // @gen-viewctx-methods-end\n");
}

pub fn emitGlue(
    w: *std.Io.Writer,
    a: std.mem.Allocator,
    controls: []const cm.ControlDecl,
) !void {
    try w.writeAll(
        \\//! DO NOT EDIT — generated by `zig build gen-viewctx --glue-out=...`
        \\//! Stable forwarder glue: component.zig's `ctx.<name>` wrappers call here;
        \\//! the real body bridges into the full Config artifact (`<name>_full`).
        \\const vm = @import("view.zig");
        \\const gen_viewctx_full = @import("generated_viewctx_full.zig");
        \\const View = vm.View;
        \\
        \\
    );
    const reserved = try helperNames(a, controls);
    for (controls) |c| {
        if (c.manual_control) continue;
        const fn_name = try lowerFirst(a, c.zig_short);
        const cfg_name = try configName(a, c.zig_short);
        try w.print("pub fn {s}(ctx: anytype", .{fn_name});
        var kids: std.ArrayListUnmanaged([]const u8) = .empty;
        switch (c.children) {
            .none => {},
            .single_content => {
                try w.writeAll(", content: View");
                try kids.append(a, "content");
            },
            .panel => {
                try w.writeAll(", children: anytype");
                try kids.append(a, "children");
            },
            .named_slots => for (c.child_slots.items) |cs| {
                const nm = try childParamName(a, cs.name, &reserved);
                try w.print(", {s}: View", .{nm});
                try kids.append(a, nm);
            },
            .items_host, .native_items => {},
        }
        try w.print(", cfg: gen_viewctx_full.{s}) View {{\n", .{cfg_name});
        try w.print("    return gen_viewctx_full.{s}_full(ctx", .{fn_name});
        for (kids.items) |k| try w.print(", {s}", .{k});
        try w.writeAll(", cfg);\n}\n\n");
    }
}

fn fullFieldType(
    a: std.mem.Allocator,
    name: []const u8,
    shape: facts.Shape,
    type_ref: []const u8,
    index: *const std.StringHashMapUnmanaged(*const gir.TypeNode),
    projected_enums: *const std.StringHashMapUnmanaged(void),
) ![]const u8 {
    if (shape == .manual and isBrushStyleField(name)) return "?vm.Brush";
    return switch (shape) {
        .bool_ => "?bool",
        .number => "?f64",
        .flag => "?i32",
        .text, .content => "?[]const u8",
        .brush => "?vm.Brush",
        .struct_ => "?vm.Four",
        .iref_bool => "?bool",
        .items_source => "?[]const []const u8",
        .template => "?[]const u8",
        .manual => "?[]const u8",         .enum_ => blk: {
            if (type_ref.len != 0) {
                if (index.get(type_ref)) |vh| {
                    if (vh.enumMembers != null) {
                        const short = if (std.mem.lastIndexOfScalar(u8, type_ref, '.')) |d| type_ref[d + 1 ..] else type_ref;
                        if (projected_enums.contains(short))
                            break :blk try std.fmt.allocPrint(a, "?gen_ctrl.{s}", .{short});
                    }
                }
            }
            break :blk "?i32";         },
    };
}

const style_fields = [_][]const u8{
    "width",                        "height",                    "opacity",                  "font_size",                      "font_weight",                      "font_style",                "font_stretch",
    "background",                   "foreground",                "pane_background",          "fill",                           "stroke",                           "margin",                    "padding",
    "corner_radius",                "border_thickness",          "margin_ref",               "padding_ref",                    "corner_radius_ref",                "border_thickness_ref",      "apply_style",
    "visibility",                   "h_align",                   "v_align",                  "min_width",                      "max_width",                        "min_height",                "max_height",
    "flow_direction",               "requested_theme",           "focus_visual_margin",      "focus_visual_primary_thickness", "focus_visual_secondary_thickness", "allow_drop",                "is_hit_test_visible",
    "is_tap_enabled",               "is_double_tap_enabled",     "is_right_tap_enabled",     "is_holding_enabled",             "use_layout_rounding",              "is_enabled",                "is_tab_stop",
    "tab_index",                    "character_spacing",         "border_brush",             "horizontal_content_alignment",   "vertical_content_alignment",       "background_sizing",         "is_text_scale_factor_enabled",
    "text_alignment",               "text_wrapping",             "line_height",              "max_lines",                      "line_stacking_strategy",           "text_trimming",             "text_reading_order",
    "optical_margin_alignment",     "is_text_selection_enabled", "is_color_font_enabled",    "text_decorations",               "text_line_bounds",                 "selection_highlight_color", "focus_visual_primary_brush",
    "focus_visual_secondary_brush", "composite_mode",            "high_contrast_adjustment", "use_system_focus_visuals",       "rotation",                         "rasterization_scale",       "allow_focus_on_interaction",
    "allow_focus_when_disabled",    "element_sound_mode",        "requires_pointer",         "font_family",                    "language",                         "render_transform",          "clip",
    "is_checked",                   "is_three_state",            "is_on",                    "group_name",                     "value",                            "minimum",                   "maximum",
    "tick_frequency",               "step_frequency",            "small_change",             "snaps_to",                       "slider_orientation",               "tick_placement",            "is_indeterminate",
    "is_active",                    "placeholder_text",          "is_read_only",             "grid_row",                       "grid_column",                      "grid_row_span",             "grid_column_span",
    "canvas_left",                  "canvas_top",                "canvas_z_index",           "scroll_horizontal_bar",          "scroll_vertical_bar",              "selected_index",            "image_source",
    "image_source_ref",             "image_stretch",             "tool_tip",                 "full_description",               "heading_level",                    "automation_name",
};

const style_enum_fields = [_][]const u8{
    "font_style",             "font_stretch",                 "visibility",                 "h_align",                  "v_align",          "flow_direction",
    "requested_theme",        "horizontal_content_alignment", "vertical_content_alignment", "background_sizing",        "text_alignment",   "text_wrapping",
    "line_stacking_strategy", "text_trimming",                "text_reading_order",         "optical_margin_alignment", "text_decorations", "text_line_bounds",
    "composite_mode",         "high_contrast_adjustment",     "element_sound_mode",         "requires_pointer",         "is_checked",       "slider_orientation",
    "tick_placement",         "scroll_horizontal_bar",        "scroll_vertical_bar",        "image_stretch",
};

fn isStyleEnumField(name: []const u8) bool {
    for (style_enum_fields) |f| if (std.mem.eql(u8, f, name)) return true;
    return false;
}

fn isStyleField(name: []const u8) bool {
    for (style_fields) |f| if (std.mem.eql(u8, f, name)) return true;
    return false;
}

const brush_style_fields = [_][]const u8{
    "background",
    "foreground",
    "pane_background",
    "fill",
    "stroke",
    "border_brush",
    "selection_highlight_color",
    "focus_visual_primary_brush",
    "focus_visual_secondary_brush",
};

fn isBrushStyleField(name: []const u8) bool {
    for (brush_style_fields) |f| if (std.mem.eql(u8, f, name)) return true;
    return false;
}

fn controlForShort(controls: []const cm.ControlDecl, a: std.mem.Allocator, short: []const u8) ?cm.ControlDecl {
    const id = cm.snakeIdent(a, short) catch return null;
    for (controls) |c| {
        const cid = cm.snakeIdent(a, c.zig_short) catch continue;
        if (std.mem.eql(u8, id, cid)) return c;
    }
    return null;
}

fn propSlotForField(c: cm.ControlDecl, a: std.mem.Allocator, field: []const u8) ?usize {
    for (c.props.items) |*p| {
        const snake = cm.snakeIdent(a, p.name) catch continue;
        if (std.mem.eql(u8, snake, field)) return p.slot;
    }
    return null;
}

const FullTarget = struct {
    full: []const u8,
    short: []const u8,
};

fn resolveFullTargets(
    a: std.mem.Allocator,
    graph: gir.Graph,
    index: *const std.StringHashMapUnmanaged(*const gir.TypeNode),
    class_names: []const []const u8,
) ![]FullTarget {
    var targets: std.ArrayListUnmanaged(FullTarget) = .empty;
    for (class_names) |q| {
        var node: ?*const gir.TypeNode = index.get(q);
        if (node == null) {
            for (graph.types) |*t| {
                const short = if (std.mem.lastIndexOfScalar(u8, t.full, '.')) |p| t.full[p + 1 ..] else t.full;
                if (std.mem.eql(u8, short, q) and !std.mem.eql(u8, t.kind, "interface")) {
                    node = t;
                    break;
                }
            }
        }
        if (node) |n| {
            const short = if (std.mem.lastIndexOfScalar(u8, n.full, '.')) |p| n.full[p + 1 ..] else n.full;
            try targets.append(a, .{ .full = n.full, .short = try a.dupe(u8, short) });
        } else {
            try targets.append(a, .{ .full = q, .short = try a.dupe(u8, q) });
        }
    }
    return targets.items;
}

fn allFullTargets(a: std.mem.Allocator, controls: []const cm.ControlDecl) ![]FullTarget {
    var targets: std.ArrayListUnmanaged(FullTarget) = .empty;
    for (controls) |c| {
        try targets.append(a, .{ .full = c.full_name, .short = c.zig_short });
    }
    return targets.items;
}

fn emitLegacyFullHelper(
    w: *std.Io.Writer,
    a: std.mem.Allocator,
    short: []const u8,
    cfg_name: []const u8,
    infos: anytype,
    decl: cm.ControlDecl,
    ctrl_id: []const u8,
) !void {
    const fn_name = try std.fmt.allocPrint(a, "{s}_full", .{try lowerFirst(a, short)});
    try w.print("pub fn {s}(ctx: anytype, cfg: {s}) View {{\n", .{ fn_name, cfg_name });
    var style_count: usize = 0;
    var prop_count: usize = 0;
    for (infos) |fi| {
        if (fi.kind == .style) style_count += 1;
        if (fi.kind == .prop) prop_count += 1;
    }
    if (style_count != 0) {
        try w.writeAll("    var style: vm.Style = .{};\n");
        for (infos) |fi| {
            if (fi.kind != .style) continue;
            if (isStyleEnumField(fi.name)) {
                if (std.mem.startsWith(u8, fi.ty, "?gen_ctrl.")) {
                    try w.print("    if (cfg.{s}) |v| style.{s} = @enumFromInt(@intFromEnum(v));\n", .{ fi.name, fi.name });
                } else {
                    try w.print("    if (cfg.{s}) |v| style.{s} = @enumFromInt(@as(u8, @intCast(v)));\n", .{ fi.name, fi.name });
                }
            } else {
                try w.print("    if (cfg.{s}) |v| style.{s} = v;\n", .{ fi.name, fi.name });
            }
        }
    }
    try w.print("    {s} p: [{d}]ir.GeneratedProp = {s};\n    {s} n: usize = 0;\n", .{
        if (prop_count == 0) "const" else "var",     prop_count,
        if (prop_count == 0) ".{}" else "undefined", if (prop_count == 0) "const" else "var",
    });
    for (infos) |fi| {
        if (fi.kind != .prop) continue;
        const expr: []const u8 = switch (fi.shape) {
            .bool_ => ".{ .flag = if (v) 1 else 0 }",
            .number => ".{ .number = v }",
            .flag => ".{ .flag = v }",
            .text, .content => ".{ .text = v }",
            .enum_ => ".{ .flag = @backingInt(v) }",
            .brush => "vm.brushValue(v)",
            .struct_ => ".{ .four = v }",
            .iref_bool => ".{ .opt_bool = v }",
            .items_source => ".{ .items = v }",
            .template => ".{ .text = v }",
            .manual => unreachable,
        };
        try w.print("    if (cfg.{s}) |v| {{\n        p[n] = .{{ .slot = gen_ctrl.Prop.{s}.{s}, .value = {s} }};\n        n += 1;\n    }}\n", .{
            fi.name, ctrl_id, fi.name, expr,
        });
    }
    if (decl.events.items.len == 0) {
        if (style_count != 0) {
            try w.print("    return ctx.generatedNode(null, gen_ctrl.Desc.{s}, p[0..n], &.{{}}).styled(style);\n}}\n\n", .{ctrl_id});
        } else {
            try w.print("    return ctx.generatedNode(null, gen_ctrl.Desc.{s}, p[0..n], &.{{}});\n}}\n\n", .{ctrl_id});
        }
        return;
    }
    try w.print("    var v = ctx.generatedNode(null, gen_ctrl.Desc.{s}, p[0..n], &.{{}});\n", .{ctrl_id});
    try w.print("    var evs: [{d}]View.GeneratedEvent = undefined;\n    var en: usize = 0;\n", .{decl.events.items.len});
    for (decl.events.items) |ev| {
        if (ev.from == .click) {
            try w.print("    if (cfg.{s}) |b| {{\n        if (b.action) |act| {{\n            evs[en] = .{{ .event = .{s}, .action = act }};\n            en += 1;\n        }}\n    }}\n", .{ ev.cfg_field, ev.event_id });
        } else {
            try w.print("    if (cfg.{s}) |b| {{\n        evs[en] = .{{ .event = .{s}, .action = b }};\n        en += 1;\n    }}\n", .{ ev.cfg_field, ev.event_id });
        }
    }
    try w.writeAll("    v = ctx.withEvents(v, evs[0..en]);\n");
    if (style_count != 0) {
        try w.writeAll("    return v.styled(style);\n}\n\n");
    } else {
        try w.writeAll("    return v;\n}\n\n");
    }
}

pub fn emitFullConfigs(
    w: *std.Io.Writer,
    a: std.mem.Allocator,
    graph: gir.Graph,
    targets: []const FullTarget,
    controls: []const cm.ControlDecl,
) !void {
    const index = try gir.byFull(a, graph);
    var projected_enums: std.StringHashMapUnmanaged(void) = .empty;
    for (controls) |c| {
        for (c.props.items) |*p| {
            if (p.enum_full) |full| {
                const short = if (std.mem.lastIndexOfScalar(u8, full, '.')) |d| full[d + 1 ..] else full;
                try projected_enums.put(a, short, {});
            }
        }
    }
    try w.writeAll("//! DO NOT EDIT — generated by `zig build gen-viewctx -Dfull-config-out=...`\n");
    try w.writeAll("//! Full Config structs from WinMD facts + emitting `<ctrl>_full` helpers.\n");
    try w.writeAll("//! Expressible fields with a Prop slot -> GeneratedProp (put_*); shared\n");
    try w.writeAll("//! Style fields -> vm.Style (.styled); manual/no-slot -> soft-fail comment.\n\n");
    try w.writeAll(
        \\const ir = @import("ir.zig");
        \\const vm = @import("view.zig");
        \\const gen_ctrl = @import("generated_controls.zig");
        \\const factories = @import("factories.zig");
        \\const gen_viewctx = @import("generated_viewctx.zig");
        \\const View = vm.View;
        \\
    );

    for (targets) |t| {
        var resolved: ?*const gir.TypeNode = index.get(t.full);
        if (resolved == null) {
            for (graph.types) |*cand| {
                const cand_short = if (std.mem.lastIndexOfScalar(u8, cand.full, '.')) |p| cand.full[p + 1 ..] else cand.full;
                if (std.mem.eql(u8, cand_short, t.full) and !std.mem.eql(u8, cand.kind, "interface")) {
                    resolved = cand;
                    break;
                }
            }
        }
        if (resolved == null) {
            continue;
        }
        const node = resolved.?;
        const short = t.short;
        if (controlForShort(controls, a, short) == null) {
            continue;
        }
        const cfg_name = try configName(a, short);

        const all = try facts.collect(a, &index, node, .{ .include_inherited = true });
        const decl = controlForShort(controls, a, short).?;
        const curated = try buildCuratedEntries(a, decl);
        try w.print("pub const {s} = struct {{\n", .{cfg_name});
        try emitCuratedConfigFields(w, a, decl, curated.items);
        var used_fields: std.StringHashMapUnmanaged(void) = .empty;
        if (decl.key_field) |k| try used_fields.put(a, k, {});
        for (curated.items) |e| {
            try used_fields.put(a, e.field, {});
            if (e.selector_field) |sf| try used_fields.put(a, sf, {});
        }
        for (decl.events.items) |ev| try used_fields.put(a, ev.cfg_field, {});

        const FieldKind = enum { style, prop, soft };
        const FieldInfo = struct {
            name: []const u8,
            ty: []const u8,
            kind: FieldKind,
            slot: usize = 0,
            shape: facts.Shape,
        };
        var infos: std.ArrayListUnmanaged(FieldInfo) = .empty;

        var used: std.StringHashMapUnmanaged(void) = .empty;
        for (all) |f| {
            var base = try cm.snakeIdent(a, f.prop.name);
            if (used.contains(base)) {
                const iface_short = if (f.prop.iface.len != 0)
                    try cm.snakeIdent(a, if (std.mem.lastIndexOfScalar(u8, f.prop.iface, '.')) |p| f.prop.iface[p + 1 ..] else f.prop.iface)
                else
                    "unknown";
                base = try std.fmt.allocPrint(a, "{s}_{s}", .{ base, iface_short });
            }
            var final_name = base;
            var n: usize = 2;
            while (used.contains(final_name)) : (n += 1)
                final_name = try std.fmt.allocPrint(a, "{s}_{d}", .{ base, n });
            try used.put(a, final_name, {});
            if (used_fields.contains(final_name)) continue;
            const ty = try fullFieldType(a, final_name, f.shape, f.prop.typeRef, &index, &projected_enums);
            const origin = switch (f.origin) {
                .own => "own",
                .inherited => "inherited",
            };
            var kind: FieldKind = .soft;
            var slot: usize = 0;
            if (f.expressible) {
                if (propSlotForField(decl, a, final_name)) |s| {
                    kind = .prop;
                    slot = s;
                }
                if (kind == .soft and isStyleField(final_name)) kind = .style;
            }
            if (kind == .soft and !f.expressible and isBrushStyleField(final_name) and isStyleField(final_name)) kind = .style;
            const soft_note: []const u8 = if (kind == .soft and !f.expressible) " [manual/not expressible]" else if (kind == .soft) " [no Prop constant]" else "";
            try w.print("    {s}: {s} = null, // {s} via {s}{s}\n", .{ final_name, ty, origin, f.owner, soft_note });
            try infos.append(a, .{ .name = final_name, .ty = ty, .kind = kind, .slot = slot, .shape = f.shape });
        }

        for (decl.events.items) |ev| {
            if (used_fields.contains(ev.cfg_field)) continue;
            const ty: []const u8 = if (ev.from == .click) "?factories.Click" else "?vm.Action";
            try w.print("    {s}: {s} = null,\n", .{ ev.cfg_field, ty });
        }
        try w.writeAll("};\n\n");

        const fn_name = try std.fmt.allocPrint(a, "{s}_full", .{try lowerFirst(a, short)});
        const main_fn = try lowerFirst(a, short);
        const reserved = try helperNames(a, controls);
        const ctrl_id = try cm.snakeIdent(a, short);
        if (decl.manual_control) {
            try emitLegacyFullHelper(w, a, short, cfg_name, infos.items, decl, ctrl_id);
            continue;
        }
        try w.print("pub fn {s}(ctx: anytype", .{fn_name});
        var kids: std.ArrayListUnmanaged([]const u8) = .empty;
        switch (decl.children) {
            .none => {},
            .single_content => {
                try w.writeAll(", content: View");
                try kids.append(a, "content");
            },
            .panel => {
                try w.writeAll(", children: anytype");
                try kids.append(a, "children");
            },
            .named_slots => for (decl.child_slots.items) |cs| {
                const nm = try childParamName(a, cs.name, &reserved);
                try w.print(", {s}: View", .{nm});
                try kids.append(a, nm);
            },
            .items_host, .native_items => {},
        }
        try w.print(", cfg: {s}) View {{\n", .{cfg_name});

        var style_count: usize = 0;
        for (infos.items) |fi| if (fi.kind == .style) {
            style_count += 1;
        };
        if (style_count != 0) {
            try w.writeAll("    var style: vm.Style = .{};\n");
            for (infos.items) |fi| {
                if (fi.kind != .style) continue;
                if (isStyleEnumField(fi.name)) {
                    if (std.mem.startsWith(u8, fi.ty, "?gen_ctrl.")) {
                        try w.print("    if (cfg.{s}) |v| style.{s} = @enumFromInt(@intFromEnum(v));\n", .{ fi.name, fi.name });
                    } else {
                        try w.print("    if (cfg.{s}) |v| style.{s} = @enumFromInt(@as(u8, @intCast(v)));\n", .{ fi.name, fi.name });
                    }
                } else {
                    try w.print("    if (cfg.{s}) |v| style.{s} = v;\n", .{ fi.name, fi.name });
                }
            }
        }

        try w.print("    const v = gen_viewctx.{s}(ctx", .{main_fn});
        for (kids.items) |k| try w.print(", {s}", .{k});
        try w.writeAll(", .{\n");
        if (decl.key_field) |k| {
            if (!isRequired(decl, k) and !fieldInEntries(curated.items, k))
                try w.print("            .{s} = cfg.{s},\n", .{ k, k });
        }
        for (curated.items) |e| {
            try w.print("            .{s} = cfg.{s},\n", .{ e.field, e.field });
            if (e.selector_field) |sf| try w.print("            .{s} = cfg.{s},\n", .{ sf, sf });
        }
        for (decl.events.items) |ev| {
            try w.print("            .{s} = cfg.{s},\n", .{ ev.cfg_field, ev.cfg_field });
        }
        try w.writeAll("        });\n");
        if (style_count != 0) {
            try w.writeAll("    return v.styled(style);\n}\n\n");
        } else {
            try w.writeAll("    return v;\n}\n\n");
        }
    }
}

const CuratedVariant = struct {
    name: []const u8,
    fields: std.ArrayListUnmanaged([]const u8) = .empty,
    child: ?[]const u8 = null,
    key_field: ?[]const u8 = null,
};

fn curatedVariantIndex(
    a: std.mem.Allocator,
    list: *std.ArrayListUnmanaged(CuratedVariant),
    names: *std.StringHashMapUnmanaged(usize),
    name: []const u8,
) !usize {
    if (names.get(name)) |i| return i;
    const dup = try a.dupe(u8, name);
    try list.append(a, .{ .name = dup });
    const i = list.items.len - 1;
    try names.put(a, dup, i);
    return i;
}

fn parseCuratedVariants(a: std.mem.Allocator, manifest_text: []const u8) ![]CuratedVariant {
    var list: std.ArrayListUnmanaged(CuratedVariant) = .empty;
    var names: std.StringHashMapUnmanaged(usize) = .empty;
    var lines = std.mem.splitScalar(u8, manifest_text, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \t\r");
        if (line.len == 0 or line[0] != '#') continue;
        const body = std.mem.trim(u8, line[1..], " \t");
        var words = std.mem.tokenizeAny(u8, body, " \t");
        const kind = words.next() orelse continue;
        if (std.mem.eql(u8, kind, "full-fields")) {
            const name = words.next() orelse continue;
            const vi = try curatedVariantIndex(a, &list, &names, name);
            while (words.next()) |f| try list.items[vi].fields.append(a, try a.dupe(u8, f));
        } else if (std.mem.eql(u8, kind, "full-child")) {
            const name = words.next() orelse continue;
            const child = words.next() orelse continue;
            const vi = try curatedVariantIndex(a, &list, &names, name);
            list.items[vi].child = if (std.mem.eql(u8, child, "none")) null else try a.dupe(u8, child);
        } else if (std.mem.eql(u8, kind, "full-key")) {
            const name = words.next() orelse continue;
            const field = words.next() orelse continue;
            const vi = try curatedVariantIndex(a, &list, &names, name);
            list.items[vi].key_field = try a.dupe(u8, field);
        }
    }
    return list.items;
}

const CuratedField = struct { ty: []const u8, default: []const u8, style: bool };

fn curatedFieldType(variant: []const u8, name: []const u8) ?CuratedField {
    if (std.mem.eql(u8, name, "value") and
        (std.mem.eql(u8, variant, "Text") or std.mem.eql(u8, variant, "TextBox")))
        return .{ .ty = "[]const u8", .default = "\"\"", .style = false };
    const table = [_]struct { n: []const u8, f: CuratedField }{
        .{ .n = "key", .f = .{ .ty = "vm.Key", .default = "null", .style = false } },
        .{ .n = "value", .f = .{ .ty = "?f64", .default = "null", .style = true } },
        .{ .n = "source", .f = .{ .ty = "[]const u8", .default = "\"\"", .style = false } },
        .{ .n = "header", .f = .{ .ty = "?[]const u8", .default = "null", .style = false } },
        .{ .n = "on_content", .f = .{ .ty = "?[]const u8", .default = "null", .style = false } },
        .{ .n = "off_content", .f = .{ .ty = "?[]const u8", .default = "null", .style = false } },
        .{ .n = "on_click", .f = .{ .ty = "?factories.Click", .default = "null", .style = false } },
        .{ .n = "on_toggled", .f = .{ .ty = "?factories.Click", .default = "null", .style = false } },
        .{ .n = "on_checked", .f = .{ .ty = "?factories.Click", .default = "null", .style = false } },
        .{ .n = "on_unchecked", .f = .{ .ty = "?factories.Click", .default = "null", .style = false } },
        .{ .n = "on_indeterminate", .f = .{ .ty = "?factories.Click", .default = "null", .style = false } },
        .{ .n = "on_text_changed", .f = .{ .ty = "?factories.Click", .default = "null", .style = false } },
        .{ .n = "on_is_text_trimmed_changed", .f = .{ .ty = "?vm.Action", .default = "null", .style = false } },
        .{ .n = "on_value_changed", .f = .{ .ty = "?factories.Click", .default = "null", .style = false } },
        .{ .n = "accepts_return", .f = .{ .ty = "?bool", .default = "null", .style = false } },
        .{ .n = "max_length", .f = .{ .ty = "?i32", .default = "null", .style = false } },
        .{ .n = "width", .f = .{ .ty = "?f64", .default = "null", .style = true } },
        .{ .n = "height", .f = .{ .ty = "?f64", .default = "null", .style = true } },
        .{ .n = "opacity", .f = .{ .ty = "?f64", .default = "null", .style = true } },
        .{ .n = "font_size", .f = .{ .ty = "?f64", .default = "null", .style = true } },
        .{ .n = "font_weight", .f = .{ .ty = "?u16", .default = "null", .style = true } },
        .{ .n = "font_style", .f = .{ .ty = "?vm.FontStyle", .default = "null", .style = true } },
        .{ .n = "font_stretch", .f = .{ .ty = "?vm.FontStretch", .default = "null", .style = true } },
        .{ .n = "character_spacing", .f = .{ .ty = "?i32", .default = "null", .style = true } },
        .{ .n = "foreground", .f = .{ .ty = "?vm.Brush", .default = "null", .style = true } },
        .{ .n = "background", .f = .{ .ty = "?vm.Brush", .default = "null", .style = true } },
        .{ .n = "border_brush", .f = .{ .ty = "?vm.Brush", .default = "null", .style = true } },
        .{ .n = "fill", .f = .{ .ty = "?vm.Brush", .default = "null", .style = true } },
        .{ .n = "stroke", .f = .{ .ty = "?vm.Brush", .default = "null", .style = true } },
        .{ .n = "text_alignment", .f = .{ .ty = "?vm.TextAlignment", .default = "null", .style = true } },
        .{ .n = "text_wrapping", .f = .{ .ty = "?vm.TextWrapping", .default = "null", .style = true } },
        .{ .n = "max_lines", .f = .{ .ty = "?i32", .default = "null", .style = true } },
        .{ .n = "line_height", .f = .{ .ty = "?f64", .default = "null", .style = true } },
        .{ .n = "text_trimming", .f = .{ .ty = "?vm.TextTrimming", .default = "null", .style = true } },
        .{ .n = "is_text_selection_enabled", .f = .{ .ty = "?bool", .default = "null", .style = true } },
        .{ .n = "h_align", .f = .{ .ty = "?vm.HAlign", .default = "null", .style = true } },
        .{ .n = "v_align", .f = .{ .ty = "?vm.VAlign", .default = "null", .style = true } },
        .{ .n = "margin", .f = .{ .ty = "?vm.Four", .default = "null", .style = true } },
        .{ .n = "padding", .f = .{ .ty = "?vm.Four", .default = "null", .style = true } },
        .{ .n = "corner_radius", .f = .{ .ty = "?vm.Four", .default = "null", .style = true } },
        .{ .n = "border_thickness", .f = .{ .ty = "?vm.Four", .default = "null", .style = true } },
        .{ .n = "is_enabled", .f = .{ .ty = "?bool", .default = "null", .style = true } },
        .{ .n = "is_on", .f = .{ .ty = "?bool", .default = "null", .style = true } },
        .{ .n = "is_checked", .f = .{ .ty = "?vm.CheckState", .default = "null", .style = true } },
        .{ .n = "placeholder_text", .f = .{ .ty = "?[]const u8", .default = "null", .style = true } },
        .{ .n = "is_read_only", .f = .{ .ty = "?bool", .default = "null", .style = true } },
        .{ .n = "minimum", .f = .{ .ty = "?f64", .default = "null", .style = true } },
        .{ .n = "maximum", .f = .{ .ty = "?f64", .default = "null", .style = true } },
        .{ .n = "tick_frequency", .f = .{ .ty = "?f64", .default = "null", .style = true } },
        .{ .n = "small_change", .f = .{ .ty = "?f64", .default = "null", .style = true } },         .{ .n = "step_frequency", .f = .{ .ty = "?f64", .default = "null", .style = true } },
        .{ .n = "snaps_to", .f = .{ .ty = "?bool", .default = "null", .style = true } },
        .{ .n = "slider_orientation", .f = .{ .ty = "?vm.SliderOrientation", .default = "null", .style = true } },
        .{ .n = "tick_placement", .f = .{ .ty = "?vm.SliderTickPlacement", .default = "null", .style = true } },
        .{ .n = "is_direction_reversed", .f = .{ .ty = "?bool", .default = "null", .style = true } },
        .{ .n = "scroll_horizontal_bar", .f = .{ .ty = "?vm.ScrollBarVisibility", .default = "null", .style = true } },
        .{ .n = "scroll_vertical_bar", .f = .{ .ty = "?vm.ScrollBarVisibility", .default = "null", .style = true } },
        .{ .n = "is_vertical_scroll_chaining_enabled", .f = .{ .ty = "?bool", .default = "null", .style = true } },
        .{ .n = "scroll_horizontal_mode", .f = .{ .ty = "?vm.ScrollMode", .default = "null", .style = true } },
        .{ .n = "scroll_vertical_mode", .f = .{ .ty = "?vm.ScrollMode", .default = "null", .style = true } },
        .{ .n = "zoom_mode", .f = .{ .ty = "?vm.ZoomMode", .default = "null", .style = true } },
        .{ .n = "image_source", .f = .{ .ty = "?[]const u8", .default = "null", .style = true } },
        .{ .n = "image_stretch", .f = .{ .ty = "?vm.ImageStretch", .default = "null", .style = true } },
        .{ .n = "nine_grid", .f = .{ .ty = "?vm.Four", .default = "null", .style = true } },
        .{ .n = "decode_pixel_height", .f = .{ .ty = "?i32", .default = "null", .style = true } },
        .{ .n = "auto_play", .f = .{ .ty = "?bool", .default = "null", .style = true } },
        .{ .n = "items_panel", .f = .{ .ty = "?[]const u8", .default = "null", .style = false } },
        .{ .n = "can_drag_items", .f = .{ .ty = "?bool", .default = "null", .style = false } },
        .{ .n = "can_reorder_items", .f = .{ .ty = "?bool", .default = "null", .style = false } },
        .{ .n = "group_items", .f = .{ .ty = "[]const vm.GroupSpec", .default = "&.{}", .style = false } },
        .{ .n = "group_header_builder", .f = .{ .ty = "?vm.CellBuilder", .default = "null", .style = false } },
        .{ .n = "sticky_group_headers", .f = .{ .ty = "bool", .default = "false", .style = false } },
        .{ .n = "items_updating_scroll_mode", .f = .{ .ty = "?vm.ItemsUpdatingScrollMode", .default = "null", .style = false } },
        .{ .n = "item_container_style", .f = .{ .ty = "?vm.ItemContainerStyleSpec", .default = "null", .style = false } },
    };
    for (table) |e| if (std.mem.eql(u8, e.n, name)) return e.f;
    return null;
}

pub fn emitCuratedConfigs(
    w: *std.Io.Writer,
    a: std.mem.Allocator,
    manifest_text: []const u8,
    curated_only: []const []const u8,
) !void {
    const variants = try parseCuratedVariants(a, manifest_text);
    var emitted: usize = 0;
    for (variants) |v| {
        if (curated_only.len != 0) {
            var wanted = false;
            for (curated_only) |n| if (std.mem.eql(u8, n, v.name)) {
                wanted = true;
                break;
            };
            if (!wanted) continue;
        }
        for (v.fields.items) |f| {
            if (curatedFieldType(v.name, f) == null) {
                std.debug.print("gen-viewctx: unknown curated field {s}.{s}\n", .{ v.name, f });
                return error.BadManifest;
            }
        }
        const cfg_name = try std.fmt.allocPrint(a, "{s}FullConfig", .{v.name});
        const lower = try lowerFirst(a, v.name);
        try w.print("// curated full Config for hand-written variant .{s}\n", .{lower});
        if (v.child) |c| try w.print("//   child param: {s} (passed separately by the thin-shell factory)\n", .{c});
        if (v.key_field) |k| try w.print("//   key field:   {s}\n", .{k});
        try w.print("pub const {s} = struct {{\n", .{cfg_name});
        for (v.fields.items) |f| {
            const fi = curatedFieldType(v.name, f).?;
            try w.print("    {s}: {s} = {s},\n", .{ f, fi.ty, fi.default });
        }
        try w.writeAll("};\n\n");

        const fill_name = try std.fmt.allocPrint(a, "fill{s}Style", .{v.name});
        try w.print("/// Pure copy of every set style field in `{s}` into a vm.Style.\n", .{cfg_name});
        try w.print("pub fn {s}(cfg: {s}) vm.Style {{\n", .{ fill_name, cfg_name });
        try w.writeAll("    var style: vm.Style = .{};\n");
        for (v.fields.items) |f| {
            const fi = curatedFieldType(v.name, f).?;
            if (!fi.style) continue;
            try w.print("    if (cfg.{s}) |val| style.{s} = val;\n", .{ f, f });
        }
        try w.writeAll("    return style;\n}\n\n");
        emitted += 1;
    }
    if (emitted == 0) try w.writeAll("// no curated full Config variants\n");
}

pub fn main(init: std.process.Init) !void {
    const a = init.arena.allocator();
    const argv = try init.minimal.args.toSlice(a);
    if (argv.len < 5) {
        std.debug.print("usage: zigwinui-reactor-gen-viewctx <graph.json> <manifest> <out.zig> <version>\n", .{});
        return error.BadArguments;
    }
    const io = init.io;
    const cwd = std.Io.Dir.cwd();

    const graph = try gir.load(a, io, cwd, argv[1]);
    try gir.requireVersion(graph, argv[4]);

    const manifest_data = try cwd.readFileAlloc(io, argv[2], a, .limited(1 << 20));
    var facts_path: ?[]const u8 = null;
    for (argv[5..]) |arg| {
        if (std.mem.startsWith(u8, arg, "--facts=")) facts_path = arg[8..];
    }
    const controls = if (facts_path) |fp| blk: {
        const fd = try cwd.readFileAlloc(io, fp, a, .limited(1 << 20));
        break :blk try cm.readManifestLayered(a, fd, manifest_data, null);
    } else try cm.readManifest(a, manifest_data);
    try resolveEnumTypesFromGraph(a, graph, @constCast(controls.items));

    var file = try cwd.createFile(io, argv[3], .{ .truncate = true });
    defer file.close(io);
    var buf: [16384]u8 = undefined;
    var fw = file.writer(io, &buf);
    try emit(&fw.interface, a, controls.items);
    try fw.interface.flush();
    std.debug.print("gen-viewctx: wrote {s}\n", .{argv[3]});

    var opt_idx: usize = 5;
    while (opt_idx < argv.len) : (opt_idx += 1) {
        const opt = argv[opt_idx];
        if (std.mem.startsWith(u8, opt, "--facts=")) continue;
        if (std.mem.startsWith(u8, opt, "--forwarders=")) {
            const path = opt[13..];
            var fwd_file = try cwd.createFile(io, path, .{ .truncate = true });
            defer fwd_file.close(io);
            var fwd_buf: [16384]u8 = undefined;
            var fwd_fw = fwd_file.writer(io, &fwd_buf);
            try emitConfigAliases(&fwd_fw.interface, a, controls.items);
            try fwd_fw.interface.writeAll("\n");
            try emitForwarderMethods(&fwd_fw.interface, a, controls.items, &.{});
            try fwd_fw.interface.flush();
            std.debug.print("gen-viewctx: wrote forwarder region {s}\n", .{path});
        } else if (std.mem.startsWith(u8, opt, "--glue-out=")) {
            const path = opt[11..];
            var glue_file = try cwd.createFile(io, path, .{ .truncate = true });
            defer glue_file.close(io);
            var glue_buf: [16384]u8 = undefined;
            var glue_fw = glue_file.writer(io, &glue_buf);
            try emitGlue(&glue_fw.interface, a, controls.items);
            try glue_fw.interface.flush();
            std.debug.print("gen-viewctx: wrote forwarder glue {s}\n", .{path});
        } else if (std.mem.startsWith(u8, opt, "--full-config=")) {
            const path = opt[14..];
            var full_file = try cwd.createFile(io, path, .{ .truncate = true });
            defer full_file.close(io);
            var full_buf: [16384]u8 = undefined;
            var full_fw = full_file.writer(io, &full_buf);
            var full_index = try gir.byFull(a, graph);
            const targets = if (opt_idx + 1 < argv.len)
                try resolveFullTargets(a, graph, &full_index, argv[opt_idx + 1 ..])
            else
                try allFullTargets(a, controls.items);
            try emitFullConfigs(&full_fw.interface, a, graph, targets, controls.items);
            try full_fw.interface.writeAll("\n");
            try emitCuratedConfigs(&full_fw.interface, a, manifest_data, &.{});
            try full_fw.interface.flush();
            std.debug.print("gen-viewctx: wrote full Config artifact {s}\n", .{path});
            break;         }
    }
}

test "manual-control directive marks a control for hand-written helper" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try cm.readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.ProgressBar ProgressBar ProgressBar
        \\prop ProgressBar 0 IsIndeterminate bool
        \\manual-control ProgressBar
        \\
    );
    defer controls.deinit(a);
    try std.testing.expect(controls.items[0].manual_control);
}

test "#199: forwarders emit date/time language defaults, explicit config still wins" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try cm.readManifest(a,
        \\control Demo.CalendarDatePicker CalendarDatePicker CalendarDatePicker
        \\control Demo.CalendarView CalendarView CalendarView
        \\control Demo.TimePicker TimePicker TimePicker
        \\control Demo.DatePicker DatePicker DatePicker
        \\
    );
    defer controls.deinit(a);
    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    try emitForwarderMethods(&out.writer, a, controls.items, &.{});
    const text = out.written();
    try std.testing.expectEqual(@as(usize, 4), std.mem.count(u8, text, "if (c.language == null) c.language = self.dateTimeLanguage();"));
    try std.testing.expectEqual(@as(usize, 2), std.mem.count(u8, text, "GregorianCalendar"));
    try std.testing.expect(std.mem.indexOf(u8, text, "gen_viewctx_glue.datePicker(self, c); }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "gen_viewctx_glue.calendarView(self, c); }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "gen_viewctx_glue.calendarView(self, cfg); }") == null);
}

test "emit writes D/A' Config and helper, skips manual-control" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try cm.readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.ProgressBar ProgressBar ProgressBar
        \\prop ProgressBar 0 IsIndeterminate bool
        \\control Microsoft.UI.Xaml.Controls.ProgressRing ProgressRing ProgressRing
        \\manual-control ProgressRing
        \\
    );
    defer controls.deinit(a);
    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    try emit(&out.writer, a, controls.items);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const ProgressBarConfig = struct {") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "is_indeterminate: ?bool = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub fn progressBar(ctx: anytype, cfg: ProgressBarConfig) View {") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "gen_ctrl.Desc.progress_bar") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "ProgressRingConfig") == null);
}

test "docs/18 §1 required emits unconditional orelse fallback" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try cm.readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.PasswordBox PasswordBox PasswordBox
        \\prop PasswordBox 0 Password text
        \\required PasswordBox password
        \\
    );
    defer controls.deinit(a);
    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    try emit(&out.writer, a, controls.items);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "const v = cfg.password orelse \"\";") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "password: ?[]const u8 = null,") != null);
}

test "docs/18 §1 required supports explicit zero token (-1)" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try cm.readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.RadioButtons RadioButtons RadioButtons
        \\prop RadioButtons 0 SelectedIndex flag
        \\required RadioButtons selected_index -1
        \\
    );
    defer controls.deinit(a);
    try std.testing.expectEqualStrings("-1", controls.items[0].required_fields.items[0].zero.?);
    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    try emit(&out.writer, a, controls.items);
    try std.testing.expect(std.mem.indexOf(u8, out.written(), "const v = cfg.selected_index orelse -1;") != null);
}

test "docs/18 §3 key-field forwards cfg field to generatedNode" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try cm.readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.PersonPicture PersonPicture PersonPicture
        \\prop PersonPicture 0 BadgeNumber flag
        \\key-field PersonPicture key
        \\
    );
    defer controls.deinit(a);
    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    try emit(&out.writer, a, controls.items);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "key: vm.Key = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "generatedNode(cfg.key, gen_ctrl.Desc.person_picture") != null);
}

test "docs/18 §2 order directive moves payload ahead of props" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try cm.readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.RadioButtons RadioButtons RadioButtons
        \\prop RadioButtons 0 SelectedIndex flag
        \\payload RadioButtons 0 items_str items
        \\order RadioButtons items selected_index
        \\
    );
    defer controls.deinit(a);
    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    try emit(&out.writer, a, controls.items);
    const text = out.written();
    const items_at = std.mem.indexOf(u8, text, "const pv: ir.Value = .{ .items = ctx.listStr(v) };").?;
    const sel_at = std.mem.indexOf(u8, text, "if (cfg.selected_index) |v|").?;
    try std.testing.expect(items_at < sel_at);
}

test "docs/18 §2 payload-order desc sorts entries by numeric slot" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try cm.readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.ItemsView ItemsView ItemsView
        \\prop ItemsView 2 Source content
        \\prop ItemsView 4 Layout text
        \\payload-order desc ItemsView
        \\
    );
    defer controls.deinit(a);
    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    try emit(&out.writer, a, controls.items);
    const text = out.written();
    const layout_at = std.mem.indexOf(u8, text, "if (cfg.layout) |v|").?;
    const source_at = std.mem.indexOf(u8, text, "if (cfg.source) |v|").?;
    try std.testing.expect(layout_at < source_at); }

test "docs/18 §1 keyed_items payload forwards selector_field" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try cm.readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.ItemsView ItemsView ItemsView
        \\payload ItemsView 2 keyed_items items selector
        \\
    );
    defer controls.deinit(a);
    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    try emit(&out.writer, a, controls.items);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "selector: ?vm.KeySelector = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "ctx.keyedItemsValue(v, cfg.selector)") != null);
}

test "docs/18 phase 3 emitFullConfigs includes inherited properties with typed fields" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const fixture =
        \\{"version":"2.6.5.0","types":[
        \\{"full":"Demo.IChild","kind":"interface","extends":"","properties":[]},
        \\{"full":"Demo.IBase","kind":"interface","extends":"","properties":[]},
        \\{"full":"Demo.Mode","kind":"enum_type","extends":"","properties":[],"enumMembers":[{"name":"A","value":0}]},
        \\{"full":"Demo.Base","kind":"class","extends":"","interfaces":["Demo.IBase"],"properties":[
        \\  {"name":"Width","iface":"Demo.IBase","put":"p","returnElem":13}]},
        \\{"full":"Demo.Child","kind":"class","extends":"Demo.Base","interfaces":["Demo.IChild"],"properties":[
        \\  {"name":"Mode","iface":"Demo.IChild","put":"p","returnElem":17,"typeRef":"Demo.Mode"},
        \\  {"name":"Title","iface":"Demo.IChild","put":"p","returnElem":14}]}
        \\]}
        \\
    ;
    const g = try std.json.parseFromSliceLeaky(gir.Graph, a, fixture, .{ .ignore_unknown_fields = true, .allocate = .alloc_if_needed });
    var controls = try cm.readManifest(a,
        \\control Demo.Child Child Child
        \\prop Child 0 Mode enum
        \\prop Child 1 Title text
        \\# Width intentionally has NO prop line: inherited Style field (B2).
        \\
    );
    defer controls.deinit(a);
    try resolveEnumTypesFromGraph(a, g, controls.items);
    var out = std.Io.Writer.Allocating.init(a);
    defer out.deinit();
    try emitFullConfigs(&out.writer, a, g, try allFullTargets(a, controls.items), controls.items);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const ChildConfig = struct {") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "mode: ?gen_ctrl.Mode = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "title: ?[]const u8 = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "width: ?f64 = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub fn child_full(ctx: anytype, cfg: ChildConfig) View {") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "const v = gen_viewctx.child(ctx, .{") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".mode = cfg.mode,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".title = cfg.title,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "gen_ctrl.Prop.child.mode") == null);
    try std.testing.expect(std.mem.indexOf(u8, text, "if (cfg.width) |v| style.width = v;") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "return v.styled(style);") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, " orelse ") == null);
}

test "emitFullConfigs skips hand-written View variants without a descriptor" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const fixture =
        \\{"version":"2.6.5.0","types":[
        \\{"full":"Demo.Button","kind":"class","extends":"","properties":[]}
        \\]}
        \\
    ;
    const g = try std.json.parseFromSliceLeaky(gir.Graph, a, fixture, .{ .ignore_unknown_fields = true, .allocate = .alloc_if_needed });
    var controls = try cm.readManifest(a, "");
    defer controls.deinit(a);
    var out = std.Io.Writer.Allocating.init(a);
    defer out.deinit();
    try emitFullConfigs(&out.writer, a, g, try resolveFullTargets(a, g, &(try gir.byFull(a, g)), &.{"Button"}), controls.items);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "button_full") == null);
    try std.testing.expect(std.mem.indexOf(u8, text, "ButtonConfig") == null);
}

test "emitFullConfigs uses manifest zig_short for aliased control names" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const fixture =
        \\{"version":"2.6.5.0","types":[
        \\{"full":"Demo.IAlias","kind":"interface","extends":"","properties":[]},
        \\{"full":"Demo.RealClass","kind":"class","extends":"","interfaces":["Demo.IAlias"],"properties":[
        \\  {"name":"Mode","iface":"Demo.IAlias","put":"p","returnElem":8,"typeRef":""}]}
        \\]}
        \\
    ;
    const g = try std.json.parseFromSliceLeaky(gir.Graph, a, fixture, .{ .ignore_unknown_fields = true, .allocate = .alloc_if_needed });
    var controls = try cm.readManifest(a,
        \\control Demo.RealClass AliasName RealClass
        \\prop AliasName 0 Mode flag
        \\
    );
    defer controls.deinit(a);
    var out = std.Io.Writer.Allocating.init(a);
    defer out.deinit();
    try emitFullConfigs(&out.writer, a, g, try allFullTargets(a, controls.items), controls.items);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const AliasNameConfig = struct {") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub fn aliasName_full(ctx: anytype, cfg: AliasNameConfig) View {") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "const v = gen_viewctx.aliasName(ctx, .{") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".mode = cfg.mode,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "});") != null);
}

test "emitFullConfigs wires generated events from manifest event directives" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const fixture =
        \\{"version":"2.6.5.0","types":[
        \\{"full":"Demo.INumberBox","kind":"interface","extends":"","properties":[]},
        \\{"full":"Demo.NumberBox","kind":"class","extends":"","interfaces":["Demo.INumberBox"],"properties":[
        \\  {"name":"Value","iface":"Demo.INumberBox","put":"p","returnElem":13}]}
        \\]}
        \\
    ;
    const g = try std.json.parseFromSliceLeaky(gir.Graph, a, fixture, .{ .ignore_unknown_fields = true, .allocate = .alloc_if_needed });
    var controls = try cm.readManifest(a,
        \\control Demo.NumberBox NumberBox NumberBox
        \\prop NumberBox 0 Value number
        \\event NumberBox on_value_changed number_box_value_changed click
        \\
    );
    defer controls.deinit(a);
    var out = std.Io.Writer.Allocating.init(a);
    defer out.deinit();
    try emitFullConfigs(&out.writer, a, g, try allFullTargets(a, controls.items), controls.items);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "on_value_changed: ?factories.Click = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".on_value_changed = cfg.on_value_changed,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "const v = gen_viewctx.numberBox(ctx, .{") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "var evs: [1]View.GeneratedEvent") == null);
    try std.testing.expect(std.mem.indexOf(u8, text, "const factories = @import(\"factories.zig\");") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".value = cfg.value,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "if (cfg.value) |v| style.value = v;") == null);
}

test "GridViewPanel ItemClick: slot 3 prop + typed event survive emit (kanzo #184)" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try cm.readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.GridView GridViewPanel GridView
        \\prop GridViewPanel 3 Microsoft.UI.Xaml.Controls.IListViewBase.IsItemClickEnabled bool
        \\manual GridViewPanel 3
        \\manual-value GridViewPanel 3 opt_bool is_item_click_enabled
        \\event GridViewPanel on_item_click item_click action
        \\order GridViewPanel maximum_rows_or_columns is_item_click_enabled
        \\
    );
    defer controls.deinit(a);
    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    try emit(&out.writer, a, controls.items);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "is_item_click_enabled: ?bool = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "on_item_click: ?vm.Action = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".slot = gen_ctrl.Prop.grid_view_panel.is_item_click_enabled, .value = .{ .opt_bool = v }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".event = .item_click") != null);
}

test "#219: container_margin wire emits ItemContainerStyle field + Value" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try cm.readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.GridView GridView GridView
        \\manual-value GridView 6 container_margin item_container_style
        \\order GridView item_container_style
        \\
    );
    defer controls.deinit(a);
    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    try emit(&out.writer, a, controls.items);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "item_container_style: ?vm.ItemContainerStyleSpec = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".slot = 6, .value = .{ .container_margin = v.margin orelse .{ 0, 0, 0, 0 } }") != null);
}

test "#207: GridView + GridViewPanel SelectionChanged event survives emit" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try cm.readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.GridView GridView GridView
        \\event GridView on_selection_changed grid_view_selection_changed action
        \\order GridView on_selection_changed
        \\control Microsoft.UI.Xaml.Controls.GridView GridViewPanel GridView
        \\event GridViewPanel on_selection_changed grid_view_selection_changed action
        \\order GridViewPanel on_selection_changed
        \\
    );
    defer controls.deinit(a);
    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    try emit(&out.writer, a, controls.items);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "on_selection_changed: ?vm.Action = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".event = .grid_view_selection_changed") != null);
}

test "#206: GridView + GridViewPanel expose CanDragItems/CanReorderItems + drag events" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try cm.readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.GridView GridView GridView
        \\prop GridView 4 Microsoft.UI.Xaml.Controls.IListViewBase.CanDragItems bool
        \\manual GridView 4
        \\prop GridView 5 Microsoft.UI.Xaml.Controls.IListViewBase.CanReorderItems bool
        \\manual GridView 5
        \\event GridView on_drag_items_starting drag_items_starting action
        \\event GridView on_drag_enter drag_enter action
        \\event GridView on_drag_over drag_over action
        \\event GridView on_drop drop action
        \\manual-value GridView 4 opt_bool can_drag_items
        \\manual-value GridView 5 opt_bool can_reorder_items
        \\order GridView can_drag_items can_reorder_items on_drag_items_starting on_drag_enter on_drag_over on_drop
        \\control Microsoft.UI.Xaml.Controls.GridView GridViewPanel GridView
        \\children GridViewPanel panel
        \\prop GridViewPanel 4 Microsoft.UI.Xaml.Controls.IListViewBase.CanDragItems bool
        \\manual GridViewPanel 4
        \\prop GridViewPanel 5 Microsoft.UI.Xaml.Controls.IListViewBase.CanReorderItems bool
        \\manual GridViewPanel 5
        \\event GridViewPanel on_drag_items_starting drag_items_starting action
        \\event GridViewPanel on_drag_enter drag_enter action
        \\event GridViewPanel on_drag_over drag_over action
        \\event GridViewPanel on_drop drop action
        \\manual-value GridViewPanel 4 opt_bool can_drag_items
        \\manual-value GridViewPanel 5 opt_bool can_reorder_items
        \\order GridViewPanel can_drag_items can_reorder_items on_drag_items_starting on_drag_enter on_drag_over on_drop
        \\
    );
    defer controls.deinit(a);
    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    try emit(&out.writer, a, controls.items);
    const text = out.written();
    try std.testing.expectEqual(@as(usize, 2), std.mem.count(u8, text, "can_drag_items: ?bool = null,"));
    try std.testing.expectEqual(@as(usize, 2), std.mem.count(u8, text, "can_reorder_items: ?bool = null,"));
    for ([_][]const u8{ "on_drag_items_starting", "on_drag_enter", "on_drag_over", "on_drop" }) |field| {
        const needle = try std.fmt.allocPrint(a, "{s}: ?vm.Action = null,", .{field});
        try std.testing.expectEqual(@as(usize, 2), std.mem.count(u8, text, needle));
    }
    try std.testing.expectEqual(@as(usize, 2), std.mem.count(u8, text, "cfg.can_drag_items"));
    try std.testing.expectEqual(@as(usize, 2), std.mem.count(u8, text, "cfg.can_reorder_items"));
    for ([_][]const u8{ "drag_items_starting", "drag_enter", "drag_over", "drop" }) |ev| {
        const needle = try std.fmt.allocPrint(a, ".event = .{s}", .{ev});
        try std.testing.expectEqual(@as(usize, 2), std.mem.count(u8, text, needle));
    }
}

test "ToggleButton Click: curated on_click survives emit (kanzo #205)" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var controls = try cm.readManifest(a,
        \\control Microsoft.UI.Xaml.Controls.Primitives.ToggleButton ToggleButton ToggleButton
        \\children ToggleButton named_slots
        \\slot ToggleButton 0 content Microsoft.UI.Xaml.Controls.IContentControl:put_Content
        \\event ToggleButton on_click click action
        \\
    );
    defer controls.deinit(a);
    var out: std.Io.Writer.Allocating = .init(a);
    defer out.deinit();
    try emit(&out.writer, a, controls.items);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "on_click: ?vm.Action = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".event = .click") != null);
}

test "GridViewPanel full config: curated ItemClick fields win over WinMD facts (kanzo #184, negative dedup)" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const fixture =
        \\{"version":"2.6.5.0","types":[
        \\{"full":"Demo.IListViewBase","kind":"interface","extends":"","properties":[]},
        \\{"full":"Demo.GridView","kind":"class","extends":"","interfaces":["Demo.IListViewBase"],"properties":[
        \\  {"name":"IsItemClickEnabled","iface":"Demo.IListViewBase","put":"p","returnElem":8}]}
        \\]}
        \\
    ;
    const g = try std.json.parseFromSliceLeaky(gir.Graph, a, fixture, .{ .ignore_unknown_fields = true, .allocate = .alloc_if_needed });
    var controls = try cm.readManifest(a,
        \\control Demo.GridView GridViewPanel GridView
        \\prop GridViewPanel 3 Demo.IListViewBase.IsItemClickEnabled bool
        \\manual GridViewPanel 3
        \\manual-value GridViewPanel 3 opt_bool is_item_click_enabled
        \\event GridViewPanel on_item_click item_click action
        \\
    );
    defer controls.deinit(a);
    var out = std.Io.Writer.Allocating.init(a);
    defer out.deinit();
    try emitFullConfigs(&out.writer, a, g, try allFullTargets(a, controls.items), controls.items);
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const GridViewPanelConfig = struct {") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "is_item_click_enabled: ?bool = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "on_item_click: ?vm.Action = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".is_item_click_enabled = cfg.is_item_click_enabled,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".on_item_click = cfg.on_item_click,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "const v = gen_viewctx.gridViewPanel(ctx") != null);
    const needle = "is_item_click_enabled: ?bool = null,";
    var count: usize = 0;
    var rest = text;
    while (std.mem.indexOf(u8, rest, needle)) |i| {
        count += 1;
        rest = rest[i + needle.len ..];
    }
    try std.testing.expectEqual(@as(usize, 1), count);
    try std.testing.expect(std.mem.indexOf(u8, text, "is_item_click_enabled: ?bool = null,") != null);
}

test "emitFullConfigs emits WinMD-class brush props as vm.Brush into vm.Style" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const fixture =
        \\{"version":"2.6.5.0","types":[
        \\{"full":"Demo.IBrushCtl","kind":"interface","extends":"","properties":[]},
        \\{"full":"Demo.BrushCtl","kind":"class","extends":"","interfaces":["Demo.IBrushCtl"],"properties":[
        \\  {"name":"Background","iface":"Demo.IBrushCtl","put":"p","returnElem":18},
        \\  {"name":"Foreground","iface":"Demo.IBrushCtl","put":"p","returnElem":18},
        \\  {"name":"Template","iface":"Demo.IBrushCtl","put":"p","returnElem":18},
        \\  {"name":"Value","iface":"Demo.IBrushCtl","put":"p","returnElem":13}]}
        \\]}
        \\
    ;
    const g = try std.json.parseFromSliceLeaky(gir.Graph, a, fixture, .{ .ignore_unknown_fields = true, .allocate = .alloc_if_needed });
    var controls = try cm.readManifest(a,
        \\control Demo.BrushCtl BrushCtl BrushCtl
        \\prop BrushCtl 0 Value number
        \\
    );
    defer controls.deinit(a);
    var out = std.Io.Writer.Allocating.init(a);
    defer out.deinit();
    try emitFullConfigs(&out.writer, a, g, try allFullTargets(a, controls.items), controls.items);
    const text = out.written();

    try std.testing.expect(std.mem.indexOf(u8, text, "background: ?vm.Brush = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "foreground: ?vm.Brush = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "if (cfg.background) |v| style.background = v;") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "if (cfg.foreground) |v| style.foreground = v;") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "template: ?[]const u8 = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "cfg.template") == null);
    try std.testing.expect(std.mem.indexOf(u8, text, "value: ?f64 = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".value = cfg.value,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "if (cfg.value) |v| style.value = v;") == null);
    try std.testing.expect(std.mem.indexOf(u8, text, "gen_ctrl.Prop.brush_ctl.background") == null);
}

test "emitCuratedConfigs reads comment directives and emits Config + pure style copy" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const manifest =
        \\control Demo.Child Child Child
        \\# full-fields Text key value font_size foreground
        \\# full-child Text none
        \\# full-key Text key
        \\# full-fields Image key source image_stretch
        \\
    ;
    var out = std.Io.Writer.Allocating.init(a);
    defer out.deinit();
    try emitCuratedConfigs(&out.writer, a, manifest, &.{});
    const text = out.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const TextFullConfig = struct {") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "key: vm.Key = null,") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "value: []const u8 = \"\",") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub fn fillTextStyle(cfg: TextFullConfig) vm.Style {") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "if (cfg.font_size) |val| style.font_size = val;") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "if (cfg.foreground) |val| style.foreground = val;") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "style.key") == null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const ImageFullConfig = struct {") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "source: []const u8 = \"\",") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub fn fillImageStyle(cfg: ImageFullConfig) vm.Style {") != null);
    var controls = try cm.readManifest(a, manifest);
    defer controls.deinit(a);
    try std.testing.expectEqual(@as(usize, 1), controls.items.len);
}

test "emitCuratedConfigs rejects an unknown field name" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var out = std.Io.Writer.Allocating.init(a);
    defer out.deinit();
    try std.testing.expectError(error.BadManifest, emitCuratedConfigs(&out.writer, a,
        \\# full-fields Text key not_a_real_field
        \\
    , &.{}));
}

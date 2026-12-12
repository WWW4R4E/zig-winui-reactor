const std = @import("std");

pub const Kind = enum(u8) {
    plain,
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
    root_template,
    selector,
};

pub const Bridge = enum {
    style,
    struct_,
    bool_box,
    items,
    template,
    uri,
    command,
    font,
    icon,
    icon_source,
    element_ref,
    selector,
};

pub const Spec = struct {
    name: []const u8,
    token: []const u8,
    directive: []const u8,
    kind: Kind,
    config_type: []const u8,
    value_expr: []const u8,
    zero_shape: []const u8 = "null",
    zero_wire: []const u8 = "null",
    bridge: Bridge,
    wire: []const u8 = "",
    sentinel: bool = false,
    setter_fn: []const u8 = "",
    put_fn: []const u8 = "",
    put_arg: []const u8 = "",
    put_arg_optional: bool = false,
};

pub const defs = [_]Spec{
    .{
        .name = "brush", .token = "brush", .directive = "brush-prop-inherit", .kind = .brush,
        .config_type = "?vm.Brush", .value_expr = "vm.brushValue(v)", .bridge = .style, .wire = "brush",
        .setter_fn = "brushSetter",
    },
    .{
        .name = "struct", .token = "struct", .directive = "struct-prop-inherit", .kind = .struct_,
        .config_type = "", .value_expr = "", .zero_wire = "", .bridge = .struct_,
        .setter_fn = "structSetter",
    },
    .{
        .name = "iref_bool", .token = "iref_bool", .directive = "iref-bool-prop-inherit", .kind = .iref_bool,
        .config_type = "?bool", .value_expr = ".{ .opt_bool = v }", .bridge = .bool_box, .wire = "opt_bool",
        .put_fn = "putIrefBoolProp",
    },
    .{
        .name = "items_source", .token = "items_source", .directive = "items-source-prop-inherit", .kind = .items_source,
        .config_type = "?[]const []const u8", .value_expr = ".{ .items = v }", .bridge = .items, .wire = "items_source",
        .setter_fn = "itemsSourceSetter", .put_fn = "putItemsSource", .put_arg = "vec",
    },
    .{
        .name = "template", .token = "template", .directive = "template-prop-inherit", .kind = .template,
        .config_type = "?[]const u8", .value_expr = ".{ .text = v }", .bridge = .template, .wire = "template",
        .setter_fn = "templateSetter", .put_fn = "putTemplate", .put_arg = "tmpl",
    },
    .{
        .name = "uri", .token = "uri", .directive = "uri-prop-inherit", .kind = .uri,
        .config_type = "?[]const u8", .value_expr = ".{ .text = v }", .bridge = .uri, .wire = "uri", .sentinel = true,
        .setter_fn = "uriSetter", .put_fn = "putUri", .put_arg = "uri", .put_arg_optional = true,
    },
    .{
        .name = "command", .token = "command", .directive = "command-prop-inherit", .kind = .command,
        .config_type = "?vm.CommandSpec", .value_expr = ".{ .command_object = vm.toIRCommand(ctx.aa(), v) }", .bridge = .command, .wire = "command", .sentinel = true,
        .setter_fn = "commandSetter",
    },
    .{
        .name = "font_family", .token = "font_family", .directive = "font-family-prop-inherit", .kind = .font_family,
        .config_type = "?[]const u8", .value_expr = ".{ .text = v }", .bridge = .font, .wire = "font_family", .sentinel = true,
        .setter_fn = "fontFamilySetter", .put_fn = "putFontFamily", .put_arg = "ff",
    },
    .{
        .name = "icon", .token = "icon", .directive = "icon-prop-inherit", .kind = .icon,
        .config_type = "?vm.NavIconSpec", .value_expr = ".{ .icon_element = v }", .bridge = .icon, .wire = "icon", .sentinel = true,
        .setter_fn = "iconSetter", .put_fn = "putIcon", .put_arg = "icon",
    },
    .{
        .name = "icon_source", .token = "icon_source", .directive = "icon-source-prop-inherit", .kind = .icon_source,
        .config_type = "?vm.NavIconSpec", .value_expr = ".{ .icon_element = v }", .bridge = .icon_source, .wire = "icon_source", .sentinel = true,
        .setter_fn = "iconSourceSetter", .put_fn = "putIconSource", .put_arg = "icon_source",
    },
    .{
        .name = "element_ref", .token = "element_ref", .directive = "element-ref-prop-inherit", .kind = .element_ref,
        .config_type = "?[]const u8", .value_expr = ".{ .text = v }", .bridge = .element_ref, .wire = "element_ref", .sentinel = true,
        .setter_fn = "elementRefSetter", .put_fn = "putElementRef", .put_arg = "target", .put_arg_optional = true,
    },
    .{
        .name = "template", .token = "template", .directive = "root-template-prop-inherit", .kind = .root_template,
        .config_type = "", .value_expr = "", .bridge = .template, .wire = "", .sentinel = true,
    },
    .{
        .name = "selector", .token = "selector", .directive = "selector-prop-inherit", .kind = .selector,
        .config_type = "?vm.SelectorSpec", .value_expr = ".{ .selector = vm.toIRSelector(ctx.aa(), v) }",
        .bridge = .selector, .wire = "selector", .sentinel = true,
        .setter_fn = "selectorSetter", .put_fn = "putSelector", .put_arg = "selector",
    },
};

pub fn fromDirective(directive: []const u8) ?Spec {
    for (defs) |d| if (std.mem.eql(u8, d.directive, directive)) return d;
    return null;
}

pub fn fromKind(kind: Kind) ?Spec {
    for (defs) |d| if (d.kind == kind) return d;
    return null;
}

pub fn fromName(name: []const u8) ?Spec {
    for (defs) |d| if (std.mem.eql(u8, d.name, name)) return d;
    return null;
}

pub fn isSentinel(kind: Kind) bool {
    if (fromKind(kind)) |d| return d.sentinel;
    return false;
}

test "shape_spec covers every DSL inherit directive" {
    const directives = [_][]const u8{
        "brush-prop-inherit", "struct-prop-inherit", "iref-bool-prop-inherit",
        "items-source-prop-inherit", "template-prop-inherit", "uri-prop-inherit",
        "command-prop-inherit", "font-family-prop-inherit", "icon-prop-inherit",
        "icon-source-prop-inherit", "element-ref-prop-inherit", "root-template-prop-inherit", "selector-prop-inherit",
    };
    for (directives) |d| try std.testing.expect(fromDirective(d) != null);
    try std.testing.expect(fromDirective("prop-order-inherit") == null);
    try std.testing.expect(isSentinel(.uri));
    try std.testing.expect(isSentinel(.element_ref));
    try std.testing.expect(isSentinel(.root_template));
    try std.testing.expect(!isSentinel(.template));
    try std.testing.expectEqualStrings("template", fromDirective("root-template-prop-inherit").?.token);
}

const std = @import("std");

const gir = @import("zigwinui_core").graph_ir;
const Node = gir.TypeNode;
const shortOf = @import("zigwinui_core").name_util.shortName;

pub const Shape = enum {
    bool_,
    number,
    flag,
    enum_,
    text,
    content,
    manual,
    brush,
    struct_,
    iref_bool,
    items_source,
    template,

    pub fn name(self: Shape) []const u8 {
        return switch (self) {
            .bool_ => "bool",
            .number => "number",
            .flag => "flag",
            .enum_ => "enum",
            .text => "text",
            .content => "content",
            .manual => "manual",
            .brush => "brush",
            .struct_ => "struct",
            .iref_bool => "iref_bool",
            .items_source => "items_source",
            .template => "template",
        };
    }

    pub fn manifestToken(self: Shape) []const u8 {
        return switch (self) {
            .manual => "text",
            else => self.name(),
        };
    }
};

pub fn structTag(type_ref: []const u8) ?[]const u8 {
    const short = if (std.mem.lastIndexOfScalar(u8, type_ref, '.')) |d| type_ref[d + 1 ..] else type_ref;
    if (std.mem.eql(u8, short, "Thickness")) return "thickness";
    if (std.mem.eql(u8, short, "CornerRadius")) return "corner_radius";
    if (std.mem.eql(u8, short, "FontWeight")) return "font_weight";
    if (std.mem.eql(u8, short, "Color")) return "color";
    return null;
}

pub const FactProperty = struct {
    prop: *const gir.PropertyFact,
    owner: []const u8,
    origin: gir.PropertyOrigin,
    depth: usize,
    shape: Shape,
    expressible: bool,
    getter_only: bool,
};

pub const CollectOptions = struct {
    include_inherited: bool = true,
    include_getter_only: bool = false,
    max_depth: usize = 32,
};

pub fn suggest(
    elem: ?u8,
    type_ref: []const u8,
    index: *const std.StringHashMapUnmanaged(*const Node),
) Shape {
    const e = elem orelse return .manual;
    return switch (e) {
        0x02 => .bool_,
        0x0c, 0x0d => .number,
        0x06, 0x07, 0x08, 0x09 => .flag,
        0x0e => .text,
        0x1c => .content,
        0x11 => blk: {
            if (type_ref.len != 0) {
                if (index.get(type_ref)) |vh| {
                    if (vh.enumMembers) |vals| {
                        if (vals.len > 0) break :blk .enum_;
                    }
                    if (vh.structFields.len > 0) break :blk .manual;
                }
            }
            break :blk .enum_;
        },
        0x12 => .manual,
        0x15 => .manual,
        0x01 => .manual,
        else => .manual,
    };
}

pub fn collect(
    a: std.mem.Allocator,
    index: *const std.StringHashMapUnmanaged(*const Node),
    node: *const Node,
    opts: CollectOptions,
) ![]FactProperty {
    const collected = try gir.collectProperties(a, index, node, .{
        .include_inherited = opts.include_inherited,
        .max_depth = opts.max_depth,
    });
    var out: std.ArrayListUnmanaged(FactProperty) = .empty;
    for (collected) |cp| {
        const p = cp.prop;
        const getter_only = p.put.len == 0;
        if (getter_only and !opts.include_getter_only) continue;

        const raw_shape = suggest(p.returnElem, p.typeRef, index);
        try out.append(a, .{
            .prop = p,
            .owner = cp.owner,
            .origin = cp.origin,
            .depth = cp.depth,
            .shape = raw_shape,
            .expressible = raw_shape != .manual,
            .getter_only = getter_only,
        });
    }
    return out.toOwnedSlice(a);
}

pub fn emitDraft(
    w: *std.Io.Writer,
    a: std.mem.Allocator,
    index: *const std.StringHashMapUnmanaged(*const Node),
    node: *const Node,
    opts: CollectOptions,
) !void {
    const short = shortOf(node.full);
    try w.print("control {s} {s} {s}\n", .{ node.full, short, short });
    if (node.activatable or node.composable) {} else {
        try w.print("# TODO activation {s} instance (no activatable/composable fact)\n", .{short});
    }

    const facts = try collect(a, index, node, opts);
    var slot: usize = 0;
    for (facts) |f| {
        const p = f.prop;
        const prop_token = if (p.iface.len != 0)
            try std.fmt.allocPrint(a, "{s}.{s}", .{ p.iface, p.name })
        else
            p.name;
        const origin_note = switch (f.origin) {
            .own => "own",
            .inherited => try std.fmt.allocPrint(a, "inherited(d={d},{s})", .{ f.depth, f.owner }),
        };
        try w.print("prop {s} {d} {s} {s}  # {s}{s}\n", .{
            short,                                                     slot, prop_token, f.shape.manifestToken(), origin_note,
            if (f.expressible) "" else " [NOT expressible -> manual]",
        });
        if (!f.expressible) {
            try w.print("manual {s} {d}\n", .{ short, slot });
        }
        slot += 1;
    }

    try w.print("children {s} none  # TODO real children strategy (panel/items_host/...)\n", .{short});
    try w.print("# TODO: DSL decisions NOT derivable from WinMD — slot order (ABI), payload/event,\n", .{});
    try w.print("#       required/key-field/field-alias, children strategy, manual-control,\n", .{});
    try w.print("#       XamlTargetType (3rd control column). Review every line before merging.\n", .{});
}

fn fixtureGraph(a: std.mem.Allocator) !gir.Graph {
    return std.json.parseFromSliceLeaky(gir.Graph, a,
        \\{"version":"2.6.5.0","types":[
        \\{"full":"Demo.IChild","kind":"interface","extends":"","properties":[]},
        \\{"full":"Demo.IBase","kind":"interface","extends":"","properties":[]},
        \\{"full":"Demo.Mode","kind":"enum_type","extends":"","properties":[],"enumMembers":[{"name":"A","value":0}]},
        \\{"full":"Demo.Base","kind":"class","extends":"","interfaces":["Demo.IBase"],"properties":[
        \\  {"name":"Flag","iface":"Demo.IBase","put":"p","returnElem":2},
        \\  {"name":"Text","iface":"Demo.IBase","put":"p","returnElem":14},
        \\  {"name":"GetOnly","iface":"Demo.IBase","get":"g","put":""}]},
        \\{"full":"Demo.Child","kind":"class","extends":"Demo.Base","interfaces":["Demo.IChild"],"properties":[
        \\  {"name":"Mode","iface":"Demo.IChild","put":"p","returnElem":17,"typeRef":"Demo.Mode"},
        \\  {"name":"Obj","iface":"Demo.IChild","put":"p","returnElem":18},
        \\  {"name":"Flag","iface":"Demo.IChild","put":"p","returnElem":2}]}
        \\]}
    , .{ .ignore_unknown_fields = true, .allocate = .alloc_if_needed });
}

test "property_facts suggest maps element bytes to shapes" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const g = try fixtureGraph(a);
    const index = try gir.byFull(a, g);

    try std.testing.expectEqual(Shape.bool_, suggest(0x02, "", &index));
    try std.testing.expectEqual(Shape.number, suggest(0x0d, "", &index));
    try std.testing.expectEqual(Shape.flag, suggest(0x08, "", &index));
    try std.testing.expectEqual(Shape.text, suggest(0x0e, "", &index));
    try std.testing.expectEqual(Shape.content, suggest(0x1c, "", &index));
    try std.testing.expectEqual(Shape.manual, suggest(0x12, "", &index));
    try std.testing.expectEqual(Shape.manual, suggest(0x15, "", &index));
    try std.testing.expectEqual(Shape.enum_, suggest(0x11, "Demo.Mode", &index));
    try std.testing.expectEqual(Shape.enum_, suggest(0x11, "Missing.Type", &index));
}

test "property_facts collect filters getters and marks origin" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const g = try fixtureGraph(a);
    const index = try gir.byFull(a, g);
    const child = index.get("Demo.Child").?;

    const own = try collect(a, &index, child, .{ .include_inherited = false });
    try std.testing.expectEqual(@as(usize, 3), own.len);
    try std.testing.expectEqual(Shape.enum_, own[0].shape);
    try std.testing.expect(own[0].expressible);
    try std.testing.expectEqual(Shape.manual, own[1].shape);
    try std.testing.expect(!own[1].expressible);
    try std.testing.expectEqual(gir.PropertyOrigin.own, own[0].origin);

    const full = try collect(a, &index, child, .{});
    try std.testing.expectEqual(@as(usize, 5), full.len);
    var inherited_count: usize = 0;
    for (full) |f| {
        if (f.origin == .inherited) {
            inherited_count += 1;
            try std.testing.expectEqualStrings("Demo.Base", f.owner);
        }
        try std.testing.expect(!f.getter_only);
    }
    try std.testing.expectEqual(@as(usize, 2), inherited_count);

    const with_getters = try collect(a, &index, child, .{ .include_getter_only = true });
    var saw_getter_only = false;
    for (with_getters) |f| {
        if (f.getter_only) saw_getter_only = true;
    }
    try std.testing.expect(saw_getter_only);
}

test "property_facts emitDraft emits control/prop/manual + decision TODOs" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const g = try fixtureGraph(a);
    const index = try gir.byFull(a, g);
    const child = index.get("Demo.Child").?;

    var w = std.Io.Writer.Allocating.init(a);
    defer w.deinit();
    try emitDraft(&w.writer, a, &index, child, .{ .include_inherited = false });

    const text = w.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "control Demo.Child Child Child") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "prop Child 0 Demo.IChild.Mode enum") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "prop Child 1 Demo.IChild.Obj text") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "manual Child 1") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "children Child none") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "TODO") != null);
}

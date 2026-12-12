const std = @import("std");

const gir = @import("zigwinui_core").graph_ir;
const shortOf = @import("zigwinui_core").name_util.shortName;

const facts = @import("property_facts.zig");
const spec = @import("shape_spec.zig");

pub const Error = error{
    BadArguments,
    BadOverrides,
    BadManifest,
    TypeNotFound,
    NotInProjection,
    InterfaceNotInProjection,
    AmbiguousClass,
    UnsupportedStructType,
} || std.mem.Allocator.Error || std.Io.Error;

const ClassMap = struct {
    full: []const u8,
    target: []const u8,
};

const PropSlot = struct {
    slot: usize,
    token: []const u8,
};

const InheritKind = spec.Kind;

const InheritOrder = struct {
    iface: []const u8,
    kind: InheritKind = .plain,
    props: std.ArrayListUnmanaged([]const u8) = .empty,
};

const Overrides = struct {
    class_maps: std.StringHashMapUnmanaged(ClassMap) = .empty,
    prop_orders: std.StringHashMapUnmanaged(std.ArrayListUnmanaged(PropSlot)) = .empty,
    prop_order_inherits: std.ArrayListUnmanaged(InheritOrder) = .empty,
    shape_overrides: std.StringHashMapUnmanaged([]const u8) = .empty,
    manual_props: std.StringHashMapUnmanaged(void) = .empty,
};

const decision_kinds = [_][]const u8{
    "children",       "slot",              "items",   "activation",
    "default_style",  "default_style_key", "style",   "manual-control",
    "manual-value",   "event",             "payload", "required",
    "key-field",      "payload-order",     "order",   "field-alias",
    "virtualization",
};

fn pairKey(a: std.mem.Allocator, short: []const u8, token: []const u8) ![]const u8 {
    return std.fmt.allocPrint(a, "{s}\x00{s}", .{ short, token });
}

fn parseOverrides(a: std.mem.Allocator, data: []const u8) !Overrides {
    var ov: Overrides = .{};
    var lines = std.mem.splitScalar(u8, data, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \t\r");
        if (line.len == 0 or line[0] == '#') continue;
        var words = std.mem.tokenizeAny(u8, line, " \t");
        const kind = words.next() orelse return error.BadOverrides;
        if (std.mem.eql(u8, kind, "class-map")) {
            const short = words.next() orelse return error.BadOverrides;
            const full = words.next() orelse return error.BadOverrides;
            const target = words.next() orelse return error.BadOverrides;
            try ov.class_maps.put(a, try a.dupe(u8, short), .{
                .full = try a.dupe(u8, full),
                .target = try a.dupe(u8, target),
            });
        } else if (std.mem.eql(u8, kind, "prop-order")) {
            const short = try a.dupe(u8, words.next() orelse return error.BadOverrides);
            var props: std.ArrayListUnmanaged(PropSlot) = .empty;
            while (words.next()) |entry| {
                const colon = std.mem.lastIndexOfScalar(u8, entry, ':') orelse return error.BadOverrides;
                const slot = std.fmt.parseInt(usize, entry[0..colon], 10) catch return error.BadOverrides;
                try props.append(a, .{ .slot = slot, .token = try a.dupe(u8, entry[colon + 1 ..]) });
            }
            try ov.prop_orders.put(a, short, props);
        } else if (std.mem.eql(u8, kind, "prop-order-inherit") or spec.fromDirective(kind) != null) {
            const ik: InheritKind = if (spec.fromDirective(kind)) |d| d.kind else .plain;
            const iface = try a.dupe(u8, words.next() orelse return error.BadOverrides);
            var props: std.ArrayListUnmanaged([]const u8) = .empty;
            while (words.next()) |p| try props.append(a, try a.dupe(u8, p));
            if (props.items.len == 0) return error.BadOverrides;
            try ov.prop_order_inherits.append(a, .{ .iface = iface, .kind = ik, .props = props });
        } else if (std.mem.eql(u8, kind, "shape-override")) {
            const short = words.next() orelse return error.BadOverrides;
            const token = words.next() orelse return error.BadOverrides;
            const shape = words.next() orelse return error.BadOverrides;
            try ov.shape_overrides.put(a, try pairKey(a, short, token), try a.dupe(u8, shape));
        } else if (std.mem.eql(u8, kind, "manual-prop")) {
            const short = words.next() orelse return error.BadOverrides;
            const token = words.next() orelse return error.BadOverrides;
            try ov.manual_props.put(a, try pairKey(a, short, token), {});
        } else return error.BadOverrides;
    }
    return ov;
}

fn parseRoster(a: std.mem.Allocator, data: []const u8) !std.ArrayListUnmanaged([]const u8) {
    var roster: std.ArrayListUnmanaged([]const u8) = .empty;
    var seen: std.StringHashMapUnmanaged(void) = .empty;
    var lines = std.mem.splitScalar(u8, data, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \t\r");
        if (line.len == 0 or line[0] == '#') continue;
        if (seen.contains(line)) return error.BadRoster;
        try seen.put(a, try a.dupe(u8, line), {});
        try roster.append(a, try a.dupe(u8, line));
    }
    return roster;
}

fn validateDecisions(data: []const u8, roster: []const []const u8) !void {
    var lines = std.mem.splitScalar(u8, data, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \t\r");
        if (line.len == 0 or line[0] == '#') continue;
        var words = std.mem.tokenizeAny(u8, line, " \t");
        const kind = words.next() orelse continue;
        var known = false;
        for (decision_kinds) |k| {
            if (std.mem.eql(u8, k, kind)) {
                known = true;
                break;
            }
        }
        if (!known) continue;
        const short = words.next() orelse continue;
        var found = false;
        for (roster) |r| {
            if (std.mem.eql(u8, r, short)) {
                found = true;
                break;
            }
        }
        if (!found) return error.DecisionNotInRoster;
    }
}

const Resolved = struct { full: []const u8, target: []const u8 };

fn resolveClass(a: std.mem.Allocator, index: *const std.StringHashMapUnmanaged(*const gir.TypeNode), projection: []const u8, ov: *const Overrides, short: []const u8) !Resolved {
    var resolved: Resolved = undefined;
    if (ov.class_maps.get(short)) |cm| {
        resolved = .{ .full = cm.full, .target = cm.target };
    } else {
        var found: ?*const gir.TypeNode = null;
        var it = index.iterator();
        while (it.next()) |entry| {
            if (!std.mem.eql(u8, entry.value_ptr.*.kind, "class")) continue;
            if (!std.mem.eql(u8, shortOf(entry.key_ptr.*), short)) continue;
            if (std.mem.startsWith(u8, entry.key_ptr.*, "Microsoft.UI.Xaml.")) {
                found = entry.value_ptr.*;
                break;
            }
            if (found == null) found = entry.value_ptr.*;
        }
        const node = found orelse return error.TypeNotFound;
        resolved = .{ .full = node.full, .target = short };
    }
    if (index.get(resolved.full) == null) return error.TypeNotFound;
    const probe = try std.fmt.allocPrint(a, "\"{s}\"", .{resolved.full});
    if (std.mem.indexOf(u8, projection, probe) == null) return error.NotInProjection;
    return resolved;
}

fn derive(index: *const std.StringHashMapUnmanaged(*const gir.TypeNode), node: *const gir.TypeNode, token: []const u8) !struct { shape: facts.Shape, graph_manual: bool, found: bool } {
    const name = if (std.mem.lastIndexOfScalar(u8, token, '.')) |dot| token[dot + 1 ..] else token;
    const iface: []const u8 = if (std.mem.lastIndexOfScalar(u8, token, '.')) |dot| token[0..dot] else "";

    var pf: ?*const gir.PropertyFact = if (iface.len != 0) gir.propertyOn(node, iface, name) else null;
    if (pf == null and iface.len != 0) {
        var it = index.iterator();
        while (it.next()) |entry| {
            if (!std.mem.eql(u8, entry.key_ptr.*, iface)) continue;
            pf = gir.propertyOn(entry.value_ptr.*, iface, name);
            if (pf != null) break;
        }
    }
    if (pf == null) {
        for (node.interfaces) |iname| {
            if (gir.propertyOn(node, iname, name)) |candidate| {
                pf = candidate;
                break;
            }
        }
    }
    const p = pf orelse return .{ .shape = .manual, .graph_manual = true, .found = false };
    const shape = facts.suggest(p.returnElem, p.typeRef, index);
    return .{ .shape = shape, .graph_manual = shape == .manual, .found = true };
}

fn inheritsInterface(index: *const std.StringHashMapUnmanaged(*const gir.TypeNode), node: *const gir.TypeNode, iface: []const u8) bool {
    var current: ?*const gir.TypeNode = node;
    var depth: usize = 0;
    while (current) |n| {
        for (n.interfaces) |iname| if (std.mem.eql(u8, iname, iface)) return true;
        if (n.extends.len == 0 or depth > 64) return false;
        current = index.get(n.extends);
        depth += 1;
    }
    return false;
}

fn lessInherit(_: void, l: InheritOrder, r: InheritOrder) bool {
    const lu = spec.isSentinel(l.kind);
    const ru = spec.isSentinel(r.kind);
    if (lu != ru) return !lu;
    const ord = std.mem.order(u8, l.iface, r.iface);
    if (ord != .eq) return ord == .lt;
    return @intFromEnum(l.kind) < @intFromEnum(r.kind);
}

fn isIdentChar(c: u8) bool {
    return (c >= 'a' and c <= 'z') or (c >= 'A' and c <= 'Z') or (c >= '0' and c <= '9') or c == '_';
}

fn projectionHasConst(projection: []const u8, name: []const u8) bool {
    const needle = "pub const ";
    var pos: usize = 0;
    while (std.mem.indexOfPos(u8, projection, pos, needle)) |base| {
        const start = base + needle.len;
        if (std.mem.startsWith(u8, projection[start..], name)) {
            const after = start + name.len;
            if (after >= projection.len or !isIdentChar(projection[after])) return true;
        }
        pos = start;
    }
    return false;
}

fn addInterface(a: std.mem.Allocator, seen: *std.StringHashMapUnmanaged(void), missing: *std.ArrayListUnmanaged([]const u8), projection: []const u8, full: []const u8) !void {
    const short = shortOf(full);
    if (short.len == 0 or seen.contains(short)) return;
    try seen.put(a, try a.dupe(u8, short), {});
    const iid = try std.fmt.allocPrint(a, "IID_{s}", .{short});
    const vtbl = try std.fmt.allocPrint(a, "{s}_Vtbl", .{short});
    if (!projectionHasConst(projection, iid) or !projectionHasConst(projection, vtbl)) {
        try missing.append(a, try a.dupe(u8, short));
    }
}

fn collectMissingInterfaces(a: std.mem.Allocator, projection: []const u8, human: []const u8, overrides: []const u8) !std.ArrayListUnmanaged([]const u8) {
    var seen: std.StringHashMapUnmanaged(void) = .empty;
    var missing: std.ArrayListUnmanaged([]const u8) = .empty;

    var lines = std.mem.splitScalar(u8, overrides, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \t\r");
        if (line.len == 0 or line[0] == '#') continue;
        var words = std.mem.tokenizeAny(u8, line, " \t");
        const kind = words.next() orelse continue;
        if (std.mem.eql(u8, kind, "prop-order")) {
            _ = words.next();
            while (words.next()) |entry| {
                const colon = std.mem.lastIndexOfScalar(u8, entry, ':') orelse continue;
                const token = entry[colon + 1 ..];
                const dot = std.mem.lastIndexOfScalar(u8, token, '.') orelse continue;
                try addInterface(a, &seen, &missing, projection, token[0..dot]);
            }
        } else if (std.mem.eql(u8, kind, "prop-order-inherit") or spec.fromDirective(kind) != null) {
            const iface = words.next() orelse continue;
            try addInterface(a, &seen, &missing, projection, iface);
        } else if (std.mem.eql(u8, kind, "shape-override") or std.mem.eql(u8, kind, "manual-prop")) {
            _ = words.next();
            const token = words.next() orelse continue;
            const dot = std.mem.lastIndexOfScalar(u8, token, '.') orelse continue;
            try addInterface(a, &seen, &missing, projection, token[0..dot]);
        }
    }

    lines = std.mem.splitScalar(u8, human, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \t\r");
        if (line.len == 0 or line[0] == '#') continue;
        var words = std.mem.tokenizeAny(u8, line, " \t");
        const kind = words.next() orelse continue;
        if (!std.mem.eql(u8, kind, "slot")) continue;
        _ = words.next();
        _ = words.next();
        _ = words.next();
        const token = words.next() orelse continue;
        const colon = std.mem.lastIndexOfScalar(u8, token, ':') orelse continue;
        try addInterface(a, &seen, &missing, projection, token[0..colon]);
    }

    return missing;
}

fn validateInterfaces(a: std.mem.Allocator, projection: []const u8, human: []const u8, overrides: []const u8) !void {
    const missing = try collectMissingInterfaces(a, projection, human, overrides);
    if (missing.items.len == 0) return;
    std.debug.print("gen-manifest-facts: interfaces missing from zig-winui projection:", .{});
    for (missing.items) |short| std.debug.print(" {s}", .{short});
    std.debug.print("\n", .{});
    return error.InterfaceNotInProjection;
}

pub fn generate(
    a: std.mem.Allocator,
    w: *std.Io.Writer,
    index: *const std.StringHashMapUnmanaged(*const gir.TypeNode),
    projection_data: []const u8,
    human_data: []const u8,
    overrides_data: []const u8,
    roster_data: []const u8,
) !usize {
    const ov = try parseOverrides(a, overrides_data);
    const roster = try parseRoster(a, roster_data);
    try validateDecisions(human_data, roster.items);
    try validateInterfaces(a, projection_data, human_data, overrides_data);

    const inherits = try a.dupe(InheritOrder, ov.prop_order_inherits.items);
    std.mem.sort(InheritOrder, inherits, {}, lessInherit);
    const matched = try a.alloc(bool, inherits.len);
    @memset(matched, false);
    for (inherits) |inh| {
        const inode = index.get(inh.iface) orelse return error.BadOverrides;
        for (inh.props.items) |p| {
            if (gir.propertyOn(inode, inh.iface, p) == null) return error.BadOverrides;
        }
    }

    try w.writeAll(
        \\# GENERATED fact layer of the control manifest — DO NOT EDIT.
        \\# Regenerate with: zig build gen-manifest-facts
        \\# Source of truth: WinMD graph + zig-winui full projection + gen/controls.txt
        \\# (DSL decisions) + gen/controls.overrides.txt (slot order / shape / manual).
        \\# Directive grammar is a subset of controls.txt: control / prop / manual.
        \\
    );

    for (roster.items) |short| {
        const resolved = try resolveClass(a, index, projection_data, &ov, short);
        const node = index.get(resolved.full) orelse return error.TypeNotFound;
        try w.print("control {s} {s} {s}\n", .{ resolved.full, short, resolved.target });

        var effective: std.ArrayListUnmanaged(PropSlot) = .empty;
        if (ov.prop_orders.get(short)) |list| try effective.appendSlice(a, list.items);

        var kind_tokens: std.StringHashMapUnmanaged(InheritKind) = .empty;
        var merged_kinds: std.StringHashMapUnmanaged(InheritKind) = .empty;
        var struct_tags: std.StringHashMapUnmanaged([]const u8) = .empty;
        var seen_slots: std.AutoHashMapUnmanaged(usize, void) = .empty;
        var seen_tokens: std.StringHashMapUnmanaged(void) = .empty;
        var next_slot: usize = 0;
        for (effective.items) |ps| {
            if (seen_slots.contains(ps.slot)) return error.BadOverrides;
            try seen_slots.put(a, ps.slot, {});
            try seen_tokens.put(a, ps.token, {});
            if (ps.slot >= next_slot) next_slot = ps.slot + 1;
        }

        for (inherits, 0..) |inh, ii| {
            if (!inheritsInterface(index, node, inh.iface)) continue;
            matched[ii] = true;
            for (inh.props.items) |p| {
                const token = try std.fmt.allocPrint(a, "{s}.{s}", .{ inh.iface, p });
                if (seen_tokens.contains(token)) {
                    if (inh.kind == .plain) continue;
                    const pkey = try pairKey(a, short, token);
                    if (ov.shape_overrides.contains(pkey) or ov.manual_props.contains(pkey)) continue;
                    if (merged_kinds.contains(pkey)) continue;
                    try merged_kinds.put(a, pkey, inh.kind);
                    if (inh.kind == .struct_) {
                        const inode = index.get(inh.iface) orelse return error.BadOverrides;
                        const pf = gir.propertyOn(inode, inh.iface, p) orelse return error.BadOverrides;
                        const tag = facts.structTag(pf.typeRef) orelse return error.UnsupportedStructType;
                        try struct_tags.put(a, pkey, tag);
                    }
                    continue;
                }
                const slot = next_slot;
                next_slot += 1;
                try effective.append(a, .{ .slot = slot, .token = token });
                try seen_slots.put(a, slot, {});
                try seen_tokens.put(a, token, {});
                const pkey = try pairKey(a, short, token);
                try kind_tokens.put(a, pkey, inh.kind);
                if (inh.kind == .struct_) {
                    const inode = index.get(inh.iface) orelse return error.BadOverrides;
                    const pf = gir.propertyOn(inode, inh.iface, p) orelse return error.BadOverrides;
                    const tag = facts.structTag(pf.typeRef) orelse return error.UnsupportedStructType;
                    try struct_tags.put(a, pkey, tag);
                }
            }
        }

        for (effective.items) |ps| {
            const d = try derive(index, node, ps.token);
            const pkey = try pairKey(a, short, ps.token);
            const ik = kind_tokens.get(pkey) orelse merged_kinds.get(pkey) orelse .plain;
            var shape_name: []const u8 = undefined;
            var line_has_tag = false;
            var struct_tag: []const u8 = "";
            if (spec.fromKind(ik)) |sd| {
                shape_name = sd.token;
                if (ik == .struct_) {
                    struct_tag = struct_tags.get(pkey) orelse return error.UnsupportedStructType;
                    line_has_tag = true;
                }
            } else {
                shape_name = ov.shape_overrides.get(pkey) orelse (if (d.found) d.shape.manifestToken() else "text");
            }
            if (line_has_tag) {
                try w.print("prop {s} {d} {s} {s} {s}\n", .{ short, ps.slot, ps.token, shape_name, struct_tag });
            } else {
                try w.print("prop {s} {d} {s} {s}\n", .{ short, ps.slot, ps.token, shape_name });
            }
            const manual_ik = kind_tokens.get(pkey) orelse .plain;
            if (manual_ik != .plain or d.graph_manual or ov.manual_props.contains(pkey)) {
                try w.print("manual {s} {d}\n", .{ short, ps.slot });
            }
        }
    }
    for (matched) |m| if (!m) return error.BadOverrides;
    return roster.items.len;
}

pub fn main(init: std.process.Init) !void {
    const a = init.arena.allocator();
    const argv = try init.minimal.args.toSlice(a);
    if (argv.len != 8) {
        std.debug.print("usage: zigwinui-reactor-gen-manifest-facts <graph.json> <controls.txt> <out.txt> <version> <projection.zig> <overrides.txt> <roster.txt>\n", .{});
        return error.BadArguments;
    }
    const io = init.io;
    const cwd = std.Io.Dir.cwd();

    const graph = try gir.load(a, io, cwd, argv[1]);
    try gir.requireVersion(graph, argv[4]);
    const index = try gir.byFull(a, graph);

    const projection_data = try cwd.readFileAlloc(io, argv[5], a, .limited(64 << 20));
    const human_data = try cwd.readFileAlloc(io, argv[2], a, .limited(1 << 20));
    const overrides_data = try cwd.readFileAlloc(io, argv[6], a, .limited(1 << 20));
    const roster_data = try cwd.readFileAlloc(io, argv[7], a, .limited(1 << 20));

    try validateInterfaces(a, projection_data, human_data, overrides_data);

    var mem = std.Io.Writer.Allocating.init(a);
    defer mem.deinit();
    const count = try generate(a, &mem.writer, &index, projection_data, human_data, overrides_data, roster_data);

    var file = try cwd.createFile(io, argv[3], .{ .truncate = true });
    defer file.close(io);
    var buf: [16384]u8 = undefined;
    var fw = file.writer(io, &buf);
    try fw.interface.writeAll(mem.written());
    try fw.interface.flush();
    std.debug.print("gen-manifest-facts: wrote {s} ({d} controls, derived fact layer)\n", .{ argv[3], count });
}

fn fixtureGraph(a: std.mem.Allocator) !gir.Graph {
    return std.json.parseFromSliceLeaky(gir.Graph, a,
        \\{"version":"2.6.5.0","types":[
        \\{"full":"Demo.IChild","kind":"interface","extends":"","properties":[
        \\  {"name":"Mode","iface":"Demo.IChild","get":"g","put":"p","returnElem":17,"typeRef":"Demo.Mode"},
        \\  {"name":"Obj","iface":"Demo.IChild","get":"g","put":"p","returnElem":18},
        \\  {"name":"Flag","iface":"Demo.IChild","get":"g","put":"p","returnElem":2}]},
        \\{"full":"Demo.Mode","kind":"enum_type","extends":"","properties":[],"enumMembers":[{"name":"A","value":0}]},
        \\{"full":"Demo.Child","kind":"class","extends":"","interfaces":["Demo.IChild"],"properties":[]}
        \\]}
    , .{ .ignore_unknown_fields = true, .allocate = .alloc_if_needed });
}

const fixture_projection =
    "pub const class_id_Child = \"Demo.Child\";\n" ++
    "pub const IID_IChild = 0;\n" ++
    "pub const IChild_Vtbl = 0;\n";

test "generate derives shapes and manual from graph and overrides" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const g = try fixtureGraph(a);
    const index = try gir.byFull(a, g);

    const decisions =
        \\children Child none
        \\
    ;
    const overrides =
        \\class-map Child Demo.Child Child
        \\prop-order Child 0:Demo.IChild.Mode 2:Demo.IChild.Obj 5:Demo.IChild.Flag
        \\manual-prop Child Demo.IChild.Flag
        \\
    ;
    var w = std.Io.Writer.Allocating.init(a);
    defer w.deinit();
    const n = try generate(a, &w.writer, &index, fixture_projection, decisions, overrides, "Child\n");
    try std.testing.expectEqual(@as(usize, 1), n);
    const text = w.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "control Demo.Child Child Child") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "prop Child 0 Demo.IChild.Mode enum") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "prop Child 2 Demo.IChild.Obj text") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "manual Child 2") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "prop Child 5 Demo.IChild.Flag bool") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "manual Child 5") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "children") == null);
}

test "generate honors shape overrides" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const g = try fixtureGraph(a);
    const index = try gir.byFull(a, g);

    const decisions =
        \\children Child none
        \\
    ;
    const overrides =
        \\class-map Child Demo.Child Child
        \\prop-order Child 0:Demo.IChild.Mode
        \\shape-override Child Demo.IChild.Mode text
        \\
    ;
    var w = std.Io.Writer.Allocating.init(a);
    defer w.deinit();
    _ = try generate(a, &w.writer, &index, fixture_projection, decisions, overrides, "Child\n");
    try std.testing.expect(std.mem.indexOf(u8, w.written(), "prop Child 0 Demo.IChild.Mode text") != null);
}

test "generate rejects a class absent from the projection" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const g = try fixtureGraph(a);
    const index = try gir.byFull(a, g);

    const decisions =
        \\children Child none
        \\
    ;
    const overrides =
        \\class-map Child Demo.Child Child
        \\
    ;
    var w = std.Io.Writer.Allocating.init(a);
    defer w.deinit();
    try std.testing.expectError(error.NotInProjection, generate(a, &w.writer, &index, "", decisions, overrides, "Child\n"));
}

test "roster fixes fact order independent of decision order" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const g = try std.json.parseFromSliceLeaky(gir.Graph, a,
        \\{"version":"2.6.5.0","types":[
        \\{"full":"Demo.IA","kind":"interface","extends":"","properties":[]},
        \\{"full":"Demo.A","kind":"class","extends":"","interfaces":["Demo.IA"],"properties":[]},
        \\{"full":"Demo.B","kind":"class","extends":"","interfaces":["Demo.IA"],"properties":[]}
        \\]}
    , .{ .ignore_unknown_fields = true, .allocate = .alloc_if_needed });
    const index = try gir.byFull(a, g);
    const projection = "pub const class_id_A = \"Demo.A\";\npub const class_id_B = \"Demo.B\";\n";
    const overrides = "class-map A Demo.A A\nclass-map B Demo.B B\n";

    var first = std.Io.Writer.Allocating.init(a);
    defer first.deinit();
    _ = try generate(a, &first.writer, &index, projection, "children B none\nchildren A none\n", overrides, "A\nB\n");
    var second = std.Io.Writer.Allocating.init(a);
    defer second.deinit();
    _ = try generate(a, &second.writer, &index, projection, "children A none\nchildren B none\n", overrides, "A\nB\n");
    try std.testing.expectEqualStrings(first.written(), second.written());

    const ai = std.mem.indexOf(u8, first.written(), "control Demo.A A A").?;
    const bi = std.mem.indexOf(u8, first.written(), "control Demo.B B B").?;
    try std.testing.expect(ai < bi);
}

test "generate rejects a decision whose short is absent from the roster" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const g = try fixtureGraph(a);
    const index = try gir.byFull(a, g);
    var w = std.Io.Writer.Allocating.init(a);
    defer w.deinit();
    try std.testing.expectError(error.DecisionNotInRoster, generate(a, &w.writer, &index, fixture_projection, "children Child none\n", "", "Other\n"));
}

test "validateInterfaces accepts interfaces present in the projection" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const overrides =
        \\class-map Child Demo.Child Child
        \\prop-order Child 0:Demo.IChild.Mode
        \\shape-override Child Demo.IChild.Mode text
        \\manual-prop Child Demo.IChild.Mode
        \\
    ;
    const human = "slot Child 0 content Demo.IChild:put_Content\n";
    try validateInterfaces(a, "pub const IID_IChild = 0;\npub const IChild_Vtbl = 0;\n", human, overrides);
}

test "validateInterfaces requires both IID and vtable declarations" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const overrides = "class-map Child Demo.Child Child\nprop-order Child 0:Demo.IChild.Mode\n";
    try std.testing.expectError(error.InterfaceNotInProjection, validateInterfaces(a, "pub const IID_IChild = 0;\n", "", overrides));
    try std.testing.expectError(error.InterfaceNotInProjection, validateInterfaces(a, "pub const IChild_Vtbl = 0;\n", "", overrides));
}

test "generate rejects interfaces absent from the projection" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const g = try fixtureGraph(a);
    const index = try gir.byFull(a, g);
    const overrides =
        \\class-map Child Demo.Child Child
        \\prop-order Child 0:Demo.IChild.Mode
        \\
    ;
    const human = "slot Child 0 content Demo.IOther:put_Content\n";
    const class_only_projection = "pub const class_id_Child = \"Demo.Child\";\n";
    const missing = try collectMissingInterfaces(a, class_only_projection, human, overrides);
    try std.testing.expectEqual(@as(usize, 2), missing.items.len);
    var w = std.Io.Writer.Allocating.init(a);
    defer w.deinit();
    try std.testing.expectError(error.InterfaceNotInProjection, generate(a, &w.writer, &index, class_only_projection, human, overrides, "Child\n"));
}

fn inheritFixtureGraph(a: std.mem.Allocator) !gir.Graph {
    return std.json.parseFromSliceLeaky(gir.Graph, a,
        \\{"version":"2.6.5.0","types":[
        \\{"full":"Demo.IBase","kind":"interface","extends":"","properties":[
        \\  {"name":"Flag","iface":"Demo.IBase","get":"g","put":"p","returnElem":2},
        \\  {"name":"Text","iface":"Demo.IBase","get":"g","put":"p","returnElem":14},
        \\  {"name":"Obj","iface":"Demo.IBase","get":"g","put":"p","returnElem":28}]},
        \\{"full":"Demo.IChild","kind":"interface","extends":"","properties":[
        \\  {"name":"Mode","iface":"Demo.IChild","get":"g","put":"p","returnElem":17,"typeRef":"Demo.Mode"}]},
        \\{"full":"Demo.Mode","kind":"enum_type","extends":"","properties":[],"enumMembers":[{"name":"A","value":0}]},
        \\{"full":"Demo.Base","kind":"class","extends":"","interfaces":["Demo.IBase"],"properties":[]},
        \\{"full":"Demo.Child","kind":"class","extends":"Demo.Base","interfaces":["Demo.IChild"],"properties":[]}
        \\]}
    , .{ .ignore_unknown_fields = true, .allocate = .alloc_if_needed });
}

const inherit_projection =
    "pub const class_id_Child = \"Demo.Child\";\n" ++
    "pub const IID_IBase = 0;\n" ++
    "pub const IBase_Vtbl = 0;\n" ++
    "pub const IID_IChild = 0;\n" ++
    "pub const IChild_Vtbl = 0;\n";

test "generate expands prop-order-inherit across base classes and appends slots" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const g = try inheritFixtureGraph(a);
    const index = try gir.byFull(a, g);

    const decisions = "children Child none\n";
    const overrides =
        \\class-map Child Demo.Child Child
        \\prop-order Child 0:Demo.IChild.Mode
        \\prop-order-inherit Demo.IBase Flag Text
        \\
    ;
    var w = std.Io.Writer.Allocating.init(a);
    defer w.deinit();
    const n = try generate(a, &w.writer, &index, inherit_projection, decisions, overrides, "Child\n");
    try std.testing.expectEqual(@as(usize, 1), n);
    const text = w.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "prop Child 0 Demo.IChild.Mode enum") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "prop Child 1 Demo.IBase.Flag bool") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "prop Child 2 Demo.IBase.Text text") != null);
}

test "prop-order-inherit skips tokens already declared explicitly" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const g = try inheritFixtureGraph(a);
    const index = try gir.byFull(a, g);

    const overrides =
        \\class-map Child Demo.Child Child
        \\prop-order Child 0:Demo.IChild.Mode 1:Demo.IBase.Flag
        \\prop-order-inherit Demo.IBase Flag Text
        \\
    ;
    var w = std.Io.Writer.Allocating.init(a);
    defer w.deinit();
    _ = try generate(a, &w.writer, &index, inherit_projection, "children Child none\n", overrides, "Child\n");
    const text = w.written();
    try std.testing.expectEqual(@as(usize, 1), std.mem.count(u8, text, "Demo.IBase.Flag"));
    try std.testing.expect(std.mem.indexOf(u8, text, "prop Child 2 Demo.IBase.Text text") != null);
}

test "inherit shape merges into an explicitly declared token without renumbering" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const g = try inheritFixtureGraph(a);
    const index = try gir.byFull(a, g);

    const overrides =
        \\class-map Child Demo.Child Child
        \\prop-order Child 0:Demo.IBase.Obj
        \\element-ref-prop-inherit Demo.IBase Obj
        \\
    ;
    var w = std.Io.Writer.Allocating.init(a);
    defer w.deinit();
    _ = try generate(a, &w.writer, &index, inherit_projection, "children Child none\n", overrides, "Child\n");
    const text = w.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "prop Child 0 Demo.IBase.Obj element_ref") != null);
    try std.testing.expectEqual(@as(usize, 1), std.mem.count(u8, text, "Demo.IBase.Obj"));
    try std.testing.expect(std.mem.indexOf(u8, text, "manual Child 0") == null);
}

test "explicit shape override wins over inherit shape" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const g = try inheritFixtureGraph(a);
    const index = try gir.byFull(a, g);

    const overrides =
        \\class-map Child Demo.Child Child
        \\prop-order Child 0:Demo.IBase.Obj
        \\shape-override Child Demo.IBase.Obj text
        \\element-ref-prop-inherit Demo.IBase Obj
        \\
    ;
    var w = std.Io.Writer.Allocating.init(a);
    defer w.deinit();
    _ = try generate(a, &w.writer, &index, inherit_projection, "children Child none\n", overrides, "Child\n");
    const text = w.written();
    try std.testing.expect(std.mem.indexOf(u8, text, "prop Child 0 Demo.IBase.Obj text") != null);
}

test "prop-order-inherit rejects a property absent from the interface" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const g = try inheritFixtureGraph(a);
    const index = try gir.byFull(a, g);

    const overrides =
        \\class-map Child Demo.Child Child
        \\prop-order-inherit Demo.IBase NotAProperty
        \\
    ;
    var w = std.Io.Writer.Allocating.init(a);
    defer w.deinit();
    try std.testing.expectError(error.BadOverrides, generate(a, &w.writer, &index, inherit_projection, "children Child none\n", overrides, "Child\n"));
}

test "prop-order-inherit requires the interface in the projection" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const g = try inheritFixtureGraph(a);
    const index = try gir.byFull(a, g);

    const overrides =
        \\class-map Child Demo.Child Child
        \\prop-order-inherit Demo.IBase Flag
        \\
    ;
    const projection = "pub const class_id_Child = \"Demo.Child\";\n";
    var w = std.Io.Writer.Allocating.init(a);
    defer w.deinit();
    try std.testing.expectError(error.InterfaceNotInProjection, generate(a, &w.writer, &index, projection, "children Child none\n", overrides, "Child\n"));
}

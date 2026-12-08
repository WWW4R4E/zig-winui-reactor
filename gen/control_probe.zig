const std = @import("std");

const gir = @import("zigwinui_core").graph_ir;
const Node = gir.TypeNode;
const shortOf = @import("zigwinui_core").name_util.shortName;
const sigmod = @import("zigwinui_core").sig;

const facts = @import("property_facts.zig");

const default_graph = "docs/winmd-graph.json";

const Suggestion = struct {
    shape: []const u8,
    manual: bool,
    note: []const u8,
};

fn suggest(a: std.mem.Allocator, elem: ?u8, type_ref: []const u8, index: *const std.StringHashMapUnmanaged(*const Node)) !Suggestion {
    const e = elem orelse return .{ .shape = "?", .manual = true, .note = "no return element decoded" };
    return switch (e) {
        0x02 => .{ .shape = "bool", .manual = false, .note = "" },
        0x0c, 0x0d => .{ .shape = "number", .manual = false, .note = "r4/r8 float" },
        0x06, 0x07, 0x08, 0x09 => .{ .shape = "flag", .manual = false, .note = "primitive integer -> flag (NOT number)" },
        0x0e => .{ .shape = "text", .manual = false, .note = "HSTRING" },
        0x1c => .{ .shape = "content", .manual = false, .note = "object; content only boxes strings -> prefer slot/manual for UIElement" },
        0x11 => blk: {
            if (type_ref.len != 0) {
                if (index.get(type_ref)) |vh| {
                    if (vh.enumMembers) |vals| {
                        if (vals.len > 0) break :blk .{ .shape = "enum", .manual = false, .note = try std.fmt.allocPrint(a, "real WinRT enum {s} ({d} members) -> auto-projected", .{ type_ref, vals.len }) };
                    }
                    if (vh.structFields.len > 0) break :blk .{ .shape = "manual", .manual = true, .note = try std.fmt.allocPrint(a, "VALUETYPE {s} is a struct, NOT enum; write manual setter", .{type_ref}) };
                }
            }
            break :blk .{ .shape = "enum", .manual = false, .note = "VALUETYPE but type unresolved; verify it is really an enum before using shape enum" };
        },
        0x12 => .{ .shape = "manual", .manual = true, .note = "ELEMENT_TYPE_CLASS token (Uri/template/object) -> manual" },
        0x15 => .{ .shape = "manual", .manual = true, .note = "IReference<T> (nullable/boxed) -> manual" },
        0x01 => .{ .shape = "-", .manual = false, .note = "void (setter return)" },
        else => .{ .shape = "manual", .manual = true, .note = try std.fmt.allocPrint(a, "elem 0x{x:0>2} not expressible; use manual", .{e}) },
    };
}

fn findClassMatches(graph: gir.Graph, index: *const std.StringHashMapUnmanaged(*const Node), query: []const u8, out: *std.ArrayListUnmanaged(*const Node)) !void {
    if (index.get(query)) |node| {
        try out.append(std.heap.page_allocator, node);
        return;
    }
    for (graph.types) |*t| {
        const short = shortOf(t.full);
        const full_match = std.mem.eql(u8, t.full, query);
        const short_match = std.mem.eql(u8, short, query) and !std.mem.eql(u8, t.kind, "interface");
        const suffix_match = query.len > 1 and std.mem.endsWith(u8, t.full, query) and
            t.full.len > query.len and t.full[t.full.len - query.len - 1] == '.';
        if (full_match or short_match or suffix_match) try out.append(std.heap.page_allocator, t);
    }
}

fn printOne(a: std.mem.Allocator, index: *const std.StringHashMapUnmanaged(*const Node), node: *const Node) !void {
    std.debug.print("\n============================================================\n", .{});
    std.debug.print("CLASS {s}\n", .{node.full});
    std.debug.print("  assembly: {s}\n", .{node.assembly});
    std.debug.print("  attrs: activatable={} composable={} static=n/a exclusive=n/a\n", .{
        node.activatable, node.composable,
    });
    std.debug.print("  factory: {s}\n", .{if (node.factory.len != 0) node.factory else "(none)"});

    const activated = node.activatable or node.composable;
    const needs_activation_override = !activated or (node.composable and node.factory.len == 0);
    if (needs_activation_override)
        std.debug.print("  >>> 可能需要在 controls.txt 写: activation {s} instance （activatable 无工厂 / composable 工厂未投影）\n", .{shortOf(node.full)})
    else
        std.debug.print("  activation: 属性推导即可（composable+工厂齐全 或 activatable），无需 activation 覆盖\n", .{});

    std.debug.print("  extends:\n", .{});
    var cur: []const u8 = node.extends;
    var depth: usize = 0;
    while (cur.len != 0 and depth < 10) : (depth += 1) {
        std.debug.print("    [{d}] {s}\n", .{ depth, cur });
        const parent = index.get(cur) orelse break;
        if (parent.extends.len == 0) break;
        cur = parent.extends;
    }

    std.debug.print("  interfaces ({d}):\n", .{node.interfaces.len});
    for (node.interfaces) |iface| std.debug.print("    - {s}\n", .{iface});

    std.debug.print("\n  properties (get_/put_):\n", .{});
    for (node.properties) |p| {
        const has_get = p.get.len != 0;
        const has_put = p.put.len != 0;
        const getter_sig = if (has_get) gir.methodOn(node, p.get) else null;
        const raw = if (getter_sig) |m| gir.decodeHex(a, m.sig) catch &.{} else &.{};
        const elem = if (raw.len != 0) sigmod.returnElementByte(raw) else null;
        const sug = if (has_get) try suggest(a, elem, p.typeRef, index) else Suggestion{ .shape = "?", .manual = true, .note = "setter-only; verify getter elsewhere" };
        const iface = if (p.iface.len != 0) p.iface else "";
        std.debug.print("    {s:32} elem={s:>5} get={} set={} shape={s}{s}\n", .{
            p.name,
            if (elem) |e| try std.fmt.allocPrint(a, "0x{x:0>2}", .{e}) else "n/a",
            has_get,
            has_put,
            sug.shape,
            if (sug.manual) " [manual]" else "",
        });
        if (sug.note.len != 0) std.debug.print("        note: {s}\n", .{sug.note});
        if (iface.len != 0)
            std.debug.print("        iface: {s}\n", .{iface})
        else
            std.debug.print("        iface: (未解析 -> 用默认接口 I<Short>，R-03 风险自担)\n", .{});
        if (p.typeRef.len != 0) {
            if (index.get(p.typeRef)) |vh| {
                if (vh.enumMembers) |vals| {
                    if (vals.len > 0) {
                        std.debug.print("        enum {s} members:", .{p.typeRef});
                        for (vals) |v| std.debug.print(" {s}={d}", .{ v.name, v.value });
                        std.debug.print("\n", .{});
                    }
                }
                if (vh.structFields.len > 0) {
                    std.debug.print("        struct {s} fields:", .{p.typeRef});
                    for (vh.structFields) |f| std.debug.print(" {s}", .{f.name});
                    std.debug.print("\n", .{});
                }
            }
        }
    }

    const short = shortOf(node.full);
    std.debug.print("\n  ----- 可粘贴清单候选（需人工复核）-----\n", .{});
    std.debug.print("  # zig-winui/gen/projection.txt（投影归 zig-winui，@import(\"zig-winui\").gen）\n", .{});
    std.debug.print("  class {s}\n", .{node.full});
    if (node.factory.len != 0) std.debug.print("  type {s}\n", .{node.factory});
    var seen_iface = std.StringHashMapUnmanaged(void).empty;
    for (node.interfaces) |name| {
        if (!seen_iface.contains(name)) {
            seen_iface.put(a, name, {}) catch {};
            std.debug.print("  type {s}\n", .{name});
        }
    }
    for (node.properties) |p| {
        if (p.typeRef.len != 0) {
            if (index.get(p.typeRef)) |vh| {
                if (vh.enumMembers) |vals| {
                    if (vals.len > 0) std.debug.print("  enum {s}\n", .{p.typeRef});
                }
            }
        }
    }

    std.debug.print("  # gen/controls.txt\n", .{});
    std.debug.print("  control {s} {s} {s}\n", .{ node.full, short, short });
    if (needs_activation_override) std.debug.print("  activation {s} instance\n", .{short});
    var slot: usize = 0;
    for (node.properties) |p| {
        if (p.put.len == 0) continue;
        const getter_sig = if (p.get.len != 0) gir.methodOn(node, p.get) else null;
        const raw = if (getter_sig) |m| gir.decodeHex(a, m.sig) catch &.{} else &.{};
        const elem = if (raw.len != 0) sigmod.returnElementByte(raw) else null;
        const sug = if (p.get.len != 0) try suggest(a, elem, p.typeRef, index) else Suggestion{ .shape = "?", .manual = true, .note = "" };
        if (std.mem.eql(u8, sug.shape, "-")) continue;
        const prop_token = if (p.iface.len != 0) try std.fmt.allocPrint(a, "{s}.{s}", .{ p.iface, p.name }) else p.name;
        std.debug.print("  prop {s} {d} {s} {s}\n", .{ short, slot, prop_token, if (sug.manual) "text" else sug.shape });
        if (sug.manual) std.debug.print("  manual {s} {d}\n", .{ short, slot });
        slot += 1;
    }
    std.debug.print("  children {s} none\n", .{short});
    std.debug.print("  # 注: children 策略/显式接口/consumer helper 需人工按真实用途调整；\n", .{});
    std.debug.print("  # 继承属性务必写全 IfaceFullName.Property（R-03）；manual 槽由 adapter 拦截。\n", .{});
}

pub fn main(init: std.process.Init) !void {
    const a = init.arena.allocator();
    const argv = try init.minimal.args.toSlice(a);
    const io = init.io;
    const cwd = std.Io.Dir.cwd();

    var graph_path: []const u8 = default_graph;
    var queries: std.ArrayListUnmanaged([]const u8) = .empty;
    var draft_path: ?[]const u8 = null;
    var include_inherited = false;
    var i: usize = 1;
    while (i < argv.len) : (i += 1) {
        const arg = argv[i];
        if (std.mem.eql(u8, arg, "--graph")) {
            if (i + 1 >= argv.len) {
                std.debug.print("error: --graph 需要图 JSON 路径\n", .{});
                return error.BadArguments;
            }
            i += 1;
            graph_path = argv[i];
        } else if (std.mem.startsWith(u8, arg, "--graph=")) {
            graph_path = arg[8..];
        } else if (std.mem.eql(u8, arg, "--draft")) {
            draft_path = "-";
        } else if (std.mem.eql(u8, arg, "--draft-out")) {
            if (i + 1 >= argv.len) {
                std.debug.print("error: --draft-out 需要输出路径\n", .{});
                return error.BadArguments;
            }
            i += 1;
            draft_path = argv[i];
        } else if (std.mem.eql(u8, arg, "--all")) {
            include_inherited = true;
        } else if (std.mem.eql(u8, arg, "--help") or std.mem.eql(u8, arg, "-h")) {
            std.debug.print(
                \\control_probe.zig — 探测图谱 (docs/winmd-graph.json) 里某个控件的元数据
                \\
                \\用法:
                \\  zig run gen/control_probe.zig -- <类名...>
                \\  zig run gen/control_probe.zig -- --graph <graph.json> <类名...>
                \\  zig run gen/control_probe.zig -- --draft [--all] <类名...>
                \\  zig run gen/control_probe.zig -- --draft-out out.txt [--all] <类名...>
                \\
                \\类名可写简名（ColorPicker）或全名（Microsoft.UI.Xaml.Controls.ColorPicker）。
                \\默认输出诊断 + 可粘贴清单行。
                \\--draft 只输出从 WinMD 事实自动生成的决策清单草稿（control/prop/manual），
                \\        DSL 决策项以 TODO 注释标出，绝不覆盖 gen/controls.txt。
                \\--all   草稿包含 extends 继承链上的属性（默认只含控件自身属性）。
                \\图谱缺失时先跑 `zig build graph`。
                \\
            , .{});
            return;
        } else {
            try queries.append(a, arg);
        }
    }

    if (queries.items.len == 0) {
        std.debug.print("error: 至少给一个类名；见 --help\n", .{});
        return error.BadArguments;
    }

    const graph = try gir.load(a, io, cwd, graph_path);
    try gir.requireVersion(graph, "2.6.5.0");
    const index = try gir.byFull(a, graph);

    if (draft_path) |out_path| {
        var w = std.Io.Writer.Allocating.init(a);
        defer w.deinit();
        for (queries.items) |q| {
            var matches: std.ArrayListUnmanaged(*const Node) = .empty;
            try findClassMatches(graph, &index, q, &matches);
            if (matches.items.len == 0) {
                try w.writer.print("# NOT FOUND: {s}\n", .{q});
                continue;
            }
            try facts.emitDraft(&w.writer, a, &index, matches.items[0], .{
                .include_inherited = include_inherited,
            });
        }
        const text = w.written();
        if (std.mem.eql(u8, out_path, "-")) {
            var stdout_buf: [8192]u8 = undefined;
            var fw = std.Io.File.Writer.init(.stdout(), io, &stdout_buf);
            try fw.interface.writeAll(text);
            try fw.interface.flush();
        } else {
            var file = try cwd.createFile(io, out_path, .{ .truncate = true });
            defer file.close(io);
            var file_buf: [16384]u8 = undefined;
            var fw = file.writer(io, &file_buf);
            try fw.interface.writeAll(text);
            try fw.interface.flush();
            std.debug.print("draft written to {s}\n", .{out_path});
        }
        return;
    }

    for (queries.items) |q| {
        var matches: std.ArrayListUnmanaged(*const Node) = .empty;
        try findClassMatches(graph, &index, q, &matches);
        if (matches.items.len == 0) {
            std.debug.print("\nNOT FOUND: {s}（试试全名，或确认图谱版本/路径 --graph）\n", .{q});
            continue;
        }
        if (matches.items.len > 1) {
            std.debug.print("\n注意: '{s}' 命中 {d} 个类型（可能含 Windows.winmd 的 UWP 版本），下面取第一个:\n", .{ q, matches.items.len });
            for (matches.items) |mh| std.debug.print("  {s}\n", .{mh.full});
        }
        try printOne(a, &index, matches.items[0]);
    }
}

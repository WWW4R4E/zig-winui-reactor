const std = @import("std");

const w = @import("win32");

const zw = @import("../root.zig");
const abi = zw.abi;
const gen = zw.generated;
const activation = zw.activation;
const HString = zw.HString;

pub const Node = struct {
    type_name: []const u8,
    name: []const u8,
    automation_id: []const u8,
    width: f64,
    height: f64,
    visibility: i32,
    child_count: i32,
    depth: usize,
};

fn takeHs(a: std.mem.Allocator, hs: *?abi.HSTRING) []const u8 {
    const handle = hs.* orelse return "";
    hs.* = null;
    var owned = HString{ .handle = handle };
    defer owned.deinit();
    return owned.toUtf8(a) catch "";
}

fn query(comptime V: type, iid: *const abi.Guid, obj: *anyopaque) !abi.ComPtr(V) {
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    return base.query(iid, V);
}

fn readNode(
    a: std.mem.Allocator,
    element: *anyopaque,
    dep: *anyopaque,
    statics: abi.ComPtr(gen.IAutomationPropertiesStatics_Vtbl),
) !Node {
    var type_name: []const u8 = "";
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(element, abi.currentThreadId());
    var rc_hs: ?abi.HSTRING = null;
    if (abi.hrBits(base.vtbl.GetRuntimeClassName(base.ptr, &rc_hs)) == abi.S_OK) {
        const full = takeHs(a, &rc_hs);
        type_name = if (std.mem.lastIndexOfScalar(u8, full, '.')) |dot| full[dot + 1 ..] else full;
    }

    var name_hs: ?abi.HSTRING = null;
    _ = statics.vtbl.GetName(statics.ptr, dep, &name_hs);
    const name = takeHs(a, &name_hs);
    var id_hs: ?abi.HSTRING = null;
    _ = statics.vtbl.GetAutomationId(statics.ptr, dep, &id_hs);
    const automation_id = takeHs(a, &id_hs);

    var width: f64 = 0;
    var height: f64 = 0;
    if (query(gen.IFrameworkElement_Vtbl, &gen.IID_IFrameworkElement, element)) |fe_const| {
        var fe = fe_const;
        _ = fe.vtbl.get_ActualWidth(fe.ptr, &width);
        _ = fe.vtbl.get_ActualHeight(fe.ptr, &height);
        fe.deinit();
    } else |_| {}

    var visibility: i32 = 0;
    if (query(gen.IUIElement_Vtbl, &gen.IID_IUIElement, element)) |ui_const| {
        var ui = ui_const;
        _ = ui.vtbl.get_Visibility(ui.ptr, &visibility);
        ui.deinit();
    } else |_| {}

    return .{
        .type_name = type_name,
        .name = name,
        .automation_id = automation_id,
        .width = width,
        .height = height,
        .visibility = visibility,
        .child_count = 0,
        .depth = 0,
    };
}

pub fn collectTree(a: std.mem.Allocator, root: *anyopaque, max_depth: usize) ![]Node {
    var vt = try activation.activationFactory(
        a,
        gen.class_id_VisualTreeHelper,
        &gen.IID_IVisualTreeHelper,
        gen.IVisualTreeHelper_Vtbl,
    );
    defer vt.deinit();

    var ap = try activation.activationFactory(
        a,
        "Microsoft.UI.Xaml.Automation.AutomationProperties",
        &gen.IID_IAutomationPropertiesStatics,
        gen.IAutomationPropertiesStatics_Vtbl,
    );
    defer ap.deinit();

    var out: std.ArrayList(Node) = .empty;
    try walk(a, vt, ap, root, 0, max_depth, &out);
    return out.toOwnedSlice(a);
}

fn walk(
    a: std.mem.Allocator,
    vt: abi.ComPtr(gen.IVisualTreeHelper_Vtbl),
    ap: abi.ComPtr(gen.IAutomationPropertiesStatics_Vtbl),
    element: *anyopaque,
    depth: usize,
    max_depth: usize,
    out: *std.ArrayList(Node),
) !void {
    const dep_const = query(gen.IDependencyObject_Vtbl, &gen.IID_IDependencyObject, element) catch return;
    var dep = dep_const;
    defer dep.deinit();

    var node = readNode(a, element, dep.ptr, ap) catch return;
    node.depth = depth;
    var count: i32 = -1;
    _ = vt.vtbl.GetChildrenCount(vt.ptr, dep.ptr, &count);
    node.child_count = count;
    try out.append(a, node);

    if (depth >= max_depth or count <= 0) return;
    var i: i32 = 0;
    while (i < count) : (i += 1) {
        var child: ?*anyopaque = null;
        if (abi.hrBits(vt.vtbl.GetChild(vt.ptr, dep.ptr, i, &child)) != abi.S_OK) continue;
        if (child) |c| try walk(a, vt, ap, c, depth + 1, max_depth, out);
    }
}

const std = @import("std");

const abi = @import("zig_winrt").abi;
const core = @import("win32").api_ms_win.core_winrt;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const piid = @import("zig_winrt").piid;

const collections = @import("../winrt/gen_collections.zig");
const adapter_mod = @import("adapter.zig");
const generated = @import("generated_controls.zig");
const icon_resolver = @import("icon_resolver.zig");
const ir = @import("ir.zig");

pub const IID_IVector_SwipeItem = piid.fromSignature(
    "pinterface({913337e9-11a1-4345-a3a2-4e7f956e222d};rc(Microsoft.UI.Xaml.Controls.SwipeItem;{5e8d4950-b826-510a-b309-77afcdc65b1f}))",
);
comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_IVector_SwipeItem), &[_]u8{
        0x71, 0xdd, 0xf0, 0xc6, 0x0d, 0x2a, 0x2a, 0x52,
        0xb7, 0xd6, 0xdb, 0x13, 0x39, 0x5d, 0x0a, 0x7f,
    })) @compileError("IVector<SwipeItem> IID derivation mismatch");
}

fn queryInterface(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type) !abi.ComPtr(Vtbl) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(Vtbl).init(out, abi.currentThreadId());
}

fn comRelease(ptr: *anyopaque) void {
    const slot: *const *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(ptr));
    _ = slot.*.Release(ptr);
}

pub fn isSwipeTarget(name: []const u8) bool {
    return std.mem.eql(u8, name, "SwipeControl");
}

pub fn plan(spec: ir.SwipeItemsSpec) bool {
    ir.validateSwipeItems(spec) catch return false;
    return true;
}

fn putMode(items_obj: *anyopaque, mode: i32) !void {
    var si = try queryInterface(items_obj, &gen.IID_ISwipeItems, gen.ISwipeItems_Vtbl);
    defer si.deinit();
    try abi.check(si.vtbl.put_Mode(si.ptr, mode));
}

fn putText(a: std.mem.Allocator, item: *anyopaque, text: []const u8) !void {
    var hs = try hstring.HString.initUtf8(a, text);
    defer hs.deinit();
    var si = try queryInterface(item, &gen.IID_ISwipeItem, gen.ISwipeItem_Vtbl);
    defer si.deinit();
    try abi.check(si.vtbl.put_Text(si.ptr, hs.handle));
}

fn putBehavior(item: *anyopaque, behavior: i32) !void {
    var si = try queryInterface(item, &gen.IID_ISwipeItem, gen.ISwipeItem_Vtbl);
    defer si.deinit();
    try abi.check(si.vtbl.put_BehaviorOnInvoked(si.ptr, behavior));
}

fn putCommandParameter(item: *anyopaque, value: []const u8) !void {
    std.debug.print("swipe_items: CommandParameter '{s}' needs W8 command object (soft-skipped)\n", .{value});
    _ = item;
}

fn putIcon(a: std.mem.Allocator, item: *anyopaque, spec: ir.SwipeItemSpec) !void {
    if (spec.icon.kind == .none) return;
    const source = icon_resolver.resolveIconSource(a, spec.icon) orelse return;
    defer comRelease(source);
    var si = try queryInterface(item, &gen.IID_ISwipeItem, gen.ISwipeItem_Vtbl);
    defer si.deinit();
    try abi.check(si.vtbl.put_IconSource(si.ptr, source));
}

fn putGradientBrush(
    a: std.mem.Allocator,
    item: *anyopaque,
    g: ir.GradientSpec,
    comptime put: []const u8,
) !void {
    const literal = try adapter_mod.WinUiAdapter.gradientBrushXaml(a, g);
    defer a.free(literal);
    var cid = try hstring.HString.initUtf8(a, gen.class_id_XamlReader);
    defer cid.deinit();
    var raw_factory: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IXamlReaderStatics, &raw_factory));
    var factory = abi.ComPtr(gen.IXamlReaderStatics_Vtbl).init(raw_factory, abi.currentThreadId());
    defer factory.deinit();
    var hx = try hstring.HString.initUtf8(a, literal);
    defer hx.deinit();
    var brush: ?*anyopaque = null;
    try abi.check(factory.vtbl.Load(factory.ptr, hx.handle, &brush));
    const obj = brush orelse return error.GradientBrushUnavailable;
    defer comRelease(obj);
    var si = try queryInterface(item, &gen.IID_ISwipeItem, gen.ISwipeItem_Vtbl);
    defer si.deinit();
    const f = @field(si.vtbl, put);
    try abi.check(f(si.ptr, obj));
}

pub const AttachInvokedFn = *const fn (ctx: *anyopaque, item: *anyopaque, handler: ir.HandlerRef) anyerror!void;

pub const AttachCommandFn = *const fn (ctx: *anyopaque, item: *anyopaque, spec: ir.CommandSpec) anyerror!void;

pub const ApplyItemStyleFn = *const fn (ctx: *anyopaque, item: *anyopaque, target_type: []const u8, key: ?[]const u8) void;

pub fn createSwipeItem(
    a: std.mem.Allocator,
    spec: ir.SwipeItemSpec,
    attach_ctx: *anyopaque,
    attach_invoked: AttachInvokedFn,
    attach_command: ?AttachCommandFn,
    style_ctx: *anyopaque,
    apply_style: ApplyItemStyleFn,
) anyerror!*anyopaque {
    _ = try ir.parseSwipeBehavior(spec.behavior);
    const item = try generated.create(a, generated.Desc.swipe_item);
    errdefer comRelease(item);
    try putText(a, item, spec.text);
    try putBehavior(item, spec.behavior);
    try putIcon(a, item, spec);
    if (spec.command_parameter) |cp| try putCommandParameter(item, cp);
    if (spec.background) |g| try putGradientBrush(a, item, g, "put_Background");
    if (spec.foreground) |g| try putGradientBrush(a, item, g, "put_Foreground");
    if (spec.command) |c| if (attach_command) |attach| try attach(attach_ctx, item, c);
    if (spec.invoked) |handler| try attach_invoked(attach_ctx, item, handler);
    apply_style(style_ctx, item, "SwipeItem", spec.apply_style);
    return item;
}

fn fillItems(
    a: std.mem.Allocator,
    items_obj: *anyopaque,
    spec: ir.SwipeItemsSpec,
    attach_ctx: *anyopaque,
    attach_invoked: AttachInvokedFn,
    attach_command: ?AttachCommandFn,
    style_ctx: *anyopaque,
    apply_style: ApplyItemStyleFn,
) anyerror!void {
    if (spec.items.len == 0) return;
    var raw: ?*anyopaque = null;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(items_obj, abi.currentThreadId());
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, &IID_IVector_SwipeItem, @ptrCast(&raw)));
    var vec = collections.IVector.init(raw orelse return error.SwipeItemsVectorUnavailable, abi.currentThreadId());
    defer vec.deinit();
    _ = vec.vtbl.Clear(vec.ptr);
    for (spec.items) |child| {
        const native = createSwipeItem(a, child, attach_ctx, attach_invoked, attach_command, style_ctx, apply_style) catch |e| {
            std.debug.print("swipe_items: child soft-skip ({s})\n", .{@errorName(e)});
            continue;
        };
        defer comRelease(native);
        const hr = vec.vtbl.Append(vec.ptr, native);
        if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
    }
}

pub fn createSwipeItems(
    a: std.mem.Allocator,
    spec: ir.SwipeItemsSpec,
    attach_ctx: *anyopaque,
    attach_invoked: AttachInvokedFn,
    attach_command: ?AttachCommandFn,
    style_ctx: *anyopaque,
    apply_style: ApplyItemStyleFn,
) anyerror!*anyopaque {
    if (!plan(spec)) return error.InvalidSwipeSpec;
    const obj = try generated.create(a, generated.Desc.swipe_items);
    errdefer comRelease(obj);
    try putMode(obj, spec.mode);
    try fillItems(a, obj, spec, attach_ctx, attach_invoked, attach_command, style_ctx, apply_style);
    return obj;
}

pub fn writeSwipeControlDP(control: *anyopaque, slot: usize, items: *anyopaque) !void {
    var sc = try queryInterface(control, &gen.IID_ISwipeControl, gen.ISwipeControl_Vtbl);
    defer sc.deinit();
    switch (slot) {
        0 => try abi.check(sc.vtbl.put_LeftItems(sc.ptr, items)),
        1 => try abi.check(sc.vtbl.put_RightItems(sc.ptr, items)),
        2 => try abi.check(sc.vtbl.put_TopItems(sc.ptr, items)),
        3 => try abi.check(sc.vtbl.put_BottomItems(sc.ptr, items)),
        else => return error.InvalidSwipeControlSlot,
    }
}

test "W9: IVector<SwipeItem> PIID is derived and distinct from IVector<IInspectable>" {
    const expected = abi.Guid.initString("c6f0dd71-2a0d-522a-b7d6-db13395d0a7f");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&IID_IVector_SwipeItem));
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&IID_IVector_SwipeItem), &[_]u8{ 0xb3, 0x2b, 0xbd, 0xca, 0x5e, 0x52, 0x5b, 0x27, 0xbc, 0x5d, 0xd6, 0x6a, 0x1a, 0x26, 0x8c, 0x2a }));
}

test "W9: isSwipeTarget only accepts SwipeControl (negative case)" {
    try std.testing.expect(isSwipeTarget("SwipeControl"));
    try std.testing.expect(!isSwipeTarget("SwipeItem"));
    try std.testing.expect(!isSwipeTarget("SwipeItems"));
    try std.testing.expect(!isSwipeTarget("Button"));
    try std.testing.expect(!isSwipeTarget(""));
}

test "W9: plan rejects invalid swipe values before any COM call (negative case)" {
    try std.testing.expect(!plan(.{ .mode = -1 }));
    try std.testing.expect(!plan(.{ .mode = 2 }));
    const bad_behavior = [_]ir.SwipeItemSpec{.{ .text = "x", .behavior = 7 }};
    try std.testing.expect(!plan(.{ .mode = 0, .items = &bad_behavior }));
    try std.testing.expect(plan(.{}));
    try std.testing.expect(plan(.{ .mode = 1 }));
    const good = [_]ir.SwipeItemSpec{.{ .text = "Delete", .behavior = 1 }};
    try std.testing.expect(plan(.{ .mode = 1, .items = &good }));
}

test "W9: gradient validator and XAML builder reject malformed specs (negative case)" {
    try std.testing.expectError(error.EmptyGradient, ir.validateGradient(.{}));
    const bad_offset = [_]ir.GradientStopSpec{.{ .color = 0xFFFF0000, .offset = 1.5 }};
    try std.testing.expectError(error.InvalidGradientOffset, ir.validateGradient(.{ .stops = &bad_offset }));
    const neg_offset = [_]ir.GradientStopSpec{.{ .color = 0xFFFF0000, .offset = -0.1 }};
    try std.testing.expectError(error.InvalidGradientOffset, ir.validateGradient(.{ .stops = &neg_offset }));
    try std.testing.expectError(error.InvalidGradientPoint, ir.validateGradient(.{
        .start_point = .{ std.math.nan(f32), 0 },
        .stops = &[_]ir.GradientStopSpec{.{ .color = 0, .offset = 0 }},
    }));
    const a = std.testing.allocator;
    try std.testing.expectError(error.EmptyGradient, adapter_mod.WinUiAdapter.gradientBrushXaml(a, .{}));
    try std.testing.expectError(error.InvalidGradientOffset, adapter_mod.WinUiAdapter.gradientBrushXaml(a, .{ .stops = &bad_offset }));
}

test "W9: gradient XAML literal is numeric-only and well-formed" {
    const stops = [_]ir.GradientStopSpec{
        .{ .color = 0xFF800080, .offset = 0 },
        .{ .color = 0xFFFFFFFF, .offset = 1 },
    };
    const a = std.testing.allocator;
    const xaml = try adapter_mod.WinUiAdapter.gradientBrushXaml(a, .{
        .start_point = .{ 0, 0 },
        .end_point = .{ 1, 1 },
        .stops = &stops,
    });
    defer a.free(xaml);
    try std.testing.expect(std.mem.indexOf(u8, xaml, "xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation'") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml, "StartPoint='0,0' EndPoint='1,1'>") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml, "<GradientStop Color='#FF800080' Offset='0'/>") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml, "<GradientStop Color='#FFFFFFFF' Offset='1'/>") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml, "</LinearGradientBrush>") != null);
}

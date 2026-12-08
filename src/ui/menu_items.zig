const std = @import("std");

const abi = @import("zig_winrt").abi;
const core = @import("win32").api_ms_win.core_winrt;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;

const collections = @import("../winrt/gen_collections.zig");
const generated = @import("generated_controls.zig");
const icon_resolver = @import("icon_resolver.zig");
const ir = @import("ir.zig");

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

fn activateInstance(a: std.mem.Allocator, class_id: []const u8) !*anyopaque {
    var hs = try hstring.HString.initUtf8(a, class_id);
    defer hs.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoActivateInstance(hs.handle, @ptrCast(&raw)));
    return raw;
}

pub const AttachClickFn = *const fn (ctx: *anyopaque, item: *anyopaque, handler: ir.HandlerRef) anyerror!void;

pub const AttachInvokedFn = *const fn (ctx: *anyopaque, accel: *anyopaque, handler: ir.HandlerRef) anyerror!void;

pub const ApplyItemStyleFn = *const fn (ctx: *anyopaque, item: *anyopaque, target_type: []const u8, key: ?[]const u8) void;

pub const MenuAttach = struct {
    ctx: *anyopaque,
    click: AttachClickFn,
    invoked: AttachInvokedFn,
    style_ctx: *anyopaque,
    apply_style: ApplyItemStyleFn,
};

pub fn parseKind(raw: i32) error{InvalidKind}!ir.MenuItemKind {
    if (raw < 0 or raw > @as(i32, @backingInt(ir.MenuItemKind.split)))
        return error.InvalidKind;
    return @fromBackingInt(@intCast(raw));
}

pub fn isMenuTarget(name: []const u8) bool {
    return std.mem.eql(u8, name, "MenuFlyout") or
        std.mem.eql(u8, name, "MenuBar") or
        std.mem.eql(u8, name, "MenuBarItem") or
        std.mem.eql(u8, name, "MenuFlyoutSubItem") or
        std.mem.eql(u8, name, "SplitMenuFlyoutItem");
}

pub fn plan(spec: ir.MenuItemSpec) ?ir.MenuItemKind {
    ir.validateMenuItemSpec(spec) catch return null;
    for (spec.children) |c| {
        if (plan(c) == null) return null;
    }
    return spec.kind;
}

fn putText(a: std.mem.Allocator, item: *anyopaque, text: []const u8) !void {
    var hs = try hstring.HString.initUtf8(a, text);
    defer hs.deinit();
    var mi = try queryInterface(item, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl);
    defer mi.deinit();
    try abi.check(mi.vtbl.put_Text(mi.ptr, hs.handle));
}

fn putSubText(a: std.mem.Allocator, item: *anyopaque, text: []const u8) !void {
    var hs = try hstring.HString.initUtf8(a, text);
    defer hs.deinit();
    var si = try queryInterface(item, &gen.IID_IMenuFlyoutSubItem, gen.IMenuFlyoutSubItem_Vtbl);
    defer si.deinit();
    try abi.check(si.vtbl.put_Text(si.ptr, hs.handle));
}

fn putIsChecked(item: *anyopaque, value: bool, radio: bool) !void {
    if (radio) {
        var ri = try queryInterface(item, &gen.IID_IRadioMenuFlyoutItem, gen.IRadioMenuFlyoutItem_Vtbl);
        defer ri.deinit();
        try abi.check(ri.vtbl.put_IsChecked(ri.ptr, value));
    } else {
        var ti = try queryInterface(item, &gen.IID_IToggleMenuFlyoutItem, gen.IToggleMenuFlyoutItem_Vtbl);
        defer ti.deinit();
        try abi.check(ti.vtbl.put_IsChecked(ti.ptr, value));
    }
}

fn putGroupName(a: std.mem.Allocator, item: *anyopaque, group: []const u8) !void {
    var hs = try hstring.HString.initUtf8(a, group);
    defer hs.deinit();
    var ri = try queryInterface(item, &gen.IID_IRadioMenuFlyoutItem, gen.IRadioMenuFlyoutItem_Vtbl);
    defer ri.deinit();
    try abi.check(ri.vtbl.put_GroupName(ri.ptr, hs.handle));
}

fn putAccessKey(a: std.mem.Allocator, item: *anyopaque, spec: ir.MenuItemSpec) !void {
    var ui = try queryInterface(item, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
    defer ui.deinit();
    if (spec.access_key.len == 0) {
        try abi.check(ui.vtbl.put_AccessKey(ui.ptr, null));
        return;
    }
    var hs = try hstring.HString.initUtf8(a, spec.access_key);
    defer hs.deinit();
    try abi.check(ui.vtbl.put_AccessKey(ui.ptr, hs.handle));
}

fn resolveIcon(a: std.mem.Allocator, spec: ir.MenuItemSpec) ?*anyopaque {
    if (spec.icon.kind != .none)
        return icon_resolver.resolveIconElement(a, spec.icon);
    if (spec.glyph) |glyph| {
        if (glyph.len == 0) return null;
        const inst = generated.create(a, generated.Desc.font_icon) catch return null;
        errdefer comRelease(inst);
        var hs = hstring.HString.initUtf8(a, glyph) catch return null;
        defer hs.deinit();
        var fi = queryInterface(inst, &gen.IID_IFontIcon, gen.IFontIcon_Vtbl) catch return null;
        defer fi.deinit();
        abi.check(fi.vtbl.put_Glyph(fi.ptr, hs.handle)) catch return null;
        return inst;
    }
    return null;
}

fn putIcon(a: std.mem.Allocator, item: *anyopaque, spec: ir.MenuItemSpec) !void {
    const icon = resolveIcon(a, spec);
    defer if (icon) |obj| comRelease(obj);
    if (spec.kind == .submenu) {
        var si = try queryInterface(item, &gen.IID_IMenuFlyoutSubItem, gen.IMenuFlyoutSubItem_Vtbl);
        defer si.deinit();
        try abi.check(si.vtbl.put_Icon(si.ptr, icon));
    } else {
        var mi = try queryInterface(item, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl);
        defer mi.deinit();
        try abi.check(mi.vtbl.put_Icon(mi.ptr, icon));
    }
}

fn getItemsVector(item: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type) !collections.IVector {
    var iface = try queryInterface(item, iid, Vtbl);
    defer iface.deinit();
    var raw: ?*anyopaque = null;
    try abi.check(iface.vtbl.get_Items(iface.ptr, &raw));
    return collections.IVector.init(raw.?, abi.currentThreadId());
}

fn createAccelerator(a: std.mem.Allocator, data: ir.KeyboardAcceleratorData) !*anyopaque {
    const item = try generated.create(a, generated.Desc.keyboard_accelerator);
    errdefer comRelease(item);
    var accel = try queryInterface(item, &gen.IID_IKeyboardAccelerator, gen.IKeyboardAccelerator_Vtbl);
    defer accel.deinit();
    try abi.check(accel.vtbl.put_Key(accel.ptr, data.key));
    try abi.check(accel.vtbl.put_Modifiers(accel.ptr, data.modifiers));
    try abi.check(accel.vtbl.put_IsEnabled(accel.ptr, data.is_enabled));
    return item;
}

fn attachAccelerators(a: std.mem.Allocator, item: *anyopaque, spec: ir.MenuItemSpec, attach: MenuAttach) !void {
    var ui = try queryInterface(item, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
    defer ui.deinit();
    var raw: ?*anyopaque = null;
    try abi.check(ui.vtbl.get_KeyboardAccelerators(ui.ptr, &raw));
    const coll = raw orelse return error.NoAcceleratorCollection;
    var vec = abi.ComPtr(collections.IVector_Vtbl).init(coll, abi.currentThreadId());
    defer vec.deinit();
    _ = vec.vtbl.Clear(vec.ptr);
    for (spec.accelerators) |data| {
        const accel = createAccelerator(a, data) catch |e| {
            std.debug.print("menu_items: accelerator soft-skip ({s})\n", .{@errorName(e)});
            continue;
        };
        defer comRelease(accel);
        if (spec.click) |handler| {
            attach.invoked(attach.ctx, accel, handler) catch |e| {
                std.debug.print("menu_items: accelerator Invoked soft-skip ({s})\n", .{@errorName(e)});
            };
        }
        const hr = vec.vtbl.Append(vec.ptr, accel);
        if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
    }
}

fn fillChildren(
    a: std.mem.Allocator,
    item: *anyopaque,
    spec: ir.MenuItemSpec,
    attach: MenuAttach,
) anyerror!void {
    if (spec.children.len == 0) return;
    var vec = if (spec.kind == .submenu)
        try getItemsVector(item, &gen.IID_IMenuFlyoutSubItem, gen.IMenuFlyoutSubItem_Vtbl)
    else
        try getItemsVector(item, &gen.IID_ISplitMenuFlyoutItem, gen.ISplitMenuFlyoutItem_Vtbl);
    defer vec.deinit();
    _ = vec.vtbl.Clear(vec.ptr);
    for (spec.children) |child| {
        const native = createNative(a, child, attach) catch |e| {
            std.debug.print("menu_items: child soft-skip ({s})\n", .{@errorName(e)});
            continue;
        };
        defer comRelease(native);
        const hr = vec.vtbl.Append(vec.ptr, native);
        if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
    }
}

fn attachClick(
    item: *anyopaque,
    spec: ir.MenuItemSpec,
    attach: MenuAttach,
) !void {
    if (spec.kind == .submenu or spec.kind == .separator) return;
    if (spec.click) |handler| try attach.click(attach.ctx, item, handler);
}

fn applyItemStyle(attach: MenuAttach, item: *anyopaque, target_type: []const u8, key: ?[]const u8) void {
    attach.apply_style(attach.style_ctx, item, target_type, key);
}

pub fn createNative(
    a: std.mem.Allocator,
    spec: ir.MenuItemSpec,
    attach: MenuAttach,
) anyerror!*anyopaque {
    switch (spec.kind) {
        .plain => {
            const desc = generated.descriptorByName("MenuFlyoutItem") orelse
                return error.GeneratedMenuFlyoutItemMissing;
            const item = try generated.create(a, desc);
            errdefer comRelease(item);
            try putText(a, item, spec.text);
            try putIcon(a, item, spec);
            try putAccessKey(a, item, spec);
            try attachClick(item, spec, attach);
            try attachAccelerators(a, item, spec, attach);
            applyItemStyle(attach, item, "MenuFlyoutItem", spec.apply_style);
            return item;
        },
        .separator => {
            const desc = generated.descriptorByName("MenuFlyoutSeparator") orelse
                return error.GeneratedMenuFlyoutSeparatorMissing;
            const item = try generated.create(a, desc);
            applyItemStyle(attach, item, "MenuFlyoutSeparator", spec.apply_style);
            return item;
        },
        .toggle => {
            const item = try generated.create(a, generated.Desc.toggle_menu_flyout_item);
            errdefer comRelease(item);
            try putText(a, item, spec.text);
            try putIsChecked(item, spec.is_checked, false);
            try putIcon(a, item, spec);
            try putAccessKey(a, item, spec);
            try attachClick(item, spec, attach);
            try attachAccelerators(a, item, spec, attach);
            applyItemStyle(attach, item, "ToggleMenuFlyoutItem", spec.apply_style);
            return item;
        },
        .radio => {
            const item = try generated.create(a, generated.Desc.radio_menu_flyout_item);
            errdefer comRelease(item);
            try putText(a, item, spec.text);
            try putIsChecked(item, spec.is_checked, true);
            if (spec.group_name.len != 0) try putGroupName(a, item, spec.group_name);
            try putIcon(a, item, spec);
            try putAccessKey(a, item, spec);
            try attachClick(item, spec, attach);
            try attachAccelerators(a, item, spec, attach);
            applyItemStyle(attach, item, "RadioMenuFlyoutItem", spec.apply_style);
            return item;
        },
        .submenu => {
            const item = try activateInstance(a, gen.class_id_MenuFlyoutSubItem);
            errdefer comRelease(item);
            try putSubText(a, item, spec.text);
            try putIcon(a, item, spec);
            try putAccessKey(a, item, spec);
            try fillChildren(a, item, spec, attach);
            try attachClick(item, spec, attach);
            try attachAccelerators(a, item, spec, attach);
            applyItemStyle(attach, item, "MenuFlyoutSubItem", spec.apply_style);
            return item;
        },
        .split => {
            const item = try generated.create(a, generated.Desc.split_menu_flyout_item);
            errdefer comRelease(item);
            try putText(a, item, spec.text);
            try putIcon(a, item, spec);
            try putAccessKey(a, item, spec);
            try fillChildren(a, item, spec, attach);
            try attachClick(item, spec, attach);
            try attachAccelerators(a, item, spec, attach);
            applyItemStyle(attach, item, "SplitMenuFlyoutItem", spec.apply_style);
            return item;
        },
    }
}

fn patchNative(
    a: std.mem.Allocator,
    item: *anyopaque,
    spec: ir.MenuItemSpec,
    attach: MenuAttach,
) !void {
    switch (spec.kind) {
        .separator => {},
        .submenu => {
            try putSubText(a, item, spec.text);
            try putIcon(a, item, spec);
            try putAccessKey(a, item, spec);
            try fillChildren(a, item, spec, attach);
        },
        .split => {
            try putText(a, item, spec.text);
            try putIcon(a, item, spec);
            try putAccessKey(a, item, spec);
            try fillChildren(a, item, spec, attach);
        },
        .toggle => {
            try putText(a, item, spec.text);
            try putIsChecked(item, spec.is_checked, false);
            try putIcon(a, item, spec);
            try putAccessKey(a, item, spec);
        },
        .radio => {
            try putText(a, item, spec.text);
            try putIsChecked(item, spec.is_checked, true);
            if (spec.group_name.len != 0) try putGroupName(a, item, spec.group_name);
            try putIcon(a, item, spec);
            try putAccessKey(a, item, spec);
        },
        .plain => {
            try putText(a, item, spec.text);
            try putIcon(a, item, spec);
            try putAccessKey(a, item, spec);
        },
    }
    try attachClick(item, spec, attach);
    if (spec.kind != .separator) try attachAccelerators(a, item, spec, attach);
    applyItemStyle(attach, item, switch (spec.kind) {
        .plain => "MenuFlyoutItem",
        .separator => "MenuFlyoutSeparator",
        .toggle => "ToggleMenuFlyoutItem",
        .radio => "RadioMenuFlyoutItem",
        .submenu => "MenuFlyoutSubItem",
        .split => "SplitMenuFlyoutItem",
    }, spec.apply_style);
}

pub const MenuItemsState = struct {
    allocator: std.mem.Allocator,
    items: std.ArrayListUnmanaged(*anyopaque) = .empty,
    hashes: std.ArrayListUnmanaged(u64) = .empty,
    kinds: std.ArrayListUnmanaged(ir.MenuItemKind) = .empty,

    pub fn init(a: std.mem.Allocator) MenuItemsState {
        return .{ .allocator = a };
    }

    pub fn deinit(self: *MenuItemsState) void {
        self.items.deinit(self.allocator);
        self.hashes.deinit(self.allocator);
        self.kinds.deinit(self.allocator);
    }

    pub fn sync(
        self: *MenuItemsState,
        a: std.mem.Allocator,
        vec: collections.IVector,
        specs: []const ir.MenuItemSpec,
        attach: MenuAttach,
    ) !void {
        const old_n = self.items.items.len;
        const new_n = specs.len;
        const shared = @min(old_n, new_n);

        for (0..shared) |i| {
            const spec = specs[i];
            const h = ir.hashMenuItemSpec(spec);
            if (h == self.hashes.items[i]) continue;
            const kind = plan(spec) orelse {
                std.debug.print("menu_items: invalid spec at slot {d} (soft-skip)\n", .{i});
                continue;
            };
            if (self.kinds.items[i] == kind) {
                patchNative(a, self.items.items[i], spec, attach) catch |e| {
                    std.debug.print("menu_items: patch soft-skip at slot {d} ({s})\n", .{ i, @errorName(e) });
                };
            } else {
                const fresh = createNative(a, spec, attach) catch |e| {
                    std.debug.print("menu_items: replace soft-skip at slot {d} ({s})\n", .{ i, @errorName(e) });
                    continue;
                };
                errdefer comRelease(fresh);
                const hr = vec.vtbl.SetAt(vec.ptr, @intCast(i), fresh);
                if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
                comRelease(fresh);
                self.items.items[i] = fresh;
                self.kinds.items[i] = kind;
            }
            self.hashes.items[i] = h;
        }

        if (old_n > new_n) {
            var i = old_n;
            while (i > new_n) {
                i -= 1;
                const hr = vec.vtbl.RemoveAt(vec.ptr, @intCast(i));
                if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
            }
            self.items.shrinkRetainingCapacity(new_n);
            self.hashes.shrinkRetainingCapacity(new_n);
            self.kinds.shrinkRetainingCapacity(new_n);
        }

        for (shared..new_n) |i| {
            const spec = specs[i];
            const kind = plan(spec) orelse ir.MenuItemKind.separator;
            const item = createNative(a, spec, attach) catch |e| {
                std.debug.print("menu_items: append soft-skip at slot {d} ({s})\n", .{ i, @errorName(e) });
                continue;
            };
            errdefer comRelease(item);
            const hr = vec.vtbl.Append(vec.ptr, item);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
            comRelease(item);
            try self.items.append(a, item);
            try self.hashes.append(a, ir.hashMenuItemSpec(spec));
            try self.kinds.append(a, kind);
        }
    }
};

test "W6: parseKind rejects an out-of-range tag (negative case)" {
    try std.testing.expectError(error.InvalidKind, parseKind(-1));
    try std.testing.expectError(error.InvalidKind, parseKind(999));
    try std.testing.expectEqual(ir.MenuItemKind.plain, try parseKind(0));
    try std.testing.expectEqual(ir.MenuItemKind.split, try parseKind(5));
}

test "W6: non-menu targets soft-skip (negative case)" {
    try std.testing.expect(isMenuTarget("MenuFlyout"));
    try std.testing.expect(isMenuTarget("MenuBar"));
    try std.testing.expect(isMenuTarget("MenuBarItem"));
    try std.testing.expect(isMenuTarget("MenuFlyoutSubItem"));
    try std.testing.expect(isMenuTarget("SplitMenuFlyoutItem"));
    try std.testing.expect(!isMenuTarget("Button"));
    try std.testing.expect(!isMenuTarget("TextBlock"));
    try std.testing.expect(!isMenuTarget("CommandBar"));
    try std.testing.expect(!isMenuTarget(""));
}

test "W6: plan rejects invalid/empty submenus before any COM call (negative case)" {
    const kids = [_]ir.MenuItemSpec{.{ .text = "Child" }};
    try std.testing.expect(plan(.{ .text = "New", .kind = .submenu }) == null);
    try std.testing.expect(plan(.{ .text = "New", .kind = .split }) == null);
    try std.testing.expect(plan(.{ .text = "Save", .icon = .{ .kind = .bitmap } }) == null);
    try std.testing.expect(plan(.{ .text = "Save" }) != null);
    try std.testing.expect(plan(.{ .text = "Shuffle", .kind = .toggle, .is_checked = true }) != null);
    try std.testing.expect(plan(.{ .text = "New", .kind = .submenu, .children = &kids }) != null);
    const bad_kids = [_]ir.MenuItemSpec{.{ .text = "New", .kind = .submenu }};
    try std.testing.expect(plan(.{ .text = "New", .kind = .submenu, .children = &bad_kids }) == null);
}

test "W6: MenuBarItem descriptor routes native menu items on slot 1" {
    const mb = generated.descriptor(generated.Desc.menu_bar_item);
    try std.testing.expectEqualStrings("MenuBarItem", mb.name);
    try std.testing.expect(mb.children == @import("generated_descriptor.zig").ChildrenStrategy.native_items);
    try std.testing.expectEqual(@as(usize, 1), mb.items_prop_slot.?);
    try std.testing.expectEqual(@as(usize, 1), generated.Prop.menu_bar_item.items);

    try std.testing.expectEqualStrings("MenuFlyoutSubItem", generated.descriptor(generated.Desc.menu_flyout_sub_item).name);
    try std.testing.expectEqualStrings("RadioMenuFlyoutItem", generated.descriptor(generated.Desc.radio_menu_flyout_item).name);
    try std.testing.expectEqualStrings("ToggleMenuFlyoutItem", generated.descriptor(generated.Desc.toggle_menu_flyout_item).name);
    try std.testing.expectEqualStrings("SplitMenuFlyoutItem", generated.descriptor(generated.Desc.split_menu_flyout_item).name);
    try std.testing.expectEqual(@as(usize, 2), generated.Prop.radio_menu_flyout_item.group_name + 1);
    try std.testing.expectEqual(@as(usize, 1), generated.Prop.toggle_menu_flyout_item.is_checked + 1);
}

test "accelerators: KeyboardAccelerator is a generated descriptor with by-value key/modifiers" {
    const desc = generated.descriptor(generated.Desc.keyboard_accelerator);
    try std.testing.expectEqualStrings("KeyboardAccelerator", desc.name);
    const accel = ir.accelerator(83, 1);
    try std.testing.expectEqual(@as(i32, 83), accel.key);
    try std.testing.expectEqual(@as(i32, 1), accel.modifiers);
    try std.testing.expect(accel.is_enabled);
}

test "accelerators: hash tracks key/modifiers/enabled so a changed shortcut re-attaches" {
    const plain = ir.MenuItemSpec{ .text = "Save" };
    const ctrl_s = ir.MenuItemSpec{ .text = "Save", .accelerators = &.{.{ .key = 83, .modifiers = 1 }} };
    const ctrl_c = ir.MenuItemSpec{ .text = "Save", .accelerators = &.{.{ .key = 67, .modifiers = 1 }} };
    const shift_s = ir.MenuItemSpec{ .text = "Save", .accelerators = &.{.{ .key = 83, .modifiers = 4 }} };
    const disabled = ir.MenuItemSpec{ .text = "Save", .accelerators = &.{.{ .key = 83, .modifiers = 1, .is_enabled = false }} };
    try std.testing.expect(ir.hashMenuItemSpec(plain) != ir.hashMenuItemSpec(ctrl_s));
    try std.testing.expect(ir.hashMenuItemSpec(ctrl_s) != ir.hashMenuItemSpec(ctrl_c));
    try std.testing.expect(ir.hashMenuItemSpec(ctrl_s) != ir.hashMenuItemSpec(shift_s));
    try std.testing.expect(ir.hashMenuItemSpec(ctrl_s) != ir.hashMenuItemSpec(disabled));
    try std.testing.expect(plan(ctrl_s) != null);
}

test "access_key: participates in the hash and never invalidates a spec" {
    const plain = ir.MenuItemSpec{ .text = "File" };
    const with_key = ir.MenuItemSpec{ .text = "File", .access_key = "F" };
    const other_key = ir.MenuItemSpec{ .text = "File", .access_key = "E" };
    try std.testing.expect(ir.hashMenuItemSpec(plain) != ir.hashMenuItemSpec(with_key));
    try std.testing.expect(ir.hashMenuItemSpec(with_key) != ir.hashMenuItemSpec(other_key));
    try std.testing.expect(plan(with_key) != null);
}

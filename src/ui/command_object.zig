const std = @import("std");

const abi = @import("zig_winrt").abi;
const core = @import("win32").api_ms_win.core_winrt;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;

const collections = @import("../winrt/gen_collections.zig");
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

fn activateComposable(
    a: std.mem.Allocator,
    class_id: []const u8,
    factory_iid: *const abi.Guid,
    comptime FactoryVtbl: type,
) !*anyopaque {
    var hs = try hstring.HString.initUtf8(a, class_id);
    defer hs.deinit();
    var factory_raw: ?*anyopaque = null;
    try abi.check(core.RoGetActivationFactory(hs.handle, factory_iid, @ptrCast(&factory_raw)));
    var factory = abi.ComPtr(FactoryVtbl).init(factory_raw.?, abi.currentThreadId());
    defer factory.deinit();
    var inner: ?*anyopaque = null;
    var instance: ?*anyopaque = null;
    try abi.check(factory.vtbl.CreateInstance(factory.ptr, null, @ptrCast(&inner), &instance));
    return instance.?;
}

const IKeyboardAccelerator_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Key: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
    put_Key: *const fn (*anyopaque, i32) callconv(.winapi) abi.HRESULT,
    get_Modifiers: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
    put_Modifiers: *const fn (*anyopaque, i32) callconv(.winapi) abi.HRESULT,
    get_IsEnabled: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
    put_IsEnabled: *const fn (*anyopaque, bool) callconv(.winapi) abi.HRESULT,
    get_ScopeOwner: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    put_ScopeOwner: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    add_Invoked: *const fn (*anyopaque, ?*anyopaque, *gen.EventRegistrationToken) callconv(.winapi) abi.HRESULT,
    remove_Invoked: *const fn (*anyopaque, gen.EventRegistrationToken) callconv(.winapi) abi.HRESULT,
};
const IID_IKeyboardAccelerator = abi.Guid.initString("6f8bf1e2-4e91-5cf9-a6be-4770caf3d770");
const IID_IKeyboardAcceleratorFactory = abi.Guid.initString("ca1d410a-af2a-51b9-a1de-6c0af9f3b598");
const IKeyboardAcceleratorFactory_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    CreateInstance: *const fn (*anyopaque, ?*anyopaque, *anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

pub fn plan(spec: ir.CommandSpec) bool {
    ir.validateCommandSpec(spec) catch return false;
    return true;
}

pub fn createAccelerator(a: std.mem.Allocator, item: ir.KeyboardAcceleratorData) !*anyopaque {
    const accel_raw = try activateComposable(
        a,
        "Microsoft.UI.Xaml.Input.KeyboardAccelerator",
        &IID_IKeyboardAcceleratorFactory,
        IKeyboardAcceleratorFactory_Vtbl,
    );
    errdefer comRelease(accel_raw);
    var accel = try queryInterface(accel_raw, &IID_IKeyboardAccelerator, IKeyboardAccelerator_Vtbl);
    defer accel.deinit();
    _ = accel.vtbl.put_Key(accel.ptr, item.key);
    _ = accel.vtbl.put_Modifiers(accel.ptr, item.modifiers);
    _ = accel.vtbl.put_IsEnabled(accel.ptr, item.is_enabled);
    return accel_raw;
}

pub const Command = struct {
    command: *anyopaque,
    accelerators: []*anyopaque = &.{},
    execute_token: ?gen.EventRegistrationToken = null,
    execute_handler: ?*anyopaque = null,

    pub fn deinit(self: *Command, a: std.mem.Allocator) void {
        if (self.execute_handler) |h| {
            if (self.execute_token) |tok| {
                if (queryInterface(self.command, &gen.IID_IXamlUICommand, gen.IXamlUICommand_Vtbl)) |got| {
                    var cmd = got;
                    defer cmd.deinit();
                    _ = cmd.vtbl.remove_ExecuteRequested(cmd.ptr, tok);
                } else |_| {}
            }
            comRelease(h);
        }
        for (self.accelerators) |acc| comRelease(acc);
        if (self.accelerators.len != 0) a.free(self.accelerators);
        comRelease(self.command);
    }
};

pub fn create(a: std.mem.Allocator, spec: ir.CommandSpec, execute_handler: ?*anyopaque) !Command {
    if (!plan(spec)) return error.InvalidCommandSpec;

    const raw = try activateComposable(
        a,
        gen.class_id_XamlUICommand,
        &gen.IID_IXamlUICommandFactory,
        gen.IXamlUICommandFactory_Vtbl,
    );
    errdefer comRelease(raw);
    var cmd = try queryInterface(raw, &gen.IID_IXamlUICommand, gen.IXamlUICommand_Vtbl);
    defer cmd.deinit();

    var label = try hstring.HString.initUtf8(a, spec.label);
    defer label.deinit();
    try abi.check(cmd.vtbl.put_Label(cmd.ptr, label.handle));

    if (spec.description.len != 0) {
        var desc = try hstring.HString.initUtf8(a, spec.description);
        defer desc.deinit();
        try abi.check(cmd.vtbl.put_Description(cmd.ptr, desc.handle));
    }

    if (icon_resolver.resolveIconSource(a, spec.icon)) |icon| {
        defer icon_resolver.release(icon);
        try abi.check(cmd.vtbl.put_IconSource(cmd.ptr, icon));
    }

    var accels: std.ArrayListUnmanaged(*anyopaque) = .empty;
    errdefer {
        for (accels.items) |acc| comRelease(acc);
        accels.deinit(a);
    }
    if (spec.accelerators.len != 0) {
        var coll_raw: ?*anyopaque = null;
        if (abi.check(cmd.vtbl.get_KeyboardAccelerators(cmd.ptr, &coll_raw))) |_| {
            const coll_obj = coll_raw orelse return error.NoAcceleratorCollection;
            var vec = abi.ComPtr(collections.IVector_Vtbl).init(coll_obj, abi.currentThreadId());
            defer vec.deinit();

            for (spec.accelerators) |item| {
                const accel_raw = createAccelerator(a, item) catch continue;
                var accel = queryInterface(accel_raw, &IID_IKeyboardAccelerator, IKeyboardAccelerator_Vtbl) catch {
                    comRelease(accel_raw);
                    continue;
                };
                defer accel.deinit();
                const hr = vec.vtbl.Append(vec.ptr, accel.ptr);
                if (abi.hrBits(hr) != abi.S_OK) {
                    comRelease(accel_raw);
                    try abi.check(hr);
                }
                try accels.append(a, accel_raw);
            }
        } else |_| {}
    }
    const accel_refs = try accels.toOwnedSlice(a);

    var token: ?gen.EventRegistrationToken = null;
    if (execute_handler) |h| {
        var tok: gen.EventRegistrationToken = undefined;
        if (abi.check(cmd.vtbl.add_ExecuteRequested(cmd.ptr, h, &tok))) |_| {
            token = tok;
        } else |_| {}
    }

    return .{
        .command = raw,
        .accelerators = accel_refs,
        .execute_token = token,
        .execute_handler = execute_handler,
    };
}

test "W8: plan rejects an empty-label spec before any COM call" {
    try std.testing.expect(!plan(.{ .label = "" }));
    try std.testing.expect(plan(.{ .label = "Save" }));
    if (create(std.testing.allocator, .{ .label = "" }, null)) |_| {
        return error.TestExpectedInvalidCommandSpec;
    } else |e| {
        try std.testing.expectEqual(error.InvalidCommandSpec, e);
    }
}

test "W8: accelerator list shape is by-value (key/modifiers are i32 enums)" {
    const acc = ir.accelerator(83, 1);
    try std.testing.expectEqual(@as(i32, 83), acc.key);
    try std.testing.expectEqual(@as(i32, 1), acc.modifiers);
    try std.testing.expect(acc.is_enabled);
    const spec = ir.CommandSpec{
        .label = "Save",
        .accelerators = &.{acc},
    };
    try std.testing.expectEqual(@as(usize, 1), spec.accelerators.len);
}

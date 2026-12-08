const std = @import("std");

pub const InstanceId = u32;

pub const Generation = u32;

pub const TypeId = u64;

pub const Envelope = struct {
    instance_id: InstanceId,
    generation: Generation,
    scope: u64,
    msg: *anyopaque,
    release: ?*const fn (*anyopaque) void = null,
};

pub const ComponentVTable = struct {
    render: *const fn (inst: *ComponentInstance, out: *anyopaque) void,
    update: *const fn (inst: *ComponentInstance, env: Envelope) void,
    should_update: *const fn (inst: *ComponentInstance, new_props: *const anyopaque) bool,
    unmount: *const fn (inst: *ComponentInstance) void,
    free_msg: ?*const fn (*anyopaque) void = null,
    destroy: ?*const fn (inst: *ComponentInstance) void = null,
};

pub const ComponentInstance = struct {
    id: InstanceId,
    generation: Generation = 1,
    scope: u64,
    key_hash: u64,
    component_type: TypeId,
    state: *anyopaque,
    props: *anyopaque,
    hooks: *anyopaque,
    mailbox: std.ArrayListUnmanaged(Envelope) = .empty,
    arena: std.heap.ArenaAllocator,
    slots: std.StringHashMapUnmanaged(*anyopaque) = .empty,
    vtable: *const ComponentVTable,
    dirty: bool = true,
    parent_id: InstanceId = 0,
    unmounted: bool = false,
    unmounting: bool = false,
    torn_down: bool = false,
    registry: ?*InstanceRegistry = null,

    pub fn destroy(self: *ComponentInstance) void {
        if (self.unmounted) return;
        self.unmounted = true;
        self.unmounting = true;
        self.generation +%= 1;
        self.vtable.unmount(self);
        self.unmounting = false;
    }

    pub fn unmount(self: *ComponentInstance) void {
        if (self.torn_down or self.unmounting) return;
        self.unmounting = true;
        if (!self.unmounted) {
            self.unmounted = true;
            self.generation +%= 1;
            self.vtable.unmount(self);
        }
        self.unmounting = false;
        if (self.registry) |reg| reg.remove(.{
            .component_type = self.component_type,
            .scope = self.scope,
            .key_hash = self.key_hash,
        });
        self.torn_down = true;
        if (self.vtable.destroy) |d| d(self);
    }

    pub fn acceptsIdentity(self: *const ComponentInstance, id: InstanceId, gen: Generation) bool {
        return !self.unmounted and self.id == id and self.generation == gen;
    }

    pub fn accepts(self: *const ComponentInstance, env: Envelope) bool {
        return self.acceptsIdentity(env.instance_id, env.generation);
    }
};

pub const InstanceKey = struct {
    component_type: TypeId,
    scope: u64,
    key_hash: u64,
};

pub const RetiredPayload = struct {
    free: *const fn (*anyopaque) void,
};

pub const InstanceRegistry = struct {
    allocator: std.mem.Allocator,
    instances: std.AutoHashMap(InstanceKey, *ComponentInstance),
    next_id: InstanceId = 1,
    owner: ?*anyopaque = null,
    wake: ?*const fn (owner: *anyopaque) void = null,
    retire_ctx: ?*anyopaque = null,
    retire_fn: ?*const fn (ctx: *anyopaque, payload: *RetiredPayload) void = null,

    pub fn init(allocator: std.mem.Allocator) InstanceRegistry {
        return .{
            .allocator = allocator,
            .instances = std.AutoHashMap(InstanceKey, *ComponentInstance).init(allocator),
        };
    }

    pub fn deinit(self: *InstanceRegistry) void {
        var live: std.ArrayListUnmanaged(*ComponentInstance) = .empty;
        defer live.deinit(self.allocator);
        var it = self.instances.iterator();
        while (it.next()) |e| live.append(self.allocator, e.value_ptr.*) catch {};
        for (live.items) |inst| inst.unmount();
        self.instances.deinit();
    }

    pub fn get(self: *InstanceRegistry, key: InstanceKey) ?*ComponentInstance {
        return self.instances.get(key);
    }

    pub fn remove(self: *InstanceRegistry, key: InstanceKey) void {
        _ = self.instances.remove(key);
    }

    pub fn put(self: *InstanceRegistry, key: InstanceKey, inst: *ComponentInstance) !void {
        try self.instances.put(key, inst);
    }

    pub fn mintId(self: *InstanceRegistry) InstanceId {
        const id = self.next_id;
        self.next_id +%= 1;
        return id;
    }

    pub fn setWake(self: *InstanceRegistry, owner: *anyopaque, wake: *const fn (*anyopaque) void) void {
        self.owner = owner;
        self.wake = wake;
    }

    pub fn setRetire(
        self: *InstanceRegistry,
        ctx: *anyopaque,
        retire: *const fn (ctx: *anyopaque, payload: *RetiredPayload) void,
    ) void {
        self.retire_ctx = ctx;
        self.retire_fn = retire;
    }

    pub fn kick(self: *InstanceRegistry) void {
        if (self.wake) |w| w(self.owner.?);
    }

    pub fn retireSlots(self: *InstanceRegistry, payload: *RetiredPayload) void {
        if (self.retire_fn) |f| {
            f(self.retire_ctx.?, payload);
        } else {
            payload.free(@ptrCast(payload));
        }
    }

    pub fn getById(self: *InstanceRegistry, id: InstanceId) ?*ComponentInstance {
        var it = self.instances.iterator();
        while (it.next()) |e| {
            if (e.value_ptr.*.id == id) return e.value_ptr.*;
        }
        return null;
    }
};

test "WP13: unmount runs each teardown step once and re-entrant calls are no-ops" {
    const Tracker = struct {
        order: [4]u8 = .{ 0, 0, 0, 0 },
        n: usize = 0,
    };
    const Ops = struct {
        fn render(_: *ComponentInstance, _: *anyopaque) void {}
        fn update(_: *ComponentInstance, _: Envelope) void {}
        fn shouldUpdate(_: *ComponentInstance, _: *const anyopaque) bool {
            return false;
        }
        fn unmount(inst: *ComponentInstance) void {
            const t: *Tracker = @ptrCast(@alignCast(inst.state));
            t.order[t.n] = 1;
            t.n += 1;
            inst.unmount();
            t.order[t.n] = 2;
            t.n += 1;
        }
        fn destroy(inst: *ComponentInstance) void {
            const t: *Tracker = @ptrCast(@alignCast(inst.state));
            t.order[t.n] = 3;
            t.n += 1;
        }
    };
    var vt = ComponentVTable{
        .render = Ops.render,
        .update = Ops.update,
        .should_update = Ops.shouldUpdate,
        .unmount = Ops.unmount,
        .destroy = Ops.destroy,
    };
    var tracker = Tracker{};
    var inst = ComponentInstance{
        .id = 1,
        .scope = 1,
        .key_hash = 1,
        .component_type = 7,
        .state = @ptrCast(&tracker),
        .props = @ptrCast(&tracker),
        .hooks = @ptrCast(&tracker),
        .arena = std.heap.ArenaAllocator.init(std.testing.allocator),
        .vtable = &vt,
    };
    defer inst.arena.deinit();

    inst.unmount();
    try std.testing.expectEqual(@as(usize, 3), tracker.n);
    try std.testing.expectEqual(@as([4]u8, .{ 1, 2, 3, 0 }), tracker.order);
    try std.testing.expect(inst.unmounted);
    try std.testing.expect(inst.torn_down);
    try std.testing.expectEqual(@as(Generation, 2), inst.generation);

    inst.unmount();
    try std.testing.expectEqual(@as(usize, 3), tracker.n);
    try std.testing.expectEqual(@as(Generation, 2), inst.generation);
}

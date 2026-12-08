const std = @import("std");

pub const Refresh = struct {
    ctx: *anyopaque,
    @"fn": *const fn (*anyopaque) void,

    pub fn invoke(self: Refresh) void {
        self.@"fn"(self.ctx);
    }
};

pub const Command = struct {
    ctx: *anyopaque,
    @"fn": *const fn (ctx: *anyopaque, generation: u64) anyerror!void,
    can_execute_fn: *const fn (ctx: *anyopaque) bool,
};

pub const CommandSlot = struct {
    is_executing: bool = false,
    is_debouncing: bool = false,
    generation: u64 = 0,
    refresh: ?Refresh = null,

    pub fn currentGeneration(self: *const CommandSlot) u64 {
        return self.generation;
    }

    pub fn start(self: *CommandSlot, debounce: bool) u64 {
        self.generation +%= 1;
        self.is_executing = true;
        if (debounce) self.is_debouncing = true;
        return self.generation;
    }

    pub fn finish(self: *CommandSlot, gen: u64) bool {
        if (gen != self.generation) return false;
        self.is_executing = false;
        return true;
    }

    pub fn endDebounce(self: *CommandSlot) void {
        self.is_debouncing = false;
    }

    pub fn reset(self: *CommandSlot) void {
        self.is_executing = false;
        self.is_debouncing = false;
    }

    pub fn deinit(self: *CommandSlot) void {
        self.reset();
        self.refresh = null;
    }
};

pub const CommandHandle = struct {
    const Self = @This();

    slot: *CommandSlot,
    command: Command,

    pub fn isExecuting(self: Self) bool {
        return self.slot.is_executing;
    }

    pub fn isDebouncing(self: Self) bool {
        return self.slot.is_debouncing;
    }

    pub fn canExecute(self: Self) bool {
        return self.command.can_execute_fn(self.command.ctx);
    }

    pub fn generation(self: Self) u64 {
        return self.slot.currentGeneration();
    }

    pub fn isEnabled(self: Self) bool {
        return self.canExecute() and !self.slot.is_executing and !self.slot.is_debouncing;
    }

    pub fn execute(self: Self) void {
        const gen = self.begin(true) orelse return;
        self.command.@"fn"(self.command.ctx, gen) catch {
            _ = self.complete(gen);
        };
    }

    pub fn executeAsync(self: Self) void {
        const gen = self.begin(false) orelse return;
        self.command.@"fn"(self.command.ctx, gen) catch {
            _ = self.complete(gen);
        };
    }

    pub fn executeSync(self: Self) void {
        const gen = self.begin(false) orelse return;
        defer _ = self.complete(gen);
        self.command.@"fn"(self.command.ctx, gen) catch {};
    }

    fn begin(self: Self, debounce: bool) ?u64 {
        if (!self.canExecute()) return null;
        if (self.slot.is_executing) return null;
        if (debounce and self.slot.is_debouncing) return null;
        const gen = self.slot.start(debounce);
        self.refresh();
        return gen;
    }

    pub fn complete(self: Self, gen: u64) bool {
        if (!self.slot.finish(gen)) return false;
        self.refresh();
        return true;
    }

    pub fn endDebounce(self: Self) void {
        if (!self.slot.is_debouncing) return;
        self.slot.endDebounce();
        self.refresh();
    }

    pub fn reset(self: Self) void {
        self.slot.reset();
        self.refresh();
    }

    fn refresh(self: Self) void {
        if (self.slot.refresh) |r| r.invoke();
    }
};

const TestCtx = struct {
    calls: usize = 0,
    can: bool = true,
    fail: bool = false,
    auto_complete: bool = true,
    handle: ?*CommandHandle = null,
    last_generation: u64 = 0,
};

fn body(raw: *anyopaque, gen: u64) anyerror!void {
    const c: *TestCtx = @ptrCast(@alignCast(raw));
    c.calls += 1;
    c.last_generation = gen;
    if (c.fail) return error.CommandFailed;
    if (c.auto_complete) {
        _ = c.handle.?.complete(gen);
    }
}

fn canExec(raw: *anyopaque) bool {
    const c: *TestCtx = @ptrCast(@alignCast(raw));
    return c.can;
}

fn bumpRefresh(raw: *anyopaque) void {
    const p: *usize = @ptrCast(@alignCast(raw));
    p.* += 1;
}

fn makeFixture(slot: *CommandSlot, out: *CommandHandle, ctx: *TestCtx, refreshes: *usize) void {
    out.* = .{
        .slot = slot,
        .command = .{
            .ctx = @ptrCast(ctx),
            .@"fn" = body,
            .can_execute_fn = canExec,
        },
    };
    ctx.handle = out;
    slot.refresh = .{ .ctx = @ptrCast(refreshes), .@"fn" = bumpRefresh };
}

test "normal execution: body runs once, IsExecuting resets on completion" {
    var slot = CommandSlot{};
    defer slot.deinit();
    var handle: CommandHandle = undefined;
    var ctx = TestCtx{};
    var refreshes: usize = 0;
    makeFixture(&slot, &handle, &ctx, &refreshes);

    try std.testing.expect(!handle.isExecuting());
    handle.execute();
    try std.testing.expectEqual(@as(usize, 1), ctx.calls);
    try std.testing.expectEqual(@as(u64, 1), ctx.last_generation);
    try std.testing.expect(!handle.isExecuting());
    try std.testing.expect(handle.isDebouncing());
    try std.testing.expect(refreshes > 0);
}

test "exception reset: a throwing body never leaves IsExecuting stuck" {
    var slot = CommandSlot{};
    defer slot.deinit();
    var handle: CommandHandle = undefined;
    var ctx = TestCtx{ .fail = true };
    var refreshes: usize = 0;
    makeFixture(&slot, &handle, &ctx, &refreshes);

    handle.execute();
    try std.testing.expectEqual(@as(usize, 1), ctx.calls);
    try std.testing.expect(!handle.isExecuting());
}

test "debounce: leading edge runs, repeats dropped, stale completions ignored" {
    var slot = CommandSlot{};
    defer slot.deinit();
    var handle: CommandHandle = undefined;
    var ctx = TestCtx{ .auto_complete = false };
    var refreshes: usize = 0;
    makeFixture(&slot, &handle, &ctx, &refreshes);

    handle.execute();
    try std.testing.expectEqual(@as(usize, 1), ctx.calls);
    try std.testing.expect(handle.isExecuting() and handle.isDebouncing());

    handle.execute();
    try std.testing.expectEqual(@as(usize, 1), ctx.calls);

    try std.testing.expect(handle.complete(1));
    try std.testing.expect(!handle.isExecuting());
    handle.endDebounce();
    try std.testing.expect(!handle.isDebouncing());

    handle.execute();
    try std.testing.expectEqual(@as(usize, 2), ctx.calls);
    try std.testing.expect(handle.isExecuting());

    try std.testing.expect(!handle.complete(1));
    try std.testing.expect(handle.isExecuting());
    const g2 = handle.generation();
    try std.testing.expect(handle.complete(g2));
    try std.testing.expect(!handle.isExecuting());
}

test "CanExecute gates execute before anything runs" {
    var slot = CommandSlot{};
    defer slot.deinit();
    var handle: CommandHandle = undefined;
    var ctx = TestCtx{ .can = false };
    var refreshes: usize = 0;
    makeFixture(&slot, &handle, &ctx, &refreshes);

    handle.execute();
    try std.testing.expectEqual(@as(usize, 0), ctx.calls);
    try std.testing.expectEqual(@as(u64, 0), handle.generation());
    ctx.can = true;
    handle.execute();
    try std.testing.expectEqual(@as(usize, 1), ctx.calls);
}

test "IsEnabled = CanExecute && !IsExecuting && !IsDebouncing" {
    var slot = CommandSlot{};
    defer slot.deinit();
    var handle: CommandHandle = undefined;
    var ctx = TestCtx{ .auto_complete = false };
    var refreshes: usize = 0;
    makeFixture(&slot, &handle, &ctx, &refreshes);

    try std.testing.expect(handle.isEnabled());
    handle.execute();
    try std.testing.expect(!handle.isEnabled());
    try std.testing.expect(handle.complete(handle.generation()));
    try std.testing.expect(!handle.isEnabled());
    handle.endDebounce();
    try std.testing.expect(handle.isEnabled());
    ctx.can = false;
    try std.testing.expect(!handle.isEnabled());
}

test "executeSync auto-completes a synchronous command" {
    var slot = CommandSlot{};
    defer slot.deinit();
    var handle: CommandHandle = undefined;
    var ctx = TestCtx{ .auto_complete = false };
    var refreshes: usize = 0;
    makeFixture(&slot, &handle, &ctx, &refreshes);

    handle.executeSync();
    try std.testing.expectEqual(@as(usize, 1), ctx.calls);
    try std.testing.expect(!handle.isExecuting());
    try std.testing.expect(!handle.isDebouncing());
    try std.testing.expect(handle.isEnabled());
}

test "re-entrance: a trigger during execution is ignored even without debounce" {
    var slot = CommandSlot{};
    defer slot.deinit();
    var handle: CommandHandle = undefined;
    var ctx = TestCtx{ .auto_complete = false };
    var refreshes: usize = 0;
    makeFixture(&slot, &handle, &ctx, &refreshes);

    handle.executeAsync();
    const g = handle.generation();
    handle.executeAsync();
    try std.testing.expectEqual(@as(usize, 1), ctx.calls);
    try std.testing.expectEqual(g, handle.generation());
    try std.testing.expect(handle.complete(g));
}

test "negative: body error is observable to the caller (execute() swallows it)" {
    var ctx = TestCtx{ .fail = true, .handle = null };
    try std.testing.expectError(error.CommandFailed, body(@ptrCast(&ctx), 7));
    try std.testing.expectEqual(@as(usize, 1), ctx.calls);
}

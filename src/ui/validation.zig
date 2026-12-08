const std = @import("std");

pub const Validator = union(enum) {
    required: []const u8,
    min_len: LenRule,
    max_len: LenRule,
    email: []const u8,
    regex: PatternRule,
    contains: PatternRule,
    custom: CustomValidator,

    pub const LenRule = struct { n: usize, msg: []const u8 };
    pub const PatternRule = struct { pattern: []const u8, msg: []const u8 };

    pub const CustomValidator = struct {
        name: []const u8,
        ctx: ?*const anyopaque = null,
        check: *const fn (ctx: ?*const anyopaque, value: []const u8) bool,
    };

    pub fn check(self: Validator, value: []const u8) ?[]const u8 {
        return switch (self) {
            .required => |msg| if (blank(value)) msg else null,
            .min_len => |r| if (value.len < r.n) r.msg else null,
            .max_len => |r| if (value.len > r.n) r.msg else null,
            .email => |msg| if (!looksLikeEmail(value)) msg else null,
            .regex => |r| if (!regexMatch(r.pattern, value)) r.msg else null,
            .contains => |r| if (std.mem.indexOf(u8, value, r.pattern) == null) r.msg else null,
            .custom => |c| if (!c.check(c.ctx, value)) c.name else null,
        };
    }
};

pub fn required(msg: []const u8) Validator {
    return .{ .required = msg };
}
pub fn minLen(n: usize, msg: []const u8) Validator {
    return .{ .min_len = .{ .n = n, .msg = msg } };
}
pub fn maxLen(n: usize, msg: []const u8) Validator {
    return .{ .max_len = .{ .n = n, .msg = msg } };
}
pub fn email(msg: []const u8) Validator {
    return .{ .email = msg };
}
pub fn regex(pattern: []const u8, msg: []const u8) Validator {
    return .{ .regex = .{ .pattern = pattern, .msg = msg } };
}
pub fn contains(needle: []const u8, msg: []const u8) Validator {
    return .{ .contains = .{ .pattern = needle, .msg = msg } };
}
pub fn custom(c: Validator.CustomValidator) Validator {
    return .{ .custom = c };
}

fn blank(value: []const u8) bool {
    return std.mem.trim(u8, value, " \t\r\n").len == 0;
}

fn messageEq(a: ?[]const u8, b: ?[]const u8) bool {
    if (a == null or b == null) return a == null and b == null;
    return std.mem.eql(u8, a.?, b.?);
}

fn indexOfFrom(haystack: []const u8, start: usize, needle: u8) ?usize {
    var i = start;
    while (i < haystack.len) : (i += 1) {
        if (haystack[i] == needle) return i;
    }
    return null;
}

fn looksLikeEmail(value: []const u8) bool {
    const at = indexOfFrom(value, 0, '@') orelse return false;
    if (at == 0 or at + 1 >= value.len) return false;
    if (indexOfFrom(value, at + 1, '@') != null) return false;
    const dot = indexOfFrom(value, at + 1, '.') orelse return false;
    if (dot == at + 1 or dot + 1 >= value.len) return false;
    for (value) |c| {
        if (c == ' ' or c == '\t' or c == '\n' or c == '\r') return false;
    }
    return true;
}

fn matchHere(re: []const u8, text: []const u8, full: bool) bool {
    if (re.len == 0) return if (full) text.len == 0 else true;
    if (re.len >= 2 and re[1] == '*') {
        const atom = re[0];
        var i: usize = 0;
        while (i <= text.len) : (i += 1) {
            if (matchHere(re[2..], text[i..], full)) return true;
            if (i == text.len) break;
            if (!(atom == '.' or atom == text[i])) break;
        }
        return false;
    }
    if (re.len >= 2 and re[1] == '+') {
        const atom = re[0];
        if (text.len == 0) return false;
        if (!(atom == '.' or atom == text[0])) return false;
        var i: usize = 1;
        while (i <= text.len) : (i += 1) {
            if (matchHere(re[2..], text[i..], full)) return true;
            if (i == text.len) break;
            if (!(atom == '.' or atom == text[i])) break;
        }
        return false;
    }
    if (text.len == 0) return false;
    if (re[0] == '.' or re[0] == text[0]) return matchHere(re[1..], text[1..], full);
    return false;
}

fn regexMatch(pattern0: []const u8, text: []const u8) bool {
    var pattern = pattern0;
    var full = false;
    if (pattern.len > 0 and pattern[pattern.len - 1] == '$') {
        full = true;
        pattern = pattern[0 .. pattern.len - 1];
    }
    if (pattern.len > 0 and pattern[0] == '^') {
        return matchHere(pattern[1..], text, full);
    }
    var start: usize = 0;
    while (start <= text.len) : (start += 1) {
        if (matchHere(pattern, text[start..], full)) return true;
    }
    return false;
}

pub const Listener = struct {
    ctx: *anyopaque,
    notify: *const fn (ctx: *anyopaque) void,
};

pub const Config = struct {
    allocator: std.mem.Allocator,
    refresh: ?*const fn (ctx: *anyopaque) void = null,
    refresh_ctx: ?*anyopaque = null,
};

pub const FieldState = struct {
    validators: []const Validator = &.{},
    value: []const u8 = "",
    initial: []const u8 = "",
    touched: bool = false,
    dirty: bool = false,
    error_message: ?[]const u8 = null,
};

pub const Child = struct {
    key: []const u8,
    ctx: *ValidationContext,
};

pub const ContextPair = struct {
    parent: *ValidationContext,
    child: *ValidationContext,
};

pub const ValidationContext = struct {
    const Self = @This();

    allocator: std.mem.Allocator,
    cfg: Config,
    fields: std.StringHashMapUnmanaged(FieldState) = .empty,
    children: std.ArrayListUnmanaged(Child) = .empty,
    listeners: std.ArrayListUnmanaged(Listener) = .empty,

    pub fn init(cfg: Config) Self {
        return .{ .allocator = cfg.allocator, .cfg = cfg };
    }

    pub fn deinit(self: *Self) void {
        var it = self.fields.iterator();
        while (it.next()) |e| self.allocator.free(e.key_ptr.*);
        self.fields.deinit(self.allocator);
        for (self.children.items) |c| self.allocator.free(c.key);
        self.children.deinit(self.allocator);
        self.listeners.deinit(self.allocator);
    }

    pub fn register(self: *Self, field: []const u8, validators: []const Validator) void {
        self.registerWith(field, "", validators);
    }

    pub fn registerWith(self: *Self, field: []const u8, initial: []const u8, validators: []const Validator) void {
        if (self.fields.getPtr(field)) |slot| {
            slot.* = .{ .validators = validators, .initial = initial };
            self.emit();
            return;
        }
        const key = self.allocator.dupe(u8, field) catch return;
        self.fields.put(self.allocator, key, .{ .validators = validators, .initial = initial }) catch {
            self.allocator.free(key);
            return;
        };
        self.emit();
    }

    pub fn setInitial(self: *Self, field: []const u8, initial: []const u8) void {
        if (self.fields.getPtr(field)) |f| {
            f.initial = initial;
            f.dirty = !std.mem.eql(u8, f.value, initial);
            self.emit();
        }
    }

    pub fn validate(self: *Self, field: []const u8, value: []const u8) void {
        const f = self.fields.getPtr(field) orelse return;
        const before = f.*;
        f.value = value;
        f.dirty = !std.mem.eql(u8, value, f.initial);
        f.touched = true;
        f.error_message = null;
        for (f.validators) |v| {
            if (v.check(value)) |msg| {
                f.error_message = msg;
                break;
            }
        }
        const changed = !std.mem.eql(u8, before.value, f.value) or
            before.dirty != f.dirty or
            before.touched != f.touched or
            !messageEq(before.error_message, f.error_message);
        if (changed) self.emit();
    }

    pub fn markTouched(self: *Self, field: []const u8) void {
        if (self.fields.getPtr(field)) |f| {
            if (!f.touched) {
                f.touched = true;
                self.emit();
            }
        }
    }

    pub fn markAllTouched(self: *Self) void {
        var it = self.fields.iterator();
        while (it.next()) |e| e.value_ptr.touched = true;
        for (self.children.items) |c| c.ctx.markAllTouched();
        self.emit();
    }

    pub fn reset(self: *Self) void {
        var it = self.fields.iterator();
        while (it.next()) |e| {
            const f = e.value_ptr;
            f.value = f.initial;
            f.touched = false;
            f.dirty = false;
            f.error_message = null;
        }
        for (self.children.items) |c| c.ctx.reset();
        self.emit();
    }

    pub fn isValid(self: *const Self) bool {
        var it = self.fields.iterator();
        while (it.next()) |e| if (e.value_ptr.error_message != null) return false;
        for (self.children.items) |c| if (!c.ctx.isValid()) return false;
        return true;
    }

    pub fn isDirty(self: *const Self) bool {
        var it = self.fields.iterator();
        while (it.next()) |e| if (e.value_ptr.dirty) return true;
        for (self.children.items) |c| if (c.ctx.isDirty()) return true;
        return false;
    }

    pub fn isTouched(self: *const Self) bool {
        var it = self.fields.iterator();
        while (it.next()) |e| if (e.value_ptr.touched) return true;
        for (self.children.items) |c| if (c.ctx.isTouched()) return true;
        return false;
    }

    pub fn hasField(self: *const Self, field: []const u8) bool {
        return self.fields.contains(field);
    }

    pub fn getField(self: *const Self, name: []const u8) ?FieldState {
        return self.fields.get(name);
    }

    pub fn isFieldValid(self: *const Self, name: []const u8) bool {
        const f = self.getField(name) orelse return true;
        return f.error_message == null;
    }

    pub fn isFieldTouched(self: *const Self, name: []const u8) bool {
        const f = self.getField(name) orelse return false;
        return f.touched;
    }

    pub fn isFieldDirty(self: *const Self, name: []const u8) bool {
        const f = self.getField(name) orelse return false;
        return f.dirty;
    }

    pub fn messages(self: *const Self, name: []const u8) ?[]const u8 {
        const f = self.getField(name) orelse return null;
        return f.error_message;
    }

    pub fn fieldCount(self: *const Self) usize {
        return self.fields.count();
    }

    pub fn addListener(self: *Self, l: Listener) void {
        for (self.listeners.items) |existing| {
            if (existing.ctx == l.ctx and existing.notify == l.notify) return;
        }
        self.listeners.append(self.allocator, l) catch return;
    }

    pub fn removeListener(self: *Self, ctx: *anyopaque) void {
        var i: usize = 0;
        while (i < self.listeners.items.len) {
            if (self.listeners.items[i].ctx == ctx) {
                _ = self.listeners.orderedRemove(i);
            } else i += 1;
        }
    }

    fn emit(self: *Self) void {
        if (self.cfg.refresh) |r| r(self.cfg.refresh_ctx orelse @ptrCast(&self.cfg));
        var batch = std.ArrayListUnmanaged(Listener).empty;
        defer batch.deinit(self.allocator);
        batch.appendSlice(self.allocator, self.listeners.items) catch return;
        for (batch.items) |l| l.notify(l.ctx);
    }

    pub fn childCount(self: *const Self) usize {
        return self.children.items.len;
    }

    pub fn childAt(self: *const Self, index: usize) ?Child {
        if (index >= self.children.items.len) return null;
        return self.children.items[index];
    }

    pub fn findChild(self: *const Self, key: []const u8) ?*ValidationContext {
        for (self.children.items) |c| if (std.mem.eql(u8, c.key, key)) return c.ctx;
        return null;
    }
};

fn bubbleChanged(ctx: *anyopaque) void {
    const parent: *ValidationContext = @ptrCast(@alignCast(ctx));
    parent.emit();
}

pub fn linkChild(parent: *ValidationContext, child: *ValidationContext, key: []const u8) void {
    for (parent.children.items) |*c| {
        if (std.mem.eql(u8, c.key, key)) {
            c.ctx = child;
            parent.emit();
            return;
        }
    }
    const owned = parent.allocator.dupe(u8, key) catch return;
    parent.children.append(parent.allocator, .{ .key = owned, .ctx = child }) catch {
        parent.allocator.free(owned);
        return;
    };
    child.addListener(.{ .ctx = @ptrCast(parent), .notify = bubbleChanged });
    parent.emit();
}

pub fn useChildValidationContext(parent: *ValidationContext, child: *ValidationContext, key: []const u8) ContextPair {
    linkChild(parent, child, key);
    return .{ .parent = parent, .child = child };
}

test "built-in validators: required / minLen / maxLen / email / regex / contains" {
    try std.testing.expectEqualStrings("req", required("req").check(" ").?);
    try std.testing.expect(required("req").check("x") == null);
    try std.testing.expectEqualStrings("short", minLen(3, "short").check("ab").?);
    try std.testing.expect(minLen(3, "short").check("abc") == null);
    try std.testing.expectEqualStrings("long", maxLen(3, "long").check("abcd").?);
    try std.testing.expect(maxLen(3, "long").check("abc") == null);
    try std.testing.expect(email("bad").check("a@b") != null);
    try std.testing.expect(email("bad").check("a@b.co") == null);
    try std.testing.expect(regex("^a.*z$", "r").check("abcz") == null);
    try std.testing.expect(regex("^a.*z$", "r").check("abcz!") != null);
    try std.testing.expect(regex("^a+z$", "r").check("aaz") == null);
    try std.testing.expect(regex("^a+z$", "r").check("z") != null);
    try std.testing.expect(contains("@", "no at").check("a@b") == null);
    try std.testing.expect(contains("@", "no at").check("ab") != null);
}

const EvenCustom = struct {
    fn check(_: ?*const anyopaque, value: []const u8) bool {
        return value.len % 2 == 0;
    }
};

test "field state machine: touched / dirty / messages / validity" {
    const rules = [_]Validator{ required("name required"), minLen(3, "too short") };
    var ctx = ValidationContext.init(.{ .allocator = std.testing.allocator });
    defer ctx.deinit();

    ctx.registerWith("name", "hello", &rules);
    try std.testing.expectEqual(@as(usize, 1), ctx.fieldCount());
    try std.testing.expect(ctx.isValid());
    try std.testing.expect(!ctx.isDirty());
    try std.testing.expect(!ctx.isTouched());

    ctx.validate("name", "hi");
    try std.testing.expect(ctx.isTouched());
    try std.testing.expect(ctx.isDirty());
    try std.testing.expectEqualStrings("too short", ctx.messages("name").?);
    try std.testing.expect(!ctx.isValid());

    ctx.validate("name", "world");
    try std.testing.expect(ctx.isValid());
    try std.testing.expect(ctx.messages("name") == null);
    try std.testing.expect(ctx.isFieldDirty("name"));
}

test "markAllTouched and reset restore the initial state" {
    const rules = [_]Validator{required("required")};
    var ctx = ValidationContext.init(.{ .allocator = std.testing.allocator });
    defer ctx.deinit();
    ctx.registerWith("email", "a@b.co", &rules);

    ctx.validate("email", "");
    try std.testing.expect(!ctx.isValid());
    ctx.markAllTouched();
    try std.testing.expect(ctx.isTouched());

    ctx.reset();
    try std.testing.expect(ctx.isValid());
    try std.testing.expect(!ctx.isDirty());
    try std.testing.expect(!ctx.isTouched());
    try std.testing.expectEqualStrings("a@b.co", ctx.getField("email").?.value);
    try std.testing.expect(ctx.messages("email") == null);
}

test "parent/child association via host-stable key" {
    var parent = ValidationContext.init(.{ .allocator = std.testing.allocator });
    defer parent.deinit();
    var child = ValidationContext.init(.{ .allocator = std.testing.allocator });
    defer child.deinit();

    const p_rules = [_]Validator{required("p")};
    const c_rules = [_]Validator{email("bad email")};
    parent.register("owner", &p_rules);
    child.register("contact", &c_rules);

    const pair = useChildValidationContext(&parent, &child, "login.email");
    try std.testing.expect(pair.parent == &parent);
    try std.testing.expect(pair.child == &child);
    try std.testing.expectEqual(@as(usize, 1), parent.childCount());
    try std.testing.expect(parent.findChild("login.email").? == &child);

    try std.testing.expect(parent.isValid());
    child.validate("contact", "not-an-email");
    try std.testing.expect(!child.isValid());
    try std.testing.expect(!parent.isValid());
    parent.markAllTouched();
    try std.testing.expect(child.isTouched());
    parent.reset();
    try std.testing.expect(parent.isValid());
    try std.testing.expect(child.isValid());
    try std.testing.expect(!child.isTouched());
}

const Probe = struct {
    refreshes: usize = 0,
    changed: usize = 0,

    fn refresh(ctx: *anyopaque) void {
        const p: *Probe = @ptrCast(@alignCast(ctx));
        p.refreshes += 1;
    }
    fn onChanged(ctx: *anyopaque) void {
        const p: *Probe = @ptrCast(@alignCast(ctx));
        p.changed += 1;
    }
};

test "Changed listeners and injected refresh callback fire on state change" {
    var probe = Probe{};
    var ctx = ValidationContext.init(.{
        .allocator = std.testing.allocator,
        .refresh = Probe.refresh,
        .refresh_ctx = @ptrCast(&probe),
    });
    defer ctx.deinit();
    ctx.addListener(.{ .ctx = @ptrCast(&probe), .notify = Probe.onChanged });
    ctx.addListener(.{ .ctx = @ptrCast(&probe), .notify = Probe.onChanged });

    const rules = [_]Validator{required("req")};
    ctx.register("x", &rules);
    ctx.validate("x", "y");
    ctx.markAllTouched();
    ctx.reset();
    try std.testing.expectEqual(@as(usize, 4), probe.refreshes);
    try std.testing.expectEqual(@as(usize, 4), probe.changed);

    ctx.removeListener(@ptrCast(&probe));
    ctx.validate("x", "z");
    try std.testing.expectEqual(@as(usize, 5), probe.refreshes);
    try std.testing.expectEqual(@as(usize, 4), probe.changed);
}

test "custom validator + negative cases: failures are observed, no-op paths stay quiet" {
    var probe = Probe{};
    var ctx = ValidationContext.init(.{
        .allocator = std.testing.allocator,
        .refresh = Probe.refresh,
        .refresh_ctx = @ptrCast(&probe),
    });
    defer ctx.deinit();

    const rules = [_]Validator{custom(.{ .name = "even length", .check = EvenCustom.check })};
    ctx.register("code", &rules);

    ctx.validate("code", "abc");
    try std.testing.expect(!ctx.isValid());
    try std.testing.expectEqualStrings("even length", ctx.messages("code").?);

    const after_first = probe.refreshes;
    ctx.validate("code", "abc");
    try std.testing.expectEqual(after_first, probe.refreshes);

    const before = probe.refreshes;
    ctx.validate("ghost", "x");
    try std.testing.expectEqual(before, probe.refreshes);
    try std.testing.expect(!ctx.hasField("ghost"));

    ctx.validate("code", "abcd");
    try std.testing.expect(ctx.isValid());
    var child = ValidationContext.init(.{ .allocator = std.testing.allocator });
    defer child.deinit();
    child.register("f", &[_]Validator{required("f")});
    child.validate("f", "");
    try std.testing.expect(!child.isValid());
    try std.testing.expect(ctx.isValid());
}

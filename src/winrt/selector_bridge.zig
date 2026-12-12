const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

const element_factory = @import("element_factory.zig");

const IID_IUnknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");
const IID_IPropertyValue = abi.Guid.initString("4bd682dd-7554-40e9-9a9b-82654ede7e62");
const RPC_E_WRONG_THREAD: u32 = 0x8001010E;

fn sok() abi.HRESULT {
    return abi.hrFromBits(abi.S_OK);
}
fn fail(bits: u32) abi.HRESULT {
    return abi.hrFromBits(bits);
}
fn guidEq(a: *const abi.Guid, b: *const abi.Guid) bool {
    return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
}
fn unknownVtbl(obj: *anyopaque) *const abi.IUnknown_Vtbl {
    return @ptrCast(@alignCast(@as(*const *const abi.IUnknown_Vtbl, @ptrCast(@alignCast(obj))).*));
}
fn addRefObject(obj: *anyopaque) void {
    _ = unknownVtbl(obj).AddRef(obj);
}
fn releaseObject(obj: *anyopaque) void {
    _ = unknownVtbl(obj).Release(obj);
}

pub const RuleInput = struct {
    token: []const u8,
    template: ?*anyopaque = null,
};

const Rule = struct {
    token: []const u8,
    template: ?*anyopaque,
};

pub const Created = struct {
    selector: *anyopaque,
    overrides: *Selector,
};

pub const Selector = struct {
    overrides_iface: InterfacePtr = .{ .vtbl = &overrides_vtbl },
    allocator: std.mem.Allocator,
    refcount: u32 = 1,
    owner_thread: u32,
    inner: ?*anyopaque = null,
    rules: []Rule = &.{},
    default_template: ?*anyopaque = null,

    const InterfacePtr = extern struct { vtbl: *const anyopaque };

    fn destroyResources(self: *Selector) void {
        for (self.rules) |r| {
            self.allocator.free(r.token);
            if (r.template) |t| releaseObject(t);
        }
        if (self.rules.len != 0) self.allocator.free(self.rules);
        self.rules = &.{};
        if (self.default_template) |t| {
            self.default_template = null;
            releaseObject(t);
        }
    }

    fn destroySelf(self: *Selector) void {
        if (self.inner) |inner| {
            self.inner = null;
            releaseObject(inner);
        }
        self.destroyResources();
        self.allocator.destroy(self);
    }
};

fn selfFrom(p: *anyopaque) *Selector {
    return @fieldParentPtr("overrides_iface", @as(*Selector.InterfacePtr, @ptrCast(@alignCast(p))));
}

fn qi(p: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
    const s = selfFrom(p);
    if (guidEq(riid, &IID_IUnknown) or guidEq(riid, abi.IID_IInspectable) or
        guidEq(riid, &gen.IID_IDataTemplateSelectorOverrides))
    {
        _ = addRef(p);
        out.* = @ptrCast(&s.overrides_iface);
        return sok();
    }
    @as(*?*anyopaque, @ptrCast(out)).* = null;
    if (s.inner) |inner| return unknownVtbl(inner).QueryInterface(inner, riid, out);
    return fail(abi.E_NOINTERFACE);
}

fn addRef(p: *anyopaque) callconv(.winapi) u32 {
    const s = selfFrom(p);
    s.refcount += 1;
    return s.refcount;
}

fn release(p: *anyopaque) callconv(.winapi) u32 {
    const s = selfFrom(p);
    if (s.refcount == 0) return 0;
    s.refcount -= 1;
    const n = s.refcount;
    if (n == 0) s.destroySelf();
    return n;
}

fn noIids(_: *anyopaque, count: ?*u32, _: [*]?*abi.Guid) callconv(.winapi) abi.HRESULT {
    if (count) |c| c.* = 0;
    return sok();
}
fn noRcn(_: *anyopaque, name: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
    name.* = null;
    return sok();
}
fn noTrust(_: *anyopaque, trust: *?abi.TrustLevel) callconv(.winapi) abi.HRESULT {
    trust.* = null;
    return sok();
}

pub fn matchRule(rules: []const Rule, item: []const u8) ?usize {
    for (rules, 0..) |r, i| {
        if (std.mem.eql(u8, r.token, item)) return i;
    }
    var i: usize = item.len;
    while (i > 0) {
        i -= 1;
        if (item[i] != '|' and item[i] != 0x1f) continue;
        for (rules, 0..) |r, ri| {
            if (std.mem.eql(u8, r.token, item[0..i])) return ri;
        }
    }
    return null;
}

fn itemText(item: ?*anyopaque, buf: *[512]u8) ?[]const u8 {
    const it = item orelse return null;
    var pv: ?*anyopaque = null;
    if (abi.hrBits(unknownVtbl(it).QueryInterface(it, &IID_IPropertyValue, @ptrCast(&pv))) != abi.S_OK) return null;
    const pv_ptr = pv orelse return null;
    defer releaseObject(pv_ptr);
    const vtbl: *const element_factory.IPropertyValue_Vtbl = @ptrCast(@alignCast(
        @as(*const *const element_factory.IPropertyValue_Vtbl, @ptrCast(@alignCast(pv_ptr))).*,
    ));
    var hs: ?abi.HSTRING = null;
    if (abi.hrBits(vtbl.GetString(pv_ptr, &hs)) != abi.S_OK) return null;
    var owned = hstring.HString{ .handle = hs orelse return null };
    defer owned.deinit();
    const wide = owned.wide() orelse return null;
    const n = hstring.utf16ToUtf8Buf(buf, wide);
    return buf[0..n];
}

fn selectTemplateCore(
    p: *anyopaque,
    item: ?*anyopaque,
    container: ?*anyopaque,
    out: *?*anyopaque,
) callconv(.winapi) abi.HRESULT {
    _ = container;
    const s = selfFrom(p);
    out.* = null;
    if (abi.currentThreadId() != s.owner_thread) return fail(RPC_E_WRONG_THREAD);
    var buf: [512]u8 = undefined;
    if (itemText(item, &buf)) |text| {
        if (matchRule(s.rules, text)) |idx| {
            if (s.rules[idx].template) |tmpl| {
                addRefObject(tmpl);
                out.* = tmpl;
                return sok();
            }
        }
    }
    if (s.default_template) |tmpl| {
        addRefObject(tmpl);
        out.* = tmpl;
    }
    return sok();
}

fn selectTemplateCore2(p: *anyopaque, item: ?*anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
    return selectTemplateCore(p, item, null, out);
}

const overrides_vtbl = gen.IDataTemplateSelectorOverrides_Vtbl{
    .base = .{
        .base = .{ .QueryInterface = qi, .AddRef = addRef, .Release = release },
        .GetIids = noIids,
        .GetRuntimeClassName = noRcn,
        .GetTrustLevel = noTrust,
    },
    .SelectTemplateCore = selectTemplateCore,
    .SelectTemplateCore_2 = selectTemplateCore2,
};

pub fn createSelector(
    allocator: std.mem.Allocator,
    rules: []const RuleInput,
    default_template: ?*anyopaque,
) !Created {
    const self = try allocator.create(Selector);
    self.* = .{ .allocator = allocator, .owner_thread = abi.currentThreadId() };
    errdefer allocator.destroy(self);
    errdefer self.destroyResources();

    if (rules.len != 0) {
        self.rules = try allocator.alloc(Rule, rules.len);
        @memset(self.rules, .{ .token = &.{}, .template = null });
    }
    for (rules, 0..) |in, i| {
        const token = try allocator.dupe(u8, in.token);
        self.rules[i] = .{ .token = token, .template = in.template };
        if (in.template) |t| addRefObject(t);
    }
    if (default_template) |t| {
        addRefObject(t);
        self.default_template = t;
    }

    var hs = try hstring.HString.initUtf8(allocator, gen.class_id_DataTemplateSelector);
    defer hs.deinit();
    var factory_raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(hs.handle, &gen.IID_IDataTemplateSelectorFactory, &factory_raw));
    var factory = abi.ComPtr(gen.IDataTemplateSelectorFactory_Vtbl).init(factory_raw, abi.currentThreadId());
    defer factory.deinit();

    var inner: ?*anyopaque = null;
    var instance: ?*anyopaque = null;
    try abi.check(factory.vtbl.CreateInstance(factory.ptr, @ptrCast(&self.overrides_iface), @ptrCast(&inner), &instance));
    const inst = instance orelse {
        if (inner) |i| releaseObject(i);
        return error.ActivationReturnedNull;
    };
    self.inner = inner;
    return .{ .selector = inst, .overrides = self };
}

pub fn releaseInstance(selector: *anyopaque) void {
    releaseObject(selector);
}

const FakeObject = struct {
    vtbl: *const abi.IUnknown_Vtbl = &fake_unknown_vtbl,
    refcount: u32 = 1,
    iid: ?*const abi.Guid = null,
};
fn fakeQi(p: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
    const self: *FakeObject = @ptrCast(@alignCast(p));
    if (self.iid) |iid| {
        if (!guidEq(riid, iid) and !guidEq(riid, &IID_IUnknown)) {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return fail(abi.E_NOINTERFACE);
        }
    }
    self.refcount += 1;
    out.* = p;
    return sok();
}
fn fakeAddRef(p: *anyopaque) callconv(.winapi) u32 {
    const self: *FakeObject = @ptrCast(@alignCast(p));
    self.refcount += 1;
    return self.refcount;
}
fn fakeRelease(p: *anyopaque) callconv(.winapi) u32 {
    const self: *FakeObject = @ptrCast(@alignCast(p));
    if (self.refcount != 0) self.refcount -= 1;
    return self.refcount;
}
const fake_unknown_vtbl = abi.IUnknown_Vtbl{
    .QueryInterface = fakeQi,
    .AddRef = fakeAddRef,
    .Release = fakeRelease,
};

const FakePropValue = struct {
    vtbl: *const element_factory.IPropertyValue_Vtbl,
    refcount: u32 = 1,
    text: *const hstring.HString,
};

fn fakePvQi(p: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
    if (!guidEq(riid, &IID_IPropertyValue) and !guidEq(riid, &IID_IUnknown) and !guidEq(riid, abi.IID_IInspectable)) {
        @as(*?*anyopaque, @ptrCast(out)).* = null;
        return fail(abi.E_NOINTERFACE);
    }
    const self: *FakePropValue = @ptrCast(@alignCast(p));
    self.refcount += 1;
    out.* = p;
    return sok();
}
fn fakePvAddRef(p: *anyopaque) callconv(.winapi) u32 {
    const self: *FakePropValue = @ptrCast(@alignCast(p));
    self.refcount += 1;
    return self.refcount;
}
fn fakePvRelease(p: *anyopaque) callconv(.winapi) u32 {
    const self: *FakePropValue = @ptrCast(@alignCast(p));
    if (self.refcount != 0) self.refcount -= 1;
    return self.refcount;
}
fn fakePvGetString(p: *anyopaque, out: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
    const self: *FakePropValue = @ptrCast(@alignCast(p));
    const wide = self.text.wide() orelse return fail(abi.E_FAIL);
    var copy: ?abi.HSTRING = null;
    if (abi.hrBits(w.api_ms_win.core_winrt_string.WindowsCreateString(wide.ptr, @intCast(wide.len), &copy)) != abi.S_OK) return fail(abi.E_FAIL);
    out.* = copy;
    return sok();
}

test "Selector overrides vtable layout" {
    try std.testing.expectEqual(@as(usize, 8 * @sizeOf(usize)), @sizeOf(gen.IDataTemplateSelectorOverrides_Vtbl));
    try std.testing.expectEqual(@as(usize, 6 * @sizeOf(usize)), @offsetOf(gen.IDataTemplateSelectorOverrides_Vtbl, "SelectTemplateCore"));
    try std.testing.expectEqual(@as(usize, 7 * @sizeOf(usize)), @offsetOf(gen.IDataTemplateSelectorOverrides_Vtbl, "SelectTemplateCore_2"));
}

test "matchRule maps exact tokens, separator prefixes and misses" {
    const rules = [_]Rule{
        .{ .token = "alpha", .template = null },
        .{ .token = "2", .template = null },
        .{ .token = "2|home-key", .template = null },
    };
    try std.testing.expectEqual(@as(?usize, 0), matchRule(&rules, "alpha"));
    try std.testing.expectEqual(@as(?usize, 2), matchRule(&rules, "2|home-key\x1fHome"));
    try std.testing.expectEqual(@as(?usize, 1), matchRule(&rules, "2|other\x1fOther"));
    try std.testing.expectEqual(@as(?usize, null), matchRule(&rules, "44|nope"));
    try std.testing.expectEqual(@as(?usize, null), matchRule(&rules, ""));
}

test "Selector maps a boxed item string to the longest matching rule" {
    var text = try hstring.HString.initUtf8(std.testing.allocator, "2|home-key\x1fHome");
    defer text.deinit();

    var pv_vtbl: element_factory.IPropertyValue_Vtbl = undefined;
    pv_vtbl.base = .{
        .base = .{ .QueryInterface = fakePvQi, .AddRef = fakePvAddRef, .Release = fakePvRelease },
        .GetIids = noIids,
        .GetRuntimeClassName = noRcn,
        .GetTrustLevel = noTrust,
    };
    pv_vtbl.GetString = fakePvGetString;
    var pv = FakePropValue{ .vtbl = &pv_vtbl, .text = &text };

    var short_tmpl = FakeObject{};
    var long_tmpl = FakeObject{};
    var rules = [_]Rule{
        .{ .token = "2", .template = @ptrCast(&short_tmpl) },
        .{ .token = "2|home-key", .template = @ptrCast(&long_tmpl) },
    };
    var sel = Selector{
        .allocator = std.testing.allocator,
        .owner_thread = abi.currentThreadId(),
        .rules = &rules,
    };
    var out: ?*anyopaque = null;
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(selectTemplateCore(@ptrCast(&sel.overrides_iface), @ptrCast(&pv), null, &out)));
    try std.testing.expectEqual(@as(?*anyopaque, @ptrCast(&long_tmpl)), out);
    try std.testing.expectEqual(@as(u32, 2), long_tmpl.refcount);
    try std.testing.expectEqual(@as(u32, 1), short_tmpl.refcount);
}

test "Selector QI returns the outer for its own IIDs and delegates the rest to inner" {    var sel = Selector{ .allocator = std.testing.allocator, .owner_thread = abi.currentThreadId() };
    var fake = FakeObject{ .iid = &gen.IID_IDataTemplateSelector };
    sel.inner = @ptrCast(&fake);

    var out: *anyopaque = undefined;
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(qi(@ptrCast(&sel.overrides_iface), &IID_IUnknown, &out)));
    try std.testing.expectEqual(@as(*anyopaque, @ptrCast(&sel.overrides_iface)), out);
    try std.testing.expectEqual(@as(u32, 2), sel.refcount);

    try std.testing.expectEqual(abi.S_OK, abi.hrBits(qi(@ptrCast(&sel.overrides_iface), &gen.IID_IDataTemplateSelectorOverrides, &out)));
    try std.testing.expectEqual(@as(*anyopaque, @ptrCast(&sel.overrides_iface)), out);
    try std.testing.expectEqual(@as(u32, 3), sel.refcount);

    try std.testing.expectEqual(abi.S_OK, abi.hrBits(qi(@ptrCast(&sel.overrides_iface), &gen.IID_IDataTemplateSelector, &out)));
    try std.testing.expectEqual(@as(*anyopaque, @ptrCast(&fake)), out);
    try std.testing.expectEqual(@as(u32, 2), fake.refcount);

    const other = abi.Guid.initString("11111111-2222-3333-4444-555555555555");
    try std.testing.expectEqual(abi.E_NOINTERFACE, abi.hrBits(qi(@ptrCast(&sel.overrides_iface), &other, &out)));
    try std.testing.expect(@as(*?*anyopaque, @ptrCast(&out)).* == null);
}

test "Selector SelectTemplateCore returns default with AddRef and rejects foreign threads" {
    var tmpl = FakeObject{};
    var sel = Selector{
        .allocator = std.testing.allocator,
        .owner_thread = abi.currentThreadId(),
        .default_template = @ptrCast(&tmpl),
    };
    var out: ?*anyopaque = null;
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(selectTemplateCore(@ptrCast(&sel.overrides_iface), null, null, &out)));
    try std.testing.expectEqual(@as(?*anyopaque, @ptrCast(&tmpl)), out);
    try std.testing.expectEqual(@as(u32, 2), tmpl.refcount);

    out = @ptrFromInt(1);
    sel.owner_thread = abi.currentThreadId() +% 1;
    try std.testing.expectEqual(RPC_E_WRONG_THREAD, abi.hrBits(selectTemplateCore(@ptrCast(&sel.overrides_iface), null, null, &out)));
    try std.testing.expect(out == null);
}

test "Selector refcount reaches zero and frees its allocation" {
    const a = std.testing.allocator;
    var sel = try a.create(Selector);
    sel.* = .{ .allocator = a, .owner_thread = abi.currentThreadId() };
    const p: *anyopaque = @ptrCast(&sel.overrides_iface);
    try std.testing.expectEqual(@as(u32, 2), addRef(p));
    try std.testing.expectEqual(@as(u32, 1), release(p));
    try std.testing.expectEqual(@as(u32, 0), release(p));
}

test "Selector aggregates a real DataTemplateSelector (soft-skip without WinUI runtime)" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const rules = [_]RuleInput{.{ .token = "a" }};
    const created = createSelector(arena.allocator(), &rules, null) catch return error.SkipZigTest;
    defer releaseInstance(created.selector);
    var out: ?*anyopaque = null;
    try std.testing.expectEqual(abi.S_OK, abi.hrBits(selectTemplateCore(@ptrCast(&created.overrides.overrides_iface), null, null, &out)));
    try std.testing.expect(out == null);
}

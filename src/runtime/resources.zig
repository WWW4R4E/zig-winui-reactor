const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const log = @import("zig_winrt").log;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

const collections = @import("../winrt/gen_collections.zig");

const IID_IActivationFactory = abi.Guid.initString("00000035-0000-0000-c000-000000000046");

pub const IActivationFactory_Vtbl = extern struct {
    base: abi.IUnknown_Vtbl,
    ActivateInstance: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};
pub const IActivationFactory = abi.ComPtr(IActivationFactory_Vtbl);

fn step(what: []const u8, hr: abi.HRESULT) !void {
    abi.check(hr) catch |e| {
        log.err("resources: {s} = 0x{X:0>8} ({s})\n", .{ what, abi.hrBits(hr), @errorName(e) });
        return e;
    };
    log.trace("resources: {s} ok\n", .{what});
}

var app_resources_map: ?collections.IMapObjectObject = null;

pub fn appResources() ?collections.IMapObjectObject {
    return app_resources_map;
}

pub fn hasKey(allocator: std.mem.Allocator, key: []const u8) ?bool {
    const map = app_resources_map orelse return null;
    var f = propertyValueStatics(allocator) catch return null;
    defer f.deinit();
    var hk = hstring.HString.initUtf8(allocator, key) catch return null;
    defer hk.deinit();
    var boxed: ?*anyopaque = null;
    _ = f.vtbl.CreateString(f.ptr, hk.handle, &boxed);
    var found: bool = false;
    const hr = map.vtbl.HasKey(map.ptr, boxed, &found);
    if (abi.check(hr)) |_| {
        return found;
    } else |_| {
        return null;
    }
}

const IID_IPropertyValueStatics = abi.Guid.initString("629bdbc8-d932-4ff4-96b9-8d96c5c1e858");
const IPropertyValueStatics_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    CreateEmpty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateUInt8: *const fn (*anyopaque, u8, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateInt16: *const fn (*anyopaque, i16, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateUInt16: *const fn (*anyopaque, u16, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateInt32: *const fn (*anyopaque, i32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateUInt32: *const fn (*anyopaque, u32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateInt64: *const fn (*anyopaque, i64, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateUInt64: *const fn (*anyopaque, u64, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateSingle: *const fn (*anyopaque, f32, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateDouble: *const fn (*anyopaque, f64, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateChar16: *const fn (*anyopaque, u16, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateBoolean: *const fn (*anyopaque, bool, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateString: *const fn (*anyopaque, ?abi.HSTRING, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

fn propertyValueStatics(allocator: std.mem.Allocator) !abi.ComPtr(IPropertyValueStatics_Vtbl) {
    var cid = try hstring.HString.initUtf8(allocator, "Windows.Foundation.PropertyValue");
    defer cid.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &IID_IPropertyValueStatics, &raw));
    return abi.ComPtr(IPropertyValueStatics_Vtbl).init(raw, abi.currentThreadId());
}

fn cacheAppResourcesMap(res_dict_raw: *anyopaque) void {
    if (app_resources_map != null) return;
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(res_dict_raw, abi.currentThreadId());
    var out: *anyopaque = undefined;
    const hr = base.vtbl.base.QueryInterface(base.ptr, &collections.IID_IMapObjectObject, &out);
    if (abi.check(hr)) |_| {
        app_resources_map = collections.IMapObjectObject.init(out, abi.currentThreadId());
        log.trace("resources: Application.Resources IMap cached\n", .{});
    } else |e| {
        log.err("resources: QI IMap<Object,Object> failed: {s} HRESULT=0x{X:0>8}\n", .{ @errorName(e), abi.hrBits(hr) });
    }
}

pub fn install(allocator: std.mem.Allocator, application: *anyopaque) !void {
    log.trace("resources: install enter\n", .{});
    var hs = try hstring.HString.initUtf8(allocator, gen.class_id_XamlControlsResources);
    defer hs.deinit();
    var res_raw: *w.system.win_rt.IInspectable = undefined;
    try step("RoActivateInstance(XamlControlsResources)", core.RoActivateInstance(hs.handle, &res_raw));
    const resources_obj = @as(*anyopaque, @ptrCast(res_raw));

    try appendToApplicationResources(application, resources_obj);
    log.status("resources: XamlControlsResources merged\n", .{});

    try mergeXaml(allocator, application, @embedFile("generated_default_styles.xaml"));
    log.status("resources: runtime-missing default styles merged\n", .{});
}

pub fn mergeXaml(allocator: std.mem.Allocator, application: *anyopaque, xaml: []const u8) !void {
    log.trace("resources: mergeXaml enter\n", .{});
    var cid = try hstring.HString.initUtf8(allocator, gen.class_id_XamlReader);
    defer cid.deinit();
    var factory_raw: *anyopaque = undefined;
    try step("RoGetActivationFactory(XamlReader)", core.RoGetActivationFactory(cid.handle, &gen.IID_IXamlReaderStatics, &factory_raw));
    var reader = abi.ComPtr(gen.IXamlReaderStatics_Vtbl).init(factory_raw, abi.currentThreadId());
    defer reader.deinit();

    var hx = try hstring.HString.initUtf8(allocator, xaml);
    defer hx.deinit();
    var out: ?*anyopaque = null;
    try step("XamlReader.Load(dictionary)", reader.vtbl.Load(reader.ptr, hx.handle, &out));
    const dict_obj = out orelse return error.XamlLoadReturnedNull;

    try appendToApplicationResources(application, dict_obj);
    log.status("resources: custom XAML dictionary merged\n", .{});
}

fn appendToApplicationResources(application: *anyopaque, obj: *anyopaque) !void {
    var app_iface = try queryInterface(application, &gen.IID_IApplication, gen.IApplication_Vtbl);
    defer app_iface.deinit();
    var res_dict_raw: ?*anyopaque = null;
    try step("get_Resources", app_iface.vtbl.get_Resources(app_iface.ptr, &res_dict_raw));

    cacheAppResourcesMap(res_dict_raw.?);

    var dict = try queryInterface(res_dict_raw.?, &gen.IID_IResourceDictionary, gen.IResourceDictionary_Vtbl);
    defer dict.deinit();
    var merged_raw: ?*anyopaque = null;
    try step("get_MergedDictionaries", dict.vtbl.get_MergedDictionaries(dict.ptr, &merged_raw));

    const vector = collections.fromOpaque(merged_raw.?);
    try step("IVector.Append", vector.vtbl.Append(vector.ptr, obj));
}

fn queryInterface(
    obj: *anyopaque,
    iid: *const abi.Guid,
    comptime Vtbl: type,
) !abi.ComPtr(Vtbl) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    const hr = base.vtbl.base.QueryInterface(base.ptr, iid, &out);
    try step("QueryInterface", hr);
    return abi.ComPtr(Vtbl).init(out, abi.currentThreadId());
}

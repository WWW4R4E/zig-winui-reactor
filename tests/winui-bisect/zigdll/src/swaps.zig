const std = @import("std");

const abi = @import("zig_winrt").abi;
const hstring = @import("zig_winrt").hstring;
const gen = @import("zig_winui").gen;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

const gpa = std.heap.page_allocator;

const IID_IPropertyValueStatics = abi.Guid.initString("629bdbc8-d932-4ff4-96b9-8d96c5c1e858");

const PropertyValueStatics_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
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

fn query(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type) !abi.ComPtr(Vtbl) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(Vtbl).init(out, abi.currentThreadId());
}

fn activateInstance(class_id: []const u8) !*anyopaque {
    var hs = try hstring.HString.initUtf8(gpa, class_id);
    defer hs.deinit();
    var raw: *w.system.win_rt.IInspectable = undefined;
    try abi.check(core.RoActivateInstance(hs.handle, &raw));
    return @ptrCast(raw);
}

fn activateComposable(class_id: []const u8, factory_iid: *const abi.Guid, comptime FactoryVtbl: type) !*anyopaque {
    var hs = try hstring.HString.initUtf8(gpa, class_id);
    defer hs.deinit();
    var factory_raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(hs.handle, factory_iid, &factory_raw));
    var factory = abi.ComPtr(FactoryVtbl).init(factory_raw, abi.currentThreadId());
    defer factory.deinit();
    var inner: ?*anyopaque = null;
    var instance: ?*anyopaque = null;
    try abi.check(factory.vtbl.CreateInstance(factory.ptr, null, @ptrCast(&inner), &instance));
    return instance.?;
}

fn boxString(text: []const u8) !*anyopaque {
    var cid = try hstring.HString.initUtf8(gpa, "Windows.Foundation.PropertyValue");
    defer cid.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &IID_IPropertyValueStatics, &raw));
    var statics = abi.ComPtr(PropertyValueStatics_Vtbl).init(raw, abi.currentThreadId());
    defer statics.deinit();
    var value = try hstring.HString.initUtf8(gpa, text);
    defer value.deinit();
    var boxed: ?*anyopaque = null;
    try abi.check(statics.vtbl.CreateString(statics.ptr, value.handle, &boxed));
    return boxed.?;
}

export fn zig_set_button_content(button: *anyopaque) callconv(.c) c_int {
    const boxed = boxString("Button") catch return 1;
    var cc = query(button, &gen.IID_IContentControl, gen.IContentControl_Vtbl) catch return 2;
    defer cc.deinit();
    abi.check(cc.vtbl.put_Content(cc.ptr, boxed)) catch return 3;
    return 0;
}

export fn zig_append_child(panel: *anyopaque, child: *anyopaque) callconv(.c) c_int {
    var panel_iface = query(panel, &gen.IID_IPanel, gen.IPanel_Vtbl) catch return 1;
    defer panel_iface.deinit();
    var children_raw: ?*anyopaque = null;
    abi.check(panel_iface.vtbl.get_Children(panel_iface.ptr, &children_raw)) catch return 2;
    var children = gen.IVector_Inspectable.init(children_raw.?, abi.currentThreadId());
    defer children.deinit();
    abi.check(children.vtbl.Append(children.ptr, child)) catch return 3;
    return 0;
}

export fn zig_merge_resources() callconv(.c) c_int {
    var hs = hstring.HString.initUtf8(gpa, gen.class_id_Application) catch return 1;
    defer hs.deinit();
    var raw: *anyopaque = undefined;
    abi.check(core.RoGetActivationFactory(hs.handle, &gen.IID_IApplicationStatics, &raw)) catch return 2;
    var statics = abi.ComPtr(gen.IApplicationStatics_Vtbl).init(raw, abi.currentThreadId());
    defer statics.deinit();
    var cur: ?*anyopaque = null;
    abi.check(statics.vtbl.get_Current(statics.ptr, &cur)) catch return 3;
    var app = query(cur.?, &gen.IID_IApplication, gen.IApplication_Vtbl) catch return 4;
    defer app.deinit();
    const rd = activateInstance(gen.class_id_ResourceDictionary) catch return 5;
    abi.check(app.vtbl.put_Resources(app.ptr, rd)) catch return 6;
    var rdi = query(rd, &gen.IID_IResourceDictionary, gen.IResourceDictionary_Vtbl) catch return 7;
    defer rdi.deinit();
    var merged_raw: ?*anyopaque = null;
    abi.check(rdi.vtbl.get_MergedDictionaries(rdi.ptr, &merged_raw)) catch return 8;
    var merged = gen.IVector_Inspectable.init(merged_raw.?, abi.currentThreadId());
    defer merged.deinit();
    const xcr = activateInstance(gen.class_id_XamlControlsResources) catch return 9;
    abi.check(merged.vtbl.Append(merged.ptr, xcr)) catch return 10;
    return 0;
}

export fn zig_create_panel_activation() callconv(.c) ?*anyopaque {
    return activateInstance(gen.class_id_StackPanel) catch null;
}

export fn zig_create_panel_composable() callconv(.c) ?*anyopaque {
    return activateComposable(gen.class_id_StackPanel, &gen.IID_IStackPanelFactory, gen.IStackPanelFactory_Vtbl) catch null;
}

export fn zig_create_button() callconv(.c) ?*anyopaque {
    return activateComposable(gen.class_id_Button, &gen.IID_IButtonFactory, gen.IButtonFactory_Vtbl) catch null;
}

export fn zig_create_window() callconv(.c) ?*anyopaque {
    return activateComposable(gen.class_id_Window, &gen.IID_IWindowFactory, gen.IWindowFactory_Vtbl) catch null;
}

export fn zig_set_content(window: *anyopaque, panel: *anyopaque) callconv(.c) c_int {
    var win = query(window, &gen.IID_IWindow, gen.IWindow_Vtbl) catch return 1;
    defer win.deinit();
    var uie = query(panel, &gen.IID_IUIElement, abi.IInspectable_Vtbl) catch return 2;
    defer uie.deinit();
    abi.check(win.vtbl.put_Content(win.ptr, uie.ptr)) catch return 3;
    return 0;
}

export fn zig_activate(window: *anyopaque) callconv(.c) c_int {
    var win = query(window, &gen.IID_IWindow, gen.IWindow_Vtbl) catch return 1;
    defer win.deinit();
    abi.check(win.vtbl.Activate(win.ptr)) catch return 2;
    return 0;
}

export fn zig_coinitialize_sta() callconv(.c) c_int {
    const hr = w.ole32.CoInitializeEx(null, w.system.com.COINIT_APARTMENTTHREADED);
    return @intCast(abi.hrBits(hr));
}

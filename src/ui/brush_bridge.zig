const std = @import("std");
const a = std.heap.page_allocator;

const abi = @import("zig_winrt").abi;
const activation = @import("zig_winrt").activation;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const log = @import("zig_winrt").log;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

const ir = @import("ir.zig");

fn queryInterface(obj: *anyopaque, iid: *const abi.Guid, comptime V: type) !abi.ComPtr(V) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(V).init(out, abi.currentThreadId());
}

fn release(obj: ?*anyopaque) void {
    if (obj) |o| {
        var base = abi.ComPtr(abi.IInspectable_Vtbl).init(o, abi.currentThreadId());
        base.deinit();
    }
}

fn color(argb: u32) gen.Color {
    return .{
        .A = @truncate(argb >> 24),
        .R = @truncate(argb >> 16),
        .G = @truncate(argb >> 8),
        .B = @truncate(argb),
    };
}

fn attachToShape(shape_ref: *const ir.RefSlot, brush: *anyopaque) !void {
    const shape = shape_ref.obj orelse return error.ShapeNotMounted;
    var ishape = try queryInterface(shape, &gen.IID_IShape, gen.IShape_Vtbl);
    defer ishape.deinit();
    try abi.check(ishape.vtbl.put_Fill(ishape.ptr, brush));
}

pub const IID_IAcrylicBrushStatics2 = abi.Guid.initString("6e3eb0bd-20a1-52ea-aede-478061012279");
const IAcrylicBrushStatics2_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_TintLuminosityOpacityProperty: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

pub const IID_IXamlCompositionBrushBase = abi.Guid.initString("feaead28-5cd0-5e58-bcea-8670f832aca9");
const IXamlCompositionBrushBase_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_FallbackColor: *const fn (*anyopaque, *gen.Color) callconv(.winapi) abi.HRESULT,
    put_FallbackColor: *const fn (*anyopaque, gen.Color) callconv(.winapi) abi.HRESULT,
};

fn boxDouble(v: f64) !*anyopaque {
    var f = try activation.activationFactory(
        a,
        "Windows.Foundation.PropertyValue",
        &@import("clipboard_data.zig").IID_IPropertyValueStatics,
        @import("clipboard_data.zig").PropertyValueStatics_Vtbl,
    );
    defer f.deinit();
    var out: ?*anyopaque = null;
    try abi.check(f.vtbl.CreateDouble(f.ptr, v, &out));
    return out orelse error.NoBoxedDouble;
}

fn luminosityProperty() !*anyopaque {
    var f = try activation.activationFactory(
        a,
        gen.class_id_AcrylicBrush,
        &IID_IAcrylicBrushStatics2,
        IAcrylicBrushStatics2_Vtbl,
    );
    defer f.deinit();
    var out: ?*anyopaque = null;
    try abi.check(f.vtbl.get_TintLuminosityOpacityProperty(f.ptr, &out));
    return out orelse error.NoLuminosityProperty;
}

fn activateAcrylicBrush() !*anyopaque {
    var factory = try activation.activationFactory(
        a,
        gen.class_id_AcrylicBrush,
        &gen.IID_IAcrylicBrushFactory,
        gen.IAcrylicBrushFactory_Vtbl,
    );
    defer factory.deinit();
    var inner: ?*anyopaque = null;
    var instance: ?*anyopaque = null;
    try abi.check(factory.vtbl.CreateInstance(factory.ptr, null, @ptrCast(&inner), &instance));
    return instance orelse error.NoBrush;
}

pub const AcrylicRecipe = struct {
    tint_argb: u32,
    fallback_argb: u32,
    tint_opacity: f64,
    luminosity_opacity: ?f64 = null,
};

pub const AcrylicBrushSlot = struct {
    brush: ?*anyopaque = null,
    attached_obj: ?*anyopaque = null,

    pub fn needsAttach(self: *const AcrylicBrushSlot, shape_ref: *const ir.RefSlot) bool {
        return self.brush == null or self.attached_obj == null or self.attached_obj != shape_ref.obj;
    }

    pub fn attach(self: *AcrylicBrushSlot, shape_ref: *const ir.RefSlot, recipe: AcrylicRecipe) void {
        self.detach();
        const brush = activateAcrylicBrush() catch |e| {
            log.err("brush_bridge: activate AcrylicBrush failed: {s}\n", .{@errorName(e)});
            return;
        };
        self.brush = brush;
        self.sync(recipe);
        attachToShape(shape_ref, brush) catch |e| {
            log.err("brush_bridge: acrylic put_Fill failed: {s}\n", .{@errorName(e)});
            self.detach();
            return;
        };
        self.attached_obj = shape_ref.obj;
    }

    pub fn sync(self: *AcrylicBrushSlot, recipe: AcrylicRecipe) void {
        const brush = self.brush orelse return;
        if (queryInterface(brush, &gen.IID_IAcrylicBrush, gen.IAcrylicBrush_Vtbl)) |ac_const| {
            var ac = ac_const;
            defer ac.deinit();
            abi.check(ac.vtbl.put_TintColor(ac.ptr, color(recipe.tint_argb))) catch |e| {
                log.err("brush_bridge: put_TintColor failed: {s}\n", .{@errorName(e)});
            };
            abi.check(ac.vtbl.put_TintOpacity(ac.ptr, recipe.tint_opacity)) catch |e| {
                log.err("brush_bridge: put_TintOpacity failed: {s}\n", .{@errorName(e)});
            };
        } else |e| {
            log.err("brush_bridge: QI IAcrylicBrush failed: {s}\n", .{@errorName(e)});
        }
        if (queryInterface(brush, &IID_IXamlCompositionBrushBase, IXamlCompositionBrushBase_Vtbl)) |base_const| {
            var base = base_const;
            defer base.deinit();
            abi.check(base.vtbl.put_FallbackColor(base.ptr, color(recipe.fallback_argb))) catch |e| {
                log.err("brush_bridge: put_FallbackColor failed: {s}\n", .{@errorName(e)});
            };
        } else |e| {
            log.err("brush_bridge: QI IXamlCompositionBrushBase failed: {s}\n", .{@errorName(e)});
        }
        if (recipe.luminosity_opacity) |lo| {
            const boxed = boxDouble(lo) catch |e| {
                log.err("brush_bridge: boxDouble failed: {s}\n", .{@errorName(e)});
                return;
            };
            defer release(boxed);
            if (queryInterface(brush, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl)) |dep_const| {
                var dep = dep_const;
                defer dep.deinit();
                const dp = luminosityProperty() catch |e| {
                    log.err("brush_bridge: luminosityProperty failed: {s}\n", .{@errorName(e)});
                    return;
                };
                defer release(dp);
                abi.check(dep.vtbl.SetValue(dep.ptr, dp, boxed)) catch |e| {
                    log.err("brush_bridge: SetValue(TintLuminosityOpacity) failed: {s}\n", .{@errorName(e)});
                };
            } else |e| {
                log.err("brush_bridge: QI IDependencyObject failed: {s}\n", .{@errorName(e)});
            }
        }
    }

    pub fn detach(self: *AcrylicBrushSlot) void {
        release(self.brush);
        self.brush = null;
        self.attached_obj = null;
    }
};

pub const IID_IRadialGradientBrush = abi.Guid.initString("5d493ce1-b844-546a-b772-b3bcba7e98ee");
pub const IID_IRadialGradientBrushFactory = abi.Guid.initString("d90ba26e-9e67-54bd-a2d9-61c8f9f1d433");

const IRadialGradientBrush_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Center: *const fn (*anyopaque, *gen.Point) callconv(.winapi) abi.HRESULT,
    put_Center: *const fn (*anyopaque, gen.Point) callconv(.winapi) abi.HRESULT,
    get_RadiusX: *const fn (*anyopaque, *f64) callconv(.winapi) abi.HRESULT,
    put_RadiusX: *const fn (*anyopaque, f64) callconv(.winapi) abi.HRESULT,
    get_RadiusY: *const fn (*anyopaque, *f64) callconv(.winapi) abi.HRESULT,
    put_RadiusY: *const fn (*anyopaque, f64) callconv(.winapi) abi.HRESULT,
    get_GradientOrigin: *const fn (*anyopaque, *gen.Point) callconv(.winapi) abi.HRESULT,
    put_GradientOrigin: *const fn (*anyopaque, gen.Point) callconv(.winapi) abi.HRESULT,
    get_MappingMode: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
    put_MappingMode: *const fn (*anyopaque, i32) callconv(.winapi) abi.HRESULT,
    get_InterpolationSpace: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
    put_InterpolationSpace: *const fn (*anyopaque, i32) callconv(.winapi) abi.HRESULT,
    get_SpreadMethod: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
    put_SpreadMethod: *const fn (*anyopaque, i32) callconv(.winapi) abi.HRESULT,
    get_GradientStops: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

pub const RadialGradientRecipe = struct {
    mapping: i32 = 0,
    spread: i32 = 0,
    center_x: f64 = 0.5,
    center_y: f64 = 0.5,
    radius_x: f64 = 0.5,
    radius_y: f64 = 0.5,
    origin_x: f64 = 0.5,
    origin_y: f64 = 0.5,
};

fn loadRadialBrushFromXaml() !*anyopaque {
    const xaml =
        \\<Rectangle xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        \\  xmlns:media="using:Microsoft.UI.Xaml.Media" Width="200" Height="200">
        \\  <Rectangle.Fill>
        \\    <media:RadialGradientBrush Center="0.5,0.5" GradientOrigin="0.5,0.5"
        \\        MappingMode="RelativeToBoundingBox" RadiusX="0.5" RadiusY="0.5" SpreadMethod="Pad">
        \\      <GradientStop Offset="0.0" Color="Yellow"/>
        \\      <GradientStop Offset="1.0" Color="Blue"/>
        \\    </media:RadialGradientBrush>
        \\  </Rectangle.Fill>
        \\</Rectangle>
    ;
    var reader = try activation.activationFactory(
        a,
        gen.class_id_XamlReader,
        &gen.IID_IXamlReaderStatics,
        gen.IXamlReaderStatics_Vtbl,
    );
    defer reader.deinit();
    var hs = try hstring.HString.initUtf8(a, xaml);
    defer hs.deinit();
    var loaded_raw: ?*anyopaque = null;
    try abi.check(reader.vtbl.Load(reader.ptr, hs.handle, &loaded_raw));
    const loaded = loaded_raw orelse return error.XamlLoadFailed;
    defer release(loaded);
    var shape = try queryInterface(loaded, &gen.IID_IShape, gen.IShape_Vtbl);
    defer shape.deinit();
    var fill_raw: ?*anyopaque = null;
    try abi.check(shape.vtbl.get_Fill(shape.ptr, &fill_raw));
    return fill_raw orelse error.NoFill;
}

pub const RadialGradientBrushSlot = struct {
    brush: ?*anyopaque = null,
    attached_obj: ?*anyopaque = null,

    pub fn needsAttach(self: *const RadialGradientBrushSlot, shape_ref: *const ir.RefSlot) bool {
        return self.brush == null or self.attached_obj == null or self.attached_obj != shape_ref.obj;
    }

    pub fn attach(self: *RadialGradientBrushSlot, shape_ref: *const ir.RefSlot, recipe: RadialGradientRecipe) void {
        self.detach();
        const brush = loadRadialBrushFromXaml() catch |e| {
            log.err("brush_bridge: radial load failed: {s}\n", .{@errorName(e)});
            return;
        };
        self.brush = brush;
        self.sync(recipe);
        attachToShape(shape_ref, brush) catch |e| {
            log.err("brush_bridge: radial put_Fill failed: {s}\n", .{@errorName(e)});
            self.detach();
            return;
        };
        self.attached_obj = shape_ref.obj;
    }

    pub fn sync(self: *RadialGradientBrushSlot, recipe: RadialGradientRecipe) void {
        const brush = self.brush orelse return;
        var rg = queryInterface(brush, &IID_IRadialGradientBrush, IRadialGradientBrush_Vtbl) catch |e| {
            log.err("brush_bridge: QI IRadialGradientBrush failed: {s}\n", .{@errorName(e)});
            return;
        };
        defer rg.deinit();
        abi.check(rg.vtbl.put_Center(rg.ptr, .{ .X = @floatCast(recipe.center_x), .Y = @floatCast(recipe.center_y) })) catch {};
        abi.check(rg.vtbl.put_RadiusX(rg.ptr, recipe.radius_x)) catch {};
        abi.check(rg.vtbl.put_RadiusY(rg.ptr, recipe.radius_y)) catch {};
        abi.check(rg.vtbl.put_GradientOrigin(rg.ptr, .{ .X = @floatCast(recipe.origin_x), .Y = @floatCast(recipe.origin_y) })) catch {};
        abi.check(rg.vtbl.put_MappingMode(rg.ptr, if (recipe.mapping == 0) 1 else 0)) catch {};
        abi.check(rg.vtbl.put_SpreadMethod(rg.ptr, recipe.spread)) catch {};
    }

    pub fn detach(self: *RadialGradientBrushSlot) void {
        release(self.brush);
        self.brush = null;
        self.attached_obj = null;
    }
};

test "brush bridge vtables keep the verified WinMD slots" {
    try std.testing.expectEqual(@as(usize, 6 * @sizeOf(usize)), @offsetOf(IAcrylicBrushStatics2_Vtbl, "get_TintLuminosityOpacityProperty"));
    try std.testing.expectEqual(@as(usize, 7 * @sizeOf(usize)), @offsetOf(IXamlCompositionBrushBase_Vtbl, "put_FallbackColor"));
    try std.testing.expectEqual(@as(usize, 15 * @sizeOf(usize)), @offsetOf(@import("clipboard_data.zig").PropertyValueStatics_Vtbl, "CreateDouble"));
    try std.testing.expectEqual(@as(usize, 19 * @sizeOf(usize)), @offsetOf(IRadialGradientBrush_Vtbl, "put_SpreadMethod"));
}

test "ARGB to WinUI Color preserves every channel" {
    const c = color(0xFF102030);
    try std.testing.expectEqual(@as(u8, 0xFF), c.A);
    try std.testing.expectEqual(@as(u8, 0x10), c.R);
    try std.testing.expectEqual(@as(u8, 0x20), c.G);
    try std.testing.expectEqual(@as(u8, 0x30), c.B);
}

test "brush slots soft-fail on an unmounted shape ref" {
    var ref: ir.RefSlot = .{};
    var acrylic: AcrylicBrushSlot = .{};
    var radial: RadialGradientBrushSlot = .{};
    try std.testing.expect(acrylic.needsAttach(&ref));
    try std.testing.expect(radial.needsAttach(&ref));
    acrylic.attach(&ref, .{ .tint_argb = 0, .fallback_argb = 0, .tint_opacity = 0 });
    radial.attach(&ref, .{});
    try std.testing.expect(acrylic.brush == null);
    try std.testing.expect(radial.brush == null);
}

//! Parameterized `IReference<T>` interfaces that the generator does not emit.
//!
//! `PropertyValue.Create*` returns an `IPropertyValue*`. WinRT setters typed
//! `IReference<T>` require that object's `IReference<T>` interface pointer,
//! which has a different vtable. Passing the `IPropertyValue*` compiles and
//! reports success but corrupts the target object.

const std = @import("std");
const abi = @import("zig_winrt").abi;
const piid = @import("zig_winrt").piid;
const gen = @import("zig_winui").gen;

const prefix = "pinterface({61c17706-2d65-11e0-9ae8-d48564015472};";

pub const IID_IReference_Boolean = piid.fromSignature(prefix ++ "b1)");
pub const IReference_Boolean_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Value: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
};

pub const IID_IReference_DateTime = piid.fromSignature(prefix ++ "struct(Windows.Foundation.DateTime;i8))");
pub const IReference_DateTime_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Value: *const fn (*anyopaque, *gen.DateTime) callconv(.winapi) abi.HRESULT,
};

pub const IID_IReference_TimeSpan = piid.fromSignature(prefix ++ "struct(Windows.Foundation.TimeSpan;i8))");
pub const IReference_TimeSpan_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Value: *const fn (*anyopaque, *gen.TimeSpan) callconv(.winapi) abi.HRESULT,
};

pub const IID_IReference_Rect = piid.fromSignature(prefix ++ "struct(Windows.Foundation.Rect;f4;f4;f4;f4))");
pub const IReference_Rect_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Value: *const fn (*anyopaque, *gen.Rect) callconv(.winapi) abi.HRESULT,
};

pub const IID_IReference_Point = piid.fromSignature(prefix ++ "struct(Windows.Foundation.Point;f4;f4))");
pub const IReference_Point_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Value: *const fn (*anyopaque, *gen.Point) callconv(.winapi) abi.HRESULT,
};

pub const IID_IReference_Vector2 = piid.fromSignature(prefix ++ "struct(Windows.Foundation.Numerics.Vector2;f4;f4))");
pub const IReference_Vector2_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Value: *const fn (*anyopaque, *gen.Vector2) callconv(.winapi) abi.HRESULT,
};

test "IReference_i4 derivation matches the generated binding" {
    const expected = @import("zig_winui").gen.IID_IReference_i4;
    const derived = piid.fromSignature(prefix ++ "i4)");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&derived));
}

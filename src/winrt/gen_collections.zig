const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
pub const IVector_Vtbl = gen.IVector_Inspectable_Vtbl;
pub const IVector = gen.IVector_Inspectable;
pub const IID_IVector_IInspectable = gen.IID_IVector_Inspectable;
const handwritten = @import("zig_winrt").collections;
pub const IMapObjectObject_Vtbl = handwritten.IMapObjectObject_Vtbl;
pub const IMapObjectObject = handwritten.IMapObjectObject;
pub const IID_IMapObjectObject = handwritten.IID_IMapObjectObject;

pub fn fromOpaque(ptr: *anyopaque) IVector {
    return IVector.init(ptr, abi.currentThreadId());
}

test "generated IVector PIID matches the historical hand-written literal" {
    const literal = @import("zig_winrt").string_vector.IID_IVector_IInspectable;
    try std.testing.expectEqualSlices(
        u8,
        std.mem.asBytes(&IID_IVector_IInspectable),
        std.mem.asBytes(&literal),
    );
}

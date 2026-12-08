const std = @import("std");

const abi = @import("zig_winrt").abi;
const activation = @import("zig_winrt").activation;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const w = @import("win32");
const com = w.system.com;

const bootstrap = @import("../runtime/bootstrap.zig");

const github_icon_path =
    "M48.854 0C21.839 0 0 22 0 49.217c0 21.756 13.993 40.172 33.405 46.69 2.427.49 3.316-1.059 3.316-2.362 0-1.141-.08-5.052-.08-9.127-13.59 2.934-16.42-5.867-16.42-5.867-2.184-5.704-5.42-7.17-5.42-7.17-4.448-3.015.324-3.015.324-3.015 4.934.326 7.523 5.052 7.523 5.052 4.367 7.496 11.404 5.378 14.235 4.074.404-3.178 1.699-5.378 3.074-6.6-10.839-1.141-22.243-5.378-22.243-24.283 0-5.378 1.94-9.778 5.014-13.2-.485-1.222-2.184-6.275.486-13.038 0 0 4.125-1.304 13.426 5.052a46.97 46.97 0 0 1 12.214-1.63c4.125 0 8.33.571 12.213 1.63 9.302-6.356 13.427-5.052 13.427-5.052 2.67 6.763.97 11.816.485 13.038 3.155 3.422 5.015 7.822 5.015 13.2 0 18.905-11.404 23.06-22.324 24.283 1.78 1.548 3.316 4.481 3.316 9.126 0 6.6-.08 11.897-.08 13.526 0 1.304.89 2.853 3.316 2.364 19.412-6.52 33.405-24.935 33.405-46.691C97.707 22 75.788 0 48.854 0z";

const type_kind_metadata: i32 = 1;
const geometry_type_name = "Microsoft.UI.Xaml.Media.Geometry";
const IID_IGeometry = abi.Guid.initString("dc102dcc-3be2-5414-8599-94b6e76ef39b");
const IGeometry_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Transform: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    put_Transform: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_Bounds: *const fn (*anyopaque, *gen.Rect) callconv(.winapi) abi.HRESULT,
};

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

test "R2 projection: IXamlBindingHelperStatics.ConvertValue vtable + IID + TypeName" {
    const expected_iid = [16]u8{
        0xd3, 0xda, 0xc7, 0x93, 0xc2, 0xf9, 0x72, 0x53,
        0x84, 0xdc, 0x9e, 0x9c, 0x46, 0x61, 0xd0, 0x83,
    };
    try std.testing.expectEqualSlices(u8, &expected_iid, &gen.IID_IXamlBindingHelperStatics.Bytes);

    try std.testing.expectEqual((6 + 5) * @sizeOf(usize), @offsetOf(gen.IXamlBindingHelperStatics_Vtbl, "ConvertValue"));

    const ConvertValue = *const fn (*anyopaque, gen.TypeName, ?*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT;
    const actual = @TypeOf(@as(gen.IXamlBindingHelperStatics_Vtbl, undefined).ConvertValue);
    try std.testing.expect(actual == ConvertValue);

    try std.testing.expectEqual(@as(usize, 16), @sizeOf(gen.TypeName));
    try std.testing.expectEqual(@as(usize, 0), @offsetOf(gen.TypeName, "Name"));
    try std.testing.expectEqual(@as(usize, @sizeOf(usize)), @offsetOf(gen.TypeName, "Kind"));

    try std.testing.expectEqual(@as(usize, 827), github_icon_path.len);
}

fn boxPath(allocator: std.mem.Allocator, path: []const u8) !abi.ComPtr(abi.IInspectable_Vtbl) {
    var pv = try activation.activationFactory(
        allocator,
        "Windows.Foundation.PropertyValue",
        &IID_IPropertyValueStatics,
        IPropertyValueStatics_Vtbl,
    );
    defer pv.deinit();
    var hs = try hstring.HString.initUtf8(allocator, path);
    defer hs.deinit();
    var out: ?*anyopaque = null;
    try abi.check(pv.vtbl.CreateString(pv.ptr, hs.handle, &out));
    return abi.ComPtr(abi.IInspectable_Vtbl).init(out.?, abi.currentThreadId());
}

const ConvertOutcome = union(enum) {
    bounds: gen.Rect,
    rejected: void,
    no_xaml_context: void,
};

fn tryConvert(
    allocator: std.mem.Allocator,
    statics: gen.IXamlBindingHelperStatics,
    boxed_path: *anyopaque,
    name: []const u8,
    kind: i32,
) ConvertOutcome {
    var hs = hstring.HString.initUtf8(allocator, name) catch return .rejected;
    defer hs.deinit();
    const tn = gen.TypeName{ .Name = hs.handle, .Kind = kind };

    var out: ?*anyopaque = null;
    const hr = statics.vtbl.ConvertValue(statics.ptr, tn, boxed_path, &out);
    abi.check(hr) catch |e| {
        std.debug.print("R2 probe: Name='{s}' Kind={d} ConvertValue HRESULT=0x{X:0>8} ({s})\n", .{ name, kind, abi.hrBits(hr), @errorName(e) });
        if (abi.hrBits(hr) == 0x8001010E) return .no_xaml_context;
        return .rejected;
    };
    const raw = out orelse {
        std.debug.print("R2 probe: Name='{s}' Kind={d} ConvertValue returned null\n", .{ name, kind });
        return .rejected;
    };

    var geom = abi.ComPtr(abi.IInspectable_Vtbl).init(raw, abi.currentThreadId());
    defer geom.deinit();
    var ig = geom.query(&IID_IGeometry, IGeometry_Vtbl) catch |e| {
        std.debug.print("R2 probe: Name='{s}' Kind={d} QI IGeometry failed ({s})\n", .{ name, kind, @errorName(e) });
        return .rejected;
    };
    defer ig.deinit();

    var bounds: gen.Rect = undefined;
    abi.check(ig.vtbl.get_Bounds(ig.ptr, &bounds)) catch |e| {
        std.debug.print("R2 probe: Name='{s}' Kind={d} get_Bounds failed ({s})\n", .{ name, kind, @errorName(e) });
        return .rejected;
    };
    return .{ .bounds = bounds };
}

const WorkerResult = struct {
    ok: bool = false,
    no_xaml_context: bool = false,
    kind: i32 = -1,
    bounds: gen.Rect = .{ .X = 0, .Y = 0, .Width = 0, .Height = 0 },
};

fn worker(result: *WorkerResult) void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const a = arena.allocator();

    const init_hr = w.ole32.CoInitializeEx(null, com.COINIT_APARTMENTTHREADED);
    if (abi.hrBits(init_hr) != abi.S_OK and abi.hrBits(init_hr) != abi.S_FALSE and
        abi.hrBits(init_hr) != abi.RPC_E_CHANGED_MODE)
    {
        std.debug.print("R2: CoInitializeEx(STA) failed 0x{X:0>8}\n", .{abi.hrBits(init_hr)});
        return;
    }
    defer w.ole32.CoUninitialize();

    bootstrap.bootstrap() catch |e| {
        std.debug.print("R2: bootstrap unavailable ({s}) — skipping real-COM check\n", .{@errorName(e)});
        return;
    };

    var statics = activation.activationFactory(
        a,
        "Microsoft.UI.Xaml.Markup.XamlBindingHelper",
        &gen.IID_IXamlBindingHelperStatics,
        gen.IXamlBindingHelperStatics_Vtbl,
    ) catch |e| {
        std.debug.print("R2: activation unavailable ({s}) — skipping real-COM check\n", .{@errorName(e)});
        return;
    };
    defer statics.deinit();

    var boxed = boxPath(a, github_icon_path) catch |e| {
        std.debug.print("R2: boxPath failed ({s})\n", .{@errorName(e)});
        return;
    };
    defer boxed.deinit();

    const names = [_][]const u8{ geometry_type_name, "Geometry" };
    const kinds = [_]i32{ type_kind_metadata, 0, 2 };
    for (names) |name| {
        for (kinds) |kind| {
            switch (tryConvert(a, statics, boxed.ptr, name, kind)) {
                .bounds => |r| {
                    std.debug.print(
                        "R2 probe: Name='{s}' Kind={d} -> bounds (x={d}, y={d}, w={d}, h={d})\n",
                        .{ name, kind, r.X, r.Y, r.Width, r.Height },
                    );
                    if (r.Width != 0 and r.Height != 0) {
                        result.* = .{ .ok = true, .kind = kind, .bounds = r };
                        return;
                    }
                },
                .no_xaml_context => result.no_xaml_context = true,
                .rejected => {},
            }
        }
    }
}

test "R2 real COM: ConvertValue(github path) -> Geometry with nonzero bounds" {
    var result: WorkerResult = .{};
    const t = try std.Thread.spawn(.{}, worker, .{&result});
    t.join();

    if (result.ok) {
        std.debug.print(
            "R2: PASS Name='{s}' Kind={d} bounds=(x={d}, y={d}, w={d}, h={d})\n",
            .{ geometry_type_name, result.kind, result.bounds.X, result.bounds.Y, result.bounds.Width, result.bounds.Height },
        );
        return;
    }
    if (result.no_xaml_context) {
        std.debug.print(
            "R2: SKIP — ConvertValue needs a started WinUI Application; headless test process " ++
                "returned RPC_E_WRONG_THREAD. Structural test above passed; " ++
                "real bounds verification belongs in R4 on-device (Kind={d}, Name='{s}').\n",
            .{ type_kind_metadata, geometry_type_name },
        );
        return error.SkipZigTest;
    }
    return error.TestUnexpectedResult;
}

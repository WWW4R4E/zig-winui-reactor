const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const log = @import("zig_winrt").log;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

pub const OnLaunchedFn = *const fn (*anyopaque) callconv(.c) void;

const IID_IUnknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");
const IID_IInspectable = abi.Guid.initString("af86e2e0-b12d-4c6a-9c5a-d7aa65101e90");
const IID_IApplicationOverrides = abi.Guid.initString("a33e81ef-c665-503b-8827-d27ef1720a06");
const IID_IXamlMetadataProvider = abi.Guid.initString("a96251f0-2214-5d53-8746-ce99a2593cd7");
const IID_IXamlControlsXamlMetaDataProvider = abi.Guid.initString("17fa3f58-3472-5aa2-a0f8-1ab8a519573d");

const OverridesVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    OnLaunched: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
};

const MetadataVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    GetXamlType: *const fn (*anyopaque, ?*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    GetXamlType_2: *const fn (*anyopaque, ?abi.HSTRING, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    GetXmlnsDefinitions: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

pub const ProviderVtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    GetXamlType: *const fn (*anyopaque, ?*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    GetXamlType_2: *const fn (*anyopaque, ?abi.HSTRING, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    GetXmlnsDefinitions: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};

pub const Overrides = struct {
    overrides_iface: InterfacePtr = .{ .vtbl = &overrides_vtbl },
    metadata_iface: InterfacePtr = .{ .vtbl = &metadata_vtbl },

    refcount: u32 = 1,
    outer: ?*anyopaque = null,
    ctx: *anyopaque = undefined,
    on_launched: OnLaunchedFn = undefined,

    provider: ?*anyopaque = null,

    const InterfacePtr = extern struct { vtbl: *const anyopaque };

    pub fn init(ctx: *anyopaque, on_launched: OnLaunchedFn) Overrides {
        return .{ .ctx = ctx, .on_launched = on_launched };
    }

    fn selfFromOverrides(p: *anyopaque) *Overrides {
        return @fieldParentPtr("overrides_iface", @as(*InterfacePtr, @ptrCast(@alignCast(p))));
    }
    fn selfFromMetadata(p: *anyopaque) *Overrides {
        return @fieldParentPtr("metadata_iface", @as(*InterfacePtr, @ptrCast(@alignCast(p))));
    }
    fn selfFrom(p: *anyopaque) *Overrides {
        const slot: *const *const anyopaque = @ptrCast(@alignCast(p));
        return if (slot.* == @as(*const anyopaque, @ptrCast(&metadata_vtbl)))
            selfFromMetadata(p)
        else
            selfFromOverrides(p);
    }

    const overrides_vtbl: OverridesVtbl = .{
        .base = .{
            .base = .{ .QueryInterface = qi, .AddRef = addRef, .Release = release },
            .GetIids = getIids,
            .GetRuntimeClassName = getRuntimeClassName,
            .GetTrustLevel = getTrustLevel,
        },
        .OnLaunched = onLaunchedThunk,
    };

    const metadata_vtbl: MetadataVtbl = .{
        .base = .{
            .base = .{ .QueryInterface = qi, .AddRef = addRef, .Release = release },
            .GetIids = getIids,
            .GetRuntimeClassName = getRuntimeClassName,
            .GetTrustLevel = getTrustLevel,
        },
        .GetXamlType = getXamlType,
        .GetXamlType_2 = getXamlType2,
        .GetXmlnsDefinitions = getXmlnsDefinitions,
    };

    fn qi(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const o = selfFromOverrides(self);
        const s: *Overrides = blk: {
            const slot: *const *const anyopaque = @ptrCast(@alignCast(self));
            break :blk if (slot.* == @as(*const anyopaque, @ptrCast(&metadata_vtbl)))
                selfFromMetadata(self)
            else
                o;
        };
        if (guidEq(riid, &IID_IUnknown) or guidEq(riid, &IID_IInspectable) or
            guidEq(riid, &IID_IApplicationOverrides))
        {
            _ = addRef(@ptrCast(&s.overrides_iface));
            out.* = @ptrCast(&s.overrides_iface);
            return abi.hrFromBits(abi.S_OK);
        }
        if (guidEq(riid, &IID_IXamlMetadataProvider)) {
            _ = addRef(@ptrCast(&s.metadata_iface));
            out.* = @ptrCast(&s.metadata_iface);
            return abi.hrFromBits(abi.S_OK);
        }
        if (s.outer) |outer| {
            const unknown: *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(
                @as(*const *const abi.IUnknown_Vtbl, @ptrCast(@alignCast(outer))).*,
            ));
            return unknown.QueryInterface(outer, riid, out);
        }
        @as(*?*anyopaque, @ptrCast(out)).* = null;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }

    fn addRef(self: *anyopaque) callconv(.winapi) u32 {
        const s = selfFrom(self);
        if (s.outer) |outer| {
            const unknown: *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(
                @as(*const *const abi.IUnknown_Vtbl, @ptrCast(@alignCast(outer))).*,
            ));
            return unknown.AddRef(outer);
        }
        s.refcount += 1;
        return s.refcount;
    }

    fn release(self: *anyopaque) callconv(.winapi) u32 {
        const s = selfFrom(self);
        if (s.outer) |outer| {
            const unknown: *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(
                @as(*const *const abi.IUnknown_Vtbl, @ptrCast(@alignCast(outer))).*,
            ));
            return unknown.Release(outer);
        }
        s.refcount -= 1;
        return s.refcount;
    }

    fn getIids(_: *anyopaque, count: ?*u32, iids: [*]?*abi.Guid) callconv(.winapi) abi.HRESULT {
        if (count) |c| c.* = 0;
        _ = iids;
        return abi.hrFromBits(abi.S_OK);
    }
    fn getRuntimeClassName(_: *anyopaque, name: *?abi.HSTRING) callconv(.winapi) abi.HRESULT {
        name.* = null;
        return abi.hrFromBits(abi.S_OK);
    }
    fn getTrustLevel(_: *anyopaque, level: *?w.system.win_rt.TrustLevel) callconv(.winapi) abi.HRESULT {
        level.* = null;
        return abi.hrFromBits(abi.S_OK);
    }

    fn onLaunchedThunk(self: *anyopaque, _: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        const s = selfFromOverrides(self);
        s.on_launched(s.ctx);
        return abi.hrFromBits(abi.S_OK);
    }

    pub fn prepareProvider(s: *Overrides) bool {
        if (s.provider != null) return true;
        const wide: [*:0]const u16 = std.unicode.utf8ToUtf16LeStringLiteral(
            "Microsoft.UI.Xaml.XamlTypeInfo.XamlControlsXamlMetaDataProvider",
        );
        var hs: ?abi.HSTRING = null;
        const str = w.api_ms_win.core_winrt_string;
        if (!succeeded(str.WindowsCreateString(wide, @intCast(std.mem.len(wide)), &hs))) return false;
        defer _ = str.WindowsDeleteString(hs);
        var raw: *w.system.win_rt.IInspectable = undefined;
        if (!succeeded(core.RoActivateInstance(hs, &raw))) return false;
        s.provider = @ptrCast(raw);
        return true;
    }

    fn providerFor(s: *Overrides) ?*anyopaque {
        return s.provider;
    }

    fn delegate(s: *Overrides, comptime method: []const u8, args: anytype) abi.HRESULT {
        log.trace("overrides: delegate {s}\n", .{method});
        const obj = providerFor(s) orelse return abi.hrFromBits(abi.E_FAIL);
        const base: *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(
            @as(*const *const abi.IUnknown_Vtbl, @ptrCast(@alignCast(obj))).*,
        ));
        var p: *anyopaque = undefined;
        if (!succeeded(base.QueryInterface(obj, &IID_IXamlMetadataProvider, &p)))
            return abi.hrFromBits(abi.E_NOINTERFACE);
        const vtbl: *const ProviderVtbl = @ptrCast(@alignCast(
            @as(*const *const ProviderVtbl, @ptrCast(@alignCast(p))).*,
        ));
        return @call(.auto, @field(vtbl, method), .{p} ++ args);
    }

    fn getXamlType(self: *anyopaque, t: ?*anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        return delegate(selfFromMetadata(self), "GetXamlType", .{ t, out });
    }
    fn getXamlType2(self: *anyopaque, n: ?abi.HSTRING, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        return delegate(selfFromMetadata(self), "GetXamlType_2", .{ n, out });
    }
    fn getXmlnsDefinitions(self: *anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        return delegate(selfFromMetadata(self), "GetXmlnsDefinitions", .{out});
    }
};

fn guidEq(a: *const abi.Guid, b: *const abi.Guid) bool {
    return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
}
fn succeeded(hr: abi.HRESULT) bool {
    const b = abi.hrBits(hr);
    return b == abi.S_OK or b == abi.S_FALSE;
}

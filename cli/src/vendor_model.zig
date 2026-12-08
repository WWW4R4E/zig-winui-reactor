const std = @import("std");

const winmd = @import("vendor_winmd.zig");
const Reader = winmd.Reader;

pub const Error = winmd.Error || error{
    TypeNotFound,
    DuplicateType,
    InvalidGuidBlob,
    InvalidSignature,
};

pub const TypeDef = struct {
    rid: u32,
    namespace: []const u8,
    name: []const u8,
    full: []const u8,
    flags: u32,
    extends: u32,
    field_list: u32,
    field_end: u32,
    method_list: u32,
    method_end: u32,
};

pub const Field = struct {
    rid: u32,
    name: []const u8,
    sig: []const u8,
};

pub const Method = struct {
    rid: u32,
    name: []const u8,
    sig: []const u8,
    param_list: u32,
};

pub const Interface = struct {
    rid: u32,
    value: u32,
};

pub const AttrSet = struct {
    activatable: bool = false,
    composable: bool = false,
    static: bool = false,
    exclusive_to: bool = false,
};

pub const Model = struct {
    allocator: std.mem.Allocator,
    reader: *const Reader,
    types: []TypeDef,
    by_name: std.StringHashMapUnmanaged(usize) = .empty,
    iid: std.AutoHashMapUnmanaged(usize, [16]u8) = .empty,
    attrs: std.AutoHashMapUnmanaged(usize, AttrSet) = .empty,
    typeref_names: std.AutoHashMapUnmanaged(u32, []const u8) = .empty,

    pub fn init(allocator: std.mem.Allocator, r: *const Reader) Error!Model {
        var m = Model{
            .allocator = allocator,
            .reader = r,
            .types = &.{},
        };

        const n = r.rows[0x02];
        const types = try allocator.alloc(TypeDef, n);
        for (0..n) |i| {
            const rid: u32 = @intCast(i + 1);
            var c = try r.row(0x02, rid);
            const flags = try c.readU32();
            const name = try c.string();
            const ns = try c.string();
            const extends = try c.coded(.TypeDefOrRef);
            const field_list = try c.tableIndex(4);
            const method_list = try c.tableIndex(6);
            const full = try std.fmt.allocPrint(allocator, "{s}.{s}", .{ ns, name });
            types[i] = .{
                .rid = rid,
                .namespace = ns,
                .name = name,
                .full = full,
                .flags = flags,
                .extends = extends,
                .field_list = field_list,
                .field_end = 0,
                .method_list = method_list,
                .method_end = 0,
            };
        }
        for (0..n) |i| {
            const start = types[i].method_list;
            var end: u32 = r.rows[0x06] + 1;
            for (i + 1..n) |j| {
                if (types[j].method_list > start) {
                    end = types[j].method_list;
                    break;
                }
            }
            types[i].method_end = end;

            const fstart = types[i].field_list;
            var fend: u32 = r.rows[0x04] + 1;
            for (0..n) |j| {
                if (types[j].field_list > fstart) {
                    fend = types[j].field_list;
                    break;
                }
            }
            types[i].field_end = fend;
        }
        m.types = types;
        for (types, 0..) |t, i| try m.by_name.put(allocator, t.full, i);

        try m.collectTypeRefs();
        try m.collectCustomAttributes();
        return m;
    }

    fn collectTypeRefs(self: *Model) Error!void {
        const r = self.reader;
        for (1..r.rows[0x01] + 1) |i| {
            const rid: u32 = @intCast(i);
            var c = try r.row(0x01, rid);
            _ = try c.coded(.ResolutionScope);
            const name = try c.string();
            const ns = try c.string();
            const full = try std.fmt.allocPrint(self.allocator, "{s}.{s}", .{ ns, name });
            try self.typeref_names.put(self.allocator, rid, full);
        }
    }

    pub fn typeRefName(self: *const Model, rid: u32) ?[]const u8 {
        return self.typeref_names.get(rid);
    }

    fn collectCustomAttributes(self: *Model) Error!void {
        const r = self.reader;
        for (1..r.rows[0x0C] + 1) |i| {
            const rid: u32 = @intCast(i);
            var c = try r.row(0x0C, rid);
            const parent = try c.coded(.HasCustomAttribute);
            const ctor = try c.coded(.CustomAttributeType);
            const blob_idx = try c.blobIndex();

            const ctor_decoded = winmd.Reader.decodeTag(.CustomAttributeType, ctor);
            if (ctor_decoded == null or ctor_decoded.?.table != 0x0A) continue;
            var cr = try r.row(0x0A, ctor_decoded.?.rid);
            const parent_tag = try cr.coded(.MemberRefParent);
            const ctor_name = try cr.string();
            if (!std.mem.eql(u8, ctor_name, ".ctor")) continue;

            const parent_decoded = winmd.Reader.decodeTag(.MemberRefParent, parent_tag);
            var type_name: ?[]const u8 = null;
            if (parent_decoded) |pd| {
                switch (pd.table) {
                    0x01 => {
                        type_name = self.typeref_names.get(pd.rid);
                    },
                    0x02 => {
                        if (pd.rid >= 1 and pd.rid <= self.types.len)
                            type_name = self.types[pd.rid - 1].full;
                    },
                    else => {},
                }
            }

            const target = winmd.Reader.decodeTag(.HasCustomAttribute, parent);
            if (target == null or target.?.table != 0x02) continue;
            const t_rid = target.?.rid;
            if (t_rid == 0 or t_rid > self.types.len) continue;
            const ti = t_rid - 1;

            const blob = r.blobAt(blob_idx) catch continue;

            if (type_name) |tn| {
                if (std.mem.eql(u8, tn, "Windows.Foundation.Metadata.GuidAttribute")) {
                    if (blob.len < 18) continue;
                    var g: [16]u8 = undefined;
                    @memcpy(&g, blob[2..18]);
                    try self.iid.put(self.allocator, ti, g);
                    continue;
                }
                var set = self.attrs.get(ti) orelse AttrSet{};
                if (std.mem.eql(u8, tn, "Windows.Foundation.Metadata.ActivatableAttribute")) {
                    set.activatable = true;
                } else if (std.mem.eql(u8, tn, "Windows.Foundation.Metadata.ComposableAttribute")) {
                    set.composable = true;
                } else if (std.mem.eql(u8, tn, "Windows.Foundation.Metadata.StaticAttribute")) {
                    set.static = true;
                } else if (std.mem.eql(u8, tn, "Windows.Foundation.Metadata.ExclusiveToAttribute")) {
                    set.exclusive_to = true;
                }
                try self.attrs.put(self.allocator, ti, set);
            }
        }
    }

    pub fn find(self: *const Model, full_name: []const u8) ?usize {
        return self.by_name.get(full_name);
    }

    pub fn methods(self: *const Model, ti: usize) Error![]Method {
        const t = self.types[ti];
        const count = t.method_end - t.method_list;
        const out = try self.allocator.alloc(Method, count);
        for (0..count) |k| {
            const rid = t.method_list + @as(u32, @intCast(k));
            var c = try self.reader.row(0x06, rid);
            _ = try c.readU32();
            _ = try c.readU16();
            _ = try c.readU16();
            const name = try c.string();
            const sig_idx = try c.blobIndex();
            const param_list = try c.tableIndex(8);
            const sig = self.reader.blobAt(sig_idx) catch &.{};
            out[k] = .{ .rid = rid, .name = name, .sig = sig, .param_list = param_list };
        }
        return out;
    }

    pub fn fields(self: *const Model, ti: usize) Error![]Field {
        const t = self.types[ti];
        const count = t.field_end - t.field_list;
        const out = try self.allocator.alloc(Field, count);
        for (0..count) |k| {
            const rid = t.field_list + @as(u32, @intCast(k));
            var c = try self.reader.row(0x04, rid);
            _ = try c.readU16();
            const name = try c.string();
            const bidx = try c.blobIndex();
            out[k] = .{
                .rid = rid,
                .name = name,
                .sig = try self.reader.blobAt(bidx),
            };
        }
        return out;
    }

    pub fn interfaces(self: *const Model, ti: usize) Error![]Interface {
        const r = self.reader;
        var list: std.ArrayListUnmanaged(Interface) = .empty;
        const wanted = self.types[ti].rid;
        for (1..r.rows[0x09] + 1) |i| {
            const rid: u32 = @intCast(i);
            var c = try r.row(0x09, rid);
            const class_idx = try c.tableIndex(2);
            const iface = try c.coded(.TypeDefOrRef);
            if (class_idx == wanted)
                try list.append(self.allocator, .{ .rid = rid, .value = iface });
        }
        return list.toOwnedSlice(self.allocator);
    }

    pub fn resolveTypeName(self: *const Model, value: u32) ?[]const u8 {
        const d = winmd.Reader.decodeTag(.TypeDefOrRef, value) orelse return null;
        if (d.rid == 0) return null;
        return switch (d.table) {
            0x02 => if (d.rid <= self.types.len) self.types[d.rid - 1].full else null,
            0x01 => self.typeref_names.get(d.rid),
            else => null,
        };
    }

    pub const EnumValue = struct { name: []const u8, value: i32 };

    pub fn enumValues(self: *const Model, allocator: std.mem.Allocator, ti: usize) Error![]EnumValue {
        const r = self.reader;
        const t = self.types[ti];
        var out: std.ArrayListUnmanaged(EnumValue) = .empty;

        var field_end: u32 = r.rows[0x04] + 1;
        for (ti + 1..self.types.len) |j| {
            if (self.types[j].field_list > t.field_list) {
                field_end = self.types[j].field_list;
                break;
            }
        }
        for (1..r.rows[0x0B] + 1) |i| {
            const rid: u32 = @intCast(i);
            var c = try r.row(0x0B, rid);
            _ = try c.readU16();
            const parent = try c.coded(.HasConstant);
            const blob_idx = try c.blobIndex();
            const decoded = winmd.Reader.decodeTag(.HasConstant, parent) orelse continue;
            if (decoded.table != 0x04) continue;
            const f_rid = decoded.rid;
            if (f_rid < t.field_list or f_rid >= field_end) continue;
            var f = try r.row(0x04, f_rid);
            _ = try f.readU16();
            const name = try f.string();
            if (std.mem.eql(u8, name, "value__")) continue;
            const blob = r.blobAt(blob_idx) catch continue;
            if (blob.len != 4) continue;
            try out.append(allocator, .{
                .name = name,
                .value = std.mem.readInt(i32, blob[0..4], .little),
            });
        }
        return out.toOwnedSlice(allocator);
    }

    pub fn formatIid(g: [16]u8, buf: []u8) []const u8 {
        const a = std.mem.readInt(u32, g[0..4], .little);
        const b = std.mem.readInt(u16, g[4..6], .little);
        const c = std.mem.readInt(u16, g[6..8], .little);
        return std.fmt.bufPrint(buf, "{x:0>8}-{x:0>4}-{x:0>4}-{x:0>2}{x:0>2}-{x:0>2}{x:0>2}{x:0>2}{x:0>2}{x:0>2}{x:0>2}", .{
            a,     b,     c,
            g[8],  g[9],  g[10],
            g[11], g[12], g[13],
            g[14], g[15],
        }) catch unreachable;
    }
};

test "formatIid matches windows-rs IButton IID" {
    const g = [16]u8{
        0x3d, 0x18, 0x6c, 0x21, 0x7a, 0xd0, 0xa5, 0x5a,
        0xb8, 0xa4, 0x03, 0x00, 0xa2, 0x68, 0x3e, 0x87,
    };
    var buf: [64]u8 = undefined;
    const s = Model.formatIid(g, &buf);
    try std.testing.expectEqualStrings("216c183d-d07a-5aa5-b8a4-0300a2683e87", s);
}

test "formatIid matches windows-rs IBorder IID" {
    const g = [16]u8{
        0x47, 0x3b, 0xa1, 0x1c, 0x5c, 0xff, 0xbc, 0x5a,
        0xa4, 0x11, 0xa1, 0x77, 0xdf, 0x94, 0x82, 0xa9,
    };
    var buf: [64]u8 = undefined;
    try std.testing.expectEqualStrings(
        "1ca13b47-ff5c-5abc-a411-a177df9482a9",
        Model.formatIid(g, &buf),
    );
}

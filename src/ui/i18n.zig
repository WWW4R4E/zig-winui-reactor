const std = @import("std");
const g_alloc = std.heap.page_allocator;
const testing = std.testing;

const generated_catalog = @import("generated_catalog");
pub const Key = generated_catalog.Key;

const i18n_app_lang = @import("i18n_app_lang.zig");
const i18n_mrt = @import("i18n_mrt.zig");

pub const Entry = struct {
    k: []const u8,
    v: []const u8,
};

pub const Bundle = struct {
    lang: []const u8,
    entries: []const Entry,
};

pub const Catalog = struct {
    bundles: []const Bundle,
    default_locale: []const u8 = "en-US",
};

pub const Intl = struct {
    locale: []const u8,
    version: u64,
    allocator: ?std.mem.Allocator = null,

    sanitize: bool = false,

    use_mrt: bool = true,

    pub fn withAllocator(self: Intl, alloc: std.mem.Allocator) Intl {
        var copy = self;
        copy.allocator = alloc;
        return copy;
    }

    pub fn withSanitize(self: Intl) Intl {
        var copy = self;
        copy.sanitize = true;
        return copy;
    }

    pub fn t(self: Intl, key: []const u8) []const u8 {
        const v = lookup(self.locale, key) orelse mrtLookup(self, key) orelse missing(key, self.allocator);
        return if (self.sanitize) sanitizeInto(self.allocator, v) else v;
    }

    pub fn tKey(self: Intl, index: usize, name: []const u8) []const u8 {
        const v = lookupByIndex(self.locale, index, name) orelse mrtLookup(self, name) orelse missing(name, self.allocator);
        return if (self.sanitize) sanitizeInto(self.allocator, v) else v;
    }

    pub fn tFmt(self: Intl, alloc: std.mem.Allocator, key: []const u8, args: anytype) []const u8 {
        const pattern = self.t(key);
        const out = formatMessage(alloc, self.locale, pattern, args);
        return if (self.sanitize) sanitizeInto(alloc, out) else out;
    }

    pub fn tFmtKey(self: Intl, alloc: std.mem.Allocator, index: usize, name: []const u8, args: anytype) []const u8 {
        const pattern = self.tKey(index, name);
        const out = formatMessage(alloc, self.locale, pattern, args);
        return if (self.sanitize) sanitizeInto(alloc, out) else out;
    }

    pub fn tFmtPluralKey(self: Intl, alloc: std.mem.Allocator, index: usize, name: []const u8, count: anytype, args: anytype) []const u8 {
        const pattern = self.tKey(index, name);
        const out = formatMessageCount(alloc, self.locale, pattern, args, numValue(count));
        return if (self.sanitize) sanitizeInto(alloc, out) else out;
    }

    pub fn number(self: Intl, alloc: std.mem.Allocator, value: anytype, option: []const u8) []const u8 {
        const out = formatNumberAlloc(alloc, self.locale, floatValue(value) orelse 0, option, false, "");
        return if (self.sanitize) sanitizeInto(alloc, out) else out;
    }

    pub fn currency(self: Intl, alloc: std.mem.Allocator, value: anytype, code: []const u8) []const u8 {
        const out = formatNumberAlloc(alloc, self.locale, floatValue(value) orelse 0, "", true, code);
        return if (self.sanitize) sanitizeInto(alloc, out) else out;
    }

    pub fn date(self: Intl, alloc: std.mem.Allocator, value: anytype, style: []const u8) []const u8 {
        const out = formatDateAlloc(alloc, self.locale, value, style);
        return if (self.sanitize) sanitizeInto(alloc, out) else out;
    }

    pub fn list(self: Intl, alloc: std.mem.Allocator, items: []const []const u8, conj: []const u8) []const u8 {
        const out = formatListAlloc(alloc, self.locale, items, conj);
        return if (self.sanitize) sanitizeInto(alloc, out) else out;
    }

    pub fn isRtl(self: Intl) bool {
        return isRtlLocale(self.locale);
    }
};

var g_catalog: ?*const Catalog = null;
var g_locale_storage: [512]u8 = undefined;
var g_locale_used: usize = 0;
var g_locale: []const u8 = "en-US";
var g_version: u64 = 0;

var g_subscribers: std.array_list.Managed(Subscriber) = std.array_list.Managed(Subscriber).init(g_alloc);

pub const Subscriber = struct {
    ctx: *anyopaque,
    notify: *const fn (ctx: *anyopaque) void,
};

fn storeLocale(lang: []const u8) void {
    var tmp: [64]u8 = undefined;
    const n = @min(lang.len, tmp.len);
    std.debug.assert(lang.len <= tmp.len);
    if (g_locale_used + n > g_locale_storage.len) g_locale_used = 0;
    const dst = g_locale_storage[g_locale_used .. g_locale_used + n];
    @memcpy(tmp[0..n], lang[0..n]);
    @memcpy(dst, tmp[0..n]);
    g_locale_used += n;
    g_locale = dst;
}

fn notifyAll() void {
    var batch = std.array_list.Managed(Subscriber).init(g_alloc);
    defer batch.deinit();
    batch.appendSlice(g_subscribers.items) catch |err| {
        std.debug.print("i18n: notify snapshot failed: {s}\n", .{@errorName(err)});
        return;
    };
    for (batch.items) |s| s.notify(s.ctx);
}

pub fn install(catalog: *const Catalog, locale: []const u8) void {
    g_catalog = catalog;
    storeLocale(locale);
    i18n_mrt.setLanguage(locale);
    i18n_app_lang.setLanguage(locale);
    g_version += 1;
    notifyAll();
}

pub fn setLocale(lang: []const u8) void {
    if (std.mem.eql(u8, g_locale, lang)) return;
    storeLocale(lang);
    i18n_mrt.setLanguage(lang);
    i18n_app_lang.setLanguage(lang);
    g_version += 1;
    notifyAll();
}

pub fn current() Intl {
    return .{ .locale = g_locale, .version = g_version };
}

pub fn forLocale(lang: []const u8) Intl {
    return .{ .locale = lang, .version = g_version, .use_mrt = false };
}

pub fn subscribe(sub: Subscriber) void {
    for (g_subscribers.items) |s| {
        if (s.ctx == sub.ctx) return;
    }
    g_subscribers.append(sub) catch |err| {
        std.debug.print("i18n: subscribe failed: {s}\n", .{@errorName(err)});
        std.debug.assert(false);
    };
}

pub fn unsubscribe(ctx: *anyopaque) void {
    for (g_subscribers.items, 0..) |s, i| {
        if (s.ctx == ctx) {
            _ = g_subscribers.orderedRemove(i);
            return;
        }
    }
}

pub fn resetForTests() void {
    g_catalog = null;
    g_locale = "en-US";
    g_locale_used = 0;
    g_version = 0;
    g_subscribers.deinit();
    g_subscribers = std.array_list.Managed(Subscriber).init(g_alloc);
    i18n_mrt.resetForTests();
    i18n_app_lang.resetForTests();
}

fn mrtLookup(self: Intl, key: []const u8) ?[]const u8 {
    if (!self.use_mrt) return null;
    return i18n_mrt.get(self.allocator, key);
}

const missing_ring_size = 16;
var g_missing_buf: [missing_ring_size][128]u8 = undefined;
var g_missing_next: usize = 0;

fn missing(key: []const u8, alloc: ?std.mem.Allocator) []const u8 {
    if (alloc) |a| {
        return std.fmt.allocPrint(a, "[?? {s} ??]", .{key}) catch "[?? ??]";
    }
    const slot = g_missing_next;
    g_missing_next = (g_missing_next + 1) % missing_ring_size;
    return std.fmt.bufPrint(&g_missing_buf[slot], "[?? {s} ??]", .{key}) catch "[?? ??]";
}

fn findIn(bundle_lang: []const u8, key: []const u8) ?[]const u8 {
    const catalog = g_catalog orelse return null;
    for (catalog.bundles) |b| {
        if (!std.mem.eql(u8, b.lang, bundle_lang)) continue;
        for (b.entries) |e| {
            if (std.mem.eql(u8, e.k, key)) return e.v;
        }
    }
    return null;
}

fn lookup(locale: []const u8, key: []const u8) ?[]const u8 {
    if (findIn(locale, key)) |v| return v;

    if (std.mem.indexOfScalar(u8, locale, '-')) |dash| {
        const base = locale[0..dash];
        if (findIn(base, key)) |v| return v;
    }

    const catalog = g_catalog orelse return null;
    if (!std.mem.eql(u8, catalog.default_locale, locale)) {
        if (findIn(catalog.default_locale, key)) |v| return v;
    }
    return null;
}

fn findInByIndex(bundle_lang: []const u8, index: usize, name: []const u8) ?[]const u8 {
    const catalog = g_catalog orelse return null;
    for (catalog.bundles) |b| {
        if (!std.mem.eql(u8, b.lang, bundle_lang)) continue;
        if (index < b.entries.len and std.mem.eql(u8, b.entries[index].k, name)) {
            return b.entries[index].v;
        }
        for (b.entries) |e| {
            if (std.mem.eql(u8, e.k, name)) return e.v;
        }
        return null;
    }
    return null;
}

fn lookupByIndex(locale: []const u8, index: usize, name: []const u8) ?[]const u8 {
    if (findInByIndex(locale, index, name)) |v| return v;

    if (std.mem.indexOfScalar(u8, locale, '-')) |dash| {
        if (findInByIndex(locale[0..dash], index, name)) |v| return v;
    }

    const catalog = g_catalog orelse return null;
    if (!std.mem.eql(u8, catalog.default_locale, locale)) {
        if (findInByIndex(catalog.default_locale, index, name)) |v| return v;
    }
    return null;
}

const Selector = struct {
    value: i128 = 0,
    text: []const u8 = "0",
};

const FmtCtx = struct {
    locale: []const u8,
    out: *std.array_list.Managed(u8),
    num_slots: [32][64]u8 = undefined,
    slot_next: usize = 0,
    override_used: bool = false,

    fn selector(self: *FmtCtx, v: i128) Selector {
        return .{ .value = v, .text = self.writeNum(v, "") };
    }

    fn exactCategory(self: *FmtCtx, v: i128) []const u8 {
        return self.writeNum(v, "=");
    }

    fn writeNum(self: *FmtCtx, v: i128, prefix: []const u8) []const u8 {
        const slot = self.slot_next % self.num_slots.len;
        self.slot_next += 1;
        const buf = &self.num_slots[slot];
        return std.fmt.bufPrint(buf, "{s}{d}", .{ prefix, v }) catch "";
    }
};

pub fn pluralCategory(locale: []const u8, count: i128) []const u8 {
    const base = if (std.mem.indexOfScalar(u8, locale, '-')) |dash|
        locale[0..dash]
    else
        locale;
    if (std.mem.eql(u8, base, "en")) return if (count == 1) "one" else "other";
    return "other";
}

fn isWsp(c: u8) bool {
    return c == ' ' or c == '\t' or c == '\r' or c == '\n';
}

fn trimmed(s: []const u8) []const u8 {
    return std.mem.trim(u8, s, " \t\r\n");
}

fn findClose(s: []const u8, open: usize) ?usize {
    var depth: usize = 0;
    var i = open;
    while (i < s.len) : (i += 1) {
        const c = s[i];
        if (c == '{') {
            depth += 1;
        } else if (c == '}') {
            if (depth == 0) return null;
            depth -= 1;
            if (depth == 0) return i;
        }
    }
    return null;
}

fn topLevelComma(s: []const u8) ?usize {
    var depth: usize = 0;
    var i: usize = 0;
    while (i < s.len) : (i += 1) {
        const c = s[i];
        if (c == '{') {
            depth += 1;
        } else if (c == '}') {
            if (depth > 0) depth -= 1;
        } else if (c == ',' and depth == 0) {
            return i;
        }
    }
    return null;
}

fn formatInto(ctx: *FmtCtx, pattern: []const u8, args: anytype, hash: ?Selector, override: ?i128) void {
    var i: usize = 0;
    while (i < pattern.len) {
        const c = pattern[i];
        if (c == '{') {
            if (i + 1 < pattern.len and pattern[i + 1] == '{') {
                ctx.out.append('{') catch {};
                i += 2;
                continue;
            }
            const close = findClose(pattern, i) orelse {
                ctx.out.appendSlice(pattern[i..]) catch {};
                break;
            };
            formatExpr(ctx, pattern[i + 1 .. close], args, override);
            i = close + 1;
        } else if (c == '}') {
            if (i + 1 < pattern.len and pattern[i + 1] == '}') {
                ctx.out.append('}') catch {};
                i += 2;
            } else {
                ctx.out.append('}') catch {};
                i += 1;
            }
        } else if (c == '#' and hash != null) {
            ctx.out.appendSlice(hash.?.text) catch {};
            i += 1;
        } else {
            ctx.out.append(c) catch {};
            i += 1;
        }
    }
}

fn floatValue(v: anytype) ?f64 {
    const VT = @TypeOf(v);
    switch (@typeInfo(VT)) {
        .int, .comptime_int => return @floatFromInt(v),
        .float, .comptime_float => return @floatCast(v),
        .optional => {
            if (v) |inner| return floatValue(inner);
            return null;
        },
        else => return null,
    }
}

const LocaleFmt = struct {
    group: u8 = ',',
    decimal: u8 = '.',
    zh: bool = false,
};

fn localeFmt(locale: []const u8) LocaleFmt {
    const base = if (std.mem.indexOfScalar(u8, locale, '-')) |dash| locale[0..dash] else locale;
    const comma_decimal = [_][]const u8{ "de", "fr", "es", "it", "nl", "pt", "ru", "tr", "pl", "sv", "da", "no", "fi", "cs", "hu", "ro", "bg", "uk" };
    for (comma_decimal) |b| {
        if (std.mem.eql(u8, base, b)) return .{ .group = '.', .decimal = ',' };
    }
    return .{ .zh = std.mem.eql(u8, base, "zh") };
}

fn writeGroupedInt(out: *std.array_list.Managed(u8), value: i128, group: u8) void {
    var buf: [48]u8 = undefined;
    const s = std.fmt.bufPrint(&buf, "{d}", .{value}) catch return;
    var start: usize = 0;
    if (s.len != 0 and s[0] == '-') {
        out.append('-') catch {};
        start = 1;
    }
    const digits = s[start..];
    const first = digits.len % 3;
    var i: usize = 0;
    if (first != 0) {
        out.appendSlice(digits[0..first]) catch {};
        i = first;
    }
    while (i < digits.len) : (i += 3) {
        if (i != 0 or first == 0) out.append(group) catch {};
        out.appendSlice(digits[i .. i + 3]) catch {};
    }
}

fn writeFixed(out: *std.array_list.Managed(u8), value: f64, decimals: usize, f: LocaleFmt) void {
    const neg = value < 0;
    const av = @abs(value);
    var pow: i128 = 1;
    for (0..@min(decimals, 18)) |_| pow *= 10;
    const scale: f64 = @floatFromInt(pow);
    const scaled: i128 = @intFromFloat(@round(av * scale));
    if (neg) out.append('-') catch {};
    writeGroupedInt(out, @divTrunc(scaled, pow), f.group);
    if (decimals != 0) {
        out.append(f.decimal) catch {};
        var buf: [48]u8 = undefined;
        const frac = @mod(scaled, pow);
        const fs = std.fmt.bufPrint(&buf, "{d}", .{frac}) catch "";
        var pad = if (fs.len < decimals) decimals - fs.len else 0;
        while (pad > 0) : (pad -= 1) out.append('0') catch {};
        out.appendSlice(fs) catch {};
    }
}

fn currencySymbol(locale: []const u8, code: []const u8) []const u8 {
    const base = if (std.mem.indexOfScalar(u8, locale, '-')) |dash| locale[0..dash] else locale;
    if (std.mem.eql(u8, code, "USD")) return if (std.mem.eql(u8, base, "zh")) "US$" else "$";
    if (std.mem.eql(u8, code, "CNY")) return if (std.mem.eql(u8, base, "zh")) "¥" else "CN¥";
    if (std.mem.eql(u8, code, "EUR")) return "€";
    if (std.mem.eql(u8, code, "GBP")) return "£";
    if (std.mem.eql(u8, code, "JPY")) return "¥";
    return code;
}

fn formatNumberAlloc(alloc: std.mem.Allocator, locale: []const u8, value: f64, option: []const u8, is_currency: bool, code: []const u8) []const u8 {
    const f = localeFmt(locale);
    var out = std.array_list.Managed(u8).init(alloc);
    defer out.deinit();
    const opt = trimmed(option);
    var v = value;
    var decimals: usize = 0;
    var auto = false;
    var percent = false;

    if (std.mem.eql(u8, opt, "percent") or std.mem.startsWith(u8, opt, "::percent")) {
        percent = true;
        v *= 100;
    }
    var curr_code = std.mem.trim(u8, code, " \t");
    if (std.mem.startsWith(u8, opt, "::currency/")) curr_code = opt["::currency/".len..];
    const known_code = std.mem.eql(u8, curr_code, "EUR") or std.mem.eql(u8, curr_code, "USD") or
        std.mem.eql(u8, curr_code, "CNY") or std.mem.eql(u8, curr_code, "GBP") or
        std.mem.eql(u8, curr_code, "JPY");
    const is_curr = is_currency or known_code;

    if (is_curr) {
        decimals = 2;
    } else if (std.mem.eql(u8, opt, "integer") or std.mem.indexOf(u8, opt, "precision-integer") != null) {
        decimals = 0;
    } else if (std.mem.startsWith(u8, opt, "::.")) {
        var d: usize = 0;
        for (opt[3..]) |c| {
            if (c == '0') d += 1 else break;
        }
        decimals = @min(d, 18);
    } else {
        auto = true;
    }
    if (auto) {
        var buf: [128]u8 = undefined;
        const s = std.fmt.bufPrint(&buf, "{d}", .{v}) catch "0";
        decimals = if (std.mem.indexOfScalar(u8, s, '.')) |dot| s.len - dot - 1 else 0;
    }

    if (is_curr) {
        if (known_code) {
            out.appendSlice(currencySymbol(locale, curr_code)) catch {};
        } else {
            out.appendSlice(curr_code) catch {};
            out.append(' ') catch {};
        }
    }
    writeFixed(&out, v, decimals, f);
    if (percent) out.append('%') catch {};
    return out.toOwnedSlice() catch "";
}

fn floatArg(args: anytype, name: []const u8) ?f64 {
    const T = @TypeOf(args);
    inline for (comptime @typeInfo(T).@"struct".field_names) |fname| {
        if (std.mem.eql(u8, fname, name)) return floatValue(@field(args, fname));
    }
    return null;
}

fn stringListArg(args: anytype, name: []const u8) ?[]const []const u8 {
    const T = @TypeOf(args);
    inline for (comptime @typeInfo(T).@"struct".field_names) |fname| {
        if (std.mem.eql(u8, fname, name)) {
            const V = @field(args, fname);
            const ti = @typeInfo(@TypeOf(V));
            if (ti == .pointer) {
                if (ti.pointer.size == .slice and ti.pointer.child == []const u8) return V;
                if (ti.pointer.size == .one) {
                    const child = @typeInfo(ti.pointer.child);
                    if (child == .array and child.array.child == []const u8)
                        return @as([*]const []const u8, @ptrCast(V))[0..child.array.len];
                }
            }
            return null;
        }
    }
    return null;
}

const DateParts = struct { y: i64, m: u8, d: u8, wd: u8 };
fn civilFromDays(days: i64) DateParts {
    const z = days + 719468;
    const era = @divFloor(z, 146097);
    const doe = z - era * 146097;
    const yoe = @divFloor(doe - @divTrunc(doe, 1460) + @divTrunc(doe, 36524) - @divTrunc(doe, 146096), 365);
    var y = yoe + era * 400;
    const doy = doe - (365 * yoe + @divTrunc(yoe, 4) - @divTrunc(yoe, 100));
    const mp = @divTrunc(5 * doy + 2, 153);
    const d = doy - @divTrunc(153 * mp + 2, 5) + 1;
    const m = mp + (if (mp < 10) @as(i64, 3) else -9);
    y += if (m <= 2) @as(i64, 1) else 0;
    return .{ .y = y, .m = @intCast(m), .d = @intCast(d), .wd = @intCast(@mod(days + 4, 7)) };
}

fn daysFromCivil(y0: i64, m: u8, d: u8) i64 {
    var y = y0;
    const mm: i64 = m;
    if (mm <= 2) y -= 1;
    const era = @divFloor(y, 400);
    const yoe = y - era * 400;
    const mp = if (mm > 2) mm - 3 else mm + 9;
    const doy = @divTrunc(153 * mp + 2, 5) + @as(i64, d) - 1;
    const doe = yoe * 365 + @divTrunc(yoe, 4) - @divTrunc(yoe, 100) + doy;
    return era * 146097 + doe - 719468;
}

fn dateParts(value: anytype) ?DateParts {
    const VT = @TypeOf(value);
    switch (@typeInfo(VT)) {
        .int, .comptime_int, .float, .comptime_float => {
            var sec = floatValue(value) orelse return null;
            if (@abs(sec) > 1e11) sec /= 1000;
            const days: i64 = @intFromFloat(@floor(sec / 86400.0));
            return civilFromDays(days);
        },
        .pointer => {
            const s = stringValue(value) orelse return null;
            if (s.len < 10 or s[4] != '-' or s[7] != '-') return null;
            const y = std.fmt.parseInt(i64, s[0..4], 10) catch return null;
            const m = std.fmt.parseInt(u8, s[5..7], 10) catch return null;
            const d = std.fmt.parseInt(u8, s[8..10], 10) catch return null;
            const days = daysFromCivil(y, m, d);
            return .{ .y = y, .m = m, .d = d, .wd = @intCast(@mod(days + 4, 7)) };
        },
        .optional => {
            if (value) |inner| return dateParts(inner);
            return null;
        },
        else => return null,
    }
}

const en_months = [_][]const u8{ "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" };
const en_months_short = [_][]const u8{ "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" };
const en_weekdays = [_][]const u8{ "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday" };
const zh_weekdays = [_][]const u8{ "日", "一", "二", "三", "四", "五", "六" };

fn writePadded(out: *std.array_list.Managed(u8), value: anytype, width: usize) void {
    var buf: [32]u8 = undefined;
    const s = std.fmt.bufPrint(&buf, "{d}", .{value}) catch return;
    var pad = if (s.len < width) width - s.len else 0;
    while (pad > 0) : (pad -= 1) out.append('0') catch {};
    out.appendSlice(s) catch {};
}

fn writeSkeleton(out: *std.array_list.Managed(u8), p: DateParts, sk: []const u8) void {
    var i: usize = 0;
    while (i < sk.len) {
        const c = sk[i];
        if (c == 'y' or c == 'M' or c == 'd') {
            var j = i;
            while (j < sk.len and sk[j] == c) j += 1;
            const n = j - i;
            switch (c) {
                'y' => writePadded(out, p.y, if (n >= 4) 4 else n),
                'M' => writePadded(out, p.m, if (n >= 2) 2 else n),
                'd' => writePadded(out, p.d, if (n >= 2) 2 else n),
                else => {},
            }
            i = j;
        } else {
            out.append(c) catch {};
            i += 1;
        }
    }
}

fn formatDateAlloc(alloc: std.mem.Allocator, locale: []const u8, value: anytype, style: []const u8) []const u8 {
    const p = dateParts(value) orelse return "";
    return formatDatePartsAlloc(alloc, locale, p, style);
}

fn dateArg(args: anytype, name: []const u8) ?DateParts {
    const T = @TypeOf(args);
    inline for (comptime @typeInfo(T).@"struct".field_names) |fname| {
        if (std.mem.eql(u8, fname, name)) return dateParts(@field(args, fname));
    }
    return null;
}

fn formatDatePartsAlloc(alloc: std.mem.Allocator, locale: []const u8, p: DateParts, style: []const u8) []const u8 {
    var out = std.array_list.Managed(u8).init(alloc);
    defer out.deinit();
    const st = trimmed(style);
    const zh = localeFmt(locale).zh;
    const mi: usize = @intCast(p.m - 1);

    if (st.len >= 2 and st[0] == ':' and st[1] == ':') {
        writeSkeleton(&out, p, st[2..]);
    } else if (std.mem.eql(u8, st, "short")) {
        if (zh) {
            writePadded(&out, p.y, 1);
            out.append('/') catch {};
            writePadded(&out, p.m, 1);
            out.append('/') catch {};
            writePadded(&out, p.d, 1);
        } else {
            writePadded(&out, p.m, 1);
            out.append('/') catch {};
            writePadded(&out, p.d, 1);
            out.append('/') catch {};
            writePadded(&out, p.y, 1);
        }
    } else {
        if (zh) {
            writePadded(&out, p.y, 1);
            out.appendSlice("年") catch {};
            writePadded(&out, p.m, 1);
            out.appendSlice("月") catch {};
            writePadded(&out, p.d, 1);
            out.appendSlice("日") catch {};
            if (std.mem.eql(u8, st, "full")) {
                out.appendSlice("星期") catch {};
                out.appendSlice(zh_weekdays[p.wd]) catch {};
            }
        } else {
            if (std.mem.eql(u8, st, "full")) {
                out.appendSlice(en_weekdays[p.wd]) catch {};
                out.appendSlice(", ") catch {};
            }
            if (std.mem.eql(u8, st, "medium")) {
                out.appendSlice(en_months_short[mi]) catch {};
            } else {
                out.appendSlice(en_months[mi]) catch {};
            }
            out.append(' ') catch {};
            writePadded(&out, p.d, 1);
            out.appendSlice(", ") catch {};
            writePadded(&out, p.y, 1);
        }
    }
    return out.toOwnedSlice() catch "";
}

fn formatListAlloc(alloc: std.mem.Allocator, locale: []const u8, items: []const []const u8, conj: []const u8) []const u8 {
    var out = std.array_list.Managed(u8).init(alloc);
    defer out.deinit();
    if (items.len == 0) return "";
    const zh = localeFmt(locale).zh;
    const is_or = std.mem.eql(u8, trimmed(conj), "or");
    const word = if (is_or) (if (zh) "或" else "or") else (if (zh) "和" else "and");
    for (items, 0..) |it, i| {
        if (i != 0) {
            if (i == items.len - 1) {
                if (!zh and items.len > 2) out.appendSlice(", ") catch {};
                if (!zh and items.len == 2) out.append(' ') catch {};
                out.appendSlice(word) catch {};
                if (!zh) out.append(' ') catch {};
            } else {
                out.appendSlice(if (zh) "、" else ", ") catch {};
            }
        }
        out.appendSlice(it) catch {};
    }
    return out.toOwnedSlice() catch "";
}

fn formatExpr(ctx: *FmtCtx, expr_raw: []const u8, args: anytype, override: ?i128) void {
    const expr = trimmed(expr_raw);
    const comma = topLevelComma(expr);
    if (comma == null) {
        if (!writeArg(ctx.out, expr, args)) {
            ctx.out.append('{') catch {};
            ctx.out.appendSlice(expr) catch {};
            ctx.out.append('}') catch {};
        }
        return;
    }
    const name = trimmed(expr[0..comma.?]);
    const rest = expr[comma.? + 1 ..];
    const comma2 = topLevelComma(rest);
    const kind = trimmed(if (comma2) |c2| rest[0..c2] else rest);
    const body = if (comma2) |c2| rest[c2 + 1 ..] else "";

    if (std.mem.eql(u8, kind, "plural")) {
        const bound: ?i128 = if (ctx.override_used) null else override;
        if (bound != null) ctx.override_used = true;
        const count = bound orelse intArg(args, name) orelse 0;
        const sel = ctx.selector(count);
        renderBranch(ctx, body, args, pluralCategory(ctx.locale, count), ctx.exactCategory(count), sel);
    } else if (std.mem.eql(u8, kind, "select")) {
        const key = stringArg(args, name) orelse "other";
        renderBranch(ctx, body, args, key, "", null);
    } else if (std.mem.eql(u8, kind, "number")) {
        const n = floatArg(args, name) orelse 0;
        ctx.out.appendSlice(formatNumberAlloc(ctx.out.allocator, ctx.locale, n, body, false, "")) catch {};
    } else if (std.mem.eql(u8, kind, "currency")) {
        const n = floatArg(args, name) orelse 0;
        ctx.out.appendSlice(formatNumberAlloc(ctx.out.allocator, ctx.locale, n, "", true, body)) catch {};
    } else if (std.mem.eql(u8, kind, "date")) {
        if (dateArg(args, name)) |p| {
            ctx.out.appendSlice(formatDatePartsAlloc(ctx.out.allocator, ctx.locale, p, body)) catch {};
        } else {
            ctx.out.append('{') catch {};
            ctx.out.appendSlice(expr) catch {};
            ctx.out.append('}') catch {};
        }
    } else if (std.mem.eql(u8, kind, "list")) {
        if (stringListArg(args, name)) |xs| {
            ctx.out.appendSlice(formatListAlloc(ctx.out.allocator, ctx.locale, xs, body)) catch {};
        } else {
            ctx.out.append('{') catch {};
            ctx.out.appendSlice(expr) catch {};
            ctx.out.append('}') catch {};
        }
    } else {
        ctx.out.append('{') catch {};
        ctx.out.appendSlice(expr) catch {};
        ctx.out.append('}') catch {};
    }
}

fn renderBranch(ctx: *FmtCtx, src: []const u8, args: anytype, cat: []const u8, exact: []const u8, hash: ?Selector) void {
    var first: ?[]const u8 = null;
    var cat_body: ?[]const u8 = null;
    var exact_body: ?[]const u8 = null;
    var other_body: ?[]const u8 = null;
    var i: usize = 0;
    while (i < src.len) {
        while (i < src.len and isWsp(src[i])) i += 1;
        if (i >= src.len) break;
        const kw_start = i;
        while (i < src.len and src[i] != '{' and !isWsp(src[i])) i += 1;
        const kw = src[kw_start..i];
        while (i < src.len and isWsp(src[i])) i += 1;
        if (i >= src.len or src[i] != '{') break;
        const close = findClose(src, i) orelse break;
        const body = src[i + 1 .. close];
        if (first == null) first = body;
        if (exact.len != 0 and std.mem.eql(u8, kw, exact)) exact_body = body;
        if (std.mem.eql(u8, kw, cat)) cat_body = body;
        if (std.mem.eql(u8, kw, "other")) other_body = body;
        i = close + 1;
    }
    const chosen = exact_body orelse cat_body orelse other_body orelse first;
    if (chosen) |b| formatInto(ctx, b, args, hash, null);
}

fn numValue(v: anytype) ?i128 {
    const VT = @TypeOf(v);
    switch (@typeInfo(VT)) {
        .int, .comptime_int => return @intCast(v),
        .float, .comptime_float => return @intFromFloat(v),
        .optional => {
            if (v) |inner| return numValue(inner);
            return null;
        },
        else => return null,
    }
}

fn intArg(args: anytype, name: []const u8) ?i128 {
    const T = @TypeOf(args);
    inline for (comptime @typeInfo(T).@"struct".field_names) |fname| {
        if (std.mem.eql(u8, fname, name)) return numValue(@field(args, fname));
    }
    return null;
}

fn stringValue(v: anytype) ?[]const u8 {
    const VT = @TypeOf(v);
    switch (@typeInfo(VT)) {
        .pointer => |p| {
            switch (p.size) {
                .slice => {
                    if (p.child == u8) return @ptrCast(v);
                },
                .one => {
                    switch (@typeInfo(p.child)) {
                        .array => |arr| {
                            if (arr.child == u8) return @as([*]const u8, @ptrCast(v))[0..arr.len];
                        },
                        else => {},
                    }
                },
                else => {},
            }
            return null;
        },
        .optional => {
            if (v) |inner| return stringValue(inner);
            return null;
        },
        else => return null,
    }
}

fn stringArg(args: anytype, name: []const u8) ?[]const u8 {
    const T = @TypeOf(args);
    inline for (comptime @typeInfo(T).@"struct".field_names) |fname| {
        if (std.mem.eql(u8, fname, name)) return stringValue(@field(args, fname));
    }
    return null;
}

fn formatMessageCount(alloc: std.mem.Allocator, locale: []const u8, pattern: []const u8, args: anytype, count: ?i128) []const u8 {
    var out = std.array_list.Managed(u8).init(alloc);
    defer out.deinit();
    out.ensureTotalCapacity(pattern.len) catch return pattern;
    var ctx = FmtCtx{ .locale = locale, .out = &out };
    formatInto(&ctx, pattern, args, null, count);
    return out.toOwnedSlice() catch pattern;
}

pub fn format(alloc: std.mem.Allocator, pattern: []const u8, args: anytype) []const u8 {
    return formatMessageCount(alloc, "en-US", pattern, args, null);
}

pub fn formatMessage(alloc: std.mem.Allocator, locale: []const u8, pattern: []const u8, args: anytype) []const u8 {
    return formatMessageCount(alloc, locale, pattern, args, null);
}

fn writeArg(out: *std.array_list.Managed(u8), name: []const u8, args: anytype) bool {
    const T = @TypeOf(args);
    inline for (comptime @typeInfo(T).@"struct".field_names, comptime @typeInfo(T).@"struct".field_types) |fname, FType| {
        if (std.mem.eql(u8, fname, name)) {
            const v: FType = @field(args, fname);
            writeValue(out, v) catch return true;
            return true;
        }
    }
    return false;
}

fn writeValue(out: *std.array_list.Managed(u8), v: anytype) !void {
    const T = @TypeOf(v);
    switch (@typeInfo(T)) {
        .int, .comptime_int, .float, .comptime_float => {
            var buf: [64]u8 = undefined;
            const printed = try std.fmt.bufPrint(&buf, "{d}", .{v});
            try out.appendSlice(printed);
        },
        .bool => try out.appendSlice(if (v) "true" else "false"),
        .pointer => |p| {
            switch (p.size) {
                .slice => {
                    if (p.child == u8) try out.appendSlice(@as([]const u8, @ptrCast(v)));
                },
                .one => {
                    switch (@typeInfo(p.child)) {
                        .array => |arr| {
                            if (arr.child == u8) try out.appendSlice(@as([*]const u8, @ptrCast(v))[0..arr.len]);
                        },
                        else => {},
                    }
                },
                else => {},
            }
        },
        .optional => if (v) |inner| try writeValue(out, inner),
        else => @compileError("i18n: unsupported arg type " ++ @typeName(T)),
    }
}

const rtl_langs = [_][]const u8{ "ar", "he", "fa", "ur", "ps", "sd", "ug", "yi" };

pub fn isRtlLocale(locale: []const u8) bool {
    const base = if (std.mem.indexOfScalar(u8, locale, '-')) |dash|
        locale[0..dash]
    else
        locale;
    for (rtl_langs) |l| {
        if (std.mem.eql(u8, base, l)) return true;
    }
    return false;
}

fn bidiSeqLen(s: []const u8, i: usize) ?usize {
    if (i + 2 >= s.len or s[i] != 0xE2) return null;
    if (s[i + 1] == 0x80 and s[i + 2] >= 0xAA and s[i + 2] <= 0xAE) return 3;
    if (s[i + 1] == 0x81 and s[i + 2] >= 0xA6 and s[i + 2] <= 0xA9) return 3;
    return null;
}

const bidi_ring_slots = 8;
const bidi_ring_len = 2048;
var g_bidi_ring: [bidi_ring_slots][bidi_ring_len]u8 = undefined;
var g_bidi_next: usize = 0;

fn sanitizeInto(alloc: ?std.mem.Allocator, input: []const u8) []const u8 {
    var i: usize = 0;
    var found = false;
    while (i < input.len) {
        if (bidiSeqLen(input, i)) |n| {
            found = true;
            i += n;
        } else i += 1;
    }
    if (!found) return input;

    if (alloc) |a| {
        var out = std.array_list.Managed(u8).init(a);
        out.ensureTotalCapacity(input.len) catch {};
        i = 0;
        while (i < input.len) {
            if (bidiSeqLen(input, i)) |n| {
                i += n;
                continue;
            }
            out.append(input[i]) catch return input;
            i += 1;
        }
        return out.toOwnedSlice() catch input;
    }

    const slot = g_bidi_next;
    g_bidi_next = (g_bidi_next + 1) % bidi_ring_slots;
    const dst = &g_bidi_ring[slot];
    var w: usize = 0;
    i = 0;
    while (i < input.len and w < dst.len) {
        if (bidiSeqLen(input, i)) |n| {
            i += n;
            continue;
        }
        dst[w] = input[i];
        w += 1;
        i += 1;
    }
    return dst[0..w];
}

pub fn sanitizeBidi(alloc: std.mem.Allocator, input: []const u8) []const u8 {
    return sanitizeInto(alloc, input);
}

pub const RichTag = enum { plain, bold, italic, link };

pub const RichSegment = struct {
    text: []const u8,
    tag: RichTag = .plain,
};

const TagMatch = struct { tag: RichTag, end: usize };

fn matchRichTag(s: []const u8, i: usize) ?TagMatch {
    if (i >= s.len or s[i] != '<') return null;
    var j = i + 1;
    var closing = false;
    if (j < s.len and s[j] == '/') {
        closing = true;
        j += 1;
    }
    const name_start = j;
    while (j < s.len and s[j] != '>' and std.ascii.isAlphabetic(s[j])) : (j += 1) {}
    if (j == name_start or j >= s.len or s[j] != '>') return null;
    const name = s[name_start..j];
    const open_tag: RichTag = if (std.mem.eql(u8, name, "b"))
        .bold
    else if (std.mem.eql(u8, name, "i"))
        .italic
    else if (std.mem.eql(u8, name, "link"))
        .link
    else
        return null;
    return .{ .tag = if (closing) .plain else open_tag, .end = j + 1 };
}

pub fn parseRich(alloc: std.mem.Allocator, input: []const u8) []const RichSegment {
    var segs = std.array_list.Managed(RichSegment).init(alloc);
    var cur: RichTag = .plain;
    var start: usize = 0;
    var i: usize = 0;
    while (i < input.len) {
        if (input[i] == '<') {
            if (matchRichTag(input, i)) |m| {
                if (i > start) segs.append(.{ .text = input[start..i], .tag = cur }) catch {};
                cur = m.tag;
                i = m.end;
                start = i;
                continue;
            }
        }
        i += 1;
    }
    if (start < input.len) segs.append(.{ .text = input[start..], .tag = cur }) catch {};
    return segs.toOwnedSlice() catch &.{};
}

const test_catalog = Catalog{
    .default_locale = "en-US",
    .bundles = &.{
        .{ .lang = "en-US", .entries = &.{
            .{ .k = "App.Title", .v = "Counter" },
            .{ .k = "App.Count", .v = "Count: {n}" },
            .{ .k = "App.Hello", .v = "Hello {name}, you have {n} items" },
            .{ .k = "App.Braces", .v = "a {{literal}} b" },
        } },
        .{ .lang = "zh-CN", .entries = &.{
            .{ .k = "App.Title", .v = "计数器" },
        } },
        .{ .lang = "zh", .entries = &.{
            .{ .k = "App.Base", .v = "基础语言回退" },
        } },
    },
};

test "lookup: exact locale, base-language and default fallback" {
    defer resetForTests();
    install(&test_catalog, "en-US");

    const en = current();
    try testing.expectEqualStrings("Counter", en.t("App.Title"));

    const zh = Intl{ .locale = "zh-CN", .version = en.version };
    try testing.expectEqualStrings("计数器", zh.t("App.Title"));
    try testing.expectEqualStrings("基础语言回退", zh.t("App.Base"));
    try testing.expectEqualStrings("Count: {n}", zh.t("App.Count"));
    const fr = Intl{ .locale = "fr-FR", .version = 0 };
    try testing.expectEqualStrings("Counter", fr.t("App.Title"));
}

test "C1: indexed lookup matches string lookup across the fallback chain" {
    defer resetForTests();
    install(&test_catalog, "en-US");
    const en = current();
    const title = Key.app_title;
    const count = Key.app_count;
    try testing.expectEqualStrings(en.t("App.Title"), en.tKey(title.index(), title.str()));
    const zh = Intl{ .locale = "zh-CN", .version = en.version };
    try testing.expectEqualStrings("计数器", zh.tKey(title.index(), title.str()));
    try testing.expectEqualStrings("Count: {n}", zh.tKey(count.index(), count.str()));
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    try testing.expectEqualStrings(
        "Count: 7",
        zh.tFmtKey(arena.allocator(), count.index(), count.str(), .{ .n = 7 }),
    );
}

test "C1: misaligned bundle never returns a wrong value by index" {
    defer resetForTests();
    const skewed = Catalog{
        .default_locale = "en-US",
        .bundles = &.{
            .{ .lang = "en-US", .entries = &.{.{ .k = "App.Count", .v = "Count: {n}" }} },
            .{ .lang = "zh-CN", .entries = &.{.{ .k = "App.Title", .v = "计数器" }} },
        },
    };
    install(&skewed, "zh-CN");
    const zh = current();
    const count = Key.app_count;
    try testing.expectEqualStrings("Count: {n}", zh.tKey(count.index(), count.str()));
    const title = Key.app_title;
    try testing.expectEqualStrings("计数器", zh.tKey(title.index(), title.str()));
}

test "missing key degrades to the [?? key ??] marker" {
    defer resetForTests();
    install(&test_catalog, "en-US");
    const en = current();
    try testing.expectEqualStrings("[?? Nope.Here ??]", en.t("Nope.Here"));
}

test "no catalog installed: everything is a missing-key marker" {
    defer resetForTests();
    const en = current();
    try testing.expectEqualStrings("[?? App.Title ??]", en.t("App.Title"));
}

test "format substitutes placeholders, escapes braces, keeps unknown" {
    const a = testing.allocator;

    const s1 = format(a, "Hello {name}, you have {n} items", .{ .name = "World", .n = 3 });
    defer a.free(s1);
    try testing.expectEqualStrings("Hello World, you have 3 items", s1);

    const s2 = format(a, "a {{literal}} b", .{});
    defer a.free(s2);
    try testing.expectEqualStrings("a {literal} b", s2);

    const s3 = format(a, "keep {unknown} here", .{ .x = 1 });
    defer a.free(s3);
    try testing.expectEqualStrings("keep {unknown} here", s3);

    const s4 = format(a, "{flag} {f} {opt}", .{ .flag = true, .f = @as(f64, 1.5), .opt = @as(?i32, 7) });
    defer a.free(s4);
    try testing.expectEqualStrings("true 1.5 7", s4);
}

test "tFmt goes through the catalog pattern" {
    defer resetForTests();
    install(&test_catalog, "en-US");
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const en = current();
    try testing.expectEqualStrings("Count: 42", en.tFmt(arena.allocator(), "App.Count", .{ .n = 42 }));
}

test "setLocale bumps version and notifies subscribers" {
    defer resetForTests();
    install(&test_catalog, "en-US");

    const Sink = struct {
        notified: usize = 0,
        fn notify(ctx: *anyopaque) void {
            const s: *@This() = @ptrCast(@alignCast(ctx));
            s.notified += 1;
        }
    };
    var sink = Sink{};
    subscribe(.{ .ctx = @ptrCast(&sink), .notify = Sink.notify });

    const v0 = current().version;
    setLocale("zh-CN");
    try testing.expect(current().version != v0);
    try testing.expectEqualStrings("zh-CN", current().locale);
    try testing.expectEqual(@as(usize, 1), sink.notified);

    setLocale("zh-CN");
    try testing.expectEqual(@as(usize, 1), sink.notified);

    unsubscribe(@ptrCast(&sink));
    setLocale("en-US");
    try testing.expectEqual(@as(usize, 1), sink.notified);
}

test "subscribe is idempotent per context pointer" {
    defer resetForTests();
    var dummy: u8 = 0;
    const noop = struct {
        fn notify(_: *anyopaque) void {}
    }.notify;
    subscribe(.{ .ctx = @ptrCast(&dummy), .notify = noop });
    subscribe(.{ .ctx = @ptrCast(&dummy), .notify = noop });
    try testing.expectEqual(@as(usize, 1), g_subscribers.items.len);
}

test "RTL base-language table" {
    try testing.expect(isRtlLocale("ar-SA"));
    try testing.expect(isRtlLocale("he"));
    try testing.expect(isRtlLocale("fa-IR"));
    try testing.expect(!isRtlLocale("zh-CN"));
    try testing.expect(!isRtlLocale("en"));
}

test "A1: >16 distinct missing keys in one frame never alias" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const intl = current().withAllocator(arena.allocator());

    var key_bufs: [40][24]u8 = undefined;
    var markers: [40][]const u8 = undefined;
    for (0..markers.len) |i| {
        const k = std.fmt.bufPrint(&key_bufs[i], "Missing.Key.{d}", .{i}) catch unreachable;
        markers[i] = intl.t(k);
    }
    for (0..markers.len) |i| {
        const k = std.fmt.bufPrint(&key_bufs[i], "Missing.Key.{d}", .{i}) catch unreachable;
        var expected_buf: [64]u8 = undefined;
        const expected = std.fmt.bufPrint(&expected_buf, "[?? {s} ??]", .{k}) catch unreachable;
        try testing.expectEqualStrings(expected, markers[i]);
    }
}

test "A1: tFmt on a key with no placeholders returns the pattern verbatim" {
    defer resetForTests();
    install(&test_catalog, "en-US");
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const en = current().withAllocator(arena.allocator());
    try testing.expectEqualStrings("Counter", en.tFmt(arena.allocator(), "App.Title", .{}));
    try testing.expectEqualStrings("[?? Missing.Key ??]", en.tFmt(arena.allocator(), "Missing.Key", .{}));
}

test "A2: >64 subscribers are all retained and notified" {
    defer resetForTests();
    install(&test_catalog, "en-US");

    const Sink = struct {
        notified: usize = 0,
        fn notify(ctx: *anyopaque) void {
            const s: *@This() = @ptrCast(@alignCast(ctx));
            s.notified += 1;
        }
    };
    var sinks: [100]Sink = undefined;
    for (&sinks) |*s| s.* = .{};
    for (&sinks) |*s| subscribe(.{ .ctx = @ptrCast(s), .notify = Sink.notify });
    try testing.expectEqual(@as(usize, 100), g_subscribers.items.len);

    setLocale("zh-CN");
    for (&sinks) |*s| try testing.expectEqual(@as(usize, 1), s.notified);

    var outsider: u8 = 0;
    unsubscribe(@ptrCast(&outsider));
    try testing.expectEqual(@as(usize, 100), g_subscribers.items.len);
    for (&sinks) |*s| unsubscribe(@ptrCast(s));
    try testing.expectEqual(@as(usize, 0), g_subscribers.items.len);
}

test "A2: re-entrant setLocale from a notify callback is stable" {
    defer resetForTests();
    install(&test_catalog, "en-US");

    const Sink = struct {
        calls: usize = 0,
        reentered: bool = false,
        fn notify(ctx: *anyopaque) void {
            const s: *@This() = @ptrCast(@alignCast(ctx));
            s.calls += 1;
            if (!s.reentered) {
                s.reentered = true;
                setLocale("zh-CN");
            }
        }
    };
    var sink = Sink{};
    subscribe(.{ .ctx = @ptrCast(&sink), .notify = Sink.notify });

    setLocale("fr-FR");
    try testing.expectEqual(@as(usize, 2), sink.calls);
    try testing.expectEqualStrings("zh-CN", current().locale);
    try testing.expectEqual(@as(usize, 1), g_subscribers.items.len);
}

test "A4: install notifies hosts that subscribed before the catalog" {
    defer resetForTests();
    const Sink = struct {
        notified: usize = 0,
        fn notify(ctx: *anyopaque) void {
            const s: *@This() = @ptrCast(@alignCast(ctx));
            s.notified += 1;
        }
    };
    var sink = Sink{};
    subscribe(.{ .ctx = @ptrCast(&sink), .notify = Sink.notify });

    install(&test_catalog, "zh-CN");
    try testing.expectEqual(@as(usize, 1), sink.notified);
    try testing.expectEqualStrings("zh-CN", current().locale);
    try testing.expectEqualStrings("计数器", current().t("App.Title"));
}

test "A3: locale is owned by the registry, not the caller's buffer" {
    defer resetForTests();
    install(&test_catalog, "en-US");
    var buf: [8]u8 = undefined;

    @memcpy(buf[0..5], "de-DE");
    setLocale(buf[0..5]);
    try testing.expectEqualStrings("de-DE", current().locale);
    @memcpy(buf[0..5], "fr-FR");
    try testing.expectEqualStrings("de-DE", current().locale);

    install(&test_catalog, buf[0..5]);
    try testing.expectEqualStrings("fr-FR", current().locale);
    @memcpy(buf[0..5], "es-ES");
    try testing.expectEqualStrings("fr-FR", current().locale);
}

test "A3: current() snapshots keep the locale label they captured" {
    defer resetForTests();
    install(&test_catalog, "en-US");
    const snap = current();
    setLocale("zh-CN");
    try testing.expectEqualStrings("en-US", snap.locale);
    try testing.expectEqualStrings("zh-CN", current().locale);
}

test "E74: forLocale yields different values for two locales of one key, without touching the global locale" {
    defer resetForTests();
    install(&test_catalog, "en-US");

    const zh = forLocale("zh-CN");
    const en = forLocale("en-US");
    try testing.expectEqualStrings("计数器", zh.t("App.Title"));
    try testing.expectEqualStrings("Counter", en.t("App.Title"));
    const title = Key.app_title;
    try testing.expectEqualStrings("计数器", zh.tKey(title.index(), title.str()));
    try testing.expectEqualStrings("Counter", en.tKey(title.index(), title.str()));
    try testing.expectEqualStrings("en-US", current().locale);
}

test "E74: forLocale keeps the exact -> base language -> default fallback chain" {
    defer resetForTests();
    install(&test_catalog, "en-US");
    const zh = forLocale("zh-CN");
    try testing.expectEqualStrings("基础语言回退", zh.t("App.Base"));
    try testing.expectEqualStrings("Count: {n}", zh.t("App.Count"));
    const fr = forLocale("fr-FR");
    try testing.expectEqualStrings("Counter", fr.t("App.Title"));
    try testing.expectEqualStrings("[?? Nope.Here ??]", forLocale("zh-CN").t("Nope.Here"));
}

test "E74: an explicit-locale snapshot survives a later global setLocale" {
    defer resetForTests();
    install(&test_catalog, "en-US");
    const zh = forLocale("zh-CN");
    setLocale("de-DE");
    try testing.expectEqualStrings("计数器", zh.t("App.Title"));
    try testing.expectEqualStrings("Counter", current().t("App.Title"));
}

test "F75: global snapshots allow MRT, forLocale subtree overrides do not" {
    defer resetForTests();
    install(&test_catalog, "en-US");

    try testing.expect(current().use_mrt);
    try testing.expect(current().withAllocator(testing.allocator).use_mrt);
    try testing.expect((Intl{ .locale = "fr-FR", .version = 0 }).use_mrt);
    const zh = forLocale("zh-CN");
    try testing.expect(!zh.use_mrt);
    try testing.expectEqualStrings("计数器", zh.t("App.Title"));
    try testing.expectEqualStrings("[?? Nope.Here ??]", zh.t("Nope.Here"));
}

test "#199: app-language bridge stays COM-free until Host.onLaunched enables it" {
    i18n_app_lang.resetForTests();
    defer i18n_app_lang.resetForTests();
    install(&test_catalog, "en-US");
    setLocale("zh-CN");
    try testing.expect(!i18n_app_lang.isApplied());
    try testing.expectEqual(@as(u32, 0), i18n_app_lang.lastHr());
}

const test_plural_catalog = Catalog{
    .default_locale = "en-US",
    .bundles = &.{
        .{ .lang = "en-US", .entries = &.{
            .{ .k = "App.Items", .v = "{n, plural, one{# item} other{# items}}" },
            .{ .k = "App.Mixed", .v = "{n, plural, one{# item for {name}} other{# items for {name}}}" },
            .{ .k = "App.Nested", .v = "{n, plural, one{# out ({m, plural, one{# in} other{# ins}})} other{# outs ({m, plural, one{# in} other{# ins}})}}" },
            .{ .k = "App.Gender", .v = "{g, select, male{He} female{She} other{They}} has {n, plural, one{# thing} other{# things}}" },
            .{ .k = "App.Exact", .v = "{n, plural, =0{none} one{# item} other{# items}}" },
        } },
        .{ .lang = "zh-CN", .entries = &.{
            .{ .k = "App.Items", .v = "{n, plural, other{# 个项目}}" },
        } },
    },
};

test "D71: English one/other boundaries at 0/1/2 and # is the exact count" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    try testing.expectEqualStrings("0 items", formatMessage(a, "en-US", "{n, plural, one{# item} other{# items}}", .{ .n = 0 }));
    try testing.expectEqualStrings("1 item", formatMessage(a, "en-US", "{n, plural, one{# item} other{# items}}", .{ .n = 1 }));
    try testing.expectEqualStrings("2 items", formatMessage(a, "en-US", "{n, plural, one{# item} other{# items}}", .{ .n = 2 }));
    try testing.expectEqualStrings("-3 items", formatMessage(a, "en-US", "{n, plural, one{# item} other{# items}}", .{ .n = -3 }));
}

test "D71: Chinese is invariant other for every count" {
    defer resetForTests();
    install(&test_plural_catalog, "zh-CN");
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const zh = current();
    try testing.expectEqualStrings("0 个项目", zh.tFmt(a, "App.Items", .{ .n = 0 }));
    try testing.expectEqualStrings("1 个项目", zh.tFmt(a, "App.Items", .{ .n = 1 }));
    try testing.expectEqualStrings("2 个项目", zh.tFmt(a, "App.Items", .{ .n = 2 }));
    try testing.expectEqualStrings("other", pluralCategory("zh-CN", 1));
}

test "D71: nested plural uses its own selector; other args still substitute" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    const nested = "{n, plural, one{# out ({m, plural, one{# in} other{# ins}})} other{# outs ({m, plural, one{# in} other{# ins}})}}";
    try testing.expectEqualStrings("1 out (2 ins)", formatMessage(a, "en-US", nested, .{ .n = 1, .m = 2 }));
    try testing.expectEqualStrings("3 outs (1 in)", formatMessage(a, "en-US", nested, .{ .n = 3, .m = 1 }));

    const mixed = "{n, plural, one{# item for {name}} other{# items for {name}}}";
    try testing.expectEqualStrings("1 item for Ann", formatMessage(a, "en-US", mixed, .{ .n = 1, .name = "Ann" }));
    try testing.expectEqualStrings("4 items for Ann", formatMessage(a, "en-US", mixed, .{ .n = 4, .name = "Ann" }));
}

test "D71: select branches and exact =N branches" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    const sel = "{g, select, male{He} female{She} other{They}} has {n, plural, one{# thing} other{# things}}";
    try testing.expectEqualStrings("He has 1 thing", formatMessage(a, "en-US", sel, .{ .g = "male", .n = 1 }));
    try testing.expectEqualStrings("They have 2 things", formatMessage(a, "en-US", "{g, select, male{He has} other{They have}} {n, plural, one{# thing} other{# things}}", .{ .g = "other", .n = 2 }));

    try testing.expectEqualStrings("none", formatMessage(a, "en-US", "{n, plural, =0{none} one{# item} other{# items}}", .{ .n = 0 }));
    try testing.expectEqualStrings("1 item", formatMessage(a, "en-US", "{n, plural, =0{none} one{# item} other{# items}}", .{ .n = 1 }));
}

test "D71: missing key / unknown name still degrade, no panic" {
    defer resetForTests();
    install(&test_plural_catalog, "en-US");
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const en = current().withAllocator(a);
    try testing.expectEqualStrings("[?? Nope.Here ??]", en.tFmt(a, "Nope.Here", .{ .n = 1 }));
    try testing.expectEqualStrings("0 items", format(a, "{n, plural, one{# item} other{# items}}", .{}));
}

test "D71: forLocale picks the plural subtree locale (override path)" {
    defer resetForTests();
    install(&test_plural_catalog, "en-US");
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const zh = forLocale("zh-CN");
    const en = forLocale("en-US");
    try testing.expectEqualStrings("1 个项目", zh.tFmt(a, "App.Items", .{ .n = 1 }));
    try testing.expectEqualStrings("1 item", en.tFmt(a, "App.Items", .{ .n = 1 }));
    try testing.expectEqualStrings("3 个项目", zh.tFmtPluralKey(a, 0, "App.Items", 3, .{}));
    try testing.expectEqualStrings("1 item", en.tFmtPluralKey(a, 0, "App.Items", 1, .{}));
    try testing.expectEqualStrings("en-US", current().locale);
}

test "D72: sanitizeBidi strips every override/isolate control (U+202A-E, U+2066-9)" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    const dirty = "A\xE2\x80\xAE" ++ "B" ++ "\xE2\x80\xAC" ++ "C";
    try testing.expectEqualStrings("ABC", sanitizeBidi(a, dirty));

    const isolates = "\xE2\x81\xA6" ++ "x" ++ "\xE2\x81\xA7" ++ "y" ++ "\xE2\x81\xA8" ++ "z" ++ "\xE2\x81\xA9";
    try testing.expectEqualStrings("xyz", sanitizeBidi(a, isolates));

    const all = "\xE2\x80\xAA" ++ "\xE2\x80\xAB" ++ "\xE2\x80\xAC" ++ "\xE2\x80\xAD" ++ "\xE2\x80\xAE" ++
        "\xE2\x81\xA6" ++ "\xE2\x81\xA7" ++ "\xE2\x81\xA8" ++ "\xE2\x81\xA9";
    try testing.expectEqualStrings("", sanitizeBidi(a, all));
}

test "D72: clean string returns the same slice (zero allocation)" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const clean = "Hello, 世界 — 123 {n}";
    const out = sanitizeBidi(a, clean);
    try testing.expectEqual(@intFromPtr(clean.ptr), @intFromPtr(out.ptr));
    try testing.expectEqualStrings(clean, out);

    const rtl = "שלום, עולם!";
    try testing.expectEqual(@intFromPtr(rtl.ptr), @intFromPtr(sanitizeBidi(a, rtl).ptr));
}

test "D72: Intl.sanitize is opt-in and sanitizes AFTER formatting untrusted args" {
    defer resetForTests();
    const evil_catalog = Catalog{
        .default_locale = "en-US",
        .bundles = &.{.{
            .lang = "en-US",
            .entries = &.{
                .{ .k = "App.Evil", .v = "Safe\xE2\x80\xAE" ++ "text" },
                .{ .k = "App.User", .v = "User: {name}" },
            },
        }},
    };
    install(&evil_catalog, "en-US");
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    const plain = current().withAllocator(a);
    try testing.expectEqualStrings("Safe\xE2\x80\xAE" ++ "text", plain.t("App.Evil"));

    const safe = plain.withSanitize();
    try testing.expectEqualStrings("Safetext", safe.t("App.Evil"));
    try testing.expectEqualStrings("Safetext", safe.tKey(0, "App.Evil"));

    const arg = "A\xE2\x80\xAERLO";
    try testing.expectEqualStrings("User: ARLO", safe.tFmt(a, "App.User", .{ .name = arg }));
    try testing.expectEqualStrings("User: ARLO", safe.tFmtKey(a, 1, "App.User", .{ .name = arg }));
    try testing.expectEqualStrings("[?? Nope ??]", safe.t("Nope"));
}

test "D72: parseRich recognizes b/i/link + closers, keeps unknown tags literal" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    const segs = parseRich(a, "Hello <b>Bold</b>, <i>italic</i> and <link>link</link>.");
    try testing.expectEqual(@as(usize, 7), segs.len);
    try testing.expectEqualStrings("Hello ", segs[0].text);
    try testing.expectEqual(RichTag.plain, segs[0].tag);
    try testing.expectEqualStrings("Bold", segs[1].text);
    try testing.expectEqual(RichTag.bold, segs[1].tag);
    try testing.expectEqualStrings(", ", segs[2].text);
    try testing.expectEqual(RichTag.plain, segs[2].tag);
    try testing.expectEqualStrings("italic", segs[3].text);
    try testing.expectEqual(RichTag.italic, segs[3].tag);
    try testing.expectEqualStrings(" and ", segs[4].text);
    try testing.expectEqual(RichTag.plain, segs[4].tag);
    try testing.expectEqualStrings("link", segs[5].text);
    try testing.expectEqual(RichTag.link, segs[5].tag);
    try testing.expectEqualStrings(".", segs[6].text);
    try testing.expectEqual(RichTag.plain, segs[6].tag);
}

test "D72: parseRich nests/closes to plain and leaves unknown <tag> as text" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    const segs = parseRich(a, "a<b>b</b><unknown>c");
    try testing.expectEqual(@as(usize, 3), segs.len);
    try testing.expectEqualStrings("a", segs[0].text);
    try testing.expectEqual(RichTag.plain, segs[0].tag);
    try testing.expectEqualStrings("b", segs[1].text);
    try testing.expectEqual(RichTag.bold, segs[1].tag);
    try testing.expectEqualStrings("<unknown>c", segs[2].text);
    try testing.expectEqual(RichTag.plain, segs[2].tag);

    try testing.expectEqual(@as(usize, 0), parseRich(a, "").len);
    const one = parseRich(a, "plain only");
    try testing.expectEqual(@as(usize, 1), one.len);
    try testing.expectEqualStrings("plain only", one[0].text);
}

test "D71: number grouping, integer, percent, precision and locale separators" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    try testing.expectEqualStrings("1,234,567.5", formatMessage(a, "en-US", "{n, number}", .{ .n = 1234567.5 }));
    try testing.expectEqualStrings("1,234,567.5", formatMessage(a, "zh-CN", "{n, number}", .{ .n = 1234567.5 }));
    try testing.expectEqualStrings("1.234.567,5", formatMessage(a, "de-DE", "{n, number}", .{ .n = 1234567.5 }));
    try testing.expectEqualStrings("1,235", formatMessage(a, "en-US", "{n, number, integer}", .{ .n = 1234.5 }));
    try testing.expectEqualStrings("25%", formatMessage(a, "en-US", "{r, number, percent}", .{ .r = 0.25 }));
    try testing.expectEqualStrings("3.14", formatMessage(a, "en-US", "{v, number, ::.00}", .{ .v = 3.14159 }));
    try testing.expectEqualStrings("-1,234.50", formatMessage(a, "en-US", "{v, number, ::.00}", .{ .v = -1234.5 }));
    try testing.expectEqualStrings("1,000", formatMessage(a, "en-US", "{n, number}", .{ .n = 1000 }));
}

test "D71: currency symbol follows locale; unknown codes fall back to ISO" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    try testing.expectEqualStrings("$1,234.56", formatMessage(a, "en-US", "{p, currency, USD}", .{ .p = 1234.56 }));
    try testing.expectEqualStrings("US$1,234.56", formatMessage(a, "zh-CN", "{p, currency, USD}", .{ .p = 1234.56 }));
    try testing.expectEqualStrings("¥1,234.56", formatMessage(a, "zh-CN", "{p, currency, CNY}", .{ .p = 1234.56 }));
    try testing.expectEqualStrings("CN¥1,234.56", formatMessage(a, "en-US", "{p, currency, CNY}", .{ .p = 1234.56 }));
    try testing.expectEqualStrings("$9.50", formatMessage(a, "en-US", "{p, number, ::currency/USD}", .{ .p = 9.5 }));
    try testing.expectEqualStrings("XYZ 9.50", formatMessage(a, "en-US", "{p, currency, XYZ}", .{ .p = 9.5 }));
}

test "D71: date short/medium/long/full, skeleton, and ISO string input" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const ts: i64 = 1767225600;
    try testing.expectEqualStrings("1/1/2026", formatMessage(a, "en-US", "{d, date, short}", .{ .d = ts }));
    try testing.expectEqualStrings("2026/1/1", formatMessage(a, "zh-CN", "{d, date, short}", .{ .d = ts }));
    try testing.expectEqualStrings("Jan 1, 2026", formatMessage(a, "en-US", "{d, date, medium}", .{ .d = ts }));
    try testing.expectEqualStrings("January 1, 2026", formatMessage(a, "en-US", "{d, date, long}", .{ .d = ts }));
    try testing.expectEqualStrings("2026年1月1日", formatMessage(a, "zh-CN", "{d, date, long}", .{ .d = ts }));
    try testing.expectEqualStrings("Thursday, January 1, 2026", formatMessage(a, "en-US", "{d, date, full}", .{ .d = ts }));
    try testing.expectEqualStrings("2026年1月1日星期四", formatMessage(a, "zh-CN", "{d, date, full}", .{ .d = ts }));
    try testing.expectEqualStrings("20260101", formatMessage(a, "en-US", "{d, date, ::yyyyMMdd}", .{ .d = ts }));
    try testing.expectEqualStrings("2026-01-01", formatMessage(a, "en-US", "{d, date, ::yyyy-MM-dd}", .{ .d = "2026-01-01" }));
    try testing.expectEqualStrings("1/1/2026", formatMessage(a, "en-US", "{d, date, short}", .{ .d = ts * 1000 }));
}

test "D71: FormatList and/or with Oxford comma en, 顿号+和 zh" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    try testing.expectEqualStrings("Ann, Bob, and Cara", formatMessage(a, "en-US", "{xs, list}", .{ .xs = &[_][]const u8{ "Ann", "Bob", "Cara" } }));
    try testing.expectEqualStrings("Ann、Bob和Cara", formatMessage(a, "zh-CN", "{xs, list}", .{ .xs = &[_][]const u8{ "Ann", "Bob", "Cara" } }));
    try testing.expectEqualStrings("Ann and Bob", formatMessage(a, "en-US", "{xs, list}", .{ .xs = &[_][]const u8{ "Ann", "Bob" } }));
    try testing.expectEqualStrings("Ann和Bob", formatMessage(a, "zh-CN", "{xs, list}", .{ .xs = &[_][]const u8{ "Ann", "Bob" } }));
    try testing.expectEqualStrings("Ann, Bob, or Cara", formatMessage(a, "en-US", "{xs, list, or}", .{ .xs = &[_][]const u8{ "Ann", "Bob", "Cara" } }));
    try testing.expectEqualStrings("Ann、Bob或Cara", formatMessage(a, "zh-CN", "{xs, list, or}", .{ .xs = &[_][]const u8{ "Ann", "Bob", "Cara" } }));
    try testing.expectEqualStrings("Ann", formatMessage(a, "en-US", "{xs, list}", .{ .xs = &[_][]const u8{"Ann"} }));
}

const test_fmt_catalog = Catalog{
    .default_locale = "en-US",
    .bundles = &.{
        .{ .lang = "en-US", .entries = &.{
            .{ .k = "Fmt.Number", .v = "Total: {n, number}" },
            .{ .k = "Fmt.Currency", .v = "Price: {p, currency, USD}" },
            .{ .k = "Fmt.List", .v = "Items: {xs, list}" },
        } },
        .{ .lang = "zh-CN", .entries = &.{
            .{ .k = "Fmt.Number", .v = "合计：{n, number}" },
            .{ .k = "Fmt.Currency", .v = "价格：{p, currency, USD}" },
            .{ .k = "Fmt.List", .v = "项目：{xs, list}" },
        } },
    },
};

test "D71: new ICU kinds flow through catalog lookup + forLocale override" {
    defer resetForTests();
    install(&test_fmt_catalog, "en-US");
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const en = forLocale("en-US");
    const zh = forLocale("zh-CN");

    try testing.expectEqualStrings("Total: 1,234.5", en.tFmt(a, "Fmt.Number", .{ .n = 1234.5 }));
    try testing.expectEqualStrings("合计：1,234.5", zh.tFmt(a, "Fmt.Number", .{ .n = 1234.5 }));
    try testing.expectEqualStrings("Price: $8.00", en.tFmt(a, "Fmt.Currency", .{ .p = 8 }));
    try testing.expectEqualStrings("价格：US$8.00", zh.tFmt(a, "Fmt.Currency", .{ .p = 8 }));
    try testing.expectEqualStrings("Items: A, B, and C", en.tFmt(a, "Fmt.List", .{ .xs = &[_][]const u8{ "A", "B", "C" } }));
    try testing.expectEqualStrings("项目：A、B和C", zh.tFmt(a, "Fmt.List", .{ .xs = &[_][]const u8{ "A", "B", "C" } }));
}

test "D71: Intl.number/currency/date/list direct APIs" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const intl = Intl{ .locale = "en-US", .version = 0 };

    try testing.expectEqualStrings("1,234.50", intl.number(a, 1234.5, "::.00"));
    try testing.expectEqualStrings("$1,234.50", intl.currency(a, 1234.5, "USD"));
    try testing.expectEqualStrings("1/1/2026", intl.date(a, 1767225600, "short"));
    try testing.expectEqualStrings("A and B", intl.list(a, &[_][]const u8{ "A", "B" }, "and"));
}

test "D71: unknown ICU kind and missing args degrade without panic" {
    var arena = std.heap.ArenaAllocator.init(testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();

    try testing.expectEqualStrings("{n, bogus, x}", formatMessage(a, "en-US", "{n, bogus, x}", .{ .n = 1 }));
    try testing.expectEqualStrings("{d, date, short}", formatMessage(a, "en-US", "{d, date, short}", .{}));
    try testing.expectEqualStrings("{xs, list}", formatMessage(a, "en-US", "{xs, list}", .{}));
}

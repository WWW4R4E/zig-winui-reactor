const std = @import("std");

const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const hstring = @import("zig_winrt").hstring;
const log = @import("zig_winrt").log;
const piid = @import("zig_winrt").piid;
const string_vector = @import("zig_winrt").string_vector;
const w = @import("win32");
const core = w.api_ms_win.core_winrt;

const resources_mod = @import("../runtime/resources.zig");
const element_factory = @import("../winrt/element_factory.zig");
const selector_bridge = @import("../winrt/selector_bridge.zig");
const collections = @import("../winrt/gen_collections.zig");
const iref = @import("../winrt/iref.zig");
const activity_feed_layout = @import("activity_feed_layout.zig");
const rich_text_inline = @import("rich_text_inline.zig");
const animated_icon = @import("animated_icon.zig");
const annotated_label_box = @import("annotated_label_box.zig");
const cell_host_mod = @import("cell_host.zig");
const command_bar_items = @import("command_bar_items.zig");
const command_object = @import("command_object.zig");
const desc_mod = @import("generated_descriptor.zig");
const factories = @import("factories.zig");
const generated = @import("generated_controls.zig");
const group_source = @import("group_source.zig");
const icon_resolver = @import("icon_resolver.zig");
const ir = @import("ir.zig");
const ObjectId = ir.ObjectId;
const Mutation = ir.Mutation;
const MutationAdapter = ir.MutationAdapter;
const ObjectKind = ir.ObjectKind;
const PropertyId = ir.PropertyId;
const RelationId = ir.RelationId;
const EventId = ir.EventId;
const Value = ir.Value;
const HandlerRef = ir.HandlerRef;
const item_style = @import("item_style.zig");
const items_host = @import("items_host.zig");
const keyed_diff = @import("keyed_diff.zig");
const list_view_cells = @import("list_view_cells.zig");
const list_view_group_headers = @import("list_view_group_headers.zig");
pub const list_view_scroll = @import("list_view_scroll.zig");
const menu_items = @import("menu_items.zig");
const nav_item_host = @import("nav_item_host.zig");
const observable_vector = @import("observable_vector.zig");
const read_mod = @import("read.zig");
pub const rich_edit_format = @import("rich_edit_format.zig");
pub const rich_edit_rtf = @import("rich_edit_rtf.zig");
pub const rich_edit_text = @import("rich_edit_text.zig");
pub const scroll_animation = @import("scroll_animation.zig");
pub const scroll_view_scroll = @import("scroll_view_scroll.zig");
pub const scroll_view_zoom = @import("scroll_view_zoom.zig");
pub const scroll_viewer_change_view = @import("scroll_viewer_change_view.zig");
pub const scroll_viewer_zoom = @import("scroll_viewer_zoom.zig");
const stringable_box = @import("stringable_box.zig");
const swipe_items_mod = @import("swipe_items.zig");
const theme_shadow = @import("theme_shadow.zig");
const tab_strip_host = @import("tab_strip_host.zig");
pub const text_highlighter = @import("text_highlighter.zig");
const tree_view_cells = @import("tree_view_cells.zig");
const view = @import("view.zig");

const EventCtx = struct {
    ref: HandlerRef,
    guard: ?*bool = null,
};

fn onInvoke(ctx: *EventCtx, sender: ?*anyopaque, args: ?*anyopaque) void {
    if (ctx.guard) |g| {
        if (g.*) return;
    }
    _ = ctx.ref.invoke(ctx.ref.ctx, sender, args);
}

fn onKeyInvoke(ctx: *EventCtx, sender: ?*anyopaque, args: ?*anyopaque) void {
    onInvoke(ctx, sender, args);
}

fn commandExecuteInvoke(ctx: *EventCtx, sender: ?*anyopaque, args: ?*anyopaque) void {
    onInvoke(ctx, sender, args);
}

fn asbTextChangedInvoke(ctx: *EventCtx, sender: ?*anyopaque, args: ?*anyopaque) void {
    if (args) |a| {
        const base = abi.ComPtr(abi.IInspectable_Vtbl).init(a, abi.currentThreadId());
        var raw: ?*anyopaque = null;
        const IID_args = abi.Guid.initString("d7191d84-e886-547f-a3e2-12f0e05b20fa");
        if (abi.check(base.vtbl.base.QueryInterface(base.ptr, &IID_args, @ptrCast(&raw)))) |_| {
            const ArgsVtbl = extern struct {
                base: abi.IInspectable_Vtbl,
                get_Reason: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
            };
            var ea = abi.ComPtr(ArgsVtbl).init(raw.?, abi.currentThreadId());
            defer ea.deinit();
            var reason: i32 = 1;
            if (abi.check(ea.vtbl.get_Reason(ea.ptr, &reason))) |_| {
                if (reason != 0) return;
            } else |_| return;
        } else |_| return;
    } else return;
    _ = ctx.ref.invoke(ctx.ref.ctx, sender, args);
}

pub const IID_RoutedEventHandler = abi.Guid.initString("dae23d85-69ca-5bdf-805b-6161a3a215cc");

pub const IID_TextChangedEventHandler = abi.Guid.initString("5d8ddcff-45d8-5e7c-9b8b-c41d2893c6a1");

pub const IID_RangeBaseValueChangedEventHandler = abi.Guid.initString("23f0e209-9455-54cb-b8bc-0b49553c7dcc");

pub const IID_KeyEventHandler = abi.Guid.initString("db68e7cc-9a2b-527d-9989-25284daccc03");

pub const IID_PointerEventHandler = abi.Guid.initString("a48a71e1-8bb4-5597-9e31-903a3f6a04fb");

pub const IID_ItemClickEventHandler = abi.Guid.initString("a3903624-3393-566c-a6b9-a6b4b3e301c3");

pub const IID_DragItemsStartingEventHandler = abi.Guid.initString("55532800-7617-5d67-80bf-b98c0a41b9d6");

pub const IID_DragEventHandler = abi.Guid.initString("277afc83-cb67-56c8-b601-1b9c0f1c3d32");

pub const IID_ManipulationCompletedEventHandler = abi.Guid.initString("d51df8db-71cd-5bfd-8426-767218ee55ec");

pub const IID_SizeChangedEventHandler = abi.Guid.initString("8d7b1a58-14c6-51c9-892c-9fcce368e77d");

pub const IID_SemanticZoomViewChangedEventHandler = abi.Guid.initString("4cc95c52-8a54-53b7-9251-0b3efa605398");

fn EventHandler(comptime Ctx: type, comptime iid: abi.Guid, comptime invoke_fn: fn (*Ctx, ?*anyopaque, ?*anyopaque) void) type {
    return struct {
        const Self = @This();
        const IID = iid;

        vtbl: *const Vtbl = &static_vtbl,
        refcount: u32 = 1,
        ctx: *Ctx,
        allocator: std.mem.Allocator,

        pub const Vtbl = extern struct {
            base: abi.IUnknown_Vtbl,
            Invoke: *const fn (*anyopaque, ?*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
        };

        const static_vtbl: Vtbl = .{
            .base = .{ .QueryInterface = qi, .AddRef = addRef, .Release = release },
            .Invoke = invokeThunk,
        };

        pub fn create(allocator: std.mem.Allocator, ctx: *Ctx) !*Self {
            const p = try allocator.create(Self);
            p.* = .{ .ctx = ctx, .allocator = allocator };
            return p;
        }

        fn qi(self: *anyopaque, riid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            const s: *Self = @ptrCast(@alignCast(self));
            if (guidEq(riid, &IID) or guidEq(riid, &IID_IUnknown) or guidEq(riid, &IID_IAgileObject)) {
                _ = s.vtbl.base.AddRef(self);
                out.* = self;
                return abi.hrFromBits(abi.S_OK);
            }
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
        fn addRef(self: *anyopaque) callconv(.winapi) u32 {
            const s: *Self = @ptrCast(@alignCast(self));
            s.refcount += 1;
            return s.refcount;
        }
        fn release(self: *anyopaque) callconv(.winapi) u32 {
            const s: *Self = @ptrCast(@alignCast(self));
            s.refcount -= 1;
            const n = s.refcount;
            if (n == 0) {
                const a = s.allocator;
                const c = s.ctx;
                a.destroy(s);
                a.destroy(c);
            }
            return n;
        }
        fn invokeThunk(self: *anyopaque, sender: ?*anyopaque, args: ?*anyopaque) callconv(.winapi) abi.HRESULT {
            const s: *Self = @ptrCast(@alignCast(self));
            invoke_fn(s.ctx, sender, args);
            return abi.hrFromBits(abi.S_OK);
        }
    };
}

fn guidEq(a: *const abi.Guid, b: *const abi.Guid) bool {
    return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
}

const IID_IUnknown = abi.Guid.initString("00000000-0000-0000-c000-000000000046");
const IID_IAgileObject = abi.Guid.initString("94ea2b94-e9cc-49e0-c0ff-ee64ca8f5b90");

const RoutedHandler = EventHandler(EventCtx, IID_RoutedEventHandler, onInvoke);
const KeyHandler = EventHandler(EventCtx, IID_KeyEventHandler, onKeyInvoke);
const PointerHandler = EventHandler(EventCtx, IID_PointerEventHandler, onInvoke);
const TextChangedHandler = EventHandler(EventCtx, IID_TextChangedEventHandler, onInvoke);
const ValueChangedHandler = EventHandler(EventCtx, IID_RangeBaseValueChangedEventHandler, onInvoke);
const SelectionChangedHandler = EventHandler(EventCtx, IID_SelectionChangedEventHandler, onInvoke);
const ItemClickHandler = EventHandler(EventCtx, IID_ItemClickEventHandler, onInvoke);
const DragItemsStartingHandler = EventHandler(EventCtx, IID_DragItemsStartingEventHandler, onInvoke);
const DragHandler = EventHandler(EventCtx, IID_DragEventHandler, onInvoke);
const ManipulationCompletedHandler = EventHandler(EventCtx, IID_ManipulationCompletedEventHandler, onInvoke);
const SizeChangedHandler = EventHandler(EventCtx, IID_SizeChangedEventHandler, onInvoke);
const SemanticZoomViewChangedHandler = EventHandler(EventCtx, IID_SemanticZoomViewChangedEventHandler, onInvoke);

pub const IID_ItemInvokedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.NavigationView;{e77a4b36-3dd1-53d9-9f97-65dccaa74a5c});rc(Microsoft.UI.Xaml.Controls.NavigationViewItemInvokedEventArgs;{074cebaa-5d05-547b-8cd6-d19ac2d9bb3b}))",
);
const ItemInvokedHandler = EventHandler(EventCtx, IID_ItemInvokedEventHandler, onInvoke);

pub const IID_InfoBarClosingEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.InfoBar;{c1c3a438-dd79-5d22-9e42-5a3cdf8113a9});rc(Microsoft.UI.Xaml.Controls.InfoBarClosingEventArgs;{062d01d6-61af-5435-8c4b-c51106583b5b}))",
);
pub const IID_InfoBarClosedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.InfoBar;{c1c3a438-dd79-5d22-9e42-5a3cdf8113a9});rc(Microsoft.UI.Xaml.Controls.InfoBarClosedEventArgs;{593af0b3-bded-53da-8f56-80ed3c64322c}))",
);
const InfoBarClosingHandler = EventHandler(EventCtx, IID_InfoBarClosingEventHandler, onInvoke);
const InfoBarClosedHandler = EventHandler(EventCtx, IID_InfoBarClosedEventHandler, onInvoke);

comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_InfoBarClosingEventHandler), &[_]u8{
        0x61, 0xcb, 0x89, 0xf5, 0x7a, 0x8c, 0x07, 0x58,
        0x86, 0x2d, 0xf2, 0x21, 0xbe, 0x83, 0x3d, 0x69,
    })) @compileError("InfoBar.Closing delegate IID derivation mismatch");
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_InfoBarClosedEventHandler), &[_]u8{
        0x45, 0xfb, 0x7a, 0x1c, 0x85, 0x67, 0xd7, 0x5e,
        0x9a, 0xdf, 0x46, 0x9b, 0x58, 0x5e, 0x22, 0xda,
    })) @compileError("InfoBar.Closed delegate IID derivation mismatch");
}

pub const IID_AutoSuggestBoxTextChangedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.AutoSuggestBox;{3eea809e-b2db-521d-97db-e0648fb5d798});rc(Microsoft.UI.Xaml.Controls.AutoSuggestBoxTextChangedEventArgs;{d7191d84-e886-547f-a3e2-12f0e05b20fa}))",
);
const AutoSuggestBoxTextChangedHandler = EventHandler(EventCtx, IID_AutoSuggestBoxTextChangedEventHandler, asbTextChangedInvoke);

pub const IID_AsbSuggestionChosenEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.AutoSuggestBox;{3eea809e-b2db-521d-97db-e0648fb5d798});rc(Microsoft.UI.Xaml.Controls.AutoSuggestBoxSuggestionChosenEventArgs;{7547c7e9-7429-5045-ad98-338a96b270b1}))",
);
const AsbSuggestionChosenHandler = EventHandler(EventCtx, IID_AsbSuggestionChosenEventHandler, onInvoke);

pub const IID_AsbQuerySubmittedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.AutoSuggestBox;{3eea809e-b2db-521d-97db-e0648fb5d798});rc(Microsoft.UI.Xaml.Controls.AutoSuggestBoxQuerySubmittedEventArgs;{26da5de4-57a6-57bf-acc9-aac599c0b22b}))",
);
const AsbQuerySubmittedHandler = EventHandler(EventCtx, IID_AsbQuerySubmittedEventHandler, onInvoke);

comptime {
    const sc = abi.Guid.initString("5935f64e-3ecf-542c-8267-c8e3010ad61b");
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_AsbSuggestionChosenEventHandler), std.mem.asBytes(&sc)))
        @compileError("AutoSuggestBox.SuggestionChosen delegate IID derivation mismatch");
    const qs = abi.Guid.initString("81a5bbfb-8f64-5c79-848b-d59d198153a8");
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_AsbQuerySubmittedEventHandler), std.mem.asBytes(&qs)))
        @compileError("AutoSuggestBox.QuerySubmitted delegate IID derivation mismatch");
}

test "AutoSuggestBox typed event delegate IIDs pin derivation" {
    try std.testing.expect(std.mem.eql(u8, std.mem.asBytes(&abi.Guid.initString("5935f64e-3ecf-542c-8267-c8e3010ad61b")), std.mem.asBytes(&IID_AsbSuggestionChosenEventHandler)));
    try std.testing.expect(std.mem.eql(u8, std.mem.asBytes(&abi.Guid.initString("81a5bbfb-8f64-5c79-848b-d59d198153a8")), std.mem.asBytes(&IID_AsbQuerySubmittedEventHandler)));
    const wrong = piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.AutoSuggestBox;{3eea809e-b2db-521d-97db-e0648fb5d798});rc(Microsoft.UI.Xaml.Controls.AutoSuggestBoxQuerySubmittedEventArgs;{26da5de4-57a6-57bf-acc9-aac599c0b22b}))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong), std.mem.asBytes(&IID_AsbSuggestionChosenEventHandler)));
}

comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_ItemInvokedEventHandler), &[_]u8{ 0xc6, 0x78, 0x76, 0x8e, 0x83, 0x46, 0xd9, 0x59, 0xac, 0xd2, 0xb4, 0x6e, 0x7c, 0x63, 0xf1, 0x6a }))
        @compileError("ItemInvoked delegate IID derivation mismatch");
}

pub const IID_SelectionChangedEventHandler = abi.Guid.initString("a232390d-0e34-595e-8931-fa928a9909f4");

pub const IID_SelectorBarSelectionChangedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.SelectorBar;{7f4ad191-55ea-508e-bf47-7047d8677370});rc(Microsoft.UI.Xaml.Controls.SelectorBarSelectionChangedEventArgs;{73b3f6c5-5050-5c5a-899c-4e6e0474cb63}))",
);
const SelectorBarSelectionChangedHandler = EventHandler(EventCtx, IID_SelectorBarSelectionChangedEventHandler, onInvoke);

comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_SelectorBarSelectionChangedEventHandler), &[_]u8{ 0x44, 0xfd, 0x8b, 0x05, 0x51, 0xae, 0x80, 0x5b, 0xb2, 0x28, 0x6b, 0xce, 0x60, 0x90, 0x12, 0x68 }))
        @compileError("SelectorBarSelectionChanged delegate IID derivation mismatch");
}

pub const IID_ComboBoxTextSubmittedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.ComboBox;{c77da58b-4fd7-51e0-a431-f84658a83e9e});rc(Microsoft.UI.Xaml.Controls.ComboBoxTextSubmittedEventArgs;{0d7a9794-73b5-585e-bfbb-de6df7eb9fcf}))",
);
const ComboBoxTextSubmittedHandler = EventHandler(EventCtx, IID_ComboBoxTextSubmittedEventHandler, onInvoke);

comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_ComboBoxTextSubmittedEventHandler), &[_]u8{ 0xd0, 0x2f, 0xf7, 0xc3, 0x09, 0xae, 0x09, 0x58, 0xb5, 0xb1, 0x57, 0x19, 0xc2, 0x8c, 0x0d, 0xd3 }))
        @compileError("ComboBoxTextSubmitted delegate IID derivation mismatch");
}

test "#191 ComboBox.TextSubmitted delegate IID pins derivation and rejects wrong args" {
    const expected = abi.Guid.initString("c3f72fd0-ae09-5809-b5b1-5719c28c0dd3");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&IID_ComboBoxTextSubmittedEventHandler));
    const wrong = piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.ComboBox;{c77da58b-4fd7-51e0-a431-f84658a83e9e});rc(Microsoft.UI.Xaml.Controls.IItemClickEventArgs;{1cf87a70-6348-57ec-9eac-fa0565adc60f}))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong), std.mem.asBytes(&IID_ComboBoxTextSubmittedEventHandler)));
}

pub const IID_ItemsViewSelectionChangedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.ItemsView;{bbb195d8-6a7f-5a42-9866-25fd5a4473ab});rc(Microsoft.UI.Xaml.Controls.ItemsViewSelectionChangedEventArgs;{9cd1690f-6c9d-543c-82f2-30cd37d765b3}))",
);
const ItemsViewSelectionChangedHandler = EventHandler(EventCtx, IID_ItemsViewSelectionChangedEventHandler, onInvoke);

pub const IID_ItemsViewItemInvokedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.ItemsView;{bbb195d8-6a7f-5a42-9866-25fd5a4473ab});rc(Microsoft.UI.Xaml.Controls.ItemsViewItemInvokedEventArgs;{5a2386e8-15b8-5f25-874b-7912f633ce21}))",
);
const ItemsViewItemInvokedHandler = EventHandler(EventCtx, IID_ItemsViewItemInvokedEventHandler, onInvoke);

comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_ItemsViewSelectionChangedEventHandler), &[_]u8{ 0x10, 0x8c, 0x3f, 0x1f, 0xbe, 0x41, 0x4a, 0x57, 0x9f, 0xdc, 0x22, 0x10, 0xf0, 0xd9, 0xd0, 0xfc }))
        @compileError("ItemsViewSelectionChanged delegate IID derivation mismatch");
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_ItemsViewItemInvokedEventHandler), &[_]u8{ 0x67, 0x92, 0xa2, 0xa4, 0x4a, 0x10, 0x69, 0x59, 0x8d, 0xf8, 0xe3, 0x7a, 0x3b, 0xd1, 0x3b, 0x3c }))
        @compileError("ItemsViewItemInvoked delegate IID derivation mismatch");
}

pub const IID_TreeViewItemInvokedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.TreeView;{1bef9af4-712c-50ef-9bb4-881b975232ab});rc(Microsoft.UI.Xaml.Controls.TreeViewItemInvokedEventArgs;{1a05853c-b101-542c-9a1e-775a044c4652}))",
);
pub const IID_TreeViewExpandingEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.TreeView;{1bef9af4-712c-50ef-9bb4-881b975232ab});rc(Microsoft.UI.Xaml.Controls.TreeViewExpandingEventArgs;{bd769ef7-cadc-5334-93ad-c9bbe820643d}))",
);
const TreeViewItemInvokedHandler = EventHandler(EventCtx, IID_TreeViewItemInvokedEventHandler, onInvoke);
const TreeViewExpandingHandler = EventHandler(EventCtx, IID_TreeViewExpandingEventHandler, onInvoke);
pub const IID_TreeViewDragItemsStartingEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.TreeView;{1bef9af4-712c-50ef-9bb4-881b975232ab});rc(Microsoft.UI.Xaml.Controls.TreeViewDragItemsStartingEventArgs;{1b6c4ffc-cd32-5e06-b782-df9f077546c7}))",
);
const TreeViewDragItemsStartingHandler = EventHandler(EventCtx, IID_TreeViewDragItemsStartingEventHandler, onInvoke);
comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_TreeViewDragItemsStartingEventHandler), &[_]u8{
        0x17, 0x68, 0x57, 0xb9, 0xed, 0x00, 0x19, 0x55,
        0xac, 0xff, 0x6b, 0x99, 0xe6, 0x81, 0x32, 0xa1,
    })) @compileError("TreeViewDragItemsStarting delegate IID derivation mismatch");
}

pub const IID_PivotSelectionChangedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.Pivot;{1c6438e5-ecac-5fb6-8e8e-00de7e922303});rc(Microsoft.UI.Xaml.Controls.SelectionChangedEventArgs;{b6c18076-4b76-5416-ad29-e2dc20c46246}))",
);
const PivotSelectionChangedHandler = EventHandler(EventCtx, IID_PivotSelectionChangedEventHandler, onInvoke);

pub const IID_TabViewSelectionChangedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.TabView;{07b509e1-1d38-551b-95f4-4732b049f6a6});cinterface(IInspectable))",
);
const TabViewSelectionChangedHandler = EventHandler(EventCtx, IID_TabViewSelectionChangedEventHandler, onInvoke);

pub const IID_TabViewTabTearOutRequestedHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.TabView;{07b509e1-1d38-551b-95f4-4732b049f6a6});rc(Microsoft.UI.Xaml.Controls.TabViewTabTearOutRequestedEventArgs;{e8a0c441-66c5-578a-8177-47dfffb97b83}))",
);
const TabViewTabTearOutRequestedHandler = EventHandler(EventCtx, IID_TabViewTabTearOutRequestedHandler, onInvoke);

pub const IID_TabViewTabTearOutWindowRequestedHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.TabView;{07b509e1-1d38-551b-95f4-4732b049f6a6});rc(Microsoft.UI.Xaml.Controls.TabViewTabTearOutWindowRequestedEventArgs;{0c13afa7-f291-5bac-a6e8-cc67a69b04c9}))",
);
const TabViewTabTearOutWindowRequestedHandler = EventHandler(EventCtx, IID_TabViewTabTearOutWindowRequestedHandler, onInvoke);

pub const IID_TabViewExternalTornOutTabsDroppingHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.TabView;{07b509e1-1d38-551b-95f4-4732b049f6a6});rc(Microsoft.UI.Xaml.Controls.TabViewExternalTornOutTabsDroppingEventArgs;{b2378908-c5d7-560e-a2e2-46403e13e5ad}))",
);
const TabViewExternalTornOutTabsDroppingHandler = EventHandler(EventCtx, IID_TabViewExternalTornOutTabsDroppingHandler, onInvoke);

pub const IID_TabViewExternalTornOutTabsDroppedHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.TabView;{07b509e1-1d38-551b-95f4-4732b049f6a6});rc(Microsoft.UI.Xaml.Controls.TabViewExternalTornOutTabsDroppedEventArgs;{69912428-34d9-5aac-85b7-a91d71c133aa}))",
);
const TabViewExternalTornOutTabsDroppedHandler = EventHandler(EventCtx, IID_TabViewExternalTornOutTabsDroppedHandler, onInvoke);

pub const IID_TabViewTabDroppedOutsideHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.TabView;{07b509e1-1d38-551b-95f4-4732b049f6a6});rc(Microsoft.UI.Xaml.Controls.TabViewTabDroppedOutsideEventArgs;{1f1f4d5d-0fb1-51ab-b66f-f7a322bf2d13}))",
);
const TabViewTabDroppedOutsideHandler = EventHandler(EventCtx, IID_TabViewTabDroppedOutsideHandler, onInvoke);

pub const IID_RatingValueChangedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.RatingControl;{5488193b-ea4b-52c6-8544-c063219bcd90});cinterface(IInspectable))",
);
pub const IID_XamlUiCommandExecuteEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Input.XamlUICommand;{a457f2cb-51e0-541c-9c42-dd1dcbdf58fb});rc(Microsoft.UI.Xaml.Input.ExecuteRequestedEventArgs;{e1a9fd0c-34d0-5ae2-8f5d-377e7a8a2708}))",
);
pub const IID_TeachingTipClosedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.TeachingTip;{daebd5f7-3b47-5b12-b804-f4e1442b2113});rc(Microsoft.UI.Xaml.Controls.TeachingTipClosedEventArgs;{2536f506-4038-59db-9e35-a9252fb5adb2}))",
);
const TeachingTipClosedHandler = EventHandler(EventCtx, IID_TeachingTipClosedEventHandler, onInvoke);
const RatingValueChangedHandler = EventHandler(EventCtx, IID_RatingValueChangedEventHandler, onInvoke);
const XamlUiCommandExecuteHandler = EventHandler(EventCtx, IID_XamlUiCommandExecuteEventHandler, commandExecuteInvoke);

pub const IID_NumberBoxValueChangedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.NumberBox;{c18eb0e9-29fb-525d-abbc-d6b2110f542e});rc(Microsoft.UI.Xaml.Controls.NumberBoxValueChangedEventArgs;{c66cf16e-7c8a-532e-9d23-058c1c98dd50}))",
);
const NumberBoxValueChangedHandler = EventHandler(EventCtx, IID_NumberBoxValueChangedEventHandler, onInvoke);

pub const IID_AnnotatedScrollBarDetailLabelRequestedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.AnnotatedScrollBar;{0f4904a9-b6f9-5834-8d5d-59bc3b7b7ee2});rc(Microsoft.UI.Xaml.Controls.AnnotatedScrollBarDetailLabelRequestedEventArgs;{43275b82-f594-590d-90ff-76fd219feaa8}))",
);
const AnnotatedScrollBarDetailLabelRequestedHandler = EventHandler(EventCtx, IID_AnnotatedScrollBarDetailLabelRequestedEventHandler, onInvoke);

pub const IID_ScrollAnimationStartingEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.ScrollView;{8c98c86d-378a-5102-a1e3-3352280fa010});rc(Microsoft.UI.Xaml.Controls.ScrollingScrollAnimationStartingEventArgs;{7acb0423-6fc7-516b-ab67-03a4a4285a90}))",
);
const ScrollAnimationStartingHandler = EventHandler(EventCtx, IID_ScrollAnimationStartingEventHandler, onInvoke);
comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_ScrollAnimationStartingEventHandler), &[_]u8{
        0xf7, 0x09, 0x80, 0x59, 0x77, 0x31, 0x91, 0x5c,
        0x8d, 0x9f, 0x6e, 0x2f, 0x88, 0x5a, 0xd1, 0xcc,
    })) @compileError("ScrollView.ScrollAnimationStarting delegate IID derivation mismatch");
}

test "ScrollView.ScrollAnimationStarting delegate IID pins derivation and rejects wrong signatures" {
    const expected = abi.Guid.initString("598009f7-3177-5c91-8d9f-6e2f885ad1cc");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&IID_ScrollAnimationStartingEventHandler));
    const wrong_args = piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.ScrollView;{8c98c86d-378a-5102-a1e3-3352280fa010});rc(Microsoft.UI.Xaml.Controls.ScrollingScrollAnimationStartingEventArgs;{ffffffff-ffff-ffff-ffff-ffffffffffff}))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong_args), std.mem.asBytes(&IID_ScrollAnimationStartingEventHandler)));
    const wrong_ns = piid.fromSignature(
        "pinterface({9de1c535-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.ScrollView;{8c98c86d-378a-5102-a1e3-3352280fa010});rc(Microsoft.UI.Xaml.Controls.ScrollingScrollAnimationStartingEventArgs;{7acb0423-6fc7-516b-ab67-03a4a4285a90}))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong_ns), std.mem.asBytes(&IID_ScrollAnimationStartingEventHandler)));
}

test "ScrollView.ScrollAnimationStarting delegate QI: correct IID answered, wrong rejected (negative)" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var calls: u32 = 0;
    const dummy_invoke = struct {
        fn invoke(ctx: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) u32 {
            const p: *u32 = @ptrCast(@alignCast(ctx));
            p.* += 1;
            return 0;
        }
    }.invoke;
    const ctx = arena.allocator().create(EventCtx) catch unreachable;
    ctx.* = .{ .ref = .{ .ctx = &calls, .invoke = dummy_invoke } };

    const good = ScrollAnimationStartingHandler.create(arena.allocator(), ctx) catch unreachable;
    var good_out: ?*anyopaque = null;
    const good_hr = good.vtbl.base.QueryInterface(@ptrCast(good), &IID_ScrollAnimationStartingEventHandler, @ptrCast(&good_out));
    try std.testing.expect(abi.hrBits(good_hr) == abi.S_OK);
    try std.testing.expect(good_out != null);
    _ = good.vtbl.Invoke(@ptrCast(good), null, null);
    try std.testing.expectEqual(@as(u32, 1), calls);

    const WrongHandler = EventHandler(EventCtx, IID_RoutedEventHandler, onInvoke);
    const bad = WrongHandler.create(arena.allocator(), ctx) catch unreachable;
    var sentinel: u8 = 0;
    var bad_out: ?*anyopaque = &sentinel;
    const bad_hr = bad.vtbl.base.QueryInterface(@ptrCast(bad), &IID_ScrollAnimationStartingEventHandler, @ptrCast(&bad_out));
    try std.testing.expect(abi.hrBits(bad_hr) == abi.E_NOINTERFACE);
    try std.testing.expect(bad_out == null);
}

pub const IID_ScrollViewerViewChangedEventHandler = piid.fromSignature(
    "pinterface({9de1c535-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.ScrollViewerViewChangedEventArgs;{bf7bb85b-1d46-5004-a370-ecb626630588}))",
);
const ScrollViewerViewChangedHandler = EventHandler(EventCtx, IID_ScrollViewerViewChangedEventHandler, onInvoke);
comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_ScrollViewerViewChangedEventHandler), &[_]u8{
        0x26, 0xe4, 0x92, 0xd7, 0x8e, 0x9f, 0x4a, 0x54,
        0x9a, 0x21, 0x98, 0x36, 0xaa, 0xbe, 0x89, 0x6b,
    })) @compileError("ScrollViewer.ViewChanged delegate IID derivation mismatch");
}

test "ScrollViewer.ViewChanged delegate IID pins derivation and rejects wrong signatures" {
    const expected = abi.Guid.initString("d792e426-9f8e-544a-9a21-9836aabe896b");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&IID_ScrollViewerViewChangedEventHandler));
    const wrong_args = piid.fromSignature(
        "pinterface({9de1c535-6ae1-11e0-84e1-18a905bcc53f};cinterface(IInspectable))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong_args), std.mem.asBytes(&IID_ScrollViewerViewChangedEventHandler)));
    const wrong_ns = piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.ScrollViewerViewChangedEventArgs;{bf7bb85b-1d46-5004-a370-ecb626630588}))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong_ns), std.mem.asBytes(&IID_ScrollViewerViewChangedEventHandler)));
}

test "ScrollViewer.ViewChanged delegate QI: correct IID answered, wrong rejected (negative)" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var calls: u32 = 0;
    const dummy_invoke = struct {
        fn invoke(ctx: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) u32 {
            const p: *u32 = @ptrCast(@alignCast(ctx));
            p.* += 1;
            return 0;
        }
    }.invoke;
    const ctx = arena.allocator().create(EventCtx) catch unreachable;
    ctx.* = .{ .ref = .{ .ctx = &calls, .invoke = dummy_invoke } };

    const good = ScrollViewerViewChangedHandler.create(arena.allocator(), ctx) catch unreachable;
    var good_out: ?*anyopaque = null;
    const good_hr = good.vtbl.base.QueryInterface(@ptrCast(good), &IID_ScrollViewerViewChangedEventHandler, @ptrCast(&good_out));
    try std.testing.expect(abi.hrBits(good_hr) == abi.S_OK);
    try std.testing.expect(good_out != null);
    _ = good.vtbl.Invoke(@ptrCast(good), null, null);
    try std.testing.expectEqual(@as(u32, 1), calls);

    const WrongHandler = EventHandler(EventCtx, IID_RoutedEventHandler, onInvoke);
    const bad = WrongHandler.create(arena.allocator(), ctx) catch unreachable;
    var sentinel: u8 = 0;
    var bad_out: ?*anyopaque = &sentinel;
    const bad_hr = bad.vtbl.base.QueryInterface(@ptrCast(bad), &IID_ScrollViewerViewChangedEventHandler, @ptrCast(&bad_out));
    try std.testing.expect(abi.hrBits(bad_hr) == abi.E_NOINTERFACE);
    try std.testing.expect(bad_out == null);
}

comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_AnnotatedScrollBarDetailLabelRequestedEventHandler), &[_]u8{
        0x14, 0x96, 0xaf, 0x93, 0xab, 0x25, 0x81, 0x5b,
        0x92, 0xd0, 0x5b, 0xe7, 0xb6, 0xf8, 0xd1, 0x0d,
    })) @compileError("AnnotatedScrollBar.DetailLabelRequested delegate IID derivation mismatch");
}

test "AnnotatedScrollBar.DetailLabelRequested delegate IID pins derivation and rejects wrong signatures" {
    const expected = abi.Guid.initString("93af9614-25ab-5b81-92d0-5be7b6f8d10d");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&IID_AnnotatedScrollBarDetailLabelRequestedEventHandler));
    const wrong_args = piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.AnnotatedScrollBar;{0f4904a9-b6f9-5834-8d5d-59bc3b7b7ee2});rc(Microsoft.UI.Xaml.Controls.AnnotatedScrollBarDetailLabelRequestedEventArgs;{ffffffff-ffff-ffff-ffff-ffffffffffff}))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong_args), std.mem.asBytes(&IID_AnnotatedScrollBarDetailLabelRequestedEventHandler)));
    const wrong_ns = piid.fromSignature(
        "pinterface({9de1c535-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.AnnotatedScrollBar;{0f4904a9-b6f9-5834-8d5d-59bc3b7b7ee2});rc(Microsoft.UI.Xaml.Controls.AnnotatedScrollBarDetailLabelRequestedEventArgs;{43275b82-f594-590d-90ff-76fd219feaa8}))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong_ns), std.mem.asBytes(&IID_AnnotatedScrollBarDetailLabelRequestedEventHandler)));
}

pub const IID_ColorPickerColorChangedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.ColorPicker;{ae72b24b-f93f-5a19-8ce4-a18b73c3356d});rc(Microsoft.UI.Xaml.Controls.ColorChangedEventArgs;{148d57a2-b1cb-5f5d-b6b5-512805d71761}))",
);
const ColorPickerColorChangedHandler = EventHandler(EventCtx, IID_ColorPickerColorChangedEventHandler, onInvoke);

pub const IID_DatePickerDateChangedEventHandler = piid.fromSignature(
    "pinterface({9de1c535-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.DatePickerValueChangedEventArgs;{bd4e36ca-f6ab-57cf-84f0-75d024084f20}))",
);
const DatePickerDateChangedHandler = EventHandler(EventCtx, IID_DatePickerDateChangedEventHandler, onInvoke);
comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_DatePickerDateChangedEventHandler), &[_]u8{ 0xe0, 0x32, 0x49, 0x97, 0x3b, 0xea, 0x40, 0x56, 0x8d, 0xc7, 0x93, 0xe9, 0xaa, 0x64, 0xff, 0x7a }))
        @compileError("DatePicker DateChanged delegate IID derivation mismatch");
}

pub const IID_PopupClosedEventHandler = piid.fromSignature(
    "pinterface({9de1c535-6ae1-11e0-84e1-18a905bcc53f};cinterface(IInspectable))",
);
const PopupClosedHandler = EventHandler(EventCtx, IID_PopupClosedEventHandler, onInvoke);
comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_PopupClosedEventHandler), &[_]u8{
        0xf6, 0x98, 0x08, 0xc5, 0x36, 0xc5, 0x47, 0x5f,
        0x85, 0x83, 0x8b, 0x2c, 0x24, 0x38, 0xa1, 0x3b,
    })) @compileError("Popup.Closed delegate IID derivation mismatch");
}

test "#212 Popup.Closed delegate IID pins derivation and rejects a wrong signature" {
    const expected = abi.Guid.initString("c50898f6-c536-5f47-8583-8b2c2438a13b");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&IID_PopupClosedEventHandler));
    const wrong = piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};cinterface(IInspectable))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong), std.mem.asBytes(&IID_PopupClosedEventHandler)));
}

pub const IID_RadioButtonsSelectionChangedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.RadioButtons;{966daf80-ee85-5d90-b6b3-80bec9134673});rc(Microsoft.UI.Xaml.Controls.SelectionChangedEventArgs;{b6c18076-4b76-5416-ad29-e2dc20c46246}))",
);
const RadioButtonsSelectionChangedHandler = EventHandler(EventCtx, IID_RadioButtonsSelectionChangedEventHandler, onInvoke);

pub const IID_ContainerContentChangingEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.ListViewBase;{775c57ac-abce-5beb-8e34-3b8158aedd80});rc(Microsoft.UI.Xaml.Controls.ContainerContentChangingEventArgs;{f4c8c937-b070-53ce-a76c-074ee5750a71}))",
);
comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_ContainerContentChangingEventHandler), &[_]u8{ 0x51, 0xa1, 0xf1, 0xa6, 0x50, 0x7a, 0x54, 0x5f, 0x98, 0x8d, 0x97, 0xca, 0xd5, 0x57, 0xde, 0x3b }))
        @compileError("ContainerContentChanging delegate IID derivation mismatch");
}
const ContainerContentChangingHandler = EventHandler(EventCtx, IID_ContainerContentChangingEventHandler, onInvoke);
const ContainerContentChangingArgs = extern struct {
    base: abi.IInspectable_Vtbl,
    get_ItemContainer: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    get_InRecycleQueue: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
    get_ItemIndex: *const fn (*anyopaque, *u32) callconv(.winapi) abi.HRESULT,
    get_Item: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};
const CCCContext = struct {
    adapter: *WinUiAdapter,
    renderer: *cell_host_mod.CellRenderer,
};

pub const IID_SwipeItemInvokedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.SwipeItem;{5e8d4950-b826-510a-b309-77afcdc65b1f});rc(Microsoft.UI.Xaml.Controls.SwipeItemInvokedEventArgs;{7bf51c95-53a2-5a0d-bb32-2b4b1f7d2f20}))",
);
const SwipeItemInvokedHandler = EventHandler(EventCtx, IID_SwipeItemInvokedEventHandler, onInvoke);
comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_SwipeItemInvokedEventHandler), &[_]u8{
        0xbb, 0x21, 0xe6, 0xc8, 0xa7, 0xe0, 0xed, 0x52,
        0x9e, 0x0a, 0x29, 0xc7, 0xfa, 0x79, 0x1f, 0xf6,
    })) @compileError("SwipeItem.Invoked delegate IID derivation mismatch");
}

pub const IID_AccessKeyInvokedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.UIElement;{c3c01020-320c-5cf6-9d24-d396bbfa4d8b});rc(Microsoft.UI.Xaml.Input.AccessKeyInvokedEventArgs;{d00c11a4-f9fb-5707-9692-98b80bb8546d}))",
);
const AccessKeyInvokedHandler = EventHandler(EventCtx, IID_AccessKeyInvokedEventHandler, onInvoke);
comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_AccessKeyInvokedEventHandler), &[_]u8{
        0x6b, 0x90, 0xf3, 0x8b, 0xfe, 0x8d, 0x09, 0x57,
        0xac, 0x7e, 0x34, 0x0f, 0x67, 0x10, 0x4b, 0xca,
    })) @compileError("UIElement.AccessKeyInvoked delegate IID derivation mismatch");
}

pub const IID_AccessKeyDisplayRequestedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.UIElement;{c3c01020-320c-5cf6-9d24-d396bbfa4d8b});rc(Microsoft.UI.Xaml.Input.AccessKeyDisplayRequestedEventArgs;{c4ed84d8-2b27-59b1-9cf0-7f9164de58cb}))",
);
const AccessKeyDisplayRequestedHandler = EventHandler(EventCtx, IID_AccessKeyDisplayRequestedEventHandler, onInvoke);
comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_AccessKeyDisplayRequestedEventHandler), &[_]u8{
        0x11, 0x32, 0xf4, 0x1a, 0x69, 0x01, 0xe1, 0x57,
        0xaa, 0x0e, 0x40, 0x43, 0xec, 0x09, 0xde, 0xdd,
    })) @compileError("UIElement.AccessKeyDisplayRequested delegate IID derivation mismatch");
}

pub const IID_TsbIsCheckedChangedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.ToggleSplitButton;{5c0f247b-bd00-5509-88a8-b09007ae22b0});rc(Microsoft.UI.Xaml.Controls.ToggleSplitButtonIsCheckedChangedEventArgs;{6cab1e15-c017-5760-828b-dafc21d54eb2}))",
);
const TsbIsCheckedChangedHandler = EventHandler(EventCtx, IID_TsbIsCheckedChangedEventHandler, onInvoke);

pub const IID_IsTextTrimmedChangedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.TextBlock;{1ac8d84f-392c-5c7e-83f5-a53e3bf0abb0});rc(Microsoft.UI.Xaml.Controls.IsTextTrimmedChangedEventArgs;{3c709b2f-16ba-55d2-b6f6-dfc54a1ed021}))",
);
const IsTextTrimmedChangedHandler = EventHandler(EventCtx, IID_IsTextTrimmedChangedEventHandler, onInvoke);
comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_IsTextTrimmedChangedEventHandler), &[_]u8{
        0x00, 0xf9, 0x6b, 0x37, 0x70, 0xba, 0xb5, 0x54,
        0xab, 0xaf, 0x0d, 0xaf, 0x51, 0xf9, 0x9e, 0x60,
    })) @compileError("TextBlock.IsTextTrimmedChanged delegate IID derivation mismatch");
}

pub const IID_ItemsRepeaterElementPreparedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.ItemsRepeater;{9dabac84-fe81-53d1-a041-7a3befea505f});rc(Microsoft.UI.Xaml.Controls.ItemsRepeaterElementPreparedEventArgs;{612db572-c2e7-58fc-948a-b7dc0e1fc13a}))",
);
const ItemsRepeaterElementPreparedHandler = EventHandler(EventCtx, IID_ItemsRepeaterElementPreparedEventHandler, onInvoke);
comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_ItemsRepeaterElementPreparedEventHandler), &[_]u8{
        0xee, 0x14, 0xb9, 0xc2, 0xe0, 0xcb, 0xf4, 0x59,
        0x84, 0x1f, 0xeb, 0xa2, 0xdc, 0x7c, 0x67, 0xcd,
    })) @compileError("ItemsRepeater.ElementPrepared delegate IID derivation mismatch");
}

pub const IID_ItemsRepeaterElementClearingEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.ItemsRepeater;{9dabac84-fe81-53d1-a041-7a3befea505f});rc(Microsoft.UI.Xaml.Controls.ItemsRepeaterElementClearingEventArgs;{8f394a59-07c6-54ce-80d1-bb0b71daefa0}))",
);
const ItemsRepeaterElementClearingHandler = EventHandler(EventCtx, IID_ItemsRepeaterElementClearingEventHandler, onInvoke);
comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_ItemsRepeaterElementClearingEventHandler), &[_]u8{
        0x00, 0xf0, 0xdf, 0x2b, 0x97, 0x0d, 0x31, 0x53,
        0xae, 0x3f, 0xb3, 0x70, 0x06, 0x01, 0xd8, 0x7d,
    })) @compileError("ItemsRepeater.ElementClearing delegate IID derivation mismatch");
}

pub const IID_SplitClickEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.SplitButton;{f627202d-d2d7-5ff6-bb05-8c48eb6b1fc6});rc(Microsoft.UI.Xaml.Controls.SplitButtonClickEventArgs;{6af896c2-e65a-5998-9c82-2af8f3e0741f}))",
);
const SplitClickHandler = EventHandler(EventCtx, IID_SplitClickEventHandler, onInvoke);

pub const IID_NavBackRequestedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.NavigationView;{e77a4b36-3dd1-53d9-9f97-65dccaa74a5c});rc(Microsoft.UI.Xaml.Controls.NavigationViewBackRequestedEventArgs;{ae752207-bd1b-5afa-a872-e9bbaeea0ede}))",
);
pub const IID_TitleBackRequestedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.TitleBar;{c552714d-5d30-5a2b-9c7a-d68bea3dde8d});cinterface(IInspectable))",
);
const NavBackRequestedHandler = EventHandler(EventCtx, IID_NavBackRequestedEventHandler, onInvoke);
const TitleBackRequestedHandler = EventHandler(EventCtx, IID_TitleBackRequestedEventHandler, onInvoke);

comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_NavBackRequestedEventHandler), &[_]u8{ 0xd4, 0x9a, 0x25, 0xec, 0x6d, 0x68, 0x49, 0x57, 0xbb, 0x49, 0x40, 0xd4, 0xde, 0x4b, 0x3e, 0xe5 }))
        @compileError("NavigationView.BackRequested delegate IID derivation mismatch");
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_TitleBackRequestedEventHandler), &[_]u8{ 0xde, 0x74, 0x98, 0x57, 0x10, 0xe7, 0x24, 0x52, 0x92, 0x55, 0x8e, 0x62, 0xa0, 0xf7, 0xae, 0x42 }))
        @compileError("TitleBar.BackRequested delegate IID derivation mismatch");
}

pub const IID_PipsPagerSelectedIndexChangedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.PipsPager;{de7fc5d5-9446-5693-bbf3-fd7f943a567c});rc(Microsoft.UI.Xaml.Controls.PipsPagerSelectedIndexChangedEventArgs;{6c2ce4fc-bf52-5ca6-9da4-b0bd5b928d97}))",
);
const PipsPagerSelectedIndexChangedHandler = EventHandler(EventCtx, IID_PipsPagerSelectedIndexChangedEventHandler, onInvoke);
comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_PipsPagerSelectedIndexChangedEventHandler), &[_]u8{
        0xad, 0x17, 0x39, 0xf3, 0x13, 0x6d, 0x8f, 0x5f,
        0xb8, 0x39, 0x89, 0xcb, 0x49, 0x5b, 0xa2, 0xbe,
    })) @compileError("PipsPager.SelectedIndexChanged delegate IID derivation mismatch");
}

test "PipsPager.SelectedIndexChanged delegate IID pins derivation and rejects wrong args" {
    const expected = abi.Guid.initString("f33917ad-6d13-5f8f-b839-89cb495ba2be");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&IID_PipsPagerSelectedIndexChangedEventHandler));
    const wrong_args = piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.PipsPager;{de7fc5d5-9446-5693-bbf3-fd7f943a567c});rc(Microsoft.UI.Xaml.Controls.PipsPagerSelectedIndexChangedEventArgs;{ffffffff-ffff-ffff-ffff-ffffffffffff}))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong_args), std.mem.asBytes(&IID_PipsPagerSelectedIndexChangedEventHandler)));
}

pub const IID_BreadcrumbBarItemClickedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.BreadcrumbBar;{2e47b7d6-5fbd-54c7-b0b1-ceff4a19c744});rc(Microsoft.UI.Xaml.Controls.BreadcrumbBarItemClickedEventArgs;{1ceea503-365e-580d-bcd4-e9ad0248f6b5}))",
);
const BreadcrumbBarItemClickedHandler = EventHandler(EventCtx, IID_BreadcrumbBarItemClickedEventHandler, onInvoke);

pub const IID_TabViewAddTabButtonClickEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.TabView;{07b509e1-1d38-551b-95f4-4732b049f6a6});cinterface(IInspectable))",
);
const TabViewAddTabButtonClickHandler = EventHandler(EventCtx, IID_TabViewAddTabButtonClickEventHandler, onInvoke);

pub const IID_TabViewTabCloseRequestedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.TabView;{07b509e1-1d38-551b-95f4-4732b049f6a6});rc(Microsoft.UI.Xaml.Controls.TabViewTabCloseRequestedEventArgs;{d56ab9b2-e264-5c7e-a1cb-e41a16a6c6c6}))",
);
const TabViewTabCloseRequestedHandler = EventHandler(EventCtx, IID_TabViewTabCloseRequestedEventHandler, onInvoke);

pub const IID_NavigationViewSelectionChangedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.NavigationView;{e77a4b36-3dd1-53d9-9f97-65dccaa74a5c});rc(Microsoft.UI.Xaml.Controls.NavigationViewSelectionChangedEventArgs;{14a064a5-c79d-5f63-ac6e-1c313fe63566}))",
);
const NavigationViewSelectionChangedHandler = EventHandler(EventCtx, IID_NavigationViewSelectionChangedEventHandler, onInvoke);

pub const IID_BringIntoViewRequestedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.UIElement;{c3c01020-320c-5cf6-9d24-d396bbfa4d8b});rc(Microsoft.UI.Xaml.BringIntoViewRequestedEventArgs;{807de8f9-b1dc-5a63-8101-5ee966841a27}))",
);
const BringIntoViewRequestedHandler = EventHandler(EventCtx, IID_BringIntoViewRequestedEventHandler, onInvoke);

pub const IID_KeyboardAcceleratorInvokedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Input.KeyboardAccelerator;{6f8bf1e2-4e91-5cf9-a6be-4770caf3d770});rc(Microsoft.UI.Xaml.Input.KeyboardAcceleratorInvokedEventArgs;{62c9fdb0-b574-527d-97eb-5c7f674441e0}))",
);
const KeyboardAcceleratorInvokedHandler = EventHandler(EventCtx, IID_KeyboardAcceleratorInvokedEventHandler, onInvoke);

pub const IID_ContextRequestedEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.UIElement;{c3c01020-320c-5cf6-9d24-d396bbfa4d8b});rc(Microsoft.UI.Xaml.Input.ContextRequestedEventArgs;{bcedcb98-77b5-53c0-802e-fd52f3806e51}))",
);
comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_ContextRequestedEventHandler), &[_]u8{
        0x5c, 0x07, 0x81, 0x0c, 0xd9, 0x3b, 0x90, 0x5c,
        0xbd, 0x8a, 0x2a, 0x89, 0xbc, 0x15, 0x4f, 0x35,
    })) @compileError("UIElement.ContextRequested delegate IID derivation mismatch");
}

fn onContextRequested(ctx: *EventCtx, sender: ?*anyopaque, args: ?*anyopaque) void {
    if (args) |a| {
        const base = abi.ComPtr(abi.IInspectable_Vtbl).init(a, abi.currentThreadId());
        var raw: ?*anyopaque = null;
        const IID_args = abi.Guid.initString("bcedcb98-77b5-53c0-802e-fd52f3806e51");
        if (abi.check(base.vtbl.base.QueryInterface(base.ptr, &IID_args, @ptrCast(&raw)))) |_| {
            const ArgsVtbl = extern struct {
                base: abi.IInspectable_Vtbl,
                get_Handled: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
                put_Handled: *const fn (*anyopaque, bool) callconv(.winapi) abi.HRESULT,
                TryGetPosition: *const fn (*anyopaque, ?*anyopaque, *?gen.Point) callconv(.winapi) abi.HRESULT,
            };
            var ea = abi.ComPtr(ArgsVtbl).init(raw.?, abi.currentThreadId());
            defer ea.deinit();
            _ = ea.vtbl.put_Handled(ea.ptr, true);
        } else |_| {}
    }
    _ = ctx.ref.invoke(ctx.ref.ctx, sender, args);
}
const ContextRequestedHandler = EventHandler(EventCtx, IID_ContextRequestedEventHandler, onContextRequested);

test "W7: ContextRequested delegate IID rejects a wrong args specialization (negative case)" {
    const expected = abi.Guid.initString("0c81075c-3bd9-5c90-bd8a-2a89bc154f35");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&IID_ContextRequestedEventHandler));
    const wrong = piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.UIElement;{c3c01020-320c-5cf6-9d24-d396bbfa4d8b});rc(Microsoft.UI.Xaml.Input.RightTappedEventArgs;{00000000-0000-0000-0000-000000000000}))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong), std.mem.asBytes(&IID_ContextRequestedEventHandler)));
}

const IID_IKeyboardAccelerator = abi.Guid.initString("6f8bf1e2-4e91-5cf9-a6be-4770caf3d770");
const IKeyboardAccelerator_Vtbl = extern struct {
    base: abi.IInspectable_Vtbl,
    get_Key: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
    put_Key: *const fn (*anyopaque, i32) callconv(.winapi) abi.HRESULT,
    get_Modifiers: *const fn (*anyopaque, *i32) callconv(.winapi) abi.HRESULT,
    put_Modifiers: *const fn (*anyopaque, i32) callconv(.winapi) abi.HRESULT,
    get_IsEnabled: *const fn (*anyopaque, *bool) callconv(.winapi) abi.HRESULT,
    put_IsEnabled: *const fn (*anyopaque, bool) callconv(.winapi) abi.HRESULT,
    get_ScopeOwner: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    put_ScopeOwner: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    add_Invoked: *const fn (*anyopaque, ?*anyopaque, *gen.EventRegistrationToken) callconv(.winapi) abi.HRESULT,
    remove_Invoked: *const fn (*anyopaque, gen.EventRegistrationToken) callconv(.winapi) abi.HRESULT,
};

comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_BreadcrumbBarItemClickedEventHandler), &[_]u8{
        0x38, 0x3a, 0xb1, 0x6c, 0x12, 0xf8, 0x23, 0x51,
        0x9a, 0x9b, 0x55, 0xdf, 0x09, 0x45, 0x31, 0xef,
    })) @compileError("BreadcrumbBar.ItemClicked delegate IID derivation mismatch");
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_TabViewAddTabButtonClickEventHandler), &[_]u8{
        0x07, 0x69, 0xdf, 0x13, 0xb4, 0xbb, 0x16, 0x5f,
        0xbe, 0xac, 0x29, 0x38, 0xc1, 0x5e, 0x1d, 0x85,
    })) @compileError("TabView.AddTabButtonClick delegate IID derivation mismatch");
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_TabViewTabCloseRequestedEventHandler), &[_]u8{
        0x4b, 0x97, 0x93, 0x70, 0x00, 0x09, 0xae, 0x52,
        0xaf, 0xd8, 0x70, 0xe5, 0x62, 0x3f, 0x45, 0x95,
    })) @compileError("TabView.TabCloseRequested delegate IID derivation mismatch");
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_NavigationViewSelectionChangedEventHandler), &[_]u8{
        0x08, 0x50, 0x7a, 0xd9, 0xcc, 0xe3, 0xf4, 0x5e,
        0xac, 0x51, 0x96, 0xc6, 0x38, 0xd9, 0x61, 0xef,
    })) @compileError("NavigationView.SelectionChanged delegate IID derivation mismatch");
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_BringIntoViewRequestedEventHandler), &[_]u8{
        0xe3, 0x88, 0x95, 0x23, 0x3a, 0x45, 0x9a, 0x5e,
        0xbc, 0x37, 0xa0, 0x88, 0x03, 0xf5, 0x3f, 0x22,
    })) @compileError("BringIntoViewRequested delegate IID derivation mismatch");
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_KeyboardAcceleratorInvokedEventHandler), &[_]u8{
        0x6a, 0xce, 0xe5, 0x03, 0x2d, 0x5f, 0xd0, 0x59,
        0xb5, 0x73, 0x09, 0x89, 0xfe, 0x6a, 0xea, 0xd9,
    })) @compileError("KeyboardAccelerator.Invoked delegate IID derivation mismatch");
}

test "W3 navigation delegate IIDs pin the signature derivation and reject a wrong args" {
    const cases = [_]struct { got: abi.Guid, expected: []const u8, wrong: abi.Guid }{
        .{
            .got = IID_BreadcrumbBarItemClickedEventHandler,
            .expected = "6cb13a38-f812-5123-9a9b-55df094531ef",
            .wrong = piid.fromSignature("pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.BreadcrumbBar;{2e47b7d6-5fbd-54c7-b0b1-ceff4a19c744});rc(Microsoft.UI.Xaml.Controls.BreadcrumbBarItemClickedEventArgs;{ffffffff-ffff-ffff-ffff-ffffffffffff}))"),
        },
        .{
            .got = IID_TabViewAddTabButtonClickEventHandler,
            .expected = "13df6907-bbb4-5f16-beac-2938c15e1d85",
            .wrong = piid.fromSignature("pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.TabView;{07b509e1-1d38-551b-95f4-4732b049f6a6});cinterface(IUnknown))"),
        },
        .{
            .got = IID_TabViewTabCloseRequestedEventHandler,
            .expected = "7093974b-0900-52ae-afd8-70e5623f4595",
            .wrong = piid.fromSignature("pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.TabView;{07b509e1-1d38-551b-95f4-4732b049f6a6});rc(Microsoft.UI.Xaml.Controls.TabViewTabCloseRequestedEventArgs;{ffffffff-ffff-ffff-ffff-ffffffffffff}))"),
        },
        .{
            .got = IID_NavigationViewSelectionChangedEventHandler,
            .expected = "d97a5008-e3cc-5ef4-ac51-96c638d961ef",
            .wrong = piid.fromSignature("pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.NavigationView;{e77a4b36-3dd1-53d9-9f97-65dccaa74a5c});rc(Microsoft.UI.Xaml.Controls.NavigationViewSelectionChangedEventArgs;{ffffffff-ffff-ffff-ffff-ffffffffffff}))"),
        },
        .{
            .got = IID_BringIntoViewRequestedEventHandler,
            .expected = "239588e3-453a-5e9a-bc37-a08803f53f22",
            .wrong = piid.fromSignature("pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.UIElement;{c3c01020-320c-5cf6-9d24-d396bbfa4d8b});rc(Microsoft.UI.Xaml.BringIntoViewRequestedEventArgs;{ffffffff-ffff-ffff-ffff-ffffffffffff}))"),
        },
        .{
            .got = IID_KeyboardAcceleratorInvokedEventHandler,
            .expected = "03e5ce6a-5f2d-59d0-b573-0989fe6aead9",
            .wrong = piid.fromSignature("pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Input.KeyboardAccelerator;{6f8bf1e2-4e91-5cf9-a6be-4770caf3d770});rc(Microsoft.UI.Xaml.Input.KeyboardAcceleratorInvokedEventArgs;{ffffffff-ffff-ffff-ffff-ffffffffffff}))"),
        },
    };
    for (cases) |c| {
        const expected = abi.Guid.initString(c.expected);
        try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&c.got));
        try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&c.wrong), std.mem.asBytes(&c.got)));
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
    CreateInspectable: *const fn (*anyopaque, ?*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateGuid: *const fn (*anyopaque, abi.Guid, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateDateTime: *const fn (*anyopaque, gen.DateTime, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateTimeSpan: *const fn (*anyopaque, gen.TimeSpan, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreatePoint: *const fn (*anyopaque, gen.Point, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateSize: *const fn (*anyopaque, gen.Size, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    CreateRect: *const fn (*anyopaque, gen.Rect, *?*anyopaque) callconv(.winapi) abi.HRESULT,
};
const EventReg = struct {
    token: gen.EventRegistrationToken,
    handler: *anyopaque,
};

const AcceleratorReg = struct {
    tokens: [16]gen.EventRegistrationToken = undefined,
    count: usize = 0,
    handler: *anyopaque,
};

const EventKey = struct {
    id: ObjectId,
    event: EventId,
};

const RelativeRegistry = struct {
    pub const Kind = enum {
        right_of,
        left_of,
        below,
        align_horizontal_center_with,
        align_left_with,
        align_vertical_center_with,
    };

    pub const Record = struct {
        id: ObjectId,
        kind: Kind,
        name: []const u8,
        applied: ?ObjectId = null,
    };

    records: std.ArrayListUnmanaged(Record) = .empty,
    names: std.StringHashMapUnmanaged(ObjectId) = .empty,
    named: std.AutoHashMapUnmanaged(ObjectId, []const u8) = .empty,

    fn upsert(reg: *RelativeRegistry, a: std.mem.Allocator, id: ObjectId, kind: Kind, name: []const u8) !void {
        for (reg.records.items) |*r| {
            if (r.id == id and r.kind == kind) {
                if (!std.mem.eql(u8, r.name, name)) {
                    const dupe = try a.dupe(u8, name);
                    a.free(r.name);
                    r.name = dupe;
                }
                r.applied = null;
                return;
            }
        }
        try reg.records.append(a, .{ .id = id, .kind = kind, .name = try a.dupe(u8, name) });
    }

    fn setName(reg: *RelativeRegistry, a: std.mem.Allocator, id: ObjectId, name: []const u8) !void {
        if (name.len == 0) return;
        if (reg.named.get(id)) |old| {
            if (std.mem.eql(u8, old, name)) return;
            _ = reg.names.remove(old);
            a.free(old);
        }
        const dupe = try a.dupe(u8, name);
        errdefer a.free(dupe);
        if (try reg.names.fetchPut(a, dupe, id)) |old_kv| {
            _ = reg.named.remove(old_kv.value);
            a.free(old_kv.key);
        }
        try reg.named.put(a, id, dupe);
    }

    fn removeElement(reg: *RelativeRegistry, a: std.mem.Allocator, id: ObjectId) void {
        var i: usize = 0;
        while (i < reg.records.items.len) {
            if (reg.records.items[i].id == id) {
                a.free(reg.records.items[i].name);
                _ = reg.records.swapRemove(i);
            } else {
                i += 1;
            }
        }
        if (reg.named.fetchRemove(id)) |kv| {
            _ = reg.names.remove(kv.value);
            a.free(kv.value);
        }
    }

    fn resolve(reg: *const RelativeRegistry, name: []const u8) ?ObjectId {
        if (name.len == 0) return null;
        return reg.names.get(name);
    }

    fn deinit(reg: *RelativeRegistry, a: std.mem.Allocator) void {
        for (reg.records.items) |r| a.free(r.name);
        reg.records.deinit(a);
        var it = reg.names.iterator();
        while (it.next()) |e| a.free(e.key_ptr.*);
        reg.names.deinit(a);
        reg.named.deinit(a);
    }
};

const ElementRefRegistry = struct {
    const Record = struct {
        id: ObjectId,
        desc_index: usize,
        prop_slot: usize,
        name: []const u8,
        applied: ?ObjectId = null,
    };

    records: std.ArrayListUnmanaged(Record) = .empty,

    fn upsert(reg: *ElementRefRegistry, a: std.mem.Allocator, id: ObjectId, desc_index: usize, prop_slot: usize, name: []const u8) !void {
        for (reg.records.items) |*r| {
            if (r.id == id and r.desc_index == desc_index and r.prop_slot == prop_slot) {
                if (!std.mem.eql(u8, r.name, name)) {
                    const dupe = try a.dupe(u8, name);
                    a.free(r.name);
                    r.name = dupe;
                }
                r.applied = null;
                return;
            }
        }
        try reg.records.append(a, .{ .id = id, .desc_index = desc_index, .prop_slot = prop_slot, .name = try a.dupe(u8, name) });
    }

    fn removeElement(reg: *ElementRefRegistry, a: std.mem.Allocator, id: ObjectId) void {
        var i: usize = 0;
        while (i < reg.records.items.len) {
            if (reg.records.items[i].id == id) {
                a.free(reg.records.items[i].name);
                _ = reg.records.swapRemove(i);
            } else {
                i += 1;
            }
        }
    }

    fn deinit(reg: *ElementRefRegistry, a: std.mem.Allocator) void {
        for (reg.records.items) |r| a.free(r.name);
        reg.records.deinit(a);
    }
};

const ScrollControllerRegistry = struct {
    pub const Applied = struct {
        bar: ObjectId,
        view: ObjectId,
    };
    pub const Record = struct {
        id: ObjectId,
        bar_name: []const u8,
        scroll_view_name: []const u8,
        direction: ir.ScrollControllerLink.Direction,
        applied: ?Applied = null,
    };

    records: std.ArrayListUnmanaged(Record) = .empty,

    fn upsert(reg: *ScrollControllerRegistry, a: std.mem.Allocator, id: ObjectId, link: ir.ScrollControllerLink) !void {
        for (reg.records.items) |*r| {
            if (r.id == id) {
                if (!std.mem.eql(u8, r.bar_name, link.bar_name)) {
                    const dupe = try a.dupe(u8, link.bar_name);
                    a.free(r.bar_name);
                    r.bar_name = dupe;
                }
                if (!std.mem.eql(u8, r.scroll_view_name, link.scroll_view_name)) {
                    const dupe = try a.dupe(u8, link.scroll_view_name);
                    a.free(r.scroll_view_name);
                    r.scroll_view_name = dupe;
                }
                r.direction = link.direction;
                r.applied = null;
                return;
            }
        }
        try reg.records.append(a, .{
            .id = id,
            .bar_name = try a.dupe(u8, link.bar_name),
            .scroll_view_name = try a.dupe(u8, link.scroll_view_name),
            .direction = link.direction,
        });
    }

    fn removeElement(reg: *ScrollControllerRegistry, a: std.mem.Allocator, id: ObjectId) void {
        var i: usize = 0;
        while (i < reg.records.items.len) {
            if (reg.records.items[i].id == id) {
                a.free(reg.records.items[i].bar_name);
                a.free(reg.records.items[i].scroll_view_name);
                _ = reg.records.swapRemove(i);
            } else {
                i += 1;
            }
        }
    }

    fn deinit(reg: *ScrollControllerRegistry, a: std.mem.Allocator) void {
        for (reg.records.items) |r| {
            a.free(r.bar_name);
            a.free(r.scroll_view_name);
        }
        reg.records.deinit(a);
    }
};

const OverflowLinkRegistry = struct {
    pub const Record = struct {
        id: ObjectId,
        target: *ir.RefSlot,
        applied: ?*anyopaque = null,
    };

    records: std.ArrayListUnmanaged(Record) = .empty,

    fn upsert(reg: *OverflowLinkRegistry, a: std.mem.Allocator, id: ObjectId, target: *ir.RefSlot) !void {
        for (reg.records.items) |*r| {
            if (r.id == id) {
                if (r.target != target) {
                    r.target = target;
                    r.applied = null;
                }
                return;
            }
        }
        try reg.records.append(a, .{ .id = id, .target = target });
    }

    fn removeElement(reg: *OverflowLinkRegistry, a: std.mem.Allocator, id: ObjectId) void {
        var i: usize = 0;
        while (i < reg.records.items.len) {
            if (reg.records.items[i].id == id) {
                _ = reg.records.swapRemove(i);
            } else {
                i += 1;
            }
        }
        _ = a;
    }

    fn deinit(reg: *OverflowLinkRegistry, a: std.mem.Allocator) void {
        reg.records.deinit(a);
    }
};

fn dupGroupedItems(a: std.mem.Allocator, src: ?ir.GroupedItems) !?ir.GroupedItems {
    const g = src orelse return null;
    const groups = try a.alloc(ir.GroupedItems.Group, g.groups.len);
    var built: usize = 0;
    errdefer {
        for (groups[0..built]) |grp| freeGroupEntry(a, grp);
        a.free(groups);
    }
    for (g.groups, 0..) |grp, i| {
        const key = try a.dupe(u8, grp.key);
        errdefer a.free(key);
        const items = try a.alloc([]const u8, grp.items.len);
        var n: usize = 0;
        errdefer {
            for (items[0..n]) |it| a.free(it);
            a.free(items);
        }
        for (grp.items, 0..) |it, j| {
            items[j] = try a.dupe(u8, it);
            n += 1;
        }
        groups[i] = .{ .key = key, .items = items };
        built += 1;
    }
    return .{ .groups = groups };
}

fn freeGroupEntry(a: std.mem.Allocator, grp: ir.GroupedItems.Group) void {
    for (grp.items) |it| a.free(it);
    a.free(grp.items);
    a.free(grp.key);
}

fn freeGroupedItems(a: std.mem.Allocator, src: ?ir.GroupedItems) void {
    const g = src orelse return;
    for (g.groups) |grp| freeGroupEntry(a, grp);
    a.free(g.groups);
}

const SemanticZoomLinkRegistry = struct {
    pub const Applied = struct { zoomed_in: *anyopaque, zoomed_out: *anyopaque };
    pub const Record = struct {
        id: ObjectId,
        zoomed_in: *ir.RefSlot,
        zoomed_out: *ir.RefSlot,
        zoomed_in_groups: ?ir.GroupedItems = null,
        zoomed_out_groups: ?ir.GroupedItems = null,
        groups_hash: u64 = std.math.maxInt(u64),
        applied: ?Applied = null,
        groups_applied: ?u64 = null,
        group_warned: bool = false,
    };

    records: std.ArrayListUnmanaged(Record) = .empty,

    fn upsert(reg: *SemanticZoomLinkRegistry, a: std.mem.Allocator, id: ObjectId, views: ir.SemanticZoomViews) !void {
        const gh = ir.hashSemanticZoomGroups(views);
        for (reg.records.items) |*r| {
            if (r.id == id) {
                if (r.zoomed_in != views.zoomed_in or r.zoomed_out != views.zoomed_out) {
                    r.zoomed_in = views.zoomed_in;
                    r.zoomed_out = views.zoomed_out;
                    r.applied = null;
                    r.groups_applied = null;
                }
                if (r.groups_hash != gh) {
                    freeGroupedItems(a, r.zoomed_in_groups);
                    freeGroupedItems(a, r.zoomed_out_groups);
                    r.zoomed_in_groups = null;
                    r.zoomed_out_groups = null;
                    r.groups_hash = 0;
                    const in_copy = try dupGroupedItems(a, views.zoomed_in_groups);
                    errdefer freeGroupedItems(a, in_copy);
                    const out_copy = try dupGroupedItems(a, views.zoomed_out_groups);
                    r.zoomed_in_groups = in_copy;
                    r.zoomed_out_groups = out_copy;
                    r.groups_hash = gh;
                    r.groups_applied = null;
                    r.group_warned = false;
                }
                return;
            }
        }
        const in_copy = try dupGroupedItems(a, views.zoomed_in_groups);
        errdefer freeGroupedItems(a, in_copy);
        const out_copy = try dupGroupedItems(a, views.zoomed_out_groups);
        errdefer freeGroupedItems(a, out_copy);
        try reg.records.append(a, .{
            .id = id,
            .zoomed_in = views.zoomed_in,
            .zoomed_out = views.zoomed_out,
            .zoomed_in_groups = in_copy,
            .zoomed_out_groups = out_copy,
            .groups_hash = gh,
        });
    }

    fn removeElement(reg: *SemanticZoomLinkRegistry, a: std.mem.Allocator, id: ObjectId) void {
        var i: usize = 0;
        while (i < reg.records.items.len) {
            if (reg.records.items[i].id == id) {
                freeGroupedItems(a, reg.records.items[i].zoomed_in_groups);
                freeGroupedItems(a, reg.records.items[i].zoomed_out_groups);
                _ = reg.records.swapRemove(i);
            } else i += 1;
        }
    }

    fn deinit(reg: *SemanticZoomLinkRegistry, a: std.mem.Allocator) void {
        for (reg.records.items) |r| {
            freeGroupedItems(a, r.zoomed_in_groups);
            freeGroupedItems(a, r.zoomed_out_groups);
        }
        reg.records.deinit(a);
    }
};

fn freePayloadSlice(a: std.mem.Allocator, slice: []const ir.CellPayload) void {
    for (slice) |p| {
        for (p.fields) |f| {
            switch (f.value) {
                .text => |s| a.free(s),
                else => {},
            }
            a.free(f.name);
        }
        a.free(p.fields);
    }
    a.free(slice);
}

fn deepCopyPayloads(a: std.mem.Allocator, src: []const ir.CellPayload) ![]const ir.CellPayload {
    const out = try a.alloc(ir.CellPayload, src.len);
    errdefer a.free(out);
    for (src, 0..) |p, i| {
        const fields = try a.alloc(ir.CellField, p.fields.len);
        for (p.fields, 0..) |f, j| {
            const name = try a.dupe(u8, f.name);
            const val: ir.CellFieldValue = switch (f.value) {
                .text => |s| .{ .text = try a.dupe(u8, s) },
                .number => |n| .{ .number = n },
                .flag => |b| .{ .flag = b },
            };
            fields[j] = .{ .name = name, .value = val };
        }
        out[i] = .{ .tag = p.tag, .fields = fields };
    }
    return out;
}

const FormatterSpec = struct { increment: f64, integer_digits: i32, fraction_digits: i32 };

const ItemsViewLayoutKind = enum { stack, uniform_grid, lined_flow };
const ItemsViewLayoutEntry = struct {
    obj: *anyopaque,
    kind: ItemsViewLayoutKind,
};
fn parseFormatterSpec(spec: []const u8) ?FormatterSpec {
    var it = std.mem.splitScalar(u8, spec, ',');
    const inc_s = std.mem.trim(u8, it.next() orelse "", " \t");
    const int_s = std.mem.trim(u8, it.next() orelse "", " \t");
    const frac_s = std.mem.trim(u8, it.next() orelse "", " \t");
    if (it.next() != null) return null;
    const increment = std.fmt.parseFloat(f64, inc_s) catch return null;
    const integer_digits = std.fmt.parseInt(i32, int_s, 10) catch return null;
    const fraction_digits = std.fmt.parseInt(i32, frac_s, 10) catch return null;
    return .{ .increment = increment, .integer_digits = integer_digits, .fraction_digits = fraction_digits };
}

test "NumberFormatter spec parses the official 0.25/1/2 sample" {
    const s = parseFormatterSpec("0.25,1,2").?;
    try std.testing.expectApproxEqAbs(@as(f64, 0.25), s.increment, 0.0001);
    try std.testing.expectEqual(@as(i32, 1), s.integer_digits);
    try std.testing.expectEqual(@as(i32, 2), s.fraction_digits);
}

test "TextHighlighter bridge is linked" {
    const f = text_highlighter.apply;
    try std.testing.expect(@intFromPtr(&f) != 0);
}

test "RichEditBox RTF bridge is linked" {
    const f = rich_edit_rtf.createMemoryStream;
    try std.testing.expect(@intFromPtr(&f) != 0);
}

test "RichEditBox formatting bridge FormatEffect is linked and i32-valued" {
    try std.testing.expectEqual(@as(i32, 2), rich_edit_format.FormatEffect.true_);
    try std.testing.expectEqual(@as(i32, 1), rich_edit_format.FormatEffect.false_);
}

test "NumberFormatter spec rejects malformed input (negative channel)" {
    try std.testing.expect(parseFormatterSpec("") == null);
    try std.testing.expect(parseFormatterSpec("0.25,1") == null);
    try std.testing.expect(parseFormatterSpec("0.25,1,2,extra") == null);
    try std.testing.expect(parseFormatterSpec("nope,1,2") == null);
    try std.testing.expect(parseFormatterSpec("0.25,x,2") == null);
    try std.testing.expect(parseFormatterSpec("0.25,1,y") == null);
}

const CommandItemState = struct {
    allocator: std.mem.Allocator,
    id: ObjectId,
    obj: *anyopaque,
    is_flyout: bool,
    specs: []ir.MenuItemSpec,
    ready: bool = false,
    written: bool = false,
    ready_token: ?gen.EventRegistrationToken = null,
    ready_registered: bool = false,
    alive: bool = true,
    ready_ctx: ?*CommandReadyCtx = null,

    fn deinit(self: *CommandItemState) void {
        command_bar_items.freeCopy(self.allocator, self.specs);
    }
};

pub const IID_FlyoutOpeningEventHandler = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};cinterface(IInspectable);cinterface(IInspectable))",
);
comptime {
    if (!std.mem.eql(u8, std.mem.asBytes(&IID_FlyoutOpeningEventHandler), &[_]u8{
        0xe2, 0x5c, 0xe6, 0xc7, 0xd5, 0xfa, 0x3b, 0x5e,
        0x9c, 0x58, 0x18, 0x6c, 0xa8, 0xc1, 0xdd, 0x57,
    })) @compileError("IFlyoutBase.Opening delegate IID derivation mismatch");
}

const CommandReadyCtx = struct {
    adapter: *WinUiAdapter,
    id: ObjectId,
    state: *CommandItemState,
};

fn onCommandReady(c: *CommandReadyCtx, _: ?*anyopaque, _: ?*anyopaque) void {
    if (!c.state.alive) return;
    const current = c.adapter.command_item_states.get(c.id) orelse return;
    if (current != c.state) return;
    c.state.ready = true;
}
const CommandReadyHandler = EventHandler(CommandReadyCtx, IID_RoutedEventHandler, onCommandReady);
const CommandOpeningHandler = EventHandler(CommandReadyCtx, IID_FlyoutOpeningEventHandler, onCommandReady);
const FlyoutOpeningHandler = EventHandler(EventCtx, IID_FlyoutOpeningEventHandler, onInvoke);

const ShareMenuState = struct {
    adapter: *WinUiAdapter,
    which: []const u8 = "?",
    added: bool = false,
};

const ShareHookState = struct {
    adapter: *WinUiAdapter,
    obj: *anyopaque,
    alive: bool = true,
    registered: bool = false,
    token: ?gen.EventRegistrationToken = null,
};

fn onShareLoaded(st: *ShareHookState, _: ?*anyopaque, _: ?*anyopaque) void {
    if (!st.alive) return;
    st.adapter.attachRichEditShareMenu(st.obj) catch |e| {
        log.err("rich-edit-share: attach on Loaded failed: {s}\n", .{@errorName(e)});
    };
    if (st.registered) {
        if (WinUiAdapter.queryInterface(st.obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl)) |got| {
            var fe = got;
            defer fe.deinit();
            _ = fe.vtbl.remove_Loaded(fe.ptr, st.token.?);
        } else |_| {}
        st.registered = false;
        st.token = null;
    }
}

const ShareLoadedHandler = EventHandler(ShareHookState, IID_RoutedEventHandler, onShareLoaded);

fn createShareAppBarItem(self: *WinUiAdapter) !*anyopaque {
    var cid = try hstring.HString.initUtf8(self.allocator, gen.class_id_StandardUICommand);
    defer cid.deinit();
    var fac_raw: *anyopaque = undefined;
    const hr_fac = core.RoGetActivationFactory(cid.handle, &gen.IID_IStandardUICommandFactory, &fac_raw);
    try abi.check(hr_fac);
    var fac = abi.ComPtr(gen.IStandardUICommandFactory_Vtbl).init(fac_raw, abi.currentThreadId());
    defer fac.deinit();
    var inner: ?*anyopaque = null;
    var cmd_raw: ?*anyopaque = null;
    const hr_inst = fac.vtbl.CreateInstanceWithKind(fac.ptr, gen.StandardUICommandKind.Share, null, @ptrCast(&inner), &cmd_raw);
    try abi.check(hr_inst);
    const cmd = cmd_raw orelse return error.StandardShareCommandMissing;
    defer {
        var unk = abi.ComPtr(abi.IUnknown_Vtbl).init(cmd, abi.currentThreadId());
        _ = unk.vtbl.Release(cmd);
    }
    var ic = WinUiAdapter.queryInterface(cmd, &gen.IID_ICommand, gen.ICommand_Vtbl) catch |e| {
        log.err("rich-edit-share: QI ICommand failed: {s}\n", .{@errorName(e)});
        return e;
    };
    defer ic.deinit();

    const item = try generated.create(self.allocator, generated.Desc.app_bar_button);
    errdefer {
        var unk = abi.ComPtr(abi.IUnknown_Vtbl).init(item, abi.currentThreadId());
        _ = unk.vtbl.Release(item);
    }
    var bb = WinUiAdapter.queryInterface(item, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl) catch |e| {
        log.err("rich-edit-share: QI IButtonBase failed: {s}\n", .{@errorName(e)});
        return e;
    };
    defer bb.deinit();
    try abi.check(bb.vtbl.put_Command(bb.ptr, ic.ptr));
    return item;
}

fn onBuiltInFlyoutOpening(s: *ShareMenuState, sender: ?*anyopaque, _: ?*anyopaque) void {
    const raw = sender orelse return;
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(raw, abi.currentThreadId());
    var fly_raw: *anyopaque = undefined;
    abi.check(base.vtbl.base.QueryInterface(base.ptr, &gen.IID_ICommandBarFlyout, &fly_raw)) catch return;
    var fly = abi.ComPtr(gen.ICommandBarFlyout_Vtbl).init(fly_raw, abi.currentThreadId());
    defer fly.deinit();
    if (s.added) return;
    var prim_raw: ?*anyopaque = null;
    abi.check(fly.vtbl.get_PrimaryCommands(fly.ptr, &prim_raw)) catch return;
    const prim = prim_raw orelse return;

    // PrimaryCommands is IObservableVector<ICommandBarElement>. Its raw pointer
    // carries the observable vector's vtable, where slot 13 is NOT Append.
    // QI to the concrete IVector<ICommandBarElement> identity first (same as
    // C++/WinRT's require_one<IObservableVector, IVector>). Use the generated
    // named IID — never hand-write a PIID signature string (interface args are
    // bare {guid}; a stray rc() yields a valid-looking but wrong IID).
    var vec = WinUiAdapter.requireInterface(
        prim,
        &gen.IID_IVector_Microsoft_UI_Xaml_Controls_ICommandBarElement,
        collections.IVector_Vtbl,
        "IVector<ICommandBarElement> (PrimaryCommands)",
    ) catch return;
    defer vec.deinit();

    const item = createShareAppBarItem(s.adapter) catch |e| {
        log.err("rich-edit-share: createShareAppBarItem failed: {s}\n", .{@errorName(e)});
        return;
    };
    defer {
        var unk = abi.ComPtr(abi.IUnknown_Vtbl).init(item, abi.currentThreadId());
        _ = unk.vtbl.Release(item);
    }
    var elem = WinUiAdapter.queryInterface(item, &gen.IID_ICommandBarElement, gen.ICommandBarElement_Vtbl) catch return;
    defer elem.deinit();
    abi.check(vec.vtbl.Append(vec.ptr, elem.ptr)) catch |e| {
        log.err("rich-edit-share: Append failed: {s}\n", .{@errorName(e)});
        return;
    };
    s.added = true;
}

const BuiltInFlyoutOpeningHandler = EventHandler(ShareMenuState, IID_FlyoutOpeningEventHandler, onBuiltInFlyoutOpening);

const DeferredOpenState = struct {
    adapter: *WinUiAdapter,
    id: ObjectId,
    obj: *anyopaque,
    wanted: bool,
    loaded: bool = false,
    alive: bool = true,
    registered: bool = false,
    token: ?gen.EventRegistrationToken = null,
    handler: ?*anyopaque = null,
};

fn onDeferredOpenLoaded(st: *DeferredOpenState, sender: ?*anyopaque, _: ?*anyopaque) void {
    if (!st.alive) return;
    const current = st.adapter.deferred_opens.get(st.id) orelse return;
    if (current != st) return;
    st.loaded = true;
    const want = st.wanted;
    // One-shot: unsubscribe so a later Loaded (re-key/reload) can't re-arm a stale open.
    if (st.registered) {
        if (WinUiAdapter.queryInterface(st.obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl)) |got| {
            var fe = got;
            defer fe.deinit();
            if (st.token) |tok| _ = fe.vtbl.remove_Loaded(fe.ptr, tok);
        } else |_| {}
        st.registered = false;
        st.token = null;
    }
    _ = st.adapter.deferred_opens.fetchRemove(st.id);
    if (want) st.adapter.writeTeachingTipOpen(sender orelse st.obj, true);
}

const DeferredOpenHandler = EventHandler(DeferredOpenState, IID_RoutedEventHandler, onDeferredOpenLoaded);

const WebView2InitState = struct {
    adapter: *WinUiAdapter,
    id: ObjectId,
    obj: *anyopaque,
    loaded: bool = false,
    alive: bool = true,
    registered: bool = false,
    token: ?gen.EventRegistrationToken = null,
    handler: ?*anyopaque = null,
    ensured: bool = false,
    action: ?*anyopaque = null,
    source: ?[]u8 = null,
    source_written: bool = false,
    core_ready: bool = false,
    core_init_token: ?gen.EventRegistrationToken = null,
    core_init_handler: ?*anyopaque = null,
};

fn onWebView2Loaded(st: *WebView2InitState, sender: ?*anyopaque, _: ?*anyopaque) void {
    if (!st.alive) return;
    const current = st.adapter.webview2_inits.get(st.id) orelse return;
    if (current != st) return;
    st.loaded = true;
    st.adapter.ensureWebView2Core(st, sender orelse st.obj);
}

const WebView2LoadedHandler = EventHandler(WebView2InitState, IID_RoutedEventHandler, onWebView2Loaded);

pub const IID_WebView2CoreInitialized = piid.fromSignature(
    "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.WebView2;{2b2c76c2-997c-5069-a8f0-9b84cd7e624b});rc(Microsoft.UI.Xaml.Controls.CoreWebView2InitializedEventArgs;{ee59d277-8b2e-57ab-8631-91d27b12ebd9}))",
);

fn onWebView2CoreInitialized(st: *WebView2InitState, sender: ?*anyopaque, _: ?*anyopaque) void {
    if (!st.alive) return;
    const current = st.adapter.webview2_inits.get(st.id) orelse return;
    if (current != st) return;
    st.core_ready = true;
    st.adapter.flushWebView2Source(st, sender orelse st.obj);
}

const WebView2CoreInitializedHandler = EventHandler(WebView2InitState, IID_WebView2CoreInitialized, onWebView2CoreInitialized);

test "W7: IFlyoutBase.Opening delegate IID rejects a wrong specialization (negative case)" {
    const expected = abi.Guid.initString("c7e65ce2-fad5-5e3b-9c58-186ca8c1dd57");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&IID_FlyoutOpeningEventHandler));
    const wrong = piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};cinterface(IInspectable);rc(Microsoft.UI.Xaml.UIElement;{c3c01020-320c-5cf6-9d24-d396bbfa4d8b}))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong), std.mem.asBytes(&IID_FlyoutOpeningEventHandler)));
}

fn geometryChildrenTargetOk(desc_name: []const u8, prop_slot: usize, value: ir.Value) bool {
    return switch (value) {
        .geometry_group => std.mem.eql(u8, desc_name, "Path") and prop_slot == 0,
        .geometry_children => std.mem.eql(u8, desc_name, "GeometryGroup") and prop_slot == 1,
        else => true,
    };
}

test "#271 negative: geometry child Values are rejected on non-geometry targets" {
    const kids = &[_]ir.GeometryChild{.{ .rect = .{ 0, 0, 1, 1 } }};
    try std.testing.expect(geometryChildrenTargetOk("Path", 0, .{ .geometry_group = kids }));
    try std.testing.expect(geometryChildrenTargetOk("GeometryGroup", 1, .{ .geometry_children = kids }));
    try std.testing.expect(!geometryChildrenTargetOk("Path", 1, .{ .geometry_group = kids }));
    try std.testing.expect(!geometryChildrenTargetOk("Button", 1, .{ .geometry_children = kids }));
    try std.testing.expect(!geometryChildrenTargetOk("Path", 0, .{ .geometry_children = kids }));
    try std.testing.expect(!geometryChildrenTargetOk("GeometryGroup", 1, .{ .geometry_group = kids }));
    try std.testing.expect(geometryChildrenTargetOk("Button", 0, .{ .text = "x" }));
}

fn navAreaKey(id: ObjectId, slot: usize) u64 {
    return (@as(u64, id) << 8) | @as(u64, @intCast(slot & 0xff));
}

fn navPathHash(parent: u64, key: []const u8) u64 {
    return std.hash.Wyhash.hash(parent, key);
}

fn navChildAreaKey(id: ObjectId, parent_path: u64) u64 {
    return (@as(u64, id) << 32) | (parent_path & 0xffff_ffff);
}

test "#279 navAreaKey separates NavigationView menu/footer on the same object" {
    try std.testing.expect(navAreaKey(7, 12) != navAreaKey(7, 14));
    try std.testing.expect(navAreaKey(7, 12) != navAreaKey(8, 12));
    try std.testing.expectEqual(navAreaKey(7, 12), navAreaKey(7, 12 + 256));
}

test "nav child host keys are stable per parent and scoped to their object" {
    const menu = navAreaKey(7, 12);
    const media = navPathHash(menu, "media");
    const controls = navPathHash(menu, "controls");
    try std.testing.expectEqual(navChildAreaKey(7, media), navChildAreaKey(7, media));
    try std.testing.expect(navChildAreaKey(7, media) != navChildAreaKey(7, controls));
    try std.testing.expect(navChildAreaKey(7, media) != navChildAreaKey(8, media));
    try std.testing.expect(navPathHash(media, "image") != navPathHash(controls, "image"));
    try std.testing.expectEqual(@as(ObjectId, 7), @as(ObjectId, @truncate(navChildAreaKey(7, media) >> 32)));
}

const VirtualRowState = struct {
    allocator: std.mem.Allocator,
    keys: std.ArrayListUnmanaged([]const u8) = .empty,
    texts: std.ArrayListUnmanaged([]const u8) = .empty,
    key_to_index: std.StringHashMap(usize),

    fn init(allocator: std.mem.Allocator) VirtualRowState {
        return .{ .allocator = allocator, .key_to_index = std.StringHashMap(usize).init(allocator) };
    }
    fn deinit(self: *VirtualRowState) void {
        for (self.keys.items) |k| self.allocator.free(k);
        for (self.texts.items) |t| self.allocator.free(t);
        self.keys.deinit(self.allocator);
        self.texts.deinit(self.allocator);
        self.key_to_index.deinit();
    }
    fn findIndex(self: *const VirtualRowState, key: []const u8) ?usize {
        return self.key_to_index.get(key);
    }
    fn replaceAll(self: *VirtualRowState, keys: []const []const u8, texts: []const []const u8) !void {
        const a = self.allocator;
        var new_keys: std.ArrayListUnmanaged([]const u8) = .empty;
        var new_texts: std.ArrayListUnmanaged([]const u8) = .empty;
        var new_map = std.StringHashMap(usize).init(a);
        var committed = false;
        defer if (!committed) {
            for (new_keys.items) |k| a.free(k);
            new_keys.deinit(a);
            for (new_texts.items) |t| a.free(t);
            new_texts.deinit(a);
            new_map.deinit();
        };
        try new_keys.ensureTotalCapacity(a, keys.len);
        try new_texts.ensureTotalCapacity(a, texts.len);
        for (keys) |k| try new_keys.append(a, try a.dupe(u8, k));
        for (texts) |t| try new_texts.append(a, try a.dupe(u8, t));
        for (new_keys.items, 0..) |k, i| try new_map.put(k, i);

        for (self.keys.items) |k| a.free(k);
        for (self.texts.items) |t| a.free(t);
        self.keys.deinit(a);
        self.texts.deinit(a);
        self.key_to_index.deinit();
        self.keys = new_keys;
        self.texts = new_texts;
        self.key_to_index = new_map;
        committed = true;
    }
};

const VirtualHostCtx = struct {
    renderer: *cell_host_mod.CellRenderer,
    state: *VirtualRowState,
    allocator: std.mem.Allocator,
    inner_acquire: *const fn (*anyopaque, i32, []const u8, []const u8, ?*anyopaque) anyerror!*anyopaque,
    inner_release: *const fn (*anyopaque, *anyopaque) void,
    inner_free: *const fn (*anyopaque) void,

    fn resolve(ctx: *anyopaque, key: []const u8, fallback: i32) i32 {
        const c: *VirtualHostCtx = @ptrCast(@alignCast(ctx));
        if (key.len != 0) {
            if (c.state.findIndex(key)) |idx| return @intCast(idx);
        }
        return fallback;
    }
    fn acquire(ctx: *anyopaque, index: i32, key: []const u8, text: []const u8, recycled: ?*anyopaque) anyerror!*anyopaque {
        const c: *VirtualHostCtx = @ptrCast(@alignCast(ctx));
        return c.inner_acquire(c.renderer, index, key, text, recycled);
    }
    fn release(ctx: *anyopaque, element: *anyopaque) void {
        const c: *VirtualHostCtx = @ptrCast(@alignCast(ctx));
        c.inner_release(c.renderer, element);
    }
    fn free(ctx: *anyopaque) void {
        const c: *VirtualHostCtx = @ptrCast(@alignCast(ctx));
        c.inner_free(c.renderer);
        c.allocator.destroy(c);
    }
};

test "#85 VirtualRowState + rowLookup resolve a cached key to its live index" {
    const a = std.testing.allocator;
    var state = VirtualRowState.init(a);
    defer state.deinit();
    try state.replaceAll(&.{ "a", "b" }, &.{ "A", "B" });
    try std.testing.expectEqual(@as(usize, 1), state.findIndex("b").?);

    var row = WinUiAdapter.rowLookup(@ptrCast(&state), .{ .index = 1, .key = "b", .text = "stale" }).?;
    try std.testing.expectEqual(@as(i32, 1), row.index);
    try std.testing.expectEqualStrings("B", row.text);

    try state.replaceAll(&.{ "b", "a" }, &.{ "B", "A" });
    row = WinUiAdapter.rowLookup(@ptrCast(&state), .{ .index = 1, .key = "b", .text = "B" }).?;
    try std.testing.expectEqual(@as(i32, 0), row.index);
    try std.testing.expectEqualStrings("B", row.text);

    try std.testing.expect(WinUiAdapter.rowLookup(@ptrCast(&state), .{ .index = 0, .key = "gone", .text = "" }) == null);

    row = WinUiAdapter.rowLookup(@ptrCast(&state), .{ .index = 1, .key = "", .text = "" }).?;
    try std.testing.expectEqual(@as(i32, 1), row.index);
    try std.testing.expectEqualStrings("A", row.text);
}

fn contentKeys(aa: std.mem.Allocator, items: []const []const u8) ![]const []const u8 {
    const out = try aa.alloc([]const u8, items.len);
    var seen: std.StringHashMapUnmanaged(usize) = .empty;
    for (items, 0..) |item, i| {
        const gop = try seen.getOrPut(aa, item);
        if (!gop.found_existing) gop.value_ptr.* = 0;
        const n = gop.value_ptr.*;
        gop.value_ptr.* = n + 1;
        out[i] = try std.fmt.allocPrint(aa, "{s}\x1f{d}", .{ item, n });
    }
    return out;
}

fn virtualKeys(aa: std.mem.Allocator, items: []const []const u8, keys: ?ir.KeyedItems) ![]const []const u8 {
    if (keys) |k| return k.keys;
    return contentKeys(aa, items);
}

test "content keys keep row identity across a middle deletion" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const aa = arena.allocator();
    const old = [_][]const u8{ "one", "two", "three" };
    const new = [_][]const u8{ "one", "three" };
    const old_keys = try contentKeys(aa, &old);
    const new_keys = try contentKeys(aa, &new);
    const result = try keyed_diff.diff(std.testing.allocator, old_keys, new_keys);
    switch (result) {
        .edits => |edits| {
            defer std.testing.allocator.free(edits);
            try std.testing.expectEqual(@as(usize, 1), edits.len);
            switch (edits[0]) {
                .remove_at => |idx| try std.testing.expectEqual(@as(usize, 1), idx),
                else => return error.UnexpectedEdit,
            }
        },
        .reset => return error.UnexpectedReset,
    }
}

test "content keys disambiguate duplicate rows" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const items = [_][]const u8{ "a", "a", "b" };
    const keys = try contentKeys(arena.allocator(), &items);
    try std.testing.expectEqualStrings("a\x1f0", keys[0]);
    try std.testing.expectEqualStrings("a\x1f1", keys[1]);
    try std.testing.expectEqualStrings("b\x1f0", keys[2]);
}

pub const WinUiAdapter = struct {
    allocator: std.mem.Allocator,
    objects: std.AutoHashMap(ObjectId, *anyopaque),
    child_parent: std.AutoHashMap(ObjectId, ObjectId),
    events: std.AutoHashMap(EventKey, EventReg),
    deferred_opens: std.AutoHashMap(ObjectId, *DeferredOpenState),
    webview2_inits: std.AutoHashMap(ObjectId, *WebView2InitState),
    accel_events: std.AutoHashMap(EventKey, AcceleratorReg),
    kinds: std.AutoHashMap(ObjectId, ObjectKind),
    generated_desc: std.AutoHashMap(ObjectId, usize),
    rb_items_updating: bool = false,
    font_families: std.StringHashMap(*anyopaque),
    brush_sites: std.AutoHashMap(ObjectId, BrushSite),
    style_cache: std.StringHashMap(*anyopaque),
    applied_style: std.AutoHashMap(ObjectId, *anyopaque),
    warned_style_keys: std.StringHashMap(void),
    item_sources: std.AutoHashMap(ObjectId, *string_vector.StringVector),
    observable_sources: std.AutoHashMap(ObjectId, *observable_vector.ObservableVector),
    commands: std.ArrayListUnmanaged(*anyopaque) = .empty,
    drag_region_changed: std.ArrayListUnmanaged(ObjectId) = .empty,
    command_objects: std.AutoHashMap(ObjectId, command_object.Command),
    retired_item_sources: std.ArrayListUnmanaged(*string_vector.StringVector) = .empty,
    retired_observable_sources: std.ArrayListUnmanaged(*observable_vector.ObservableVector) = .empty,
    virtual_sources: std.AutoHashMap(ObjectId, *observable_vector.ObservableVector),
    retired_virtual_sources: std.ArrayListUnmanaged(*observable_vector.ObservableVector) = .empty,
    virtual_rows: std.AutoHashMap(ObjectId, *VirtualRowState),
    retired_virtual_rows: std.ArrayListUnmanaged(*VirtualRowState) = .empty,
    repeater_factories: std.AutoHashMap(ObjectId, *element_factory.ElementFactory),
    list_view_channels: std.AutoHashMap(ObjectId, list_view_cells.Channel),
    group_header_channels: std.AutoHashMap(ObjectId, list_view_group_headers.Channel),
    tree_channels: std.AutoHashMap(ObjectId, tree_view_cells.Channel),
    items_host_channels: std.AutoHashMap(ObjectId, items_host.Channel),
    nav_tab_hosts: std.AutoHashMap(ObjectId, nav_item_host.NavItemHostSet),
    nav_content_hosts: std.AutoHashMap(u64, nav_item_host.NavItemHostSet),
    nav_child_hosts: std.AutoHashMap(u64, nav_item_host.NavItemHostSet),
    menu_item_states: std.AutoHashMap(ObjectId, menu_items.MenuItemsState),
    share_menu_states: std.ArrayListUnmanaged(*ShareMenuState) = .empty,
    share_hook_states: std.ArrayListUnmanaged(*ShareHookState) = .empty,
    share_hooked_flyouts: std.AutoHashMap(usize, void) = undefined,
    command_item_states: std.AutoHashMap(ObjectId, *CommandItemState),
    retired_command_states: std.ArrayList(*CommandItemState),
    declarative_commands: std.AutoHashMap(ObjectId, void),
    tab_strip_hosts: std.AutoHashMap(ObjectId, tab_strip_host.TabStripSlotSet),
    cell_renderers: std.AutoHashMap(ObjectId, *cell_host_mod.CellRenderer),
    cell_builders: std.AutoHashMap(ObjectId, ir.CellBuildRef),
    cell_payload_views: std.AutoHashMap(ObjectId, *ir.PayloadView),
    retired_payload_slices: std.ArrayListUnmanaged([]const ir.CellPayload),
    itemsview_layout_set: std.AutoHashMap(ObjectId, void),
    itemsview_layouts: std.AutoHashMap(ObjectId, ItemsViewLayoutEntry),
    itemsrepeater_layout_set: std.AutoHashMap(ObjectId, void),
    relative_relations: RelativeRegistry,
    element_refs: ElementRefRegistry,
    scroll_controller_links: ScrollControllerRegistry,
    overflow_links: OverflowLinkRegistry,
    semantic_zoom_links: SemanticZoomLinkRegistry,
    next_id: ObjectId,

    const BrushSite = struct {
        props: std.ArrayListUnmanaged(BrushProp) = .empty,
        path_data: ?[]const u8 = null,
        points_data: ?[]const u8 = null,

        fn deinit(self: *BrushSite, a: std.mem.Allocator) void {
            for (self.props.items) |p| {
                if (p.key) |k| a.free(k);
                if (p.xaml_literal) |x| a.free(x);
            }
            if (self.path_data) |d| a.free(d);
            if (self.points_data) |d| a.free(d);
            self.props.deinit(a);
        }
    };

    const BrushProp = struct {
        prop: PropertyId,
        slot: ?usize = null,
        key: ?[]const u8 = null,
        argb: u32 = 0,
        xaml_literal: ?[]const u8 = null,
    };

    pub fn init(allocator: std.mem.Allocator) WinUiAdapter {
        return .{
            .allocator = allocator,
            .objects = std.AutoHashMap(ObjectId, *anyopaque).init(allocator),
            .child_parent = std.AutoHashMap(ObjectId, ObjectId).init(allocator),
            .events = std.AutoHashMap(EventKey, EventReg).init(allocator),
            .deferred_opens = std.AutoHashMap(ObjectId, *DeferredOpenState).init(allocator),
            .webview2_inits = std.AutoHashMap(ObjectId, *WebView2InitState).init(allocator),
            .accel_events = std.AutoHashMap(EventKey, AcceleratorReg).init(allocator),
            .kinds = std.AutoHashMap(ObjectId, ObjectKind).init(allocator),
            .generated_desc = std.AutoHashMap(ObjectId, usize).init(allocator),
            .font_families = std.StringHashMap(*anyopaque).init(allocator),
            .brush_sites = std.AutoHashMap(ObjectId, BrushSite).init(allocator),
            .style_cache = std.StringHashMap(*anyopaque).init(allocator),
            .applied_style = std.AutoHashMap(ObjectId, *anyopaque).init(allocator),
            .warned_style_keys = std.StringHashMap(void).init(allocator),
            .item_sources = std.AutoHashMap(ObjectId, *string_vector.StringVector).init(allocator),
            .observable_sources = std.AutoHashMap(ObjectId, *observable_vector.ObservableVector).init(allocator),
            .virtual_sources = std.AutoHashMap(ObjectId, *observable_vector.ObservableVector).init(allocator),
            .virtual_rows = std.AutoHashMap(ObjectId, *VirtualRowState).init(allocator),
            .repeater_factories = std.AutoHashMap(ObjectId, *element_factory.ElementFactory).init(allocator),
            .list_view_channels = std.AutoHashMap(ObjectId, list_view_cells.Channel).init(allocator),
            .group_header_channels = std.AutoHashMap(ObjectId, list_view_group_headers.Channel).init(allocator),
            .tree_channels = std.AutoHashMap(ObjectId, tree_view_cells.Channel).init(allocator),
            .items_host_channels = std.AutoHashMap(ObjectId, items_host.Channel).init(allocator),
            .nav_tab_hosts = std.AutoHashMap(ObjectId, nav_item_host.NavItemHostSet).init(allocator),
            .nav_content_hosts = std.AutoHashMap(u64, nav_item_host.NavItemHostSet).init(allocator),
            .nav_child_hosts = std.AutoHashMap(u64, nav_item_host.NavItemHostSet).init(allocator),
            .menu_item_states = std.AutoHashMap(ObjectId, menu_items.MenuItemsState).init(allocator),
            .command_item_states = std.AutoHashMap(ObjectId, *CommandItemState).init(allocator),
            .share_hooked_flyouts = std.AutoHashMap(usize, void).init(allocator),
            .retired_command_states = std.ArrayList(*CommandItemState).empty,
            .declarative_commands = std.AutoHashMap(ObjectId, void).init(allocator),
            .command_objects = std.AutoHashMap(ObjectId, command_object.Command).init(allocator),
            .tab_strip_hosts = std.AutoHashMap(ObjectId, tab_strip_host.TabStripSlotSet).init(allocator),
            .cell_renderers = std.AutoHashMap(ObjectId, *cell_host_mod.CellRenderer).init(allocator),
            .cell_builders = std.AutoHashMap(ObjectId, ir.CellBuildRef).init(allocator),
            .cell_payload_views = std.AutoHashMap(ObjectId, *ir.PayloadView).init(allocator),
            .retired_payload_slices = .empty,
            .itemsview_layout_set = std.AutoHashMap(ObjectId, void).init(allocator),
            .itemsview_layouts = std.AutoHashMap(ObjectId, ItemsViewLayoutEntry).init(allocator),
            .itemsrepeater_layout_set = std.AutoHashMap(ObjectId, void).init(allocator),
            .relative_relations = .{},
            .element_refs = .{},
            .scroll_controller_links = .{},
            .overflow_links = .{},
            .semantic_zoom_links = .{},
            .next_id = 1,
        };
    }

    pub fn allocId(self: *WinUiAdapter) ObjectId {
        const id = self.next_id;
        self.next_id += 1;
        return id;
    }

    pub fn deinit(self: *WinUiAdapter) void {
        self.objects.deinit();
        self.child_parent.deinit();
        self.events.deinit();
        {
            var it = self.webview2_inits.iterator();
            while (it.next()) |e| {
                const st = e.value_ptr.*;
                st.alive = false;
                if (st.action) |a| comRelease(a);
                if (st.source) |src| self.allocator.free(src);
                if (st.core_init_handler) |h| {
                    var unk = abi.ComPtr(abi.IUnknown_Vtbl).init(h, abi.currentThreadId());
                    _ = unk.vtbl.Release(h);
                }
                if (st.handler) |h| {
                    var unk = abi.ComPtr(abi.IUnknown_Vtbl).init(h, abi.currentThreadId());
                    _ = unk.vtbl.Release(h);
                }
                self.allocator.destroy(st);
            }
            self.webview2_inits.deinit();
        }
        self.deferred_opens.deinit();
        for (self.share_hook_states.items) |st| {
            st.alive = false;
            if (st.registered) {
                if (WinUiAdapter.queryInterface(st.obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl)) |got| {
                    var fe = got;
                    defer fe.deinit();
                    _ = fe.vtbl.remove_Loaded(fe.ptr, st.token.?);
                } else |_| {}
            }
            self.allocator.destroy(st);
        }
        self.share_hook_states.deinit(self.allocator);
        for (self.share_menu_states.items) |st| self.allocator.destroy(st);
        self.share_menu_states.deinit(self.allocator);
        self.share_hooked_flyouts.deinit();
        self.accel_events.deinit();
        self.kinds.deinit();
        self.generated_desc.deinit();
        {
            var it = self.item_sources.iterator();
            while (it.next()) |e| comRelease(e.value_ptr.*.asIVector());
            self.item_sources.deinit();
        }
        for (self.retired_item_sources.items) |vec| comRelease(vec.asIVector());
        self.retired_item_sources.deinit(self.allocator);
        {
            var it = self.observable_sources.iterator();
            while (it.next()) |e| comRelease(e.value_ptr.*.asIObservableVector());
            self.observable_sources.deinit();
            for (self.retired_observable_sources.items) |vec| comRelease(vec.asIObservableVector());
            self.retired_observable_sources.deinit(self.allocator);
        }
        {
            var it = self.repeater_factories.iterator();
            while (it.next()) |e| comRelease(e.value_ptr.*.asIElementFactory());
            self.repeater_factories.deinit();
        }
        self.cell_renderers.deinit();
        {
            var vit = self.virtual_rows.iterator();
            while (vit.next()) |e| {
                e.value_ptr.*.deinit();
                self.allocator.destroy(e.value_ptr.*);
            }
            self.virtual_rows.deinit();
            for (self.retired_virtual_rows.items) |state| {
                state.deinit();
                self.allocator.destroy(state);
            }
            self.retired_virtual_rows.deinit(self.allocator);
            var vsit = self.virtual_sources.iterator();
            while (vsit.next()) |e| comRelease(e.value_ptr.*.asIObservableVector());
            self.virtual_sources.deinit();
            for (self.retired_virtual_sources.items) |vec| comRelease(vec.asIObservableVector());
            self.retired_virtual_sources.deinit(self.allocator);
        }
        {
            var it = self.list_view_channels.iterator();
            while (it.next()) |e| e.value_ptr.deinit();
            self.list_view_channels.deinit();
        }
        {
            var it = self.group_header_channels.iterator();
            while (it.next()) |e| e.value_ptr.deinit();
            self.group_header_channels.deinit();
        }
        {
            var it = self.tree_channels.iterator();
            while (it.next()) |e| e.value_ptr.deinit();
            self.tree_channels.deinit();
        }
        {
            var it = self.items_host_channels.iterator();
            while (it.next()) |e| e.value_ptr.deinit();
            self.items_host_channels.deinit();
        }
        {
            var it = self.nav_tab_hosts.iterator();
            while (it.next()) |e| e.value_ptr.deinit();
            self.nav_tab_hosts.deinit();
        }
        {
            var it = self.nav_content_hosts.iterator();
            while (it.next()) |e| e.value_ptr.deinit();
            self.nav_content_hosts.deinit();
        }
        {
            var it = self.nav_child_hosts.iterator();
            while (it.next()) |e| e.value_ptr.deinit();
            self.nav_child_hosts.deinit();
        }
        {
            var it = self.menu_item_states.iterator();
            while (it.next()) |e| e.value_ptr.deinit();
            self.menu_item_states.deinit();
        }
        {
            var it = self.command_item_states.iterator();
            while (it.next()) |e| {
                const st = e.value_ptr.*;
                st.alive = false;
                self.unregisterCommandReady(st);
                self.destroyCommandState(st);
            }
            self.command_item_states.deinit();
            for (self.retired_command_states.items) |st| self.destroyCommandState(st);
            self.retired_command_states.deinit(self.allocator);
            self.declarative_commands.deinit();
            self.drag_region_changed.deinit(self.allocator);
        }
        {
            var it3 = self.command_objects.iterator();
            while (it3.next()) |e| e.value_ptr.deinit(self.allocator);
            self.command_objects.deinit();
        }
        {
            var it = self.tab_strip_hosts.iterator();
            while (it.next()) |e| e.value_ptr.deinit();
            self.tab_strip_hosts.deinit();
        }
        self.cell_builders.deinit();
        {
            var it = self.itemsview_layouts.iterator();
            while (it.next()) |e| comRelease(e.value_ptr.obj);
            self.itemsview_layouts.deinit();
        }
        self.itemsview_layout_set.deinit();
        self.itemsrepeater_layout_set.deinit();
        var fit = self.font_families.iterator();
        while (fit.next()) |e| self.allocator.free(e.key_ptr.*);
        self.font_families.deinit();
        var bit = self.brush_sites.iterator();
        while (bit.next()) |e| e.value_ptr.deinit(self.allocator);
        self.brush_sites.deinit();
        var sit = self.style_cache.iterator();
        while (sit.next()) |e| self.allocator.free(e.key_ptr.*);
        self.style_cache.deinit();
        self.applied_style.deinit();
        var wit = self.warned_style_keys.iterator();
        while (wit.next()) |e| self.allocator.free(e.key_ptr.*);
        self.warned_style_keys.deinit();
        self.relative_relations.deinit(self.allocator);
        self.element_refs.deinit(self.allocator);
        self.scroll_controller_links.deinit(self.allocator);
        self.overflow_links.deinit(self.allocator);
        self.semantic_zoom_links.deinit(self.allocator);
        {
            var pit = self.cell_payload_views.iterator();
            while (pit.next()) |e| {
                freePayloadSlice(self.allocator, e.value_ptr.*.items);
                self.allocator.destroy(e.value_ptr.*);
            }
            self.cell_payload_views.deinit();
            for (self.retired_payload_slices.items) |s| freePayloadSlice(self.allocator, s);
            self.retired_payload_slices.deinit(self.allocator);
        }
    }

    fn comRelease(ptr: *anyopaque) void {
        const slot: *const *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(ptr));
        const unknown: *const abi.IUnknown_Vtbl = @ptrCast(slot.*);
        _ = unknown.Release(ptr);
    }

    pub fn asAdapter(self: *WinUiAdapter) MutationAdapter {
        return MutationAdapter.init(self, &adapter_vtbl);
    }

    const adapter_vtbl: MutationAdapter.Vtbl = .{ .apply = applyThunk };

    fn applyThunk(ptr: *anyopaque, mutations: []const Mutation) !void {
        const self: *WinUiAdapter = @ptrCast(@alignCast(ptr));
        return self.apply(mutations);
    }

    fn createdId(m: Mutation) ?ObjectId {
        return switch (m) {
            .create => |c| c.id,
            else => null,
        };
    }

    fn referencesId(m: Mutation, id: ObjectId) bool {
        return switch (m) {
            .create => false,
            .set_prop => |p| p.id == id,
            .set_relation => |r| r.id == id or (if (r.child) |c| c == id else false),
            .insert_child => |c| c.parent == id or c.child == id,
            .remove_child => |c| c.parent == id or c.child == id,
            .add_event => |e| e.id == id,
            .focus => false,
            .image_command => false,
            .remove_event => |e| e.id == id,
            .destroy => |d| d.id == id,
        };
    }

    fn applyTolerant(
        allocator: std.mem.Allocator,
        mutations: []const Mutation,
        ctx: *anyopaque,
        one: *const fn (*anyopaque, Mutation) anyerror!void,
    ) !void {
        var first_error: ?anyerror = null;
        var missing = std.AutoHashMap(ObjectId, void).init(allocator);
        defer missing.deinit();
        for (mutations) |m| {
            var poisoned = false;
            var it = missing.iterator();
            while (it.next()) |e| {
                if (referencesId(m, e.key_ptr.*)) {
                    poisoned = true;
                    break;
                }
            }
            if (poisoned) continue;

            one(ctx, m) catch |e| {
                if (first_error == null) first_error = e;
                if (createdId(m)) |id| try missing.put(id, {});
            };
        }
        if (first_error) |e| return e;
    }

    pub fn apply(self: *WinUiAdapter, mutations: []const Mutation) !void {
        const err = applyTolerant(self.allocator, mutations, self, struct {
            fn one(ctx: *anyopaque, m: Mutation) anyerror!void {
                const adapter: *WinUiAdapter = @ptrCast(@alignCast(ctx));
                adapter.applyOne(m) catch |e| {
                    var tag: []const u8 = "?";
                    var id: ir.ObjectId = 0;
                    switch (m) {
                        .create => |c| {
                            tag = "create";
                            id = c.id;
                        },
                        .set_prop => |p| {
                            tag = "set_prop";
                            id = p.id;
                        },
                        .set_relation => |r| {
                            tag = "set_relation";
                            id = r.id;
                        },
                        .insert_child => |c| {
                            tag = "insert_child";
                            id = c.parent;
                        },
                        .remove_child => |c| {
                            tag = "remove_child";
                            id = c.parent;
                        },
                        .add_event => |ev| {
                            tag = "add_event";
                            id = ev.id;
                        },
                        .focus => {
                            tag = "focus";
                        },
                        .image_command => {
                            tag = "image_command";
                        },
                        .remove_event => |ev| {
                            tag = "remove_event";
                            id = ev.id;
                        },
                        .destroy => |d| {
                            tag = "destroy";
                            id = d.id;
                        },
                    }
                    const kind: ObjectKind = adapter.kinds.get(id) orelse .text_block;
                    std.debug.print("adapter: mutation .{s} on {s} (id={d}) failed: {s}\n", .{
                        tag, @tagName(kind), id, @errorName(e),
                    });
                    return e;
                };
            }
        }.one);
        self.flushRelativeRelations();
        self.flushElementRefs();
        self.flushScrollControllerLinks();
        self.flushOverflowLinks();
        self.flushSemanticZoomLinks();
        self.flushTitleBarDragRegions();
        return err;
    }

    fn applyOne(self: *WinUiAdapter, m: Mutation) !void {
        switch (m) {
            .create => |c| try self.create(c.id, c.kind, c.ref, c.xaml, c.class_name, c.descriptor, c.command_specs),
            .set_prop => |p| try self.setProp(p.id, p.prop, p.value, p.gen_slot),
            .set_relation => |r| try self.setRelation(r.id, r.rel, r.child, r.gen_slot),
            .insert_child => |c| try self.insertChild(c.parent, c.index, c.child),
            .remove_child => |c| try self.removeChild(c.parent, c.child),
            .add_event => |ev| try self.addEventListener(ev.id, ev.event, ev.handler),
            .focus => |f| try self.focus(f.ref, f.state),
            .image_command => |c| try self.imageCommand(c.ref, c.action),
            .remove_event => |ev| try self.removeEventListener(ev.id, ev.event),
            .destroy => |d| try self.destroy(d.id, d.ref),
        }
    }

    pub fn get(self: *WinUiAdapter, id: ObjectId) !*anyopaque {
        return self.objects.get(id) orelse error.MissingObject;
    }

    fn focus(self: *WinUiAdapter, ref: *ir.RefSlot, state: ir.FocusState) !void {
        _ = self;
        const obj = ref.obj orelse return;
        var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
        defer iface.deinit();
        var got: bool = false;
        try abi.check(iface.vtbl.Focus(iface.ptr, @backingInt(state), &got));
    }

    fn imageCommand(self: *WinUiAdapter, ref: *ir.RefSlot, action: ir.ImageCommand) !void {
        _ = self;
        const obj = ref.obj orelse return;
        var bitmap = (try queryImageBitmap(obj)) orelse return;
        defer bitmap.deinit();
        switch (action) {
            .play => abi.check(bitmap.vtbl.Play(bitmap.ptr)) catch return,
            .stop => abi.check(bitmap.vtbl.Stop(bitmap.ptr)) catch return,
        }
    }

    pub fn adoptRootObject(self: *WinUiAdapter, id: ObjectId, kind: ObjectKind, obj: *anyopaque, descriptor: ?usize) !void {
        try self.objects.put(id, obj);
        try self.kinds.put(id, kind);
        if (kind == .generated) {
            if (descriptor == null) return error.GeneratedDescriptorMissing;
            try self.generated_desc.put(id, descriptor.?);
        }
    }

    fn create(self: *WinUiAdapter, id: ObjectId, kind: ObjectKind, ref_slot: ?*ir.RefSlot, xaml: []const u8, class_name: []const u8, descriptor: ?usize, command_specs: ?[]const ir.MenuItemSpec) !void {
        if (self.objects.contains(id)) {
            if (ref_slot) |r| r.obj = self.objects.get(id);
            return;
        }
        const a = self.allocator;
        const obj = switch (kind) {
            .text_block => try activateInstance(a, gen.class_id_TextBlock),
            .button => try activateComposable(a, gen.class_id_Button, &gen.IID_IButtonFactory, gen.IButtonFactory_Vtbl),
            .text_box => try activateComposable(a, gen.class_id_TextBox, &gen.IID_ITextBoxFactory, gen.ITextBoxFactory_Vtbl),
            .check_box => try activateComposable(a, gen.class_id_CheckBox, &gen.IID_ICheckBoxFactory, gen.ICheckBoxFactory_Vtbl),
            .toggle_switch => try activateInstance(a, gen.class_id_ToggleSwitch),
            .radio_button => try activateComposable(a, gen.class_id_RadioButton, &gen.IID_IRadioButtonFactory, gen.IRadioButtonFactory_Vtbl),
            .slider => try activateComposable(a, gen.class_id_Slider, &gen.IID_ISliderFactory, gen.ISliderFactory_Vtbl),
            .grid => try activateComposable(a, gen.class_id_Grid, &gen.IID_IGridFactory, gen.IGridFactory_Vtbl),
            .row_definition => try activateInstance(a, gen.class_id_RowDefinition),
            .column_definition => try activateInstance(a, gen.class_id_ColumnDefinition),
            .scroll_viewer => try activateInstance(a, gen.class_id_ScrollViewer),
            .combo_box => try activateComposable(a, gen.class_id_ComboBox, &gen.IID_IComboBoxFactory, gen.IComboBoxFactory_Vtbl),
            .image => try activateInstance(a, gen.class_id_Image),
            .items_repeater => try activateComposable(a, gen.class_id_ItemsRepeater, &gen.IID_IItemsRepeaterFactory, gen.IItemsRepeaterFactory_Vtbl),
            .list_view => try activateComposable(a, gen.class_id_ListView, &gen.IID_IListViewFactory, gen.IListViewFactory_Vtbl),
            .foreign => blk: {
                var loaded: *anyopaque = undefined;
                if (class_name.len != 0) {
                    loaded = try activateInstance(a, class_name);
                } else {
                    if (xaml.len == 0) return error.ForeignXamlEmpty;
                    loaded = try self.loadStyleXaml(xaml);
                }
                defer comRelease(loaded);
                const ui = try queryInterface(loaded, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                break :blk @as(*anyopaque, @ptrCast(ui.ptr));
            },
            .generated => blk_gen: {
                const desc_index = descriptor orelse return error.GeneratedDescriptorMissing;
                const dname = generated.descriptor(desc_index).name;
                if (command_specs) |specs| {
                    if (command_bar_items.isCommandTarget(dname)) {
                        const is_flyout = std.mem.eql(u8, dname, "CommandBarFlyout");
                        const markup = try command_bar_items.buildCommandBarXaml(a, specs, is_flyout);
                        defer a.free(markup);
                        const loaded = try self.loadStyleXaml(markup);
                        self.wireCommandClicks(loaded, specs, is_flyout) catch |e| {
                            std.debug.print("adapter: #285 command click wiring soft-failed: {s}\n", .{@errorName(e)});
                        };
                        try self.declarative_commands.put(id, {});
                        break :blk_gen loaded;
                    }
                }
                break :blk_gen try generated.create(a, desc_index);
            },
            .component => unreachable,
        };
        try self.objects.put(id, obj);
        try self.kinds.put(id, kind);
        if (kind == .generated) {
            if (descriptor == null) return error.GeneratedDescriptorMissing;
            try self.generated_desc.put(id, descriptor.?);
            if (std.mem.eql(u8, generated.descriptor(descriptor.?).name, "WebView2")) {
                self.ensureWebView2Init(id, obj) catch |e| {
                    std.debug.print("adapter: WebView2 deferred-init setup failed: {s}\n", .{@errorName(e)});
                };
            }
        }
        if (ref_slot) |r| r.obj = obj;
    }

    fn themeTargetType(self: *WinUiAdapter, id: ObjectId, kind: ObjectKind) []const u8 {
        return switch (kind) {
            .text_block => "TextBlock",
            .button => "Button",
            .text_box => "TextBox",
            .check_box => "CheckBox",
            .toggle_switch => "ToggleSwitch",
            .radio_button => "RadioButton",
            .slider => "Slider",
            .grid => "Grid",
            .row_definition, .column_definition => unreachable,
            .scroll_viewer => "ScrollViewer",
            .combo_box => "ComboBox",
            .image => "Image",
            .items_repeater => "ItemsRepeater",
            .list_view => "ListView",
            .foreign => "",
            .generated => {
                const idx = self.generated_desc.get(id) orelse return "";
                return generated.themeTargetType(idx);
            },
            .component => unreachable,
        };
    }

    fn styleTargetNeedsControlsPrefix(name: ?[]const u8) bool {
        const n = name orelse return false;
        const prefixed = [_][]const u8{
            "SwipeControl", "InfoBadge",      "TitleBar",    "SelectorBar", "TabView",
            "RadioButtons", "DropDownButton", "ColorPicker", "MenuBar",
        };
        for (prefixed) |p| if (std.mem.eql(u8, n, p)) return true;
        return false;
    }

    fn generatedName(self: *WinUiAdapter, id: ObjectId) ?[]const u8 {
        const idx = self.generated_desc.get(id) orelse return null;
        return generated.descriptor(idx).name;
    }

    fn genNameIn(name: ?[]const u8, names: []const []const u8) bool {
        const n = name orelse return false;
        for (names) |cand| {
            if (std.mem.eql(u8, n, cand)) return true;
        }
        return false;
    }

    fn genStyleDps(self: *WinUiAdapter, id: ObjectId) desc_mod.StyleDps {
        const idx = self.generated_desc.get(id) orelse return .{};
        return generated.descriptor(idx).style_dps;
    }

    fn defaultStyleKey(self: *WinUiAdapter, id: ObjectId, kind: ObjectKind) ?[]const u8 {
        return switch (kind) {
            .text_block,
            .grid,
            .image,
            .items_repeater,
            .row_definition,
            .column_definition,
            => null,
            .button => "DefaultButtonStyle",
            .text_box => "DefaultTextBoxStyle",
            .check_box => "DefaultCheckBoxStyle",
            .toggle_switch => "DefaultToggleSwitchStyle",
            .radio_button => "DefaultRadioButtonStyle",
            .slider => "DefaultSliderStyle",
            .scroll_viewer => "DefaultScrollViewerStyle",
            .combo_box => "DefaultComboBoxStyle",
            .list_view => null,
            .generated => {
                const idx = self.generated_desc.get(id) orelse return null;
                return generated.descriptor(idx).default_style_key;
            },
            else => null,
        };
    }

    fn themeSetterName(self: *WinUiAdapter, id: ObjectId, kind: ObjectKind, prop: PropertyId) ?[]const u8 {
        const sd = if (kind == .generated) self.genStyleDps(id) else null;
        return switch (prop) {
            .background => switch (kind) {
                .text_block => null,
                .generated => if (sd.?.background) "Background" else null,
                else => "Background",
            },
            .foreground => switch (kind) {
                .generated => if (sd.?.foreground) "Foreground" else null,
                else => "Foreground",
            },
            .pane_background => switch (kind) {
                .generated => if (genNameIn(self.generatedName(id), &.{"SplitView"})) "PaneBackground" else null,
                else => null,
            },
            .fill => if (sd != null and sd.?.fill) "Fill" else null,
            .stroke => if (sd != null and sd.?.stroke) "Stroke" else null,
            .border_brush => switch (kind) {
                .text_block => null,
                .generated => if (sd.?.border_brush) "BorderBrush" else null,
                else => "BorderBrush",
            },
            .selection_highlight_color => switch (kind) {
                .text_block, .text_box => "SelectionHighlightColor",
                .generated => if (sd.?.selection_highlight) "SelectionHighlightColor" else null,
                else => null,
            },
            .image_source_ref => switch (kind) {
                .image => "Source",
                else => null,
            },
            .focus_visual_primary_brush => "FocusVisualPrimaryBrush",
            .focus_visual_secondary_brush => "FocusVisualSecondaryBrush",
            else => null,
        };
    }

    fn brushSetterNameFor(self: *WinUiAdapter, id: ObjectId, kind: ObjectKind, prop: PropertyId, slot: ?usize) ?[]const u8 {
        if (slot) |s| {
            if (kind == .generated) {
                const idx = self.generated_desc.get(id) orelse return null;
                if (generated.brushSetter(idx, s)) |name| return name;
            }
        }
        return self.themeSetterName(id, kind, prop);
    }

    fn setStructSlotProp(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, spec: generated.StructSpec, value: Value) !void {
        const ok = switch (spec.kind) {
            .thickness, .corner_radius => value == .four,
            .font_weight => value == .flag and value.flag >= 0,
            .color => value == .color,
        };
        if (!ok) return self.skipUnsupportedOn(id, .generated, "struct DP expects four/flag/color value");
        return spec.setter(obj, value);
    }

    fn setItemsSourceSlotProp(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, desc_index: usize, slot: usize, value: Value) !void {
        if (value != .items) return self.skipUnsupportedOn(id, .generated, "items_source DP expects .items value");
        const vec = try self.buildStringItemsVector(value.items);
        if (try self.item_sources.fetchPut(id, vec)) |old| comRelease(old.value.asIVector());
        try generated.putItemsSource(obj, desc_index, slot, vec.asIVector());
    }

    fn setTemplateSlotProp(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, desc_index: usize, slot: usize, value: Value) !void {
        if (value != .text) return self.skipUnsupportedOn(id, .generated, "template DP expects .text XAML value");
        const tmpl = self.cachedStyle(value.text) catch {
            self.warnStyleKey("template", "XAML template failed to load; skipping");
            return;
        };
        if (generated.templateSetter(desc_index, slot)) |prop_name| {
            if (std.mem.eql(u8, prop_name, "Template")) self.warnControlTemplateOnce();
        }
        try generated.putTemplate(obj, desc_index, slot, tmpl);
    }

    fn setSelectorSlotProp(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, desc_index: usize, slot: usize, value: Value) !void {
        if (value != .selector) return self.skipUnsupportedOn(id, .generated, "selector DP expects .selector value");
        const spec = value.selector;
        var rules: []selector_bridge.RuleInput = &.{};
        if (spec.rules.len != 0) {
            rules = self.allocator.alloc(selector_bridge.RuleInput, spec.rules.len) catch {
                return self.skipUnsupportedOn(id, .generated, "selector rule allocation failed");
            };
        }
        defer if (rules.len != 0) self.allocator.free(rules);
        var loaded: usize = 0;
        for (spec.rules) |r| {
            const tmpl = self.cachedStyle(r.template) catch {
                self.warnStyleKey(r.template, "selector template failed to load; skipping rule");
                continue;
            };
            rules[loaded] = .{ .token = r.token, .template = tmpl };
            loaded += 1;
        }
        const default_template: ?*anyopaque = if (spec.default_template) |dx|
            self.cachedStyle(dx) catch blk: {
                self.warnStyleKey(dx, "selector default template failed to load; skipping");
                break :blk null;
            }
        else
            null;
        const created = selector_bridge.createSelector(self.allocator, rules[0..loaded], default_template) catch |e| {
            return self.skipUnsupportedOn(id, .generated, @errorName(e));
        };
        defer selector_bridge.releaseInstance(created.selector);
        try generated.putSelector(obj, desc_index, slot, created.selector);
    }

    fn setUriSlotProp(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, desc_index: usize, slot: usize, value: Value) !void {
        if (value != .text) return self.skipUnsupportedOn(id, .generated, "uri DP expects .text URI value");
        var uri: ?*anyopaque = null;
        if (value.text.len != 0) {
            var hs = hstring.HString.initUtf8(self.allocator, value.text) catch {
                self.warnStyleKey(value.text, "invalid URI string; skipping");
                return;
            };
            defer hs.deinit();
            uri = createUri(self.allocator, hs.handle) catch {
                self.warnStyleKey(value.text, "invalid URI; skipping");
                return;
            };
        }
        defer if (uri) |u| comRelease(u);
        try generated.putUri(obj, desc_index, slot, uri);
    }

    fn setFontFamilySlotProp(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, desc_index: usize, slot: usize, value: Value) !void {
        if (value != .text) return self.skipUnsupportedOn(id, .generated, "font_family DP expects .text name value");
        const ff = try self.fontFamily(value.text);
        try generated.putFontFamily(obj, desc_index, slot, ff);
    }

    fn setIconSlotProp(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, desc_index: usize, slot: usize, value: Value, is_source: bool) !void {
        if (value != .icon_element) return self.skipUnsupportedOn(id, .generated, "icon DP expects .icon_element value");
        const resolved = if (is_source)
            icon_resolver.resolveIconSource(self.allocator, value.icon_element)
        else
            icon_resolver.resolveIconElement(self.allocator, value.icon_element);
        const icon = resolved orelse return self.skipUnsupportedOn(id, .generated, "icon spec produced no object");
        defer icon_resolver.release(icon);
        if (is_source)
            try generated.putIconSource(obj, desc_index, slot, icon)
        else
            try generated.putIcon(obj, desc_index, slot, icon);
    }

    fn setElementRefSlotProp(self: *WinUiAdapter, id: ObjectId, desc_index: usize, prop_slot: usize, value: Value) !void {
        if (value != .text) return self.skipUnsupportedOn(id, .generated, "element_ref DP expects .text element name");
        if (value.text.len == 0) {
            const obj = self.objects.get(id) orelse return;
            try generated.putElementRef(obj, desc_index, prop_slot, null);
            return;
        }
        try self.element_refs.upsert(self.allocator, id, desc_index, prop_slot, value.text);
    }

    fn flushElementRefs(self: *WinUiAdapter) void {
        for (self.element_refs.records.items) |*rec| {
            const target_id = self.relative_relations.resolve(rec.name) orelse {
                rec.applied = null;
                continue;
            };
            if (rec.applied != null and rec.applied.? == target_id) continue;
            const obj = self.objects.get(rec.id) orelse continue;
            const target = self.objects.get(target_id) orelse {
                rec.applied = null;
                continue;
            };
            generated.putElementRef(obj, rec.desc_index, rec.prop_slot, target) catch {
                rec.applied = null;
                continue;
            };
            rec.applied = target_id;
        }
    }

    fn setBrushProp(self: *WinUiAdapter, id: ObjectId, prop: PropertyId, value: Value) !void {
        return self.setBrushPropAt(id, prop, null, value);
    }

    fn setBrushSlotProp(self: *WinUiAdapter, id: ObjectId, slot: usize, value: Value) !void {
        return self.setBrushPropAt(id, .generated, slot, value);
    }

    fn setBrushPropAt(self: *WinUiAdapter, id: ObjectId, prop: PropertyId, slot: ?usize, value: Value) !void {
        const a = self.allocator;
        const gop = try self.brush_sites.getOrPut(id);
        if (!gop.found_existing) gop.value_ptr.* = .{};
        const props = &gop.value_ptr.props;

        const key: ?[]const u8 = switch (value) {
            .theme => |k| try a.dupe(u8, k),
            .color => null,
            .gradient => null,
            else => return error.InvalidBrushValue,
        };
        errdefer if (key) |k| a.free(k);
        const literal: ?[]const u8 = if (value == .gradient)
            try gradientBrushXaml(a, value.gradient)
        else
            null;
        errdefer if (literal) |x| a.free(x);

        var replaced = false;
        for (props.items) |*p| {
            if (p.prop != prop or p.slot != slot) continue;
            if (p.key) |old| a.free(old);
            if (p.xaml_literal) |old| a.free(old);
            p.* = .{
                .prop = prop,
                .slot = slot,
                .key = key,
                .argb = if (value == .color) value.color else 0,
                .xaml_literal = literal,
            };
            replaced = true;
            break;
        }
        if (!replaced) try props.append(a, .{
            .prop = prop,
            .slot = slot,
            .key = key,
            .argb = if (value == .color) value.color else 0,
            .xaml_literal = literal,
        });

        try self.rebuildStyle(id);
    }

    fn rebuildStyle(self: *WinUiAdapter, id: ObjectId) !void {
        const a = self.allocator;
        const site = self.brush_sites.getPtr(id) orelse return;
        const obj = self.objects.get(id) orelse return;
        const kind = self.kinds.get(id) orelse return;

        const apply_key: ?[]const u8 = blk: {
            for (site.props.items) |p| {
                if (p.prop == .apply_style) break :blk p.key;
            }
            break :blk null;
        };
        const based_on: ?[]const u8 = apply_key orelse self.defaultStyleKey(id, kind);

        var has_setters = false;
        for (site.props.items) |p| {
            if (p.prop == .apply_style) continue;
            if (self.brushSetterNameFor(id, kind, p.prop, p.slot) != null or self.fourSetterName(id, kind, p.prop) != null) {
                has_setters = true;
                break;
            }
        }
        if (!has_setters and based_on == null) return;

        var xaml: std.ArrayListUnmanaged(u8) = .empty;
        defer xaml.deinit(a);
        try self.buildStyleXaml(&xaml, id, kind, site, based_on);

        var fe = try queryInterface(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
        defer fe.deinit();

        self.putStyle(id, fe, xaml.items) catch |e| {
            log.err("adapter: style put failed id={d} based_on='{s}' err={s} hr=0x{X:0>8} xaml={s}\n", .{
                id, based_on orelse "(none)", @errorName(e), abi.lastHresult(), xaml.items,
            });
            if (based_on != null) {
                if (self.aliasStyleKey(id, kind)) |alias| {
                    if (!std.mem.eql(u8, alias, based_on.?)) {
                        var retry: std.ArrayListUnmanaged(u8) = .empty;
                        defer retry.deinit(a);
                        try self.buildStyleXaml(&retry, id, kind, site, alias);
                        self.putStyle(id, fe, retry.items) catch {
                            self.warnStyleKey(alias, "alias rejected; applying setter-only Style");
                        };
                        return;
                    }
                }
                self.warnStyleKey(based_on.?, "rejected (unknown key or TargetType mismatch); applying setter-only Style");
                var retry: std.ArrayListUnmanaged(u8) = .empty;
                defer retry.deinit(a);
                try self.buildStyleXaml(&retry, id, kind, site, null);
                self.putStyle(id, fe, retry.items) catch {
                    self.warnStyleKey(based_on.?, "setter-only Style rejected (bad brush value); keeping previous brush");
                };
                return;
            }
            self.warnStyleKey("brush-style-softfail", "Style rejected (bad brush value); keeping previous brush");
            return;
        };
    }

    fn aliasStyleKey(self: *WinUiAdapter, id: ObjectId, kind: ObjectKind) ?[]const u8 {
        _ = self;
        _ = id;
        _ = kind;
        return null;
    }

    fn putStyle(self: *WinUiAdapter, id: ObjectId, fe: abi.ComPtr(gen.IFrameworkElement_Vtbl), xaml: []const u8) !void {
        const style = try self.cachedStyle(xaml);
        var needs_clear = false;
        if (id != 0) {
            needs_clear = if (self.applied_style.get(id)) |prev| prev == style else false;
        }
        if (needs_clear) _ = fe.vtbl.put_Style(fe.ptr, null);
        try abi.check(fe.vtbl.put_Style(fe.ptr, style));
        if (id != 0) try self.applied_style.put(id, style);
    }

    pub fn applyItemStyle(self: *WinUiAdapter, item: *anyopaque, target_type: []const u8, key: ?[]const u8) void {
        const k = key orelse return;
        item_style.validateKey(k) catch |e| {
            self.warnStyleKey(k, @errorName(e));
            return;
        };
        var fe = queryInterface(item, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl) catch |e| {
            self.warnStyleKey(k, @errorName(e));
            return;
        };
        defer fe.deinit();
        var last_err: anyerror = error.XamlLoadReturnedNull;
        for ([_]bool{ true, false }) |prefixed| {
            const xaml = item_style.buildXaml(self.allocator, target_type, k, prefixed) catch |e| {
                last_err = e;
                continue;
            };
            defer self.allocator.free(xaml);
            const style = self.cachedStyle(xaml) catch |e| {
                last_err = e;
                continue;
            };
            if (abi.check(fe.vtbl.put_Style(fe.ptr, style))) |_| {
                return;
            } else |e| {
                last_err = e;
            }
        }
        self.warnStyleKey(k, @errorName(last_err));
    }

    pub fn gradientBrushXaml(a: std.mem.Allocator, g: ir.GradientSpec) ![]u8 {
        try ir.validateGradient(g);
        var out: std.ArrayListUnmanaged(u8) = .empty;
        errdefer out.deinit(a);
        var buf: [96]u8 = undefined;
        try out.appendSlice(a, "<LinearGradientBrush xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation' StartPoint='");
        try out.appendSlice(a, try std.fmt.bufPrint(&buf, "{d},{d}", .{ g.start_point[0], g.start_point[1] }));
        try out.appendSlice(a, "' EndPoint='");
        try out.appendSlice(a, try std.fmt.bufPrint(&buf, "{d},{d}", .{ g.end_point[0], g.end_point[1] }));
        try out.appendSlice(a, "'>");
        for (g.stops) |s| {
            try out.appendSlice(a, "<GradientStop Color='#");
            try out.appendSlice(a, try std.fmt.bufPrint(&buf, "{X:0>8}", .{s.color}));
            try out.appendSlice(a, "' Offset='");
            try out.appendSlice(a, try std.fmt.bufPrint(&buf, "{d}", .{s.offset}));
            try out.appendSlice(a, "'/>");
        }
        try out.appendSlice(a, "</LinearGradientBrush>");
        return out.toOwnedSlice(a);
    }

    fn buildStyleXaml(
        self: *WinUiAdapter,
        xaml: *std.ArrayListUnmanaged(u8),
        id: ObjectId,
        kind: ObjectKind,
        site: *const BrushSite,
        based_on: ?[]const u8,
    ) !void {
        const a = self.allocator;
        const controls_prefix = kind == .generated and styleTargetNeedsControlsPrefix(self.generatedName(id));
        try xaml.appendSlice(a, "<Style xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation'");
        if (controls_prefix) try xaml.appendSlice(a, " xmlns:controls='using:Microsoft.UI.Xaml.Controls'");
        if (based_on) |k| {
            try xaml.appendSlice(a, " BasedOn='{StaticResource ");
            try xaml.appendSlice(a, k);
            try xaml.appendSlice(a, "}'");
        }
        try xaml.appendSlice(a, " TargetType='");
        if (controls_prefix) try xaml.appendSlice(a, "controls:");
        try xaml.appendSlice(a, self.themeTargetType(id, kind));
        try xaml.appendSlice(a, "'");
        try xaml.appendSlice(a, ">");
        for (site.props.items) |p| {
            if (p.prop == .apply_style) continue;
            const name = self.brushSetterNameFor(id, kind, p.prop, p.slot) orelse self.fourSetterName(id, kind, p.prop) orelse continue;
            try xaml.appendSlice(a, "<Setter Property='");
            try xaml.appendSlice(a, name);
            try xaml.appendSlice(a, "'");
            if (p.xaml_literal) |lit| {
                try xaml.appendSlice(a, "><Setter.Value>");
                try xaml.appendSlice(a, lit);
                try xaml.appendSlice(a, "</Setter.Value></Setter>");
                continue;
            }
            try xaml.appendSlice(a, " Value='");
            if (p.key) |k| {
                try xaml.appendSlice(a, "{ThemeResource ");
                try xaml.appendSlice(a, k);
                try xaml.appendSlice(a, "}");
            } else {
                var buf: [9]u8 = undefined;
                const hex = try std.fmt.bufPrint(&buf, "#{X:0>8}", .{p.argb});
                try xaml.appendSlice(a, hex);
            }
            try xaml.appendSlice(a, "'/>");
        }
        try xaml.appendSlice(a, "</Style>");
    }

    fn warnStyleKey(self: *WinUiAdapter, key: []const u8, why: []const u8) void {
        if (self.warned_style_keys.get(key)) |_| return;
        const a = self.allocator;
        const dup = a.dupe(u8, key) catch return;
        self.warned_style_keys.put(dup, {}) catch {
            a.free(dup);
            return;
        };
        log.err("adapter: apply_style '{s}': {s}\n", .{ key, why });
    }

    fn warnControlTemplateOnce(self: *WinUiAdapter) void {
        const key = "control-template";
        if (self.warned_style_keys.get(key)) |_| return;
        const dup = self.allocator.dupe(u8, key) catch return;
        self.warned_style_keys.put(dup, {}) catch {
            self.allocator.free(dup);
            return;
        };
        log.err("adapter: IControl.Template set — visual tree replaced; supply your own ContentPresenter/ItemsPresenter or children may not render\n", .{});
    }

    fn cachedStyle(self: *WinUiAdapter, xaml: []const u8) !*anyopaque {
        const a = self.allocator;
        if (self.style_cache.get(xaml)) |s| return s;
        const style = try self.loadStyleXaml(xaml);
        const key = try a.dupe(u8, xaml);
        errdefer a.free(key);
        try self.style_cache.put(key, style);
        return style;
    }

    fn loadStyleXaml(self: *WinUiAdapter, xaml: []const u8) !*anyopaque {
        const a = self.allocator;
        var cid = try hstring.HString.initUtf8(a, gen.class_id_XamlReader);
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IXamlReaderStatics, &raw));
        var statics = abi.ComPtr(gen.IXamlReaderStatics_Vtbl).init(raw, abi.currentThreadId());
        defer statics.deinit();

        var hx = try hstring.HString.initUtf8(a, xaml);
        defer hx.deinit();
        var out: ?*anyopaque = null;
        try abi.check(statics.vtbl.Load(statics.ptr, hx.handle, &out));
        if (out == null) return error.XamlLoadReturnedNull;
        return out.?;
    }

    pub fn validResourcesXaml(xaml: []const u8) bool {
        const t = std.mem.trim(u8, xaml, " \t\r\n");
        var body = t;
        if (std.mem.startsWith(u8, body, "<?")) {
            const end = std.mem.indexOf(u8, body, "?>") orelse return false;
            body = std.mem.trim(u8, body[end + 2 ..], " \t\r\n");
        }
        if (!std.mem.startsWith(u8, body, "<ResourceDictionary")) return false;
        if (std.mem.indexOfScalar(u8, body, '>') == null) return false;
        if (std.mem.indexOf(u8, body, "</ResourceDictionary>") == null and
            !std.mem.endsWith(u8, body, "/>")) return false;
        return true;
    }

    fn warnTabViewResources(self: *WinUiAdapter, xaml: []const u8, why: []const u8) void {
        var buf: [96]u8 = undefined;
        const key = std.fmt.bufPrint(&buf, "tabview-resources-{x}", .{
            std.hash.Wyhash.hash(0, xaml),
        }) catch "tabview-resources";
        self.warnStyleKey(key, why);
    }

    fn setTabViewResources(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, xaml: []const u8) !void {
        _ = id;
        if (!validResourcesXaml(xaml)) {
            self.warnTabViewResources(xaml, "not a ResourceDictionary root (soft-skipped)");
            return;
        }
        const loaded = self.loadStyleXaml(xaml) catch |e| {
            self.warnTabViewResources(xaml, @errorName(e));
            return;
        };
        var released = false;
        defer if (!released) comRelease(loaded);

        var rd = queryInterface(loaded, &gen.IID_IResourceDictionary, gen.IResourceDictionary_Vtbl) catch {
            self.warnTabViewResources(xaml, "XAML root is not a ResourceDictionary (soft-skipped)");
            return;
        };
        defer rd.deinit();

        var fe = queryInterface(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl) catch {
            self.warnTabViewResources(xaml, "TabView has no IFrameworkElement (soft-skipped)");
            return;
        };
        defer fe.deinit();

        abi.check(fe.vtbl.put_Resources(fe.ptr, loaded)) catch |e| {
            self.warnTabViewResources(xaml, @errorName(e));
            return;
        };
        released = true;
        comRelease(loaded);
    }

    fn setProp(self: *WinUiAdapter, id: ObjectId, prop: PropertyId, value: Value, gen_slot: ?usize) !void {
        const obj = try self.get(id);
        const a = self.allocator;
        if (prop == .apply_style) {
            if (value != .theme) return error.InvalidApplyStyleValue;
            return self.setBrushProp(id, prop, value);
        }
        if (prop == .image_source_ref) {
            if (value != .theme) return error.InvalidImageSourceRefValue;
            const kind = self.kinds.get(id) orelse return;
            if (self.themeSetterName(id, kind, prop) == null)
                return skipUnsupported(prop, "no such dependency property on this kind");
            return self.setBrushProp(id, prop, value);
        }
        if (isBrushProp(prop)) {
            const kind = self.kinds.get(id) orelse return;
            if (self.themeSetterName(id, kind, prop) == null)
                return skipUnsupported(prop, "no such dependency property on this kind");
            return self.setBrushProp(id, prop, value);
        }
        if (isFourProp(prop)) {
            if (value == .theme) {
                const kind = self.kinds.get(id) orelse return;
                if (self.fourSetterName(id, kind, prop) == null)
                    return skipUnsupported(prop, "no such dependency property on this kind");
                return self.setBrushProp(id, prop, value);
            }
        }
        switch (prop) {
            .text => {
                if (tryQuery(obj, &gen.IID_ITextBox, gen.ITextBox_Vtbl)) |got| {
                    var tb = got;
                    defer tb.deinit();
                    var raw: ?abi.HSTRING = null;
                    try abi.check(tb.vtbl.get_Text(tb.ptr, &raw));
                    var same = false;
                    if (raw) |h| {
                        var cur = hstring.HString{ .handle = h };
                        defer cur.deinit();
                        if (cur.toUtf8(a)) |cur_utf8| {
                            defer a.free(cur_utf8);
                            same = std.mem.eql(u8, cur_utf8, value.text);
                        } else |_| {}
                    } else {
                        same = value.text.len == 0;
                    }
                    if (same) return;
                    var hs = try hstring.HString.initUtf8(a, value.text);
                    defer hs.deinit();
                    try abi.check(tb.vtbl.put_Text(tb.ptr, hs.handle));
                    return;
                }
                var hs = try hstring.HString.initUtf8(a, value.text);
                defer hs.deinit();
                var tb = try queryInterface(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl);
                defer tb.deinit();
                try abi.check(tb.vtbl.put_Text(tb.ptr, hs.handle));
            },
            .width, .height => {
                var fe = try queryInterface(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
                defer fe.deinit();
                try abi.check(if (prop == .width)
                    fe.vtbl.put_Width(fe.ptr, value.number)
                else
                    fe.vtbl.put_Height(fe.ptr, value.number));
            },
            .opacity => {
                var ui = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer ui.deinit();
                try abi.check(ui.vtbl.put_Opacity(ui.ptr, value.number));
            },
            .font_size => try self.putFontSize(id, obj, value.number),
            .font_weight => {
                const fw = gen.FontWeight{ .Weight = @intCast(value.flag) };
                if (!try tryPut(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_FontWeight", fw))
                    if (!try tryPut(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_FontWeight", fw))
                        if (!try tryPut(obj, &gen.IID_IFontIcon, gen.IFontIcon_Vtbl, "put_FontWeight", fw))
                            return self.skipUnsupportedOn(id, .font_weight, "no font weight surface");
            },
            .font_style => {
                if (!try tryPut(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_FontStyle", value.flag))
                    if (!try tryPut(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_FontStyle", value.flag))
                        if (!try tryPut(obj, &gen.IID_IFontIcon, gen.IFontIcon_Vtbl, "put_FontStyle", value.flag))
                            return self.skipUnsupportedOn(id, .font_style, "no font style surface");
            },
            .font_stretch => {
                if (!try tryPut(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_FontStretch", value.flag))
                    if (!try tryPut(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_FontStretch", value.flag))
                        return self.skipUnsupportedOn(id, .font_stretch, "no font stretch surface");
            },
            .foreground, .background, .pane_background, .border_brush, .fill, .stroke, .selection_highlight_color, .focus_visual_primary_brush, .focus_visual_secondary_brush => unreachable,
            .apply_style => unreachable,
            .margin => {
                var fe = try queryInterface(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
                defer fe.deinit();
                try putFour(gen.Thickness, fe.vtbl.put_Margin, fe.ptr, value.four);
            },
            .padding => {
                if (tryQuery(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl)) |got| {
                    var tb = got;
                    defer tb.deinit();
                    try putFour(gen.Thickness, tb.vtbl.put_Padding, tb.ptr, value.four);
                } else if (tryQuery(obj, &gen.IID_IBorder, gen.IBorder_Vtbl)) |got| {
                    var b = got;
                    defer b.deinit();
                    try putFour(gen.Thickness, b.vtbl.put_Padding, b.ptr, value.four);
                } else if (tryQuery(obj, &gen.IID_IControl, gen.IControl_Vtbl)) |got| {
                    var c = got;
                    defer c.deinit();
                    try putFour(gen.Thickness, c.vtbl.put_Padding, c.ptr, value.four);
                } else if (tryQuery(obj, &gen.IID_IStackPanel, gen.IStackPanel_Vtbl)) |got| {
                    var sp = got;
                    defer sp.deinit();
                    try putFour(gen.Thickness, sp.vtbl.put_Padding, sp.ptr, value.four);
                } else if (tryQuery(obj, &gen.IID_IGrid, gen.IGrid_Vtbl)) |got| {
                    var g = got;
                    defer g.deinit();
                    try putFour(gen.Thickness, g.vtbl.put_Padding, g.ptr, value.four);
                } else if (tryQuery(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl)) |got| {
                    var cp = got;
                    defer cp.deinit();
                    try putFour(gen.Thickness, cp.vtbl.put_Padding, cp.ptr, value.four);
                } else return skipUnsupported(.padding, "no padding surface for this kind");
            },
            .corner_radius => {
                if (tryQuery(obj, &gen.IID_IBorder, gen.IBorder_Vtbl)) |got| {
                    var b = got;
                    defer b.deinit();
                    try putFour(gen.CornerRadius, b.vtbl.put_CornerRadius, b.ptr, value.four);
                } else if (tryQuery(obj, &gen.IID_IControl, gen.IControl_Vtbl)) |got| {
                    var c = got;
                    defer c.deinit();
                    try putFour(gen.CornerRadius, c.vtbl.put_CornerRadius, c.ptr, value.four);
                } else if (tryQuery(obj, &gen.IID_IStackPanel, gen.IStackPanel_Vtbl)) |got| {
                    var sp = got;
                    defer sp.deinit();
                    try putFour(gen.CornerRadius, sp.vtbl.put_CornerRadius, sp.ptr, value.four);
                } else if (tryQuery(obj, &gen.IID_IGrid, gen.IGrid_Vtbl)) |got| {
                    var g = got;
                    defer g.deinit();
                    try putFour(gen.CornerRadius, g.vtbl.put_CornerRadius, g.ptr, value.four);
                } else if (tryQuery(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl)) |got| {
                    var cp = got;
                    defer cp.deinit();
                    try putFour(gen.CornerRadius, cp.vtbl.put_CornerRadius, cp.ptr, value.four);
                } else return skipUnsupported(.corner_radius, "no corner surface for this kind");
            },
            .border_thickness => {
                if (tryQuery(obj, &gen.IID_IBorder, gen.IBorder_Vtbl)) |got| {
                    var b = got;
                    defer b.deinit();
                    try putFour(gen.Thickness, b.vtbl.put_BorderThickness, b.ptr, value.four);
                } else if (tryQuery(obj, &gen.IID_IControl, gen.IControl_Vtbl)) |got| {
                    var c = got;
                    defer c.deinit();
                    try putFour(gen.Thickness, c.vtbl.put_BorderThickness, c.ptr, value.four);
                } else if (tryQuery(obj, &gen.IID_IGrid, gen.IGrid_Vtbl)) |got| {
                    var g = got;
                    defer g.deinit();
                    try putFour(gen.Thickness, g.vtbl.put_BorderThickness, g.ptr, value.four);
                } else if (tryQuery(obj, &gen.IID_IStackPanel, gen.IStackPanel_Vtbl)) |got| {
                    var sp = got;
                    defer sp.deinit();
                    try putFour(gen.Thickness, sp.vtbl.put_BorderThickness, sp.ptr, value.four);
                } else if (tryQuery(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl)) |got| {
                    var cp = got;
                    defer cp.deinit();
                    try putFour(gen.Thickness, cp.vtbl.put_BorderThickness, cp.ptr, value.four);
                } else return skipUnsupported(.border_thickness, "no border surface for this kind");
            },
            .visibility => {
                var ui = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer ui.deinit();
                try abi.check(ui.vtbl.put_Visibility(ui.ptr, value.flag));
            },
            .h_align => {
                var fe = try queryInterface(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
                defer fe.deinit();
                try abi.check(fe.vtbl.put_HorizontalAlignment(fe.ptr, value.flag));
            },
            .v_align => {
                var fe = try queryInterface(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
                defer fe.deinit();
                try abi.check(fe.vtbl.put_VerticalAlignment(fe.ptr, value.flag));
            },

            .min_width => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_MinWidth", value.number),
            .max_width => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_MaxWidth", value.number),
            .min_height => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_MinHeight", value.number),
            .max_height => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_MaxHeight", value.number),
            .flow_direction => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_FlowDirection", value.flag),
            .requested_theme => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_RequestedTheme", value.flag),
            .language => {
                var hs = try hstring.HString.initUtf8(a, value.str);
                defer hs.deinit();
                try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
            },
            .focus_visual_margin => {
                var fe = try queryInterface(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
                defer fe.deinit();
                try putFour(gen.Thickness, fe.vtbl.put_FocusVisualMargin, fe.ptr, value.four);
            },
            .focus_visual_primary_thickness => {
                var fe = try queryInterface(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
                defer fe.deinit();
                try putFour(gen.Thickness, fe.vtbl.put_FocusVisualPrimaryThickness, fe.ptr, value.four);
            },
            .focus_visual_secondary_thickness => {
                var fe = try queryInterface(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
                defer fe.deinit();
                try putFour(gen.Thickness, fe.vtbl.put_FocusVisualSecondaryThickness, fe.ptr, value.four);
            },
            .allow_drop => try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_AllowDrop", value.flag != 0),
            .can_drag_items => try self.setListViewBaseBoolDp(obj, 4, value.flag != 0),
            .can_reorder_items => try self.setListViewBaseBoolDp(obj, 5, value.flag != 0),
            .is_hit_test_visible => try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_IsHitTestVisible", value.flag != 0),
            .is_tap_enabled => try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_IsTapEnabled", value.flag != 0),
            .is_double_tap_enabled => try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_IsDoubleTapEnabled", value.flag != 0),
            .is_right_tap_enabled => try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_IsRightTapEnabled", value.flag != 0),
            .is_holding_enabled => try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_IsHoldingEnabled", value.flag != 0),
            .use_layout_rounding => try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_UseLayoutRounding", value.flag != 0),

            .is_enabled => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsEnabled", value.flag != 0),
            .is_tab_stop => try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_IsTabStop", value.flag != 0),
            .tab_index => try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_TabIndex", value.flag),
            .character_spacing => {
                if (!try tryPut(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_CharacterSpacing", value.flag))
                    if (!try tryPut(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_CharacterSpacing", value.flag))
                        return skipUnsupported(.character_spacing, "no character spacing surface");
            },
            .horizontal_content_alignment => {
                if (!try tryPut(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_HorizontalContentAlignment", value.flag))
                    return skipUnsupported(.horizontal_content_alignment, "not a Control (no HorizontalContentAlignment)");
            },
            .vertical_content_alignment => {
                if (!try tryPut(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_VerticalContentAlignment", value.flag))
                    return skipUnsupported(.vertical_content_alignment, "not a Control (no VerticalContentAlignment)");
            },
            .background_sizing => {
                if (!try tryPut(obj, &gen.IID_IBorder, gen.IBorder_Vtbl, "put_BackgroundSizing", value.flag))
                    if (!try tryPut(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_BackgroundSizing", value.flag))
                        if (!try tryPut(obj, &gen.IID_IStackPanel, gen.IStackPanel_Vtbl, "put_BackgroundSizing", value.flag))
                            if (!try tryPut(obj, &gen.IID_IGrid, gen.IGrid_Vtbl, "put_BackgroundSizing", value.flag))
                                return skipUnsupported(.background_sizing, "no background sizing surface");
            },
            .is_text_scale_factor_enabled => {
                if (!try tryPut(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_IsTextScaleFactorEnabled", value.flag != 0))
                    if (!try tryPut(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsTextScaleFactorEnabled", value.flag != 0))
                        if (!try tryPut(obj, &gen.IID_IFontIcon, gen.IFontIcon_Vtbl, "put_IsTextScaleFactorEnabled", value.flag != 0))
                            return self.skipUnsupportedOn(id, .is_text_scale_factor_enabled, "no text scale surface");
            },

            .text_alignment => {
                if (!try tryPut(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_TextAlignment", value.flag))
                    if (!try tryPut(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_TextAlignment", value.flag))
                        if (!try tryPut(obj, &gen.IID_ITextBox, gen.ITextBox_Vtbl, "put_TextAlignment", value.flag))
                            if (!try tryPut(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_TextAlignment", value.flag))
                                return self.skipUnsupportedOn(id, .text_alignment, "no text alignment surface");
            },
            .text_wrapping => {
                if (!try tryPut(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_TextWrapping", value.flag))
                    if (!try tryPut(obj, &gen.IID_ITextBox, gen.ITextBox_Vtbl, "put_TextWrapping", value.flag))
                        return self.skipUnsupportedOn(id, .text_wrapping, "no text wrapping surface");
            },
            .line_height => try putOn(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_LineHeight", value.number),
            .max_lines => try putOn(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_MaxLines", value.flag),
            .line_stacking_strategy => try putOn(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_LineStackingStrategy", value.flag),
            .text_trimming => try putOn(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_TextTrimming", value.flag),
            .text_reading_order => try putOn(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_TextReadingOrder", value.flag),
            .optical_margin_alignment => try putOn(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_OpticalMarginAlignment", value.flag),
            .is_text_selection_enabled => try putOn(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_IsTextSelectionEnabled", value.flag != 0),
            .is_color_font_enabled => try putOn(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_IsColorFontEnabled", value.flag != 0),

            .text_decorations => try putOn(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_TextDecorations", value.flag),
            .text_line_bounds => try putOn(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_TextLineBounds", value.flag),
            .composite_mode => try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_CompositeMode", value.flag),
            .high_contrast_adjustment => try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_HighContrastAdjustment", value.flag),
            .use_system_focus_visuals => try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_UseSystemFocusVisuals", value.flag != 0),
            .rotation => try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_Rotation", @as(f32, @floatCast(value.number))),
            .rasterization_scale => try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_RasterizationScale", value.number),
            .allow_focus_on_interaction => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_AllowFocusOnInteraction", value.flag != 0),
            .allow_focus_when_disabled => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_AllowFocusWhenDisabled", value.flag != 0),
            .element_sound_mode => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_ElementSoundMode", value.flag),
            .requires_pointer => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_RequiresPointer", value.flag),

            .font_family => {
                const ff = try self.fontFamily(value.font_family);
                if (!try tryPut(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl, "put_FontFamily", ff))
                    if (!try tryPut(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_FontFamily", ff))
                        if (!try tryPut(obj, &gen.IID_IFontIcon, gen.IFontIcon_Vtbl, "put_FontFamily", ff))
                            return self.skipUnsupportedOn(id, .font_family, "no font family surface");
            },
            .render_transform => try self.applyTransform(obj, value.transform),
            .clip => try self.applyClip(obj, value.clip_rect),

            .is_checked => {
                const boxed: ?*anyopaque = if (value.opt_bool) |b| try self.boxBoolIref(b) else null;
                defer if (boxed) |p| comRelease(p);
                if (!try tryPut(obj, &gen.IID_IToggleButton, gen.IToggleButton_Vtbl, "put_IsChecked", boxed))
                    return skipUnsupported(.is_checked, "no toggle-button surface");
            },
            .is_three_state => try putOn(obj, &gen.IID_IToggleButton, gen.IToggleButton_Vtbl, "put_IsThreeState", value.flag != 0),
            .is_on => try putOn(obj, &gen.IID_IToggleSwitch, gen.IToggleSwitch_Vtbl, "put_IsOn", value.flag != 0),
            .group_name => {
                var hs = try hstring.HString.initUtf8(a, value.str);
                defer hs.deinit();
                try putOn(obj, &gen.IID_IRadioButton, gen.IRadioButton_Vtbl, "put_GroupName", hs.handle);
            },
            .value => {
                if (!try tryPut(obj, &gen.IID_IRangeBase, gen.IRangeBase_Vtbl, "put_Value", value.number))
                    if (!try tryPut(obj, &gen.IID_IProgressRing, gen.IProgressRing_Vtbl, "put_Value", value.number))
                        return skipUnsupported(.value, "no range surface");
            },
            .minimum => {
                if (!try tryPut(obj, &gen.IID_IRangeBase, gen.IRangeBase_Vtbl, "put_Minimum", value.number))
                    if (!try tryPut(obj, &gen.IID_IProgressRing, gen.IProgressRing_Vtbl, "put_Minimum", value.number))
                        return skipUnsupported(.minimum, "no range surface");
            },
            .maximum => {
                if (!try tryPut(obj, &gen.IID_IRangeBase, gen.IRangeBase_Vtbl, "put_Maximum", value.number))
                    if (!try tryPut(obj, &gen.IID_IProgressRing, gen.IProgressRing_Vtbl, "put_Maximum", value.number))
                        return skipUnsupported(.maximum, "no range surface");
            },
            .tick_frequency => try putOn(obj, &gen.IID_ISlider, gen.ISlider_Vtbl, "put_TickFrequency", value.number),
            .step_frequency => try putOn(obj, &gen.IID_ISlider, gen.ISlider_Vtbl, "put_StepFrequency", value.number),
            .small_change => {
                if (value != .number) return skipUnsupported(.small_change, "expects Value.number (f64)");
                try putOn(obj, &gen.IID_IRangeBase, gen.IRangeBase_Vtbl, "put_SmallChange", value.number);
            },
            .snaps_to => try putOn(obj, &gen.IID_ISlider, gen.ISlider_Vtbl, "put_SnapsTo", value.flag),
            .slider_orientation => try putOn(obj, &gen.IID_ISlider, gen.ISlider_Vtbl, "put_Orientation", value.flag),
            .tick_placement => try putOn(obj, &gen.IID_ISlider, gen.ISlider_Vtbl, "put_TickPlacement", value.flag),
            .slider_header => {
                if (value != .str) return skipUnsupported(.slider_header, "expects Value.str (Style.header)");
                const boxed = try self.boxString(value.str);
                defer comRelease(boxed);
                try putOn(obj, &gen.IID_ISlider, gen.ISlider_Vtbl, "put_Header", boxed);
            },
            .is_direction_reversed => {
                if (value != .flag) return skipUnsupported(.is_direction_reversed, "expects Value.flag (bool-shaped i32)");
                try putOn(obj, &gen.IID_ISlider, gen.ISlider_Vtbl, "put_IsDirectionReversed", value.flag != 0);
            },
            .is_indeterminate => {
                if (!try tryPut(obj, &gen.IID_IProgressBar, gen.IProgressBar_Vtbl, "put_IsIndeterminate", value.flag != 0))
                    if (!try tryPut(obj, &gen.IID_IProgressRing, gen.IProgressRing_Vtbl, "put_IsIndeterminate", value.flag != 0))
                        return skipUnsupported(.is_indeterminate, "no indeterminate surface");
            },
            .is_active => try putOn(obj, &gen.IID_IProgressRing, gen.IProgressRing_Vtbl, "put_IsActive", value.flag != 0),
            .placeholder_text => {
                var hs = try hstring.HString.initUtf8(a, value.str);
                defer hs.deinit();
                try putOn(obj, &gen.IID_ITextBox, gen.ITextBox_Vtbl, "put_PlaceholderText", hs.handle);
            },
            .is_read_only => try putOn(obj, &gen.IID_ITextBox, gen.ITextBox_Vtbl, "put_IsReadOnly", value.flag != 0),
            .text_box_header => {
                if (value != .str) return skipUnsupported(.text_box_header, "expects Value.str (boxed Header)");
                const boxed = try self.boxString(value.str);
                defer comRelease(boxed);
                try putOn(obj, &gen.IID_ITextBox, gen.ITextBox_Vtbl, "put_Header", boxed);
            },
            .combo_header => {
                const boxed = try self.boxString(value.str);
                defer comRelease(boxed);
                try putOn(obj, &gen.IID_IComboBox, gen.IComboBox_Vtbl, "put_Header", boxed);
            },
            .combo_placeholder_text => {
                var hs = try hstring.HString.initUtf8(a, value.str);
                defer hs.deinit();
                try putOn(obj, &gen.IID_IComboBox, gen.IComboBox_Vtbl, "put_PlaceholderText", hs.handle);
            },
            .combo_is_editable => try putOn(obj, &gen.IID_IComboBox, gen.IComboBox_Vtbl, "put_IsEditable", value.flag != 0),
            .combo_display_member_path => {
                var hs = try hstring.HString.initUtf8(a, value.str);
                defer hs.deinit();
                try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_DisplayMemberPath", hs.handle);
            },
            .combo_selected_value_path => {
                var hs = try hstring.HString.initUtf8(a, value.str);
                defer hs.deinit();
                try putOn(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_SelectedValuePath", hs.handle);
            },
            .toggle_header => {
                const boxed = try self.boxString(value.str);
                defer comRelease(boxed);
                try putOn(obj, &gen.IID_IToggleSwitch, gen.IToggleSwitch_Vtbl, "put_Header", boxed);
            },
            .toggle_on_content => {
                const boxed = try self.boxString(value.str);
                defer comRelease(boxed);
                try putOn(obj, &gen.IID_IToggleSwitch, gen.IToggleSwitch_Vtbl, "put_OnContent", boxed);
            },
            .toggle_off_content => {
                const boxed = try self.boxString(value.str);
                defer comRelease(boxed);
                try putOn(obj, &gen.IID_IToggleSwitch, gen.IToggleSwitch_Vtbl, "put_OffContent", boxed);
            },
            .text_box_accepts_return => try putOn(obj, &gen.IID_ITextBox, gen.ITextBox_Vtbl, "put_AcceptsReturn", value.flag != 0),
            .text_box_text_wrapping => try putOn(obj, &gen.IID_ITextBox, gen.ITextBox_Vtbl, "put_TextWrapping", value.flag),
            .text_box_max_length => try putOn(obj, &gen.IID_ITextBox, gen.ITextBox_Vtbl, "put_MaxLength", value.flag),

            .grid_row => try self.gridStatic("SetRow", obj, value.flag),
            .grid_column => try self.gridStatic("SetColumn", obj, value.flag),
            .grid_row_span => {
                if (value != .flag) return skipUnsupported(.grid_row_span, "expects Value.flag");
                try self.gridSpan(.grid_row_span, "SetRowSpan", obj, value.flag);
            },
            .grid_column_span => {
                if (value != .flag) return skipUnsupported(.grid_column_span, "expects Value.flag");
                try self.gridSpan(.grid_column_span, "SetColumnSpan", obj, value.flag);
            },
            .canvas_left => try self.canvasStaticF64(obj, value.number, "get_LeftProperty"),
            .canvas_top => try self.canvasStaticF64(obj, value.number, "get_TopProperty"),
            .canvas_z_index => try self.canvasStaticI32(obj, value.flag, "get_ZIndexProperty"),
            .element_name => try self.setElementName(id, obj, value.str),
            .relative_right_of => try self.recordRelativeRelation(id, .right_of, value.str),
            .relative_left_of => try self.recordRelativeRelation(id, .left_of, value.str),
            .relative_below => try self.recordRelativeRelation(id, .below, value.str),
            .relative_align_right_with_panel => try self.setRelativePanelFlag(obj, "get_AlignRightWithPanelProperty", value.flag != 0),
            .relative_align_left_with_panel => {
                if (value != .flag) return skipUnsupported(.relative_align_left_with_panel, "expects Value.flag");
                try self.setRelativePanelFlag(obj, "get_AlignLeftWithPanelProperty", value.flag != 0);
            },
            .relative_align_top_with_panel => {
                if (value != .flag) return skipUnsupported(.relative_align_top_with_panel, "expects Value.flag");
                try self.setRelativePanelFlag(obj, "get_AlignTopWithPanelProperty", value.flag != 0);
            },
            .relative_align_horizontal_center_with => try self.recordRelativeRelation(id, .align_horizontal_center_with, value.str),
            .relative_align_left_with => try self.recordRelativeRelation(id, .align_left_with, value.str),
            .relative_align_vertical_center_with => try self.recordRelativeRelation(id, .align_vertical_center_with, value.str),
            .wrap_grid_row_span => {
                if (value != .flag) return skipUnsupported(.wrap_grid_row_span, "expects Value.flag");
                try self.wrapGridSpan(.wrap_grid_row_span, obj, "get_RowSpanProperty", value.flag);
            },
            .wrap_grid_column_span => {
                if (value != .flag) return skipUnsupported(.wrap_grid_column_span, "expects Value.flag");
                try self.wrapGridSpan(.wrap_grid_column_span, obj, "get_ColumnSpanProperty", value.flag);
            },
            .grid_lengths => try self.applyGridDefs(obj, value.grid_lengths),
            .grid_row_spacing => try putOn(obj, &gen.IID_IGrid, gen.IGrid_Vtbl, "put_RowSpacing", value.number),
            .grid_column_spacing => try putOn(obj, &gen.IID_IGrid, gen.IGrid_Vtbl, "put_ColumnSpacing", value.number),
            .scroll_horizontal_bar => {
                if (!try tryPut(obj, &gen.IID_IScrollViewer, gen.IScrollViewer_Vtbl, "put_HorizontalScrollBarVisibility", value.flag)) return skipUnsupported(.scroll_horizontal_bar, "not a ScrollViewer");
            },
            .scroll_vertical_bar => {
                if (!try tryPut(obj, &gen.IID_IScrollViewer, gen.IScrollViewer_Vtbl, "put_VerticalScrollBarVisibility", value.flag)) return skipUnsupported(.scroll_vertical_bar, "not a ScrollViewer");
            },
            .is_vertical_scroll_chaining_enabled => {
                if (!try tryPut(obj, &gen.IID_IScrollViewer, gen.IScrollViewer_Vtbl, "put_IsVerticalScrollChainingEnabled", value.flag != 0)) return skipUnsupported(.is_vertical_scroll_chaining_enabled, "not a ScrollViewer");
            },
            .scroll_horizontal_mode => {
                if (!try tryPut(obj, &gen.IID_IScrollViewer, gen.IScrollViewer_Vtbl, "put_HorizontalScrollMode", value.flag)) return skipUnsupported(.scroll_horizontal_mode, "not a ScrollViewer");
            },
            .scroll_vertical_mode => {
                if (!try tryPut(obj, &gen.IID_IScrollViewer, gen.IScrollViewer_Vtbl, "put_VerticalScrollMode", value.flag)) return skipUnsupported(.scroll_vertical_mode, "not a ScrollViewer");
            },
            .zoom_mode => {
                if (!try tryPut(obj, &gen.IID_IScrollViewer, gen.IScrollViewer_Vtbl, "put_ZoomMode", value.flag)) return skipUnsupported(.zoom_mode, "not a ScrollViewer");
            },
            .selected_index => {
                if (!try tryPut(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_SelectedIndex", value.flag)) return skipUnsupported(.selected_index, "not a Selector");
            },
            .image_source => try self.applyImageSource(obj, value.str),
            .image_source_ref => unreachable,
            .image_stretch => {
                if (!try tryPut(obj, &gen.IID_IImage, gen.IImage_Vtbl, "put_Stretch", value.flag)) return skipUnsupported(.image_stretch, "not an Image");
            },
            .image_nine_grid => {
                if (value != .four) return skipUnsupported(.image_nine_grid, "expects Value.four (Thickness)");
                var img = try queryInterface(obj, &gen.IID_IImage, gen.IImage_Vtbl);
                defer img.deinit();
                try putFour(gen.Thickness, img.vtbl.put_NineGrid, img.ptr, value.four);
            },
            .image_decode_pixel_height => {
                if (value != .flag) return skipUnsupported(.image_decode_pixel_height, "expects Value.flag (i32)");
                var bitmap = try queryInterface(obj, &gen.IID_IBitmapImage, gen.IBitmapImage_Vtbl);
                defer bitmap.deinit();
                try abi.check(bitmap.vtbl.put_DecodePixelHeight(bitmap.ptr, value.flag));
            },
            .image_auto_play => {
                if (value != .flag) return skipUnsupported(.image_auto_play, "expects Value.flag (bool-shaped i32)");
                var bitmap = try queryInterface(obj, &gen.IID_IBitmapImage, gen.IBitmapImage_Vtbl);
                defer bitmap.deinit();
                try abi.check(bitmap.vtbl.put_AutoPlay(bitmap.ptr, value.flag != 0));
            },
            .tool_tip => try self.setToolTip(obj, value.str),
            .tool_tip_object => {
                if (value != .tool_tip) return skipUnsupported(.tool_tip_object, "expects Value.tool_tip from ctx.toolTipAttach");
                try self.setToolTipObject(obj, value.tool_tip);
            },
            .rich_inline => {
                if (value != .rich_inline) return skipUnsupported(.rich_inline, "expects Value.rich_inline from ctx.richInlineAttach");
                self.setRichInline(obj, value.rich_inline);
            },
            .shadow => {
                if (value != .shadow) return skipUnsupported(.shadow, "expects Value.shadow from ctx.themeShadowAttach");
                try self.setThemeShadow(obj, value.shadow);
            },
            .context_flyout => {
                if (value != .menu_items) return skipUnsupported(.context_flyout, "expects Value.menu_items from ctx.contextFlyoutAttach / View.withContextFlyout");
                try self.setContextFlyout(obj, value.menu_items);
            },
            .share_menu => {
                if (value.flag == 0) return;
                try self.enlistRichEditShareMenu(obj);
            },
            .full_description => try self.setFullDescription(obj, value.str),
            .automation_name => try self.setAutomationName(obj, value.str),
            .automation_id => {
                if (value != .str) return skipUnsupported(.automation_id, "expects Value.str");
                try self.setAutomationId(obj, value.str);
            },
            .heading_level => try self.setHeadingLevel(obj, value.flag),
            .labeled_by_ref => {
                if (value != .ref_slot) return skipUnsupported(.labeled_by_ref, "expects Value.ref_slot from ctx.ref/elementRef");
                try self.setLabeledBy(obj, value.ref_slot.obj);
            },
            .overflow_target_ref => {
                if (value != .ref_slot) return skipUnsupported(.overflow_target_ref, "expects Value.ref_slot from ctx.ref/elementRef");
                try self.overflow_links.upsert(self.allocator, id, value.ref_slot);
            },
            .access_key => {
                if (value != .str) return skipUnsupported(.access_key, "expects Value.str");
                try self.setAccessKey(obj, value.str);
            },
            .landmark_type => try self.setLandmarkType(obj, value.flag),
            .localized_landmark_type => try self.setLocalizedLandmarkType(obj, value.str),
            .help_text => try self.setHelpText(obj, value.str),
            .accessibility_view => try self.setAutomationInt(.accessibility_view, obj, "SetAccessibilityView", value.flag),
            .position_in_set => try self.setAutomationInt(.position_in_set, obj, "SetPositionInSet", value.flag),
            .size_of_set => try self.setAutomationInt(.size_of_set, obj, "SetSizeOfSet", value.flag),
            .automation_control_type => try self.setAutomationControlType(obj, value.flag),
            .drag_region => {
                try self.setTitleBarDragRegion(id, obj, value.flag);
                self.drag_region_changed.append(self.allocator, id) catch {};
            },
            .localized_control_type => try self.setLocalizedControlType(obj, value.str),
            .live_setting => try self.setAutomationInt(.live_setting, obj, "SetLiveSetting", value.flag),
            .items => {
                const kind = self.kinds.get(id) orelse return skipUnsupported(.items, "no kind");
                if (kind == .items_repeater) {
                    self.setupItemsRepeater(id, obj, value.items, null) catch |e| {
                        std.debug.print("adapter: items_repeater setup failed: {s}\n", .{@errorName(e)});
                    };
                    return;
                }
                if (self.list_view_channels.getPtr(id)) |ch| {
                    list_view_cells.setItems(ch, value.items) catch |e| {
                        std.debug.print("adapter: ListView setItems failed: {s}\n", .{@errorName(e)});
                    };
                    const rebind = ch.takeBuilderRebind();
                    try self.applyCccItemsSource(id, obj, ch, value.items, rebind);
                    return;
                }
                if (self.items_host_channels.getPtr(id)) |ch| {
                    ch.setItems(value.items) catch |e| {
                        std.debug.print("adapter: ItemsHost setItems failed: {s}\n", .{@errorName(e)});
                    };
                    return;
                }
                return try self.setItems(id, obj, value.items);
            },
            .nav_items => try self.setNavItems(id, obj, value.nav_items),
            .nav_selected => try self.setNavSelected(obj, value.flag),
            .nav_display_mode => {
                try skipUnsupported(.nav_display_mode, "DisplayMode is read-only (not an R-03 issue)");
            },
            .is_settings_visible => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_IsSettingsVisible", value.flag != 0),

            .selection_mode => try self.setListViewSelectionMode(obj, value.flag),
            .list_view_template => {
                if (value == .str and std.mem.eql(u8, value.str, "two_line")) {
                    _ = try self.ensureListViewChannel(id, obj);
                }
            },
            .list_view_builder => {
                if (value == .cell_builder) {
                    const ch = try self.ensureListViewChannel(id, obj);
                    _ = ch.setBuilder(value.cell_builder);
                    const ref = value.cell_builder;
                    self.recordCellBuilder(id, ref);
                    ch.setPayloadContext(self.cell_payload_views.get(id), ref.select, ref.select_ctx);
                } else {
                    try skipUnsupported(.list_view_builder, "ListView builder slot needs a .cell_builder value (set via ctx.listViewWithBuilder)");
                }
            },
            .list_view_items_panel => {
                const spec: ?[]const u8 = switch (value) {
                    .str => |s| s,
                    .text => |s| s,
                    else => null,
                };
                if (spec) |s| {
                    self.setItemsPanel(obj, s) catch {
                        try skipUnsupported(prop, "unknown ListView ItemsPanel spec (soft-skipped)");
                    };
                } else {
                    try skipUnsupported(prop, "ListView ItemsPanel needs a .str spec");
                }
            },
            .list_view_item_container_style => {
                const margin: [4]f32 = switch (value) {
                    .container_margin => |m| m,
                    .str => |token| blk: {
                        if (itemContainerHAlignToken(token)) |ha| {
                            self.setItemContainerStyleHAlign(obj, ha, "ListViewItem") catch {
                                try skipUnsupported(prop, "ListView ItemContainerStyle halign write failed (soft-skipped)");
                            };
                            return;
                        }
                        break :blk self.parseItemContainerMargin(token) catch {
                            try skipUnsupported(prop, "unknown ListView ItemContainerStyle spec (soft-skipped)");
                            return;
                        };
                    },
                    else => return skipUnsupported(.list_view_item_container_style, "expects Value.container_margin"),
                };
                self.setItemContainerStyleMargin(obj, margin, "ListViewItem") catch {
                    try skipUnsupported(prop, "ListView ItemContainerStyle write failed (soft-skipped)");
                };
            },
            .list_view_group_source => {
                if (value != .groups) return skipUnsupported(.list_view_group_source, "expects Value.groups");
                try self.setListViewGroupSource(id, obj, value.groups);
            },
            .list_view_group_header_builder => {
                if (value != .cell_builder) return skipUnsupported(.list_view_group_header_builder, "expects Value.cell_builder");
                try self.setListViewGroupHeaderBuilder(id, obj, value.cell_builder);
            },
            .list_view_sticky_group_headers => {
                if (value != .flag) return skipUnsupported(.list_view_sticky_group_headers, "expects Value.flag");
                try self.setStickyGroupHeaders(obj, value.flag != 0);
            },
            .items_host_builder => {
                if (value == .cell_builder) {
                    const ch = try self.ensureItemsHostChannel(id, obj);
                    try ch.setBuilder(value.cell_builder);
                } else if (value == .flag and value.flag == 0) {
                    if (self.items_host_channels.fetchRemove(id)) |kv| {
                        var ch = kv.value;
                        ch.deinit();
                    }
                } else {
                    try skipUnsupported(.items_host_builder, "ItemsHost builder needs a .cell_builder value");
                }
            },
            .tree_nodes, .tree_selected_key => {
                try skipUnsupported(prop, "TreeView nodes/selection are dispatched via generated slots 6/7");
            },
            .semantic_zoom_views => {
                try skipUnsupported(prop, "SemanticZoom views are dispatched via generated slots 3/4");
            },
            .generated => {
                const desc_index = self.generated_desc.get(id) orelse return error.GeneratedDescriptorMissing;
                const prop_slot = gen_slot orelse return error.GeneratedGenSlotMissing;
                const d = generated.descriptor(desc_index);
                if (std.mem.eql(u8, d.name, "XamlUICommand") and prop_slot == 4) {
                    if (value != .command_object) return self.skipUnsupportedOn(id, .generated, "XamlUICommand command expects .command_object value");
                    return self.setXamlUICommandObjectCommand(id, obj, value.command_object);
                }
                if (std.mem.eql(u8, d.name, "XamlUICommand") and prop_slot == 5) {
                    if (value != .command_accelerators) return self.skipUnsupportedOn(id, .generated, "XamlUICommand keyboard_accelerators expects .command_accelerators value");
                    return self.setCommandAccelerators(obj, value.command_accelerators);
                }
                if (generated.brushSetter(desc_index, prop_slot) != null) {
                    return self.setBrushSlotProp(id, prop_slot, value);
                }
                if (generated.structSetter(desc_index, prop_slot)) |spec| {
                    return self.setStructSlotProp(id, obj, spec, value);
                }
                if (try generated.putIrefBoolProp(obj, a, desc_index, prop_slot, value)) return;
                if (generated.itemsSourceSetter(desc_index, prop_slot) != null) {
                    return self.setItemsSourceSlotProp(id, obj, desc_index, prop_slot, value);
                }
                if (generated.selectorSetter(desc_index, prop_slot) != null) {
                    return self.setSelectorSlotProp(id, obj, desc_index, prop_slot, value);
                }
                if (generated.templateSetter(desc_index, prop_slot) != null) {
                    return self.setTemplateSlotProp(id, obj, desc_index, prop_slot, value);
                }
                if (generated.uriSetter(desc_index, prop_slot) != null) {
                    return self.setUriSlotProp(id, obj, desc_index, prop_slot, value);
                }
                if (generated.commandSetter(desc_index, prop_slot) != null) {
                    if (value != .command_object) return self.skipUnsupportedOn(id, .generated, "command DP expects .command_object value");
                    return self.setCommandObject(id, obj, value.command_object);
                }
                if (generated.fontFamilySetter(desc_index, prop_slot) != null) {
                    return self.setFontFamilySlotProp(id, obj, desc_index, prop_slot, value);
                }
                if (generated.iconSetter(desc_index, prop_slot) != null) {
                    return self.setIconSlotProp(id, obj, desc_index, prop_slot, value, false);
                }
                if (generated.iconSourceSetter(desc_index, prop_slot) != null) {
                    return self.setIconSlotProp(id, obj, desc_index, prop_slot, value, true);
                }
                if (generated.elementRefSetter(desc_index, prop_slot) != null) {
                    return self.setElementRefSlotProp(id, desc_index, prop_slot, value);
                }
                if (!geometryChildrenTargetOk(d.name, prop_slot, value)) {
                    try skipUnsupported(prop, "geometry child Value on a non-geometry target");
                    return;
                }
                if (std.mem.eql(u8, d.name, "TabView") and prop_slot == 10 and value == .text) {
                    self.setTabViewResources(id, obj, value.text) catch |e| {
                        self.warnTabViewResources(value.text, @errorName(e));
                    };
                    return;
                }
                if (std.mem.eql(u8, d.name, "AutoSuggestBox") and prop_slot == 0 and value == .text) {
                    if (tryQuery(obj, &gen.IID_IAutoSuggestBox, gen.IAutoSuggestBox_Vtbl)) |asb| {
                        var live = asb;
                        defer live.deinit();
                        var raw: ?abi.HSTRING = null;
                        try abi.check(live.vtbl.get_Text(live.ptr, &raw));
                        var same = false;
                        if (raw) |h| {
                            var cur = hstring.HString{ .handle = h };
                            defer cur.deinit();
                            if (cur.toUtf8(self.allocator)) |cur_utf8| {
                                defer self.allocator.free(cur_utf8);
                                same = std.mem.eql(u8, cur_utf8, value.text);
                            } else |_| {}
                        } else {
                            same = value.text.len == 0;
                        }
                        if (same) return;
                    }
                }
                if (std.mem.eql(u8, d.name, "TeachingTip") and
                    prop_slot == generated.Prop.teaching_tip.is_open and value == .flag)
                {
                    try self.setTeachingTipOpen(id, obj, value.flag != 0);
                    return;
                }
                if (d.children == .items_host and d.items_prop_slot != null and d.items_prop_slot.? == prop_slot) {
                    if (value == .items) {
                        if (std.mem.eql(u8, d.name, "AutoSuggestBox")) return self.setItemsRetiring(id, obj, value.items);
                        if (std.mem.eql(u8, d.name, "RadioButtons")) return self.setRadioButtonsItems(obj, value.items);
                        if (std.mem.eql(u8, d.name, "GridView") and self.cell_builders.contains(id)) {
                            const ch = try self.ensureListViewChannel(id, obj);
                            ch.setTokenTextMode(true);
                            if (self.cell_builders.get(id)) |ref| {
                                _ = ch.setBuilder(ref);
                                ch.setPayloadContext(self.cell_payload_views.get(id), ref.select, ref.select_ctx);
                            }
                            list_view_cells.setItems(ch, value.items) catch |e| {
                                std.debug.print("adapter: GridView CCC setItems failed: {s}\n", .{@errorName(e)});
                            };
                            const rebind = ch.takeBuilderRebind();
                            return self.applyCccItemsSource(id, obj, ch, value.items, rebind);
                        }
                        if (self.items_host_channels.getPtr(id)) |ch| {
                            ch.setItems(value.items) catch |e| {
                                std.debug.print("adapter: ItemsHost setItems failed: {s}\n", .{@errorName(e)});
                            };
                            return;
                        }
                        return self.setItems(id, obj, value.items);
                    }
                }
                if (std.mem.eql(u8, d.name, "SelectorBar") and
                    prop_slot == generated.Prop.selector_bar.selected_item and value == .flag)
                {
                    return self.setSelectorBarSelected(obj, value.flag);
                }
                if (d.children == .native_items and d.items_prop_slot != null and d.items_prop_slot.? == prop_slot) {
                    if (value == .items) {
                        if (std.mem.eql(u8, d.name, "Pivot")) return self.setPivotItems(obj, value.items);
                        if (std.mem.eql(u8, d.name, "TabView")) return self.setTabViewItems(obj, value.items);
                        if (std.mem.eql(u8, d.name, "MenuFlyout")) return self.setMenuFlyoutItems(id, obj, value.items);
                        if (std.mem.eql(u8, d.name, "CommandBar")) return self.setCommandBarItems(id, obj, value.items);
                        if (std.mem.eql(u8, d.name, "CommandBarFlyout")) return self.setCommandBarFlyoutItems(id, obj, value.items);
                        if (std.mem.eql(u8, d.name, "MenuBar")) return self.setMenuBarItems(obj, value.items);
                        return self.setSelectorBarItems(obj, value.items);
                    }
                    if (value == .styled_items) {
                        const s = value.styled_items;
                        if (std.mem.eql(u8, d.name, "SelectorBar")) return self.setSelectorBarStyledItems(obj, s);
                        if (std.mem.eql(u8, d.name, "Pivot")) return self.setPivotStyledItems(obj, s);
                        if (std.mem.eql(u8, d.name, "TabView")) return self.setTabViewStyledItems(obj, s);
                        return skipUnsupported(prop, "styled_items only on SelectorBar/Pivot/TabView");
                    }
                    if (value == .menu_items) {
                        if (std.mem.eql(u8, d.name, "MenuFlyout")) return self.setMenuFlyoutItemsWith(id, obj, value.menu_items);
                        if (std.mem.eql(u8, d.name, "MenuBar")) return self.setMenuBarItemsWith(id, obj, value.menu_items);

                        if (std.mem.eql(u8, d.name, "MenuBarItem")) return self.setMenuBarItemItemsWith(id, obj, value.menu_items);
                        if (std.mem.eql(u8, d.name, "CommandBar")) return self.setCommandBarItemsWith(id, obj, value.menu_items);
                        if (std.mem.eql(u8, d.name, "CommandBarFlyout")) return self.setCommandBarFlyoutItemsWith(id, obj, value.menu_items);
                        if (!menu_items.isMenuTarget(d.name))
                            try skipUnsupported(.generated, "menu_items on a non-menu target");
                        return;
                    }
                }
                if (value == .nav_tabs) {
                    if (std.mem.eql(u8, d.name, "Pivot") or std.mem.eql(u8, d.name, "TabView"))
                        return self.setNavTabs(id, obj, std.mem.eql(u8, d.name, "TabView"), value.nav_tabs);
                    if (std.mem.eql(u8, d.name, "SelectorBar"))
                        return self.setSelectorBarItemsWithIcons(obj, value.nav_tabs);
                    return skipUnsupported(prop, "nav_tabs is only valid on Pivot/TabView/SelectorBar");
                }
                if (value == .nav_item_specs) {
                    if (std.mem.eql(u8, d.name, "NavigationView") and (prop_slot == 12 or prop_slot == 14))
                        return self.setNavItemSpecs(id, obj, prop_slot == 14, value.nav_item_specs);
                    return skipUnsupported(prop, "nav_item_specs is only valid on NavigationView menu/footer slots");
                }
                if (std.mem.eql(u8, d.name, "TabView") and (prop_slot == 8 or prop_slot == 9)) {
                    if (value != .tab_strip)
                        return skipUnsupported(.generated, "TabView strip slot expects Value.tab_strip");
                    return self.setTabStripSlot(id, obj, prop_slot == 8, value.tab_strip.build);
                }
                if (std.mem.eql(u8, d.name, "BreadcrumbBar") and prop_slot == 0) {
                    if (value == .items) return self.setBreadcrumbItems(id, obj, value.items);
                }
                if (std.mem.eql(u8, d.name, "AnnotatedScrollBar") and prop_slot == 1) {
                    if (value != .annotated_scroll_controller_link)
                        return skipUnsupported(.generated, "AnnotatedScrollBar link slot expects Value.annotated_scroll_controller_link");
                    return self.recordScrollControllerLink(id, value.annotated_scroll_controller_link);
                }
                if (std.mem.eql(u8, d.name, "AnnotatedScrollBar") and prop_slot == 2) {
                    if (value != .annotated_labels)
                        return skipUnsupported(.generated, "AnnotatedScrollBar labels slot expects Value.annotated_labels");
                    return self.setAnnotatedLabels(obj, value.annotated_labels);
                }
                if (std.mem.eql(u8, d.name, "NavigationView")) {
                    if (prop_slot == 12) {
                        if (value == .nav_items) return self.setNavItems(id, obj, value.nav_items);
                    }
                    if (prop_slot == 13) {
                        if (value == .flag) return self.setNavSelected(obj, value.flag);
                    }
                    if (prop_slot == 14) {
                        if (value == .nav_items) return self.setNavFooterItems(id, obj, value.nav_items);
                    }
                }
                if (std.mem.eql(u8, d.name, "ToolTip") and prop_slot == 3) {
                    if (value == .rect) {
                        const boxed = try self.boxRectIref(value.rect);
                        defer comRelease(boxed);
                        var tip = try queryInterface(obj, &gen.IID_IToolTip, gen.IToolTip_Vtbl);
                        defer tip.deinit();
                        try abi.check(tip.vtbl.put_PlacementRect(tip.ptr, boxed));
                        return;
                    }
                    return skipUnsupported(.generated, "ToolTip.PlacementRect expects rect");
                }
                if (std.mem.eql(u8, d.name, "BitmapIconSource") and prop_slot == 0) {
                    if (value == .text) return self.setBitmapIconUri(obj, value.text);
                }
                if (std.mem.eql(u8, d.name, "BitmapIcon") and prop_slot == 0) {
                    if (value == .text) return self.setBitmapIconControlUri(obj, value.text);
                }
                if (std.mem.eql(u8, d.name, "ImageIcon") and prop_slot == 0) {
                    if (value == .text) return self.setImageIconSource(obj, value.text);
                }
                if (std.mem.eql(u8, d.name, "ImageIconSource") and prop_slot == 0) {
                    if (value == .text) return self.setImageIconSourceImage(obj, value.text);
                }
                if (std.mem.eql(u8, d.name, "SystemBackdropElement")) {
                    if (prop_slot == 0) {
                        if (value == .text) return self.setSystemBackdrop(obj, value.text);
                        return skipUnsupported(.generated, "SystemBackdropElement.SystemBackdrop expects text");
                    }
                    if (prop_slot == 1) {
                        if (value == .text) return self.setSystemBackdropCornerRadius(obj, value.text);
                        return skipUnsupported(.generated, "SystemBackdropElement.CornerRadius expects text");
                    }
                }
                if (std.mem.eql(u8, d.name, "HyperlinkButton") and prop_slot == 0) {
                    if (value == .text) return self.setHyperlinkUri(obj, value.text);
                }
                if (std.mem.eql(u8, d.name, "WebView2") and
                    prop_slot == generated.Prop.web_view2.source and value == .text)
                {
                    return self.setWebView2Source(obj, value.text);
                }
                if (std.mem.eql(u8, d.name, "MediaPlayerElement")) {
                    if (prop_slot == generated.Prop.media_player_element.source and value == .text)
                        return self.setMediaSource(obj, value.text);
                    if (prop_slot == generated.Prop.media_player_element.is_full_window) {
                        const want: ?bool = switch (value) {
                            .opt_bool => |b| b,
                            .flag => |f| f != 0,
                            else => null,
                        };
                        return self.setMediaPlayback(obj, want);
                    }
                }
                if (std.mem.eql(u8, d.name, "MapControl")) {
                    if (prop_slot == generated.Prop.map_control.center and value == .text)
                        return self.setMapCenter(obj, value.text);
                    if (prop_slot == generated.Prop.map_control.layers and value == .text)
                        return self.setMapLayers(obj, value.text);
                }
                if (std.mem.eql(u8, d.name, "MapIcon") and
                    prop_slot == generated.Prop.map_icon.location and value == .text)
                {
                    return self.setMapIconLocation(obj, value.text);
                }
                if (std.mem.eql(u8, d.name, "MapElementsLayer") and
                    prop_slot == generated.Prop.map_elements_layer.map_elements and value == .text)
                {
                    return self.setMapElementsLayerElements(obj, value.text);
                }
                if (std.mem.eql(u8, d.name, "PathIcon") and prop_slot == 0) {
                    if (value == .text) return self.setPathIconData(id, value.text);
                }
                if (std.mem.eql(u8, d.name, "Path") and prop_slot == 0) {
                    if (value == .text) return self.setPathIconData(id, value.text);
                    if (value == .geometry_group) return self.setPathGeometryGroup(obj, value.geometry_group);
                }
                if (std.mem.eql(u8, d.name, "Polyline") and prop_slot == 1) {
                    if (value == .text) return self.setPointsData(id, value.text, false);
                }
                if (std.mem.eql(u8, d.name, "Polygon") and prop_slot == 1) {
                    if (value == .text) return self.setPointsData(id, value.text, true);
                }
                if (std.mem.eql(u8, d.name, "ToggleButton") and prop_slot == 1) {
                    const tri: ?bool = switch (value) {
                        .opt_bool => |b| b,
                        .flag => |f| f != 0,
                        else => null,
                    };
                    return self.setToggleIsChecked(obj, tri);
                }
                if (std.mem.eql(u8, d.name, "SplitButton") and prop_slot <= 2) {
                    try skipUnsupported(prop, "SplitButton object DP (Flyout/Command/CommandParameter) not expressible");
                    return;
                }
                if (std.mem.eql(u8, d.name, "ColorPicker") and prop_slot == 18) {
                    if (value == .text) return setColorPickerColor(obj, value.text);
                }
                if (std.mem.eql(u8, d.name, "ColorPicker") and prop_slot == 19) {
                    try skipUnsupported(prop, "ColorPicker.PreviousColor IReference<Color> not expressible");
                    return;
                }
                if (std.mem.eql(u8, d.name, "DatePicker") and
                    (prop_slot == 3 or prop_slot == 10 or prop_slot == 11 or prop_slot == 14))
                {
                    if (value == .datetime) return self.setDatePickerDate(obj, prop_slot, value.datetime);
                    try skipUnsupported(prop, "DatePicker date slot needs .datetime value");
                    return;
                }
                if (std.mem.eql(u8, d.name, "GridView") and prop_slot == 0) {
                    if (value == .flag) return self.setListViewSelectionMode(obj, value.flag);
                }
                if ((std.mem.eql(u8, d.name, "GridView") or std.mem.eql(u8, d.name, "GridViewPanel")) and prop_slot >= 3 and prop_slot <= 5) {
                    if (value == .opt_bool) return self.setListViewBaseBoolDp(obj, prop_slot, value.opt_bool orelse false);
                    try skipUnsupported(prop, "GridView ListViewBase bool DP needs an .opt_bool value");
                    return;
                }
                if ((std.mem.eql(u8, d.name, "GridView") or std.mem.eql(u8, d.name, "GridViewPanel")) and prop_slot == 6) {
                    if (value == .container_margin) {
                        return self.setItemContainerStyleMargin(obj, value.container_margin, "GridViewItem");
                    }
                    try skipUnsupported(prop, "GridView.ItemContainerStyle needs a .container_margin value");
                    return;
                }
                if (std.mem.eql(u8, d.name, "GridView") and prop_slot == 2) {
                    if (value == .cell_builder) {
                        self.recordCellBuilder(id, value.cell_builder);
                        const ch = try self.ensureListViewChannel(id, obj);
                        _ = ch.setBuilder(value.cell_builder);
                        return;
                    }
                    try skipUnsupported(prop, "GridView.ItemTemplate needs a cell_builder value (set via ctx.gridViewWithBuilder)");
                    return;
                }
                if (std.mem.eql(u8, d.name, "FlipView") and prop_slot == 2) {
                    if (value == .cell_builder) {
                        const ch = try self.ensureItemsHostChannel(id, obj);
                        try ch.setBuilder(value.cell_builder);
                        return;
                    }
                    try skipUnsupported(prop, "FlipView.ItemTemplate needs a .cell_builder value (ItemsHost channel)");
                    return;
                }
                if (std.mem.eql(u8, d.name, "ItemsRepeater") and prop_slot >= 2 and prop_slot <= 3) {
                    if (value == .items) {
                        self.setupItemsRepeater(id, obj, value.items, null) catch |e| {
                            std.debug.print("adapter: ItemsRepeater setup failed: {s}\n", .{@errorName(e)});
                        };
                        return;
                    }
                    if (value == .keyed_items) {
                        self.setupItemsRepeater(id, obj, value.keyed_items.items, value.keyed_items) catch |e| {
                            std.debug.print("adapter: ItemsRepeater setup failed: {s}\n", .{@errorName(e)});
                        };
                        return;
                    }
                    if (value == .cell_builder and prop_slot == 3) {
                        self.recordCellBuilder(id, value.cell_builder);
                        return;
                    }
                    try skipUnsupported(prop, "ItemsRepeater.ItemTemplate needs IElementFactory (set via items)");
                    return;
                }
                if (std.mem.eql(u8, d.name, "ItemsRepeater") and prop_slot == 4) {
                    if (value == .text) {
                        try self.setItemsRepeaterLayout(id, obj, value.text);
                        return;
                    }
                    try skipUnsupported(prop, "ItemsRepeater.Layout needs a .text spec");
                    return;
                }
                if (std.mem.eql(u8, d.name, "ItemsView") and prop_slot == 2) {
                    if (value == .items) {
                        self.setupItemsView(id, obj, value.items, null) catch |e| {
                            std.debug.print("adapter: ItemsView setup failed: {s}\n", .{@errorName(e)});
                        };
                        return;
                    }
                    if (value == .keyed_items) {
                        self.setupItemsView(id, obj, value.keyed_items.items, value.keyed_items) catch |e| {
                            std.debug.print("adapter: ItemsView setup failed: {s}\n", .{@errorName(e)});
                        };
                        return;
                    }
                }
                if (std.mem.eql(u8, d.name, "ItemsView") and prop_slot == 4) {
                    if (value == .text) {
                        try self.setItemsViewLayout(id, obj, value.text);
                        return;
                    }
                }
                if (std.mem.eql(u8, d.name, "ItemsView") and prop_slot == 3) {
                    if (value == .cell_builder) {
                        self.recordCellBuilder(id, value.cell_builder);
                        return;
                    }
                    try skipUnsupported(prop, "ItemsView.ItemTemplate needs a cell_builder value (set via itemsViewWithBuilder)");
                    return;
                }
                if (std.mem.eql(u8, d.name, "TreeView") and prop_slot == 3) {
                    if (self.tree_channels.contains(id)) return;
                    if (value == .items) return self.setTreeViewSource(id, obj, value.items);
                }
                if (std.mem.eql(u8, d.name, "TreeView") and prop_slot == 4) {
                    if (value == .cell_builder) {
                        self.recordCellBuilder(id, value.cell_builder);
                        const ch = self.ensureTreeChannel(id, obj) catch return;
                        ch.install(value.cell_builder) catch |e| {
                            std.debug.print("adapter: TreeView channel install failed: {s}\n", .{@errorName(e)});
                        };
                        return;
                    }
                    try skipUnsupported(prop, "TreeView.ItemTemplate needs a .cell_builder value");
                    return;
                }
                if (std.mem.eql(u8, d.name, "TreeView") and prop_slot == 5) {
                    if (value == .text or value == .str) {
                        if (self.tree_channels.getPtr(id)) |ch| {
                            ch.setSelectedKey(if (value == .text) value.text else value.str);
                        }
                        return;
                    }
                    try skipUnsupported(prop, "TreeView.SelectedNode needs a key string");
                    return;
                }
                if (std.mem.eql(u8, d.name, "TreeView") and prop_slot == 6) {
                    if (value == .tree_nodes) {
                        const ch = self.ensureTreeChannel(id, obj) catch return;
                        if (self.cell_builders.get(id)) |b| {
                            ch.install(b) catch |e| {
                                std.debug.print("adapter: TreeView channel install failed: {s}\n", .{@errorName(e)});
                            };
                        }
                        ch.applyNodes(value.tree_nodes) catch |e| {
                            std.debug.print("adapter: TreeView applyNodes failed: {s}\n", .{@errorName(e)});
                        };
                        return;
                    }
                    try skipUnsupported(prop, "TreeView.nodes needs a .tree_nodes value");
                    return;
                }
                if (std.mem.eql(u8, d.name, "TreeView") and prop_slot == 7) {
                    if (value == .str or value == .text) {
                        if (self.tree_channels.getPtr(id)) |ch| {
                            ch.setSelectedKey(if (value == .str) value.str else value.text);
                        }
                        return;
                    }
                    try skipUnsupported(prop, "TreeView.selected_key needs a .str key");
                    return;
                }
                if (std.mem.eql(u8, d.name, "AutoSuggestBox") and prop_slot == 9) {
                    if (value == .text) return self.setAutoSuggestQueryIcon(obj, value.text);
                }
                if (std.mem.eql(u8, d.name, "AutoSuggestBox") and prop_slot == 10) {
                    try skipUnsupported(prop, "AutoSuggestBox.TextBoxStyle is an object DP");
                    return;
                }
                if (std.mem.eql(u8, d.name, "NumberBox") and prop_slot == 15) {
                    if (value == .text) return self.setNumberBoxFormatter(obj, value.text);
                    try skipUnsupported(prop, "NumberBox.NumberFormatter expects Value.text spec");
                    return;
                }
                if (std.mem.eql(u8, d.name, "NumberBox") and prop_slot >= 16) {
                    try skipUnsupported(prop, "NumberBox template/flyout/brush are object DPs");
                    return;
                }
                if (std.mem.eql(u8, d.name, "PasswordBox") and prop_slot >= 10) {
                    try skipUnsupported(prop, "PasswordBox template/brush/InputScope/flyout are object DPs");
                    return;
                }
                if (std.mem.eql(u8, d.name, "RichEditBox") and (prop_slot == 6 or prop_slot == 8 or prop_slot == 10 or prop_slot == 13 or prop_slot == 18)) {
                    try skipUnsupported(prop, "RichEditBox object DPs need brush/template/flyout construction");
                    return;
                }
                if (std.mem.eql(u8, d.name, "RichTextBlock")) {
                    if (prop_slot == 1) {
                        const ff = try self.fontFamily(value.text);
                        try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_FontFamily", ff);
                        return;
                    }
                    if (prop_slot == 2 or prop_slot == 5 or prop_slot == 9 or prop_slot == 16) {
                        try skipUnsupported(prop, "RichTextBlock struct/brush object DP needs typed setter");
                        return;
                    }
                }
                if (std.mem.eql(u8, d.name, "CalendarDatePicker") and
                    (prop_slot == 0 or prop_slot == 5 or prop_slot == 6 or prop_slot == 9 or prop_slot == 10))
                {
                    try skipUnsupported(prop, "CalendarDatePicker Date/IReference + template/style/DateTime DP not expressible");
                    return;
                }
                if (std.mem.eql(u8, d.name, "CalendarView") and (prop_slot == 9 or prop_slot == 10)) {
                    try skipUnsupported(prop, "CalendarView MaxDate/MinDate DateTime struct DP not expressible");
                    return;
                }
                if (std.mem.eql(u8, d.name, "TimePicker") and (prop_slot == 4 or prop_slot == 6)) {
                    if (value == .timespan) return self.setTimePickerTime(obj, prop_slot, value.timespan);
                    try skipUnsupported(prop, "TimePicker time slot needs .timespan value");
                    return;
                }
                if (std.mem.eql(u8, d.name, "TimePicker") and prop_slot == 1) {
                    try skipUnsupported(prop, "TimePicker HeaderTemplate object DP not expressible");
                    return;
                }
                if (std.mem.eql(u8, d.name, "ContentDialog") and
                    (prop_slot == 1 or prop_slot == 6 or prop_slot == 7 or prop_slot == 8 or
                        prop_slot == 11 or prop_slot == 12 or prop_slot == 13))
                {
                    try skipUnsupported(prop, "ContentDialog command/style/template object DP not expressible");
                    return;
                }
                if (std.mem.eql(u8, d.name, "Flyout") and prop_slot == 8) {
                    try skipUnsupported(prop, "Flyout.FlyoutPresenterStyle is a Style object DP");
                    return;
                }
                if (std.mem.eql(u8, d.name, "Popup") and (prop_slot == 6 or prop_slot == 8)) {
                    try skipUnsupported(prop, "Popup PlacementTarget/SystemBackdrop object DP not expressible");
                    return;
                }
                if (std.mem.eql(u8, d.name, "TeachingTip") and
                    (prop_slot == 3 or prop_slot == 6 or prop_slot == 7 or prop_slot == 10 or
                        prop_slot == 11 or prop_slot == 13 or prop_slot == 18))
                {
                    try skipUnsupported(prop, "TeachingTip Target/commands/styles/Thickness/IconSource not expressible");
                    return;
                }
                if (std.mem.eql(u8, d.name, "RelativePanel") and prop_slot >= 1 and prop_slot <= 4) {
                    try skipUnsupported(prop, "RelativePanel BorderBrush/Thickness/CornerRadius/Padding not expressible");
                    return;
                }
                if (std.mem.eql(u8, d.name, "AcrylicBrush") and prop_slot == 0) {
                    if (value == .text) return setAcrylicTintColor(obj, value.text);
                }
                if (std.mem.eql(u8, d.name, "AcrylicBrush") and (prop_slot == 2 or prop_slot == 4)) {
                    try skipUnsupported(prop, "AcrylicBrush TintTransitionDuration/TintLuminosityOpacity need struct/IReference setters");
                    return;
                }
                if (std.mem.eql(u8, d.name, "AnimatedIcon") and prop_slot <= 1) {
                    if (value != .text) return skipUnsupported(prop, "AnimatedIcon source expects a visual-source name text");
                    animated_icon.putVisualSource(obj, value.text, prop_slot == 1);
                    return;
                }
                if (std.mem.eql(u8, d.name, "Polyline") and prop_slot == 1) {
                    try skipUnsupported(prop, "Polyline.Points needs a PointCollection bridge");
                    return;
                }
                if (std.mem.eql(u8, d.name, "Path") and prop_slot == 0) {
                    try skipUnsupported(prop, "Path.Data needs a Geometry value-object bridge");
                    return;
                }
                if (std.mem.eql(u8, d.name, "GeometryGroup") and prop_slot == 1) {
                    if (value == .geometry_children) return self.setGeometryGroupChildren(obj, value.geometry_children);
                    try skipUnsupported(prop, "GeometryGroup.Children needs a .geometry_children value");
                    return;
                }
                if (std.mem.eql(u8, d.name, "PersonPicture") and prop_slot == 9) {
                    if (value == .text) return self.setPersonPictureProfile(obj, value.text);
                    try skipUnsupported(prop, "PersonPicture.ProfilePicture needs an ImageSource URI string");
                    return;
                }
                if (std.mem.eql(u8, d.name, "PersonPicture") and (prop_slot == 2 or prop_slot == 5)) {
                    try skipUnsupported(prop, "PersonPicture.BadgeImageSource/Contact need object bridges");
                    return;
                }
                if (std.mem.eql(u8, d.name, "ToggleSplitButton") and prop_slot == 0) {
                    const nv: bool = switch (value) {
                        .flag => |f| f != 0,
                        .opt_bool => |b| b orelse false,
                        else => false,
                    };
                    var tsb = try queryInterface(obj, &gen.IID_IToggleSplitButton, gen.IToggleSplitButton_Vtbl);
                    defer tsb.deinit();
                    var cur: bool = false;
                    try abi.check(tsb.vtbl.get_IsChecked(tsb.ptr, &cur));
                    if (cur == nv) return;
                    try abi.check(tsb.vtbl.put_IsChecked(tsb.ptr, nv));
                    return;
                }
                if (std.mem.eql(u8, d.name, "RadioButtons") and prop_slot == 0) {
                    const nv: i32 = switch (value) {
                        .flag => |f| f,
                        else => return,
                    };
                    var rb = try queryInterface(obj, &gen.IID_IRadioButtons, gen.IRadioButtons_Vtbl);
                    defer rb.deinit();
                    var cur: i32 = -1;
                    _ = rb.vtbl.get_SelectedIndex(rb.ptr, &cur);
                    if (cur == nv) return;
                    try abi.check(rb.vtbl.put_SelectedIndex(rb.ptr, nv));
                    return;
                }
                if (std.mem.eql(u8, d.name, "AppBarButton") and prop_slot == 5) {
                    if (value == .command_object)
                        return self.setCommandObject(id, obj, value.command_object);
                    try skipUnsupported(prop, "AppBarButton.command needs a .command_object spec");
                    return;
                }
                if (std.mem.eql(u8, d.name, "AppBarButton") and prop_slot == 6) {
                    if (value == .icon_element)
                        return self.setAppBarButtonIcon(obj, value.icon_element);
                    try skipUnsupported(prop, "AppBarButton.icon needs an .icon_element spec");
                    return;
                }
                if (std.mem.eql(u8, d.name, "AppBarToggleButton") and prop_slot == 5) {
                    const tri: ?bool = switch (value) {
                        .opt_bool => |b| b,
                        .flag => |f| f != 0,
                        else => null,
                    };
                    return self.setToggleIsChecked(obj, tri);
                }
                if (std.mem.eql(u8, d.name, "SwipeControl") and prop_slot <= 3) {
                    if (value != .swipe_items) {
                        try skipUnsupported(prop, "SwipeControl items slot needs a .swipe_items spec");
                        return;
                    }
                    self.setSwipeControlItems(obj, prop_slot, value.swipe_items) catch |e| {
                        std.debug.print("adapter: SwipeControl slot {d} soft-skip ({s})\n", .{ prop_slot, @errorName(e) });
                        try skipUnsupported(prop, "invalid SwipeItems spec (soft-skipped)");
                    };
                    return;
                }
                if (std.mem.eql(u8, d.name, "XamlUICommand") and (prop_slot == 3 or prop_slot == 4)) {
                    try skipUnsupported(prop, "XamlUICommand.IconSource/Command are object DPs");
                    return;
                }
                if (std.mem.eql(u8, d.name, "GridViewPanel") and prop_slot == 0) {
                    try self.setGridViewItemsPanel(obj, value.flag);
                    return;
                }
                if ((std.mem.eql(u8, d.name, "GridViewPanel") and prop_slot == 1) or
                    (std.mem.eql(u8, d.name, "FlipView") and prop_slot == 3))
                {
                    if (value == .text) {
                        self.setItemsPanel(obj, value.text) catch {
                            try skipUnsupported(prop, "unknown ItemsPanel spec (soft-skipped)");
                        };
                    } else {
                        try skipUnsupported(prop, "ItemsPanel slot needs a .text spec");
                    }
                    return;
                }
                if (std.mem.eql(u8, d.name, "RichEditBox")) {
                    const mo = generated.ManualOp.rich_edit_box;
                    switch (prop_slot) {
                        mo.document_text => {
                            if (value != .text) return error.InvalidRichEditDocumentText;
                            try self.setRichEditDocumentText(obj, value.text);
                            return;
                        },
                        mo.selection_text => {
                            if (value != .text) return error.InvalidRichEditSelectionText;
                            self.setRichEditSelectionText(obj, value.text) catch |e| {
                                try self.skipUnsupportedOn(id, prop, @errorName(e));
                            };
                            return;
                        },
                        mo.selection_foreground_color => {
                            if (value != .color) return error.InvalidRichEditSelectionColor;
                            self.setRichEditSelectionColor(obj, value.color) catch |e| {
                                try self.skipUnsupportedOn(id, prop, @errorName(e));
                            };
                            return;
                        },
                        mo.paragraph_list_type => {
                            if (value != .flag) return error.InvalidRichEditListType;
                            self.setRichEditListType(obj, value.flag) catch |e| {
                                try self.skipUnsupportedOn(id, prop, @errorName(e));
                            };
                            return;
                        },
                        mo.math_mode => {
                            if (value != .flag) return error.InvalidRichEditMathMode;
                            try self.setRichEditMathMode(obj, value.flag);
                            return;
                        },
                        mo.math => {
                            if (value != .text) return error.InvalidRichEditMath;
                            try self.setRichEditMath(obj, value.text);
                            return;
                        },
                        else => {},
                    }
                }
                if (std.mem.eql(u8, d.name, "PipsPager") and prop_slot >= 7 and prop_slot <= 10) {
                    if (value != .pip_style) {
                        try skipUnsupported(prop, "PipsPager sub-style slot needs a .pip_style value");
                        return;
                    }
                    self.setPipsPagerPipStyle(obj, prop_slot, value.pip_style) catch |e| {
                        if (e == error.InvalidPipStyleSpec or e == error.InvalidPipsPagerStyleSlot) {
                            try skipUnsupported(prop, "PipsPager sub-style spec invalid (soft-skipped)");
                            return;
                        }
                        return e;
                    };
                    return;
                }
                if (std.mem.eql(u8, d.name, "SemanticZoom") and (prop_slot == 3 or prop_slot == 4)) {
                    if (value != .semantic_zoom_views) {
                        try skipUnsupported(prop, "SemanticZoom view slot needs a .semantic_zoom_views value");
                        return;
                    }
                    try self.semantic_zoom_links.upsert(self.allocator, id, value.semantic_zoom_views);
                    return;
                }
                if ((std.mem.eql(u8, d.name, "Polyline") and prop_slot == 2) or
                    (std.mem.eql(u8, d.name, "Path") and prop_slot == 1))
                {
                    if (value != .number) {
                        try skipUnsupported(prop, "StrokeThickness slot needs a .number value");
                        return;
                    }
                }
                if (std.mem.eql(u8, d.name, "BitmapIcon") and prop_slot == 1 and value == .flag) {
                    var bi = queryInterface(obj, &gen.IID_IBitmapIcon, gen.IBitmapIcon_Vtbl) catch {
                        try skipUnsupported(prop, "BitmapIcon.ShowAsMonochrome QI failed");
                        return;
                    };
                    defer bi.deinit();
                    try abi.check(bi.vtbl.put_ShowAsMonochrome(bi.ptr, value.flag != 0));
                    var live_uri: ?*anyopaque = null;
                    abi.check(bi.vtbl.get_UriSource(bi.ptr, &live_uri)) catch {
                        return;
                    };
                    const uri_obj = live_uri orelse {
                        return;
                    };
                    defer comRelease(uri_obj);
                    const IID_IStringable = abi.Guid.initString("96369f54-8eb6-48f0-abce-c1b211e627c3");
                    const IStringable_Vtbl = extern struct {
                        base: abi.IInspectable_Vtbl,
                        ToString: *const fn (*anyopaque, *?abi.HSTRING) callconv(.winapi) abi.HRESULT,
                    };
                    var stringable = queryInterface(uri_obj, &IID_IStringable, IStringable_Vtbl) catch {
                        try abi.check(bi.vtbl.put_UriSource(bi.ptr, live_uri));
                        return;
                    };
                    defer stringable.deinit();
                    var abs_hs: ?abi.HSTRING = null;
                    abi.check(stringable.vtbl.ToString(stringable.ptr, &abs_hs)) catch {
                        try abi.check(bi.vtbl.put_UriSource(bi.ptr, live_uri));
                        return;
                    };
                    const hs = abs_hs orelse {
                        try abi.check(bi.vtbl.put_UriSource(bi.ptr, live_uri));
                        return;
                    };
                    var borrowed = hstring.HString{ .handle = hs };
                    defer borrowed.deinit();
                    const abs_uri = borrowed.toUtf8(a) catch {
                        try abi.check(bi.vtbl.put_UriSource(bi.ptr, live_uri));
                        return;
                    };
                    defer a.free(abs_uri);
                    const new_uri = try createDslUri(a, abs_uri);
                    defer comRelease(new_uri);
                    try abi.check(bi.vtbl.put_UriSource(bi.ptr, new_uri));
                    return;
                }
                try generated.setProp(obj, a, desc_index, prop_slot, value);
            },
        }
    }

    fn setNavItems(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, items: []const ir.NavItem) !void {
        var nv = try queryInterface(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl);
        defer nv.deinit();
        var raw_menu: ?*anyopaque = null;
        try abi.check(nv.vtbl.get_MenuItems(nv.ptr, &raw_menu));
        var menu = collections.IVector.init(raw_menu.?, abi.currentThreadId());
        defer menu.deinit();
        _ = menu.vtbl.Clear(menu.ptr);
        try self.appendNavItems(id, navAreaKey(id, 12), &menu, items);
    }

    fn setNavFooterItems(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, items: []const ir.NavItem) !void {
        var nv = try queryInterface(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl);
        defer nv.deinit();
        var raw_footer: ?*anyopaque = null;
        try abi.check(nv.vtbl.get_FooterMenuItems(nv.ptr, &raw_footer));
        var footer = collections.IVector.init(raw_footer.?, abi.currentThreadId());
        defer footer.deinit();
        _ = footer.vtbl.Clear(footer.ptr);
        try self.appendNavItems(id, navAreaKey(id, 14), &footer, items);
    }

    fn navChildHostSet(self: *WinUiAdapter, id: ObjectId, parent_path: u64) !*nav_item_host.NavItemHostSet {
        const gop = try self.nav_child_hosts.getOrPut(navChildAreaKey(id, parent_path));
        if (!gop.found_existing) gop.value_ptr.* = nav_item_host.NavItemHostSet.init(self.allocator);
        return gop.value_ptr;
    }

    fn acquireNavChildHost(self: *WinUiAdapter, set: *nav_item_host.NavItemHostSet, key: []const u8) !*nav_item_host.NavItemHost {
        if (set.find(key)) |h| return h;
        const h = try nav_item_host.NavItemHost.create(self.allocator, key, .nav_view_item);
        errdefer h.deinit();
        try set.put(h);
        return h;
    }

    fn retireUnusedNavChildHosts(self: *WinUiAdapter, set: *nav_item_host.NavItemHostSet, keys: []const []const u8, content_mask: []const bool) void {
        var i: usize = 0;
        while (i < set.hosts.items.len) {
            const h = set.hosts.items[i];
            var keep = false;
            for (keys, 0..) |k, n| {
                if (content_mask[n] and std.mem.eql(u8, h.key, k)) {
                    keep = true;
                    break;
                }
            }
            if (!keep) {
                _ = set.hosts.orderedRemove(i);
                set.retired.append(self.allocator, h) catch h.deinit();
            } else i += 1;
        }
    }

    fn appendNavItems(self: *WinUiAdapter, id: ObjectId, parent_path: u64, menu: *collections.IVector, items: []const ir.NavItem) anyerror!void {
        const keys = try self.allocator.alloc([]const u8, items.len);
        defer self.allocator.free(keys);
        const mask = try self.allocator.alloc(bool, items.len);
        defer self.allocator.free(mask);

        for (items, 0..) |item, i| {
            keys[i] = if (item.tag.len != 0) item.tag else item.label;
            mask[i] = item.content != null and !item.separator and !item.is_header;
            try self.appendNavItemChild(id, parent_path, menu, item, @intCast(i), keys[i]);
        }

        if (self.nav_child_hosts.getPtr(navChildAreaKey(id, parent_path))) |set|
            self.retireUnusedNavChildHosts(set, keys, mask);
    }

    fn appendNavItemChild(self: *WinUiAdapter, id: ObjectId, parent_path: u64, menu: *collections.IVector, item: ir.NavItem, index: i32, key: []const u8) anyerror!void {
        if (item.separator) {
            const native = try self.makeNavSeparator(item.apply_style);
            defer comRelease(native);
            const hr = menu.vtbl.Append(menu.ptr, native);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
            return;
        }
        if (item.is_header) {
            const native = try self.makeGeneratedNavHeader(item);
            defer comRelease(native);
            const hr = menu.vtbl.Append(menu.ptr, native);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
            return;
        }

        var native: *anyopaque = undefined;
        var host_owned = false;
        if (item.content != null) {
            const set = try self.navChildHostSet(id, parent_path);
            const host = try self.acquireNavChildHost(set, key);
            try host.update(index, .{
                .header = item.label,
                .key = key,
                .content = item.content,
                .tooltip = item.tooltip,
                .selects_on_invoked = item.selects_on_invoked,
                .badge = item.badge,
                .automation_name = item.automation_name,
                .apply_style = item.apply_style,
            });
            native = host.item;
            host_owned = true;
            if (item.icon_animated.len != 0) {
                const icon = try self.makeAnimatedNavIcon(item.icon_animated, item.fallback_glyph);
                defer comRelease(icon);
                try putOn(native, &gen.IID_INavigationViewItem, gen.INavigationViewItem_Vtbl, "put_Icon", icon);
            } else if (item.icon != 0) {
                const icon = try self.makeSymbolIcon(item.icon);
                defer comRelease(icon);
                try putOn(native, &gen.IID_INavigationViewItem, gen.INavigationViewItem_Vtbl, "put_Icon", icon);
            }
        } else {
            native = try self.makeNavItem(item);
        }
        defer if (!host_owned) comRelease(native);
        const hr = menu.vtbl.Append(menu.ptr, native);
        if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);

        if (item.children.len != 0) {
            var nv2 = try queryInterface(native, &gen.IID_INavigationViewItem2, gen.INavigationViewItem2_Vtbl);
            defer nv2.deinit();
            var raw_child: ?*anyopaque = null;
            try abi.check(nv2.vtbl.get_MenuItems(nv2.ptr, &raw_child));
            var child_menu = collections.IVector.init(raw_child.?, abi.currentThreadId());
            defer child_menu.deinit();
            _ = child_menu.vtbl.Clear(child_menu.ptr);
            try self.appendNavItems(id, navPathHash(parent_path, key), &child_menu, item.children);
        }
    }

    fn makeAnnotatedScrollBarLabel(self: *WinUiAdapter, spec: ir.AnnotatedScrollBarLabelSpec) !*anyopaque {
        return annotated_label_box.create(self.allocator, spec.name, spec.offset);
    }

    fn makeFactoryAnnotatedScrollBarLabel(self: *WinUiAdapter, spec: ir.AnnotatedScrollBarLabelSpec) !*anyopaque {
        const content = try stringable_box.create(self.allocator, spec.name);
        defer comRelease(content);
        var cid = try hstring.HString.initUtf8(self.allocator, gen.class_id_AnnotatedScrollBarLabel);
        defer cid.deinit();
        var raw_factory: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IAnnotatedScrollBarLabelFactory, &raw_factory));
        var factory = abi.ComPtr(gen.IAnnotatedScrollBarLabelFactory_Vtbl).init(raw_factory, abi.currentThreadId());
        defer factory.deinit();
        var label: ?*anyopaque = null;
        try abi.check(factory.vtbl.CreateInstance(factory.ptr, content, spec.offset, &label));
        return label orelse error.AnnotatedScrollBarLabelUnavailable;
    }

    fn setAnnotatedLabels(self: *WinUiAdapter, obj: *anyopaque, labels: []const ir.AnnotatedScrollBarLabelSpec) !void {
        var bar = try queryInterface(obj, &gen.IID_IAnnotatedScrollBar, gen.IAnnotatedScrollBar_Vtbl);
        defer bar.deinit();
        var raw: ?*anyopaque = null;
        try abi.check(bar.vtbl.get_Labels(bar.ptr, &raw));
        const raw_vec = raw orelse return error.AnnotatedLabelsUnavailable;
        var vec = collections.IVector.init(raw_vec, abi.currentThreadId());
        defer vec.deinit();
        _ = vec.vtbl.Clear(vec.ptr);
        for (labels) |spec| {
            const native = try self.makeAnnotatedScrollBarLabel(spec);
            errdefer comRelease(native);
            const append_hr = vec.vtbl.Append(vec.ptr, native);
            if (abi.hrBits(append_hr) != abi.S_OK) {
                comRelease(native);
                const fallback = try self.makeFactoryAnnotatedScrollBarLabel(spec);
                defer comRelease(fallback);
                try abi.check(vec.vtbl.Append(vec.ptr, fallback));
                continue;
            }
            comRelease(native);
        }
    }

    fn setSelectorBarItems(self: *WinUiAdapter, obj: *anyopaque, texts: []const []const u8) !void {
        var sb = try queryInterface(obj, &gen.IID_ISelectorBar, gen.ISelectorBar_Vtbl);
        defer sb.deinit();
        var raw_items: ?*anyopaque = null;
        try abi.check(sb.vtbl.get_Items(sb.ptr, &raw_items));
        var vec = collections.IVector.init(raw_items.?, abi.currentThreadId());
        defer vec.deinit();
        _ = vec.vtbl.Clear(vec.ptr);
        const item_desc = generated.descriptorByName("SelectorBarItem") orelse
            return error.GeneratedSelectorBarItemMissing;
        for (texts) |text| {
            const item = try generated.create(self.allocator, item_desc);
            errdefer comRelease(item);
            try generated.setProp(item, self.allocator, item_desc, 0, .{ .text = text });
            const hr = vec.vtbl.Append(vec.ptr, item);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
            comRelease(item);
        }
    }

    fn setSelectorBarStyledItems(self: *WinUiAdapter, obj: *anyopaque, spec: ir.StyledItems) !void {
        var sb = try queryInterface(obj, &gen.IID_ISelectorBar, gen.ISelectorBar_Vtbl);
        defer sb.deinit();
        var raw_items: ?*anyopaque = null;
        try abi.check(sb.vtbl.get_Items(sb.ptr, &raw_items));
        var vec = collections.IVector.init(raw_items.?, abi.currentThreadId());
        defer vec.deinit();
        _ = vec.vtbl.Clear(vec.ptr);
        const item_desc = generated.descriptorByName("SelectorBarItem") orelse
            return error.GeneratedSelectorBarItemMissing;
        for (spec.items, 0..) |text, i| {
            const item = try generated.create(self.allocator, item_desc);
            errdefer comRelease(item);
            try generated.setProp(item, self.allocator, item_desc, 0, .{ .text = text });
            self.applyItemStyle(item, "SelectorBarItem", if (i < spec.apply_styles.len) spec.apply_styles[i] else null);
            const hr = vec.vtbl.Append(vec.ptr, item);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
            comRelease(item);
        }
    }

    fn setSelectorBarSelected(self: *WinUiAdapter, obj: *anyopaque, index: i32) !void {
        _ = self;
        var sb = try queryInterface(obj, &gen.IID_ISelectorBar, gen.ISelectorBar_Vtbl);
        defer sb.deinit();
        if (index < 0) {
            try abi.check(sb.vtbl.put_SelectedItem(sb.ptr, null));
            return;
        }
        var raw_items: ?*anyopaque = null;
        try abi.check(sb.vtbl.get_Items(sb.ptr, &raw_items));
        var vec = collections.IVector.init(raw_items.?, abi.currentThreadId());
        defer vec.deinit();
        var size: u32 = 0;
        try abi.check(vec.vtbl.get_Size(vec.ptr, &size));
        if (index >= @as(i32, @intCast(size))) return;
        var item: ?*anyopaque = null;
        try abi.check(vec.vtbl.GetAt(vec.ptr, @intCast(index), &item));
        if (item) |it| try abi.check(sb.vtbl.put_SelectedItem(sb.ptr, it));
    }

    fn setSelectorBarItemsWithIcons(self: *WinUiAdapter, obj: *anyopaque, specs: []const ir.NavItemSpec) !void {
        var sb = try queryInterface(obj, &gen.IID_ISelectorBar, gen.ISelectorBar_Vtbl);
        defer sb.deinit();
        var raw_items: ?*anyopaque = null;
        try abi.check(sb.vtbl.get_Items(sb.ptr, &raw_items));
        var vec = collections.IVector.init(raw_items.?, abi.currentThreadId());
        defer vec.deinit();
        _ = vec.vtbl.Clear(vec.ptr);
        const item_desc = generated.descriptorByName("SelectorBarItem") orelse
            return error.GeneratedSelectorBarItemMissing;
        for (specs) |spec| {
            ir.validateNavItemSpec(spec) catch |e| {
                std.debug.print("adapter: skipping invalid SelectorBar item spec ({s})\n", .{@errorName(e)});
                continue;
            };
            const item = try generated.create(self.allocator, item_desc);
            errdefer comRelease(item);
            try generated.setProp(item, self.allocator, item_desc, 0, .{ .text = spec.header });
            if (icon_resolver.resolveIconElement(self.allocator, spec.icon)) |icon| {
                defer icon_resolver.release(icon);
                generated.setChild(item, self.allocator, item_desc, 0, icon) catch |e| {
                    std.debug.print("adapter: SelectorBarItem.Icon soft-skip ({s})\n", .{@errorName(e)});
                };
            }
            self.applyItemStyle(item, "SelectorBarItem", spec.apply_style);
            const hr = vec.vtbl.Append(vec.ptr, item);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
            comRelease(item);
        }
    }

    fn attachMenuClickThunk(ctx: *anyopaque, item: *anyopaque, handler: ir.HandlerRef) anyerror!void {
        const self: *WinUiAdapter = @ptrCast(@alignCast(ctx));
        return self.attachMenuItemClick(item, handler);
    }

    fn applyItemStyleThunk(ctx: *anyopaque, item: *anyopaque, target_type: []const u8, key: ?[]const u8) void {
        const self: *WinUiAdapter = @ptrCast(@alignCast(ctx));
        self.applyItemStyle(item, target_type, key);
    }

    fn attachMenuAcceleratorThunk(ctx: *anyopaque, accel: *anyopaque, handler: ir.HandlerRef) anyerror!void {
        const self: *WinUiAdapter = @ptrCast(@alignCast(ctx));
        var iface = try queryInterface(accel, &gen.IID_IKeyboardAccelerator, gen.IKeyboardAccelerator_Vtbl);
        defer iface.deinit();
        const evctx = try self.allocator.create(EventCtx);
        evctx.* = .{ .ref = handler };
        const h = try KeyboardAcceleratorInvokedHandler.create(self.allocator, evctx);
        var token: gen.EventRegistrationToken = undefined;
        try abi.check(iface.vtbl.add_Invoked(iface.ptr, @ptrCast(h), &token));
    }

    fn attachSwipeInvokedThunk(ctx: *anyopaque, item: *anyopaque, handler: ir.HandlerRef) anyerror!void {
        const self: *WinUiAdapter = @ptrCast(@alignCast(ctx));
        return self.attachSwipeItemInvoked(item, handler);
    }

    fn attachSwipeItemInvoked(self: *WinUiAdapter, item: *anyopaque, handler: ir.HandlerRef) !void {
        var si = try queryInterface(item, &gen.IID_ISwipeItem, gen.ISwipeItem_Vtbl);
        defer si.deinit();
        const ctx = try self.allocator.create(EventCtx);
        ctx.* = .{ .ref = handler };
        const h = try SwipeItemInvokedHandler.create(self.allocator, ctx);
        var token: gen.EventRegistrationToken = undefined;
        try abi.check(si.vtbl.add_Invoked(si.ptr, @ptrCast(h), &token));
    }

    fn attachSwipeCommandThunk(ctx: *anyopaque, item: *anyopaque, spec: ir.CommandSpec) anyerror!void {
        const self: *WinUiAdapter = @ptrCast(@alignCast(ctx));
        return self.attachSwipeCommand(item, spec);
    }

    fn attachSwipeCommand(self: *WinUiAdapter, item: *anyopaque, spec: ir.CommandSpec) !void {
        if (!command_object.plan(spec)) {
            try skipUnsupported(.generated, "invalid swipe item command spec (empty label)");
            return;
        }
        var si = queryInterface(item, &gen.IID_ISwipeItem, gen.ISwipeItem_Vtbl) catch {
            try skipUnsupported(.generated, "swipe command target has no ISwipeItem");
            return;
        };
        defer si.deinit();

        var handler_ptr: ?*anyopaque = null;
        if (spec.on_execute) |hr| {
            const event_ctx = try self.allocator.create(EventCtx);
            event_ctx.* = .{ .ref = hr };
            handler_ptr = @ptrCast(try XamlUiCommandExecuteHandler.create(self.allocator, event_ctx));
        }
        var cmd = command_object.create(self.allocator, spec, handler_ptr) catch |e| {
            if (handler_ptr) |h| comRelease(h);
            return e;
        };
        var owned = true;
        defer if (owned) cmd.deinit(self.allocator);

        var ic = queryInterface(cmd.command, &gen.IID_ICommand, gen.ICommand_Vtbl) catch {
            try skipUnsupported(.generated, "swipe command object does not implement ICommand");
            return;
        };
        defer ic.deinit();
        try abi.check(si.vtbl.put_Command(si.ptr, ic.ptr));

        try self.command_objects.put(self.allocId(), cmd);
        owned = false;
    }

    fn setSwipeControlItems(self: *WinUiAdapter, obj: *anyopaque, slot: usize, spec: ir.SwipeItemsSpec) !void {
        if (!swipe_items_mod.isSwipeTarget("SwipeControl")) return error.NotASwipeTarget;
        if (!swipe_items_mod.plan(spec)) return error.InvalidSwipeSpec;
        const items_obj = try swipe_items_mod.createSwipeItems(
            self.allocator,
            spec,
            @ptrCast(self),
            attachSwipeInvokedThunk,
            attachSwipeCommandThunk,
            @ptrCast(self),
            applyItemStyleThunk,
        );
        defer comRelease(items_obj);
        try swipe_items_mod.writeSwipeControlDP(obj, slot, items_obj);
    }

    fn normalizeMenuSpecs(a: std.mem.Allocator, specs: []const ir.MenuItemSpec) ![]ir.MenuItemSpec {
        const out = try a.alloc(ir.MenuItemSpec, specs.len);
        for (specs, 0..) |s, i| {
            out[i] = s;
            if (std.mem.eql(u8, s.text, "—")) out[i].kind = .separator;
        }
        return out;
    }

    fn syncMenuVector(
        self: *WinUiAdapter,
        state: *menu_items.MenuItemsState,
        obj: *anyopaque,
        specs: []const ir.MenuItemSpec,
        iid: *const abi.Guid,
        comptime Vtbl: type,
    ) !void {
        var iface = try queryInterface(obj, iid, Vtbl);
        defer iface.deinit();
        var raw_items: ?*anyopaque = null;
        try abi.check(iface.vtbl.get_Items(iface.ptr, &raw_items));
        var vec = collections.IVector.init(raw_items.?, abi.currentThreadId());
        defer vec.deinit();
        const norm = try normalizeMenuSpecs(self.allocator, specs);
        defer self.allocator.free(norm);
        try state.sync(self.allocator, vec, norm, .{
            .ctx = @ptrCast(self),
            .click = attachMenuClickThunk,
            .invoked = attachMenuAcceleratorThunk,
            .style_ctx = @ptrCast(self),
            .apply_style = applyItemStyleThunk,
        });
    }

    fn setMenuFlyoutItems(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, texts: []const []const u8) !void {
        const specs = try self.allocator.alloc(ir.MenuItemSpec, texts.len);
        defer self.allocator.free(specs);
        for (texts, 0..) |text, i| specs[i] = .{ .text = text };
        return self.setMenuFlyoutItemsWith(id, obj, specs);
    }

    fn setMenuFlyoutItemsWith(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, specs: []const ir.MenuItemSpec) !void {
        const gop = try self.menu_item_states.getOrPut(id);
        if (!gop.found_existing) gop.value_ptr.* = menu_items.MenuItemsState.init(self.allocator);
        return self.syncMenuVector(gop.value_ptr, obj, specs, &gen.IID_IMenuFlyout, gen.IMenuFlyout_Vtbl);
    }

    fn setMenuBarItemItemsWith(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, specs: []const ir.MenuItemSpec) !void {
        const gop = try self.menu_item_states.getOrPut(id);
        if (!gop.found_existing) gop.value_ptr.* = menu_items.MenuItemsState.init(self.allocator);
        return self.syncMenuVector(gop.value_ptr, obj, specs, &gen.IID_IMenuBarItem, gen.IMenuBarItem_Vtbl);
    }

    fn setMenuBarItemsWith(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, specs: []const ir.MenuItemSpec) !void {
        _ = id;
        var mb = try queryInterface(obj, &gen.IID_IMenuBar, gen.IMenuBar_Vtbl);
        defer mb.deinit();
        var raw_items: ?*anyopaque = null;
        try abi.check(mb.vtbl.get_Items(mb.ptr, &raw_items));
        var vec = collections.IVector.init(raw_items.?, abi.currentThreadId());
        defer vec.deinit();
        _ = vec.vtbl.Clear(vec.ptr);
        const item_desc = generated.descriptorByName("MenuBarItem") orelse
            return error.GeneratedMenuBarItemMissing;
        const norm = try normalizeMenuSpecs(self.allocator, specs);
        defer self.allocator.free(norm);
        const attach = menu_items.MenuAttach{
            .ctx = @ptrCast(self),
            .click = attachMenuClickThunk,
            .invoked = attachMenuAcceleratorThunk,
            .style_ctx = @ptrCast(self),
            .apply_style = applyItemStyleThunk,
        };
        for (norm) |spec| {
            const item = try generated.create(self.allocator, item_desc);
            errdefer comRelease(item);
            try generated.setProp(item, self.allocator, item_desc, 0, .{ .text = spec.text });
            if (spec.access_key.len != 0) {
                var ui = try queryInterface(item, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer ui.deinit();
                var hs = try hstring.HString.initUtf8(self.allocator, spec.access_key);
                defer hs.deinit();
                try abi.check(ui.vtbl.put_AccessKey(ui.ptr, hs.handle));
            }
            var mbi = try queryInterface(item, &gen.IID_IMenuBarItem, gen.IMenuBarItem_Vtbl);
            defer mbi.deinit();
            var raw_children: ?*anyopaque = null;
            try abi.check(mbi.vtbl.get_Items(mbi.ptr, &raw_children));
            var child_vec = collections.IVector.init(raw_children.?, abi.currentThreadId());
            defer child_vec.deinit();
            var state = menu_items.MenuItemsState.init(self.allocator);
            defer state.deinit();
            try state.sync(self.allocator, child_vec, spec.children, attach);
            self.applyItemStyle(item, "MenuBarItem", spec.apply_style);
            const hr = vec.vtbl.Append(vec.ptr, item);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
            comRelease(item);
        }
    }

    fn fillFreshMenuFlyout(self: *WinUiAdapter, obj: *anyopaque, specs: []const ir.MenuItemSpec) !void {
        var state = menu_items.MenuItemsState.init(self.allocator);
        defer state.deinit();
        return self.syncMenuVector(&state, obj, specs, &gen.IID_IMenuFlyout, gen.IMenuFlyout_Vtbl);
    }

    fn setCommandBarItemsWith(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, specs: []const ir.MenuItemSpec) !void {
        if (self.declarative_commands.contains(id)) return;
        return self.queueCommandItems(id, obj, false, specs);
    }

    fn setCommandBarItems(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, texts: []const []const u8) !void {
        const specs = try self.allocator.alloc(ir.MenuItemSpec, texts.len);
        defer self.allocator.free(specs);
        for (texts, 0..) |text, i| specs[i] = .{ .text = text };
        return self.setCommandBarItemsWith(id, obj, specs);
    }

    fn setCommandBarFlyoutItemsWith(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, specs: []const ir.MenuItemSpec) !void {
        if (self.declarative_commands.contains(id)) return;
        return self.queueCommandItems(id, obj, true, specs);
    }

    fn setCommandBarFlyoutItems(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, texts: []const []const u8) !void {
        const specs = try self.allocator.alloc(ir.MenuItemSpec, texts.len);
        defer self.allocator.free(specs);
        for (texts, 0..) |text, i| specs[i] = .{ .text = text };
        return self.setCommandBarFlyoutItemsWith(id, obj, specs);
    }

    fn writeTeachingTipOpen(self: *WinUiAdapter, obj: *anyopaque, open: bool) void {
        _ = self;
        if (queryInterface(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl)) |const_tip| {
            var tip = const_tip;
            defer tip.deinit();
            if (abi.check(tip.vtbl.put_IsOpen(tip.ptr, open))) |_| {} else |e| {
                std.debug.print("adapter: TeachingTip put_IsOpen({}) soft-failed: {s}\n", .{ open, @errorName(e) });
            }
        } else |_| {}
    }

    fn teachingTipIsLoaded(obj: *anyopaque) bool {
        var fe = queryInterface(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl) catch return false;
        defer fe.deinit();
        var loaded: bool = false;
        abi.check(fe.vtbl.get_IsLoaded(fe.ptr, &loaded)) catch return false;
        return loaded;
    }

    fn setTeachingTipOpen(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, want: bool) !void {
        // Mirrors C# Reactor's MountOpenDeferral.Write (issue #949/#940):
        // a loaded tip takes the write synchronously; only an unparented
        // tip defers the open to Loaded. Closing is never deferred.
        const loaded = teachingTipIsLoaded(obj);
        if (!want or loaded) {
            _ = self.deferred_opens.fetchRemove(id);
            self.writeTeachingTipOpen(obj, want);
            return;
        }

        const gop = try self.deferred_opens.getOrPut(id);
        var st: *DeferredOpenState = undefined;
        if (!gop.found_existing) {
            st = try self.allocator.create(DeferredOpenState);
            st.* = .{
                .adapter = self,
                .id = id,
                .obj = obj,
                .wanted = want,
            };
            gop.value_ptr.* = st;
            var fe = try queryInterface(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
            defer fe.deinit();
            const h = try DeferredOpenHandler.create(self.allocator, st);
            st.handler = @ptrCast(h);
            var token: gen.EventRegistrationToken = undefined;
            abi.check(fe.vtbl.add_Loaded(fe.ptr, st.handler, &token)) catch |e| {
                _ = self.deferred_opens.fetchRemove(id);
                st.alive = false;
                _ = h.vtbl.base.Release(st.handler.?);
                return e;
            };
            st.token = token;
            st.registered = true;
        } else st = gop.value_ptr.*;

        st.obj = obj;
        st.wanted = want;
    }

    fn cancelDeferredOpen(self: *WinUiAdapter, id: ObjectId) void {
        const got = self.deferred_opens.fetchRemove(id) orelse return;
        const st = got.value;
        st.alive = false;
        if (st.registered) {
            if (st.token) |tok| {
                if (queryInterface(st.obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl)) |const_fe| {
                    var fe = const_fe;
                    defer fe.deinit();
                    _ = fe.vtbl.remove_Loaded(fe.ptr, tok);
                } else |_| {}
            }
            st.registered = false;
        }
        if (st.handler) |h| {
            var unk = abi.ComPtr(abi.IUnknown_Vtbl).init(h, abi.currentThreadId());
            _ = unk.vtbl.Release(h);
            st.handler = null;
        }
    }

    fn queueCommandItems(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, is_flyout: bool, specs: []const ir.MenuItemSpec) !void {
        if (!command_bar_items.isCommandTarget(if (is_flyout) "CommandBarFlyout" else "CommandBar"))
            return skipUnsupported(.generated, "menu_items on a non-command target");
        const gop = try self.command_item_states.getOrPut(id);
        if (!gop.found_existing) {
            const fresh = try self.allocator.create(CommandItemState);
            fresh.* = .{ .allocator = self.allocator, .id = id, .obj = obj, .is_flyout = is_flyout, .specs = &.{} };
            gop.value_ptr.* = fresh;
        }
        const st = gop.value_ptr.*;
        st.obj = obj;
        const old = st.specs;
        st.specs = &.{};
        command_bar_items.freeCopy(self.allocator, old);
        st.specs = try command_bar_items.deepCopy(self.allocator, specs);
        st.written = false;
        try self.flushCommandItems(st, null);
    }

    fn registerCommandReady(self: *WinUiAdapter, st: *CommandItemState) !void {
        if (st.ready_registered) return;
        const ctx = try self.allocator.create(CommandReadyCtx);
        ctx.* = .{ .adapter = self, .id = st.id, .state = st };
        st.ready_ctx = ctx;
        var token: gen.EventRegistrationToken = undefined;
        if (st.is_flyout) {
            var fly = try queryInterface(st.obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl);
            defer fly.deinit();
            const h = try CommandOpeningHandler.create(self.allocator, ctx);
            try abi.check(fly.vtbl.add_Opening(fly.ptr, @ptrCast(h), &token));
        } else {
            var fe = try queryInterface(st.obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
            defer fe.deinit();
            const h = try CommandReadyHandler.create(self.allocator, ctx);
            try abi.check(fe.vtbl.add_Loaded(fe.ptr, @ptrCast(h), &token));
        }
        st.ready_token = token;
        st.ready_registered = true;
    }

    fn destroyCommandState(self: *WinUiAdapter, st: *CommandItemState) void {
        if (st.ready_ctx) |ctx| self.allocator.destroy(ctx);
        st.ready_ctx = null;
        st.deinit();
        self.allocator.destroy(st);
    }

    fn unregisterCommandReady(self: *WinUiAdapter, st: *CommandItemState) void {
        _ = self;
        if (!st.ready_registered) return;
        const token = st.ready_token orelse {
            st.ready_registered = false;
            return;
        };
        if (st.is_flyout) {
            if (queryInterface(st.obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl)) |const_fly| {
                var fly = const_fly;
                defer fly.deinit();
                _ = fly.vtbl.remove_Opening(fly.ptr, token);
            } else |_| {}
        } else {
            if (queryInterface(st.obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl)) |const_fe| {
                var fe = const_fe;
                defer fe.deinit();
                _ = fe.vtbl.remove_Loaded(fe.ptr, token);
            } else |_| {}
        }
        st.ready_registered = false;
        st.ready_token = null;
    }

    const CommandVectors = struct {
        primary: collections.IVector,
        secondary: collections.IVector,

        fn deinit(self: *CommandVectors) void {
            self.primary.deinit();
            self.secondary.deinit();
        }
    };

    fn commandVectors(obj: *anyopaque, is_flyout: bool) !CommandVectors {
        var p: ?*anyopaque = null;
        var s: ?*anyopaque = null;
        if (is_flyout) {
            var fly = try queryInterface(obj, &gen.IID_ICommandBarFlyout, gen.ICommandBarFlyout_Vtbl);
            defer fly.deinit();
            try abi.check(fly.vtbl.get_PrimaryCommands(fly.ptr, &p));
            try abi.check(fly.vtbl.get_SecondaryCommands(fly.ptr, &s));
        } else {
            var cb = try queryInterface(obj, &gen.IID_ICommandBar, gen.ICommandBar_Vtbl);
            defer cb.deinit();
            try abi.check(cb.vtbl.get_PrimaryCommands(cb.ptr, &p));
            try abi.check(cb.vtbl.get_SecondaryCommands(cb.ptr, &s));
        }
        return .{
            .primary = collections.IVector.init(p orelse return error.PrimaryCommandsMissing, abi.currentThreadId()),
            .secondary = collections.IVector.init(s orelse return error.SecondaryCommandsMissing, abi.currentThreadId()),
        };
    }

    fn flushCommandItems(self: *WinUiAdapter, st: *CommandItemState, sender: ?*anyopaque) !void {
        if (st.written) return;
        const obj = sender orelse st.obj;
        var vecs = try commandVectors(obj, st.is_flyout);
        defer vecs.deinit();
        var p_size: u32 = 0;
        var s_size: u32 = 0;
        const p_probe = vecs.primary.vtbl.get_Size(vecs.primary.ptr, &p_size);
        const s_probe = vecs.secondary.vtbl.get_Size(vecs.secondary.ptr, &s_size);
        if (abi.hrBits(p_probe) != abi.S_OK or abi.hrBits(s_probe) != abi.S_OK)
            return error.CommandVectorUnavailable;
        while (p_size > 0) : (p_size -= 1) try abi.check(vecs.primary.vtbl.RemoveAtEnd(vecs.primary.ptr));
        while (s_size > 0) : (s_size -= 1) try abi.check(vecs.secondary.vtbl.RemoveAtEnd(vecs.secondary.ptr));
        try self.writeAppBarVector(vecs.primary, st.specs, false);
        try self.writeAppBarVector(vecs.secondary, st.specs, true);
        st.written = true;
    }

    fn writeAppBarVector(self: *WinUiAdapter, vec: collections.IVector, specs: []const ir.MenuItemSpec, secondary: bool) !void {
        var ctx = AppendCtx{ .adapter = self, .vec = vec };
        try command_bar_items.forEachVector(specs, secondary, &ctx, appendAppBarItem);
    }

    const AppendCtx = struct { adapter: *WinUiAdapter, vec: collections.IVector };

    fn appendAppBarItem(ctx: *anyopaque, spec: ir.MenuItemSpec) anyerror!void {
        const c: *AppendCtx = @ptrCast(@alignCast(ctx));
        const kind = command_bar_items.plan(spec) orelse command_bar_items.AppBarKind.separator;
        const item = try c.adapter.createAppBarItem(spec, kind);
        defer comRelease(item);
        const hr = c.vec.vtbl.Append(c.vec.ptr, item);
        if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
    }

    fn createAppBarItem(self: *WinUiAdapter, spec: ir.MenuItemSpec, kind: command_bar_items.AppBarKind) !*anyopaque {
        if (kind == .separator) {
            const item = try generated.create(self.allocator, generated.Desc.app_bar_separator);
            self.applyItemStyle(item, "AppBarSeparator", spec.apply_style);
            return item;
        }
        const is_toggle = kind == .toggle;
        const desc = if (is_toggle) generated.Desc.app_bar_toggle_button else generated.Desc.app_bar_button;
        const item = try generated.create(self.allocator, desc);
        errdefer comRelease(item);

        var label = try hstring.HString.initUtf8(self.allocator, spec.text);
        defer label.deinit();
        var icon: ?*anyopaque = null;
        defer if (icon) |obj| comRelease(obj);
        if (spec.icon.kind != .none)
            icon = icon_resolver.resolveIconElement(self.allocator, spec.icon)
        else if (spec.glyph) |glyph| {
            if (glyph.len != 0) {
                const fi = generated.create(self.allocator, generated.Desc.font_icon) catch null;
                if (fi) |obj| {
                    var hs = hstring.HString.initUtf8(self.allocator, glyph) catch {
                        comRelease(obj);
                        return error.GlyphHStringFailed;
                    };
                    defer hs.deinit();
                    var f = queryInterface(obj, &gen.IID_IFontIcon, gen.IFontIcon_Vtbl) catch {
                        comRelease(obj);
                        return error.FontIconUnavailable;
                    };
                    defer f.deinit();
                    abi.check(f.vtbl.put_Glyph(f.ptr, hs.handle)) catch {
                        comRelease(obj);
                        return error.GlyphWriteFailed;
                    };
                    icon = obj;
                }
            }
        }

        if (is_toggle) {
            var at = try queryInterface(item, &gen.IID_IAppBarToggleButton, gen.IAppBarToggleButton_Vtbl);
            defer at.deinit();
            try abi.check(at.vtbl.put_Label(at.ptr, label.handle));
            try abi.check(at.vtbl.put_Icon(at.ptr, icon));
            var tb = try queryInterface(item, &gen.IID_IToggleButton, gen.IToggleButton_Vtbl);
            defer tb.deinit();
            const checked = try self.boxBoolIref(spec.is_checked);
            defer comRelease(checked);
            try abi.check(tb.vtbl.put_IsChecked(tb.ptr, checked));
        } else {
            var ab = try queryInterface(item, &gen.IID_IAppBarButton, gen.IAppBarButton_Vtbl);
            defer ab.deinit();
            try abi.check(ab.vtbl.put_Label(ab.ptr, label.handle));
            try abi.check(ab.vtbl.put_Icon(ab.ptr, icon));
        }
        if (spec.click) |handler| {
            var bb = try queryInterface(item, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl);
            defer bb.deinit();
            const ectx = try self.allocator.create(EventCtx);
            ectx.* = .{ .ref = handler };
            const h = try RoutedHandler.create(self.allocator, ectx);
            var token: gen.EventRegistrationToken = undefined;
            try abi.check(bb.vtbl.add_Click(bb.ptr, @ptrCast(h), &token));
        }
        if (spec.accelerators.len != 0) self.attachItemAccelerators(item, spec.accelerators) catch {};
        self.applyItemStyle(item, if (is_toggle) "AppBarToggleButton" else "AppBarButton", spec.apply_style);
        return item;
    }

    const WireCommandCtx = struct {
        adapter: *WinUiAdapter,
        vec: collections.IVector,
        index: u32 = 0,
    };

    fn wireCommandItem(ctx: *anyopaque, spec: ir.MenuItemSpec) anyerror!void {
        const c: *WireCommandCtx = @ptrCast(@alignCast(ctx));
        const idx = c.index;
        c.index += 1;
        var raw: ?*anyopaque = null;
        try abi.check(c.vec.vtbl.GetAt(c.vec.ptr, idx, &raw));
        const item = raw orelse return;
        defer comRelease(item);
        const kind = command_bar_items.plan(spec) orelse command_bar_items.AppBarKind.separator;
        const target: []const u8 = switch (kind) {
            .button => "AppBarButton",
            .toggle => "AppBarToggleButton",
            .separator => "AppBarSeparator",
        };
        c.adapter.applyItemStyle(item, target, spec.apply_style);
        if (spec.click) |handler| c.adapter.attachDeclarativeClick(item, handler) catch {};
        if (kind != .separator and spec.accelerators.len != 0)
            c.adapter.attachItemAccelerators(item, spec.accelerators) catch {};
    }

    fn wireCommandClicks(self: *WinUiAdapter, obj: *anyopaque, specs: []const ir.MenuItemSpec, is_flyout: bool) !void {
        var vecs = try commandVectors(obj, is_flyout);
        defer vecs.deinit();
        var pctx = WireCommandCtx{ .adapter = self, .vec = vecs.primary };
        try command_bar_items.forEachVector(specs, false, &pctx, wireCommandItem);
        var sctx = WireCommandCtx{ .adapter = self, .vec = vecs.secondary };
        try command_bar_items.forEachVector(specs, true, &sctx, wireCommandItem);
    }

    fn attachDeclarativeClick(self: *WinUiAdapter, item: *anyopaque, handler: ir.HandlerRef) !void {
        if (queryInterface(item, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl)) |bb_c| {
            var bb = bb_c;
            defer bb.deinit();
            const ectx = try self.allocator.create(EventCtx);
            ectx.* = .{ .ref = handler };
            const h = try RoutedHandler.create(self.allocator, ectx);
            var token: gen.EventRegistrationToken = undefined;
            try abi.check(bb.vtbl.add_Click(bb.ptr, @ptrCast(h), &token));
            return;
        } else |_| {}
        try self.attachMenuItemClick(item, handler);
    }

    fn setMenuBarItems(self: *WinUiAdapter, obj: *anyopaque, texts: []const []const u8) !void {
        var mb = try queryInterface(obj, &gen.IID_IMenuBar, gen.IMenuBar_Vtbl);
        defer mb.deinit();
        var raw_items: ?*anyopaque = null;
        try abi.check(mb.vtbl.get_Items(mb.ptr, &raw_items));
        var vec = collections.IVector.init(raw_items.?, abi.currentThreadId());
        defer vec.deinit();
        _ = vec.vtbl.Clear(vec.ptr);
        const item_desc = generated.descriptorByName("MenuBarItem") orelse
            return error.GeneratedMenuBarItemMissing;
        for (texts) |text| {
            const item = try generated.create(self.allocator, item_desc);
            errdefer comRelease(item);
            try generated.setProp(item, self.allocator, item_desc, 0, .{ .text = text });
            const hr = vec.vtbl.Append(vec.ptr, item);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
            comRelease(item);
        }
    }

    fn attachMenuItemClick(self: *WinUiAdapter, item: *anyopaque, handler: ir.HandlerRef) !void {
        var mi = try queryInterface(item, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl);
        defer mi.deinit();
        const ctx = try self.allocator.create(EventCtx);
        ctx.* = .{ .ref = handler };
        const h = try RoutedHandler.create(self.allocator, ctx);
        var token: gen.EventRegistrationToken = undefined;
        try abi.check(mi.vtbl.add_Click(mi.ptr, @ptrCast(h), &token));
    }

    fn setAppBarButtonIcon(self: *WinUiAdapter, obj: *anyopaque, spec: ir.NavIconSpec) !void {
        const desc = generated.descriptorByName("AppBarButton") orelse
            return error.GeneratedAppBarButtonMissing;
        if (icon_resolver.resolveIconElement(self.allocator, spec)) |icon| {
            defer icon_resolver.release(icon);
            generated.setChild(obj, self.allocator, desc, 2, icon) catch |e| {
                std.debug.print("adapter: AppBarButton.Icon soft-skip ({s})\n", .{@errorName(e)});
            };
            return;
        }
        generated.setChild(obj, self.allocator, desc, 2, null) catch |e| {
            std.debug.print("adapter: AppBarButton.Icon clear soft-skip ({s})\n", .{@errorName(e)});
        };
    }

    fn setXamlUICommandObjectCommand(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, spec: ir.CommandSpec) !void {
        ir.validateCommandSpec(spec) catch {
            try skipUnsupported(.generated, "invalid command spec (empty label)");
            return;
        };
        var cmd = try queryInterface(obj, &gen.IID_IXamlUICommand, gen.IXamlUICommand_Vtbl);
        defer cmd.deinit();
        var handler_ptr: ?*anyopaque = null;
        if (spec.on_execute) |hr| {
            const ctx = try self.allocator.create(EventCtx);
            ctx.* = .{ .ref = hr };
            handler_ptr = @ptrCast(try XamlUiCommandExecuteHandler.create(self.allocator, ctx));
        }
        var created = command_object.create(self.allocator, spec, handler_ptr) catch |e| {
            if (handler_ptr) |h| comRelease(h);
            return e;
        };
        var owned = true;
        defer if (owned) created.deinit(self.allocator);
        var ic = try queryInterface(created.command, &gen.IID_ICommand, gen.ICommand_Vtbl);
        defer ic.deinit();
        try abi.check(cmd.vtbl.put_Command(cmd.ptr, ic.ptr));
        if (try self.command_objects.fetchPut(id, created)) |old| {
            var old_cmd = old.value;
            old_cmd.deinit(self.allocator);
        }
        owned = false;
    }

    fn setCommandAccelerators(self: *WinUiAdapter, obj: *anyopaque, specs: []const ir.KeyboardAcceleratorData) !void {
        var cmd = try queryInterface(obj, &gen.IID_IXamlUICommand, gen.IXamlUICommand_Vtbl);
        defer cmd.deinit();
        var coll_raw: ?*anyopaque = null;
        try abi.check(cmd.vtbl.get_KeyboardAccelerators(cmd.ptr, &coll_raw));
        const coll_obj = coll_raw orelse return skipUnsupported(.generated, "XamlUICommand keyboard accelerators collection unavailable");
        var vec = abi.ComPtr(collections.IVector_Vtbl).init(coll_obj, abi.currentThreadId());
        defer vec.deinit();
        var size: u32 = 0;
        try abi.check(vec.vtbl.get_Size(vec.ptr, &size));
        if (size != 0) try abi.check(vec.vtbl.Clear(vec.ptr));
        for (specs) |spec| {
            const accel = try command_object.createAccelerator(self.allocator, spec);
            defer comRelease(accel);
            try abi.check(vec.vtbl.Append(vec.ptr, accel));
        }
    }

    fn setCommandObject(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, spec: ir.CommandSpec) !void {
        ir.validateCommandSpec(spec) catch {
            try skipUnsupported(.generated, "invalid command spec (empty label)");
            return;
        };
        var button: ?abi.ComPtr(gen.IButtonBase_Vtbl) =
            queryInterface(obj, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl) catch null;
        var menu_item: ?abi.ComPtr(gen.IMenuFlyoutItem_Vtbl) = if (button == null)
            (queryInterface(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl) catch null)
        else
            null;
        if (button == null and menu_item == null) {
            try skipUnsupported(.generated, "target implements no Command DP (non-command object)");
            return;
        }
        defer {
            if (button) |*b| b.deinit();
            if (menu_item) |*m| m.deinit();
        }

        var handler_ptr: ?*anyopaque = null;
        if (spec.on_execute) |hr| {
            const ctx = try self.allocator.create(EventCtx);
            ctx.* = .{ .ref = hr };
            const h = try XamlUiCommandExecuteHandler.create(self.allocator, ctx);
            handler_ptr = @ptrCast(h);
        }

        var cmd = command_object.create(self.allocator, spec, handler_ptr) catch |e| {
            if (handler_ptr) |h| comRelease(h);
            return e;
        };
        var owned = true;
        defer if (owned) cmd.deinit(self.allocator);

        var ic = queryInterface(cmd.command, &gen.IID_ICommand, gen.ICommand_Vtbl) catch {
            try skipUnsupported(.generated, "command object does not implement ICommand");
            return;
        };
        defer ic.deinit();
        if (button) |*b| {
            try abi.check(b.vtbl.put_Command(b.ptr, ic.ptr));
        } else if (menu_item) |*m| {
            try abi.check(m.vtbl.put_Command(m.ptr, ic.ptr));
        }

        if (try self.command_objects.fetchPut(id, cmd)) |old| {
            var old_cmd = old.value;
            old_cmd.deinit(self.allocator);
        }
        owned = false;
    }

    fn setNavTabs(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, is_tab_view: bool, specs: []const ir.NavItemSpec) !void {
        var vec: collections.IVector = undefined;
        if (is_tab_view) {
            var tv = try queryInterface(obj, &gen.IID_ITabView, gen.ITabView_Vtbl);
            defer tv.deinit();
            var raw_items: ?*anyopaque = null;
            try abi.check(tv.vtbl.get_TabItems(tv.ptr, &raw_items));
            vec = collections.IVector.init(raw_items.?, abi.currentThreadId());
        } else {
            var ic = try queryInterface(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl);
            defer ic.deinit();
            vec = try itemsControlItems(ic);
        }
        defer vec.deinit();

        const norm = try self.allocator.alloc(ir.NavItemSpec, specs.len);
        defer self.allocator.free(norm);
        for (specs, 0..) |spec, i| {
            norm[i] = spec;
            if (norm[i].key.len == 0) norm[i].key = spec.header;
        }

        const gop = try self.nav_tab_hosts.getOrPut(id);
        if (!gop.found_existing) gop.value_ptr.* = nav_item_host.NavItemHostSet.init(self.allocator);
        var set = gop.value_ptr;

        var ordered: std.ArrayListUnmanaged(*nav_item_host.NavItemHost) = .empty;
        defer ordered.deinit(self.allocator);
        for (norm, 0..) |spec, i| {
            ir.validateNavItemSpec(spec) catch |e| {
                std.debug.print("adapter: skipping invalid nav item spec ({s}): {s}\n", .{
                    if (is_tab_view) "TabView" else "Pivot", @errorName(e),
                });
                continue;
            };
            var duplicate = false;
            for (ordered.items) |h| {
                if (std.mem.eql(u8, h.key, spec.key)) {
                    duplicate = true;
                    break;
                }
            }
            if (duplicate) {
                std.debug.print("adapter: skipping duplicate nav item key '{s}'\n", .{spec.key});
                continue;
            }
            var host = set.find(spec.key) orelse blk: {
                const h = try nav_item_host.NavItemHost.create(self.allocator, spec.key, if (is_tab_view) .tab_view else .pivot);
                try set.put(h);
                break :blk h;
            };
            try host.update(@intCast(i), spec);
            try ordered.append(self.allocator, host);
        }

        _ = vec.vtbl.Clear(vec.ptr);
        for (ordered.items) |h| {
            const hr = vec.vtbl.Append(vec.ptr, h.item);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
        }
        set.retireAbsent(norm);
    }

    fn setNavItemSpecs(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, is_footer: bool, specs: []const ir.NavItemSpec) !void {
        var nv = try queryInterface(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl);
        defer nv.deinit();
        var raw: ?*anyopaque = null;
        if (is_footer)
            try abi.check(nv.vtbl.get_FooterMenuItems(nv.ptr, &raw))
        else
            try abi.check(nv.vtbl.get_MenuItems(nv.ptr, &raw));
        var vec = collections.IVector.init(raw.?, abi.currentThreadId());
        defer vec.deinit();

        const slot: usize = if (is_footer) 14 else 12;
        const norm = try self.allocator.alloc(ir.NavItemSpec, specs.len);
        defer self.allocator.free(norm);
        for (specs, 0..) |spec, i| {
            norm[i] = spec;
            if (norm[i].key.len == 0) norm[i].key = spec.header;
        }

        const gop = try self.nav_content_hosts.getOrPut(navAreaKey(id, slot));
        if (!gop.found_existing) gop.value_ptr.* = nav_item_host.NavItemHostSet.init(self.allocator);
        var set = gop.value_ptr;

        const Row = union(enum) { host: *nav_item_host.NavItemHost, plain: *anyopaque };
        var rows: std.ArrayListUnmanaged(Row) = .empty;
        defer rows.deinit(self.allocator);
        defer for (rows.items) |row| switch (row) {
            .plain => |p| comRelease(p),
            .host => {},
        };

        for (norm, 0..) |spec, i| {
            ir.validateNavItemSpec(spec) catch |e| {
                std.debug.print("adapter: skipping invalid NavigationView item ({s}): {s}\n", .{
                    if (is_footer) "footer" else "menu", @errorName(e),
                });
                continue;
            };
            if (spec.separator) {
                try rows.append(self.allocator, .{ .plain = try self.makeNavSeparator(spec.apply_style) });
                continue;
            }
            if (spec.is_header) {
                try rows.append(self.allocator, .{ .plain = try self.makeGeneratedNavHeader(.{
                    .label = spec.header,
                    .tag = if (spec.tag.len != 0) spec.tag else spec.key,
                    .apply_style = spec.apply_style,
                }) });
                continue;
            }
            var duplicate = false;
            for (rows.items) |row| switch (row) {
                .host => |h| if (std.mem.eql(u8, h.key, spec.key)) {
                    duplicate = true;
                },
                .plain => {},
            };
            if (duplicate) {
                std.debug.print("adapter: skipping duplicate NavigationView item key '{s}'\n", .{spec.key});
                continue;
            }
            var host = set.find(spec.key) orelse blk: {
                const h = try nav_item_host.NavItemHost.create(self.allocator, spec.key, .nav_view_item);
                try set.put(h);
                break :blk h;
            };
            try host.update(@intCast(i), spec);
            try rows.append(self.allocator, .{ .host = host });

            if (spec.children.len != 0) {
                var nv2 = try queryInterface(host.item, &gen.IID_INavigationViewItem2, gen.INavigationViewItem2_Vtbl);
                defer nv2.deinit();
                var raw_child: ?*anyopaque = null;
                try abi.check(nv2.vtbl.get_MenuItems(nv2.ptr, &raw_child));
                var child_menu = collections.IVector.init(raw_child.?, abi.currentThreadId());
                defer child_menu.deinit();
                _ = child_menu.vtbl.Clear(child_menu.ptr);
                try self.appendNavSpecChildren(id, navPathHash(navAreaKey(id, slot), spec.key), &child_menu, spec.children);
            }
        }

        _ = vec.vtbl.Clear(vec.ptr);
        for (rows.items) |row| {
            const native = switch (row) {
                .host => |h| h.item,
                .plain => |p| p,
            };
            const hr = vec.vtbl.Append(vec.ptr, native);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
        }
        set.retireAbsent(norm);
    }

    fn appendNavSpecChildren(self: *WinUiAdapter, id: ObjectId, parent_path: u64, menu: *collections.IVector, specs: []const ir.NavItemSpec) !void {
        const norm = try self.allocator.alloc(ir.NavItemSpec, specs.len);
        defer self.allocator.free(norm);
        const keys = try self.allocator.alloc([]const u8, specs.len);
        defer self.allocator.free(keys);
        const mask = try self.allocator.alloc(bool, specs.len);
        defer self.allocator.free(mask);

        for (specs, 0..) |s, i| {
            norm[i] = s;
            if (norm[i].key.len == 0) norm[i].key = s.header;
            keys[i] = norm[i].key;
            mask[i] = norm[i].content != null and !norm[i].separator and !norm[i].is_header;
            var native: *anyopaque = undefined;
            var host_owned = false;
            if (norm[i].separator) {
                native = try self.makeNavSeparator(norm[i].apply_style);
            } else if (norm[i].is_header) {
                native = try self.makeGeneratedNavHeader(.{
                    .label = norm[i].header,
                    .tag = if (norm[i].tag.len != 0) norm[i].tag else norm[i].key,
                    .apply_style = norm[i].apply_style,
                });
            } else if (norm[i].content != null) {
                const set = try self.navChildHostSet(id, parent_path);
                const host = try self.acquireNavChildHost(set, norm[i].key);
                try host.update(@intCast(i), norm[i]);
                native = host.item;
                host_owned = true;
            } else {
                native = try self.makeNavItem(.{
                    .label = norm[i].header,
                    .tag = if (norm[i].tag.len != 0) norm[i].tag else norm[i].key,
                    .tooltip = norm[i].tooltip,
                    .selects_on_invoked = norm[i].selects_on_invoked,
                    .badge = norm[i].badge,
                    .automation_name = norm[i].automation_name,
                    .apply_style = norm[i].apply_style,
                });
            }
            defer if (!host_owned) comRelease(native);
            const hr = menu.vtbl.Append(menu.ptr, native);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);

            if (!norm[i].is_header and !norm[i].separator and norm[i].children.len != 0) {
                var nv2 = try queryInterface(native, &gen.IID_INavigationViewItem2, gen.INavigationViewItem2_Vtbl);
                defer nv2.deinit();
                var raw_child: ?*anyopaque = null;
                try abi.check(nv2.vtbl.get_MenuItems(nv2.ptr, &raw_child));
                var child_menu = collections.IVector.init(raw_child.?, abi.currentThreadId());
                defer child_menu.deinit();
                _ = child_menu.vtbl.Clear(child_menu.ptr);
                try self.appendNavSpecChildren(id, navPathHash(parent_path, norm[i].key), &child_menu, norm[i].children);
            }
        }

        if (self.nav_child_hosts.getPtr(navChildAreaKey(id, parent_path))) |set|
            self.retireUnusedNavChildHosts(set, keys, mask);
    }

    fn setTabStripSlot(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, is_header: bool, build: ir.CellBuildRef) !void {
        var tv = try queryInterface(obj, &gen.IID_ITabView, gen.ITabView_Vtbl);
        defer tv.deinit();
        const gop = try self.tab_strip_hosts.getOrPut(id);
        if (!gop.found_existing) gop.value_ptr.* = tab_strip_host.TabStripSlotSet{};
        const set = gop.value_ptr;
        const slot: *?*tab_strip_host.TabStripSlotHost = if (is_header) &set.header else &set.footer;
        const host = slot.* orelse blk: {
            const h = try tab_strip_host.TabStripSlotHost.create(self.allocator);
            slot.* = h;
            break :blk h;
        };
        host.update(build) catch |e| {
            std.debug.print("adapter: TabStrip slot mount failed ({s})\n", .{@errorName(e)});
            return;
        };
        if (is_header)
            try abi.check(tv.vtbl.put_TabStripHeader(tv.ptr, host.border))
        else
            try abi.check(tv.vtbl.put_TabStripFooter(tv.ptr, host.border));
    }

    fn setPivotItems(self: *WinUiAdapter, obj: *anyopaque, texts: []const []const u8) !void {
        var ic = try queryInterface(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl);
        defer ic.deinit();
        var vec = try itemsControlItems(ic);
        defer vec.deinit();
        _ = vec.vtbl.Clear(vec.ptr);
        for (texts) |text| {
            const item = try self.makePivotItem(text);
            const hr = vec.vtbl.Append(vec.ptr, item);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
            comRelease(item);
        }
    }

    fn makePivotItem(self: *WinUiAdapter, text: []const u8) !*anyopaque {
        const a = self.allocator;
        const item = try activateComposable(
            a,
            gen.class_id_PivotItem,
            &gen.IID_IPivotItemFactory,
            gen.IPivotItemFactory_Vtbl,
        );
        errdefer comRelease(item);
        const header = try self.boxString(text);
        defer comRelease(header);
        try putOn(item, &gen.IID_IPivotItem, gen.IPivotItem_Vtbl, "put_Header", header);
        try putOn(item, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", header);
        return item;
    }

    fn setTabViewItems(self: *WinUiAdapter, obj: *anyopaque, texts: []const []const u8) !void {
        var tv = try queryInterface(obj, &gen.IID_ITabView, gen.ITabView_Vtbl);
        defer tv.deinit();
        var raw_items: ?*anyopaque = null;
        try abi.check(tv.vtbl.get_TabItems(tv.ptr, &raw_items));
        var vec = collections.IVector.init(raw_items.?, abi.currentThreadId());
        defer vec.deinit();
        _ = vec.vtbl.Clear(vec.ptr);
        for (texts) |text| {
            const item = try self.makeTabViewItem(text);
            const hr = vec.vtbl.Append(vec.ptr, item);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
            comRelease(item);
        }
    }

    fn makeTabViewItem(self: *WinUiAdapter, text: []const u8) !*anyopaque {
        const a = self.allocator;
        const item = try activateComposable(
            a,
            gen.class_id_TabViewItem,
            &gen.IID_ITabViewItemFactory,
            gen.ITabViewItemFactory_Vtbl,
        );
        errdefer comRelease(item);
        const header = try self.boxString(text);
        defer comRelease(header);
        try putOn(item, &gen.IID_ITabViewItem, gen.ITabViewItem_Vtbl, "put_Header", header);
        try putOn(item, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", header);
        return item;
    }

    fn setPivotStyledItems(self: *WinUiAdapter, obj: *anyopaque, spec: ir.StyledItems) !void {
        var ic = try queryInterface(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl);
        defer ic.deinit();
        var vec = try itemsControlItems(ic);
        defer vec.deinit();
        _ = vec.vtbl.Clear(vec.ptr);
        for (spec.items, 0..) |text, i| {
            const item = try self.makePivotItem(text);
            errdefer comRelease(item);
            self.applyItemStyle(item, "PivotItem", if (i < spec.apply_styles.len) spec.apply_styles[i] else null);
            const hr = vec.vtbl.Append(vec.ptr, item);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
            comRelease(item);
        }
    }

    fn setTabViewStyledItems(self: *WinUiAdapter, obj: *anyopaque, spec: ir.StyledItems) !void {
        var tv = try queryInterface(obj, &gen.IID_ITabView, gen.ITabView_Vtbl);
        defer tv.deinit();
        var raw_items: ?*anyopaque = null;
        try abi.check(tv.vtbl.get_TabItems(tv.ptr, &raw_items));
        var vec = collections.IVector.init(raw_items.?, abi.currentThreadId());
        defer vec.deinit();
        _ = vec.vtbl.Clear(vec.ptr);
        for (spec.items, 0..) |text, i| {
            const item = try self.makeTabViewItem(text);
            errdefer comRelease(item);
            self.applyItemStyle(item, "TabViewItem", if (i < spec.apply_styles.len) spec.apply_styles[i] else null);
            const hr = vec.vtbl.Append(vec.ptr, item);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
            comRelease(item);
        }
    }

    fn setBreadcrumbItems(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, items: []const []const u8) !void {
        const vec = try string_vector.StringVector.create(self.allocator);
        errdefer comRelease(vec.asIVector());
        for (items) |s| {
            const boxed = try self.boxString(s);
            defer comRelease(boxed);
            const hr = vec.append(boxed);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
        }
        var bb = try queryInterface(obj, &gen.IID_IBreadcrumbBar, gen.IBreadcrumbBar_Vtbl);
        defer bb.deinit();
        try abi.check(bb.vtbl.put_ItemsSource(bb.ptr, vec.asIVector()));
        if (try self.item_sources.fetchPut(id, vec)) |old| comRelease(old.value.asIVector());
    }

    pub fn makeNavBadge(self: *WinUiAdapter, badge: ir.NavBadge) !*anyopaque {
        const a = self.allocator;
        const desc = generated.descriptorByName("InfoBadge") orelse
            return error.GeneratedInfoBadgeDescriptorMissing;
        const obj = try generated.create(a, desc);
        errdefer comRelease(obj);
        try generated.setProp(obj, a, desc, 0, .{ .flag = badge.value });
        if (badge.style_key.len != 0) {
            var xaml: std.ArrayListUnmanaged(u8) = .empty;
            defer xaml.deinit(a);
            try xaml.appendSlice(a, "<Style TargetType='InfoBadge' BasedOn='{StaticResource ");
            try xaml.appendSlice(a, badge.style_key);
            try xaml.appendSlice(a, "}' xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation'/>");
            var fe = try queryInterface(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
            defer fe.deinit();
            self.putStyle(0, fe, xaml.items) catch {};
        }
        if (badge.opacity) |opacity| {
            var ui = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
            defer ui.deinit();
            try abi.check(ui.vtbl.put_Opacity(ui.ptr, opacity));
        }
        return obj;
    }

    fn makeNavSeparator(self: *WinUiAdapter, key: ?[]const u8) !*anyopaque {
        const item = try activateComposable(
            self.allocator,
            gen.class_id_NavigationViewItemSeparator,
            &gen.IID_INavigationViewItemSeparatorFactory,
            gen.INavigationViewItemSeparatorFactory_Vtbl,
        );
        self.applyItemStyle(item, "NavigationViewItemSeparator", key);
        return item;
    }

    fn makeNavItem(self: *WinUiAdapter, item: ir.NavItem) !*anyopaque {
        const a = self.allocator;
        const nvitem = try generated.create(a, generated.Desc.navigation_view_item);
        errdefer comRelease(nvitem);
        const label = try self.boxString(item.label);
        defer comRelease(label);
        try putOn(nvitem, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", label);
        const tag = try self.boxString(item.tag);
        defer comRelease(tag);
        try putOn(nvitem, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", tag);

        if (item.icon_animated.len != 0) {
            const icon = try self.makeAnimatedNavIcon(item.icon_animated, item.fallback_glyph);
            defer comRelease(icon);
            try putOn(nvitem, &gen.IID_INavigationViewItem, gen.INavigationViewItem_Vtbl, "put_Icon", icon);
        } else if (item.icon != 0) {
            const icon = try self.makeSymbolIcon(item.icon);
            defer comRelease(icon);
            try putOn(nvitem, &gen.IID_INavigationViewItem, gen.INavigationViewItem_Vtbl, "put_Icon", icon);
        }
        if (item.badge) |badge| {
            const badge_obj = try self.makeNavBadge(badge);
            defer comRelease(badge_obj);
            var nv3 = try queryInterface(nvitem, &gen.IID_INavigationViewItem3, gen.INavigationViewItem3_Vtbl);
            defer nv3.deinit();
            try abi.check(nv3.vtbl.put_InfoBadge(nv3.ptr, badge_obj));
        }
        if (item.automation_name.len != 0) {
            try self.setAutomationName(nvitem, item.automation_name);
        }
        if (item.tooltip.len != 0) {
            var svc = try self.toolTipStatics();
            defer svc.deinit();
            const tip = try self.boxString(item.tooltip);
            defer comRelease(tip);
            var dep = try queryInterface(nvitem, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl);
            defer dep.deinit();
            try abi.check(svc.vtbl.SetToolTip(svc.ptr, dep.ptr, tip));
        }
        if (item.selects_on_invoked) |s| {
            var nv2 = try queryInterface(nvitem, &gen.IID_INavigationViewItem2, gen.INavigationViewItem2_Vtbl);
            defer nv2.deinit();
            try abi.check(nv2.vtbl.put_SelectsOnInvoked(nv2.ptr, s));
        }
        self.applyItemStyle(nvitem, "NavigationViewItem", item.apply_style);
        return nvitem;
    }

    fn makeGeneratedNavHeader(self: *WinUiAdapter, item: ir.NavItem) !*anyopaque {
        const desc = generated.descriptorByName("NavigationViewItemHeader") orelse
            return error.GeneratedHeaderDescriptorMissing;
        const header = try generated.create(self.allocator, desc);
        errdefer comRelease(header);
        try generated.setProp(header, self.allocator, desc, 0, .{ .text = item.label });
        self.applyItemStyle(header, "NavigationViewItemHeader", item.apply_style);
        return header;
    }

    fn makeAnimatedNavIcon(self: *WinUiAdapter, source_name: []const u8, fallback_glyph: []const u8) !*anyopaque {
        const a = self.allocator;
        const IID_IAnimatedVisualSource = abi.Guid.initString("294765c3-70e3-555c-9657-01fc4051169d");

        const animated = try activateComposable(
            a,
            gen.class_id_AnimatedIcon,
            &gen.IID_IAnimatedIconFactory,
            gen.IAnimatedIconFactory_Vtbl,
        );
        errdefer comRelease(animated);
        var ai = try queryInterface(animated, &gen.IID_IAnimatedIcon, gen.IAnimatedIcon_Vtbl);
        defer ai.deinit();

        const full_name = try std.fmt.allocPrint(a, "Microsoft.UI.Xaml.Controls.AnimatedVisuals.{s}", .{source_name});
        defer a.free(full_name);
        var cid = try hstring.HString.initUtf8(a, full_name);
        defer cid.deinit();
        var source_raw: *anyopaque = undefined;
        try abi.check(core.RoActivateInstance(cid.handle, @ptrCast(&source_raw)));
        defer comRelease(source_raw);
        var visual_source = try queryInterface(source_raw, &IID_IAnimatedVisualSource, abi.IInspectable_Vtbl);
        defer visual_source.deinit();
        try abi.check(ai.vtbl.put_Source(ai.ptr, visual_source.ptr));

        if (fallback_glyph.len != 0) {
            var glyph = try hstring.HString.initUtf8(a, fallback_glyph);
            defer glyph.deinit();
            const fis = try activateComposable(
                a,
                gen.class_id_FontIconSource,
                &gen.IID_IFontIconSourceFactory,
                gen.IFontIconSourceFactory_Vtbl,
            );
            defer comRelease(fis);
            var fis_iface = try queryInterface(fis, &gen.IID_IFontIconSource, gen.IFontIconSource_Vtbl);
            defer fis_iface.deinit();
            try abi.check(fis_iface.vtbl.put_Glyph(fis_iface.ptr, glyph.handle));
            try abi.check(ai.vtbl.put_FallbackIconSource(ai.ptr, fis));
        }

        const icon_elem = try queryInterface(animated, &gen.IID_IIconElement, gen.IIconElement_Vtbl);
        return icon_elem.ptr;
    }

    fn makeSymbolIcon(self: *WinUiAdapter, symbol: i32) !*anyopaque {
        const a = self.allocator;
        var cid = try hstring.HString.initUtf8(a, gen.class_id_SymbolIcon);
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_ISymbolIconFactory, &raw));
        var factory = abi.ComPtr(gen.ISymbolIconFactory_Vtbl).init(raw, abi.currentThreadId());
        defer factory.deinit();
        var icon: ?*anyopaque = null;
        try abi.check(factory.vtbl.CreateInstanceWithSymbol(factory.ptr, symbol, &icon));
        return icon.?;
    }

    fn toolTipStatics(self: *WinUiAdapter) !abi.ComPtr(gen.IToolTipServiceStatics_Vtbl) {
        var cid = try hstring.HString.initUtf8(self.allocator, "Microsoft.UI.Xaml.Controls.ToolTipService");
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IToolTipServiceStatics, &raw));
        return abi.ComPtr(gen.IToolTipServiceStatics_Vtbl).init(raw, abi.currentThreadId());
    }

    fn listViewPersistenceStatics(self: *WinUiAdapter) !abi.ComPtr(gen.IListViewPersistenceHelperStatics_Vtbl) {
        var cid = try hstring.HString.initUtf8(self.allocator, gen.class_id_ListViewPersistenceHelper);
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IListViewPersistenceHelperStatics, &raw));
        return abi.ComPtr(gen.IListViewPersistenceHelperStatics_Vtbl).init(raw, abi.currentThreadId());
    }

    pub fn setToolTip(self: *WinUiAdapter, element: *anyopaque, text: []const u8) !void {
        if (text.len == 0) return;
        var svc = try self.toolTipStatics();
        defer svc.deinit();
        const tip = try self.boxString(text);
        defer comRelease(tip);
        var dep = try queryInterface(element, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl);
        defer dep.deinit();
        try abi.check(svc.vtbl.SetToolTip(svc.ptr, dep.ptr, tip));
    }

    fn setToolTipObject(self: *WinUiAdapter, element: *anyopaque, spec: ir.ToolTipAttach) !void {
        const tip = try activateInstance(self.allocator, gen.class_id_ToolTip);
        defer comRelease(tip);

        var tooltip = try queryInterface(tip, &gen.IID_IToolTip, gen.IToolTip_Vtbl);
        defer tooltip.deinit();
        var content = try queryInterface(tip, &gen.IID_IContentControl, gen.IContentControl_Vtbl);
        defer content.deinit();

        if (spec.vertical_offset) |offset| {
            try abi.check(tooltip.vtbl.put_VerticalOffset(tooltip.ptr, offset));
        }
        if (spec.placement) |p| {
            try abi.check(tooltip.vtbl.put_Placement(tooltip.ptr, p));
        }
        if (spec.placement_rect) |r| {
            const boxed = try self.boxRectIref(r);
            defer comRelease(boxed);
            try abi.check(tooltip.vtbl.put_PlacementRect(tooltip.ptr, boxed));
        }
        const boxed_text = try self.boxString(spec.content);
        defer comRelease(boxed_text);
        try abi.check(content.vtbl.put_Content(content.ptr, boxed_text));

        if (spec.full_description) |desc| {
            if (desc.len != 0) try self.setFullDescription(tip, desc);
        }

        var svc = try self.toolTipStatics();
        defer svc.deinit();
        var dep = try queryInterface(element, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl);
        defer dep.deinit();
        try abi.check(svc.vtbl.SetToolTip(svc.ptr, dep.ptr, tip));
    }

    fn setRichInline(self: *WinUiAdapter, obj: *anyopaque, spec: ir.RichInlineSpec) void {
        _ = self;
        rich_text_inline.fillParagraphs(obj, spec.paragraphs);
    }

    fn setThemeShadow(self: *WinUiAdapter, element: *anyopaque, spec: ir.ShadowAttach) !void {
        _ = self;
        const shadow = try theme_shadow.activateShadow();
        defer comRelease(shadow);
        for (spec.receivers) |receiver| theme_shadow.addReceiver(shadow, receiver);
        var ui = try queryInterface(element, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
        defer ui.deinit();
        try abi.check(ui.vtbl.put_Shadow(ui.ptr, shadow));
        try abi.check(ui.vtbl.put_Translation(ui.ptr, .{ .X = 0, .Y = 0, .Z = @floatCast(spec.translation) }));
    }

    pub fn enlistRichEditShareMenu(self: *WinUiAdapter, editor: *anyopaque) !void {
        for (self.share_hook_states.items) |st| if (st.obj == editor) return;
        const st = try self.allocator.create(ShareHookState);
        st.* = .{ .adapter = self, .obj = editor };
        try self.share_hook_states.append(self.allocator, st);
        var fe = try queryInterface(editor, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
        defer fe.deinit();
        const h = try ShareLoadedHandler.create(self.allocator, st);
        var token: gen.EventRegistrationToken = undefined;
        try abi.check(fe.vtbl.add_Loaded(fe.ptr, @ptrCast(h), &token));
        st.registered = true;
        st.token = token;
        self.attachRichEditShareMenu(editor) catch |e| {
            log.err("rich-edit-share: immediate attach failed: {s}\n", .{@errorName(e)});
        };
    }

    pub fn attachRichEditShareMenu(self: *WinUiAdapter, editor: *anyopaque) !void {
        var reb = queryInterface(editor, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl) catch |e| {
            log.err("rich-edit-share: QI IRichEditBox failed: {s}\n", .{@errorName(e)});
            return e;
        };
        defer reb.deinit();
        var selection_raw: ?*anyopaque = null;
        try abi.check(reb.vtbl.get_SelectionFlyout(reb.ptr, &selection_raw));
        if (selection_raw) |flyout| try self.hookBuiltInFlyout(flyout, "selection");
        var ui = try queryInterface(editor, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
        defer ui.deinit();
        var context_raw: ?*anyopaque = null;
        try abi.check(ui.vtbl.get_ContextFlyout(ui.ptr, &context_raw));
        if (context_raw) |flyout| try self.hookBuiltInFlyout(flyout, "context");
    }

    fn hookBuiltInFlyout(self: *WinUiAdapter, obj: *anyopaque, which: []const u8) !void {
        const key = @intFromPtr(obj);
        if (self.share_hooked_flyouts.contains(key)) return;
        try self.share_hooked_flyouts.put(key, {});
        var fly = queryInterface(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl) catch |e| {
            log.err("rich-edit-share: {s}: QI IFlyoutBase failed: {s}\n", .{ which, @errorName(e) });
            return e;
        };
        defer fly.deinit();
        const state = try self.allocator.create(ShareMenuState);
        state.* = .{ .adapter = self, .which = which };
        try self.share_menu_states.append(self.allocator, state);
        const h = try BuiltInFlyoutOpeningHandler.create(self.allocator, state);
        var token: gen.EventRegistrationToken = undefined;
        try abi.check(fly.vtbl.add_Opening(fly.ptr, @ptrCast(h), &token));
    }

    fn setContextFlyout(self: *WinUiAdapter, element: *anyopaque, specs: []const ir.MenuItemSpec) !void {
        const desc = generated.descriptorByName("MenuFlyout") orelse
            return error.GeneratedMenuFlyoutDescriptorMissing;
        const mf_obj = try generated.create(self.allocator, desc);
        defer comRelease(mf_obj);
        try self.fillFreshMenuFlyout(mf_obj, specs);
        var fly = try queryInterface(mf_obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl);
        defer fly.deinit();
        var ui = try queryInterface(element, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
        defer ui.deinit();
        try abi.check(ui.vtbl.put_ContextFlyout(ui.ptr, fly.ptr));
    }

    pub fn setAutomationName(self: *WinUiAdapter, element: *anyopaque, name: []const u8) !void {
        var cid = try hstring.HString.initUtf8(self.allocator, "Microsoft.UI.Xaml.Automation.AutomationProperties");
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IAutomationPropertiesStatics, &raw));
        var statics = abi.ComPtr(gen.IAutomationPropertiesStatics_Vtbl).init(raw, abi.currentThreadId());
        defer statics.deinit();
        var dep = try queryInterface(element, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl);
        defer dep.deinit();
        var hn = try hstring.HString.initUtf8(self.allocator, name);
        defer hn.deinit();
        try abi.check(statics.vtbl.SetName(statics.ptr, dep.ptr, hn.handle));
    }

    fn setAutomationId(self: *WinUiAdapter, element: *anyopaque, id: []const u8) !void {
        if (id.len == 0) return;
        var cid = try hstring.HString.initUtf8(self.allocator, "Microsoft.UI.Xaml.Automation.AutomationProperties");
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IAutomationPropertiesStatics, &raw));
        var statics = abi.ComPtr(gen.IAutomationPropertiesStatics_Vtbl).init(raw, abi.currentThreadId());
        defer statics.deinit();
        var dep = queryInterface(element, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl) catch
            return skipUnsupported(.automation_id, "target is not a DependencyObject");
        defer dep.deinit();
        var hid = try hstring.HString.initUtf8(self.allocator, id);
        defer hid.deinit();
        try abi.check(statics.vtbl.SetAutomationId(statics.ptr, dep.ptr, hid.handle));
    }

    fn setHeadingLevel(self: *WinUiAdapter, element: *anyopaque, level: i32) !void {
        var cid = try hstring.HString.initUtf8(self.allocator, "Microsoft.UI.Xaml.Automation.AutomationProperties");
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IAutomationPropertiesStatics, &raw));
        var statics = abi.ComPtr(gen.IAutomationPropertiesStatics_Vtbl).init(raw, abi.currentThreadId());
        defer statics.deinit();
        var dep = try queryInterface(element, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl);
        defer dep.deinit();
        try abi.check(statics.vtbl.SetHeadingLevel(statics.ptr, dep.ptr, level));
    }

    fn setFullDescription(self: *WinUiAdapter, element: *anyopaque, description: []const u8) !void {
        if (description.len == 0) return;
        var cid = try hstring.HString.initUtf8(self.allocator, "Microsoft.UI.Xaml.Automation.AutomationProperties");
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IAutomationPropertiesStatics, &raw));
        var statics = abi.ComPtr(gen.IAutomationPropertiesStatics_Vtbl).init(raw, abi.currentThreadId());
        defer statics.deinit();
        var dep = try queryInterface(element, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl);
        defer dep.deinit();
        var hd = try hstring.HString.initUtf8(self.allocator, description);
        defer hd.deinit();
        try abi.check(statics.vtbl.SetFullDescription(statics.ptr, dep.ptr, hd.handle));
    }

    fn setOverflowTarget(_: *WinUiAdapter, element: *anyopaque, target: ?*anyopaque) !bool {
        const obj_target = target orelse return false;
        var target_iface = queryInterface(obj_target, &gen.IID_IRichTextBlockOverflow, gen.IRichTextBlockOverflow_Vtbl) catch
            return false;
        defer target_iface.deinit();
        var wrote = try tryPut(element, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_OverflowContentTarget", target_iface.ptr);
        if (!wrote)
            wrote = try tryPut(element, &gen.IID_IRichTextBlockOverflow, gen.IRichTextBlockOverflow_Vtbl, "put_OverflowContentTarget", target_iface.ptr);
        return wrote;
    }

    fn flushOverflowLinks(self: *WinUiAdapter) void {
        for (self.overflow_links.records.items) |*rec| {
            const target = rec.target.obj orelse {
                rec.applied = null;
                continue;
            };
            if (rec.applied != null and rec.applied.? == target) continue;
            const element = self.objects.get(rec.id) orelse continue;
            if (self.setOverflowTarget(element, target) catch false) {
                rec.applied = target;
            } else {
                rec.applied = null;
            }
        }
    }

    fn setSemanticZoomViews(_: *WinUiAdapter, element: *anyopaque, views: SemanticZoomLinkRegistry.Applied) !bool {
        var zoom = queryInterface(element, &gen.IID_ISemanticZoom, gen.ISemanticZoom_Vtbl) catch
            return false;
        defer zoom.deinit();
        var in_view = queryInterface(views.zoomed_in, &gen.IID_ISemanticZoomInformation, gen.ISemanticZoomInformation_Vtbl) catch
            return false;
        defer in_view.deinit();
        var out_view = queryInterface(views.zoomed_out, &gen.IID_ISemanticZoomInformation, gen.ISemanticZoomInformation_Vtbl) catch
            return false;
        defer out_view.deinit();
        try abi.check(zoom.vtbl.put_ZoomedInView(zoom.ptr, in_view.ptr));
        try abi.check(zoom.vtbl.put_ZoomedOutView(zoom.ptr, out_view.ptr));
        return true;
    }

    fn flushSemanticZoomLinks(self: *WinUiAdapter) void {
        for (self.semantic_zoom_links.records.items) |*rec| {
            const zi = rec.zoomed_in.obj orelse {
                rec.applied = null;
                continue;
            };
            const zo = rec.zoomed_out.obj orelse {
                rec.applied = null;
                continue;
            };
            if (rec.applied) |prev| {
                if (prev.zoomed_in == zi and prev.zoomed_out == zo) {
                    if (rec.groups_applied == null) self.installSemanticZoomGroups(rec, zi, zo);
                    continue;
                }
            }
            const element = self.objects.get(rec.id) orelse continue;
            const applied = SemanticZoomLinkRegistry.Applied{ .zoomed_in = zi, .zoomed_out = zo };
            if (self.setSemanticZoomViews(element, applied) catch false) {
                rec.applied = applied;
                if (rec.groups_applied == null) self.installSemanticZoomGroups(rec, zi, zo);
            } else {
                rec.applied = null;
            }
        }
    }

    fn installSemanticZoomGroups(
        self: *WinUiAdapter,
        rec: *SemanticZoomLinkRegistry.Record,
        zi: *anyopaque,
        zo: *anyopaque,
    ) void {
        var ok = true;
        if (rec.zoomed_in_groups) |g| {
            self.setCollectionViewSourceItemsSource(zi, g, "Items") catch |e| {
                ok = false;
                if (!rec.group_warned) std.debug.print("adapter: SemanticZoom zoomed-in grouped source failed: {s}\n", .{@errorName(e)});
            };
        }
        if (rec.zoomed_out_groups) |g| {
            self.setCollectionViewSourceItemsSource(zo, g, "Items") catch |e| {
                ok = false;
                if (!rec.group_warned) std.debug.print("adapter: SemanticZoom zoomed-out grouped source failed: {s}\n", .{@errorName(e)});
            };
            self.installGroupHeaderTemplate(zo) catch |e| {
                if (!rec.group_warned) std.debug.print("adapter: SemanticZoom zoomed-out GroupStyle soft-skipped: {s}\n", .{@errorName(e)});
            };
            self.setStickyGroupHeaders(zo, true) catch |e| {
                if (!rec.group_warned) std.debug.print("adapter: SemanticZoom sticky group headers soft-skipped: {s}\n", .{@errorName(e)});
            };
        }
        if (ok) {
            rec.groups_applied = rec.groups_hash;
        } else {
            rec.group_warned = true;
        }
    }

    fn setLabeledBy(self: *WinUiAdapter, element: *anyopaque, label: ?*anyopaque) !void {
        const target = label orelse return skipUnsupported(.labeled_by_ref, "LabeledBy ref is unmounted (null)");
        var cid = try hstring.HString.initUtf8(self.allocator, "Microsoft.UI.Xaml.Automation.AutomationProperties");
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IAutomationPropertiesStatics, &raw));
        var statics = abi.ComPtr(gen.IAutomationPropertiesStatics_Vtbl).init(raw, abi.currentThreadId());
        defer statics.deinit();
        var dep = queryInterface(element, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl) catch
            return skipUnsupported(.labeled_by_ref, "target is not a DependencyObject");
        defer dep.deinit();
        var ldep = queryInterface(target, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl) catch
            return skipUnsupported(.labeled_by_ref, "label ref is not a DependencyObject");
        defer ldep.deinit();
        try abi.check(statics.vtbl.SetLabeledBy(statics.ptr, dep.ptr, ldep.ptr));
    }

    fn setAccessKey(self: *WinUiAdapter, obj: *anyopaque, key: []const u8) !void {
        var ui = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
        defer ui.deinit();
        var hk = try hstring.HString.initUtf8(self.allocator, key);
        defer hk.deinit();
        try abi.check(ui.vtbl.put_AccessKey(ui.ptr, hk.handle));
    }

    fn setLandmarkType(self: *WinUiAdapter, element: *anyopaque, kind: i32) !void {
        var cid = try hstring.HString.initUtf8(self.allocator, "Microsoft.UI.Xaml.Automation.AutomationProperties");
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IAutomationPropertiesStatics, &raw));
        var statics = abi.ComPtr(gen.IAutomationPropertiesStatics_Vtbl).init(raw, abi.currentThreadId());
        defer statics.deinit();
        var dep = try queryInterface(element, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl);
        defer dep.deinit();
        try abi.check(statics.vtbl.SetLandmarkType(statics.ptr, dep.ptr, kind));
    }

    fn setLocalizedLandmarkType(self: *WinUiAdapter, element: *anyopaque, text: []const u8) !void {
        if (text.len == 0) return;
        var cid = try hstring.HString.initUtf8(self.allocator, "Microsoft.UI.Xaml.Automation.AutomationProperties");
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IAutomationPropertiesStatics, &raw));
        var statics = abi.ComPtr(gen.IAutomationPropertiesStatics_Vtbl).init(raw, abi.currentThreadId());
        defer statics.deinit();
        var dep = try queryInterface(element, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl);
        defer dep.deinit();
        var ht = try hstring.HString.initUtf8(self.allocator, text);
        defer ht.deinit();
        try abi.check(statics.vtbl.SetLocalizedLandmarkType(statics.ptr, dep.ptr, ht.handle));
    }

    fn setAutomationInt(self: *WinUiAdapter, prop: PropertyId, element: *anyopaque, comptime setter: []const u8, value: i32) !void {
        var cid = try hstring.HString.initUtf8(self.allocator, "Microsoft.UI.Xaml.Automation.AutomationProperties");
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IAutomationPropertiesStatics, &raw));
        var statics = abi.ComPtr(gen.IAutomationPropertiesStatics_Vtbl).init(raw, abi.currentThreadId());
        defer statics.deinit();
        var dep = queryInterface(element, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl) catch
            return skipUnsupported(prop, "target is not a DependencyObject");
        defer dep.deinit();
        try abi.check(@field(statics.vtbl, setter)(statics.ptr, dep.ptr, value));
    }

    fn setAutomationControlType(self: *WinUiAdapter, element: *anyopaque, value: i32) !void {
        var ui = queryInterface(element, &gen.IID_IUIElement, gen.IUIElement_Vtbl) catch
            return skipUnsupported(.automation_control_type, "target is not a UIElement");
        defer ui.deinit();
        var cid = try hstring.HString.initUtf8(self.allocator, "Microsoft.UI.Xaml.Automation.AutomationProperties");
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IAutomationPropertiesStatics2, &raw)) catch
            return skipUnsupported(.automation_control_type, "IAutomationPropertiesStatics2 unavailable");
        var statics = abi.ComPtr(gen.IAutomationPropertiesStatics2_Vtbl).init(raw, abi.currentThreadId());
        defer statics.deinit();
        try abi.check(statics.vtbl.SetAutomationControlType(statics.ptr, ui.ptr, value));
    }

    fn setTitleBarDragRegion(self: *WinUiAdapter, id: ObjectId, element: *anyopaque, mode: i32) !void {
        var dep = queryInterface(element, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl) catch
            return self.skipUnsupportedOn(id, .drag_region, "target is not a DependencyObject");
        defer dep.deinit();
        var cid = try hstring.HString.initUtf8(self.allocator, "Microsoft.UI.Xaml.Controls.TitleBar");
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_ITitleBarStatics2, &raw)) catch
            return self.skipUnsupportedOn(id, .drag_region, "ITitleBarStatics2 unavailable");
        var statics = abi.ComPtr(gen.ITitleBarStatics2_Vtbl).init(raw, abi.currentThreadId());
        defer statics.deinit();
        if (mode == 0) {
            var dp: ?*anyopaque = null;
            try abi.check(statics.vtbl.get_IsDragRegionProperty(statics.ptr, &dp));
            try abi.check(dep.vtbl.ClearValue(dep.ptr, dp));
        } else {
            const boxed = try self.boxBool(mode == 1);
            defer comRelease(boxed);
            try abi.check(statics.vtbl.SetIsDragRegion(statics.ptr, dep.ptr, boxed));
        }
    }

    fn flushTitleBarDragRegions(self: *WinUiAdapter) void {
        if (self.drag_region_changed.items.len == 0) return;
        self.drag_region_changed.clearRetainingCapacity();
        var it = self.objects.iterator();
        while (it.next()) |kv| {
            const desc_index = self.generated_desc.get(kv.key_ptr.*) orelse continue;
            if (!std.mem.eql(u8, generated.descriptor(desc_index).name, "TitleBar")) continue;
            var tb = queryInterface(kv.value_ptr.*, &gen.IID_ITitleBar2, gen.ITitleBar2_Vtbl) catch continue;
            defer tb.deinit();
            abi.check(tb.vtbl.RecomputeDragRegions(tb.ptr)) catch |e| {
                log.err("adapter: RecomputeDragRegions failed: {s}\n", .{@errorName(e)});
            };
        }
    }

    fn setHelpText(self: *WinUiAdapter, element: *anyopaque, text: []const u8) !void {
        if (text.len == 0) return;
        var cid = try hstring.HString.initUtf8(self.allocator, "Microsoft.UI.Xaml.Automation.AutomationProperties");
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IAutomationPropertiesStatics, &raw));
        var statics = abi.ComPtr(gen.IAutomationPropertiesStatics_Vtbl).init(raw, abi.currentThreadId());
        defer statics.deinit();
        var dep = queryInterface(element, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl) catch
            return skipUnsupported(.help_text, "target is not a DependencyObject");
        defer dep.deinit();
        var hs = try hstring.HString.initUtf8(self.allocator, text);
        defer hs.deinit();
        try abi.check(statics.vtbl.SetHelpText(statics.ptr, dep.ptr, hs.handle));
    }

    fn setLocalizedControlType(self: *WinUiAdapter, element: *anyopaque, text: []const u8) !void {
        if (text.len == 0) return;
        var cid = try hstring.HString.initUtf8(self.allocator, "Microsoft.UI.Xaml.Automation.AutomationProperties");
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IAutomationPropertiesStatics, &raw));
        var statics = abi.ComPtr(gen.IAutomationPropertiesStatics_Vtbl).init(raw, abi.currentThreadId());
        defer statics.deinit();
        var dep = queryInterface(element, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl) catch
            return skipUnsupported(.localized_control_type, "target is not a DependencyObject");
        defer dep.deinit();
        var hs = try hstring.HString.initUtf8(self.allocator, text);
        defer hs.deinit();
        try abi.check(statics.vtbl.SetLocalizedControlType(statics.ptr, dep.ptr, hs.handle));
    }

    fn setNavSelected(self: *WinUiAdapter, obj: *anyopaque, index: i32) !void {
        var nv = try queryInterface(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl);
        defer nv.deinit();
        if (index == ir.nav_settings_selected_ordinal) {
            var raw_settings: ?*anyopaque = null;
            try abi.check(nv.vtbl.get_SettingsItem(nv.ptr, &raw_settings));
            if (raw_settings) |s| try abi.check(nv.vtbl.put_SelectedItem(nv.ptr, s));
            return;
        }
        if (index < 0) {
            try abi.check(nv.vtbl.put_SelectedItem(nv.ptr, null));
            return;
        }
        var raw_menu: ?*anyopaque = null;
        try abi.check(nv.vtbl.get_MenuItems(nv.ptr, &raw_menu));
        var menu = collections.IVector.init(raw_menu.?, abi.currentThreadId());
        defer menu.deinit();
        var counter: i32 = 0;
        const found = try self.findNavItemByOrdinal(&menu, index, &counter);
        if (found) |item| try abi.check(nv.vtbl.put_SelectedItem(nv.ptr, item));
    }
    fn findNavItemByOrdinal(
        self: *WinUiAdapter,
        menu: *collections.IVector,
        target: i32,
        counter: *i32,
    ) !?*anyopaque {
        var size: u32 = 0;
        try abi.check(menu.vtbl.get_Size(menu.ptr, &size));
        var i: u32 = 0;
        while (i < size) : (i += 1) {
            var item: ?*anyopaque = null;
            try abi.check(menu.vtbl.GetAt(menu.ptr, i, &item));
            const here = counter.*;
            counter.* += 1;
            if (here == target) return item;
            defer comRelease(item.?);
            if (queryInterface(item.?, &gen.IID_INavigationViewItem2, gen.INavigationViewItem2_Vtbl)) |nv2_c| {
                var nv2 = nv2_c;
                defer nv2.deinit();
                var raw_child: ?*anyopaque = null;
                if (abi.hrBits(nv2.vtbl.get_MenuItems(nv2.ptr, &raw_child)) != abi.S_OK) continue;
                var child = collections.IVector.init(raw_child.?, abi.currentThreadId());
                defer child.deinit();
                if (try self.findNavItemByOrdinal(&child, target, counter)) |found| return found;
            } else |_| {}
        }
        return null;
    }

    fn gridStatic(self: *WinUiAdapter, comptime name: []const u8, element: *anyopaque, v: i32) !void {
        var cid = try hstring.HString.initUtf8(self.allocator, gen.class_id_Grid);
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IGridStatics, &raw));
        var statics = abi.ComPtr(gen.IGridStatics_Vtbl).init(raw, abi.currentThreadId());
        defer statics.deinit();
        var fe = try queryInterface(element, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
        defer fe.deinit();
        const f = @field(statics.vtbl, name);
        try abi.check(f(statics.ptr, fe.ptr, v));
    }

    fn gridSpan(self: *WinUiAdapter, prop: PropertyId, comptime name: []const u8, element: *anyopaque, v: i32) !void {
        if (v < 1) return skipUnsupported(prop, "RowSpan/ColumnSpan must be >= 1 (soft-skip)");
        try self.gridStatic(name, element, v);
    }

    fn canvasAttached(self: *WinUiAdapter, element: *anyopaque, comptime dp_getter: []const u8, boxed: *anyopaque) !void {
        var cid = try hstring.HString.initUtf8(self.allocator, gen.class_id_Canvas);
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_ICanvasStatics, &raw));
        var statics = abi.ComPtr(gen.ICanvasStatics_Vtbl).init(raw, abi.currentThreadId());
        defer statics.deinit();
        var dp: ?*anyopaque = null;
        try abi.check(@field(statics.vtbl, dp_getter)(statics.ptr, &dp));
        if (dp == null) return error.CanvasPropertyMissing;
        var dep = try queryInterface(element, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl);
        defer dep.deinit();
        try abi.check(dep.vtbl.SetValue(dep.ptr, dp, boxed));
    }

    fn canvasStaticF64(self: *WinUiAdapter, element: *anyopaque, v: f64, comptime dp_getter: []const u8) !void {
        const boxed = try self.boxDouble(v);
        defer comRelease(boxed);
        try self.canvasAttached(element, dp_getter, boxed);
    }

    fn canvasStaticI32(self: *WinUiAdapter, element: *anyopaque, v: i32, comptime dp_getter: []const u8) !void {
        const boxed = try self.boxInt32(v);
        defer comRelease(boxed);
        try self.canvasAttached(element, dp_getter, boxed);
    }
    fn relativePanelStatics(self: *WinUiAdapter) !abi.ComPtr(gen.IRelativePanelStatics_Vtbl) {
        var cid = try hstring.HString.initUtf8(self.allocator, gen.class_id_RelativePanel);
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IRelativePanelStatics, &raw));
        return abi.ComPtr(gen.IRelativePanelStatics_Vtbl).init(raw, abi.currentThreadId());
    }

    fn relativeAttached(self: *WinUiAdapter, element: *anyopaque, comptime dp_getter: []const u8, boxed: *anyopaque) !void {
        const ok = blk: {
            var statics = self.relativePanelStatics() catch break :blk false;
            defer statics.deinit();
            var dp: ?*anyopaque = null;
            abi.check(@field(statics.vtbl, dp_getter)(statics.ptr, &dp)) catch break :blk false;
            if (dp == null) break :blk false;
            var dep = queryInterface(element, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl) catch break :blk false;
            defer dep.deinit();
            abi.check(dep.vtbl.SetValue(dep.ptr, dp, boxed)) catch break :blk false;
            break :blk true;
        };
        if (!ok) try skipUnsupported(.generated, "RelativePanel DP SetValue path unavailable (statics/box/QI)");
    }

    fn setRelativePanelFlag(self: *WinUiAdapter, obj: *anyopaque, comptime dp_getter: []const u8, on: bool) !void {
        const boxed = try self.boxBool(on);
        defer comRelease(boxed);
        try self.relativeAttached(obj, dp_getter, boxed);
    }

    fn setElementName(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, name: []const u8) !void {
        var fe = try queryInterface(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
        defer fe.deinit();
        var hs = try hstring.HString.initUtf8(self.allocator, name);
        defer hs.deinit();
        try abi.check(fe.vtbl.put_Name(fe.ptr, hs.handle));
        try self.relative_relations.setName(self.allocator, id, name);
    }

    fn recordRelativeRelation(self: *WinUiAdapter, id: ObjectId, kind: RelativeRegistry.Kind, name: []const u8) !void {
        try self.relative_relations.upsert(self.allocator, id, kind, name);
    }
    fn flushRelativeRelations(self: *WinUiAdapter) void {
        for (self.relative_relations.records.items) |*rec| {
            const target_id = self.relative_relations.resolve(rec.name) orelse {
                rec.applied = null;
                continue;
            };
            if (rec.applied != null and rec.applied.? == target_id) continue;
            const element = self.objects.get(rec.id) orelse continue;
            const target = self.objects.get(target_id) orelse {
                rec.applied = null;
                continue;
            };
            const applied = switch (rec.kind) {
                .right_of => self.relativeAttached(element, "get_RightOfProperty", target),
                .left_of => self.relativeAttached(element, "get_LeftOfProperty", target),
                .below => self.relativeAttached(element, "get_BelowProperty", target),
                .align_horizontal_center_with => self.relativeAttached(element, "get_AlignHorizontalCenterWithProperty", target),
                .align_left_with => self.relativeAttached(element, "get_AlignLeftWithProperty", target),
                .align_vertical_center_with => self.relativeAttached(element, "get_AlignVerticalCenterWithProperty", target),
            };
            if (applied) |_| {
                rec.applied = target_id;
            } else |_| {
                rec.applied = null;
            }
        }
    }

    fn recordScrollControllerLink(self: *WinUiAdapter, id: ObjectId, link: ir.ScrollControllerLink) !void {
        try self.scroll_controller_links.upsert(self.allocator, id, link);
    }

    fn flushScrollControllerLinks(self: *WinUiAdapter) void {
        for (self.scroll_controller_links.records.items) |*rec| {
            const bar_id = if (rec.bar_name.len == 0)
                rec.id
            else
                (self.relative_relations.resolve(rec.bar_name) orelse {
                    rec.applied = null;
                    continue;
                });
            const view_id = self.relative_relations.resolve(rec.scroll_view_name) orelse {
                rec.applied = null;
                continue;
            };
            if (rec.applied) |prev| {
                if (prev.bar == bar_id and prev.view == view_id) continue;
            }
            const bar_obj = self.objects.get(bar_id) orelse {
                rec.applied = null;
                continue;
            };
            const view_obj = self.objects.get(view_id) orelse {
                rec.applied = null;
                continue;
            };
            if (rec.direction != .bar_to_scroll_view) {
                skipUnsupported(.generated, "ScrollController link direction .scroll_view_to_bar is not projected") catch {};
                rec.applied = null;
                continue;
            }
            if (self.applyBarControllerToScrollView(bar_obj, view_obj)) {
                rec.applied = .{ .bar = bar_id, .view = view_id };
            } else {
                rec.applied = null;
            }
        }
    }

    fn applyBarControllerToScrollView(self: *WinUiAdapter, bar_obj: *anyopaque, view_obj: *anyopaque) bool {
        _ = self;
        var bar = queryInterface(bar_obj, &gen.IID_IAnnotatedScrollBar, gen.IAnnotatedScrollBar_Vtbl) catch return false;
        defer bar.deinit();
        var controller: ?*anyopaque = null;
        abi.check(bar.vtbl.get_ScrollController(bar.ptr, &controller)) catch return false;
        const ctrl = controller orelse return false;

        var scroll_view_iface = queryInterface(view_obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl) catch {
            comRelease(ctrl);
            return false;
        };
        defer scroll_view_iface.deinit();
        var presenter_raw: ?*anyopaque = null;
        abi.check(scroll_view_iface.vtbl.get_ScrollPresenter(scroll_view_iface.ptr, &presenter_raw)) catch {
            comRelease(ctrl);
            return false;
        };
        const presenter_obj = presenter_raw orelse {
            comRelease(ctrl);
            return false;
        };
        var presenter = queryInterface(presenter_obj, &gen.IID_IScrollPresenter, gen.IScrollPresenter_Vtbl) catch {
            comRelease(presenter_obj);
            comRelease(ctrl);
            return false;
        };
        defer presenter.deinit();
        comRelease(presenter_obj);

        const ok = blk: {
            abi.check(presenter.vtbl.put_VerticalScrollController(presenter.ptr, ctrl)) catch break :blk false;
            break :blk true;
        };
        comRelease(ctrl);
        return ok;
    }

    fn wrapGridStatics(self: *WinUiAdapter) !abi.ComPtr(gen.IVariableSizedWrapGridStatics_Vtbl) {
        var cid = try hstring.HString.initUtf8(self.allocator, gen.class_id_VariableSizedWrapGrid);
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IVariableSizedWrapGridStatics, &raw));
        return abi.ComPtr(gen.IVariableSizedWrapGridStatics_Vtbl).init(raw, abi.currentThreadId());
    }

    fn wrapGridAttached(self: *WinUiAdapter, element: *anyopaque, comptime dp_getter: []const u8, boxed: *anyopaque) !void {
        const ok = blk: {
            var statics = self.wrapGridStatics() catch break :blk false;
            defer statics.deinit();
            var dp: ?*anyopaque = null;
            abi.check(@field(statics.vtbl, dp_getter)(statics.ptr, &dp)) catch break :blk false;
            if (dp == null) break :blk false;
            var dep = queryInterface(element, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl) catch break :blk false;
            defer dep.deinit();
            abi.check(dep.vtbl.SetValue(dep.ptr, dp, boxed)) catch break :blk false;
            break :blk true;
        };
        if (!ok) try skipUnsupported(.generated, "VariableSizedWrapGrid DP SetValue path unavailable (statics/box/QI)");
    }

    fn wrapGridSpan(self: *WinUiAdapter, comptime prop: PropertyId, element: *anyopaque, comptime dp_getter: []const u8, v: i32) !void {
        if (v < 1) return skipUnsupported(prop, "RowSpan/ColumnSpan must be >= 1 (soft-skip)");
        const boxed = try self.boxInt32(v);
        defer comRelease(boxed);
        try self.wrapGridAttached(element, dp_getter, boxed);
    }

    fn applyGridDefs(self: *WinUiAdapter, obj: *anyopaque, defs: ir.GridDefs) !void {
        var grid = try queryInterface(obj, &gen.IID_IGrid, gen.IGrid_Vtbl);
        defer grid.deinit();

        var rows_raw: ?*anyopaque = null;
        try abi.check(grid.vtbl.get_RowDefinitions(grid.ptr, &rows_raw));
        var cols_raw: ?*anyopaque = null;
        try abi.check(grid.vtbl.get_ColumnDefinitions(grid.ptr, &cols_raw));
        var rows_vec = collections.IVector.init(rows_raw.?, abi.currentThreadId());
        defer rows_vec.deinit();
        var cols_vec = collections.IVector.init(cols_raw.?, abi.currentThreadId());
        defer cols_vec.deinit();
        _ = rows_vec.vtbl.Clear(rows_vec.ptr);
        _ = cols_vec.vtbl.Clear(cols_vec.ptr);

        for (defs.rows) |wire| {
            const def = try activateInstance(self.allocator, gen.class_id_RowDefinition);
            var rd = try queryInterface(def, &gen.IID_IRowDefinition, gen.IRowDefinition_Vtbl);
            defer rd.deinit();
            try abi.check(rd.vtbl.put_Height(rd.ptr, .{ .Value = wire.value, .GridUnitType = @backingInt(wire.unit) }));
            const hr = rows_vec.vtbl.Append(rows_vec.ptr, def);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
        }
        for (defs.columns) |wire| {
            const def = try activateInstance(self.allocator, gen.class_id_ColumnDefinition);
            var cd = try queryInterface(def, &gen.IID_IColumnDefinition, gen.IColumnDefinition_Vtbl);
            defer cd.deinit();
            try abi.check(cd.vtbl.put_Width(cd.ptr, .{ .Value = wire.value, .GridUnitType = @backingInt(wire.unit) }));
            const hr = cols_vec.vtbl.Append(cols_vec.ptr, def);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
        }
    }

    const IID_IImageSource = abi.Guid.initString("6c2038f6-d6d5-55e9-9b9e-082f12dbff60");

    const class_id_SvgImageSource = "Microsoft.UI.Xaml.Media.Imaging.SvgImageSource";
    const IID_ISvgImageSourceFactory = abi.Guid.initString("2f85673f-ac64-570d-9bda-94fa082eead9");
    const ISvgImageSourceFactory_Vtbl = extern struct {
        base: abi.IInspectable_Vtbl,
        CreateInstance: *const fn (*anyopaque, ?*anyopaque, *anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    };
    const IID_ISvgImageSource = abi.Guid.initString("d5b61d3c-b68d-53a2-b07b-ba6adfdd5887");
    const ISvgImageSource_Vtbl = extern struct {
        base: abi.IInspectable_Vtbl,
        get_UriSource: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        put_UriSource: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    };

    fn isSvgUri(uri: []const u8) bool {
        var path = uri;
        if (std.mem.indexOfScalar(u8, path, '?')) |q| path = path[0..q];
        if (std.mem.indexOfScalar(u8, path, '#')) |f| path = path[0..f];
        if (path.len < 4) return false;
        return std.ascii.eqlIgnoreCase(path[path.len - 4 ..], ".svg");
    }

    fn queryImageBitmap(obj: *anyopaque) !?abi.ComPtr(gen.IBitmapImage_Vtbl) {
        var img = queryInterface(obj, &gen.IID_IImage, gen.IImage_Vtbl) catch return null;
        defer img.deinit();
        var raw: ?*anyopaque = null;
        abi.check(img.vtbl.get_Source(img.ptr, &raw)) catch return null;
        const source = raw orelse return null;
        defer comRelease(source);
        return queryInterface(source, &gen.IID_IBitmapImage, gen.IBitmapImage_Vtbl) catch null;
    }

    fn applyImageSource(self: *WinUiAdapter, obj: *anyopaque, uri: []const u8) !void {
        if (uri.len == 0) {
            try putOn(obj, &gen.IID_IImage, gen.IImage_Vtbl, "put_Source", @as(?*anyopaque, null));
            return;
        }
        if (isSvgUri(uri)) {
            self.applySvgImageSource(obj, uri);
            return;
        }
        const uri_obj = try createDslUri(self.allocator, uri);
        defer comRelease(uri_obj);

        const bitmap = try activateInstance(self.allocator, gen.class_id_BitmapImage);
        defer comRelease(bitmap);
        var bi = try queryInterface(bitmap, &gen.IID_IBitmapImage, gen.IBitmapImage_Vtbl);
        defer bi.deinit();
        try abi.check(bi.vtbl.put_UriSource(bi.ptr, uri_obj));

        var image_source = try queryInterface(bitmap, &IID_IImageSource, abi.IInspectable_Vtbl);
        defer image_source.deinit();
        try putOn(obj, &gen.IID_IImage, gen.IImage_Vtbl, "put_Source", image_source.ptr);
    }

    fn applySvgImageSource(self: *WinUiAdapter, obj: *anyopaque, uri: []const u8) void {
        self.applySvgImageSourceChecked(obj, uri) catch |e| {
            log.err("adapter: SVG image source failed for '{s}' ({s}); leaving Image blank\n", .{ uri, @errorName(e) });
            putOn(obj, &gen.IID_IImage, gen.IImage_Vtbl, "put_Source", @as(?*anyopaque, null)) catch {};
        };
    }

    fn applySvgImageSourceChecked(self: *WinUiAdapter, obj: *anyopaque, uri: []const u8) !void {
        const uri_obj = try createDslUri(self.allocator, uri);
        defer comRelease(uri_obj);

        const svg = try activateComposable(
            self.allocator,
            class_id_SvgImageSource,
            &IID_ISvgImageSourceFactory,
            ISvgImageSourceFactory_Vtbl,
        );
        defer comRelease(svg);
        var svg_iface = try queryInterface(svg, &IID_ISvgImageSource, ISvgImageSource_Vtbl);
        defer svg_iface.deinit();
        try abi.check(svg_iface.vtbl.put_UriSource(svg_iface.ptr, uri_obj));

        var image_source = try queryInterface(svg, &IID_IImageSource, abi.IInspectable_Vtbl);
        defer image_source.deinit();
        try putOn(obj, &gen.IID_IImage, gen.IImage_Vtbl, "put_Source", image_source.ptr);
    }

    fn setPersonPictureProfile(self: *WinUiAdapter, obj: *anyopaque, uri: []const u8) !void {
        const uri_obj = try createDslUri(self.allocator, uri);
        defer comRelease(uri_obj);

        const bitmap = try activateInstance(self.allocator, gen.class_id_BitmapImage);
        defer comRelease(bitmap);
        var bi = try queryInterface(bitmap, &gen.IID_IBitmapImage, gen.IBitmapImage_Vtbl);
        defer bi.deinit();
        try abi.check(bi.vtbl.put_UriSource(bi.ptr, uri_obj));

        var image_source = try queryInterface(bitmap, &IID_IImageSource, abi.IInspectable_Vtbl);
        defer image_source.deinit();
        try putOn(obj, &gen.IID_IPersonPicture, gen.IPersonPicture_Vtbl, "put_ProfilePicture", image_source.ptr);
    }

    fn putFontSize(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, n: f64) !void {
        if (tryQuery(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl)) |got| {
            var tb = got;
            defer tb.deinit();
            return abi.check(tb.vtbl.put_FontSize(tb.ptr, n));
        }
        if (tryQuery(obj, &gen.IID_IControl, gen.IControl_Vtbl)) |got| {
            var c = got;
            defer c.deinit();
            return abi.check(c.vtbl.put_FontSize(c.ptr, n));
        }
        if (tryQuery(obj, &gen.IID_IFontIcon, gen.IFontIcon_Vtbl)) |got| {
            var fi = got;
            defer fi.deinit();
            return abi.check(fi.vtbl.put_FontSize(fi.ptr, n));
        }
        return self.skipUnsupportedOn(id, .font_size, "no font surface on this object");
    }

    fn tryQuery(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type) ?abi.ComPtr(Vtbl) {
        return queryInterface(obj, iid, Vtbl) catch null;
    }

    fn putOn(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type, comptime name: []const u8, arg: anytype) !void {
        var iface = try queryInterface(obj, iid, Vtbl);
        defer iface.deinit();
        const f = @field(iface.vtbl, name);
        try abi.check(f(iface.ptr, arg));
    }

    fn tryPut(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type, comptime name: []const u8, arg: anytype) !bool {
        if (tryQuery(obj, iid, Vtbl)) |iface| {
            var p = iface;
            defer p.deinit();
            const f = @field(p.vtbl, name);
            try abi.check(f(p.ptr, arg));
            return true;
        }
        return false;
    }

    fn putFour(comptime T: type, fn_ptr: anytype, self_ptr: *anyopaque, v: [4]f32) !void {
        const F = *const fn (*anyopaque, T) callconv(.winapi) abi.HRESULT;
        const f: F = @ptrCast(fn_ptr);
        var value: T = undefined;
        inline for (@typeInfo(T).@"struct".field_names, 0..) |name, i| {
            @field(value, name) = @floatCast(v[i]);
        }
        try abi.check(f(self_ptr, value));
    }

    fn skipUnsupported(prop: PropertyId, why: []const u8) !void {
        std.debug.print("adapter: set_prop({s}) skipped — {s}\n", .{ @tagName(prop), why });
    }

    fn objectLabel(self: *WinUiAdapter, id: ObjectId) []const u8 {
        if (self.generated_desc.get(id)) |idx| return generated.descriptor(idx).name;
        if (self.kinds.get(id)) |kind| return @tagName(kind);
        return "unknown";
    }

    fn skipUnsupportedOn(self: *WinUiAdapter, id: ObjectId, prop: PropertyId, why: []const u8) !void {
        std.debug.print("adapter: set_prop({s}) skipped on {s} — {s}\n", .{
            @tagName(prop), self.objectLabel(id), why,
        });
    }

    fn fontFamily(self: *WinUiAdapter, name: []const u8) !*anyopaque {
        if (self.font_families.get(name)) |o| return o;
        const a = self.allocator;
        var cid = try hstring.HString.initUtf8(a, gen.class_id_FontFamily);
        defer cid.deinit();
        var factory_raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IFontFamilyFactory, &factory_raw));
        var factory = abi.ComPtr(gen.IFontFamilyFactory_Vtbl).init(factory_raw, abi.currentThreadId());
        defer factory.deinit();
        var hs = try hstring.HString.initUtf8(a, name);
        defer hs.deinit();
        var inner: ?*anyopaque = null;
        var instance: ?*anyopaque = null;
        try abi.check(factory.vtbl.CreateInstanceWithName(factory.ptr, hs.handle, null, @ptrCast(&inner), &instance));
        const obj = instance.?;
        const key = try a.dupe(u8, name);
        errdefer a.free(key);
        try self.font_families.put(key, obj);
        return obj;
    }

    fn boxInt32(self: *WinUiAdapter, v: i32) !*anyopaque {
        var f = try propertyValueStatics(self.allocator);
        defer f.deinit();
        var out: ?*anyopaque = null;
        try abi.check(f.vtbl.CreateInt32(f.ptr, v, &out));
        return out.?;
    }

    fn boxDateTime(self: *WinUiAdapter, ticks: i64) !*anyopaque {
        var f = try propertyValueStatics(self.allocator);
        defer f.deinit();
        var out: ?*anyopaque = null;
        try abi.check(f.vtbl.CreateDateTime(f.ptr, .{ .UniversalTime = ticks }, &out));
        return out.?;
    }

    fn boxTimeSpan(self: *WinUiAdapter, ticks: i64) !*anyopaque {
        var f = try propertyValueStatics(self.allocator);
        defer f.deinit();
        var out: ?*anyopaque = null;
        try abi.check(f.vtbl.CreateTimeSpan(f.ptr, .{ .Duration = ticks }, &out));
        return out.?;
    }

    fn boxDouble(self: *WinUiAdapter, v: f64) !*anyopaque {
        var f = try propertyValueStatics(self.allocator);
        defer f.deinit();
        var out: ?*anyopaque = null;
        try abi.check(f.vtbl.CreateDouble(f.ptr, v, &out));
        return out.?;
    }

    fn setListViewSelectionMode(self: *WinUiAdapter, obj: *anyopaque, mode: i32) !void {
        const ok = blk: {
            var cid = hstring.HString.initUtf8(self.allocator, "Microsoft.UI.Xaml.Controls.ListViewBase") catch break :blk false;
            defer cid.deinit();
            var raw: *anyopaque = undefined;
            abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IListViewBaseStatics, &raw)) catch break :blk false;
            var statics = abi.ComPtr(gen.IListViewBaseStatics_Vtbl).init(raw, abi.currentThreadId());
            defer statics.deinit();

            var dp: ?*anyopaque = null;
            abi.check(statics.vtbl.get_SelectionModeProperty(statics.ptr, &dp)) catch break :blk false;
            if (dp == null) break :blk false;

            const boxed = self.boxInt32(mode) catch break :blk false;
            defer comRelease(boxed);
            var dep = queryInterface(obj, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl) catch break :blk false;
            defer dep.deinit();
            abi.check(dep.vtbl.SetValue(dep.ptr, dp, boxed)) catch break :blk false;
            break :blk true;
        };
        if (!ok) try skipUnsupported(.selection_mode, "DP SetValue path unavailable (statics/box/QI)");
    }

    fn setListViewBaseBoolDp(self: *WinUiAdapter, obj: *anyopaque, slot: usize, enabled: bool) !void {
        const ok = blk: {
            var cid = hstring.HString.initUtf8(self.allocator, "Microsoft.UI.Xaml.Controls.ListViewBase") catch break :blk false;
            defer cid.deinit();
            var raw: *anyopaque = undefined;
            abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IListViewBaseStatics, &raw)) catch break :blk false;
            var statics = abi.ComPtr(gen.IListViewBaseStatics_Vtbl).init(raw, abi.currentThreadId());
            defer statics.deinit();

            var dp: ?*anyopaque = null;
            switch (slot) {
                3 => abi.check(statics.vtbl.get_IsItemClickEnabledProperty(statics.ptr, &dp)) catch break :blk false,
                4 => abi.check(statics.vtbl.get_CanDragItemsProperty(statics.ptr, &dp)) catch break :blk false,
                5 => abi.check(statics.vtbl.get_CanReorderItemsProperty(statics.ptr, &dp)) catch break :blk false,
                else => break :blk false,
            }
            if (dp == null) break :blk false;

            const boxed = self.boxBool(enabled) catch break :blk false;
            defer comRelease(boxed);
            var dep = queryInterface(obj, &gen.IID_IDependencyObject, gen.IDependencyObject_Vtbl) catch break :blk false;
            defer dep.deinit();
            abi.check(dep.vtbl.SetValue(dep.ptr, dp, boxed)) catch break :blk false;
            break :blk true;
        };
        if (!ok) try skipUnsupported(.generated, "ListViewBase bool DP SetValue path unavailable (statics/box/QI)");
    }

    fn setDatePickerDate(self: *WinUiAdapter, obj: *anyopaque, slot: usize, ticks: i64) !void {
        const ok = blk: {
            var dp = queryInterface(obj, &gen.IID_IDatePicker, gen.IDatePicker_Vtbl) catch break :blk false;
            defer dp.deinit();
            const dt = gen.DateTime{ .UniversalTime = ticks };
            switch (slot) {
                3 => abi.check(dp.vtbl.put_Date(dp.ptr, dt)) catch break :blk false,
                10 => abi.check(dp.vtbl.put_MinYear(dp.ptr, dt)) catch break :blk false,
                11 => abi.check(dp.vtbl.put_MaxYear(dp.ptr, dt)) catch break :blk false,
                14 => {
                    const boxed = self.boxDateTimeIref(ticks) catch break :blk false;
                    defer comRelease(boxed);
                    abi.check(dp.vtbl.put_SelectedDate(dp.ptr, boxed)) catch break :blk false;
                },
                else => break :blk false,
            }
            break :blk true;
        };
        if (!ok) try skipUnsupported(.generated, "DatePicker date slot: QI/box/put failed");
    }

    fn setTimePickerTime(self: *WinUiAdapter, obj: *anyopaque, slot: usize, ticks: i64) !void {
        const ok = blk: {
            var tp = queryInterface(obj, &gen.IID_ITimePicker, gen.ITimePicker_Vtbl) catch break :blk false;
            defer tp.deinit();
            const ts = gen.TimeSpan{ .Duration = ticks };
            switch (slot) {
                4 => abi.check(tp.vtbl.put_Time(tp.ptr, ts)) catch break :blk false,
                6 => {
                    const boxed = self.boxTimeSpanIref(ticks) catch break :blk false;
                    defer comRelease(boxed);
                    abi.check(tp.vtbl.put_SelectedTime(tp.ptr, boxed)) catch break :blk false;
                },
                else => break :blk false,
            }
            break :blk true;
        };
        if (!ok) try skipUnsupported(.generated, "TimePicker time slot: QI/box/put failed");
    }

    fn boxedRef(_: *WinUiAdapter, iid: *const abi.Guid, boxed: *anyopaque) !*anyopaque {
        var base = abi.ComPtr(abi.IInspectable_Vtbl).init(boxed, abi.currentThreadId());
        var out: *anyopaque = undefined;
        try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
        return out;
    }

    fn boxBoolIref(self: *WinUiAdapter, v: bool) !*anyopaque {
        const boxed = try self.boxBool(v);
        defer comRelease(boxed);
        return self.boxedRef(&iref.IID_IReference_Boolean, boxed);
    }

    fn boxRectIref(self: *WinUiAdapter, v: [4]f64) !*anyopaque {
        const boxed = try self.boxRect(v);
        defer comRelease(boxed);
        return self.boxedRef(&iref.IID_IReference_Rect, boxed);
    }

    fn boxDateTimeIref(self: *WinUiAdapter, ticks: i64) !*anyopaque {
        const boxed = try self.boxDateTime(ticks);
        defer comRelease(boxed);
        return self.boxedRef(&iref.IID_IReference_DateTime, boxed);
    }

    fn boxTimeSpanIref(self: *WinUiAdapter, ticks: i64) !*anyopaque {
        const boxed = try self.boxTimeSpan(ticks);
        defer comRelease(boxed);
        return self.boxedRef(&iref.IID_IReference_TimeSpan, boxed);
    }

    fn boxBool(self: *WinUiAdapter, v: bool) !*anyopaque {
        const a = self.allocator;
        var f = try propertyValueStatics(a);
        defer f.deinit();
        var out: ?*anyopaque = null;
        try abi.check(f.vtbl.CreateBoolean(f.ptr, v, &out));
        return out.?;
    }

    pub fn boxString(self: *WinUiAdapter, s: []const u8) !*anyopaque {
        const a = self.allocator;
        var f = try propertyValueStatics(a);
        defer f.deinit();
        var hs = try hstring.HString.initUtf8(a, s);
        defer hs.deinit();
        var out: ?*anyopaque = null;
        try abi.check(f.vtbl.CreateString(f.ptr, hs.handle, &out));
        return out.?;
    }

    const geometry_target_type = "Microsoft.UI.Xaml.Media.Geometry";
    const point_collection_target_type = "Microsoft.UI.Xaml.Media.PointCollection";
    const xaml_binding_helper_class = "Microsoft.UI.Xaml.Markup.XamlBindingHelper";

    fn materialize(self: *WinUiAdapter, target_type_name: []const u8, value: []const u8) !*anyopaque {
        const a = self.allocator;
        const boxed = try self.boxString(value);
        defer comRelease(boxed);

        var class_id = try hstring.HString.initUtf8(a, xaml_binding_helper_class);
        defer class_id.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(class_id.handle, &gen.IID_IXamlBindingHelperStatics, &raw));
        var statics = abi.ComPtr(gen.IXamlBindingHelperStatics_Vtbl).init(raw, abi.currentThreadId());
        defer statics.deinit();

        var type_name = try hstring.HString.initUtf8(a, target_type_name);
        defer type_name.deinit();
        var out: ?*anyopaque = null;
        try abi.check(statics.vtbl.ConvertValue(
            statics.ptr,
            gen.TypeName{ .Name = type_name.handle, .Kind = 1 },
            boxed,
            &out,
        ));
        return out orelse error.MaterializeReturnedNull;
    }

    fn boxRect(self: *WinUiAdapter, r: [4]f64) !*anyopaque {
        var f = try propertyValueStatics(self.allocator);
        defer f.deinit();
        const rect = gen.Rect{
            .X = @floatCast(r[0]),
            .Y = @floatCast(r[1]),
            .Width = @floatCast(r[2]),
            .Height = @floatCast(r[3]),
        };
        var out: ?*anyopaque = null;
        try abi.check(f.vtbl.CreateRect(f.ptr, rect, &out));
        return out.?;
    }

    fn setItems(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, items: []const []const u8) !void {
        const vec = try string_vector.StringVector.create(self.allocator);
        errdefer comRelease(vec.asIVector());
        for (items) |s| {
            const boxed = try self.boxString(s);
            defer comRelease(boxed);
            const hr = vec.append(boxed);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
        }
        if (queryInterface(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl)) |ic_c| {
            var ic = ic_c;
            defer ic.deinit();
            try abi.check(ic.vtbl.put_ItemsSource(ic.ptr, vec.asIVector()));
        } else |_| {
            var rb = try queryInterface(obj, &gen.IID_IRadioButtons, gen.IRadioButtons_Vtbl);
            defer rb.deinit();
            try abi.check(rb.vtbl.put_ItemsSource(rb.ptr, vec.asIVector()));
        }

        if (try self.item_sources.fetchPut(id, vec)) |old| comRelease(old.value.asIVector());
    }

    fn setRadioButtonsItems(self: *WinUiAdapter, obj: *anyopaque, texts: []const []const u8) !void {
        var rb = try queryInterface(obj, &gen.IID_IRadioButtons, gen.IRadioButtons_Vtbl);
        defer rb.deinit();
        var raw: ?*anyopaque = null;
        try abi.check(rb.vtbl.get_Items(rb.ptr, &raw));
        defer comRelease(raw.?);
        var vec = try queryInterface(raw.?, &collections.IID_IVector_IInspectable, collections.IVector_Vtbl);
        defer vec.deinit();
        self.rb_items_updating = true;
        defer self.rb_items_updating = false;
        _ = vec.vtbl.Clear(vec.ptr);
        for (texts) |text| {
            const boxed = try self.boxString(text);
            defer comRelease(boxed);
            const hr = vec.vtbl.Append(vec.ptr, boxed);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
        }
    }

    fn setItemsRetiring(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, items: []const []const u8) !void {
        const vec = try string_vector.StringVector.create(self.allocator);
        errdefer comRelease(vec.asIVector());
        for (items) |s| {
            const boxed = try self.boxString(s);
            defer comRelease(boxed);
            const hr = vec.append(boxed);
            if (abi.hrBits(hr) != abi.S_OK) return abi.check(hr);
        }
        var ic = try queryInterface(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl);
        defer ic.deinit();
        try abi.check(ic.vtbl.put_ItemsSource(ic.ptr, vec.asIVector()));

        if (try self.item_sources.fetchPut(id, vec)) |old| {
            try self.retired_item_sources.append(self.allocator, old.value);
        }
    }

    fn buildStringItemsVector(self: *WinUiAdapter, items: []const []const u8) !*string_vector.StringVector {
        const vec = try string_vector.StringVector.create(self.allocator);
        errdefer comRelease(vec.asIVector());
        for (items) |s| {
            const boxed = try self.boxString(s);
            defer comRelease(boxed);
            const hr = vec.append(boxed);
            if (abi.hrBits(hr) != abi.S_OK) {
                try abi.check(hr);
                unreachable;
            }
        }
        return vec;
    }

    fn setTreeViewSource(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, items: []const []const u8) !void {
        const vec = try self.buildStringItemsVector(items);
        errdefer comRelease(vec.asIVector());
        var tv = try queryInterface(obj, &gen.IID_ITreeView2, gen.ITreeView2_Vtbl);
        defer tv.deinit();
        try abi.check(tv.vtbl.put_ItemsSource(tv.ptr, vec.asIVector()));
        if (try self.item_sources.fetchPut(id, vec)) |old| comRelease(old.value.asIVector());
    }

    fn recordCellBuilder(self: *WinUiAdapter, id: ObjectId, ref: ir.CellBuildRef) void {
        self.cell_builders.put(id, ref) catch {};
        if (ref.payloads != null) self.storePayloads(id, ref.payloads);
    }

    fn storePayloads(self: *WinUiAdapter, id: ObjectId, payloads: ?[]const ir.CellPayload) void {
        var pv = self.cell_payload_views.get(id);
        if (pv == null) {
            const fresh = self.allocator.create(ir.PayloadView) catch return;
            fresh.* = .{};
            self.cell_payload_views.put(id, fresh) catch {
                self.allocator.destroy(fresh);
                return;
            };
            pv = fresh;
        }
        const slot = pv.?;
        if (payloads) |ps| {
            const copy = deepCopyPayloads(self.allocator, ps) catch return;
            if (slot.items.len != 0)
                self.retired_payload_slices.append(self.allocator, slot.items) catch {};
            slot.items = copy;
        } else if (slot.items.len != 0) {
            self.retired_payload_slices.append(self.allocator, slot.items) catch {};
            slot.items = &.{};
        }
    }

    fn ensureListViewChannel(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque) !*list_view_cells.Channel {
        const gop = try self.list_view_channels.getOrPut(id);
        if (!gop.found_existing) {
            gop.value_ptr.* = try list_view_cells.Channel.init(self.allocator);
            list_view_cells.install(gop.value_ptr, id, obj, &.{}) catch |e| {
                std.debug.print("adapter: ListView/GridView channel install failed: {s}\n", .{@errorName(e)});
            };
        }
        return gop.value_ptr;
    }

    fn ensureGroupHeaderChannel(self: *WinUiAdapter, id: ObjectId) !*list_view_group_headers.Channel {
        const gop = try self.group_header_channels.getOrPut(id);
        if (!gop.found_existing) gop.value_ptr.* = try list_view_group_headers.Channel.init(self.allocator, id);
        return gop.value_ptr;
    }

    fn ensureTreeChannel(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque) !*tree_view_cells.Channel {
        const gop = try self.tree_channels.getOrPut(id);
        if (!gop.found_existing) {
            gop.value_ptr.* = try tree_view_cells.Channel.init(self.allocator, obj);
        }
        return gop.value_ptr;
    }

    fn ensureItemsHostChannel(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque) !*items_host.Channel {
        const gop = try self.items_host_channels.getOrPut(id);
        if (!gop.found_existing) {
            gop.value_ptr.* = try items_host.Channel.init(self.allocator, obj);
        }
        return gop.value_ptr;
    }

    fn setChannelItemsSource(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, items: []const []const u8) !void {
        const vec = try string_vector.StringVector.create(self.allocator);
        errdefer comRelease(vec.asIVector());
        for (items, 0..) |s, i| {
            const encoded = try std.fmt.allocPrint(self.allocator, "{d}|{s}", .{ i, s });
            defer self.allocator.free(encoded);
            const boxed = try self.boxString(encoded);
            defer comRelease(boxed);
            const hr = vec.append(boxed);
            if (abi.hrBits(hr) != abi.S_OK) try abi.check(hr);
        }
        var ic = try queryInterface(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl);
        defer ic.deinit();
        try abi.check(ic.vtbl.put_ItemsSource(ic.ptr, vec.asIVector()));
        if (try self.item_sources.fetchPut(id, vec)) |old| comRelease(old.value.asIVector());
    }

    fn boxCccRow(self: *WinUiAdapter, index: usize, text: []const u8) !*anyopaque {
        const encoded = try std.fmt.allocPrint(self.allocator, "{d}|{s}", .{ index, text });
        defer self.allocator.free(encoded);
        return try self.boxString(encoded);
    }

    fn resetCccVector(self: *WinUiAdapter, vec: *observable_vector.ObservableVector, items: []const []const u8) !void {
        const boxes = try self.allocator.alloc(*anyopaque, items.len);
        var made: usize = 0;
        defer {
            for (boxes[0..made]) |b| comRelease(b);
            self.allocator.free(boxes);
        }
        for (items, 0..) |s, i| {
            boxes[i] = try self.boxCccRow(i, s);
            made += 1;
        }
        try vec.replaceItems(boxes);
    }

    fn applyCccItemsSource(
        self: *WinUiAdapter,
        id: ObjectId,
        obj: *anyopaque,
        ch: *list_view_cells.Channel,
        items: []const []const u8,
        rebind: bool,
    ) !void {
        var arena = std.heap.ArenaAllocator.init(self.allocator);
        defer arena.deinit();
        const aa = arena.allocator();
        const keys = try virtualKeys(aa, items, null);

        if (self.observable_sources.get(id) == null) {
            const vec = try observable_vector.ObservableVector.create(self.allocator);
            errdefer comRelease(vec.asIObservableVector());
            try self.resetCccVector(vec, items);
            var ic = try queryInterface(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl);
            defer ic.deinit();
            try abi.check(ic.vtbl.put_ItemsSource(ic.ptr, vec.asIObservableVector()));
            try self.observable_sources.put(id, vec);
            var rows = self.virtual_rows.get(id);
            if (rows == null) {
                const fresh = try self.allocator.create(VirtualRowState);
                fresh.* = VirtualRowState.init(self.allocator);
                try self.virtual_rows.put(id, fresh);
                rows = fresh;
            }
            try rows.?.replaceAll(keys, items);
            return;
        }

        const vec = self.observable_sources.get(id).?;
        const rows = self.virtual_rows.get(id) orelse return error.MissingVirtualRows;
        var old_text = std.StringHashMap([]const u8).init(aa);
        for (rows.keys.items, rows.texts.items) |k, t| {
            try old_text.put(try aa.dupe(u8, k), try aa.dupe(u8, t));
        }

        const result = keyed_diff.diff(self.allocator, rows.keys.items, keys) catch {
            try rows.replaceAll(keys, items);
            try self.resetCccVector(vec, items);
            if (rebind) list_view_cells.refreshRealizedContainers(ch, obj, items);
            return;
        };
        try rows.replaceAll(keys, items);
        switch (result) {
            .reset => try self.resetCccVector(vec, items),
            .edits => |edits| {
                defer self.allocator.free(edits);
                var failed = false;
                for (edits) |edit| {
                    switch (edit) {
                        .insert => |ins| {
                            const box = self.boxCccRow(ins.at, items[ins.at]) catch {
                                failed = true;
                                break;
                            };
                            vec.insertBoxed(ins.at, box) catch {
                                comRelease(box);
                                failed = true;
                                break;
                            };
                            comRelease(box);
                        },
                        .remove_at => |idx| vec.removeBoxedAt(idx) catch {
                            failed = true;
                            break;
                        },
                        .move => |mv| vec.moveBoxed(mv.from, mv.to) catch {
                            failed = true;
                            break;
                        },
                    }
                }
                if (failed) {
                    try self.resetCccVector(vec, items);
                } else {
                    for (items, 0..) |t, i| {
                        if (old_text.get(keys[i])) |prev| {
                            if (!std.mem.eql(u8, prev, t)) {
                                const box = try self.boxCccRow(i, t);
                                vec.setBoxedAt(i, box) catch {
                                    comRelease(box);
                                    continue;
                                };
                                comRelease(box);
                            }
                        }
                    }
                }
            },
        }
        if (rebind) list_view_cells.refreshRealizedContainers(ch, obj, items);
    }

    fn resolveCellBuilder(self: *WinUiAdapter, id: ObjectId) cell_host_mod.ViewBuilder {
        if (self.cell_builders.get(id)) |ref| {
            return @ptrCast(ref.build);
        }
        return factories.textCell;
    }

    fn cellBuilderCtx(self: *WinUiAdapter, id: ObjectId) *anyopaque {
        if (self.cell_builders.get(id)) |ref| return ref.ctx;
        return @ptrCast(self);
    }

    fn buildRowVector(self: *WinUiAdapter, items: []const []const u8, keys: ?ir.KeyedItems) !*string_vector.StringVector {
        const vec = try string_vector.StringVector.create(self.allocator);
        errdefer comRelease(vec.asIVector());
        for (items, 0..) |s, i| {
            const encoded = if (keys) |k|
                try std.fmt.allocPrint(self.allocator, "{d}|{s}\x1f{s}", .{ i, k.keys[i], s })
            else
                try std.fmt.allocPrint(self.allocator, "{d}|{s}", .{ i, s });
            defer self.allocator.free(encoded);
            const boxed = try self.boxString(encoded);
            defer comRelease(boxed);
            const hr = vec.append(boxed);
            if (abi.hrBits(hr) != abi.S_OK) {
                try abi.check(hr);
                unreachable;
            }
        }
        return vec;
    }

    fn makeVirtualizationLayout(self: *WinUiAdapter, spec: desc_mod.VirtualizationSpec) !*anyopaque {
        switch (spec.layout) {
            .stack => {},
        }
        var lcid = try hstring.HString.initUtf8(self.allocator, gen.class_id_StackLayout);
        defer lcid.deinit();
        var lf_raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(lcid.handle, &gen.IID_IStackLayoutFactory, &lf_raw));
        var lf = abi.ComPtr(gen.IStackLayoutFactory_Vtbl).init(lf_raw, abi.currentThreadId());
        defer lf.deinit();
        var layout_inner: ?*anyopaque = null;
        var layout: ?*anyopaque = null;
        try abi.check(lf.vtbl.CreateInstance(lf.ptr, null, @ptrCast(&layout_inner), &layout));
        var sl = try queryInterface(layout.?, &gen.IID_IStackLayout, gen.IStackLayout_Vtbl);
        defer sl.deinit();
        try abi.check(sl.vtbl.put_Orientation(sl.ptr, spec.orientation));
        try abi.check(sl.vtbl.put_Spacing(sl.ptr, spec.spacing));
        return layout.?;
    }

    fn bindingFor(self: *WinUiAdapter, id: ObjectId) cell_host_mod.CellRenderer.BuilderBinding {
        var build_ex: ?view.ViewBuilderEx = null;
        var select: ?*const anyopaque = null;
        var select_ctx: ?*anyopaque = null;
        var rebind: ?view.CellRebinder = null;
        if (self.cell_builders.get(id)) |r| {
            rebind = if (r.rebind) |raw| @ptrCast(@alignCast(raw)) else null;
            select = r.select;
            select_ctx = r.select_ctx;
            if (r.build_ex) |raw| {
                build_ex = @ptrCast(@alignCast(raw));
            }
        }
        return .{
            .ctx = self.cellBuilderCtx(id),
            .build = self.resolveCellBuilder(id),
            .build_ex = build_ex,
            .select = select,
            .select_ctx = select_ctx,
            .payload_view = self.cell_payload_views.get(id),
            .rebind = rebind,
        };
    }

    fn boxVirtualRow(self: *WinUiAdapter, index: usize, key: []const u8, text: []const u8) !*anyopaque {
        const encoded = if (key.len != 0)
            try std.fmt.allocPrint(self.allocator, "{d}|{s}\x1f{s}", .{ index, key, text })
        else
            try std.fmt.allocPrint(self.allocator, "{d}|{s}", .{ index, text });
        defer self.allocator.free(encoded);
        return try self.boxString(encoded);
    }

    fn resetVirtualSource(self: *WinUiAdapter, vec: *observable_vector.ObservableVector, keys: []const []const u8, texts: []const []const u8) !void {
        const boxes = try self.allocator.alloc(*anyopaque, keys.len);
        var made: usize = 0;
        defer {
            for (boxes[0..made]) |b| comRelease(b);
            self.allocator.free(boxes);
        }
        for (keys, texts, 0..) |k, t, i| {
            boxes[i] = try self.boxVirtualRow(i, k, t);
            made += 1;
        }
        try vec.replaceItems(boxes);
    }

    fn updateVirtualSource(self: *WinUiAdapter, vec: *observable_vector.ObservableVector, state: *VirtualRowState, keys: []const []const u8, texts: []const []const u8) !void {
        const a = self.allocator;
        var arena = std.heap.ArenaAllocator.init(a);
        defer arena.deinit();
        const aa = arena.allocator();

        var old_text = std.StringHashMap([]const u8).init(aa);
        for (state.keys.items, state.texts.items) |k, t| {
            try old_text.put(try aa.dupe(u8, k), try aa.dupe(u8, t));
        }
        var new_text = std.StringHashMap([]const u8).init(aa);
        for (keys, texts) |k, t| try new_text.put(k, t);

        const old_keys = state.keys.items;
        const result = keyed_diff.diff(a, old_keys, keys) catch {
            try state.replaceAll(keys, texts);
            try self.resetVirtualSource(vec, keys, texts);
            return;
        };
        try state.replaceAll(keys, texts);
        switch (result) {
            .reset => try self.resetVirtualSource(vec, keys, texts),
            .edits => |edits| {
                defer a.free(edits);
                var failed = false;
                for (edits) |edit| {
                    switch (edit) {
                        .insert => |ins| {
                            const txt = new_text.get(ins.key) orelse "";
                            const box = self.boxVirtualRow(ins.at, ins.key, txt) catch {
                                failed = true;
                                break;
                            };
                            vec.insertBoxed(ins.at, box) catch {
                                comRelease(box);
                                failed = true;
                                break;
                            };
                            comRelease(box);
                        },
                        .remove_at => |idx| vec.removeBoxedAt(idx) catch {
                            failed = true;
                            break;
                        },
                        .move => |mv| vec.moveBoxed(mv.from, mv.to) catch {
                            failed = true;
                            break;
                        },
                    }
                }
                if (failed) {
                    try self.resetVirtualSource(vec, keys, texts);
                    return;
                }
                for (keys, texts, 0..) |k, t, i| {
                    if (old_text.get(k)) |prev| {
                        if (!std.mem.eql(u8, prev, t)) {
                            const box = try self.boxVirtualRow(i, k, t);
                            vec.setBoxedAt(i, box) catch {
                                comRelease(box);
                                continue;
                            };
                            comRelease(box);
                        }
                    }
                }
            },
        }
    }

    fn rowLookup(lookup_ctx: *anyopaque, cached: cell_host_mod.CachedRow) ?cell_host_mod.ResolvedRow {
        const state: *VirtualRowState = @ptrCast(@alignCast(lookup_ctx));
        const idx: usize = if (cached.key.len != 0)
            (state.findIndex(cached.key) orelse return null)
        else blk: {
            if (cached.index < 0) return null;
            const i: usize = @intCast(cached.index);
            if (i >= state.keys.items.len) return null;
            break :blk i;
        };
        return .{
            .index = @intCast(idx),
            .key = state.keys.items[idx],
            .text = state.texts.items[idx],
        };
    }

    const VirtualizationFactory = struct {
        factory: *element_factory.ElementFactory,
        renderer: *cell_host_mod.CellRenderer,
    };
    fn makeVirtualizationFactory(self: *WinUiAdapter, id: ObjectId, spec: desc_mod.VirtualizationSpec, state: *VirtualRowState) !VirtualizationFactory {
        const renderer = try self.allocator.create(cell_host_mod.CellRenderer);
        const binding = self.bindingFor(id);
        renderer.* = switch (spec.root_kind) {
            .border => cell_host_mod.CellRenderer.init(self.allocator, binding.ctx, binding.build),
            .item_container => cell_host_mod.CellRenderer.initItemContainer(self.allocator, binding.ctx, binding.build),
        };
        renderer.build_ex = binding.build_ex;
        renderer.select = binding.select;
        renderer.select_ctx = binding.select_ctx;
        renderer.payload_view = binding.payload_view;

        var transferred = false;
        errdefer if (!transferred) self.allocator.destroy(renderer);

        const inner = renderer.cellHost();
        const wrapper = try self.allocator.create(VirtualHostCtx);
        errdefer self.allocator.destroy(wrapper);
        wrapper.* = .{
            .renderer = renderer,
            .state = state,
            .allocator = self.allocator,
            .inner_acquire = inner.acquire,
            .inner_release = inner.release,
            .inner_free = inner.free,
        };
        const host: element_factory.CellHost = .{
            .ctx = wrapper,
            .resolve_index = VirtualHostCtx.resolve,
            .acquire = VirtualHostCtx.acquire,
            .release = VirtualHostCtx.release,
            .free = VirtualHostCtx.free,
        };
        const factory = try element_factory.ElementFactory.create(self.allocator, host);
        transferred = true;
        return .{ .factory = factory, .renderer = renderer };
    }

    fn setupItemsRepeater(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, items: []const []const u8, keys: ?ir.KeyedItems) !void {
        if (keys) |k| if (k.payloads) |ps| self.storePayloads(id, ps);
        var repeater = try queryInterface(obj, &gen.IID_IItemsRepeater, gen.IItemsRepeater_Vtbl);
        defer repeater.deinit();

        const spec = generated.virtualization(generated.Desc.items_repeater) orelse unreachable;
        std.debug.assert(spec.factory_before_items);

        if (!self.itemsrepeater_layout_set.contains(id)) {
            const layout = try self.makeVirtualizationLayout(spec);
            try abi.check(repeater.vtbl.put_Layout(repeater.ptr, layout));
        }

        var arena = std.heap.ArenaAllocator.init(self.allocator);
        defer arena.deinit();
        const eff_keys = try virtualKeys(arena.allocator(), items, keys);

        const want_root: cell_host_mod.RootKind = switch (spec.root_kind) {
            .border => .border,
            .item_container => .item_container,
        };

        if (self.repeater_factories.get(id)) |factory| {
            var reused = false;
            if (self.cell_renderers.get(id)) |r| {
                if (r.canUpdateInPlace(want_root)) {
                    if (self.virtual_sources.get(id)) |vec| {
                        if (self.virtual_rows.get(id)) |state| {
                            r.updateInPlace(self.bindingFor(id));
                            try self.updateVirtualSource(vec, state, eff_keys, items);
                            r.refreshRealizedItems(rowLookup, @ptrCast(state));
                            reused = true;
                        }
                    }
                }
            }
            if (reused) return;
            comRelease(factory.asIElementFactory());
            _ = self.repeater_factories.remove(id);
            _ = self.cell_renderers.remove(id);
            if (self.virtual_sources.fetchRemove(id)) |kv| {
                self.retired_virtual_sources.append(self.allocator, kv.value) catch
                    comRelease(kv.value.asIObservableVector());
            }
        }

        if (self.virtual_rows.fetchRemove(id)) |kv| {
            self.retired_virtual_rows.append(self.allocator, kv.value) catch {
                kv.value.deinit();
                self.allocator.destroy(kv.value);
            };
        }
        const state = try self.allocator.create(VirtualRowState);
        state.* = VirtualRowState.init(self.allocator);
        errdefer {
            state.deinit();
            self.allocator.destroy(state);
        }
        try state.replaceAll(eff_keys, items);

        const vf = try self.makeVirtualizationFactory(id, spec, state);
        errdefer comRelease(vf.factory.asIElementFactory());
        try abi.check(repeater.vtbl.put_ItemTemplate(repeater.ptr, vf.factory.asIElementFactory()));
        try self.repeater_factories.put(id, vf.factory);
        try self.cell_renderers.put(id, vf.renderer);

        const vec = try observable_vector.ObservableVector.create(self.allocator);
        errdefer comRelease(vec.asIObservableVector());
        try self.resetVirtualSource(vec, eff_keys, items);
        try abi.check(repeater.vtbl.put_ItemsSource(repeater.ptr, vec.asIObservableVector()));
        try self.virtual_sources.put(id, vec);
        try self.virtual_rows.put(id, state);
    }

    fn setupItemsView(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, items: []const []const u8, keys: ?ir.KeyedItems) !void {
        if (keys) |k| if (k.payloads) |ps| self.storePayloads(id, ps);
        var iv = try queryInterface(obj, &gen.IID_IItemsView, gen.IItemsView_Vtbl);
        defer iv.deinit();

        const spec = generated.virtualization(generated.Desc.items_view) orelse unreachable;
        std.debug.assert(spec.factory_before_items);

        if (!spec.layout_guard or !self.itemsview_layout_set.contains(id)) {
            const layout = try self.makeVirtualizationLayout(spec);
            try abi.check(iv.vtbl.put_Layout(iv.ptr, layout));
        }

        var arena = std.heap.ArenaAllocator.init(self.allocator);
        defer arena.deinit();
        const eff_keys = try virtualKeys(arena.allocator(), items, keys);

        const want_root: cell_host_mod.RootKind = switch (spec.root_kind) {
            .border => .border,
            .item_container => .item_container,
        };

        if (self.repeater_factories.get(id)) |factory| {
            var reused = false;
            if (self.cell_renderers.get(id)) |r| {
                if (r.canUpdateInPlace(want_root)) {
                    if (self.virtual_sources.get(id)) |vec| {
                        if (self.virtual_rows.get(id)) |state| {
                            r.updateInPlace(self.bindingFor(id));
                            try self.updateVirtualSource(vec, state, eff_keys, items);
                            r.refreshRealizedItems(rowLookup, @ptrCast(state));
                            reused = true;
                        }
                    }
                }
            }
            if (reused) return;
            comRelease(factory.asIElementFactory());
            _ = self.repeater_factories.remove(id);
            _ = self.cell_renderers.remove(id);
            if (self.virtual_sources.fetchRemove(id)) |kv| {
                self.retired_virtual_sources.append(self.allocator, kv.value) catch
                    comRelease(kv.value.asIObservableVector());
            }
        }

        if (self.virtual_rows.fetchRemove(id)) |kv| {
            self.retired_virtual_rows.append(self.allocator, kv.value) catch {
                kv.value.deinit();
                self.allocator.destroy(kv.value);
            };
        }
        const state = try self.allocator.create(VirtualRowState);
        state.* = VirtualRowState.init(self.allocator);
        errdefer {
            state.deinit();
            self.allocator.destroy(state);
        }
        try state.replaceAll(eff_keys, items);

        const vf = try self.makeVirtualizationFactory(id, spec, state);
        errdefer comRelease(vf.factory.asIElementFactory());
        try abi.check(iv.vtbl.put_ItemTemplate(iv.ptr, vf.factory.asIElementFactory()));
        try self.repeater_factories.put(id, vf.factory);
        try self.cell_renderers.put(id, vf.renderer);

        const vec = try observable_vector.ObservableVector.create(self.allocator);
        errdefer comRelease(vec.asIObservableVector());
        try self.resetVirtualSource(vec, eff_keys, items);
        try abi.check(iv.vtbl.put_ItemsSource(iv.ptr, vec.asIObservableVector()));
        try self.virtual_sources.put(id, vec);
        try self.virtual_rows.put(id, state);
    }

    fn setItemsViewLayout(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, spec: []const u8) !void {
        if (spec.len == 0) return;

        var parts = std.mem.splitScalar(u8, spec, ':');
        const kind = parts.next() orelse return;
        if (std.mem.eql(u8, kind, "stack")) {
            const parsed = parseStackLayoutSpec(spec);
            const orientation = parsed.orientation;
            const spacing = parsed.spacing;

            if (self.itemsview_layouts.get(id)) |entry| {
                if (entry.kind == .stack) {
                    var sl = try queryInterface(entry.obj, &gen.IID_IStackLayout, gen.IStackLayout_Vtbl);
                    defer sl.deinit();
                    try abi.check(sl.vtbl.put_Orientation(sl.ptr, orientation));
                    try abi.check(sl.vtbl.put_Spacing(sl.ptr, spacing));
                    try self.itemsview_layout_set.put(id, {});
                    return;
                }
            }

            const sl_obj = try activateComposable(
                self.allocator,
                gen.class_id_StackLayout,
                &gen.IID_IStackLayoutFactory,
                gen.IStackLayoutFactory_Vtbl,
            );
            var transferred = false;
            errdefer if (!transferred) comRelease(sl_obj);
            var sl = try queryInterface(sl_obj, &gen.IID_IStackLayout, gen.IStackLayout_Vtbl);
            defer sl.deinit();
            try abi.check(sl.vtbl.put_Orientation(sl.ptr, orientation));
            try abi.check(sl.vtbl.put_Spacing(sl.ptr, spacing));
            var iv = try queryInterface(obj, &gen.IID_IItemsView, gen.IItemsView_Vtbl);
            defer iv.deinit();
            try abi.check(iv.vtbl.put_Layout(iv.ptr, sl_obj));
            transferred = true;
            try self.cacheItemsViewLayout(id, sl_obj, .stack);
            try self.itemsview_layout_set.put(id, {});
            return;
        }
        if (std.mem.eql(u8, kind, "lined_flow")) {
            try self.setItemsViewLinedFlow(id, obj, &parts);
            return;
        }
        const min_col: f64 = if (parts.next()) |s| (std.fmt.parseFloat(f64, s) catch 8) else 8;
        const item_size: f64 = if (parts.next()) |s| (std.fmt.parseFloat(f64, s) catch 0) else 0;
        if (!std.mem.eql(u8, kind, "uniform_grid")) return;
        const min_row: f64 = if (parts.next()) |s| (std.fmt.parseFloat(f64, s) catch 8) else 8;
        const max_rows: i32 = if (parts.next()) |s| (std.fmt.parseInt(i32, s, 10) catch 0) else 0;

        if (self.itemsview_layouts.get(id)) |entry| {
            if (entry.kind == .uniform_grid) {
                var ug = try queryInterface(entry.obj, &gen.IID_IUniformGridLayout, gen.IUniformGridLayout_Vtbl);
                defer ug.deinit();
                try abi.check(ug.vtbl.put_MinColumnSpacing(ug.ptr, min_col));
                try abi.check(ug.vtbl.put_MinRowSpacing(ug.ptr, min_row));
                if (item_size > 0) {
                    try abi.check(ug.vtbl.put_MinItemWidth(ug.ptr, item_size));
                    try abi.check(ug.vtbl.put_MinItemHeight(ug.ptr, item_size));
                }
                if (max_rows > 0) try abi.check(ug.vtbl.put_MaximumRowsOrColumns(ug.ptr, max_rows));
                try self.itemsview_layout_set.put(id, {});
                return;
            }
        }

        const ugl = try activateComposable(
            self.allocator,
            gen.class_id_UniformGridLayout,
            &gen.IID_IUniformGridLayoutFactory,
            gen.IUniformGridLayoutFactory_Vtbl,
        );
        var transferred = false;
        errdefer if (!transferred) comRelease(ugl);
        var ug = try queryInterface(ugl, &gen.IID_IUniformGridLayout, gen.IUniformGridLayout_Vtbl);
        defer ug.deinit();
        try abi.check(ug.vtbl.put_Orientation(ug.ptr, 1));
        try abi.check(ug.vtbl.put_MinColumnSpacing(ug.ptr, min_col));
        try abi.check(ug.vtbl.put_MinRowSpacing(ug.ptr, min_row));
        if (item_size > 0) {
            try abi.check(ug.vtbl.put_MinItemWidth(ug.ptr, item_size));
            try abi.check(ug.vtbl.put_MinItemHeight(ug.ptr, item_size));
        }
        if (max_rows > 0) try abi.check(ug.vtbl.put_MaximumRowsOrColumns(ug.ptr, max_rows));
        var iv = try queryInterface(obj, &gen.IID_IItemsView, gen.IItemsView_Vtbl);
        defer iv.deinit();
        try abi.check(iv.vtbl.put_Layout(iv.ptr, ugl));
        transferred = true;
        try self.cacheItemsViewLayout(id, ugl, .uniform_grid);
        try self.itemsview_layout_set.put(id, {});
    }

    fn cacheItemsViewLayout(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, kind: ItemsViewLayoutKind) !void {
        if (self.itemsview_layouts.fetchRemove(id)) |old| comRelease(old.value.obj);
        var insp = try queryInterface(obj, abi.IID_IInspectable, abi.IInspectable_Vtbl);
        defer insp.deinit();
        _ = insp.vtbl.base.AddRef(insp.ptr);
        try self.itemsview_layouts.put(id, .{ .obj = obj, .kind = kind });
    }

    fn parseStackLayoutSpec(spec: []const u8) struct { orientation: i32, spacing: f64 } {
        var parts = std.mem.splitScalar(u8, spec, ':');
        _ = parts.next();
        const orient_text = parts.next() orelse "v";
        const orientation: i32 = if (std.mem.eql(u8, orient_text, "h") or std.mem.eql(u8, orient_text, "1")) 1 else 0;
        const spacing: f64 = if (parts.next()) |s| (std.fmt.parseFloat(f64, s) catch 8) else 8;
        return .{ .orientation = orientation, .spacing = spacing };
    }

    fn setItemsRepeaterLayout(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, spec_text: []const u8) !void {
        if (spec_text.len == 0) return;

        var parts = std.mem.splitScalar(u8, spec_text, ':');
        const kind = parts.next() orelse return;

        if (std.mem.eql(u8, kind, "stack")) {
            const orient_text = parts.next() orelse "v";
            const orientation: i32 = if (std.mem.eql(u8, orient_text, "h") or std.mem.eql(u8, orient_text, "1")) 1 else 0;
            const spacing: f64 = if (parts.next()) |s| (std.fmt.parseFloat(f64, s) catch 8) else 8;

            const sl_obj = try activateComposable(
                self.allocator,
                gen.class_id_StackLayout,
                &gen.IID_IStackLayoutFactory,
                gen.IStackLayoutFactory_Vtbl,
            );
            var transferred = false;
            errdefer if (!transferred) comRelease(sl_obj);
            var sl = try queryInterface(sl_obj, &gen.IID_IStackLayout, gen.IStackLayout_Vtbl);
            defer sl.deinit();
            try abi.check(sl.vtbl.put_Orientation(sl.ptr, orientation));
            try abi.check(sl.vtbl.put_Spacing(sl.ptr, spacing));
            var repeater = try queryInterface(obj, &gen.IID_IItemsRepeater, gen.IItemsRepeater_Vtbl);
            defer repeater.deinit();
            try abi.check(repeater.vtbl.put_Layout(repeater.ptr, sl_obj));
            transferred = true;
            try self.itemsrepeater_layout_set.put(id, {});
            return;
        }

        if (std.mem.eql(u8, kind, "uniform_grid")) {
            const min_col: f64 = if (parts.next()) |s| (std.fmt.parseFloat(f64, s) catch 8) else 8;
            const item_size: f64 = if (parts.next()) |s| (std.fmt.parseFloat(f64, s) catch 0) else 0;
            const min_row: f64 = if (parts.next()) |s| (std.fmt.parseFloat(f64, s) catch 8) else 8;
            const max_rows: i32 = if (parts.next()) |s| (std.fmt.parseInt(i32, s, 10) catch 0) else 0;

            const ugl = try activateComposable(
                self.allocator,
                gen.class_id_UniformGridLayout,
                &gen.IID_IUniformGridLayoutFactory,
                gen.IUniformGridLayoutFactory_Vtbl,
            );
            var transferred = false;
            errdefer if (!transferred) comRelease(ugl);
            var ug = try queryInterface(ugl, &gen.IID_IUniformGridLayout, gen.IUniformGridLayout_Vtbl);
            defer ug.deinit();
            try abi.check(ug.vtbl.put_Orientation(ug.ptr, 1));
            try abi.check(ug.vtbl.put_MinColumnSpacing(ug.ptr, min_col));
            try abi.check(ug.vtbl.put_MinRowSpacing(ug.ptr, min_row));
            if (item_size > 0) {
                try abi.check(ug.vtbl.put_MinItemWidth(ug.ptr, item_size));
                try abi.check(ug.vtbl.put_MinItemHeight(ug.ptr, item_size));
            }
            if (max_rows > 0) try abi.check(ug.vtbl.put_MaximumRowsOrColumns(ug.ptr, max_rows));
            var repeater = try queryInterface(obj, &gen.IID_IItemsRepeater, gen.IItemsRepeater_Vtbl);
            defer repeater.deinit();
            try abi.check(repeater.vtbl.put_Layout(repeater.ptr, ugl));
            transferred = true;
            try self.itemsrepeater_layout_set.put(id, {});
            return;
        }

        if (std.mem.eql(u8, kind, "activity_feed")) {
            const params = activity_feed_layout.Params.parse(spec_text) orelse {
                try self.skipUnsupportedOn(id, .generated, "malformed activity_feed Layout spec (soft-skipped)");
                return;
            };
            const created = try activity_feed_layout.ActivityFeedLayout.create(self.allocator, params);
            var repeater = try queryInterface(obj, &gen.IID_IItemsRepeater, gen.IItemsRepeater_Vtbl);
            defer repeater.deinit();
            try abi.check(repeater.vtbl.put_Layout(repeater.ptr, created.layout));
            try self.itemsrepeater_layout_set.put(id, {});
            return;
        }

        try self.skipUnsupportedOn(id, .generated, "unknown ItemsRepeater Layout spec (soft-skipped)");
    }

    fn setItemsViewLinedFlow(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, parts: *std.mem.SplitIterator(u8, .scalar)) !void {
        const line_spacing: f64 = if (parts.next()) |s| (std.fmt.parseFloat(f64, s) catch 4) else 4;
        const min_item_spacing: f64 = if (parts.next()) |s| (std.fmt.parseFloat(f64, s) catch 4) else 4;
        const line_height: f64 = if (parts.next()) |s| (std.fmt.parseFloat(f64, s) catch 0) else 0;
        const stretch: i32 = if (parts.next()) |s| (std.fmt.parseInt(i32, s, 10) catch 0) else 0;

        if (self.itemsview_layouts.get(id)) |entry| {
            if (entry.kind == .lined_flow) {
                var lf = try queryInterface(entry.obj, &gen.IID_ILinedFlowLayout, gen.ILinedFlowLayout_Vtbl);
                defer lf.deinit();
                try abi.check(lf.vtbl.put_LineSpacing(lf.ptr, line_spacing));
                try abi.check(lf.vtbl.put_MinItemSpacing(lf.ptr, min_item_spacing));
                if (line_height > 0) try abi.check(lf.vtbl.put_LineHeight(lf.ptr, line_height));
                if (stretch != 0) try abi.check(lf.vtbl.put_ItemsStretch(lf.ptr, stretch));
                try self.itemsview_layout_set.put(id, {});
                return;
            }
        }

        const lfl = try activateComposable(
            self.allocator,
            gen.class_id_LinedFlowLayout,
            &gen.IID_ILinedFlowLayoutFactory,
            gen.ILinedFlowLayoutFactory_Vtbl,
        );
        var transferred = false;
        errdefer if (!transferred) comRelease(lfl);
        var lf = try queryInterface(lfl, &gen.IID_ILinedFlowLayout, gen.ILinedFlowLayout_Vtbl);
        defer lf.deinit();
        try abi.check(lf.vtbl.put_LineSpacing(lf.ptr, line_spacing));
        try abi.check(lf.vtbl.put_MinItemSpacing(lf.ptr, min_item_spacing));
        if (line_height > 0) try abi.check(lf.vtbl.put_LineHeight(lf.ptr, line_height));
        if (stretch != 0) try abi.check(lf.vtbl.put_ItemsStretch(lf.ptr, stretch));

        var iv = try queryInterface(obj, &gen.IID_IItemsView, gen.IItemsView_Vtbl);
        defer iv.deinit();
        try abi.check(iv.vtbl.put_Layout(iv.ptr, lfl));
        transferred = true;
        try self.cacheItemsViewLayout(id, lfl, .lined_flow);
        try self.itemsview_layout_set.put(id, {});
    }

    fn propertyValueStatics(allocator: std.mem.Allocator) !abi.ComPtr(IPropertyValueStatics_Vtbl) {
        var cid = try hstring.HString.initUtf8(allocator, "Windows.Foundation.PropertyValue");
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &IID_IPropertyValueStatics, &raw));
        return abi.ComPtr(IPropertyValueStatics_Vtbl).init(raw, abi.currentThreadId());
    }

    const IID_IUriRuntimeClassFactory = abi.Guid.initString("44a9796f-723e-4fdf-a218-033e75b0c084");
    const IUriRuntimeClassFactory_Vtbl = extern struct {
        base: abi.IInspectable_Vtbl,
        CreateUri: *const fn (*anyopaque, ?abi.HSTRING, *?*anyopaque) callconv(.winapi) abi.HRESULT,
    };

    fn createUri(allocator: std.mem.Allocator, hs: ?abi.HSTRING) !*anyopaque {
        var cid = try hstring.HString.initUtf8(allocator, "Windows.Foundation.Uri");
        defer cid.deinit();
        var raw: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &IID_IUriRuntimeClassFactory, &raw));
        var f = abi.ComPtr(IUriRuntimeClassFactory_Vtbl).init(raw, abi.currentThreadId());
        defer f.deinit();
        var out: ?*anyopaque = null;
        try abi.check(f.vtbl.CreateUri(f.ptr, hs, &out));
        return out.?;
    }

    fn resolveAppxUri(allocator: std.mem.Allocator, uri: []const u8) !?[]const u8 {
        const prefix = "ms-appx:///";
        if (!std.mem.startsWith(u8, uri, prefix)) return null;
        var buf: [4096]u16 = undefined;
        const n = w.kernel32.GetModuleFileNameW(w.kernel32.GetModuleHandleW(null), @ptrCast(&buf), @intCast(buf.len));
        if (n == 0 or n >= buf.len) return null;
        const exe = try std.unicode.utf16LeToUtf8Alloc(allocator, buf[0..n]);
        defer allocator.free(exe);
        const dir = std.fs.path.dirname(exe) orelse return null;
        return try std.fmt.allocPrint(allocator, "file:///{s}/{s}", .{ dir, uri[prefix.len..] });
    }

    fn createDslUri(allocator: std.mem.Allocator, uri: []const u8) !*anyopaque {
        const resolved = try resolveAppxUri(allocator, uri);
        defer if (resolved) |r| allocator.free(r);
        var hs = try hstring.HString.initUtf8(allocator, resolved orelse uri);
        defer hs.deinit();
        return createUri(allocator, hs.handle);
    }

    fn setPathIconData(self: *WinUiAdapter, id: ObjectId, data: []const u8) !void {
        const obj = try self.get(id);
        const geometry = try self.materialize(geometry_target_type, data);
        defer comRelease(geometry);

        var pi = queryInterface(obj, &gen.IID_IPathIcon, gen.IPathIcon_Vtbl) catch null;
        if (pi) |*p| {
            defer p.deinit();
            return abi.check(p.vtbl.put_Data(p.ptr, geometry));
        }
        var path = try queryInterface(obj, &gen.IID_IPath, gen.IPath_Vtbl);
        defer path.deinit();
        try abi.check(path.vtbl.put_Data(path.ptr, geometry));
    }

    fn setPointsData(self: *WinUiAdapter, id: ObjectId, data: []const u8, is_polygon: bool) !void {
        const obj = try self.get(id);
        const points = self.materialize(point_collection_target_type, data) catch |e| {
            log.err("adapter: set_prop(points) skipped on {s} — PointCollection " ++
                "materialize failed ({s}); no local value written\n", .{ self.objectLabel(id), @errorName(e) });
            return;
        };
        defer comRelease(points);
        if (is_polygon) {
            var polygon = try queryInterface(obj, &gen.IID_IPolygon, gen.IPolygon_Vtbl);
            defer polygon.deinit();
            try abi.check(polygon.vtbl.put_Points(polygon.ptr, points));
        } else {
            var polyline = try queryInterface(obj, &gen.IID_IPolyline, gen.IPolyline_Vtbl);
            defer polyline.deinit();
            try abi.check(polyline.vtbl.put_Points(polyline.ptr, points));
        }
    }

    fn setBitmapIconUri(self: *WinUiAdapter, obj: *anyopaque, uri: []const u8) !void {
        const uri_obj = try createDslUri(self.allocator, uri);
        defer comRelease(uri_obj);
        var bis = try queryInterface(obj, &gen.IID_IBitmapIconSource, gen.IBitmapIconSource_Vtbl);
        defer bis.deinit();
        try abi.check(bis.vtbl.put_UriSource(bis.ptr, uri_obj));
    }

    fn setWebView2Source(self: *WinUiAdapter, obj: *anyopaque, spec: []const u8) !void {
        var st: ?*WebView2InitState = null;
        var it = self.webview2_inits.iterator();
        while (it.next()) |e| {
            if (e.value_ptr.*.obj == obj) {
                st = e.value_ptr.*;
                break;
            }
        }
        if (st) |s| {
            const copy = try self.allocator.dupe(u8, spec);
            if (s.source) |old| self.allocator.free(old);
            s.source = copy;
            s.source_written = false;
            self.flushWebView2Source(s, obj);
            return;
        }
        try self.writeWebView2Source(obj, spec);
    }

    fn writeWebView2Source(self: *WinUiAdapter, obj: *anyopaque, spec: []const u8) !void {
        const uri_obj = try createDslUri(self.allocator, spec);
        defer comRelease(uri_obj);
        try putOn(obj, &gen.IID_IWebView2, gen.IWebView2_Vtbl, "put_Source", uri_obj);
    }

    fn flushWebView2Source(self: *WinUiAdapter, st: *WebView2InitState, obj: *anyopaque) void {
        if (!st.core_ready) return;
        if (st.source_written) return;
        const spec = st.source orelse return;
        self.writeWebView2Source(obj, spec) catch |e| {
            std.debug.print("adapter: WebView2 Source write failed: {s}\n", .{@errorName(e)});
            return;
        };
        st.source_written = true;
    }

    fn ensureWebView2Init(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque) !void {
        if (self.webview2_inits.contains(id)) return;
        const st = try self.allocator.create(WebView2InitState);
        st.* = .{ .adapter = self, .id = id, .obj = obj };
        try self.webview2_inits.put(id, st);

        if (queryInterface(obj, &gen.IID_IWebView2, gen.IWebView2_Vtbl)) |const_wv| {
            var wv = const_wv;
            defer wv.deinit();
            const ch = try WebView2CoreInitializedHandler.create(self.allocator, st);
            st.core_init_handler = @ptrCast(ch);
            var itoken: gen.EventRegistrationToken = undefined;
            if (abi.check(wv.vtbl.add_CoreWebView2Initialized(wv.ptr, st.core_init_handler, &itoken))) |_| {
                st.core_init_token = itoken;
            } else |e| {
                _ = ch.vtbl.base.Release(st.core_init_handler.?);
                st.core_init_handler = null;
                std.debug.print("adapter: WebView2 add_CoreWebView2Initialized failed: {s}\n", .{@errorName(e)});
            }
        } else |_| {}

        var fe = queryInterface(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl) catch {
            self.ensureWebView2Core(st, obj);
            return;
        };
        defer fe.deinit();

        var loaded: bool = false;
        _ = fe.vtbl.get_IsLoaded(fe.ptr, &loaded);
        if (loaded) {
            self.ensureWebView2Core(st, obj);
            return;
        }

        const h = try WebView2LoadedHandler.create(self.allocator, st);
        st.handler = @ptrCast(h);
        var token: gen.EventRegistrationToken = undefined;
        abi.check(fe.vtbl.add_Loaded(fe.ptr, st.handler, &token)) catch |e| {
            _ = self.webview2_inits.fetchRemove(id);
            st.alive = false;
            _ = h.vtbl.base.Release(st.handler.?);
            return e;
        };
        st.token = token;
        st.registered = true;
    }

    fn ensureWebView2Core(self: *WinUiAdapter, st: *WebView2InitState, obj: *anyopaque) void {
        _ = self;
        if (st.ensured) return;
        st.ensured = true;
        var wv = queryInterface(obj, &gen.IID_IWebView2, gen.IWebView2_Vtbl) catch return;
        defer wv.deinit();
        var action: ?*anyopaque = null;
        if (abi.check(wv.vtbl.EnsureCoreWebView2Async(wv.ptr, &action))) |_| {
            st.action = action;
        } else |e| {
            std.debug.print("adapter: WebView2 EnsureCoreWebView2Async failed: {s}\n", .{@errorName(e)});
        }
    }

    fn cancelWebView2Init(self: *WinUiAdapter, id: ObjectId) void {
        const got = self.webview2_inits.fetchRemove(id) orelse return;
        const st = got.value;
        st.alive = false;
        if (st.action) |a| {
            comRelease(a);
            st.action = null;
        }
        if (st.source) |src| {
            self.allocator.free(src);
            st.source = null;
        }
        if (st.core_init_token) |tok| {
            if (queryInterface(st.obj, &gen.IID_IWebView2, gen.IWebView2_Vtbl)) |const_wv| {
                var wv = const_wv;
                defer wv.deinit();
                _ = wv.vtbl.remove_CoreWebView2Initialized(wv.ptr, tok);
            } else |_| {}
            st.core_init_token = null;
        }
        if (st.core_init_handler) |h| {
            var unk = abi.ComPtr(abi.IUnknown_Vtbl).init(h, abi.currentThreadId());
            _ = unk.vtbl.Release(h);
            st.core_init_handler = null;
        }
        if (st.registered) {
            if (st.token) |tok| {
                if (queryInterface(st.obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl)) |const_fe| {
                    var fe = const_fe;
                    defer fe.deinit();
                    _ = fe.vtbl.remove_Loaded(fe.ptr, tok);
                } else |_| {}
            }
            st.registered = false;
        }
        if (st.handler) |h| {
            var unk = abi.ComPtr(abi.IUnknown_Vtbl).init(h, abi.currentThreadId());
            _ = unk.vtbl.Release(h);
            st.handler = null;
        }
        self.allocator.destroy(st);
    }

    fn setMediaSource(self: *WinUiAdapter, obj: *anyopaque, spec: []const u8) !void {
        if (spec.len == 0) {
            try putOn(obj, &gen.IID_IMediaPlayerElement, gen.IMediaPlayerElement_Vtbl, "put_Source", @as(?*anyopaque, null));
            return;
        }
        const uri_obj = try createDslUri(self.allocator, spec);
        defer comRelease(uri_obj);

        var cid = try hstring.HString.initUtf8(self.allocator, "Windows.Media.Core.MediaSource");
        defer cid.deinit();
        var raw_factory: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IMediaSourceStatics, &raw_factory));
        var statics = abi.ComPtr(gen.IMediaSourceStatics_Vtbl).init(raw_factory, abi.currentThreadId());
        defer statics.deinit();

        var raw_source: ?*anyopaque = null;
        try abi.check(statics.vtbl.CreateFromUri(statics.ptr, uri_obj, &raw_source));
        const source = raw_source orelse return error.MediaSourceUnavailable;
        defer comRelease(source);

        const IID_IMediaPlaybackSource = abi.Guid.initString("ef9dc2bc-9317-4696-b051-2bad643177b5");
        var playback = queryInterface(source, &IID_IMediaPlaybackSource, abi.IInspectable_Vtbl) catch
            return error.MediaPlaybackSourceUnavailable;
        defer playback.deinit();
        try putOn(obj, &gen.IID_IMediaPlayerElement, gen.IMediaPlayerElement_Vtbl, "put_Source", playback.ptr);
    }

    fn setMediaPlayback(self: *WinUiAdapter, obj: *anyopaque, want: ?bool) !void {
        _ = self;
        const play = want orelse return;
        var element = queryInterface(obj, &gen.IID_IMediaPlayerElement, gen.IMediaPlayerElement_Vtbl) catch return;
        defer element.deinit();
        var raw_player: ?*anyopaque = null;
        abi.check(element.vtbl.get_MediaPlayer(element.ptr, &raw_player)) catch return;
        const player = raw_player orelse return;
        defer comRelease(player);
        var mp = queryInterface(player, &gen.IID_IMediaPlayer, gen.IMediaPlayer_Vtbl) catch return;
        defer mp.deinit();
        if (play) {
            abi.check(mp.vtbl.Play(mp.ptr)) catch return;
        } else {
            abi.check(mp.vtbl.Pause(mp.ptr)) catch return;
        }
    }

    fn parseGeopoint(text: []const u8) ?gen.BasicGeoposition {
        var it = std.mem.splitScalar(u8, text, ',');
        const lat_s = it.next() orelse return null;
        const lon_s = it.next() orelse return null;
        const alt_s = it.next();
        if (it.next() != null) return null;
        const lat = std.fmt.parseFloat(f64, std.mem.trim(u8, lat_s, " \t")) catch return null;
        const lon = std.fmt.parseFloat(f64, std.mem.trim(u8, lon_s, " \t")) catch return null;
        const alt = if (alt_s) |s| std.fmt.parseFloat(f64, std.mem.trim(u8, s, " \t")) catch return null else 0;
        return .{ .Latitude = lat, .Longitude = lon, .Altitude = alt };
    }

    fn parseMapIconSpecs(allocator: std.mem.Allocator, text: []const u8) ![]gen.BasicGeoposition {
        var list: std.ArrayListUnmanaged(gen.BasicGeoposition) = .empty;
        errdefer list.deinit(allocator);
        var it = std.mem.splitScalar(u8, text, ';');
        while (it.next()) |entry_raw| {
            const entry = std.mem.trim(u8, entry_raw, " \t");
            if (entry.len == 0) continue;
            const colon = std.mem.indexOfScalar(u8, entry, ':') orelse return error.InvalidMapElementSpec;
            if (!std.mem.eql(u8, std.mem.trim(u8, entry[0..colon], " \t"), "icon"))
                return error.InvalidMapElementSpec;
            const p = parseGeopoint(std.mem.trim(u8, entry[colon + 1 ..], " \t")) orelse
                return error.InvalidMapElementSpec;
            try list.append(allocator, p);
        }
        return list.toOwnedSlice(allocator);
    }

    fn makeGeopoint(self: *WinUiAdapter, lat: f64, lon: f64, alt: f64) !*anyopaque {
        var cid = try hstring.HString.initUtf8(self.allocator, gen.class_id_Geopoint);
        defer cid.deinit();
        var raw_factory: *anyopaque = undefined;
        try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IGeopointFactory, &raw_factory));
        var factory = abi.ComPtr(gen.IGeopointFactory_Vtbl).init(raw_factory, abi.currentThreadId());
        defer factory.deinit();
        var gp: ?*anyopaque = null;
        try abi.check(factory.vtbl.Create(factory.ptr, gen.BasicGeoposition{
            .Latitude = lat,
            .Longitude = lon,
            .Altitude = alt,
        }, &gp));
        return gp orelse error.GeopointUnavailable;
    }

    fn setMapCenter(self: *WinUiAdapter, obj: *anyopaque, text: []const u8) !void {
        const p = parseGeopoint(text) orelse
            return skipUnsupported(.generated, "MapControl.Center needs 'lat,lon[,alt]'");
        const gp = try self.makeGeopoint(p.Latitude, p.Longitude, p.Altitude);
        defer comRelease(gp);
        try putOn(obj, &gen.IID_IMapControl, gen.IMapControl_Vtbl, "put_Center", gp);
    }

    fn setMapIconLocation(self: *WinUiAdapter, obj: *anyopaque, text: []const u8) !void {
        const p = parseGeopoint(text) orelse
            return skipUnsupported(.generated, "MapIcon.Location needs 'lat,lon[,alt]'");
        const gp = try self.makeGeopoint(p.Latitude, p.Longitude, p.Altitude);
        defer comRelease(gp);
        try putOn(obj, &gen.IID_IMapIcon, gen.IMapIcon_Vtbl, "put_Location", gp);
    }

    fn makeMapIcon(self: *WinUiAdapter, p: gen.BasicGeoposition) !*anyopaque {
        const icon = try activateComposable(
            self.allocator,
            gen.class_id_MapIcon,
            &gen.IID_IMapIconFactory,
            gen.IMapIconFactory_Vtbl,
        );
        errdefer comRelease(icon);
        const gp = try self.makeGeopoint(p.Latitude, p.Longitude, p.Altitude);
        defer comRelease(gp);
        try putOn(icon, &gen.IID_IMapIcon, gen.IMapIcon_Vtbl, "put_Location", gp);
        return icon;
    }

    fn appendMapIcons(self: *WinUiAdapter, vec: *collections.IVector, positions: []const gen.BasicGeoposition) void {
        for (positions) |p| {
            const icon = self.makeMapIcon(p) catch |e| {
                std.debug.print("adapter: MapIcon create skipped ({s})\n", .{@errorName(e)});
                continue;
            };
            const hr = vec.vtbl.Append(vec.ptr, icon);
            comRelease(icon);
            if (abi.hrBits(hr) != abi.S_OK)
                std.debug.print("adapter: MapIcon Append skipped (hr=0x{x})\n", .{abi.hrBits(hr)});
        }
    }

    fn makeMapElementsLayer(self: *WinUiAdapter, positions: []const gen.BasicGeoposition) !*anyopaque {
        const layer = try activateComposable(
            self.allocator,
            gen.class_id_MapElementsLayer,
            &gen.IID_IMapElementsLayerFactory,
            gen.IMapElementsLayerFactory_Vtbl,
        );
        errdefer comRelease(layer);
        var li = try queryInterface(layer, &gen.IID_IMapElementsLayer, gen.IMapElementsLayer_Vtbl);
        defer li.deinit();
        var raw: ?*anyopaque = null;
        try abi.check(li.vtbl.get_MapElements(li.ptr, &raw));
        const elements_obj = raw orelse return error.MapElementsUnavailable;
        var elements = collections.IVector.init(elements_obj, abi.currentThreadId());
        defer elements.deinit();
        _ = elements.vtbl.Clear(elements.ptr);
        self.appendMapIcons(&elements, positions);
        return layer;
    }

    fn setMapLayers(self: *WinUiAdapter, obj: *anyopaque, text: []const u8) !void {
        const positions = parseMapIconSpecs(self.allocator, text) catch
            return skipUnsupported(.generated, "MapControl.Layers needs 'icon:lat,lon;...' (soft-skipped)");
        defer self.allocator.free(positions);
        var map = try queryInterface(obj, &gen.IID_IMapControl, gen.IMapControl_Vtbl);
        defer map.deinit();
        var raw: ?*anyopaque = null;
        try abi.check(map.vtbl.get_Layers(map.ptr, &raw));
        const layers_obj = raw orelse return;
        var vec = collections.IVector.init(layers_obj, abi.currentThreadId());
        defer vec.deinit();
        _ = vec.vtbl.Clear(vec.ptr);
        for (positions) |p| {
            const layer = self.makeMapElementsLayer(&.{p}) catch |e| {
                std.debug.print("adapter: MapElementsLayer create skipped ({s})\n", .{@errorName(e)});
                continue;
            };
            const hr = vec.vtbl.Append(vec.ptr, layer);
            comRelease(layer);
            if (abi.hrBits(hr) != abi.S_OK)
                std.debug.print("adapter: MapElementsLayer Append skipped (hr=0x{x})\n", .{abi.hrBits(hr)});
        }
    }

    fn setMapElementsLayerElements(self: *WinUiAdapter, obj: *anyopaque, text: []const u8) !void {
        const positions = parseMapIconSpecs(self.allocator, text) catch
            return skipUnsupported(.generated, "MapElementsLayer.MapElements needs 'icon:lat,lon;...' (soft-skipped)");
        defer self.allocator.free(positions);
        var layer = try queryInterface(obj, &gen.IID_IMapElementsLayer, gen.IMapElementsLayer_Vtbl);
        defer layer.deinit();
        var raw: ?*anyopaque = null;
        try abi.check(layer.vtbl.get_MapElements(layer.ptr, &raw));
        const elements_obj = raw orelse return;
        var vec = collections.IVector.init(elements_obj, abi.currentThreadId());
        defer vec.deinit();
        _ = vec.vtbl.Clear(vec.ptr);
        self.appendMapIcons(&vec, positions);
    }

    fn setBitmapIconControlUri(self: *WinUiAdapter, obj: *anyopaque, uri: []const u8) !void {
        const uri_obj = try createDslUri(self.allocator, uri);
        defer comRelease(uri_obj);
        try putOn(obj, &gen.IID_IBitmapIcon, gen.IBitmapIcon_Vtbl, "put_UriSource", uri_obj);
    }

    const IID_IImageIcon = abi.Guid.initString("78a7b526-e635-59c6-93a1-d7e3c2fac6d5");
    const IImageIcon_Vtbl = extern struct {
        base: abi.IInspectable_Vtbl,
        get_Source: *const fn (*anyopaque, *?*anyopaque) callconv(.winapi) abi.HRESULT,
        put_Source: *const fn (*anyopaque, ?*anyopaque) callconv(.winapi) abi.HRESULT,
    };

    fn buildImageIconSvgSource(self: *WinUiAdapter, uri_obj: *anyopaque) !?*anyopaque {
        const svg = try activateComposable(
            self.allocator,
            class_id_SvgImageSource,
            &IID_ISvgImageSourceFactory,
            ISvgImageSourceFactory_Vtbl,
        );
        defer comRelease(svg);
        var svg_iface = try queryInterface(svg, &IID_ISvgImageSource, ISvgImageSource_Vtbl);
        defer svg_iface.deinit();
        try abi.check(svg_iface.vtbl.put_UriSource(svg_iface.ptr, uri_obj));
        const image_source = try queryInterface(svg, &IID_IImageSource, abi.IInspectable_Vtbl);
        return image_source.ptr;
    }

    fn setImageIconSource(self: *WinUiAdapter, obj: *anyopaque, uri: []const u8) !void {
        var icon = try queryInterface(obj, &IID_IImageIcon, IImageIcon_Vtbl);
        defer icon.deinit();

        if (uri.len == 0) {
            try abi.check(icon.vtbl.put_Source(icon.ptr, null));
            return;
        }
        const uri_obj = try createDslUri(self.allocator, uri);
        defer comRelease(uri_obj);

        var bitmap: ?*anyopaque = null;
        defer if (bitmap) |b| comRelease(b);
        var source_obj: ?*anyopaque = null;
        defer if (source_obj) |so| comRelease(so);
        if (isSvgUri(uri)) {
            source_obj = buildImageIconSvgSource(self, uri_obj) catch |e| blk: {
                log.err("adapter: ImageIcon SVG source failed for '{s}' ({s}); leaving blank\n", .{ uri, @errorName(e) });
                break :blk @as(?*anyopaque, null);
            };
        } else {
            bitmap = try activateInstance(self.allocator, gen.class_id_BitmapImage);
            var bi = try queryInterface(bitmap.?, &gen.IID_IBitmapImage, gen.IBitmapImage_Vtbl);
            defer bi.deinit();
            try abi.check(bi.vtbl.put_UriSource(bi.ptr, uri_obj));
            const image_source = try queryInterface(bitmap.?, &IID_IImageSource, abi.IInspectable_Vtbl);
            source_obj = image_source.ptr;
        }
        try abi.check(icon.vtbl.put_Source(icon.ptr, source_obj));
    }

    fn setImageIconSourceImage(self: *WinUiAdapter, obj: *anyopaque, uri: []const u8) !void {
        var icon_src = try queryInterface(obj, &gen.IID_IImageIconSource, gen.IImageIconSource_Vtbl);
        defer icon_src.deinit();

        if (uri.len == 0) {
            try abi.check(icon_src.vtbl.put_ImageSource(icon_src.ptr, null));
            return;
        }
        const uri_obj = try createDslUri(self.allocator, uri);
        defer comRelease(uri_obj);

        var bitmap: ?*anyopaque = null;
        defer if (bitmap) |b| comRelease(b);
        var source_obj: ?*anyopaque = null;
        defer if (source_obj) |so| comRelease(so);

        if (isSvgUri(uri)) {
            source_obj = buildImageIconSvgSource(self, uri_obj) catch |e| blk: {
                log.err("adapter: ImageIconSource SVG source failed for '{s}' ({s}); leaving blank\n", .{ uri, @errorName(e) });
                break :blk @as(?*anyopaque, null);
            };
        } else {
            bitmap = try activateInstance(self.allocator, gen.class_id_BitmapImage);
            var bi = try queryInterface(bitmap.?, &gen.IID_IBitmapImage, gen.IBitmapImage_Vtbl);
            defer bi.deinit();
            try abi.check(bi.vtbl.put_UriSource(bi.ptr, uri_obj));
            const image_source = try queryInterface(bitmap.?, &IID_IImageSource, abi.IInspectable_Vtbl);
            source_obj = image_source.ptr;
        }
        try abi.check(icon_src.vtbl.put_ImageSource(icon_src.ptr, source_obj));
    }

    fn setSystemBackdrop(self: *WinUiAdapter, obj: *anyopaque, kind: []const u8) !void {
        var elem = try queryInterface(obj, &gen.IID_ISystemBackdropElement, gen.ISystemBackdropElement_Vtbl);
        defer elem.deinit();

        if (kind.len == 0 or std.mem.eql(u8, kind, "none")) {
            try abi.check(elem.vtbl.put_SystemBackdrop(elem.ptr, null));
            return;
        }

        var backdrop: ?*anyopaque = null;
        defer if (backdrop) |b| comRelease(b);
        if (std.mem.eql(u8, kind, "mica") or std.mem.eql(u8, kind, "mica_alt")) {
            backdrop = try activateComposable(
                self.allocator,
                gen.class_id_MicaBackdrop,
                &gen.IID_IMicaBackdropFactory,
                gen.IMicaBackdropFactory_Vtbl,
            );
            var mica = try queryInterface(backdrop.?, &gen.IID_IMicaBackdrop, gen.IMicaBackdrop_Vtbl);
            defer mica.deinit();
            try abi.check(mica.vtbl.put_Kind(mica.ptr, if (std.mem.eql(u8, kind, "mica_alt")) 1 else 0));
        } else if (std.mem.eql(u8, kind, "desktop_acrylic")) {
            backdrop = try activateComposable(
                self.allocator,
                gen.class_id_DesktopAcrylicBackdrop,
                &gen.IID_IDesktopAcrylicBackdropFactory,
                gen.IDesktopAcrylicBackdropFactory_Vtbl,
            );
        } else {
            return skipUnsupported(.generated, "SystemBackdropElement.SystemBackdrop expects none|mica|mica_alt|desktop_acrylic");
        }
        try abi.check(elem.vtbl.put_SystemBackdrop(elem.ptr, backdrop));
    }

    fn setSystemBackdropCornerRadius(self: *WinUiAdapter, obj: *anyopaque, radius: []const u8) !void {
        _ = self;
        const r = std.fmt.parseFloat(f64, radius) catch {
            return skipUnsupported(.generated, "SystemBackdropElement.CornerRadius expects a number");
        };
        var elem = try queryInterface(obj, &gen.IID_ISystemBackdropElement, gen.ISystemBackdropElement_Vtbl);
        defer elem.deinit();
        try abi.check(elem.vtbl.put_CornerRadius(elem.ptr, .{
            .TopLeft = r,
            .TopRight = r,
            .BottomRight = r,
            .BottomLeft = r,
        }));
    }

    fn setAutoSuggestQueryIcon(self: *WinUiAdapter, obj: *anyopaque, glyph: []const u8) !void {
        const a = self.allocator;
        const codepoint = queryIconSymbolFromGlyph(glyph) orelse {
            try skipUnsupported(.generated, "AutoSuggestBox.QueryIcon expects a single UTF-8 glyph code point");
            return;
        };
        const icon = try activateSymbolIcon(a, codepoint);
        defer comRelease(icon);
        try putOn(obj, &gen.IID_IAutoSuggestBox, gen.IAutoSuggestBox_Vtbl, "put_QueryIcon", icon);
    }

    fn setNumberBoxFormatter(self: *WinUiAdapter, obj: *anyopaque, spec: []const u8) !void {
        const parsed = parseFormatterSpec(spec) orelse {
            std.debug.print("adapter: NumberFormatter spec needs <increment>,<intDigits>,<fracDigits>\n", .{});
            return;
        };
        const increment = parsed.increment;
        const integer_digits = parsed.integer_digits;
        const fraction_digits = parsed.fraction_digits;
        const a = self.allocator;

        const rounder_obj = try activateInstance(a, gen.class_id_IncrementNumberRounder);
        defer comRelease(rounder_obj);
        var rounder = try queryInterface(rounder_obj, &gen.IID_IIncrementNumberRounder, gen.IIncrementNumberRounder_Vtbl);
        defer rounder.deinit();
        try abi.check(rounder.vtbl.put_Increment(rounder.ptr, increment));
        try abi.check(rounder.vtbl.put_RoundingAlgorithm(rounder.ptr, gen.RoundingAlgorithm.RoundHalfUp));

        const formatter_obj = try activateInstance(a, gen.class_id_DecimalFormatter);
        defer comRelease(formatter_obj);
        var opts = try queryInterface(formatter_obj, &gen.IID_INumberFormatterOptions, gen.INumberFormatterOptions_Vtbl);
        defer opts.deinit();
        try abi.check(opts.vtbl.put_IntegerDigits(opts.ptr, integer_digits));
        try abi.check(opts.vtbl.put_FractionDigits(opts.ptr, fraction_digits));
        var ro = try queryInterface(formatter_obj, &gen.IID_INumberRounderOption, gen.INumberRounderOption_Vtbl);
        defer ro.deinit();
        var nr = try queryInterface(rounder_obj, &gen.IID_INumberRounder, gen.INumberRounder_Vtbl);
        defer nr.deinit();
        try abi.check(ro.vtbl.put_NumberRounder(ro.ptr, nr.ptr));

        var nf = try queryInterface(formatter_obj, &gen.IID_INumberFormatter, gen.INumberFormatter_Vtbl);
        defer nf.deinit();
        try putOn(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl, "put_NumberFormatter", nf.ptr);
    }

    fn setMenuFlyoutItemIcon(self: *WinUiAdapter, obj: *anyopaque, glyph: []const u8) !void {
        const a = self.allocator;
        const icon = try activateComposable(a, gen.class_id_FontIcon, &gen.IID_IFontIconFactory, gen.IFontIconFactory_Vtbl);
        defer comRelease(icon);
        var fi = try queryInterface(icon, &gen.IID_IFontIcon, gen.IFontIcon_Vtbl);
        defer fi.deinit();
        var hg = try hstring.HString.initUtf8(a, glyph);
        defer hg.deinit();
        try abi.check(fi.vtbl.put_Glyph(fi.ptr, hg.handle));
        try putOn(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl, "put_Icon", icon);
    }
    const items_panel_ns = "http://schemas.microsoft.com/winfx/2006/xaml/presentation";

    fn itemsPanelOrientation(token: []const u8) ?[]const u8 {
        if (std.mem.eql(u8, token, "v")) return "Vertical";
        if (std.mem.eql(u8, token, "h")) return "Horizontal";
        return null;
    }

    fn itemsPanelXaml(self: *WinUiAdapter, spec: []const u8) ![]u8 {
        const a = self.allocator;
        const wrap = "items_wrap_grid:";
        if (std.mem.startsWith(u8, spec, wrap)) {
            const cols = std.fmt.parseInt(i32, spec[wrap.len..], 10) catch return error.UnknownItemsPanelSpec;
            return try std.fmt.allocPrint(a, "<ItemsPanelTemplate xmlns='{s}'><ItemsWrapGrid MaximumRowsOrColumns='{d}' Orientation='Horizontal'/></ItemsPanelTemplate>", .{ items_panel_ns, cols });
        }
        const virt = "virtualizing_stack:";
        if (std.mem.startsWith(u8, spec, virt)) {
            const orient = itemsPanelOrientation(spec[virt.len..]) orelse return error.UnknownItemsPanelSpec;
            return try std.fmt.allocPrint(a, "<ItemsPanelTemplate xmlns='{s}'><VirtualizingStackPanel Orientation='{s}'/></ItemsPanelTemplate>", .{ items_panel_ns, orient });
        }
        const stack = "items_stack:";
        if (std.mem.startsWith(u8, spec, stack)) {
            var suffix_it = std.mem.splitScalar(u8, spec[stack.len..], '|');
            const orient = itemsPanelOrientation(suffix_it.next() orelse "") orelse return error.UnknownItemsPanelSpec;
            var scroll_attr: []const u8 = "";
            var valign_attr: []const u8 = "";
            var sticky_attr: []const u8 = "";
            while (suffix_it.next()) |token| {
                if (std.mem.eql(u8, token, "sticky")) {
                    sticky_attr = " AreStickyGroupHeadersEnabled='True'";
                } else if (std.mem.eql(u8, token, "bottom")) {
                    valign_attr = " VerticalAlignment='Bottom'";
                } else if (std.mem.eql(u8, token, "keep_items_in_view")) {
                    scroll_attr = " ItemsUpdatingScrollMode='KeepItemsInView'";
                } else if (std.mem.eql(u8, token, "keep_scroll_offset")) {
                    scroll_attr = " ItemsUpdatingScrollMode='KeepScrollOffset'";
                } else if (std.mem.eql(u8, token, "keep_last_item_in_view")) {
                    scroll_attr = " ItemsUpdatingScrollMode='KeepLastItemInView'";
                } else return error.UnknownItemsPanelSpec;
            }
            return try std.fmt.allocPrint(a, "<ItemsPanelTemplate xmlns='{s}'><ItemsStackPanel Orientation='{s}'{s}{s}{s}/></ItemsPanelTemplate>", .{ items_panel_ns, orient, scroll_attr, valign_attr, sticky_attr });
        }
        return error.UnknownItemsPanelSpec;
    }

    fn setItemsPanel(self: *WinUiAdapter, obj: *anyopaque, spec: []const u8) !void {
        const xaml = try self.itemsPanelXaml(spec);
        defer self.allocator.free(xaml);
        const template = try self.loadStyleXaml(xaml);
        defer comRelease(template);
        try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemsPanel", template);
    }

    fn itemContainerHAlignToken(spec: []const u8) ?[]const u8 {
        const prefix = "halign:";
        if (!std.mem.startsWith(u8, spec, prefix)) return null;
        const name = spec[prefix.len..];
        inline for (.{ "left", "center", "right", "stretch" }) |known| {
            if (std.mem.eql(u8, name, known)) return known;
        }
        return null;
    }

    fn setItemContainerStyleHAlign(self: *WinUiAdapter, obj: *anyopaque, h_align: []const u8, target: []const u8) !void {
        const xaml = try std.fmt.allocPrint(self.allocator, "<Style xmlns='{s}' TargetType='{s}'><Setter Property='HorizontalContentAlignment' Value='{s}'/></Style>", .{ items_panel_ns, target, h_align });
        defer self.allocator.free(xaml);
        const style = try self.cachedStyle(xaml);
        try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemContainerStyle", style);
    }

    fn parseItemContainerMargin(_: *WinUiAdapter, spec: []const u8) ![4]f32 {
        const prefix = "margin:";
        if (!std.mem.startsWith(u8, spec, prefix)) return error.UnknownItemContainerStyleSpec;
        var parts = std.mem.splitScalar(u8, spec[prefix.len..], ',');
        const parse_next = struct {
            fn f(it: *std.mem.SplitIterator(u8, .scalar)) !f32 {
                const s = it.next() orelse return error.UnknownItemContainerStyleSpec;
                return std.fmt.parseFloat(f32, s) catch error.UnknownItemContainerStyleSpec;
            }
        }.f;
        const l = try parse_next(&parts);
        const t = try parse_next(&parts);
        const r = try parse_next(&parts);
        const b = try parse_next(&parts);
        if (parts.next() != null) return error.UnknownItemContainerStyleSpec;
        return .{ l, t, r, b };
    }

    fn setListViewItemContainerStyle(self: *WinUiAdapter, obj: *anyopaque, spec: []const u8) !void {
        const margin = try self.parseItemContainerMargin(spec);
        return self.setItemContainerStyleMargin(obj, margin, "ListViewItem");
    }

    fn setItemContainerStyleMargin(self: *WinUiAdapter, obj: *anyopaque, margin: [4]f32, target: []const u8) !void {
        const xaml = try std.fmt.allocPrint(self.allocator, "<Style xmlns='{s}' TargetType='{s}'><Setter Property='Margin' Value='{d},{d},{d},{d}'/></Style>", .{ items_panel_ns, target, margin[0], margin[1], margin[2], margin[3] });
        defer self.allocator.free(xaml);
        const style = try self.cachedStyle(xaml);
        try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemContainerStyle", style);
    }

    fn pipStyleXaml(self: *WinUiAdapter, spec: ir.PipStyleWire, target: []const u8) ![]u8 {
        const a = self.allocator;
        if (spec.width == null and spec.height == null and spec.margin == null and spec.foreground == null)
            return error.InvalidPipStyleSpec;
        if (spec.width) |wid| {
            if (!std.math.isFinite(wid) or wid <= 0) return error.InvalidPipStyleSpec;
        }
        if (spec.height) |h| {
            if (!std.math.isFinite(h) or h <= 0) return error.InvalidPipStyleSpec;
        }
        if (spec.margin) |m| {
            for (m) |x| if (!std.math.isFinite(x)) return error.InvalidPipStyleSpec;
        }
        var out: std.ArrayListUnmanaged(u8) = .empty;
        errdefer out.deinit(a);
        try out.appendSlice(a, "<Style xmlns='");
        try out.appendSlice(a, items_panel_ns);
        try out.appendSlice(a, "' TargetType='");
        try out.appendSlice(a, target);
        try out.appendSlice(a, "'>");
        if (spec.width) |wid| {
            const s = try std.fmt.allocPrint(a, "<Setter Property='Width' Value='{d}'/>", .{wid});
            defer a.free(s);
            try out.appendSlice(a, s);
        }
        if (spec.height) |h| {
            const s = try std.fmt.allocPrint(a, "<Setter Property='Height' Value='{d}'/>", .{h});
            defer a.free(s);
            try out.appendSlice(a, s);
        }
        if (spec.margin) |m| {
            const s = try std.fmt.allocPrint(a, "<Setter Property='Margin' Value='{d},{d},{d},{d}'/>", .{ m[0], m[1], m[2], m[3] });
            defer a.free(s);
            try out.appendSlice(a, s);
        }
        if (spec.foreground) |c| {
            const s = try std.fmt.allocPrint(a, "<Setter Property='Foreground' Value='#{X:0>8}'/>", .{c});
            defer a.free(s);
            try out.appendSlice(a, s);
        }
        try out.appendSlice(a, "</Style>");
        return out.toOwnedSlice(a);
    }

    fn setPipsPagerPipStyle(self: *WinUiAdapter, obj: *anyopaque, prop_slot: usize, spec: ir.PipStyleWire) !void {
        const xaml = try self.pipStyleXaml(spec, "PipsPager");
        defer self.allocator.free(xaml);
        const style = self.cachedStyle(xaml) catch {
            self.warnStyleKey("pips-pager-pip-style", "XamlReader rejected pip Style; keeping previous");
            return;
        };
        switch (prop_slot) {
            7 => try putOn(obj, &gen.IID_IPipsPager, gen.IPipsPager_Vtbl, "put_NormalPipStyle", style),
            8 => try putOn(obj, &gen.IID_IPipsPager, gen.IPipsPager_Vtbl, "put_SelectedPipStyle", style),
            9 => try putOn(obj, &gen.IID_IPipsPager, gen.IPipsPager_Vtbl, "put_PreviousButtonStyle", style),
            10 => try putOn(obj, &gen.IID_IPipsPager, gen.IPipsPager_Vtbl, "put_NextButtonStyle", style),
            else => return error.InvalidPipsPagerStyleSlot,
        }
    }

    fn setStickyGroupHeaders(self: *WinUiAdapter, obj: *anyopaque, on: bool) !void {
        const spec = if (on) "items_stack:v|sticky" else "items_stack:v";
        return self.setItemsPanel(obj, spec);
    }

    fn setCollectionViewSourceItemsSource(
        self: *WinUiAdapter,
        obj: *anyopaque,
        groups: ir.GroupedItems,
        path: []const u8,
    ) !void {
        const source = try group_source.createGroupVector(self.allocator, groups);
        defer comRelease(source);
        const cvs = try activateInstance(self.allocator, gen.class_id_CollectionViewSource);
        defer comRelease(cvs);
        var cvs_if = try queryInterface(cvs, &gen.IID_ICollectionViewSource, gen.ICollectionViewSource_Vtbl);
        defer cvs_if.deinit();
        try abi.check(cvs_if.vtbl.put_Source(cvs_if.ptr, source));
        try abi.check(cvs_if.vtbl.put_IsSourceGrouped(cvs_if.ptr, true));
        _ = path;
        var view_obj: ?*anyopaque = null;
        std.debug.print("CVS: get_View\n", .{});
        try abi.check(cvs_if.vtbl.get_View(cvs_if.ptr, &view_obj));
        std.debug.print("CVS: get_View done\n", .{});
        if (view_obj) |v| {
            defer comRelease(v);
            try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemsSource", v);
        }
    }

    fn setListViewGroupSource(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, groups: ir.GroupedItems) !void {
        _ = id;
        return self.setCollectionViewSourceItemsSource(obj, groups, "Items");
    }

    fn installGroupHeaderTemplate(self: *WinUiAdapter, obj: *anyopaque) !void {
        const xaml = "<DataTemplate xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation'><TextBlock Text='{Binding}'/></DataTemplate>";
        const template = try self.loadStyleXaml(xaml);
        defer comRelease(template);

        const gs = try activateComposable(
            self.allocator,
            gen.class_id_GroupStyle,
            &gen.IID_IGroupStyleFactory,
            gen.IGroupStyleFactory_Vtbl,
        );
        defer comRelease(gs);
        var gstyle = try queryInterface(gs, &gen.IID_IGroupStyle, gen.IGroupStyle_Vtbl);
        defer gstyle.deinit();
        try abi.check(gstyle.vtbl.put_HeaderTemplate(gstyle.ptr, template));

        var ic = try queryInterface(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl);
        defer ic.deinit();
        var raw_styles: ?*anyopaque = null;
        try abi.check(ic.vtbl.get_GroupStyle(ic.ptr, &raw_styles));
        var styles = collections.IVector.init(raw_styles.?, abi.currentThreadId());
        defer styles.deinit();
        _ = styles.vtbl.Clear(styles.ptr);
        try abi.check(styles.vtbl.Append(styles.ptr, gs));
    }

    fn setListViewGroupHeaderBuilder(self: *WinUiAdapter, id: ObjectId, obj: *anyopaque, builder: ir.CellBuildRef) !void {
        self.recordCellBuilder(id, builder);
        const channel = try self.ensureGroupHeaderChannel(id);
        channel.setBuilder(builder);
        return channel.install(obj);
    }

    fn setGridViewItemsPanel(self: *WinUiAdapter, obj: *anyopaque, max_columns: i32) !void {
        const spec = try std.fmt.allocPrint(self.allocator, "items_wrap_grid:{d}", .{max_columns});
        defer self.allocator.free(spec);
        return self.setItemsPanel(obj, spec);
    }

    fn richEditDocument(self: *WinUiAdapter, obj: *anyopaque) !abi.ComPtr(gen.ITextDocument_Vtbl) {
        _ = self;
        var reb = try queryInterface(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl);
        defer reb.deinit();
        var raw: ?*anyopaque = null;
        try abi.check(reb.vtbl.get_Document(reb.ptr, &raw));
        return abi.ComPtr(gen.ITextDocument_Vtbl).init(raw orelse return error.RichEditDocumentMissing, abi.currentThreadId());
    }

    fn setRichEditDocumentText(self: *WinUiAdapter, obj: *anyopaque, text: []const u8) !void {
        var doc = try self.richEditDocument(obj);
        defer doc.deinit();
        var hs = try hstring.HString.initUtf8(self.allocator, text);
        defer hs.deinit();
        try abi.check(doc.vtbl.SetText(doc.ptr, gen.TextSetOptions.None, hs.handle));
    }

    fn richEditSelection(self: *WinUiAdapter, obj: *anyopaque) !struct {
        doc: abi.ComPtr(gen.ITextDocument_Vtbl),
        selection: abi.ComPtr(gen.ITextSelection_Vtbl),
    } {
        var doc = try self.richEditDocument(obj);
        errdefer doc.deinit();
        var raw_sel: ?*anyopaque = null;
        try abi.check(doc.vtbl.get_Selection(doc.ptr, &raw_sel));
        const selection = try queryInterface(raw_sel orelse return error.RichEditSelectionMissing, &gen.IID_ITextSelection, gen.ITextSelection_Vtbl);
        return .{ .doc = doc, .selection = selection };
    }

    fn setRichEditSelectionText(self: *WinUiAdapter, obj: *anyopaque, text: []const u8) !void {
        var s = try self.richEditSelection(obj);
        defer {
            s.selection.deinit();
            s.doc.deinit();
        }
        var hs = try hstring.HString.initUtf8(self.allocator, text);
        defer hs.deinit();
        try abi.check(s.selection.vtbl.base.SetText(s.selection.ptr, gen.TextSetOptions.None, hs.handle));
    }

    fn setRichEditSelectionColor(self: *WinUiAdapter, obj: *anyopaque, argb: u32) !void {
        var s = try self.richEditSelection(obj);
        defer {
            s.selection.deinit();
            s.doc.deinit();
        }
        var raw_fmt: ?*anyopaque = null;
        try abi.check(s.selection.vtbl.base.get_CharacterFormat(s.selection.ptr, &raw_fmt));
        var fmt = abi.ComPtr(gen.ITextCharacterFormat_Vtbl).init(raw_fmt orelse return error.RichEditFormatMissing, abi.currentThreadId());
        defer fmt.deinit();
        const c = gen.Color{
            .A = @truncate(argb >> 24),
            .R = @truncate(argb >> 16),
            .G = @truncate(argb >> 8),
            .B = @truncate(argb),
        };
        try abi.check(fmt.vtbl.put_ForegroundColor(fmt.ptr, c));
    }

    fn setRichEditListType(self: *WinUiAdapter, obj: *anyopaque, list_type: i32) !void {
        var s = try self.richEditSelection(obj);
        defer {
            s.selection.deinit();
            s.doc.deinit();
        }
        var raw_fmt: ?*anyopaque = null;
        try abi.check(s.selection.vtbl.base.get_ParagraphFormat(s.selection.ptr, &raw_fmt));
        var fmt = abi.ComPtr(gen.ITextParagraphFormat_Vtbl).init(raw_fmt orelse return error.RichEditFormatMissing, abi.currentThreadId());
        defer fmt.deinit();
        try abi.check(fmt.vtbl.put_ListType(fmt.ptr, list_type));
    }

    fn richEditDocument2(self: *WinUiAdapter, obj: *anyopaque) !abi.ComPtr(gen.ITextDocument2_Vtbl) {
        var doc = try self.richEditDocument(obj);
        errdefer doc.deinit();
        return try queryInterface(doc.ptr, &gen.IID_ITextDocument2, gen.ITextDocument2_Vtbl);
    }

    fn setRichEditMathMode(self: *WinUiAdapter, obj: *anyopaque, mode: i32) !void {
        var d2 = self.richEditDocument2(obj) catch {
            std.debug.print("adapter: ITextDocument2 unavailable — math_mode skipped\n", .{});
            return;
        };
        defer d2.deinit();
        abi.check(d2.vtbl.SetMathMode(d2.ptr, mode)) catch {
            std.debug.print("adapter: SetMathMode({d}) failed — math_mode skipped\n", .{mode});
        };
    }

    fn setRichEditMath(self: *WinUiAdapter, obj: *anyopaque, mathml: []const u8) !void {
        var d2 = self.richEditDocument2(obj) catch {
            std.debug.print("adapter: ITextDocument2 unavailable — math skipped\n", .{});
            return;
        };
        defer d2.deinit();
        var hs = try hstring.HString.initUtf8(self.allocator, mathml);
        defer hs.deinit();
        abi.check(d2.vtbl.SetMathML(d2.ptr, hs.handle)) catch {
            std.debug.print("adapter: SetMathML failed — math skipped\n", .{});
        };
    }

    fn setHyperlinkUri(self: *WinUiAdapter, obj: *anyopaque, uri: []const u8) !void {
        var uri_hs = try hstring.HString.initUtf8(self.allocator, uri);
        defer uri_hs.deinit();
        const uri_obj = try createUri(self.allocator, uri_hs.handle);
        defer comRelease(uri_obj);
        try putOn(obj, &gen.IID_IHyperlinkButton, gen.IHyperlinkButton_Vtbl, "put_NavigateUri", uri_obj);
    }

    fn setToggleIsChecked(self: *WinUiAdapter, obj: *anyopaque, tri: ?bool) !void {
        const boxed: ?*anyopaque = if (tri) |b| try self.boxBoolIref(b) else null;
        defer if (boxed) |p| comRelease(p);
        try putOn(obj, &gen.IID_IToggleButton, gen.IToggleButton_Vtbl, "put_IsChecked", boxed);
    }

    fn setColorPickerColor(obj: *anyopaque, text: []const u8) !void {
        const s = if (text.len > 0 and text[0] == '#') text[1..] else text;
        const argb = std.fmt.parseInt(u32, s, 16) catch {
            try skipUnsupported(.generated, "ColorPicker.Color needs #AARRGGBB");
            return;
        };
        const a: u8 = @truncate(argb >> 24);
        const r: u8 = @truncate(argb >> 16);
        const g: u8 = @truncate(argb >> 8);
        const b: u8 = @truncate(argb);
        const color = gen.Color{ .A = a, .R = r, .G = g, .B = b };
        try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_Color", color);
    }

    fn setAcrylicTintColor(obj: *anyopaque, text: []const u8) !void {
        const s = if (text.len > 0 and text[0] == '#') text[1..] else text;
        const argb = std.fmt.parseInt(u32, s, 16) catch {
            std.debug.print("adapter: AcrylicBrush.TintColor needs #AARRGGBB, got '{s}'\n", .{text});
            return;
        };
        const a: u8 = @truncate(argb >> 24);
        const r: u8 = @truncate(argb >> 16);
        const g: u8 = @truncate(argb >> 8);
        const b: u8 = @truncate(argb);
        const color = gen.Color{ .A = a, .R = r, .G = g, .B = b };
        try putOn(obj, &gen.IID_IAcrylicBrush, gen.IAcrylicBrush_Vtbl, "put_TintColor", color);
    }

    fn isBrushProp(prop: PropertyId) bool {
        return switch (prop) {
            .foreground, .background, .pane_background, .border_brush, .fill, .stroke, .selection_highlight_color, .focus_visual_primary_brush, .focus_visual_secondary_brush => true,
            else => false,
        };
    }

    fn isFourProp(prop: PropertyId) bool {
        return switch (prop) {
            .margin, .padding, .corner_radius, .border_thickness => true,
            else => false,
        };
    }

    fn fourSetterName(self: *WinUiAdapter, id: ObjectId, kind: ObjectKind, prop: PropertyId) ?[]const u8 {
        const sd = if (kind == .generated) self.genStyleDps(id) else null;
        return switch (prop) {
            .margin => switch (kind) {
                .row_definition, .column_definition => null,
                .generated => if (sd.?.margin) "Margin" else null,
                else => "Margin",
            },
            .padding => if (kind == .generated) (if (sd.?.padding) "Padding" else null) else if (kind == .image or kind == .items_repeater) null else "Padding",
            .corner_radius => if (kind == .generated) (if (sd.?.corner_radius) "CornerRadius" else null) else if (kind == .text_block or kind == .image or kind == .items_repeater) null else "CornerRadius",
            .border_thickness => if (kind == .generated) (if (sd.?.border_thickness) "BorderThickness" else null) else if (kind == .text_block or kind == .image or kind == .items_repeater) null else "BorderThickness",
            else => null,
        };
    }

    fn applyTransform(self: *WinUiAdapter, obj: *anyopaque, a: [9]f64) !void {
        const t = try activateInstance(self.allocator, gen.class_id_CompositeTransform);
        var ct = try queryInterface(t, &gen.IID_ICompositeTransform, gen.ICompositeTransform_Vtbl);
        defer ct.deinit();
        try abi.check(ct.vtbl.put_CenterX(ct.ptr, a[0]));
        try abi.check(ct.vtbl.put_CenterY(ct.ptr, a[1]));
        try abi.check(ct.vtbl.put_ScaleX(ct.ptr, a[2]));
        try abi.check(ct.vtbl.put_ScaleY(ct.ptr, a[3]));
        try abi.check(ct.vtbl.put_SkewX(ct.ptr, a[4]));
        try abi.check(ct.vtbl.put_SkewY(ct.ptr, a[5]));
        try abi.check(ct.vtbl.put_Rotation(ct.ptr, a[6]));
        try abi.check(ct.vtbl.put_TranslateX(ct.ptr, a[7]));
        try abi.check(ct.vtbl.put_TranslateY(ct.ptr, a[8]));
        try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_RenderTransform", t);
    }

    fn applyClip(self: *WinUiAdapter, obj: *anyopaque, a: [4]f64) !void {
        const g = try activateInstance(self.allocator, gen.class_id_RectangleGeometry);
        var rg = try queryInterface(g, &gen.IID_IRectangleGeometry, gen.IRectangleGeometry_Vtbl);
        defer rg.deinit();
        const rect = gen.Rect{
            .X = @floatCast(a[0]),
            .Y = @floatCast(a[1]),
            .Width = @floatCast(a[2]),
            .Height = @floatCast(a[3]),
        };
        try abi.check(rg.vtbl.put_Rect(rg.ptr, rect));
        try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_Clip", g);
    }

    fn makeRectangleGeometry(self: *WinUiAdapter, rect: [4]f64) !*anyopaque {
        const g = try activateInstance(self.allocator, gen.class_id_RectangleGeometry);
        errdefer comRelease(g);
        var rg = try queryInterface(g, &gen.IID_IRectangleGeometry, gen.IRectangleGeometry_Vtbl);
        defer rg.deinit();
        const r = gen.Rect{
            .X = @floatCast(rect[0]),
            .Y = @floatCast(rect[1]),
            .Width = @floatCast(rect[2]),
            .Height = @floatCast(rect[3]),
        };
        try abi.check(rg.vtbl.put_Rect(rg.ptr, r));
        return g;
    }

    fn makeLineGeometry(self: *WinUiAdapter, start: ir.GeometryPoint, end: ir.GeometryPoint) !*anyopaque {
        const g = try activateInstance(self.allocator, gen.class_id_LineGeometry);
        errdefer comRelease(g);
        var lg = try queryInterface(g, &gen.IID_ILineGeometry, gen.ILineGeometry_Vtbl);
        defer lg.deinit();
        const sp = gen.Point{ .X = @floatCast(start[0]), .Y = @floatCast(start[1]) };
        const ep = gen.Point{ .X = @floatCast(end[0]), .Y = @floatCast(end[1]) };
        try abi.check(lg.vtbl.put_StartPoint(lg.ptr, sp));
        try abi.check(lg.vtbl.put_EndPoint(lg.ptr, ep));
        return g;
    }

    fn makeEllipseGeometry(self: *WinUiAdapter, center: ir.GeometryPoint, radius_x: f64, radius_y: f64) !*anyopaque {
        const g = try activateInstance(self.allocator, gen.class_id_EllipseGeometry);
        errdefer comRelease(g);
        var eg = try queryInterface(g, &gen.IID_IEllipseGeometry, gen.IEllipseGeometry_Vtbl);
        defer eg.deinit();
        const c = gen.Point{ .X = @floatCast(center[0]), .Y = @floatCast(center[1]) };
        try abi.check(eg.vtbl.put_Center(eg.ptr, c));
        try abi.check(eg.vtbl.put_RadiusX(eg.ptr, radius_x));
        try abi.check(eg.vtbl.put_RadiusY(eg.ptr, radius_y));
        return g;
    }

    fn appendGeometryChildren(self: *WinUiAdapter, vec: *collections.IVector, children: []const ir.GeometryChild) !void {
        for (children) |child| {
            if (!ir.validGeometryChild(child)) {
                log.err("adapter: skipping invalid geometry child ({s})\n", .{@tagName(child)});
                continue;
            }
            const native = switch (child) {
                .rect => |r| try self.makeRectangleGeometry(r),
                .rectangle_geometry => |g| try self.makeRectangleGeometry(g.rect),
                .line_geometry => |l| try self.makeLineGeometry(l.start, l.end),
                .ellipse_geometry => |e| try self.makeEllipseGeometry(e.center, e.radius_x, e.radius_y),
            };
            errdefer comRelease(native);
            try abi.check(vec.vtbl.Append(vec.ptr, native));
            comRelease(native);
        }
    }

    fn setGeometryGroupChildren(self: *WinUiAdapter, obj: *anyopaque, children: []const ir.GeometryChild) !void {
        var gg = try queryInterface(obj, &gen.IID_IGeometryGroup, gen.IGeometryGroup_Vtbl);
        defer gg.deinit();
        var raw: ?*anyopaque = null;
        try abi.check(gg.vtbl.get_Children(gg.ptr, &raw));
        const raw_vec = raw orelse return error.GeometryChildrenUnavailable;
        var vec = collections.IVector.init(raw_vec, abi.currentThreadId());
        defer vec.deinit();
        _ = vec.vtbl.Clear(vec.ptr);
        try self.appendGeometryChildren(&vec, children);
    }

    fn setPathGeometryGroup(self: *WinUiAdapter, obj: *anyopaque, children: []const ir.GeometryChild) !void {
        const group = try activateInstance(self.allocator, gen.class_id_GeometryGroup);
        defer comRelease(group);
        var gg = try queryInterface(group, &gen.IID_IGeometryGroup, gen.IGeometryGroup_Vtbl);
        defer gg.deinit();
        var raw: ?*anyopaque = null;
        try abi.check(gg.vtbl.get_Children(gg.ptr, &raw));
        const raw_vec = raw orelse return error.GeometryChildrenUnavailable;
        var vec = collections.IVector.init(raw_vec, abi.currentThreadId());
        defer vec.deinit();
        _ = vec.vtbl.Clear(vec.ptr);
        try self.appendGeometryChildren(&vec, children);
        var path = try queryInterface(obj, &gen.IID_IPath, gen.IPath_Vtbl);
        defer path.deinit();
        try abi.check(path.vtbl.put_Data(path.ptr, group));
    }

    fn setRelation(self: *WinUiAdapter, id: ObjectId, rel: RelationId, child: ?ObjectId, gen_slot: ?usize) !void {
        const obj = try self.get(id);
        const child_ptr: ?*anyopaque = if (child) |c| try self.get(c) else null;
        switch (rel) {
            .content => {
                var cc = try queryInterface(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl);
                defer cc.deinit();
                try abi.check(cc.vtbl.put_Content(cc.ptr, child_ptr));
            },
            .child => {
                var cc = try queryInterface(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl);
                defer cc.deinit();
                try abi.check(cc.vtbl.put_Content(cc.ptr, child_ptr));
            },
            .header => {
                if (try tryPut(obj, &gen.IID_IComboBox, gen.IComboBox_Vtbl, "put_Header", child_ptr)) return;
                if (try tryPut(obj, &gen.IID_ISlider, gen.ISlider_Vtbl, "put_Header", child_ptr)) return;
                if (try tryPut(obj, &gen.IID_ITextBox, gen.ITextBox_Vtbl, "put_Header", child_ptr)) return;
                return error.HeaderSurfaceUnavailable;
            },
            .flyout => {
                if (tryPut(obj, &gen.IID_IButton, gen.IButton_Vtbl, "put_Flyout", child_ptr) catch false) return;
                if (tryPut(obj, &gen.IID_ISplitButton, gen.ISplitButton_Vtbl, "put_Flyout", child_ptr) catch false) return;
                return error.FlyoutSurfaceUnavailable;
            },
            .generated => {
                const desc_index = self.generated_desc.get(id) orelse return error.GeneratedDescriptorMissing;
                const slot = gen_slot orelse return error.GeneratedGenSlotMissing;
                const d = generated.descriptor(desc_index);
                if (std.mem.eql(u8, d.name, "SemanticZoom") and (slot == 0 or slot == 1)) return;
                try generated.setChild(obj, self.allocator, desc_index, slot, child_ptr);
            },
        }
    }

    fn canonicalUnknown(ptr: *anyopaque) !*anyopaque {
        const base = abi.ComPtr(abi.IInspectable_Vtbl).init(ptr, abi.currentThreadId());
        var out: *anyopaque = undefined;
        try abi.check(base.vtbl.base.QueryInterface(base.ptr, &IID_IUnknown, &out));
        return out;
    }

    fn childIndex(vec: collections.IVector, child: *anyopaque) !?u32 {
        const want = try canonicalUnknown(child);
        var want_ref = abi.ComPtr(abi.IInspectable_Vtbl).init(want, abi.currentThreadId());
        defer want_ref.deinit();

        var size: u32 = 0;
        try abi.check(vec.vtbl.get_Size(vec.ptr, &size));
        var i: u32 = 0;
        while (i < size) : (i += 1) {
            var elem: ?*anyopaque = null;
            try abi.check(vec.vtbl.GetAt(vec.ptr, i, &elem));
            if (elem) |e| {
                const got = canonicalUnknown(e) catch continue;
                var got_ref = abi.ComPtr(abi.IInspectable_Vtbl).init(got, abi.currentThreadId());
                defer got_ref.deinit();
                if (got == want) return i;
            }
        }
        return null;
    }

    fn isKeyboardAccelerator(self: *WinUiAdapter, id: ObjectId) bool {
        const di = self.generated_desc.get(id) orelse return false;
        return std.mem.eql(u8, generated.descriptor(di).name, "KeyboardAccelerator");
    }

    fn acceleratorVectorOf(obj: *anyopaque) !collections.IVector {
        var ui = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
        defer ui.deinit();
        var raw: ?*anyopaque = null;
        try abi.check(ui.vtbl.get_KeyboardAccelerators(ui.ptr, &raw));
        const coll = raw orelse return error.NoAcceleratorCollection;
        return collections.IVector.init(coll, abi.currentThreadId());
    }

    fn keyboardAcceleratorVector(self: *WinUiAdapter, parent: ObjectId) !collections.IVector {
        return acceleratorVectorOf(try self.get(parent));
    }

    fn attachItemAccelerators(self: *WinUiAdapter, item: *anyopaque, specs: []const ir.KeyboardAcceleratorData) !void {
        var vec = try acceleratorVectorOf(item);
        defer vec.deinit();
        for (specs) |spec| {
            const accel = try command_object.createAccelerator(self.allocator, spec);
            defer comRelease(accel);
            try abi.check(vec.vtbl.Append(vec.ptr, accel));
        }
    }

    fn insertChild(self: *WinUiAdapter, parent: ObjectId, index: usize, child: ObjectId) !void {
        if (self.isKeyboardAccelerator(child)) {
            const c = try self.get(child);
            var vec = try self.keyboardAcceleratorVector(parent);
            defer vec.deinit();
            try abi.check(vec.vtbl.Append(vec.ptr, c));
            try self.child_parent.put(child, parent);
            return;
        }
        const p = try self.get(parent);
        const c = try self.get(child);
        if (self.child_parent.fetchRemove(child)) |kv| {
            const old_parent = kv.value;
            if (old_parent != parent and self.objects.contains(old_parent)) {
                std.debug.print("adapter: reparent child {d} from {d} to {d}\n", .{ child, old_parent, parent });
                self.removeChild(old_parent, child) catch {};
            }
        }
        if (queryInterface(p, &gen.IID_IPanel, gen.IPanel_Vtbl)) |panel_c| {
            var panel = panel_c;
            defer panel.deinit();
            try self.insertIntoVector(try panelChildren(panel), c, index);
            try self.child_parent.put(child, parent);
            return;
        } else |_| {}
        var ic = try queryInterface(p, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl);
        defer ic.deinit();
        try self.insertIntoVector(try itemsControlItems(ic), c, index);
        try self.child_parent.put(child, parent);
    }

    fn panelChildren(panel: anytype) !collections.IVector {
        var raw: ?*anyopaque = null;
        try abi.check(panel.vtbl.get_Children(panel.ptr, &raw));
        return collections.IVector.init(raw.?, abi.currentThreadId());
    }

    fn itemsControlItems(ic: anytype) !collections.IVector {
        var raw: ?*anyopaque = null;
        try abi.check(ic.vtbl.get_Items(ic.ptr, &raw));
        defer comRelease(raw.?);
        return queryInterface(raw.?, &collections.IID_IVector_IInspectable, collections.IVector_Vtbl);
    }

    fn insertIntoVector(self: *WinUiAdapter, vec_in: collections.IVector, c: *anyopaque, index: usize) !void {
        _ = self;
        var vec = vec_in;
        defer vec.deinit();

        const target: u32 = @intCast(index);
        if (try childIndex(vec, c)) |current| {
            if (current == target) return;
            const hr_remove = vec.vtbl.RemoveAt(vec.ptr, current);
            if (abi.hrBits(hr_remove) != abi.S_OK) {
                std.debug.print("adapter: move RemoveAt({d}) hr=0x{X:0>8}\n", .{ current, abi.hrBits(hr_remove) });
                return abi.check(hr_remove);
            }
            var size: u32 = 0;
            try abi.check(vec.vtbl.get_Size(vec.ptr, &size));
            const adjusted: u32 = @min(target, size);
            const hr_insert = vec.vtbl.InsertAt(vec.ptr, adjusted, c);
            if (abi.hrBits(hr_insert) != abi.S_OK) {
                std.debug.print("adapter: move InsertAt({d}, size={d}) hr=0x{X:0>8}\n", .{ adjusted, size, abi.hrBits(hr_insert) });
                return abi.check(hr_insert);
            }
        } else {
            var size0: u32 = 0;
            try abi.check(vec.vtbl.get_Size(vec.ptr, &size0));
            const use_append = target >= size0;
            const hr = if (use_append)
                vec.vtbl.Append(vec.ptr, c)
            else
                vec.vtbl.InsertAt(vec.ptr, target, c);
            if (abi.hrBits(hr) != abi.S_OK) {
                std.debug.print("adapter: new InsertAt({d}) [op={s}] hr=0x{X:0>8}\n", .{
                    target,
                    if (use_append) "Append" else "InsertAt",
                    abi.hrBits(hr),
                });
                return abi.check(hr);
            }
        }
    }

    fn removeChild(self: *WinUiAdapter, parent: ObjectId, child: ObjectId) !void {
        if (self.isKeyboardAccelerator(child)) {
            const c = try self.get(child);
            var vec = try self.keyboardAcceleratorVector(parent);
            defer vec.deinit();
            if (try childIndex(vec, c)) |idx| {
                try abi.check(vec.vtbl.RemoveAt(vec.ptr, idx));
            }
            _ = self.child_parent.remove(child);
            return;
        }
        const p = try self.get(parent);
        const c = try self.get(child);
        var vec = blk: {
            if (queryInterface(p, &gen.IID_IPanel, gen.IPanel_Vtbl)) |panel_c| {
                var panel = panel_c;
                defer panel.deinit();
                break :blk try panelChildren(panel);
            } else |_| {}
            var ic = try queryInterface(p, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl);
            defer ic.deinit();
            break :blk try itemsControlItems(ic);
        };
        defer vec.deinit();
        if (try childIndex(vec, c)) |idx| {
            try abi.check(vec.vtbl.RemoveAt(vec.ptr, idx));
        }
        _ = self.child_parent.remove(child);
    }

    fn addEventListener(self: *WinUiAdapter, id: ObjectId, event: EventId, handler: HandlerRef) !void {
        const obj = try self.get(id);
        var token: gen.EventRegistrationToken = undefined;
        var handler_ptr: *anyopaque = undefined;
        var hr: abi.HRESULT = undefined;

        switch (event) {
            .click => {
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                if (tryQuery(obj, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl)) |got| {
                    var iface = got;
                    defer iface.deinit();
                    const h = try RoutedHandler.create(self.allocator, ctx);
                    handler_ptr = @ptrCast(h);
                    hr = iface.vtbl.add_Click(iface.ptr, handler_ptr, &token);
                } else {
                    var iface = try queryInterface(obj, &gen.IID_ISplitButton, gen.ISplitButton_Vtbl);
                    defer iface.deinit();
                    const h = try SplitClickHandler.create(self.allocator, ctx);
                    handler_ptr = @ptrCast(h);
                    hr = iface.vtbl.add_Click(iface.ptr, handler_ptr, &token);
                }
            },
            .checked => {
                var iface = try queryInterface(obj, &gen.IID_IToggleButton, gen.IToggleButton_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try RoutedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_Checked(iface.ptr, handler_ptr, &token);
            },
            .unchecked => {
                var iface = try queryInterface(obj, &gen.IID_IToggleButton, gen.IToggleButton_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try RoutedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_Unchecked(iface.ptr, handler_ptr, &token);
            },
            .indeterminate => {
                var iface = try queryInterface(obj, &gen.IID_IToggleButton, gen.IToggleButton_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try RoutedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_Indeterminate(iface.ptr, handler_ptr, &token);
            },
            .toggled => {
                var iface = try queryInterface(obj, &gen.IID_IToggleSwitch, gen.IToggleSwitch_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try RoutedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_Toggled(iface.ptr, handler_ptr, &token);
            },
            .text_changed => {
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const desc_index = self.generated_desc.get(id);
                if (desc_index != null and desc_index.? == generated.Desc.auto_suggest_box) {
                    var asb = try queryInterface(obj, &gen.IID_IAutoSuggestBox, gen.IAutoSuggestBox_Vtbl);
                    defer asb.deinit();
                    const h = try AutoSuggestBoxTextChangedHandler.create(self.allocator, ctx);
                    handler_ptr = @ptrCast(h);
                    hr = asb.vtbl.add_TextChanged(asb.ptr, handler_ptr, &token);
                } else {
                    var iface = try queryInterface(obj, &gen.IID_ITextBox, gen.ITextBox_Vtbl);
                    defer iface.deinit();
                    const h = try TextChangedHandler.create(self.allocator, ctx);
                    handler_ptr = @ptrCast(h);
                    hr = iface.vtbl.add_TextChanged(iface.ptr, handler_ptr, &token);
                }
            },
            .is_text_trimmed_changed => {
                var iface = try queryInterface(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try IsTextTrimmedChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_IsTextTrimmedChanged(iface.ptr, handler_ptr, &token);
            },
            .element_prepared, .element_clearing => {
                var iface = try queryInterface(obj, &gen.IID_IItemsRepeater, gen.IItemsRepeater_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                if (event == .element_prepared) {
                    const h = try ItemsRepeaterElementPreparedHandler.create(self.allocator, ctx);
                    handler_ptr = @ptrCast(h);
                    hr = iface.vtbl.add_ElementPrepared(iface.ptr, handler_ptr, &token);
                } else {
                    const h = try ItemsRepeaterElementClearingHandler.create(self.allocator, ctx);
                    handler_ptr = @ptrCast(h);
                    hr = iface.vtbl.add_ElementClearing(iface.ptr, handler_ptr, &token);
                }
            },
            .rich_edit_text_changed => {
                var iface = try queryInterface(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try TextChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_TextChanged(iface.ptr, handler_ptr, &token);
            },
            .number_box_value_changed => {
                var iface = try queryInterface(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try NumberBoxValueChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ValueChanged(iface.ptr, handler_ptr, &token);
            },
            .annotated_scroll_bar_detail_label_requested => {
                var iface = try queryInterface(obj, &gen.IID_IAnnotatedScrollBar, gen.IAnnotatedScrollBar_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try AnnotatedScrollBarDetailLabelRequestedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_DetailLabelRequested(iface.ptr, handler_ptr, &token);
            },
            .scroll_animation_starting => {
                var iface = try queryInterface(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try ScrollAnimationStartingHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ScrollAnimationStarting(iface.ptr, handler_ptr, &token);
            },
            .scroll_viewer_view_changed => {
                var iface = try queryInterface(obj, &gen.IID_IScrollViewer, gen.IScrollViewer_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try ScrollViewerViewChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ViewChanged(iface.ptr, handler_ptr, &token);
            },
            .scroll_viewer_view_changed_intermediate => {
                var iface = try queryInterface(obj, &gen.IID_IScrollViewer, gen.IScrollViewer_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try ScrollViewerViewChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ViewChanged(iface.ptr, handler_ptr, &token);
            },
            .manipulation_completed => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try ManipulationCompletedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ManipulationCompleted(iface.ptr, handler_ptr, &token);
            },
            .items_repeater_size_changed => {
                var iface = try queryInterface(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try SizeChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_SizeChanged(iface.ptr, handler_ptr, &token);
            },
            .pips_pager_selected_index_changed => {
                var iface = try queryInterface(obj, &gen.IID_IPipsPager, gen.IPipsPager_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try PipsPagerSelectedIndexChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_SelectedIndexChanged(iface.ptr, handler_ptr, &token);
            },
            .password_changed => {
                var iface = try queryInterface(obj, &gen.IID_IPasswordBox, gen.IPasswordBox_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try RoutedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_PasswordChanged(iface.ptr, handler_ptr, &token);
            },
            .asb_suggestion_chosen, .asb_query_submitted => {
                var iface = try queryInterface(obj, &gen.IID_IAutoSuggestBox, gen.IAutoSuggestBox_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                if (event == .asb_suggestion_chosen) {
                    const h = try AsbSuggestionChosenHandler.create(self.allocator, ctx);
                    handler_ptr = @ptrCast(h);
                    hr = iface.vtbl.add_SuggestionChosen(iface.ptr, handler_ptr, &token);
                } else {
                    const h = try AsbQuerySubmittedHandler.create(self.allocator, ctx);
                    handler_ptr = @ptrCast(h);
                    hr = iface.vtbl.add_QuerySubmitted(iface.ptr, handler_ptr, &token);
                }
            },
            .info_bar_closing => {
                var iface = try queryInterface(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try InfoBarClosingHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_Closing(iface.ptr, handler_ptr, &token);
            },
            .info_bar_closed => {
                var iface = try queryInterface(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try InfoBarClosedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_Closed(iface.ptr, handler_ptr, &token);
            },
            .teaching_tip_closed => {
                var iface = try queryInterface(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try TeachingTipClosedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_Closed(iface.ptr, handler_ptr, &token);
            },
            .popup_closed => {
                var iface = try queryInterface(obj, &gen.IID_IPopup, gen.IPopup_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try PopupClosedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_Closed(iface.ptr, handler_ptr, &token);
            },
            .value_changed => {
                var iface = try queryInterface(obj, &gen.IID_IRangeBase, gen.IRangeBase_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try ValueChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ValueChanged(iface.ptr, handler_ptr, &token);
            },
            .selection_changed => {
                var iface = try queryInterface(obj, &gen.IID_ISelector, gen.ISelector_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try SelectionChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_SelectionChanged(iface.ptr, handler_ptr, &token);
            },
            .grid_view_selection_changed => {
                var iface = try queryInterface(obj, &gen.IID_ISelector, gen.ISelector_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try SelectionChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_SelectionChanged(iface.ptr, handler_ptr, &token);
            },
            .text_submitted => {
                var iface = try queryInterface(obj, &gen.IID_IComboBox, gen.IComboBox_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try ComboBoxTextSubmittedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_TextSubmitted(iface.ptr, handler_ptr, &token);
            },
            .pivot_selection_changed => {
                var iface = try queryInterface(obj, &gen.IID_IPivot, gen.IPivot_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try PivotSelectionChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_SelectionChanged(iface.ptr, handler_ptr, &token);
            },
            .tab_view_selection_changed => {
                var iface = try queryInterface(obj, &gen.IID_ITabView, gen.ITabView_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try TabViewSelectionChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_SelectionChanged(iface.ptr, handler_ptr, &token);
            },
            .tab_view_tab_tear_out_requested => {
                var iface = try queryInterface(obj, &gen.IID_ITabView2, gen.ITabView2_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try TabViewTabTearOutRequestedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_TabTearOutRequested(iface.ptr, handler_ptr, &token);
            },
            .tab_view_tab_tear_out_window_requested => {
                var iface = try queryInterface(obj, &gen.IID_ITabView2, gen.ITabView2_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try TabViewTabTearOutWindowRequestedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_TabTearOutWindowRequested(iface.ptr, handler_ptr, &token);
            },
            .tab_view_external_torn_out_tabs_dropping => {
                var iface = try queryInterface(obj, &gen.IID_ITabView2, gen.ITabView2_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try TabViewExternalTornOutTabsDroppingHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ExternalTornOutTabsDropping(iface.ptr, handler_ptr, &token);
            },
            .tab_view_external_torn_out_tabs_dropped => {
                var iface = try queryInterface(obj, &gen.IID_ITabView2, gen.ITabView2_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try TabViewExternalTornOutTabsDroppedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ExternalTornOutTabsDropped(iface.ptr, handler_ptr, &token);
            },
            .tab_view_tab_dropped_outside => {
                var iface = try queryInterface(obj, &gen.IID_ITabView, gen.ITabView_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try TabViewTabDroppedOutsideHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_TabDroppedOutside(iface.ptr, handler_ptr, &token);
            },
            .rating_value_changed => {
                var iface = try queryInterface(obj, &gen.IID_IRatingControl, gen.IRatingControl_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try RatingValueChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ValueChanged(iface.ptr, handler_ptr, &token);
            },
            .color_picker_color_changed => {
                var iface = try queryInterface(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try ColorPickerColorChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ColorChanged(iface.ptr, handler_ptr, &token);
            },
            .date_changed => {
                var iface = try queryInterface(obj, &gen.IID_IDatePicker, gen.IDatePicker_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try DatePickerDateChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_DateChanged(iface.ptr, handler_ptr, &token);
            },
            .tsb_is_checked_changed => {
                var iface = try queryInterface(obj, &gen.IID_IToggleSplitButton, gen.IToggleSplitButton_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try TsbIsCheckedChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_IsCheckedChanged(iface.ptr, handler_ptr, &token);
            },
            .radio_buttons_selection_changed => {
                var iface = try queryInterface(obj, &gen.IID_IRadioButtons, gen.IRadioButtons_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler, .guard = &self.rb_items_updating };
                const h = try RadioButtonsSelectionChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_SelectionChanged(iface.ptr, handler_ptr, &token);
            },
            .item_invoked => {
                var iface = try queryInterface(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try ItemInvokedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ItemInvoked(iface.ptr, handler_ptr, &token);
            },
            .selector_bar_selection_changed => {
                var iface = try queryInterface(obj, &gen.IID_ISelectorBar, gen.ISelectorBar_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try SelectorBarSelectionChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_SelectionChanged(iface.ptr, handler_ptr, &token);
            },
            .items_view_selection_changed => {
                var iface = try queryInterface(obj, &gen.IID_IItemsView, gen.IItemsView_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try ItemsViewSelectionChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_SelectionChanged(iface.ptr, handler_ptr, &token);
            },
            .items_view_item_invoked => {
                var iface = try queryInterface(obj, &gen.IID_IItemsView, gen.IItemsView_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try ItemsViewItemInvokedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ItemInvoked(iface.ptr, handler_ptr, &token);
            },
            .tree_view_item_invoked => {
                var iface = try queryInterface(obj, &gen.IID_ITreeView, gen.ITreeView_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try TreeViewItemInvokedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ItemInvoked(iface.ptr, handler_ptr, &token);
            },
            .tree_view_expanding => {
                var iface = try queryInterface(obj, &gen.IID_ITreeView, gen.ITreeView_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try TreeViewExpandingHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_Expanding(iface.ptr, handler_ptr, &token);
            },
            .item_click => {
                var iface = try queryInterface(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try ItemClickHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ItemClick(iface.ptr, handler_ptr, &token);
            },
            .drag_items_starting => {
                var iface = try queryInterface(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try DragItemsStartingHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_DragItemsStarting(iface.ptr, handler_ptr, &token);
            },
            .drag_enter, .drag_over, .drop => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try DragHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = if (event == .drag_enter)
                    iface.vtbl.add_DragEnter(iface.ptr, handler_ptr, &token)
                else if (event == .drag_over)
                    iface.vtbl.add_DragOver(iface.ptr, handler_ptr, &token)
                else
                    iface.vtbl.add_Drop(iface.ptr, handler_ptr, &token);
            },
            .nav_back_requested => {
                var iface = try queryInterface(obj, &gen.IID_INavigationView2, gen.INavigationView2_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try NavBackRequestedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_BackRequested(iface.ptr, handler_ptr, &token);
            },
            .title_back_requested, .title_pane_toggle_requested => {
                var iface = try queryInterface(obj, &gen.IID_ITitleBar, gen.ITitleBar_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try TitleBackRequestedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = if (event == .title_back_requested)
                    iface.vtbl.add_BackRequested(iface.ptr, handler_ptr, &token)
                else
                    iface.vtbl.add_PaneToggleRequested(iface.ptr, handler_ptr, &token);
            },
            .got_focus, .lost_focus => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try RoutedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = if (event == .got_focus)
                    iface.vtbl.add_GotFocus(iface.ptr, handler_ptr, &token)
                else
                    iface.vtbl.add_LostFocus(iface.ptr, handler_ptr, &token);
            },
            .key_down, .key_up => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try KeyHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = if (event == .key_down)
                    iface.vtbl.add_KeyDown(iface.ptr, handler_ptr, &token)
                else
                    iface.vtbl.add_KeyUp(iface.ptr, handler_ptr, &token);
            },
            .pointer_entered, .pointer_exited => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try PointerHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = if (event == .pointer_entered)
                    iface.vtbl.add_PointerEntered(iface.ptr, handler_ptr, &token)
                else
                    iface.vtbl.add_PointerExited(iface.ptr, handler_ptr, &token);
            },
            .semantic_zoom_view_change_started, .semantic_zoom_view_change_completed => {
                var iface = try queryInterface(obj, &gen.IID_ISemanticZoom, gen.ISemanticZoom_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try SemanticZoomViewChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = if (event == .semantic_zoom_view_change_started)
                    iface.vtbl.add_ViewChangeStarted(iface.ptr, handler_ptr, &token)
                else
                    iface.vtbl.add_ViewChangeCompleted(iface.ptr, handler_ptr, &token);
            },
            .loaded => {
                var iface = try queryInterface(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try RoutedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_Loaded(iface.ptr, handler_ptr, &token);
            },
            .context_requested => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try ContextRequestedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ContextRequested(iface.ptr, handler_ptr, &token);
            },
            .breadcrumb_bar_item_clicked => {
                var iface = try queryInterface(obj, &gen.IID_IBreadcrumbBar, gen.IBreadcrumbBar_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try BreadcrumbBarItemClickedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ItemClicked(iface.ptr, handler_ptr, &token);
            },
            .flyout_opening => {
                var iface = try queryInterface(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try FlyoutOpeningHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_Opening(iface.ptr, handler_ptr, &token);
            },
            .tree_view_item_drag_starting => {
                var iface = try queryInterface(obj, &gen.IID_ITreeView2, gen.ITreeView2_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try TreeViewDragItemsStartingHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_DragItemsStarting(iface.ptr, handler_ptr, &token);
            },
            .tab_view_add_tab_button_click => {
                var iface = try queryInterface(obj, &gen.IID_ITabView, gen.ITabView_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try TabViewAddTabButtonClickHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_AddTabButtonClick(iface.ptr, handler_ptr, &token);
            },
            .tab_view_tab_close_requested => {
                var iface = try queryInterface(obj, &gen.IID_ITabView, gen.ITabView_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try TabViewTabCloseRequestedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_TabCloseRequested(iface.ptr, handler_ptr, &token);
            },
            .navigation_view_selection_changed => {
                var iface = try queryInterface(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try NavigationViewSelectionChangedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_SelectionChanged(iface.ptr, handler_ptr, &token);
            },
            .bring_into_view_requested => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try BringIntoViewRequestedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_BringIntoViewRequested(iface.ptr, handler_ptr, &token);
            },
            .keyboard_accelerator_invoked => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                var coll_raw: ?*anyopaque = null;
                abi.check(iface.vtbl.get_KeyboardAccelerators(iface.ptr, &coll_raw)) catch return error.NoKeyboardAccelerators;
                const coll_obj = coll_raw orelse return error.NoKeyboardAccelerators;
                var vec = abi.ComPtr(collections.IVector_Vtbl).init(coll_obj, abi.currentThreadId());
                defer vec.deinit();
                var size: u32 = 0;
                abi.check(vec.vtbl.get_Size(vec.ptr, &size)) catch return error.NoKeyboardAccelerators;
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try KeyboardAcceleratorInvokedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                var reg = AcceleratorReg{ .handler = handler_ptr };
                var i: u32 = 0;
                while (i < size and reg.count < reg.tokens.len) : (i += 1) {
                    var accel_raw: ?*anyopaque = null;
                    abi.check(vec.vtbl.GetAt(vec.ptr, i, &accel_raw)) catch continue;
                    const accel_obj = accel_raw orelse continue;
                    var accel_base = abi.ComPtr(abi.IInspectable_Vtbl).init(accel_obj, abi.currentThreadId());
                    defer accel_base.deinit();
                    var accel_iface_raw: *anyopaque = undefined;
                    abi.check(accel_base.vtbl.base.QueryInterface(accel_base.ptr, &IID_IKeyboardAccelerator, &accel_iface_raw)) catch continue;
                    var accel = abi.ComPtr(IKeyboardAccelerator_Vtbl).init(accel_iface_raw, abi.currentThreadId());
                    defer accel.deinit();
                    var accel_token: gen.EventRegistrationToken = undefined;
                    abi.check(accel.vtbl.add_Invoked(accel.ptr, handler_ptr, &accel_token)) catch continue;
                    reg.tokens[reg.count] = accel_token;
                    reg.count += 1;
                }
                if (reg.count == 0) {
                    comRelease(handler_ptr);
                    return error.NoKeyboardAccelerators;
                }
                try self.accel_events.put(.{ .id = id, .event = event }, reg);
                return;
            },
            .xaml_ui_command_execute => {
                var iface = try queryInterface(obj, &gen.IID_IXamlUICommand, gen.IXamlUICommand_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try XamlUiCommandExecuteHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ExecuteRequested(iface.ptr, handler_ptr, &token);
            },
            .container_content_changing => {
                var iface = try queryInterface(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try ContainerContentChangingHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_ContainerContentChanging(iface.ptr, handler_ptr, &token);
            },
            .access_key_invoked => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try AccessKeyInvokedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_AccessKeyInvoked(iface.ptr, handler_ptr, &token);
            },
            .access_key_display_requested => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                const ctx = try self.allocator.create(EventCtx);
                ctx.* = .{ .ref = handler };
                const h = try AccessKeyDisplayRequestedHandler.create(self.allocator, ctx);
                handler_ptr = @ptrCast(h);
                hr = iface.vtbl.add_AccessKeyDisplayRequested(iface.ptr, handler_ptr, &token);
            },
            .swipe_item_invoked => {
                return error.SwipeItemInvokedRequiresSpecBinding;
            },
        }

        if (abi.hrBits(hr) != abi.S_OK) {
            comRelease(handler_ptr);
            return abi.check(hr);
        }
        try self.events.put(.{ .id = id, .event = event }, .{ .token = token, .handler = handler_ptr });
    }

    fn removeEventListener(self: *WinUiAdapter, id: ObjectId, event: EventId) !void {
        const key = EventKey{ .id = id, .event = event };
        if (event == .keyboard_accelerator_invoked) {
            const areg = self.accel_events.get(key) orelse return error.NoSuchEvent;
            const accel_obj = try self.get(id);
            var ui = try queryInterface(accel_obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
            defer ui.deinit();
            var coll_raw: ?*anyopaque = null;
            if (abi.check(ui.vtbl.get_KeyboardAccelerators(ui.ptr, &coll_raw))) |_| {} else |_| {
                _ = self.accel_events.remove(key);
                return error.NoSuchEvent;
            }
            const coll_obj = coll_raw orelse {
                _ = self.accel_events.remove(key);
                return error.NoSuchEvent;
            };
            var vec = abi.ComPtr(collections.IVector_Vtbl).init(coll_obj, abi.currentThreadId());
            defer vec.deinit();
            var size: u32 = 0;
            abi.check(vec.vtbl.get_Size(vec.ptr, &size)) catch {
                _ = self.accel_events.remove(key);
                return error.NoSuchEvent;
            };
            var revoked: usize = 0;
            var i: u32 = 0;
            while (i < size and revoked < areg.count) : (i += 1) {
                var accel_raw: ?*anyopaque = null;
                abi.check(vec.vtbl.GetAt(vec.ptr, i, &accel_raw)) catch continue;
                const raw = accel_raw orelse continue;
                var accel_base = abi.ComPtr(abi.IInspectable_Vtbl).init(raw, abi.currentThreadId());
                defer accel_base.deinit();
                var accel_iface_raw: *anyopaque = undefined;
                abi.check(accel_base.vtbl.base.QueryInterface(accel_base.ptr, &IID_IKeyboardAccelerator, &accel_iface_raw)) catch continue;
                var accel = abi.ComPtr(IKeyboardAccelerator_Vtbl).init(accel_iface_raw, abi.currentThreadId());
                defer accel.deinit();
                abi.check(accel.vtbl.remove_Invoked(accel.ptr, areg.tokens[revoked])) catch continue;
                revoked += 1;
            }
            _ = self.accel_events.remove(key);
            return;
        }
        const reg = self.events.get(key) orelse return error.NoSuchEvent;
        const obj = try self.get(id);
        switch (event) {
            .click => {
                if (tryQuery(obj, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl)) |got| {
                    var iface = got;
                    defer iface.deinit();
                    try abi.check(iface.vtbl.remove_Click(iface.ptr, reg.token));
                } else {
                    var iface = try queryInterface(obj, &gen.IID_ISplitButton, gen.ISplitButton_Vtbl);
                    defer iface.deinit();
                    try abi.check(iface.vtbl.remove_Click(iface.ptr, reg.token));
                }
            },
            .checked => {
                var iface = try queryInterface(obj, &gen.IID_IToggleButton, gen.IToggleButton_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_Checked(iface.ptr, reg.token));
            },
            .unchecked => {
                var iface = try queryInterface(obj, &gen.IID_IToggleButton, gen.IToggleButton_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_Unchecked(iface.ptr, reg.token));
            },
            .indeterminate => {
                var iface = try queryInterface(obj, &gen.IID_IToggleButton, gen.IToggleButton_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_Indeterminate(iface.ptr, reg.token));
            },
            .toggled => {
                var iface = try queryInterface(obj, &gen.IID_IToggleSwitch, gen.IToggleSwitch_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_Toggled(iface.ptr, reg.token));
            },
            .text_changed => {
                const desc_index = self.generated_desc.get(id);
                if (desc_index != null and desc_index.? == generated.Desc.auto_suggest_box) {
                    var asb = try queryInterface(obj, &gen.IID_IAutoSuggestBox, gen.IAutoSuggestBox_Vtbl);
                    defer asb.deinit();
                    try abi.check(asb.vtbl.remove_TextChanged(asb.ptr, reg.token));
                } else {
                    var iface = try queryInterface(obj, &gen.IID_ITextBox, gen.ITextBox_Vtbl);
                    defer iface.deinit();
                    try abi.check(iface.vtbl.remove_TextChanged(iface.ptr, reg.token));
                }
            },
            .rich_edit_text_changed => {
                var iface = try queryInterface(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_TextChanged(iface.ptr, reg.token));
            },
            .is_text_trimmed_changed => {
                var iface = try queryInterface(obj, &gen.IID_ITextBlock, gen.ITextBlock_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_IsTextTrimmedChanged(iface.ptr, reg.token));
            },
            .element_prepared, .element_clearing => {
                var iface = try queryInterface(obj, &gen.IID_IItemsRepeater, gen.IItemsRepeater_Vtbl);
                defer iface.deinit();
                if (event == .element_prepared)
                    try abi.check(iface.vtbl.remove_ElementPrepared(iface.ptr, reg.token))
                else
                    try abi.check(iface.vtbl.remove_ElementClearing(iface.ptr, reg.token));
            },
            .number_box_value_changed => {
                var iface = try queryInterface(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_ValueChanged(iface.ptr, reg.token));
            },
            .password_changed => {
                var iface = try queryInterface(obj, &gen.IID_IPasswordBox, gen.IPasswordBox_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_PasswordChanged(iface.ptr, reg.token));
            },
            .annotated_scroll_bar_detail_label_requested => {
                if (tryQuery(obj, &gen.IID_IAnnotatedScrollBar, gen.IAnnotatedScrollBar_Vtbl)) |got| {
                    var iface = got;
                    defer iface.deinit();
                    try abi.check(iface.vtbl.remove_DetailLabelRequested(iface.ptr, reg.token));
                }
            },
            .pips_pager_selected_index_changed => {
                var iface = try queryInterface(obj, &gen.IID_IPipsPager, gen.IPipsPager_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_SelectedIndexChanged(iface.ptr, reg.token));
            },
            .scroll_animation_starting => {
                if (tryQuery(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl)) |got| {
                    var iface = got;
                    defer iface.deinit();
                    try abi.check(iface.vtbl.remove_ScrollAnimationStarting(iface.ptr, reg.token));
                }
            },
            .scroll_viewer_view_changed, .scroll_viewer_view_changed_intermediate => {
                if (tryQuery(obj, &gen.IID_IScrollViewer, gen.IScrollViewer_Vtbl)) |got| {
                    var iface = got;
                    defer iface.deinit();
                    try abi.check(iface.vtbl.remove_ViewChanged(iface.ptr, reg.token));
                }
            },
            .manipulation_completed => {
                if (tryQuery(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl)) |got| {
                    var iface = got;
                    defer iface.deinit();
                    try abi.check(iface.vtbl.remove_ManipulationCompleted(iface.ptr, reg.token));
                }
            },
            .items_repeater_size_changed => {
                if (tryQuery(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl)) |got| {
                    var iface = got;
                    defer iface.deinit();
                    try abi.check(iface.vtbl.remove_SizeChanged(iface.ptr, reg.token));
                }
            },
            .asb_suggestion_chosen, .asb_query_submitted => {
                var iface = try queryInterface(obj, &gen.IID_IAutoSuggestBox, gen.IAutoSuggestBox_Vtbl);
                defer iface.deinit();
                if (event == .asb_suggestion_chosen)
                    try abi.check(iface.vtbl.remove_SuggestionChosen(iface.ptr, reg.token))
                else
                    try abi.check(iface.vtbl.remove_QuerySubmitted(iface.ptr, reg.token));
            },
            .info_bar_closing => {
                var iface = try queryInterface(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_Closing(iface.ptr, reg.token));
            },
            .info_bar_closed => {
                var iface = try queryInterface(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_Closed(iface.ptr, reg.token));
            },
            .teaching_tip_closed => {
                if (tryQuery(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl)) |got| {
                    var iface = got;
                    defer iface.deinit();
                    try abi.check(iface.vtbl.remove_Closed(iface.ptr, reg.token));
                }
            },
            .popup_closed => {
                var iface = try queryInterface(obj, &gen.IID_IPopup, gen.IPopup_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_Closed(iface.ptr, reg.token));
            },
            .value_changed => {
                var iface = try queryInterface(obj, &gen.IID_IRangeBase, gen.IRangeBase_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_ValueChanged(iface.ptr, reg.token));
            },
            .selection_changed => {
                var iface = try queryInterface(obj, &gen.IID_ISelector, gen.ISelector_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_SelectionChanged(iface.ptr, reg.token));
            },
            .grid_view_selection_changed => {
                var iface = try queryInterface(obj, &gen.IID_ISelector, gen.ISelector_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_SelectionChanged(iface.ptr, reg.token));
            },
            .text_submitted => {
                var iface = try queryInterface(obj, &gen.IID_IComboBox, gen.IComboBox_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_TextSubmitted(iface.ptr, reg.token));
            },
            .pivot_selection_changed => {
                var iface = try queryInterface(obj, &gen.IID_IPivot, gen.IPivot_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_SelectionChanged(iface.ptr, reg.token));
            },
            .tab_view_selection_changed => {
                var iface = try queryInterface(obj, &gen.IID_ITabView, gen.ITabView_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_SelectionChanged(iface.ptr, reg.token));
            },
            .tab_view_tab_tear_out_requested,
            .tab_view_tab_tear_out_window_requested,
            .tab_view_external_torn_out_tabs_dropping,
            .tab_view_external_torn_out_tabs_dropped,
            => {
                var iface = try queryInterface(obj, &gen.IID_ITabView2, gen.ITabView2_Vtbl);
                defer iface.deinit();
                const remove = switch (event) {
                    .tab_view_tab_tear_out_requested => iface.vtbl.remove_TabTearOutRequested,
                    .tab_view_tab_tear_out_window_requested => iface.vtbl.remove_TabTearOutWindowRequested,
                    .tab_view_external_torn_out_tabs_dropping => iface.vtbl.remove_ExternalTornOutTabsDropping,
                    else => iface.vtbl.remove_ExternalTornOutTabsDropped,
                };
                try abi.check(remove(iface.ptr, reg.token));
            },
            .tab_view_tab_dropped_outside => {
                var iface = try queryInterface(obj, &gen.IID_ITabView, gen.ITabView_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_TabDroppedOutside(iface.ptr, reg.token));
            },
            .rating_value_changed => {
                var iface = try queryInterface(obj, &gen.IID_IRatingControl, gen.IRatingControl_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_ValueChanged(iface.ptr, reg.token));
            },
            .color_picker_color_changed => {
                var iface = try queryInterface(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_ColorChanged(iface.ptr, reg.token));
            },
            .date_changed => {
                var iface = try queryInterface(obj, &gen.IID_IDatePicker, gen.IDatePicker_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_DateChanged(iface.ptr, reg.token));
            },
            .tsb_is_checked_changed => {
                var iface = try queryInterface(obj, &gen.IID_IToggleSplitButton, gen.IToggleSplitButton_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_IsCheckedChanged(iface.ptr, reg.token));
            },
            .radio_buttons_selection_changed => {
                var iface = try queryInterface(obj, &gen.IID_IRadioButtons, gen.IRadioButtons_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_SelectionChanged(iface.ptr, reg.token));
            },
            .item_invoked => {
                var iface = try queryInterface(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_ItemInvoked(iface.ptr, reg.token));
            },
            .selector_bar_selection_changed => {
                var iface = try queryInterface(obj, &gen.IID_ISelectorBar, gen.ISelectorBar_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_SelectionChanged(iface.ptr, reg.token));
            },
            .items_view_selection_changed => {
                var iface = try queryInterface(obj, &gen.IID_IItemsView, gen.IItemsView_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_SelectionChanged(iface.ptr, reg.token));
            },
            .items_view_item_invoked => {
                var iface = try queryInterface(obj, &gen.IID_IItemsView, gen.IItemsView_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_ItemInvoked(iface.ptr, reg.token));
            },
            .tree_view_item_invoked => {
                var iface = try queryInterface(obj, &gen.IID_ITreeView, gen.ITreeView_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_ItemInvoked(iface.ptr, reg.token));
            },
            .tree_view_expanding => {
                var iface = try queryInterface(obj, &gen.IID_ITreeView, gen.ITreeView_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_Expanding(iface.ptr, reg.token));
            },
            .item_click => {
                var iface = try queryInterface(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_ItemClick(iface.ptr, reg.token));
            },
            .drag_items_starting => {
                var iface = try queryInterface(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_DragItemsStarting(iface.ptr, reg.token));
            },
            .drag_enter, .drag_over, .drop => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                if (event == .drag_enter)
                    try abi.check(iface.vtbl.remove_DragEnter(iface.ptr, reg.token))
                else if (event == .drag_over)
                    try abi.check(iface.vtbl.remove_DragOver(iface.ptr, reg.token))
                else
                    try abi.check(iface.vtbl.remove_Drop(iface.ptr, reg.token));
            },
            .nav_back_requested => {
                var iface = try queryInterface(obj, &gen.IID_INavigationView2, gen.INavigationView2_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_BackRequested(iface.ptr, reg.token));
            },
            .title_back_requested, .title_pane_toggle_requested => {
                var iface = try queryInterface(obj, &gen.IID_ITitleBar, gen.ITitleBar_Vtbl);
                defer iface.deinit();
                if (event == .title_back_requested)
                    try abi.check(iface.vtbl.remove_BackRequested(iface.ptr, reg.token))
                else
                    try abi.check(iface.vtbl.remove_PaneToggleRequested(iface.ptr, reg.token));
            },
            .got_focus, .lost_focus => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                if (event == .got_focus)
                    try abi.check(iface.vtbl.remove_GotFocus(iface.ptr, reg.token))
                else
                    try abi.check(iface.vtbl.remove_LostFocus(iface.ptr, reg.token));
            },
            .key_down, .key_up => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                if (event == .key_down)
                    try abi.check(iface.vtbl.remove_KeyDown(iface.ptr, reg.token))
                else
                    try abi.check(iface.vtbl.remove_KeyUp(iface.ptr, reg.token));
            },
            .pointer_entered, .pointer_exited => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                if (event == .pointer_entered)
                    try abi.check(iface.vtbl.remove_PointerEntered(iface.ptr, reg.token))
                else
                    try abi.check(iface.vtbl.remove_PointerExited(iface.ptr, reg.token));
            },
            .semantic_zoom_view_change_started, .semantic_zoom_view_change_completed => {
                var iface = try queryInterface(obj, &gen.IID_ISemanticZoom, gen.ISemanticZoom_Vtbl);
                defer iface.deinit();
                if (event == .semantic_zoom_view_change_started)
                    try abi.check(iface.vtbl.remove_ViewChangeStarted(iface.ptr, reg.token))
                else
                    try abi.check(iface.vtbl.remove_ViewChangeCompleted(iface.ptr, reg.token));
            },
            .loaded => {
                var iface = try queryInterface(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_Loaded(iface.ptr, reg.token));
            },
            .context_requested => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_ContextRequested(iface.ptr, reg.token));
            },
            .breadcrumb_bar_item_clicked => {
                var iface = try queryInterface(obj, &gen.IID_IBreadcrumbBar, gen.IBreadcrumbBar_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_ItemClicked(iface.ptr, reg.token));
            },
            .flyout_opening => {
                var iface = try queryInterface(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_Opening(iface.ptr, reg.token));
            },
            .tree_view_item_drag_starting => {
                var iface = try queryInterface(obj, &gen.IID_ITreeView2, gen.ITreeView2_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_DragItemsStarting(iface.ptr, reg.token));
            },
            .tab_view_add_tab_button_click => {
                var iface = try queryInterface(obj, &gen.IID_ITabView, gen.ITabView_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_AddTabButtonClick(iface.ptr, reg.token));
            },
            .tab_view_tab_close_requested => {
                var iface = try queryInterface(obj, &gen.IID_ITabView, gen.ITabView_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_TabCloseRequested(iface.ptr, reg.token));
            },
            .navigation_view_selection_changed => {
                var iface = try queryInterface(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_SelectionChanged(iface.ptr, reg.token));
            },
            .bring_into_view_requested => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_BringIntoViewRequested(iface.ptr, reg.token));
            },
            .container_content_changing => {
                var iface = try queryInterface(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_ContainerContentChanging(iface.ptr, reg.token));
            },
            .access_key_invoked => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_AccessKeyInvoked(iface.ptr, reg.token));
            },
            .access_key_display_requested => {
                var iface = try queryInterface(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl);
                defer iface.deinit();
                try abi.check(iface.vtbl.remove_AccessKeyDisplayRequested(iface.ptr, reg.token));
            },
            .swipe_item_invoked => unreachable,
            .keyboard_accelerator_invoked => unreachable,
            .xaml_ui_command_execute => {
                if (tryQuery(obj, &gen.IID_IXamlUICommand, gen.IXamlUICommand_Vtbl)) |got| {
                    var iface = got;
                    defer iface.deinit();
                    try abi.check(iface.vtbl.remove_ExecuteRequested(iface.ptr, reg.token));
                }
            },
        }
        _ = self.events.remove(key);
    }

    const all_events = [_]EventId{ .click, .checked, .unchecked, .toggled, .indeterminate, .text_changed, .rich_edit_text_changed, .number_box_value_changed, .value_changed, .selection_changed, .item_invoked, .selector_bar_selection_changed, .pivot_selection_changed, .tab_view_selection_changed, .rating_value_changed, .radio_buttons_selection_changed, .tsb_is_checked_changed, .color_picker_color_changed, .date_changed, .items_view_selection_changed, .items_view_item_invoked, .got_focus, .lost_focus, .key_down, .key_up, .nav_back_requested, .title_back_requested, .info_bar_closing, .info_bar_closed, .item_click, .loaded, .text_submitted, .is_text_trimmed_changed, .tree_view_item_invoked, .tree_view_expanding, .grid_view_selection_changed, .drag_items_starting, .drag_enter, .drag_over, .drop, .popup_closed, .element_prepared, .element_clearing, .password_changed, .asb_suggestion_chosen, .asb_query_submitted, .annotated_scroll_bar_detail_label_requested, .pips_pager_selected_index_changed, .scroll_animation_starting, .scroll_viewer_view_changed, .manipulation_completed, .pointer_entered, .pointer_exited, .semantic_zoom_view_change_started, .semantic_zoom_view_change_completed, .breadcrumb_bar_item_clicked, .tab_view_add_tab_button_click, .tab_view_tab_close_requested, .navigation_view_selection_changed, .bring_into_view_requested, .keyboard_accelerator_invoked, .xaml_ui_command_execute, .teaching_tip_closed, .tab_view_tab_tear_out_requested, .tab_view_tab_tear_out_window_requested, .tab_view_external_torn_out_tabs_dropping, .tab_view_external_torn_out_tabs_dropped, .tab_view_tab_dropped_outside, .context_requested, .swipe_item_invoked, .container_content_changing, .access_key_invoked, .access_key_display_requested, .title_pane_toggle_requested, .items_repeater_size_changed, .scroll_viewer_view_changed_intermediate, .flyout_opening, .tree_view_item_drag_starting };

    comptime {
        @setEvalBranchQuota(24000);
        const info = @typeInfo(EventId).@"enum";
        if (all_events.len != info.field_names.len)
            @compileError("all_events length != EventId count — update destroy()");
        for (info.field_values) |value| {
            var count: usize = 0;
            for (all_events) |ev| {
                if (@backingInt(ev) == value) count += 1;
            }
            if (count != 1) @compileError("all_events missing or duplicating an EventId");
        }
    }

    var open_on_loaded_ctx: u8 = 0;
    fn teachingTipOpenOnLoadedInvoke(_: *anyopaque, sender: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) u32 {
        const raw = sender orelse return abi.S_OK;
        var tip = queryInterface(raw, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl) catch return abi.S_OK;
        defer tip.deinit();
        if (abi.check(tip.vtbl.put_IsOpen(tip.ptr, true))) |_| {} else |_| {}
        return abi.S_OK;
    }

    pub fn teachingTipOpenOnLoadedRef() ir.HandlerRef {
        return .{ .ctx = @ptrCast(&open_on_loaded_ctx), .invoke = teachingTipOpenOnLoadedInvoke };
    }

    fn destroy(self: *WinUiAdapter, id: ObjectId, ref_slot: ?*ir.RefSlot) !void {
        if (ref_slot) |r| r.obj = null;
        self.cancelDeferredOpen(id);
        self.cancelWebView2Init(id);
        for (all_events) |ev| {
            if (self.events.contains(.{ .id = id, .event = ev }) or
                self.accel_events.contains(.{ .id = id, .event = ev }))
            {
                self.removeEventListener(id, ev) catch {};
            }
        }
        if (self.command_item_states.fetchRemove(id)) |entry| {
            const st = entry.value;
            st.alive = false;
            self.unregisterCommandReady(st);
            self.retired_command_states.append(self.allocator, st) catch {
                self.destroyCommandState(st);
            };
        }
        _ = self.declarative_commands.remove(id);
        _ = self.objects.remove(id);
        _ = self.child_parent.remove(id);
        _ = self.generated_desc.remove(id);
        if (self.item_sources.fetchRemove(id)) |kv| comRelease(kv.value.asIVector());
        if (self.itemsview_layouts.fetchRemove(id)) |kv| comRelease(kv.value.obj);
        if (self.observable_sources.fetchRemove(id)) |kv| comRelease(kv.value.asIObservableVector());
        if (self.virtual_sources.fetchRemove(id)) |kv| {
            self.retired_virtual_sources.append(self.allocator, kv.value) catch
                comRelease(kv.value.asIObservableVector());
        }
        if (self.repeater_factories.fetchRemove(id)) |kv| comRelease(kv.value.asIElementFactory());
        _ = self.cell_renderers.remove(id);
        _ = self.cell_builders.remove(id);
        if (self.list_view_channels.fetchRemove(id)) |kv| {
            var ch = kv.value;
            ch.deinit();
        }
        if (self.group_header_channels.fetchRemove(id)) |kv| {
            var ch = kv.value;
            ch.deinit();
        }
        if (self.tree_channels.fetchRemove(id)) |kv| {
            var ch = kv.value;
            ch.deinit();
        }
        if (self.items_host_channels.fetchRemove(id)) |kv| {
            var ch = kv.value;
            ch.deinit();
        }
        if (self.nav_tab_hosts.fetchRemove(id)) |kv| {
            var set = kv.value;
            set.deinit();
        }
        for ([_]usize{ 12, 14 }) |slot| {
            if (self.nav_content_hosts.fetchRemove(navAreaKey(id, slot))) |kv| {
                var set = kv.value;
                set.deinit();
            }
        }
        {
            var stale: std.ArrayListUnmanaged(u64) = .empty;
            defer stale.deinit(self.allocator);
            var it = self.nav_child_hosts.iterator();
            while (it.next()) |e| {
                if (@as(ObjectId, @truncate(e.key_ptr.* >> 32)) == id)
                    stale.append(self.allocator, e.key_ptr.*) catch {};
            }
            for (stale.items) |k| {
                if (self.nav_child_hosts.fetchRemove(k)) |kv| {
                    var set = kv.value;
                    set.deinit();
                }
            }
        }
        if (self.menu_item_states.fetchRemove(id)) |kv| {
            var state = kv.value;
            state.deinit();
        }
        if (self.tab_strip_hosts.fetchRemove(id)) |kv| {
            var set = kv.value;
            set.deinit();
        }
        if (self.brush_sites.fetchRemove(id)) |kv| {
            var site = kv.value;
            site.deinit(self.allocator);
        }
        self.relative_relations.removeElement(self.allocator, id);
        self.element_refs.removeElement(self.allocator, id);
        self.overflow_links.removeElement(self.allocator, id);
        self.semantic_zoom_links.removeElement(self.allocator, id);
        self.scroll_controller_links.removeElement(self.allocator, id);
        _ = self.kinds.remove(id);
    }

    fn activateInstance(allocator: std.mem.Allocator, class_id: []const u8) !*anyopaque {
        var hs = try hstring.HString.initUtf8(allocator, class_id);
        defer hs.deinit();
        var raw: *w.system.win_rt.IInspectable = undefined;
        try abi.checkWith(core.RoActivateInstance(hs.handle, &raw), class_id);
        return @ptrCast(raw);
    }

    fn activateComposable(
        allocator: std.mem.Allocator,
        class_id: []const u8,
        factory_iid: *const abi.Guid,
        comptime FactoryVtbl: type,
    ) !*anyopaque {
        var hs = try hstring.HString.initUtf8(allocator, class_id);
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

    fn queryInterface(
        obj: *anyopaque,
        iid: *const abi.Guid,
        comptime Vtbl: type,
    ) !abi.ComPtr(Vtbl) {
        const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
        var out: *anyopaque = undefined;
        try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
        return abi.ComPtr(Vtbl).init(out, abi.currentThreadId());
    }

    /// QI to a required interface identity. Unlike a bare `catch` at the call
    /// site, this makes it impossible to silently keep using the original
    /// pointer when the object does not implement the requested interface —
    /// the caller gets only the new pointer or an error that must propagate.
    /// Use for parameterized-collection properties whose raw pointer carries a
    /// derived interface identity (e.g. IObservableVector<T> -> IVector<T>).
    fn requireInterface(
        obj: *anyopaque,
        iid: *const abi.Guid,
        comptime Vtbl: type,
        what: []const u8,
    ) !abi.ComPtr(Vtbl) {
        return queryInterface(obj, iid, Vtbl) catch |e| {
            log.err("adapter: required QI {s} failed: {s}\n", .{ what, @errorName(e) });
            return e;
        };
    }
};

fn queryIconSymbolFromGlyph(glyph: []const u8) ?i32 {
    if (glyph.len == 0 or !std.unicode.utf8ValidateSlice(glyph)) return null;
    const seq_len = std.unicode.utf8ByteSequenceLength(glyph[0]) catch return null;
    if (seq_len != glyph.len) return null;
    const cp = std.unicode.utf8Decode(glyph) catch return null;
    return @intCast(cp);
}

fn activateSymbolIcon(allocator: std.mem.Allocator, symbol: i32) !*anyopaque {
    var cid = try hstring.HString.initUtf8(allocator, gen.class_id_SymbolIcon);
    defer cid.deinit();
    var factory_raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_ISymbolIconFactory, &factory_raw));
    var factory = abi.ComPtr(gen.ISymbolIconFactory_Vtbl).init(factory_raw, abi.currentThreadId());
    defer factory.deinit();
    var instance: ?*anyopaque = null;
    try abi.check(factory.vtbl.CreateInstanceWithSymbol(factory.ptr, symbol, &instance));
    return instance.?;
}

test "queryIconSymbolFromGlyph decodes the Segoe glyph and rejects multi-char specs" {
    try std.testing.expectEqual(@as(i32, 0xE721), queryIconSymbolFromGlyph("\u{E721}").?);
    try std.testing.expectEqual(@as(i32, 0xE11A), queryIconSymbolFromGlyph("\u{E11A}").?);
    try std.testing.expect(queryIconSymbolFromGlyph("") == null);
    try std.testing.expect(queryIconSymbolFromGlyph("ab") == null);
}

pub fn teachingTipOpenOnLoadedRef() ir.HandlerRef {
    return WinUiAdapter.teachingTipOpenOnLoadedRef();
}

fn elementSoundStatics(allocator: std.mem.Allocator) !abi.ComPtr(gen.IElementSoundPlayerStatics_Vtbl) {
    var cid = try hstring.HString.initUtf8(allocator, "Microsoft.UI.Xaml.ElementSoundPlayer");
    defer cid.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &gen.IID_IElementSoundPlayerStatics, &raw));
    return abi.ComPtr(gen.IElementSoundPlayerStatics_Vtbl).init(raw, abi.currentThreadId());
}

pub fn setElementSoundState(a: std.mem.Allocator, state: i32) !void {
    var s = try elementSoundStatics(a);
    defer s.deinit();
    try abi.check(s.vtbl.put_State(s.ptr, state));
}

pub fn elementSoundState(a: std.mem.Allocator) !i32 {
    var s = try elementSoundStatics(a);
    defer s.deinit();
    var value: i32 = 0;
    try abi.check(s.vtbl.get_State(s.ptr, &value));
    return value;
}

pub fn setElementSoundSpatialAudioMode(a: std.mem.Allocator, mode: i32) !void {
    var s = try elementSoundStatics(a);
    defer s.deinit();
    try abi.check(s.vtbl.put_SpatialAudioMode(s.ptr, mode));
}

pub fn elementSoundSpatialAudioMode(a: std.mem.Allocator) !i32 {
    var s = try elementSoundStatics(a);
    defer s.deinit();
    var value: i32 = 0;
    try abi.check(s.vtbl.get_SpatialAudioMode(s.ptr, &value));
    return value;
}

pub fn playElementSound(a: std.mem.Allocator, kind: i32) !void {
    var s = try elementSoundStatics(a);
    defer s.deinit();
    try abi.check(s.vtbl.Play(s.ptr, kind));
}

test "tolerant apply: a failed create never strands the stale subtree cleanup" {
    const gpa = std.testing.allocator;
    const Seen = struct {
        applied: std.ArrayListUnmanaged(std.meta.Tag(Mutation)) = .empty,
        fn one(ctx: *anyopaque, m: Mutation) anyerror!void {
            const self: *@This() = @ptrCast(@alignCast(ctx));
            self.applied.append(gpa, std.meta.activeTag(m)) catch {};
            if (m == .create) return error.WinRtFailed;
        }
    };
    var seen = Seen{};
    defer seen.applied.deinit(gpa);

    const create_m: Mutation = .{ .create = .{ .id = 1, .kind = .generated } };
    const remove_m: Mutation = .{ .remove_child = .{ .parent = 99, .child = 2 } };
    const destroy_m: Mutation = .{ .destroy = .{ .id = 2 } };
    const batch = [_]Mutation{ create_m, remove_m, destroy_m };

    try std.testing.expectError(error.WinRtFailed, WinUiAdapter.applyTolerant(gpa, &batch, @ptrCast(&seen), Seen.one));
    try std.testing.expectEqual(@as(usize, 3), seen.applied.items.len);
    try std.testing.expectEqual(std.meta.Tag(Mutation).create, seen.applied.items[0]);
    try std.testing.expectEqual(std.meta.Tag(Mutation).remove_child, seen.applied.items[1]);
    try std.testing.expectEqual(std.meta.Tag(Mutation).destroy, seen.applied.items[2]);
}

test "tolerant apply suppresses the MissingObject cascade after a failed create" {
    const gpa = std.testing.allocator;
    const Seen = struct {
        applied: std.ArrayListUnmanaged(std.meta.Tag(Mutation)) = .empty,
        fn one(ctx: *anyopaque, m: Mutation) anyerror!void {
            const self: *@This() = @ptrCast(@alignCast(ctx));
            self.applied.append(gpa, std.meta.activeTag(m)) catch {};
            if (m == .create and m.create.id == 7) return error.WinRtFailed;
        }
    };
    var seen = Seen{};
    defer seen.applied.deinit(gpa);

    const batch = [_]Mutation{
        .{ .create = .{ .id = 7, .kind = .text_block } },
        .{ .set_prop = .{ .id = 7, .prop = .text, .value = .{ .text = "x" } } },
        .{ .insert_child = .{ .parent = 3, .index = 0, .child = 7 } },
        .{ .remove_child = .{ .parent = 3, .child = 2 } },
        .{ .destroy = .{ .id = 7 } },
        .{ .destroy = .{ .id = 2 } },
    };
    try std.testing.expectError(error.WinRtFailed, WinUiAdapter.applyTolerant(gpa, &batch, @ptrCast(&seen), Seen.one));
    try std.testing.expectEqual(@as(usize, 3), seen.applied.items.len);
    try std.testing.expectEqual(std.meta.Tag(Mutation).create, seen.applied.items[0]);
    try std.testing.expectEqual(std.meta.Tag(Mutation).remove_child, seen.applied.items[1]);
    try std.testing.expectEqual(std.meta.Tag(Mutation).destroy, seen.applied.items[2]);
}

test "adapter builds and wires the MutationAdapter interface" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    _ = adapter.asAdapter();
    adapter.deinit();
}

test "KeyEventHandler negative: wrong delegate IID is rejected (E_NOINTERFACE, out=null)" {
    const expected = abi.Guid.initString("db68e7cc-9a2b-527d-9989-25284daccc03");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&IID_KeyEventHandler));

    const WrongHandler = EventHandler(EventCtx, IID_RoutedEventHandler, onInvoke);
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var dummy_ctx: u8 = 0;
    const dummy_invoke = struct {
        fn invoke(_: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) u32 {
            return 0;
        }
    }.invoke;
    const ctx = arena.allocator().create(EventCtx) catch unreachable;
    ctx.* = .{ .ref = .{ .ctx = &dummy_ctx, .invoke = dummy_invoke } };
    const h = WrongHandler.create(arena.allocator(), ctx) catch unreachable;
    var sentinel: u8 = 0;
    var out: ?*anyopaque = &sentinel;
    const hr = h.vtbl.base.QueryInterface(@ptrCast(h), &IID_KeyEventHandler, @ptrCast(&out));
    try std.testing.expect(abi.hrBits(hr) == abi.E_NOINTERFACE);
    try std.testing.expect(out == null);
}

test "ItemClickEventHandler: static IID answered, wrong delegate rejected (negative)" {
    const expected = abi.Guid.initString("a3903624-3393-566c-a6b9-a6b4b3e301c3");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&expected), std.mem.asBytes(&IID_ItemClickEventHandler));

    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var dummy_ctx: u8 = 0;
    const dummy_invoke = struct {
        fn invoke(_: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) u32 {
            return 0;
        }
    }.invoke;
    const ctx = arena.allocator().create(EventCtx) catch unreachable;
    ctx.* = .{ .ref = .{ .ctx = &dummy_ctx, .invoke = dummy_invoke } };

    const good = ItemClickHandler.create(arena.allocator(), ctx) catch unreachable;
    var good_out: ?*anyopaque = null;
    const good_hr = good.vtbl.base.QueryInterface(@ptrCast(good), &IID_ItemClickEventHandler, @ptrCast(&good_out));
    try std.testing.expect(abi.hrBits(good_hr) == abi.S_OK);
    try std.testing.expect(good_out != null);

    const WrongHandler = EventHandler(EventCtx, IID_RoutedEventHandler, onInvoke);
    const bad = WrongHandler.create(arena.allocator(), ctx) catch unreachable;
    var sentinel: u8 = 0;
    var bad_out: ?*anyopaque = &sentinel;
    const bad_hr = bad.vtbl.base.QueryInterface(@ptrCast(bad), &IID_ItemClickEventHandler, @ptrCast(&bad_out));
    try std.testing.expect(abi.hrBits(bad_hr) == abi.E_NOINTERFACE);
    try std.testing.expect(bad_out == null);
}

test "AnnotatedScrollBar.DetailLabelRequested delegate QI: correct IID answered, wrong rejected (negative)" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var calls: u32 = 0;
    const dummy_invoke = struct {
        fn invoke(ctx: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) u32 {
            const p: *u32 = @ptrCast(@alignCast(ctx));
            p.* += 1;
            return 0;
        }
    }.invoke;

    const ctx = arena.allocator().create(EventCtx) catch unreachable;
    ctx.* = .{ .ref = .{ .ctx = &calls, .invoke = dummy_invoke } };

    const good = AnnotatedScrollBarDetailLabelRequestedHandler.create(arena.allocator(), ctx) catch unreachable;
    var good_out: ?*anyopaque = null;
    const good_hr = good.vtbl.base.QueryInterface(@ptrCast(good), &IID_AnnotatedScrollBarDetailLabelRequestedEventHandler, @ptrCast(&good_out));
    try std.testing.expect(abi.hrBits(good_hr) == abi.S_OK);
    try std.testing.expect(good_out != null);

    _ = good.vtbl.Invoke(@ptrCast(good), null, null);
    try std.testing.expectEqual(@as(u32, 1), calls);

    const WrongHandler = EventHandler(EventCtx, IID_RoutedEventHandler, onInvoke);
    const bad = WrongHandler.create(arena.allocator(), ctx) catch unreachable;
    var sentinel: u8 = 0;
    var bad_out: ?*anyopaque = &sentinel;
    const bad_hr = bad.vtbl.base.QueryInterface(@ptrCast(bad), &IID_AnnotatedScrollBarDetailLabelRequestedEventHandler, @ptrCast(&bad_out));
    try std.testing.expect(abi.hrBits(bad_hr) == abi.E_NOINTERFACE);
    try std.testing.expect(bad_out == null);
}

test "#206 drag delegates: static IIDs answered, wrong delegate rejected (negative)" {
    const drag_starting = abi.Guid.initString("55532800-7617-5d67-80bf-b98c0a41b9d6");
    const drag = abi.Guid.initString("277afc83-cb67-56c8-b601-1b9c0f1c3d32");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&drag_starting), std.mem.asBytes(&IID_DragItemsStartingEventHandler));
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&drag), std.mem.asBytes(&IID_DragEventHandler));

    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var dummy_ctx: u8 = 0;
    const dummy_invoke = struct {
        fn invoke(_: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) u32 {
            return 0;
        }
    }.invoke;
    const ctx = arena.allocator().create(EventCtx) catch unreachable;
    ctx.* = .{ .ref = .{ .ctx = &dummy_ctx, .invoke = dummy_invoke } };

    const starting = DragItemsStartingHandler.create(arena.allocator(), ctx) catch unreachable;
    var starting_out: ?*anyopaque = null;
    const starting_hr = starting.vtbl.base.QueryInterface(@ptrCast(starting), &IID_DragItemsStartingEventHandler, @ptrCast(&starting_out));
    try std.testing.expect(abi.hrBits(starting_hr) == abi.S_OK);
    try std.testing.expect(starting_out != null);

    const routed = DragHandler.create(arena.allocator(), ctx) catch unreachable;
    var routed_out: ?*anyopaque = null;
    const routed_hr = routed.vtbl.base.QueryInterface(@ptrCast(routed), &IID_DragEventHandler, @ptrCast(&routed_out));
    try std.testing.expect(abi.hrBits(routed_hr) == abi.S_OK);
    try std.testing.expect(routed_out != null);

    const WrongHandler = EventHandler(EventCtx, IID_RoutedEventHandler, onInvoke);
    const bad = WrongHandler.create(arena.allocator(), ctx) catch unreachable;
    var sentinel: u8 = 0;
    var bad_starting: ?*anyopaque = &sentinel;
    const bad_starting_hr = bad.vtbl.base.QueryInterface(@ptrCast(bad), &IID_DragItemsStartingEventHandler, @ptrCast(&bad_starting));
    try std.testing.expect(abi.hrBits(bad_starting_hr) == abi.E_NOINTERFACE);
    try std.testing.expect(bad_starting == null);
    var bad_drag: ?*anyopaque = &sentinel;
    const bad_drag_hr = bad.vtbl.base.QueryInterface(@ptrCast(bad), &IID_DragEventHandler, @ptrCast(&bad_drag));
    try std.testing.expect(abi.hrBits(bad_drag_hr) == abi.E_NOINTERFACE);
    try std.testing.expect(bad_drag == null);
}

test "kanzo #252 ManipulationCompleted static-IID delegate: answered, wrong rejected (negative)" {
    const pinned = abi.Guid.initString("d51df8db-71cd-5bfd-8426-767218ee55ec");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&pinned), std.mem.asBytes(&IID_ManipulationCompletedEventHandler));

    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var calls: u32 = 0;
    const dummy_invoke = struct {
        fn invoke(ctx: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) u32 {
            const p: *u32 = @ptrCast(@alignCast(ctx));
            p.* += 1;
            return 0;
        }
    }.invoke;
    const ctx = arena.allocator().create(EventCtx) catch unreachable;
    ctx.* = .{ .ref = .{ .ctx = &calls, .invoke = dummy_invoke } };

    const good = ManipulationCompletedHandler.create(arena.allocator(), ctx) catch unreachable;
    var good_out: ?*anyopaque = null;
    const good_hr = good.vtbl.base.QueryInterface(@ptrCast(good), &IID_ManipulationCompletedEventHandler, @ptrCast(&good_out));
    try std.testing.expect(abi.hrBits(good_hr) == abi.S_OK);
    try std.testing.expect(good_out != null);
    _ = good.vtbl.Invoke(@ptrCast(good), null, null);
    try std.testing.expectEqual(@as(u32, 1), calls);

    const WrongHandler = EventHandler(EventCtx, IID_RoutedEventHandler, onInvoke);
    const bad = WrongHandler.create(arena.allocator(), ctx) catch unreachable;
    var sentinel: u8 = 0;
    var bad_out: ?*anyopaque = &sentinel;
    const bad_hr = bad.vtbl.base.QueryInterface(@ptrCast(bad), &IID_ManipulationCompletedEventHandler, @ptrCast(&bad_out));
    try std.testing.expect(abi.hrBits(bad_hr) == abi.E_NOINTERFACE);
    try std.testing.expect(bad_out == null);
}

test "SizeChangedEventHandler: static IID answered, wrong delegate rejected (negative)" {
    const pinned = abi.Guid.initString("8d7b1a58-14c6-51c9-892c-9fcce368e77d");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&pinned), std.mem.asBytes(&IID_SizeChangedEventHandler));

    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var dummy_ctx: u8 = 0;
    const dummy_invoke = struct {
        fn invoke(_: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) u32 {
            return 0;
        }
    }.invoke;
    const ctx = arena.allocator().create(EventCtx) catch unreachable;
    ctx.* = .{ .ref = .{ .ctx = &dummy_ctx, .invoke = dummy_invoke } };

    const good = SizeChangedHandler.create(arena.allocator(), ctx) catch unreachable;
    var good_out: ?*anyopaque = null;
    const good_hr = good.vtbl.base.QueryInterface(@ptrCast(good), &IID_SizeChangedEventHandler, @ptrCast(&good_out));
    try std.testing.expect(abi.hrBits(good_hr) == abi.S_OK);
    try std.testing.expect(good_out != null);

    const WrongHandler = EventHandler(EventCtx, IID_RoutedEventHandler, onInvoke);
    const bad = WrongHandler.create(arena.allocator(), ctx) catch unreachable;
    var sentinel: u8 = 0;
    var bad_out: ?*anyopaque = &sentinel;
    const bad_hr = bad.vtbl.base.QueryInterface(@ptrCast(bad), &IID_SizeChangedEventHandler, @ptrCast(&bad_out));
    try std.testing.expect(abi.hrBits(bad_hr) == abi.E_NOINTERFACE);
    try std.testing.expect(bad_out == null);
}

test "kanzo #252 non-UIElement target soft-skips ManipulationCompleted QI (negative)" {
    const Fake = struct {
        vtbl: *const abi.IUnknown_Vtbl,
        fn qi(_: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
        fn addRef(_: *anyopaque) callconv(.winapi) u32 {
            return 2;
        }
        fn release(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
        const value = abi.IUnknown_Vtbl{ .QueryInterface = qi, .AddRef = addRef, .Release = release };
    };
    var fake = Fake{ .vtbl = &Fake.value };
    const got = WinUiAdapter.tryQuery(@ptrCast(&fake), &gen.IID_IUIElement, gen.IUIElement_Vtbl);
    try std.testing.expect(got == null);
}

test "#206 CanDragItems/CanReorderItems DP slots soft-fail on the host" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var dummy: u8 = 0;
    const obj: *anyopaque = &dummy;
    try adapter.setListViewBaseBoolDp(obj, 4, true);
    try adapter.setListViewBaseBoolDp(obj, 5, true);
    try adapter.setListViewBaseBoolDp(obj, 3, true);
    try adapter.setListViewBaseBoolDp(obj, 99, true);
}

test "adapter resolves default and app-supplied cell builders" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    const default_build = adapter.resolveCellBuilder(1);
    try std.testing.expectEqual(@intFromPtr(&factories.textCell), @intFromPtr(default_build));

    var app_ctx: u8 = 7;
    const cb = view.CellBuilder{ .ctx = &app_ctx, .build = factories.fontIconCell };
    const ref = cb.erase();
    try adapter.cell_builders.put(2, ref);
    const custom = adapter.resolveCellBuilder(2);
    try std.testing.expectEqual(@intFromPtr(&factories.fontIconCell), @intFromPtr(custom));
    try std.testing.expectEqual(@as(*anyopaque, &app_ctx), adapter.cellBuilderCtx(2));
}

test "recordCellBuilder stores the item_template ref round-trip" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var app_ctx: u32 = 42;
    const cb = view.CellBuilder{ .ctx = &app_ctx, .build = factories.fontIconCell };
    adapter.recordCellBuilder(9, cb.erase());
    try std.testing.expectEqual(@intFromPtr(&factories.fontIconCell), @intFromPtr(adapter.resolveCellBuilder(9)));
    try std.testing.expectEqual(@as(*anyopaque, &app_ctx), adapter.cellBuilderCtx(9));
}

test "recordCellBuilder round-trip with two ctx values" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var ctx_a: u32 = 1;
    var ctx_b: u32 = 2;
    const cb_a = view.CellBuilder{ .ctx = &ctx_a, .build = factories.fontIconCell };
    const cb_b = view.CellBuilder{ .ctx = &ctx_b, .build = factories.fontIconCell };
    const ref_a = cb_a.erase();
    const ref_b = cb_b.erase();

    adapter.recordCellBuilder(23, ref_a);
    try std.testing.expectEqual(@as(*anyopaque, &ctx_a), adapter.cellBuilderCtx(23));

    adapter.recordCellBuilder(23, ref_b);
    try std.testing.expectEqual(@intFromPtr(&factories.fontIconCell), @intFromPtr(adapter.resolveCellBuilder(23)));
    try std.testing.expectEqual(@as(*anyopaque, &ctx_b), adapter.cellBuilderCtx(23));

    adapter.recordCellBuilder(23, ref_a);
    try std.testing.expectEqual(@as(*anyopaque, &ctx_a), adapter.cellBuilderCtx(23));
}

test "scroll/zoom mode props soft-fail on a non-ScrollViewer target (negative)" {
    const Fake = struct {
        vtbl: *const abi.IUnknown_Vtbl,
        fn qi(_: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
        fn addRef(_: *anyopaque) callconv(.winapi) u32 {
            return 2;
        }
        fn release(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
        const value = abi.IUnknown_Vtbl{ .QueryInterface = qi, .AddRef = addRef, .Release = release };
    };
    var fake = Fake{ .vtbl = &Fake.value };
    const obj: *anyopaque = @ptrCast(&fake);

    try std.testing.expect(!(try WinUiAdapter.tryPut(obj, &gen.IID_IScrollViewer, gen.IScrollViewer_Vtbl, "put_HorizontalScrollMode", @as(i32, 1))));
    try std.testing.expect(!(try WinUiAdapter.tryPut(obj, &gen.IID_IScrollViewer, gen.IScrollViewer_Vtbl, "put_VerticalScrollMode", @as(i32, 2))));
    try std.testing.expect(!(try WinUiAdapter.tryPut(obj, &gen.IID_IScrollViewer, gen.IScrollViewer_Vtbl, "put_ZoomMode", @as(i32, 1))));

    try WinUiAdapter.skipUnsupported(.scroll_horizontal_mode, "negative test");
    try WinUiAdapter.skipUnsupported(.scroll_vertical_mode, "negative test");
    try WinUiAdapter.skipUnsupported(.zoom_mode, "negative test");
}

test "automation_control_type soft-fails on a non-UIElement target (negative)" {
    const Fake = struct {
        vtbl: *const abi.IUnknown_Vtbl,
        fn qi(_: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
        fn addRef(_: *anyopaque) callconv(.winapi) u32 {
            return 2;
        }
        fn release(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
        const value = abi.IUnknown_Vtbl{ .QueryInterface = qi, .AddRef = addRef, .Release = release };
    };
    var fake = Fake{ .vtbl = &Fake.value };
    const obj: *anyopaque = @ptrCast(&fake);
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    try adapter.setAutomationControlType(obj, @backingInt(view.AutomationControlType.button));
    try adapter.adoptRootObject(7, .text_block, obj, null);
    try adapter.apply(&.{.{ .set_prop = .{
        .id = 7,
        .prop = .automation_control_type,
        .value = .{ .flag = @backingInt(view.AutomationControlType.button) },
    } }});
}

test "drag_region soft-fails on a non-DependencyObject target (negative)" {
    const Fake = struct {
        vtbl: *const abi.IUnknown_Vtbl,
        fn qi(_: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
        fn addRef(_: *anyopaque) callconv(.winapi) u32 {
            return 2;
        }
        fn release(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
        const value = abi.IUnknown_Vtbl{ .QueryInterface = qi, .AddRef = addRef, .Release = release };
    };
    var fake = Fake{ .vtbl = &Fake.value };
    const obj: *anyopaque = @ptrCast(&fake);
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    try adapter.adoptRootObject(7, .text_block, obj, null);
    try adapter.apply(&.{.{ .set_prop = .{
        .id = 7,
        .prop = .drag_region,
        .value = .{ .flag = 1 },
    } }});
}

test "item_template wrong shape soft-fails without aborting" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    try WinUiAdapter.skipUnsupported(.list_view_builder, "negative test: wrong shape");
    try WinUiAdapter.skipUnsupported(.generated, "negative test: wrong shape");
    try std.testing.expect(!adapter.cell_builders.contains(7));
}

test "#221 stack layout spec parses orientation + spacing with soft defaults" {
    const bare = WinUiAdapter.parseStackLayoutSpec("stack");
    try std.testing.expectEqual(@as(i32, 0), bare.orientation);
    try std.testing.expectEqual(@as(f64, 8), bare.spacing);

    const v5 = WinUiAdapter.parseStackLayoutSpec("stack:v:5");
    try std.testing.expectEqual(@as(i32, 0), v5.orientation);
    try std.testing.expectEqual(@as(f64, 5), v5.spacing);

    const h = WinUiAdapter.parseStackLayoutSpec("stack:h:0");
    try std.testing.expectEqual(@as(i32, 1), h.orientation);
    try std.testing.expectEqual(@as(f64, 0), h.spacing);

    const one = WinUiAdapter.parseStackLayoutSpec("stack:1:12.5");
    try std.testing.expectEqual(@as(i32, 1), one.orientation);
    try std.testing.expectEqual(@as(f64, 12.5), one.spacing);

    const bad = WinUiAdapter.parseStackLayoutSpec("stack:v:bogus");
    try std.testing.expectEqual(@as(i32, 0), bad.orientation);
    try std.testing.expectEqual(@as(f64, 8), bad.spacing);
}

test "itemsPanelXaml accepts closed specs and rejects unknown/injected specs" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    const wrap = try adapter.itemsPanelXaml("items_wrap_grid:7");
    defer gpa.free(wrap);
    try std.testing.expect(std.mem.indexOf(u8, wrap, "<ItemsWrapGrid") != null);
    try std.testing.expect(std.mem.indexOf(u8, wrap, "MaximumRowsOrColumns='7'") != null);

    const virt_v = try adapter.itemsPanelXaml("virtualizing_stack:v");
    defer gpa.free(virt_v);
    try std.testing.expect(std.mem.indexOf(u8, virt_v, "<VirtualizingStackPanel Orientation='Vertical'") != null);

    const virt_h = try adapter.itemsPanelXaml("virtualizing_stack:h");
    defer gpa.free(virt_h);
    try std.testing.expect(std.mem.indexOf(u8, virt_h, "<VirtualizingStackPanel Orientation='Horizontal'") != null);

    const stack_v = try adapter.itemsPanelXaml("items_stack:v");
    defer gpa.free(stack_v);
    try std.testing.expect(std.mem.indexOf(u8, stack_v, "<ItemsStackPanel Orientation='Vertical'") != null);

    const keep_last = try adapter.itemsPanelXaml("items_stack:v|keep_last_item_in_view|sticky");
    defer gpa.free(keep_last);
    try std.testing.expect(std.mem.indexOf(u8, keep_last, "ItemsUpdatingScrollMode='KeepLastItemInView'") != null);
    try std.testing.expect(std.mem.indexOf(u8, keep_last, "AreStickyGroupHeadersEnabled='True'") != null);
    const sticky_only = try adapter.itemsPanelXaml("items_stack:h|sticky");
    defer gpa.free(sticky_only);
    try std.testing.expect(std.mem.indexOf(u8, sticky_only, "Orientation='Horizontal'") != null);
    try std.testing.expect(std.mem.indexOf(u8, sticky_only, "AreStickyGroupHeadersEnabled='True'") != null);

    const bottom = try adapter.itemsPanelXaml("items_stack:v|bottom|keep_last_item_in_view");
    defer gpa.free(bottom);
    try std.testing.expect(std.mem.indexOf(u8, bottom, "VerticalAlignment='Bottom'") != null);
    try std.testing.expect(std.mem.indexOf(u8, bottom, "ItemsUpdatingScrollMode='KeepLastItemInView'") != null);

    const bad = [_][]const u8{
        "bogus_panel",
        "items_wrap_grid:abc",
        "virtualizing_stack:diagonal",
        "items_stack:h'><TextBlock Text='injected'/>",
        "items_stack:v|bogus_mode",
        "virtualizing_stack:v|keep_last_item_in_view",
    };
    for (bad) |spec| {
        try std.testing.expectError(error.UnknownItemsPanelSpec, adapter.itemsPanelXaml(spec));
    }
}

test "ItemContainerStyle spec parser rejects malformed tokens before COM" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    const fake: *anyopaque = @ptrFromInt(0x1000);
    const bad = [_][]const u8{ "bogus", "margin:1,2,3", "margin:1,2,3,4,5", "margin:a,b,c,d" };
    for (bad) |spec| {
        try std.testing.expectError(error.UnknownItemContainerStyleSpec, adapter.setListViewItemContainerStyle(fake, spec));
    }
}

test "#219 ItemContainerStyle margin token parses into container_margin Four" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    try std.testing.expectEqual([4]f32{ 5, 1, 5, 1 }, try adapter.parseItemContainerMargin("margin:5,1,5,1"));
    try std.testing.expectEqual([4]f32{ 0, 0, 0, 0 }, try adapter.parseItemContainerMargin("margin:0,0,0,0"));
}

test "PipsPager pip-style XAML builds minimal setters, rejects invalid specs before COM" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    const xaml = try adapter.pipStyleXaml(.{
        .width = 10,
        .height = 8,
        .margin = .{ 2, 2, 2, 2 },
        .foreground = 0xFFFF0000,
    }, "PipsPager");
    defer adapter.allocator.free(xaml);
    try std.testing.expect(std.mem.indexOf(u8, xaml, "TargetType='PipsPager'") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml, "<Setter Property='Width' Value='10'/>") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml, "<Setter Property='Height' Value='8'/>") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml, "<Setter Property='Margin' Value='2,2,2,2'/>") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml, "<Setter Property='Foreground' Value='#FFFF0000'/>") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml, "ControlTemplate") == null);
    const bad = [_]ir.PipStyleWire{
        .{},
        .{ .width = -1 },
        .{ .height = 0 },
        .{ .width = std.math.inf(f64) },
        .{ .margin = .{ std.math.nan(f64), 0, 0, 0 } },
    };
    for (bad) |spec| {
        try std.testing.expectError(error.InvalidPipStyleSpec, adapter.pipStyleXaml(spec, "PipsPager"));
    }
}

test "ItemsPanel unknown spec soft-skips without aborting the batch" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    try WinUiAdapter.skipUnsupported(.list_view_items_panel, "negative test: bogus_panel soft-skipped");
    try WinUiAdapter.skipUnsupported(.generated, "negative test: bogus_panel soft-skipped");
    try std.testing.expect(!adapter.cell_builders.contains(7));
}

const FakeFontProbe = struct {
    offer_font_icon: bool = true,
    font_size_calls: usize = 0,
    last_font_size: f64 = 0,

    fn addRef(_: *anyopaque) callconv(.winapi) u32 {
        return 1;
    }
    fn release(_: *anyopaque) callconv(.winapi) u32 {
        return 1;
    }
    fn noInterface(self: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        out.* = self;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn iidEql(a: *const abi.Guid, b: *const abi.Guid) bool {
        return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
    }
    fn rootQuery(p: *anyopaque, iid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const root: *FakeRoot = @ptrCast(@alignCast(p));
        if (root.probe.offer_font_icon and iidEql(iid, &gen.IID_IFontIcon)) {
            out.* = @ptrCast(&root.fi);
            return abi.hrFromBits(abi.S_OK);
        }
        out.* = p;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn onPutFontSize(p: *anyopaque, n: f64) callconv(.winapi) abi.HRESULT {
        const iface: *FakeFontIface = @ptrCast(@alignCast(p));
        iface.probe.font_size_calls += 1;
        iface.probe.last_font_size = n;
        return abi.hrFromBits(abi.S_OK);
    }
};

const FakeFontIface = extern struct {
    vtbl: *const gen.IFontIcon_Vtbl,
    probe: *FakeFontProbe,
};

const FakeRoot = extern struct {
    vtbl: *const abi.IInspectable_Vtbl,
    probe: *FakeFontProbe,
    fi: FakeFontIface,
};

const FakeFontCtx = struct {
    root: FakeRoot,
    root_vtbl: abi.IInspectable_Vtbl,
    fi_vtbl: gen.IFontIcon_Vtbl,
};

fn initFakeFontRoot(result: *FakeFontCtx, probe: *FakeFontProbe) void {
    result.root_vtbl.base.QueryInterface = FakeFontProbe.rootQuery;
    result.root_vtbl.base.AddRef = FakeFontProbe.addRef;
    result.root_vtbl.base.Release = FakeFontProbe.release;
    result.fi_vtbl.base.base.QueryInterface = FakeFontProbe.noInterface;
    result.fi_vtbl.base.base.AddRef = FakeFontProbe.addRef;
    result.fi_vtbl.base.base.Release = FakeFontProbe.release;
    result.fi_vtbl.put_FontSize = FakeFontProbe.onPutFontSize;
    result.root = .{
        .vtbl = &result.root_vtbl,
        .probe = probe,
        .fi = .{ .vtbl = &result.fi_vtbl, .probe = probe },
    };
}

test "issue #7: font_size on a FontIcon reaches IFontIcon.put_FontSize" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var probe = FakeFontProbe{};
    var fake: FakeFontCtx = undefined;
    initFakeFontRoot(&fake, &probe);
    try adapter.adoptRootObject(1, .generated, @ptrCast(&fake.root), @import("generated_controls.zig").Desc.font_icon);
    try adapter.setProp(1, .font_size, .{ .number = 21.5 }, null);

    try std.testing.expectEqual(@as(usize, 1), probe.font_size_calls);
    try std.testing.expectEqual(@as(f64, 21.5), probe.last_font_size);
}

test "issue #7: font_size soft-fails when the object has no font surface" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var probe = FakeFontProbe{ .offer_font_icon = false };
    var fake: FakeFontCtx = undefined;
    initFakeFontRoot(&fake, &probe);
    try adapter.adoptRootObject(2, .text_block, @ptrCast(&fake.root), null);

    try adapter.setProp(2, .font_size, .{ .number = 12.0 }, null);
    try std.testing.expectEqual(@as(usize, 0), probe.font_size_calls);
}

test "issue #7: skip diagnostic resolves the concrete class name" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var unused: u8 = 0;
    try adapter.adoptRootObject(1, .generated, &unused, @import("generated_controls.zig").Desc.font_icon);
    try std.testing.expectEqualStrings("FontIcon", adapter.objectLabel(1));
    try adapter.adoptRootObject(2, .text_block, &unused, null);
    try std.testing.expectEqualStrings("text_block", adapter.objectLabel(2));
    try std.testing.expectEqualStrings("unknown", adapter.objectLabel(3));
}

const FakeHeaderProbe = struct {
    offer_combo: bool = true,
    offer_slider: bool = false,
    offer_text_box: bool = false,
    combo_calls: usize = 0,
    slider_calls: usize = 0,
    text_box_calls: usize = 0,
    last_header: ?*anyopaque = null,

    fn addRef(_: *anyopaque) callconv(.winapi) u32 {
        return 1;
    }
    fn release(_: *anyopaque) callconv(.winapi) u32 {
        return 1;
    }
    fn noInterface(self: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        out.* = self;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn iidEql(a: *const abi.Guid, b: *const abi.Guid) bool {
        return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
    }
    fn rootQuery(p: *anyopaque, iid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const root: *FakeHeaderRoot = @ptrCast(@alignCast(p));
        if (root.probe.offer_combo and iidEql(iid, &gen.IID_IComboBox)) {
            out.* = @ptrCast(&root.combo);
            return abi.hrFromBits(abi.S_OK);
        }
        if (root.probe.offer_slider and iidEql(iid, &gen.IID_ISlider)) {
            out.* = @ptrCast(&root.slider);
            return abi.hrFromBits(abi.S_OK);
        }
        if (root.probe.offer_text_box and iidEql(iid, &gen.IID_ITextBox)) {
            out.* = @ptrCast(&root.text_box);
            return abi.hrFromBits(abi.S_OK);
        }
        out.* = p;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn onPutComboHeader(p: *anyopaque, header: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        const iface: *FakeHeaderComboIface = @ptrCast(@alignCast(p));
        iface.probe.combo_calls += 1;
        iface.probe.last_header = header;
        return abi.hrFromBits(abi.S_OK);
    }
    fn onPutSliderHeader(p: *anyopaque, header: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        const iface: *FakeHeaderSliderIface = @ptrCast(@alignCast(p));
        iface.probe.slider_calls += 1;
        iface.probe.last_header = header;
        return abi.hrFromBits(abi.S_OK);
    }
    fn onPutTextBoxHeader(p: *anyopaque, header: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        const iface: *FakeHeaderTextBoxIface = @ptrCast(@alignCast(p));
        iface.probe.text_box_calls += 1;
        iface.probe.last_header = header;
        return abi.hrFromBits(abi.S_OK);
    }
};

const FakeHeaderComboIface = extern struct {
    vtbl: *const gen.IComboBox_Vtbl,
    probe: *FakeHeaderProbe,
};
const FakeHeaderSliderIface = extern struct {
    vtbl: *const gen.ISlider_Vtbl,
    probe: *FakeHeaderProbe,
};
const FakeHeaderTextBoxIface = extern struct {
    vtbl: *const gen.ITextBox_Vtbl,
    probe: *FakeHeaderProbe,
};
const FakeHeaderRoot = extern struct {
    vtbl: *const abi.IInspectable_Vtbl,
    probe: *FakeHeaderProbe,
    combo: FakeHeaderComboIface,
    slider: FakeHeaderSliderIface,
    text_box: FakeHeaderTextBoxIface,
};
const FakeHeaderCtx = struct {
    root: FakeHeaderRoot,
    root_vtbl: abi.IInspectable_Vtbl,
    combo_vtbl: gen.IComboBox_Vtbl,
    slider_vtbl: gen.ISlider_Vtbl,
    text_box_vtbl: gen.ITextBox_Vtbl,
};

fn initFakeHeaderRoot(result: *FakeHeaderCtx, probe: *FakeHeaderProbe) void {
    result.root_vtbl.base.QueryInterface = FakeHeaderProbe.rootQuery;
    result.root_vtbl.base.AddRef = FakeHeaderProbe.addRef;
    result.root_vtbl.base.Release = FakeHeaderProbe.release;
    result.combo_vtbl.base.base.QueryInterface = FakeHeaderProbe.noInterface;
    result.combo_vtbl.base.base.AddRef = FakeHeaderProbe.addRef;
    result.combo_vtbl.base.base.Release = FakeHeaderProbe.release;
    result.combo_vtbl.put_Header = FakeHeaderProbe.onPutComboHeader;
    result.slider_vtbl.base.base.QueryInterface = FakeHeaderProbe.noInterface;
    result.slider_vtbl.base.base.AddRef = FakeHeaderProbe.addRef;
    result.slider_vtbl.base.base.Release = FakeHeaderProbe.release;
    result.slider_vtbl.put_Header = FakeHeaderProbe.onPutSliderHeader;
    result.text_box_vtbl.base.base.QueryInterface = FakeHeaderProbe.noInterface;
    result.text_box_vtbl.base.base.AddRef = FakeHeaderProbe.addRef;
    result.text_box_vtbl.base.base.Release = FakeHeaderProbe.release;
    result.text_box_vtbl.put_Header = FakeHeaderProbe.onPutTextBoxHeader;
    result.root = .{
        .vtbl = &result.root_vtbl,
        .probe = probe,
        .combo = .{ .vtbl = &result.combo_vtbl, .probe = probe },
        .slider = .{ .vtbl = &result.slider_vtbl, .probe = probe },
        .text_box = .{ .vtbl = &result.text_box_vtbl, .probe = probe },
    };
}

test "header relation dispatches to IComboBox.put_Header (rich Header)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var probe = FakeHeaderProbe{ .offer_combo = true, .offer_slider = false };
    var fake: FakeHeaderCtx = undefined;
    initFakeHeaderRoot(&fake, &probe);
    try adapter.adoptRootObject(1, .combo_box, @ptrCast(&fake.root), null);

    var child: u8 = 0;
    try adapter.adoptRootObject(2, .text_block, &child, null);
    try adapter.setRelation(1, .header, 2, null);

    try std.testing.expectEqual(@as(usize, 1), probe.combo_calls);
    try std.testing.expectEqual(@as(usize, 0), probe.slider_calls);
    try std.testing.expectEqual(@as(*anyopaque, @ptrCast(&child)), probe.last_header.?);
}

test "header relation still dispatches to ISlider.put_Header (#185 unchanged)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var probe = FakeHeaderProbe{ .offer_combo = false, .offer_slider = true };
    var fake: FakeHeaderCtx = undefined;
    initFakeHeaderRoot(&fake, &probe);
    try adapter.adoptRootObject(1, .slider, @ptrCast(&fake.root), null);

    var child: u8 = 0;
    try adapter.adoptRootObject(2, .text_block, &child, null);
    try adapter.setRelation(1, .header, 2, null);

    try std.testing.expectEqual(@as(usize, 0), probe.combo_calls);
    try std.testing.expectEqual(@as(usize, 1), probe.slider_calls);
    try std.testing.expectEqual(@as(*anyopaque, @ptrCast(&child)), probe.last_header.?);
}

test "header relation without a header surface fails loudly (negative)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var probe = FakeHeaderProbe{ .offer_combo = false, .offer_slider = false };
    var fake: FakeHeaderCtx = undefined;
    initFakeHeaderRoot(&fake, &probe);
    try adapter.adoptRootObject(1, .text_block, @ptrCast(&fake.root), null);

    try std.testing.expectError(error.HeaderSurfaceUnavailable, adapter.setRelation(1, .header, null, null));
    try std.testing.expectEqual(@as(usize, 0), probe.combo_calls);
    try std.testing.expectEqual(@as(usize, 0), probe.slider_calls);
    try std.testing.expectEqual(@as(usize, 0), probe.text_box_calls);
}

test "header relation dispatches to ITextBox.put_Header (rich Header #192)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var probe = FakeHeaderProbe{ .offer_combo = false, .offer_slider = false, .offer_text_box = true };
    var fake: FakeHeaderCtx = undefined;
    initFakeHeaderRoot(&fake, &probe);
    try adapter.adoptRootObject(1, .text_box, @ptrCast(&fake.root), null);

    var child: u8 = 0;
    try adapter.adoptRootObject(2, .text_block, &child, null);
    try adapter.setRelation(1, .header, 2, null);

    try std.testing.expectEqual(@as(usize, 0), probe.combo_calls);
    try std.testing.expectEqual(@as(usize, 0), probe.slider_calls);
    try std.testing.expectEqual(@as(usize, 1), probe.text_box_calls);
    try std.testing.expectEqual(@as(*anyopaque, @ptrCast(&child)), probe.last_header.?);
}

const FakeFlyoutProbe = struct {
    offer_button: bool = true,
    reject_child: bool = false,
    put_calls: usize = 0,
    last_flyout: ?*anyopaque = null,

    fn addRef(_: *anyopaque) callconv(.winapi) u32 {
        return 1;
    }
    fn release(_: *anyopaque) callconv(.winapi) u32 {
        return 1;
    }
    fn noInterface(self: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        out.* = self;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn iidEql(a: *const abi.Guid, b: *const abi.Guid) bool {
        return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
    }
    fn rootQuery(p: *anyopaque, iid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const root: *FakeFlyoutRoot = @ptrCast(@alignCast(p));
        if (root.probe.offer_button and iidEql(iid, &gen.IID_IButton)) {
            out.* = @ptrCast(&root.button);
            return abi.hrFromBits(abi.S_OK);
        }
        out.* = p;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn noGetFlyout(_: *anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        out.* = null;
        return abi.hrFromBits(abi.S_OK);
    }
    fn onPutFlyout(p: *anyopaque, flyout: ?*anyopaque) callconv(.winapi) abi.HRESULT {
        const iface: *FakeFlyoutButtonIface = @ptrCast(@alignCast(p));
        iface.probe.put_calls += 1;
        iface.probe.last_flyout = flyout;
        if (iface.probe.reject_child) return abi.hrFromBits(abi.E_INVALIDARG);
        return abi.hrFromBits(abi.S_OK);
    }
};
const FakeFlyoutButtonIface = extern struct {
    vtbl: *const gen.IButton_Vtbl,
    probe: *FakeFlyoutProbe,
};
const FakeFlyoutRoot = extern struct {
    vtbl: *const abi.IInspectable_Vtbl,
    probe: *FakeFlyoutProbe,
    button: FakeFlyoutButtonIface,
};
const FakeFlyoutCtx = struct {
    root: FakeFlyoutRoot,
    root_vtbl: abi.IInspectable_Vtbl,
    button_vtbl: gen.IButton_Vtbl,
};

fn initFakeFlyoutRoot(result: *FakeFlyoutCtx, probe: *FakeFlyoutProbe) void {
    result.root_vtbl.base.QueryInterface = FakeFlyoutProbe.rootQuery;
    result.root_vtbl.base.AddRef = FakeFlyoutProbe.addRef;
    result.root_vtbl.base.Release = FakeFlyoutProbe.release;
    result.button_vtbl.base.base.QueryInterface = FakeFlyoutProbe.noInterface;
    result.button_vtbl.base.base.AddRef = FakeFlyoutProbe.addRef;
    result.button_vtbl.base.base.Release = FakeFlyoutProbe.release;
    result.button_vtbl.get_Flyout = FakeFlyoutProbe.noGetFlyout;
    result.button_vtbl.put_Flyout = FakeFlyoutProbe.onPutFlyout;
    result.root = .{
        .vtbl = &result.root_vtbl,
        .probe = probe,
        .button = .{ .vtbl = &result.button_vtbl, .probe = probe },
    };
}

test "flyout relation dispatches to IButton.put_Flyout (#193)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var probe = FakeFlyoutProbe{};
    var fake: FakeFlyoutCtx = undefined;
    initFakeFlyoutRoot(&fake, &probe);
    try adapter.adoptRootObject(1, .button, @ptrCast(&fake.root), null);

    var child: u8 = 0;
    try adapter.adoptRootObject(2, .text_block, &child, null);
    try adapter.setRelation(1, .flyout, 2, null);

    try std.testing.expectEqual(@as(usize, 1), probe.put_calls);
    try std.testing.expectEqual(@as(*anyopaque, @ptrCast(&child)), probe.last_flyout.?);
}

test "flyout relation clears the slot with a null child (#193)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var probe = FakeFlyoutProbe{};
    var fake: FakeFlyoutCtx = undefined;
    initFakeFlyoutRoot(&fake, &probe);
    try adapter.adoptRootObject(1, .button, @ptrCast(&fake.root), null);

    try adapter.setRelation(1, .flyout, null, null);

    try std.testing.expectEqual(@as(usize, 1), probe.put_calls);
    try std.testing.expectEqual(@as(?*anyopaque, null), probe.last_flyout);
}

test "flyout relation without an IButton surface fails softly, no panic (negative #193)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var probe = FakeFlyoutProbe{ .offer_button = false };
    var fake: FakeFlyoutCtx = undefined;
    initFakeFlyoutRoot(&fake, &probe);
    try adapter.adoptRootObject(1, .text_block, @ptrCast(&fake.root), null);

    var saw_error = false;
    adapter.setRelation(1, .flyout, null, null) catch {
        saw_error = true;
    };
    try std.testing.expect(saw_error);
    try std.testing.expectEqual(@as(usize, 0), probe.put_calls);
}

test "flyout relation with a rejected value returns an error, no panic (negative #193)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var probe = FakeFlyoutProbe{ .reject_child = true };
    var fake: FakeFlyoutCtx = undefined;
    initFakeFlyoutRoot(&fake, &probe);
    try adapter.adoptRootObject(1, .button, @ptrCast(&fake.root), null);

    var child: u8 = 0;
    try adapter.adoptRootObject(2, .text_block, &child, null);

    var saw_error = false;
    adapter.setRelation(1, .flyout, 2, null) catch {
        saw_error = true;
    };
    try std.testing.expect(saw_error);
    try std.testing.expectEqual(@as(usize, 1), probe.put_calls);
}

test "W7: AppBarButton flyout slot rejects an invalid flyout value (negative case)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var probe = FakeFlyoutProbe{ .reject_child = true };
    var fake: FakeFlyoutCtx = undefined;
    initFakeFlyoutRoot(&fake, &probe);
    try adapter.adoptRootObject(1, .generated, @ptrCast(&fake.root), generated.Desc.app_bar_button);

    var child: u8 = 0;
    try adapter.adoptRootObject(2, .text_block, &child, null);

    var saw_error = false;
    adapter.setRelation(1, .generated, 2, 1) catch {
        saw_error = true;
    };
    try std.testing.expect(saw_error);
    try std.testing.expectEqual(@as(usize, 1), probe.put_calls);
}

test "#279: Frame descriptor 96 exposes its single_content child slot" {
    const d = generated.descriptor(generated.Desc.frame);
    try std.testing.expectEqualStrings("Frame", d.name);
    try std.testing.expect(d.children == .single_content);
    try std.testing.expectEqual(@as(usize, 1), d.child_slots.len);
    try std.testing.expectEqualStrings("content", d.child_slots[0]);
}

test "#282: command state pointer survives map growth and late invoke is a no-op" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var dummy: u8 = 0;
    const first = try gpa.create(CommandItemState);
    first.* = .{ .allocator = gpa, .id = 1, .obj = &dummy, .is_flyout = false, .specs = &.{} };
    try adapter.command_item_states.put(1, first);

    for (2..80) |i| {
        const st = try gpa.create(CommandItemState);
        st.* = .{ .allocator = gpa, .id = @intCast(i), .obj = &dummy, .is_flyout = false, .specs = &.{} };
        try adapter.command_item_states.put(@intCast(i), st);
    }
    try std.testing.expectEqual(first, adapter.command_item_states.get(1).?);

    first.alive = false;
    var ctx = CommandReadyCtx{ .adapter = &adapter, .id = 1, .state = first };
    onCommandReady(&ctx, null, null);
    try std.testing.expect(!first.ready);
}

const FakeWrapProbe = struct {
    offer_text_block: bool = false,
    offer_text_box: bool = false,
    block_calls: usize = 0,
    box_calls: usize = 0,
    last_value: i32 = 0,

    fn addRef(_: *anyopaque) callconv(.winapi) u32 {
        return 1;
    }
    fn release(_: *anyopaque) callconv(.winapi) u32 {
        return 1;
    }
    fn noInterface(self: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        out.* = self;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn iidEql(a: *const abi.Guid, b: *const abi.Guid) bool {
        return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
    }
    fn rootQuery(p: *anyopaque, iid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const root: *FakeWrapRoot = @ptrCast(@alignCast(p));
        if (root.probe.offer_text_block and iidEql(iid, &gen.IID_ITextBlock)) {
            out.* = @ptrCast(&root.block);
            return abi.hrFromBits(abi.S_OK);
        }
        if (root.probe.offer_text_box and iidEql(iid, &gen.IID_ITextBox)) {
            out.* = @ptrCast(&root.box);
            return abi.hrFromBits(abi.S_OK);
        }
        out.* = p;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn onPutBlock(p: *anyopaque, v: i32) callconv(.winapi) abi.HRESULT {
        const iface: *FakeWrapBlockIface = @ptrCast(@alignCast(p));
        iface.probe.block_calls += 1;
        iface.probe.last_value = v;
        return abi.hrFromBits(abi.S_OK);
    }
    fn onPutBox(p: *anyopaque, v: i32) callconv(.winapi) abi.HRESULT {
        const iface: *FakeWrapBoxIface = @ptrCast(@alignCast(p));
        iface.probe.box_calls += 1;
        iface.probe.last_value = v;
        return abi.hrFromBits(abi.S_OK);
    }
};

const FakeWrapBlockIface = extern struct {
    vtbl: *const gen.ITextBlock_Vtbl,
    probe: *FakeWrapProbe,
};
const FakeWrapBoxIface = extern struct {
    vtbl: *const gen.ITextBox_Vtbl,
    probe: *FakeWrapProbe,
};
const FakeWrapRoot = extern struct {
    vtbl: *const abi.IInspectable_Vtbl,
    probe: *FakeWrapProbe,
    block: FakeWrapBlockIface,
    box: FakeWrapBoxIface,
};
const FakeWrapCtx = struct {
    root: FakeWrapRoot,
    root_vtbl: abi.IInspectable_Vtbl,
    block_vtbl: gen.ITextBlock_Vtbl,
    box_vtbl: gen.ITextBox_Vtbl,
};

fn initFakeWrapRoot(result: *FakeWrapCtx, probe: *FakeWrapProbe) void {
    result.root_vtbl.base.QueryInterface = FakeWrapProbe.rootQuery;
    result.root_vtbl.base.AddRef = FakeWrapProbe.addRef;
    result.root_vtbl.base.Release = FakeWrapProbe.release;
    result.block_vtbl.base.base.QueryInterface = FakeWrapProbe.noInterface;
    result.block_vtbl.base.base.AddRef = FakeWrapProbe.addRef;
    result.block_vtbl.base.base.Release = FakeWrapProbe.release;
    result.block_vtbl.put_TextWrapping = FakeWrapProbe.onPutBlock;
    result.box_vtbl.base.base.QueryInterface = FakeWrapProbe.noInterface;
    result.box_vtbl.base.base.AddRef = FakeWrapProbe.addRef;
    result.box_vtbl.base.base.Release = FakeWrapProbe.release;
    result.box_vtbl.put_TextWrapping = FakeWrapProbe.onPutBox;
    result.root = .{
        .vtbl = &result.root_vtbl,
        .probe = probe,
        .block = .{ .vtbl = &result.block_vtbl, .probe = probe },
        .box = .{ .vtbl = &result.box_vtbl, .probe = probe },
    };
}

test "#201: generic text_wrapping reaches ITextBox.put_TextWrapping on a TextBox" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var probe = FakeWrapProbe{ .offer_text_block = false, .offer_text_box = true };
    var fake: FakeWrapCtx = undefined;
    initFakeWrapRoot(&fake, &probe);
    try adapter.adoptRootObject(1, .text_box, @ptrCast(&fake.root), null);
    try adapter.setProp(1, .text_wrapping, .{ .flag = 2 }, null);

    try std.testing.expectEqual(@as(usize, 0), probe.block_calls);
    try std.testing.expectEqual(@as(usize, 1), probe.box_calls);
    try std.testing.expectEqual(@as(i32, 2), probe.last_value);
}

test "#201: generic text_wrapping still reaches ITextBlock.put_TextWrapping on a TextBlock" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var probe = FakeWrapProbe{ .offer_text_block = true, .offer_text_box = false };
    var fake: FakeWrapCtx = undefined;
    initFakeWrapRoot(&fake, &probe);
    try adapter.adoptRootObject(1, .text_block, @ptrCast(&fake.root), null);
    try adapter.setProp(1, .text_wrapping, .{ .flag = 1 }, null);

    try std.testing.expectEqual(@as(usize, 1), probe.block_calls);
    try std.testing.expectEqual(@as(usize, 0), probe.box_calls);
    try std.testing.expectEqual(@as(i32, 1), probe.last_value);
}

test "#201: generic text_wrapping on a wrong kind soft-skips without crashing" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var probe = FakeWrapProbe{};
    var fake: FakeWrapCtx = undefined;
    initFakeWrapRoot(&fake, &probe);
    try adapter.adoptRootObject(1, .text_block, @ptrCast(&fake.root), null);
    try adapter.setProp(1, .text_wrapping, .{ .flag = 1 }, null);

    try std.testing.expectEqual(@as(usize, 0), probe.block_calls);
    try std.testing.expectEqual(@as(usize, 0), probe.box_calls);
}

test "generated create without descriptor payload fails loudly" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    const m: ir.Mutation = .{ .create = .{ .id = 1, .kind = .generated } };
    try std.testing.expectError(error.GeneratedDescriptorMissing, adapter.apply(&.{m}));
}

test "generated set_prop without gen_slot payload fails loudly" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(1, .generated, &fake, @import("generated_controls.zig").Desc.border);
    const m: ir.Mutation = .{ .set_prop = .{ .id = 1, .prop = .generated, .value = .{ .flag = 1 } } };
    try std.testing.expectError(error.GeneratedGenSlotMissing, adapter.apply(&.{m}));
}

test "richeditbox document bridge rejects a wrong value shape before COM" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(1, .generated, &fake, @import("generated_controls.zig").Desc.rich_edit_box);
    try std.testing.expectError(error.InvalidRichEditDocumentText, adapter.setProp(1, .generated, .{ .flag = 1 }, @import("generated_controls.zig").ManualOp.rich_edit_box.document_text));
}

const FakeListObj = extern struct {
    vtbl: *const anyopaque,
    ctx: *FakeListCtx,
};

const FakeListCtx = struct {
    root: FakeListObj,
    reb: FakeListObj,
    doc: FakeListObj,
    sel: FakeListObj,
    fmt: FakeListObj,
    probe: *FakeListProbe,
    root_vtbl: abi.IInspectable_Vtbl,
    reb_vtbl: gen.IRichEditBox_Vtbl,
    doc_vtbl: gen.ITextDocument_Vtbl,
    sel_vtbl: gen.ITextSelection_Vtbl,
    fmt_vtbl: gen.ITextParagraphFormat_Vtbl,
};

const FakeListProbe = struct {
    list_type_calls: usize = 0,
    last_list_type: i32 = 0,
    get_selection_calls: usize = 0,
    selection_qi_calls: usize = 0,
    get_range_calls: usize = 0,

    fn addRef(_: *anyopaque) callconv(.winapi) u32 {
        return 1;
    }
    fn release(_: *anyopaque) callconv(.winapi) u32 {
        return 1;
    }
    fn iidEql(a: *const abi.Guid, b: *const abi.Guid) bool {
        return std.mem.eql(u8, std.mem.asBytes(a), std.mem.asBytes(b));
    }
    fn noInterface(p: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        out.* = p;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn rootQuery(p: *anyopaque, iid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const root: *FakeListObj = @ptrCast(@alignCast(p));
        if (iidEql(iid, &gen.IID_IRichEditBox)) {
            out.* = @ptrCast(&root.ctx.reb);
            return abi.hrFromBits(abi.S_OK);
        }
        out.* = p;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn selectionQuery(p: *anyopaque, iid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
        const iface: *FakeListObj = @ptrCast(@alignCast(p));
        iface.ctx.probe.selection_qi_calls += 1;
        if (iidEql(iid, &gen.IID_ITextSelection)) {
            out.* = @ptrCast(&iface.ctx.sel);
            return abi.hrFromBits(abi.S_OK);
        }
        out.* = p;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn onGetDocument(p: *anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        const iface: *FakeListObj = @ptrCast(@alignCast(p));
        out.* = @ptrCast(&iface.ctx.doc);
        return abi.hrFromBits(abi.S_OK);
    }
    fn onGetSelection(p: *anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        const iface: *FakeListObj = @ptrCast(@alignCast(p));
        iface.ctx.probe.get_selection_calls += 1;
        out.* = @ptrCast(&iface.ctx.sel);
        return abi.hrFromBits(abi.S_OK);
    }
    fn onGetRange(p: *anyopaque, _: i32, _: i32, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        const iface: *FakeListObj = @ptrCast(@alignCast(p));
        iface.ctx.probe.get_range_calls += 1;
        out.* = null;
        return abi.hrFromBits(abi.E_NOINTERFACE);
    }
    fn onGetParagraphFormat(p: *anyopaque, out: *?*anyopaque) callconv(.winapi) abi.HRESULT {
        const iface: *FakeListObj = @ptrCast(@alignCast(p));
        out.* = @ptrCast(&iface.ctx.fmt);
        return abi.hrFromBits(abi.S_OK);
    }
    fn onPutListType(p: *anyopaque, value: i32) callconv(.winapi) abi.HRESULT {
        const iface: *FakeListObj = @ptrCast(@alignCast(p));
        iface.ctx.probe.list_type_calls += 1;
        iface.ctx.probe.last_list_type = value;
        return abi.hrFromBits(abi.S_OK);
    }
};

fn initFakeListRoot(result: *FakeListCtx, probe: *FakeListProbe) void {
    result.probe = probe;
    result.root_vtbl.base.QueryInterface = FakeListProbe.rootQuery;
    result.root_vtbl.base.AddRef = FakeListProbe.addRef;
    result.root_vtbl.base.Release = FakeListProbe.release;
    result.reb_vtbl.base.base.QueryInterface = FakeListProbe.noInterface;
    result.reb_vtbl.base.base.AddRef = FakeListProbe.addRef;
    result.reb_vtbl.base.base.Release = FakeListProbe.release;
    result.reb_vtbl.get_Document = FakeListProbe.onGetDocument;
    result.doc_vtbl.base.base.QueryInterface = FakeListProbe.noInterface;
    result.doc_vtbl.base.base.AddRef = FakeListProbe.addRef;
    result.doc_vtbl.base.base.Release = FakeListProbe.release;
    result.doc_vtbl.get_Selection = FakeListProbe.onGetSelection;
    result.doc_vtbl.GetRange = FakeListProbe.onGetRange;
    result.sel_vtbl.base.base.base.QueryInterface = FakeListProbe.selectionQuery;
    result.sel_vtbl.base.base.base.AddRef = FakeListProbe.addRef;
    result.sel_vtbl.base.base.base.Release = FakeListProbe.release;
    result.sel_vtbl.base.get_ParagraphFormat = FakeListProbe.onGetParagraphFormat;
    result.fmt_vtbl.base.base.QueryInterface = FakeListProbe.noInterface;
    result.fmt_vtbl.base.base.AddRef = FakeListProbe.addRef;
    result.fmt_vtbl.base.base.Release = FakeListProbe.release;
    result.fmt_vtbl.put_ListType = FakeListProbe.onPutListType;
    result.root = .{ .vtbl = @ptrCast(&result.root_vtbl), .ctx = result };
    result.reb = .{ .vtbl = @ptrCast(&result.reb_vtbl), .ctx = result };
    result.doc = .{ .vtbl = @ptrCast(&result.doc_vtbl), .ctx = result };
    result.sel = .{ .vtbl = @ptrCast(&result.sel_vtbl), .ctx = result };
    result.fmt = .{ .vtbl = @ptrCast(&result.fmt_vtbl), .ctx = result };
}

test "paragraph_list_type reaches put_ListType via projected ITextSelection" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var probe = FakeListProbe{};
    var fake: FakeListCtx = undefined;
    initFakeListRoot(&fake, &probe);
    try adapter.adoptRootObject(1, .generated, @ptrCast(&fake.root), @import("generated_controls.zig").Desc.rich_edit_box);
    try adapter.setProp(1, .generated, .{ .flag = 2 }, @import("generated_controls.zig").ManualOp.rich_edit_box.paragraph_list_type);
    try std.testing.expectEqual(@as(usize, 1), probe.list_type_calls);
    try std.testing.expectEqual(@as(i32, 2), probe.last_list_type);
    try std.testing.expectEqual(@as(usize, 1), probe.get_selection_calls);
    try std.testing.expectEqual(@as(usize, 1), probe.selection_qi_calls);
    try std.testing.expectEqual(@as(usize, 0), probe.get_range_calls);
}

test "adoptRootObject rejects a generated kind without a descriptor" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try std.testing.expectError(error.GeneratedDescriptorMissing, adapter.adoptRootObject(1, .generated, &fake, null));
}

test "scrollbar rejects out-of-range prop slot before COM" {
    const gpa = std.testing.allocator;
    var fake: u8 = 0;
    try std.testing.expectError(
        error.UnknownGeneratedProperty,
        generated.setProp(&fake, gpa, @import("generated_controls.zig").Desc.scroll_bar, 99, .{ .number = 1 }),
    );
}

test "image_source_ref with a non-theme value fails loudly" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(1, .image, &fake, null);
    const m: ir.Mutation = .{
        .set_prop = .{
            .id = 1,
            .prop = .image_source_ref,
            .value = .{ .str = "StoreIcon" },
        },
    };
    try std.testing.expectError(error.InvalidImageSourceRefValue, adapter.apply(&.{m}));
}

const EmptyImageProbe = struct {
    calls: usize = 0,
    last_source: ?*anyopaque = null,
};
const EmptyImageIface = extern struct {
    vtbl: *const gen.IImage_Vtbl,
    probe: *EmptyImageProbe,
};
const EmptyImageRoot = extern struct {
    vtbl: *const abi.IInspectable_Vtbl,
    probe: *EmptyImageProbe,
    image_iface: EmptyImageIface,
};
fn emptyImageAddRef(_: *anyopaque) callconv(.winapi) u32 {
    return 1;
}
fn emptyImageRelease(_: *anyopaque) callconv(.winapi) u32 {
    return 1;
}
fn emptyImageNoInterface(p: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
    out.* = p;
    return abi.hrFromBits(abi.E_NOINTERFACE);
}
fn emptyImageQuery(p: *anyopaque, iid: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
    const root: *EmptyImageRoot = @ptrCast(@alignCast(p));
    if (std.mem.eql(u8, std.mem.asBytes(iid), std.mem.asBytes(&gen.IID_IImage))) {
        out.* = @ptrCast(&root.image_iface);
        return abi.hrFromBits(abi.S_OK);
    }
    out.* = p;
    return abi.hrFromBits(abi.E_NOINTERFACE);
}
fn emptyImagePutSource(p: *anyopaque, source: ?*anyopaque) callconv(.winapi) abi.HRESULT {
    const iface: *EmptyImageIface = @ptrCast(@alignCast(p));
    iface.probe.calls += 1;
    iface.probe.last_source = source;
    return abi.hrFromBits(abi.S_OK);
}

test "empty Image.Source sets Source=null without a skip (#178)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var probe = EmptyImageProbe{};
    var root_vtbl: abi.IInspectable_Vtbl = undefined;
    root_vtbl.base.QueryInterface = emptyImageQuery;
    root_vtbl.base.AddRef = emptyImageAddRef;
    root_vtbl.base.Release = emptyImageRelease;
    var image_vtbl: gen.IImage_Vtbl = undefined;
    image_vtbl.base.base.QueryInterface = emptyImageNoInterface;
    image_vtbl.base.base.AddRef = emptyImageAddRef;
    image_vtbl.base.base.Release = emptyImageRelease;
    image_vtbl.put_Source = emptyImagePutSource;
    var root = EmptyImageRoot{
        .vtbl = &root_vtbl,
        .probe = &probe,
        .image_iface = .{ .vtbl = &image_vtbl, .probe = &probe },
    };

    try adapter.adoptRootObject(1, .image, &root, null);
    const m: ir.Mutation = .{
        .set_prop = .{ .id = 1, .prop = .image_source, .value = .{ .str = "" } },
    };
    try adapter.apply(&.{m});
    try std.testing.expectEqual(@as(usize, 1), probe.calls);
    try std.testing.expect(probe.last_source == null);
}

test "SplitView.PaneBackground setter gate + soft-fail (#189)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    try adapter.generated_desc.put(1, @import("generated_controls.zig").Desc.split_view);
    try adapter.kinds.put(1, .generated);
    try std.testing.expectEqualStrings("PaneBackground", adapter.themeSetterName(1, .generated, .pane_background).?);
    try adapter.generated_desc.put(2, @import("generated_controls.zig").Desc.font_icon);
    try adapter.kinds.put(2, .generated);
    try std.testing.expect(adapter.themeSetterName(2, .generated, .pane_background) == null);
    try std.testing.expect(adapter.themeSetterName(1, .button, .pane_background) == null);

    var fake: u8 = 0;
    try adapter.objects.put(1, &fake);
    try std.testing.expectError(
        error.InvalidBrushValue,
        adapter.setProp(1, .pane_background, .{ .str = "0xFFFF0000" }, null),
    );

    try adapter.generated_desc.put(3, @import("generated_controls.zig").Desc.split_view);
    try adapter.kinds.put(3, .generated);
    try adapter.setBrushProp(3, .pane_background, .{ .theme = "NoSuchResourceKey" });
    var xaml: std.ArrayListUnmanaged(u8) = .empty;
    defer xaml.deinit(gpa);
    const site = adapter.brush_sites.getPtr(3).?;
    try adapter.buildStyleXaml(&xaml, 3, .generated, site, "DefaultSplitViewStyle");
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "Property='PaneBackground'") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "{ThemeResource NoSuchResourceKey}") != null);
    try std.testing.expect(firstDisallowedStyleSetter(xaml.items) == null);
}

test "generated brush slot emits a themed setter via brushSetter table" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    const g = @import("generated_controls.zig");
    const slot = g.Prop.calendar_view.today_background;
    try std.testing.expectEqualStrings("TodayBackground", g.brushSetter(g.Desc.calendar_view, slot).?);
    try adapter.generated_desc.put(1, g.Desc.calendar_view);
    try adapter.kinds.put(1, .generated);
    try adapter.setBrushSlotProp(1, slot, .{ .theme = "AccentFillColorDefaultBrush" });

    var xaml: std.ArrayListUnmanaged(u8) = .empty;
    defer xaml.deinit(gpa);
    const site = adapter.brush_sites.getPtr(1).?;
    try adapter.buildStyleXaml(&xaml, 1, .generated, site, null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "TargetType='CalendarView'") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "Property='TodayBackground'") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "{ThemeResource AccentFillColorDefaultBrush}") != null);
}

test "generated brush slot rejects a non-brush value" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    const g = @import("generated_controls.zig");
    const slot = g.Prop.calendar_view.today_background;
    try adapter.generated_desc.put(1, g.Desc.calendar_view);
    try adapter.kinds.put(1, .generated);
    try std.testing.expectError(
        error.InvalidBrushValue,
        adapter.setBrushSlotProp(1, slot, .{ .text = "not a brush" }),
    );
}

test "generated struct DP tables have correct kinds and reject wrong Value tags" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    const g = @import("generated_controls.zig");

    const thickness_slot = g.Prop.calendar_view.calendar_item_border_thickness;
    const weight_slot = g.Prop.calendar_view.day_item_font_weight;
    const color_slot = g.Prop.web_view2.default_background_color;
    try std.testing.expectEqual(g.StructKind.thickness, g.structSetter(g.Desc.calendar_view, thickness_slot).?.kind);
    try std.testing.expectEqual(g.StructKind.font_weight, g.structSetter(g.Desc.calendar_view, weight_slot).?.kind);
    try std.testing.expectEqual(g.StructKind.color, g.structSetter(g.Desc.web_view2, color_slot).?.kind);
    try std.testing.expect(g.structSetter(g.Desc.calendar_view, g.Prop.calendar_view.today_background) == null);

    try adapter.generated_desc.put(1, g.Desc.calendar_view);
    var fake: u8 = 0;
    try adapter.setStructSlotProp(1, &fake, g.structSetter(g.Desc.calendar_view, thickness_slot).?, .{ .text = "bad" });
    try adapter.setStructSlotProp(1, &fake, g.structSetter(g.Desc.calendar_view, weight_slot).?, .{ .flag = -1 });
}

test "generated iref_bool / items_source / template DP tables resolve" {
    const g = @import("generated_controls.zig");
    try std.testing.expect(g.itemsSourceSetter(g.Desc.tab_view, g.Prop.tab_view.tab_items_source) != null);
    try std.testing.expect(g.itemsSourceSetter(g.Desc.radio_buttons, g.Prop.radio_buttons.items_source) != null);
    try std.testing.expect(g.itemsSourceSetter(g.Desc.pivot, g.Prop.pivot.items_source) != null);
    try std.testing.expect(g.templateSetter(g.Desc.breadcrumb_bar, g.Prop.breadcrumb_bar.item_template) != null);
    try std.testing.expect(g.templateSetter(g.Desc.radio_buttons, g.Prop.radio_buttons.item_template) != null);
    try std.testing.expect(g.templateSetter(g.Desc.tab_view, g.Prop.tab_view.tab_items_source) == null);
}

test "generated uri / command / expanded template DP tables resolve" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    const g = @import("generated_controls.zig");

    try std.testing.expect(g.uriSetter(g.Desc.app_bar_button, g.Prop.app_bar_button.default_style_resource_uri) != null);
    try std.testing.expect(g.uriSetter(g.Desc.tab_view, g.Prop.tab_view.resources) == null);
    try std.testing.expect(g.commandSetter(g.Desc.menu_flyout_item, g.Prop.menu_flyout_item.command) != null);
    try std.testing.expect(g.commandSetter(g.Desc.app_bar_button, g.Prop.app_bar_button.default_style_resource_uri) == null);
    try std.testing.expect(g.templateSetter(g.Desc.number_box, g.Prop.number_box.header_template) != null);
    try std.testing.expect(g.templateSetter(g.Desc.grid_view, g.Prop.grid_view.item_template) == null);
    try std.testing.expect(g.templateSetter(g.Desc.tab_view, g.Prop.tab_view.resources) != null);
    try std.testing.expectEqualStrings("ItemContainerStyle", g.templateSetter(g.Desc.pivot, g.Prop.pivot.item_container_style).?);
    try std.testing.expectEqualStrings("SystemBackdrop", g.templateSetter(g.Desc.flyout, g.Prop.flyout.system_backdrop).?);
    try std.testing.expectEqualStrings("Transform", g.templateSetter(g.Desc.geometry_group, g.Prop.geometry_group.transform).?);

    var fake: u8 = 0;
    try adapter.setUriSlotProp(1, &fake, g.Desc.app_bar_button, g.Prop.app_bar_button.default_style_resource_uri, .{ .flag = 1 });
    try adapter.setTemplateSlotProp(1, &fake, g.Desc.flyout, g.Prop.flyout.system_backdrop, .{ .flag = 1 });
}

test "generated selector DP table resolves and rejects wrong Value tag" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    const g = @import("generated_controls.zig");

    try std.testing.expectEqualStrings(
        "ContentTemplateSelector",
        g.selectorSetter(g.Desc.content_presenter, g.Prop.content_presenter.content_template_selector).?,
    );
    try std.testing.expectEqualStrings(
        "TabItemTemplateSelector",
        g.selectorSetter(g.Desc.tab_view, g.Prop.tab_view.tab_item_template_selector).?,
    );
    try std.testing.expectEqualStrings(
        "ItemTemplateSelector",
        g.selectorSetter(g.Desc.tree_view, g.Prop.tree_view.item_template_selector).?,
    );
    try std.testing.expect(g.selectorSetter(g.Desc.content_presenter, g.Prop.content_presenter.content) == null);

    var fake: u8 = 0;
    try adapter.setSelectorSlotProp(1, &fake, g.Desc.content_presenter, g.Prop.content_presenter.content_template_selector, .{ .flag = 1 });
}

test "TeachingTip Target/IconSource resolve to element_ref and icon_source setters" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    const g = @import("generated_controls.zig");
    try std.testing.expectEqualStrings(
        "Target",
        g.elementRefSetter(g.Desc.teaching_tip, g.Prop.teaching_tip.target).?,
    );
    try std.testing.expectEqualStrings(
        "IconSource",
        g.iconSourceSetter(g.Desc.teaching_tip, g.Prop.teaching_tip.icon_source).?,
    );
    try std.testing.expect(g.elementRefSetter(g.Desc.teaching_tip, g.Prop.teaching_tip.title) == null);
    try std.testing.expect(g.iconSourceSetter(g.Desc.teaching_tip, g.Prop.teaching_tip.title) == null);

    var fake: u8 = 0;
    try adapter.setElementRefSlotProp(1, g.Desc.teaching_tip, g.Prop.teaching_tip.target, .{ .flag = 1 });
    try adapter.setIconSlotProp(1, &fake, g.Desc.teaching_tip, g.Prop.teaching_tip.icon_source, .{ .flag = 1 }, true);
}

test "#237: RichTextBlock.SelectionHighlightColor style setter gate" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    const g = @import("generated_controls.zig");
    try adapter.generated_desc.put(1, g.Desc.rich_text_block);
    try adapter.kinds.put(1, .generated);
    try std.testing.expectEqualStrings(
        "SelectionHighlightColor",
        adapter.themeSetterName(1, .generated, .selection_highlight_color).?,
    );
    try std.testing.expectEqualStrings(
        "SelectionHighlightColor",
        adapter.themeSetterName(1, .text_block, .selection_highlight_color).?,
    );
    try std.testing.expectEqualStrings(
        "SelectionHighlightColor",
        adapter.themeSetterName(1, .text_box, .selection_highlight_color).?,
    );

    try adapter.generated_desc.put(2, @import("generated_controls.zig").Desc.split_view);
    try adapter.kinds.put(2, .generated);
    try std.testing.expect(adapter.themeSetterName(2, .generated, .selection_highlight_color) == null);
    try std.testing.expect(adapter.themeSetterName(2, .button, .selection_highlight_color) == null);

    try adapter.setBrushProp(1, .selection_highlight_color, .{ .theme = "TextSelectionHighlightColorThemeBrush" });
    var xaml: std.ArrayListUnmanaged(u8) = .empty;
    defer xaml.deinit(gpa);
    const site = adapter.brush_sites.getPtr(1).?;
    try adapter.buildStyleXaml(&xaml, 1, .generated, site, "DefaultRichTextBlockStyle");
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "Property='SelectionHighlightColor'") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "{ThemeResource TextSelectionHighlightColorThemeBrush}") != null);
    try std.testing.expect(firstDisallowedStyleSetter(xaml.items) == null);
}

test "geometry object-DP slots soft-fail on wrong Value shape (no COM)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(1, .generated, &fake, @import("generated_controls.zig").Desc.geometry_group);
    const m: ir.Mutation = .{ .set_prop = .{
        .id = 1,
        .prop = .generated,
        .value = .{ .text = "not geometry" },
        .gen_slot = 1,
    } };
    try adapter.apply(&.{m});
    try adapter.adoptRootObject(2, .generated, &fake, @import("generated_controls.zig").Desc.path);
    const m2: ir.Mutation = .{ .set_prop = .{
        .id = 2,
        .prop = .generated,
        .value = .{ .flag = 1 },
        .gen_slot = 0,
    } };
    try adapter.apply(&.{m2});
}

test "#270: shape StrokeThickness slot soft-fails on a wrong Value shape (no COM)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(1, .generated, &fake, @import("generated_controls.zig").Desc.polyline);
    const m: ir.Mutation = .{ .set_prop = .{
        .id = 1,
        .prop = .generated,
        .value = .{ .text = "not a thickness" },
        .gen_slot = 2,
    } };
    try adapter.apply(&.{m});
    try adapter.adoptRootObject(2, .generated, &fake, @import("generated_controls.zig").Desc.path);
    const m2: ir.Mutation = .{ .set_prop = .{
        .id = 2,
        .prop = .generated,
        .value = .{ .flag = 3 },
        .gen_slot = 1,
    } };
    try adapter.apply(&.{m2});
}

test "#273: Polygon Points slot dispatches .text and rejects wrong Value shape (no COM)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(1, .generated, &fake, @import("generated_controls.zig").Desc.polygon);
    const m: ir.Mutation = .{
        .set_prop = .{
            .id = 1,
            .prop = .generated,
            .value = .{ .flag = 1 },
            .gen_slot = 1,
        },
    };
    try std.testing.expectError(error.UnknownGeneratedProperty, adapter.apply(&.{m}));
}

test "AnnotatedScrollBar labels slot soft-fails on wrong Value shape (no COM)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(1, .generated, &fake, @import("generated_controls.zig").Desc.annotated_scroll_bar);
    const m: ir.Mutation = .{ .set_prop = .{
        .id = 1,
        .prop = .generated,
        .value = .{ .text = "not labels" },
        .gen_slot = 2,
    } };
    try adapter.apply(&.{m});
    const m2: ir.Mutation = .{ .set_prop = .{
        .id = 1,
        .prop = .generated,
        .value = .{ .annotated_labels = &.{} },
        .gen_slot = 1,
    } };
    try adapter.apply(&.{m2});
}

test "slider header / is_direction_reversed wrong value shape soft-fails before COM" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(1, .slider, &fake, null);
    const m: ir.Mutation = .{
        .set_prop = .{
            .id = 1,
            .prop = .slider_header,
            .value = .{ .flag = 1 },
        },
    };
    try adapter.apply(&.{m});
    const m2: ir.Mutation = .{
        .set_prop = .{
            .id = 1,
            .prop = .is_direction_reversed,
            .value = .{ .number = 1 },
        },
    };
    try adapter.apply(&.{m2});
}

test "text_box_header wrong value shape soft-fails before COM" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(1, .text_box, &fake, null);
    const m: ir.Mutation = .{
        .set_prop = .{
            .id = 1,
            .prop = .text_box_header,
            .value = .{ .flag = 1 },
        },
    };
    try adapter.apply(&.{m});
}

test "automation_id wrong value shape soft-fails before COM" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(1, .text_block, &fake, null);
    const m: ir.Mutation = .{
        .set_prop = .{
            .id = 1,
            .prop = .automation_id,
            .value = .{ .flag = 1 },
        },
    };
    try adapter.apply(&.{m});
}

test "slider small_change wrong value shape soft-fails before COM" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(1, .slider, &fake, null);
    const m: ir.Mutation = .{
        .set_prop = .{
            .id = 1,
            .prop = .small_change,
            .value = .{ .flag = 1 },
        },
    };
    try adapter.apply(&.{m});
}

test "image_source_ref on a kind without a Source DP skips without crashing" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(1, .text_block, &fake, null);
    const m: ir.Mutation = .{ .set_prop = .{
        .id = 1,
        .prop = .image_source_ref,
        .value = .{ .theme = "StoreIcon" },
    } };
    try adapter.apply(&.{m});
}

test "object-attached tool_tip soft-fails on wrong Value shape (no COM)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(1, .text_block, &fake, null);
    const m: ir.Mutation = .{ .set_prop = .{
        .id = 1,
        .prop = .tool_tip_object,
        .value = .{ .text = "not a tool_tip payload" },
    } };
    try adapter.apply(&.{m});
}

test "declarative rich_inline soft-fails on wrong Value shape (no COM)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(1, .text_block, &fake, null);
    const m: ir.Mutation = .{ .set_prop = .{
        .id = 1,
        .prop = .rich_inline,
        .value = .{ .text = "not a rich_inline payload" },
    } };
    try adapter.apply(&.{m});
}

test "resolveAppxUri rewrites ms-appx to a file URI, passes others through" {
    const gpa = std.testing.allocator;
    try std.testing.expect(try WinUiAdapter.resolveAppxUri(gpa, "https://example.com/x.png") == null);
    try std.testing.expect(try WinUiAdapter.resolveAppxUri(gpa, "file:///C:/x.png") == null);
    if (try WinUiAdapter.resolveAppxUri(gpa, "ms-appx:///Assets/logo.png")) |resolved| {
        defer gpa.free(resolved);
        try std.testing.expect(std.mem.startsWith(u8, resolved, "file:///"));
        try std.testing.expect(std.mem.endsWith(u8, resolved, "/Assets/logo.png"));
    } else {}
}

const style_setter_whitelist = [_][]const u8{
    "Background",
    "Foreground",
    "PaneBackground",
    "Fill",
    "Stroke",
    "BorderBrush",
    "SelectionHighlightColor",
    "FocusVisualPrimaryBrush",
    "FocusVisualSecondaryBrush",
    "Source",
    "Margin",
    "Padding",
    "CornerRadius",
    "BorderThickness",
};

fn isAllowedStyleSetter(name: []const u8) bool {
    for (style_setter_whitelist) |allowed| {
        if (std.mem.eql(u8, name, allowed)) return true;
    }
    return false;
}

fn firstDisallowedStyleSetter(xaml: []const u8) ?[]const u8 {
    const marker = "<Setter Property='";
    var rest = xaml;
    while (std.mem.indexOf(u8, rest, marker)) |idx| {
        rest = rest[idx + marker.len ..];
        const end = std.mem.indexOfScalar(u8, rest, '\'') orelse return rest;
        const name = rest[0..end];
        if (!isAllowedStyleSetter(name)) return name;
        rest = rest[end..];
    }
    return null;
}

test "R1 contract: setter-name whitelists never yield Data or Points" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var kinds: [@typeInfo(ir.ObjectKind).@"enum".field_names.len]ir.ObjectKind = undefined;
    inline for (@typeInfo(ir.ObjectKind).@"enum".field_names, 0..) |name, i| {
        kinds[i] = @field(ir.ObjectKind, name);
    }
    var props: [@typeInfo(ir.PropertyId).@"enum".field_names.len]ir.PropertyId = undefined;
    inline for (@typeInfo(ir.PropertyId).@"enum".field_names, 0..) |name, i| {
        props[i] = @field(ir.PropertyId, name);
    }

    var seen: usize = 0;
    for (kinds) |kind| {
        if (kind == .generated) continue;
        for (props) |prop| {
            if (adapter.themeSetterName(1, kind, prop)) |name| {
                try std.testing.expect(isAllowedStyleSetter(name));
                try std.testing.expect(!std.mem.eql(u8, name, "Data"));
                try std.testing.expect(!std.mem.eql(u8, name, "Points"));
                seen += 1;
            }
            if (adapter.fourSetterName(1, kind, prop)) |name| {
                try std.testing.expect(isAllowedStyleSetter(name));
                try std.testing.expect(!std.mem.eql(u8, name, "Data"));
                try std.testing.expect(!std.mem.eql(u8, name, "Points"));
                seen += 1;
            }
        }
    }
    try std.testing.expect(seen > 0);
}

test "R1 contract: buildStyleXaml emits only whitelisted setter names" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var site: WinUiAdapter.BrushSite = .{};
    defer site.deinit(gpa);
    try site.props.append(gpa, .{ .prop = .foreground, .key = try gpa.dupe(u8, "TextFillColorPrimaryBrush") });
    try site.props.append(gpa, .{ .prop = .background, .argb = 0xFF112233 });
    try site.props.append(gpa, .{ .prop = .margin, .key = try gpa.dupe(u8, "CardMargin") });
    try site.props.append(gpa, .{ .prop = .apply_style, .key = try gpa.dupe(u8, "BodyStyle") });
    try site.props.append(gpa, .{ .prop = .text, .key = try gpa.dupe(u8, "NotAStyleSetter") });

    var xaml: std.ArrayListUnmanaged(u8) = .empty;
    defer xaml.deinit(gpa);
    try adapter.buildStyleXaml(&xaml, 1, .button, &site, "DefaultButtonStyle");

    try std.testing.expect(firstDisallowedStyleSetter(xaml.items) == null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "Property='Foreground'") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "Property='Background'") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "Property='Margin'") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "Property='Data'") == null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "Property='Points'") == null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "NotAStyleSetter") == null);
}

test "default-style TargetType matches generic.xaml: 9 WinUI controls prefixed, classic bare" {
    const gpa = std.testing.allocator;
    const g = @import("generated_controls.zig");

    const prefixed = [_]usize{
        g.Desc.swipe_control,    g.Desc.info_badge,   g.Desc.title_bar,
        g.Desc.selector_bar,     g.Desc.tab_view,     g.Desc.radio_buttons,
        g.Desc.drop_down_button, g.Desc.color_picker, g.Desc.menu_bar,
    };
    const bare = [_]usize{
        g.Desc.split_view,       g.Desc.repeat_button, g.Desc.toggle_button,
        g.Desc.hyperlink_button, g.Desc.command_bar,   g.Desc.tool_tip,
    };
    const groups = [_]struct { descs: []const usize, want_prefix: bool }{
        .{ .descs = &prefixed, .want_prefix = true },
        .{ .descs = &bare, .want_prefix = false },
    };

    for (groups) |group| {
        for (group.descs) |desc| {
            var adapter = WinUiAdapter.init(gpa);
            defer adapter.deinit();
            try adapter.generated_desc.put(1, desc);
            try adapter.kinds.put(1, .generated);
            var site: WinUiAdapter.BrushSite = .{};
            defer site.deinit(gpa);
            var xaml: std.ArrayListUnmanaged(u8) = .empty;
            defer xaml.deinit(gpa);
            try adapter.buildStyleXaml(&xaml, 1, .generated, &site, "DefaultAnyStyle");

            const raw_target = generated.themeTargetType(desc);
            const want = try std.fmt.allocPrint(gpa, "TargetType='{s}{s}'", .{
                if (group.want_prefix) "controls:" else "", raw_target,
            });
            defer gpa.free(want);
            try std.testing.expect(std.mem.indexOf(u8, xaml.items, want) != null);
            if (group.want_prefix) {
                try std.testing.expect(std.mem.indexOf(u8, xaml.items, "xmlns:controls='using:Microsoft.UI.Xaml.Controls'") != null);
            } else {
                try std.testing.expect(std.mem.indexOf(u8, xaml.items, "xmlns:controls=") == null);
            }
        }
    }

    {
        var adapter = WinUiAdapter.init(gpa);
        defer adapter.deinit();
        try adapter.generated_desc.put(1, g.Desc.swipe_control);
        var site: WinUiAdapter.BrushSite = .{};
        defer site.deinit(gpa);
        var xaml: std.ArrayListUnmanaged(u8) = .empty;
        defer xaml.deinit(gpa);
        try adapter.buildStyleXaml(&xaml, 1, .list_view, &site, null);
        try std.testing.expect(std.mem.indexOf(u8, xaml.items, "TargetType='ListView'") != null);
        try std.testing.expect(std.mem.indexOf(u8, xaml.items, "xmlns:controls=") == null);
    }
}

test "R1 contract: Image.Source is the only Source setter and stays allowed" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var site: WinUiAdapter.BrushSite = .{};
    defer site.deinit(gpa);
    try site.props.append(gpa, .{ .prop = .image_source_ref, .key = try gpa.dupe(u8, "StoreIcon") });

    var xaml: std.ArrayListUnmanaged(u8) = .empty;
    defer xaml.deinit(gpa);
    try adapter.buildStyleXaml(&xaml, 1, .image, &site, null);

    try std.testing.expect(firstDisallowedStyleSetter(xaml.items) == null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "Property='Source'") != null);
}

test "R1 contract negative case: an injected Data/Points setter breaks the whitelist" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var site: WinUiAdapter.BrushSite = .{};
    defer site.deinit(gpa);
    try site.props.append(gpa, .{ .prop = .foreground, .argb = 0xFF00FF00 });

    var xaml: std.ArrayListUnmanaged(u8) = .empty;
    defer xaml.deinit(gpa);
    try adapter.buildStyleXaml(&xaml, 1, .button, &site, null);
    try std.testing.expect(firstDisallowedStyleSetter(xaml.items) == null);
    const at = std.mem.lastIndexOf(u8, xaml.items, "</Style>").?;
    const poison = [_]struct { setter: []const u8, name: []const u8 }{
        .{ .setter = "<Setter Property='Data' Value='M0,0 L10,10'/>", .name = "Data" },
        .{ .setter = "<Setter Property='Points' Value='0,0 10,10'/>", .name = "Points" },
    };
    for (poison) |p| {
        var bad: std.ArrayListUnmanaged(u8) = .empty;
        defer bad.deinit(gpa);
        try bad.appendSlice(gpa, xaml.items[0..at]);
        try bad.appendSlice(gpa, p.setter);
        try bad.appendSlice(gpa, xaml.items[at..]);
        try std.testing.expectEqualStrings(p.name, firstDisallowedStyleSetter(bad.items).?);
    }
}

test "R3 contract: real object-value site (issue #9) emits no Data/Points setter" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var site: WinUiAdapter.BrushSite = .{};
    defer site.deinit(gpa);
    site.path_data = try gpa.dupe(u8, "M48.854 0C21.839 0 0 22 0 49.217z");
    site.points_data = try gpa.dupe(u8, "0,0 10,10 20,0 0,20");
    try site.props.append(gpa, .{ .prop = .foreground, .key = try gpa.dupe(u8, "TextFillColorPrimaryBrush") });

    var xaml: std.ArrayListUnmanaged(u8) = .empty;
    defer xaml.deinit(gpa);
    try adapter.buildStyleXaml(&xaml, 1, .button, &site, null);

    try std.testing.expect(firstDisallowedStyleSetter(xaml.items) == null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "Property='Data'") == null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "Property='Points'") == null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "M48.854") == null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "20,0 0,20") == null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "Property='Foreground'") != null);
}

test "R3 contract negative case: object-value mutation cannot revive Data/Points setters" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();

    var site: WinUiAdapter.BrushSite = .{};
    defer site.deinit(gpa);
    try site.props.append(gpa, .{ .prop = .foreground, .argb = 0xFF00FF00 });

    var xaml: std.ArrayListUnmanaged(u8) = .empty;
    defer xaml.deinit(gpa);

    try adapter.buildStyleXaml(&xaml, 1, .button, &site, null);
    try std.testing.expect(firstDisallowedStyleSetter(xaml.items) == null);

    site.path_data = try gpa.dupe(u8, "M0,0 L10,10");
    site.points_data = try gpa.dupe(u8, "0,0 10,10");
    xaml.clearRetainingCapacity();
    try adapter.buildStyleXaml(&xaml, 1, .button, &site, null);

    try std.testing.expect(firstDisallowedStyleSetter(xaml.items) == null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "Property='Data'") == null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "Property='Points'") == null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "M0,0 L10,10") == null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "0,0 10,10") == null);
}

test "#187 relative registry: relation recorded before the name mounts, resolved after" {
    const gpa = std.testing.allocator;
    var reg = RelativeRegistry{};
    defer reg.deinit(gpa);

    try reg.upsert(gpa, 10, .right_of, "Rectangle1");
    try reg.upsert(gpa, 11, .left_of, "italicButton");
    try reg.upsert(gpa, 12, .align_left_with, "editor");
    try std.testing.expectEqual(@as(?ObjectId, null), reg.resolve("Rectangle1"));
    try reg.setName(gpa, 20, "Rectangle1");
    try reg.setName(gpa, 21, "italicButton");
    try reg.setName(gpa, 22, "editor");
    try std.testing.expectEqual(@as(?ObjectId, 20), reg.resolve("Rectangle1"));
    try std.testing.expectEqual(@as(?ObjectId, 21), reg.resolve("italicButton"));
    try std.testing.expectEqual(@as(?ObjectId, 22), reg.resolve("editor"));
    try std.testing.expectEqual(@as(?ObjectId, 10), reg.records.items[0].id);
    try std.testing.expectEqual(RelativeRegistry.Kind.right_of, reg.records.items[0].kind);
    try std.testing.expectEqual(RelativeRegistry.Kind.left_of, reg.records.items[1].kind);
    try std.testing.expectEqual(RelativeRegistry.Kind.align_left_with, reg.records.items[2].kind);
}

test "#187 relative registry: unknown and empty names soft-fail; re-record rebinds" {
    const gpa = std.testing.allocator;
    var reg = RelativeRegistry{};
    defer reg.deinit(gpa);

    try reg.upsert(gpa, 1, .below, "DoesNotExist");
    try std.testing.expectEqual(@as(?ObjectId, null), reg.resolve("DoesNotExist"));

    try reg.setName(gpa, 2, "");
    try std.testing.expectEqual(@as(?ObjectId, null), reg.resolve(""));

    try reg.upsert(gpa, 1, .below, "Rectangle3");
    try std.testing.expectEqual(@as(usize, 1), reg.records.items.len);
    try std.testing.expectEqualStrings("Rectangle3", reg.records.items[0].name);
    try std.testing.expectEqual(@as(?ObjectId, null), reg.records.items[0].applied);

    try reg.setName(gpa, 3, "Rectangle3");
    try std.testing.expectEqual(@as(?ObjectId, 3), reg.resolve("Rectangle3"));
}

test "#187 relative registry: rename and destroy drop stale entries" {
    const gpa = std.testing.allocator;
    var reg = RelativeRegistry{};
    defer reg.deinit(gpa);

    try reg.setName(gpa, 5, "A");
    try reg.setName(gpa, 5, "B");
    try std.testing.expectEqual(@as(?ObjectId, null), reg.resolve("A"));
    try std.testing.expectEqual(@as(?ObjectId, 5), reg.resolve("B"));

    try reg.upsert(gpa, 5, .right_of, "C");
    reg.removeElement(gpa, 5);
    try std.testing.expectEqual(@as(usize, 0), reg.records.items.len);
    try std.testing.expectEqual(@as(?ObjectId, null), reg.resolve("B"));
}

test "ScrollController registry: link before sibling mount stays unresolved, then binds" {
    const gpa = std.testing.allocator;
    var reg = ScrollControllerRegistry{};
    defer reg.deinit(gpa);
    var names = RelativeRegistry{};
    defer names.deinit(gpa);

    try reg.upsert(gpa, 10, .{
        .bar_name = "bar",
        .scroll_view_name = "scroller",
    });
    try std.testing.expectEqual(@as(usize, 1), reg.records.items.len);
    try std.testing.expectEqual(@as(?ObjectId, null), names.resolve("bar"));
    try std.testing.expectEqual(@as(?ObjectId, null), names.resolve("scroller"));
    try std.testing.expectEqual(@as(?ScrollControllerRegistry.Applied, null), reg.records.items[0].applied);

    try names.setName(gpa, 11, "bar");
    try names.setName(gpa, 12, "scroller");
    try std.testing.expectEqual(@as(?ObjectId, 11), names.resolve("bar"));
    try std.testing.expectEqual(@as(?ObjectId, 12), names.resolve("scroller"));
}

test "ScrollController registry: re-record resets applied; destroy drops record" {
    const gpa = std.testing.allocator;
    var reg = ScrollControllerRegistry{};
    defer reg.deinit(gpa);

    try reg.upsert(gpa, 10, .{ .bar_name = "bar", .scroll_view_name = "sv1" });
    reg.records.items[0].applied = .{ .bar = 10, .view = 20 };
    try reg.upsert(gpa, 10, .{ .bar_name = "bar", .scroll_view_name = "sv2" });
    try std.testing.expectEqual(@as(usize, 1), reg.records.items.len);
    try std.testing.expectEqualStrings("sv2", reg.records.items[0].scroll_view_name);
    try std.testing.expectEqual(@as(?ScrollControllerRegistry.Applied, null), reg.records.items[0].applied);

    reg.removeElement(gpa, 10);
    try std.testing.expectEqual(@as(usize, 0), reg.records.items.len);
}

test "ScrollController link slot: wrong Value shape soft-skips before any COM" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(1, .generated, &fake, @import("generated_controls.zig").Desc.annotated_scroll_bar);
    try adapter.apply(&.{.{ .set_prop = .{
        .id = 1,
        .prop = .generated,
        .value = .{ .text = "not a link" },
        .gen_slot = 1,
    } }});
    try std.testing.expectEqual(@as(usize, 0), adapter.scroll_controller_links.records.items.len);
}

test "#188 wrap-grid spans: invalid values and wrong shapes soft-fail before COM" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(1, .text_block, &fake, null);

    try adapter.apply(&.{.{ .set_prop = .{
        .id = 1,
        .prop = .wrap_grid_row_span,
        .value = .{ .flag = 0 },
    } }});
    try adapter.apply(&.{.{ .set_prop = .{
        .id = 1,
        .prop = .wrap_grid_column_span,
        .value = .{ .flag = -2 },
    } }});
    try adapter.apply(&.{.{ .set_prop = .{
        .id = 1,
        .prop = .wrap_grid_row_span,
        .value = .{ .str = "nope" },
    } }});
    try adapter.apply(&.{.{ .set_prop = .{
        .id = 1,
        .prop = .wrap_grid_column_span,
        .value = .{ .str = "nope" },
    } }});
}

test "#280 grid spans: invalid values and wrong shapes soft-fail before COM" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(1, .text_block, &fake, null);

    try adapter.apply(&.{.{ .set_prop = .{
        .id = 1,
        .prop = .grid_row_span,
        .value = .{ .flag = 0 },
    } }});
    try adapter.apply(&.{.{ .set_prop = .{
        .id = 1,
        .prop = .grid_column_span,
        .value = .{ .flag = -2 },
    } }});
    try adapter.apply(&.{.{ .set_prop = .{
        .id = 1,
        .prop = .grid_row_span,
        .value = .{ .str = "nope" },
    } }});
    try adapter.apply(&.{.{ .set_prop = .{
        .id = 1,
        .prop = .grid_column_span,
        .value = .{ .str = "nope" },
    } }});
}

test "read.isTextTrimmedOf soft-skips null and non-TextBlock senders (negative)" {
    try std.testing.expect(!read_mod.isTextTrimmedOf(null));
    var probe = FakeHeaderProbe{ .offer_combo = false, .offer_slider = false };
    var fake: FakeHeaderCtx = undefined;
    initFakeHeaderRoot(&fake, &probe);
    try std.testing.expect(!read_mod.isTextTrimmedOf(@ptrCast(&fake.root)));
}

test "TextBlock.IsTextTrimmedChanged negative ABI: wrong args IID derives a different delegate IID" {
    const wrong = piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.TextBlock;{1ac8d84f-392c-5c7e-83f5-a53e3bf0abb0});rc(Microsoft.UI.Xaml.Controls.AutoSuggestBoxTextChangedEventArgs;{d7191d84-e886-547f-a3e2-12f0e05b20fa}))",
    );
    try std.testing.expect(!std.mem.eql(
        u8,
        std.mem.asBytes(&wrong),
        std.mem.asBytes(&IID_IsTextTrimmedChangedEventHandler),
    ));
}

test "UIA enum values match pinned WinMD (negative against common wrong guesses)" {
    try std.testing.expectEqual(@as(i32, 0), @backingInt(view.AccessibilityView.raw));
    try std.testing.expectEqual(@as(i32, 2), @backingInt(view.AccessibilityView.content));
    try std.testing.expect(@backingInt(view.AccessibilityView.content) != 0);
    try std.testing.expectEqual(@as(i32, 1), @backingInt(view.LiveSetting.polite));
    try std.testing.expectEqual(@as(i32, 0), @backingInt(view.AutomationControlType.button));
    try std.testing.expectEqual(@as(i32, 41), @backingInt(view.AutomationControlType.flip_view));
}

test "read.itemsRepeaterPreparedIndexOf soft-skips null and wrong-IID args (negative)" {
    try std.testing.expectEqual(@as(i32, -1), read_mod.itemsRepeaterPreparedIndexOf(null));
    var probe = FakeHeaderProbe{ .offer_combo = false, .offer_slider = false, .offer_text_box = false };
    var fake: FakeHeaderCtx = undefined;
    initFakeHeaderRoot(&fake, &probe);
    try std.testing.expectEqual(@as(i32, -1), read_mod.itemsRepeaterPreparedIndexOf(@ptrCast(&fake.root)));
}

test "ItemsRepeater.ElementPrepared/ElementClearing negative ABI: wrong args IID derives a different delegate IID" {
    const wrong = piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.Controls.ItemsRepeater;{9dabac84-fe81-53d1-a041-7a3befea505f});rc(Microsoft.UI.Xaml.Controls.ItemsRepeaterElementClearingEventArgs;{8f394a59-07c6-54ce-80d1-bb0b71daefa0}))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong), std.mem.asBytes(&IID_ItemsRepeaterElementPreparedEventHandler)));
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&IID_ItemsRepeaterElementClearingEventHandler), std.mem.asBytes(&IID_ItemsRepeaterElementPreparedEventHandler)));
}

test "W4/D1: separator composable factory is the pinned 2.6.5.0 class/IID" {
    try std.testing.expectEqualStrings(
        "Microsoft.UI.Xaml.Controls.NavigationViewItemSeparator",
        gen.class_id_NavigationViewItemSeparator,
    );
    const expected = abi.Guid.initString("181266a1-d4f8-5af7-810b-aee8a1d452ed");
    try std.testing.expect(std.mem.eql(u8, std.mem.asBytes(&expected), std.mem.asBytes(&gen.IID_INavigationViewItemSeparatorFactory)));
}

test "W4/E1+E4: appended prop slots are stable (negative against renumbering)" {
    const g = @import("generated_controls.zig");
    try std.testing.expectEqual(@as(usize, 15), g.Prop.navigation_view.always_show_header);
    try std.testing.expectEqual(@as(usize, 16), g.Prop.navigation_view.is_tab_stop);
    try std.testing.expectEqual(@as(usize, 8), g.Prop.tab_view.tab_strip_header);
    try std.testing.expectEqual(@as(usize, 9), g.Prop.tab_view.tab_strip_footer);
    try WinUiAdapter.skipUnsupported(.generated, "W4 negative: wrong strip shape");
}

test "#220: storePayloads deep-copies and publishes a stable PayloadView" {
    var adapter = WinUiAdapter.init(std.testing.allocator);
    defer adapter.deinit();

    const plds = [_]ir.CellPayload{.{
        .tag = 7,
        .fields = &.{.{ .name = "label", .value = .{ .text = "hello" } }},
    }};
    adapter.storePayloads(42, &plds);
    const pv = adapter.cell_payload_views.get(42).?;
    try std.testing.expectEqual(@as(usize, 1), pv.items.len);
    try std.testing.expectEqual(@as(u32, 7), pv.items[0].tag);
    try std.testing.expectEqualStrings("hello", pv.items[0].fields[0].value.text);

    const ptr_before = pv.items.ptr;
    var mutated = plds;
    mutated[0].tag = 99;
    try std.testing.expectEqual(@as(u32, 7), pv.items[0].tag);

    const other = [_]ir.CellPayload{.{ .tag = 12 }};
    adapter.storePayloads(42, &other);
    try std.testing.expectEqual(@as(*ir.PayloadView, pv), adapter.cell_payload_views.get(42).?);
    try std.testing.expect(pv.items.ptr != ptr_before);
    try std.testing.expectEqual(@as(u32, 12), pv.items[0].tag);
    try std.testing.expectEqual(@as(usize, 1), adapter.retired_payload_slices.items.len);
}

fn testExBuild(
    _: *anyopaque,
    _: i32,
    _: []const u8,
    _: std.mem.Allocator,
    _: *anyopaque,
    _: ir.CellPayload,
) anyerror!view.View {
    return .{ .empty = {} };
}

test "#220: resolveCellBuilder stays arity-safe for an ex ref (negative ABI)" {
    var adapter = WinUiAdapter.init(std.testing.allocator);
    defer adapter.deinit();
    var ctx: i32 = 0;
    const ref = (view.CellBuilder{
        .ctx = &ctx,
        .build = factories.textCell,
        .build_ex = testExBuild,
    }).erase();
    try std.testing.expectEqual(@as(*const anyopaque, @ptrCast(&factories.textCell)), ref.build);
    adapter.recordCellBuilder(5, ref);
    const resolved = adapter.resolveCellBuilder(5);
    try std.testing.expectEqual(@intFromPtr(&factories.textCell), @intFromPtr(resolved));
    try std.testing.expectEqual(@as(*anyopaque, &ctx), adapter.cellBuilderCtx(5));
}

fn swatchCellEx(
    _: *anyopaque,
    _: i32,
    _: []const u8,
    _: std.mem.Allocator,
    _: *anyopaque,
    payload: ir.CellPayload,
) anyerror!view.View {
    var rgba: u32 = 0xFF000000;
    for (payload.fields) |f| {
        if (!std.mem.eql(u8, f.name, "rgba")) continue;
        switch (f.value) {
            .number => |n| {
                if (n >= 0 and n <= 4_294_967_295.0 and @floor(n) == n) rgba = @intFromFloat(n);
            },
            else => {},
        }
    }
    return (view.View{ .grid = .{ .children = &.{} } }).styled(.{
        .width = 112,
        .height = 82,
        .background = .{ .solid = rgba },
        .corner_radius = .{ 4, 4, 4, 4 },
    });
}

test "44-scrolling swatch cell reads rgba payload into a solid brush; bad payload soft-fails" {
    var adapter = WinUiAdapter.init(std.testing.allocator);
    defer adapter.deinit();
    var defaults: u8 = 0;
    const plds = [_]ir.CellPayload{.{
        .tag = 1,
        .fields = &.{.{ .name = "rgba", .value = .{ .number = @floatFromInt(@as(u32, 0xFFEF4444)) } }},
    }};
    const ref = (view.CellBuilder{
        .ctx = &defaults,
        .build = factories.textCell,
        .build_ex = swatchCellEx,
        .payloads = &plds,
    }).erase();
    adapter.recordCellBuilder(31, ref);
    try std.testing.expect(adapter.cell_builders.contains(31));
    try std.testing.expectEqual(@as(*const anyopaque, @ptrCast(&factories.textCell)), ref.build);
    try std.testing.expectEqual(@as(*anyopaque, &defaults), adapter.cellBuilderCtx(31));

    const cell_ctx: *anyopaque = @ptrCast(&defaults);
    const good = try swatchCellEx(cell_ctx, 0, "32", std.testing.allocator, cell_ctx, plds[0]);
    switch (good.styleOf().background.?) {
        .solid => |c| try std.testing.expectEqual(@as(u32, 0xFFEF4444), c),
        else => unreachable,
    }

    const bad = ir.CellPayload{
        .tag = 1,
        .fields = &.{.{ .name = "rgba", .value = .{ .text = "not-a-number" } }},
    };
    const fallback = try swatchCellEx(cell_ctx, 1, "50", std.testing.allocator, cell_ctx, bad);
    switch (fallback.styleOf().background.?) {
        .solid => |c| try std.testing.expectEqual(@as(u32, 0xFF000000), c),
        else => unreachable,
    }

    const pv = adapter.cell_payload_views.get(31).?;
    try std.testing.expectEqual(@as(u32, 0), pv.at(-1).tag);
    try std.testing.expectEqual(@as(u32, 0), pv.at(7).tag);
}

test "SemanticZoomViewChangedEventHandler: static IID answered, wrong delegate rejected (negative)" {
    const pinned = abi.Guid.initString("4cc95c52-8a54-53b7-9251-0b3efa605398");
    try std.testing.expectEqualSlices(u8, std.mem.asBytes(&pinned), std.mem.asBytes(&IID_SemanticZoomViewChangedEventHandler));

    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var calls: u32 = 0;
    const dummy_invoke = struct {
        fn invoke(ctx: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) u32 {
            const p: *u32 = @ptrCast(@alignCast(ctx));
            p.* += 1;
            return 0;
        }
    }.invoke;
    const ctx = arena.allocator().create(EventCtx) catch unreachable;
    ctx.* = .{ .ref = .{ .ctx = &calls, .invoke = dummy_invoke } };

    const good = SemanticZoomViewChangedHandler.create(arena.allocator(), ctx) catch unreachable;
    var good_out: ?*anyopaque = null;
    const good_hr = good.vtbl.base.QueryInterface(@ptrCast(good), &IID_SemanticZoomViewChangedEventHandler, @ptrCast(&good_out));
    try std.testing.expect(abi.hrBits(good_hr) == abi.S_OK);
    try std.testing.expect(good_out != null);
    _ = good.vtbl.Invoke(@ptrCast(good), null, null);
    try std.testing.expectEqual(@as(u32, 1), calls);

    const WrongHandler = EventHandler(EventCtx, IID_RoutedEventHandler, onInvoke);
    const bad = WrongHandler.create(arena.allocator(), ctx) catch unreachable;
    var sentinel: u8 = 0;
    var bad_out: ?*anyopaque = &sentinel;
    const bad_hr = bad.vtbl.base.QueryInterface(@ptrCast(bad), &IID_SemanticZoomViewChangedEventHandler, @ptrCast(&bad_out));
    try std.testing.expect(abi.hrBits(bad_hr) == abi.E_NOINTERFACE);
    try std.testing.expect(bad_out == null);
}

test "setSemanticZoomViews soft-fails on a non-SemanticZoom target (negative)" {
    const Fake = struct {
        vtbl: *const abi.IUnknown_Vtbl,
        fn qi(_: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
        fn addRef(_: *anyopaque) callconv(.winapi) u32 {
            return 2;
        }
        fn release(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
        const value = abi.IUnknown_Vtbl{ .QueryInterface = qi, .AddRef = addRef, .Release = release };
    };
    var fake_control = Fake{ .vtbl = &Fake.value };
    var fake_view = Fake{ .vtbl = &Fake.value };
    const applied = SemanticZoomLinkRegistry.Applied{
        .zoomed_in = @ptrCast(&fake_view),
        .zoomed_out = @ptrCast(&fake_view),
    };
    var adapter = WinUiAdapter.init(std.testing.allocator);
    defer adapter.deinit();
    try std.testing.expect(!(try WinUiAdapter.setSemanticZoomViews(&adapter, @ptrCast(&fake_control), applied)));
    try WinUiAdapter.skipUnsupported(.generated, "SemanticZoom view slot needs a .semantic_zoom_views value");
}

test "SemanticZoom grouped sources deep-copy by content and re-arm on edit" {
    const gpa = std.testing.allocator;
    var reg = SemanticZoomLinkRegistry{};
    defer reg.deinit(gpa);

    var in_ref = ir.RefSlot{};
    var out_ref = ir.RefSlot{};
    const in_groups = [_]ir.GroupedItems.Group{.{ .key = "A", .items = &.{
        "A-0", "A-1",
    } }};
    const views = ir.SemanticZoomViews{
        .zoomed_in = &in_ref,
        .zoomed_out = &out_ref,
        .zoomed_in_groups = .{ .groups = &in_groups },
    };
    try reg.upsert(gpa, 1, views);
    try std.testing.expectEqual(@as(usize, 1), reg.records.items.len);
    const stored = reg.records.items[0];
    const in_copy = [_]ir.GroupedItems.Group{.{ .key = "A", .items = &.{
        "A-0", "A-1",
    } }};
    try std.testing.expectEqual(
        ir.hashGroupedItems(.{ .groups = &in_groups }),
        ir.hashGroupedItems(.{ .groups = &in_copy }),
    );
    try std.testing.expect(stored.zoomed_out_groups == null);
    try std.testing.expect(stored.groups_applied == null);

    reg.records.items[0].groups_applied = stored.groups_hash;
    try reg.upsert(gpa, 1, views);
    try std.testing.expect(reg.records.items[0].groups_applied != null);

    const in_edited = [_]ir.GroupedItems.Group{.{ .key = "A", .items = &.{
        "A-0", "A-2",
    } }};
    const edited_views = ir.SemanticZoomViews{
        .zoomed_in = &in_ref,
        .zoomed_out = &out_ref,
        .zoomed_in_groups = .{ .groups = &in_edited },
    };
    try reg.upsert(gpa, 1, edited_views);
    try std.testing.expect(reg.records.items[0].groups_applied == null);
    try std.testing.expect(reg.records.items[0].groups_hash != stored.groups_hash);
    try std.testing.expectEqualStrings("A-2", reg.records.items[0].zoomed_in_groups.?.groups[0].items[1]);

    const nil_views = ir.SemanticZoomViews{ .zoomed_in = &in_ref, .zoomed_out = &out_ref };
    reg.records.items[0].groups_applied = reg.records.items[0].groups_hash;
    try reg.upsert(gpa, 1, nil_views);
    try std.testing.expect(reg.records.items[0].groups_applied == null);
    try std.testing.expect(reg.records.items[0].zoomed_in_groups == null);

    reg.removeElement(gpa, 1);
    try std.testing.expectEqual(@as(usize, 0), reg.records.items.len);
}
test "W5 validResourcesXaml accepts a ResourceDictionary, rejects malformed/foreign (negative cases)" {
    const good =
        \\<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation">
        \\  <SolidColorBrush x:Key="TabViewBackground" Color="#FF1F1F1F"/>
        \\</ResourceDictionary>
    ;
    try std.testing.expect(WinUiAdapter.validResourcesXaml(good));
    try std.testing.expect(WinUiAdapter.validResourcesXaml("<?xml version=\"1.0\"?>\n<ResourceDictionary/>"));
    try std.testing.expect(!WinUiAdapter.validResourcesXaml("<Style TargetType=\"TabView\"/>"));
    try std.testing.expect(!WinUiAdapter.validResourcesXaml("<ResourceDictionary"));
    try std.testing.expect(!WinUiAdapter.validResourcesXaml("not xaml at all"));
    try std.testing.expect(!WinUiAdapter.validResourcesXaml("<?xml version=\"1.0\"?"));
}

test "W8 setCommandObject soft-fails on a non-command target (negative ABI)" {
    const Fake = struct {
        vtbl: *const abi.IUnknown_Vtbl,
        fn qi(_: *anyopaque, _: *const abi.Guid, out: **anyopaque) callconv(.winapi) abi.HRESULT {
            @as(*?*anyopaque, @ptrCast(out)).* = null;
            return abi.hrFromBits(abi.E_NOINTERFACE);
        }
        fn addRef(_: *anyopaque) callconv(.winapi) u32 {
            return 2;
        }
        fn release(_: *anyopaque) callconv(.winapi) u32 {
            return 1;
        }
        const value = abi.IUnknown_Vtbl{ .QueryInterface = qi, .AddRef = addRef, .Release = release };
    };
    var foreign = Fake{ .vtbl = &Fake.value };
    var adapter = WinUiAdapter.init(std.testing.allocator);
    defer adapter.deinit();
    try WinUiAdapter.setCommandObject(&adapter, 0, @ptrCast(&foreign), .{ .label = "Save" });
    try WinUiAdapter.setCommandObject(&adapter, 0, @ptrCast(&foreign), .{ .label = "" });
    try std.testing.expectEqual(@as(usize, 0), adapter.command_objects.count());
}

test "W8+W9 integration: SwipeItem command attach soft-fails on empty label (negative ABI)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var foreign: u8 = 0;
    try adapter.attachSwipeCommand(@ptrCast(&foreign), .{ .label = "" });
    try std.testing.expectEqual(@as(usize, 0), adapter.command_objects.count());
}

test "W9: buildStyleXaml emits gradient as a property-element Setter.Value" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var site: WinUiAdapter.BrushSite = .{};
    defer site.deinit(gpa);
    const stops = [_]ir.GradientStopSpec{
        .{ .color = 0xFF800080, .offset = 0 },
        .{ .color = 0xFFFFFFFF, .offset = 1 },
    };
    try site.props.append(gpa, .{
        .prop = .background,
        .xaml_literal = try WinUiAdapter.gradientBrushXaml(gpa, .{
            .start_point = .{ 0, 0 },
            .end_point = .{ 0, 1 },
            .stops = &stops,
        }),
    });
    var xaml: std.ArrayListUnmanaged(u8) = .empty;
    defer xaml.deinit(gpa);
    try adapter.buildStyleXaml(&xaml, 0, .generated, &site, null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "<Setter Property='Background'><Setter.Value><LinearGradientBrush") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "<GradientStop Color='#FF800080' Offset='0'/>") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "</Setter.Value></Setter>") != null);
    try std.testing.expect(std.mem.indexOf(u8, xaml.items, "Value='#") == null);
}

test "W9: gradientBrushXaml rejects malformed XAML before any COM call (negative case)" {
    const gpa = std.testing.allocator;
    try std.testing.expectError(error.EmptyGradient, WinUiAdapter.gradientBrushXaml(gpa, .{}));
    const bad = [_]ir.GradientStopSpec{.{ .color = 0, .offset = 2.0 }};
    try std.testing.expectError(error.InvalidGradientOffset, WinUiAdapter.gradientBrushXaml(gpa, .{ .stops = &bad }));
    const nan = [_]ir.GradientStopSpec{.{ .color = 0, .offset = 0 }};
    try std.testing.expectError(error.InvalidGradientPoint, WinUiAdapter.gradientBrushXaml(gpa, .{
        .end_point = .{ std.math.inf(f32), 0 },
        .stops = &nan,
    }));
}

test "W9: SwipeControl wrong Value shape soft-fails before any COM call (negative case)" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    var fake: u8 = 0;
    try adapter.adoptRootObject(7, .generated, &fake, generated.Desc.swipe_control);
    try adapter.apply(&.{.{ .set_prop = .{
        .id = 7,
        .prop = .generated,
        .gen_slot = 0,
        .value = .{ .text = "not a SwipeItems spec" },
    } }});
}

test "#949: deferred-open state starts unloaded and honours a falling edge" {
    const gpa = std.testing.allocator;
    var st = DeferredOpenState{
        .adapter = undefined,
        .id = 1,
        .obj = @ptrFromInt(0x1),
        .wanted = true,
    };
    try std.testing.expect(!st.loaded);
    try std.testing.expect(st.wanted);
    st.wanted = false;
    try std.testing.expect(!st.wanted);
    st.alive = false;
    try std.testing.expect(!st.alive);
    _ = gpa;
}

test "SelectorBar selected_item slot is a distinct manual slot from items" {
    try std.testing.expectEqual(@as(usize, 0), generated.Prop.selector_bar.items);
    try std.testing.expectEqual(@as(usize, 1), generated.Prop.selector_bar.selected_item);
    try std.testing.expect(generated.Prop.selector_bar.selected_item != generated.Prop.selector_bar.items);
}

test "#949: a stale deferred-open handler is ignored" {
    const gpa = std.testing.allocator;
    var adapter = WinUiAdapter.init(gpa);
    defer adapter.deinit();
    const stale = try gpa.create(DeferredOpenState);
    stale.* = .{ .adapter = &adapter, .id = 99, .obj = @ptrFromInt(0x1), .wanted = true };
    defer gpa.destroy(stale);
    onDeferredOpenLoaded(stale, @ptrFromInt(0x1), null);
    try std.testing.expect(!adapter.deferred_opens.contains(99));
}

test "W9: W9 typed delegate IIDs derive distinct bytes (negative case)" {
    const wrong = piid.fromSignature(
        "pinterface({9de1c534-6ae1-11e0-84e1-18a905bcc53f};rc(Microsoft.UI.Xaml.UIElement;{c3c01020-320c-5cf6-9d24-d396bbfa4d8b});rc(Microsoft.UI.Xaml.Input.AccessKeyInvokedEventArgs;{ffffffff-ffff-ffff-ffff-ffffffffffff}))",
    );
    try std.testing.expect(!std.mem.eql(u8, std.mem.asBytes(&wrong), std.mem.asBytes(&IID_AccessKeyInvokedEventHandler)));
}

test "item-level apply_style: a malformed key soft-fails before touching the item (negative case)" {
    var adapter = WinUiAdapter.init(std.testing.allocator);
    defer adapter.deinit();
    adapter.applyItemStyle(@ptrFromInt(0x1), "SelectorBarItem", "bad'key");
}

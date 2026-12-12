const std = @import("std");

pub const generated = @import("zig_winui").gen;
const zigwinui_reactor = @import("zig_winrt");
pub const abi = zigwinui_reactor.abi;
pub const hstring = zigwinui_reactor.hstring;
pub const activation = zigwinui_reactor.activation;
pub const delegate = zigwinui_reactor.delegate;
pub const piid = zigwinui_reactor.piid;
pub const async_op = zigwinui_reactor.async_op;
pub const string_vector = zigwinui_reactor.string_vector;
pub const extras = zigwinui_reactor.extras;
pub const log = zigwinui_reactor.log;
pub const Guid = abi.Guid;
pub const HRESULT = abi.HRESULT;
pub const HSTRING = abi.HSTRING;
pub const ComPtr = abi.ComPtr;
pub const HString = hstring.HString;

pub const devtools = @import("devtools/mod.zig");
pub const element_factory = @import("winrt/element_factory.zig");
pub const selector_bridge = @import("winrt/selector_bridge.zig");
pub const collections = @import("winrt/gen_collections.zig");

pub const runtime = struct {
    pub const bootstrap = @import("runtime/bootstrap.zig");
    pub const app = @import("runtime/app.zig");
    pub const overrides = @import("runtime/overrides.zig");
    pub const resources = @import("runtime/resources.zig");
    pub const window = @import("runtime/window.zig");
    pub const window_size = @import("runtime/window_size.zig");
    pub const dispatcher = @import("runtime/dispatcher.zig");
    pub const persistence = @import("runtime/persistence.zig");
    pub const host = @import("runtime/host.zig");
    pub const window_app = @import("runtime/window_app.zig");
    pub const window_component = @import("runtime/window_component.zig");
    pub const dpi = @import("runtime/dpi.zig");
};

pub const ui = struct {
    pub const ir = @import("ui/ir.zig");
    pub const view = @import("ui/view.zig");
    pub const reconcile = @import("ui/reconcile.zig");
    pub const recording = @import("ui/recording.zig");
    pub const adapter = @import("ui/adapter.zig");
    pub const factories = @import("ui/factories.zig");
    pub const component = @import("ui/component.zig");
    pub const hooks = @import("ui/hooks.zig");
    pub const async = @import("ui/async.zig");
    pub const i18n = @import("ui/i18n.zig");
    pub const i18n_mrt = @import("ui/i18n_mrt.zig");
    pub const high_contrast = @import("ui/high_contrast.zig");
    pub const breakpoint = @import("ui/breakpoint.zig");
    pub const theme = @import("ui/theme.zig");
    pub const clipboard = @import("ui/clipboard.zig");
    pub const clipboard_data = @import("ui/clipboard_data.zig");
    pub const brush_bridge = @import("ui/brush_bridge.zig");
    pub const theme_shadow = @import("ui/theme_shadow.zig");
    pub const animated_icon = @import("ui/animated_icon.zig");
    pub const content_dialog = @import("ui/content_dialog.zig");
    pub const rich_text_inline = @import("ui/rich_text_inline.zig");
    pub const storage_pickers = @import("ui/storage_pickers.zig");
    pub const read = @import("ui/read.zig");
    pub const cell_host = @import("ui/cell_host.zig");
    pub const activity_feed_layout = @import("ui/activity_feed_layout.zig");
    pub const items_host = @import("ui/items_host.zig");
    pub const navigation = @import("ui/navigation.zig");
    pub const command = @import("ui/command.zig");
    pub const debounce = @import("ui/debounce.zig");
    pub const validation = @import("ui/validation.zig");
    pub const infinite = @import("ui/infinite.zig");
    pub const command_bar_items = @import("ui/command_bar_items.zig");
    pub const flyout_show = @import("ui/flyout_show.zig");
    pub const generated_controls = @import("ui/generated_controls.zig");
    pub const generated_viewctx_full = @import("ui/generated_viewctx_full.zig");
};

pub const host = runtime.host;
pub const window_app = runtime.window_app;
pub const window_component = runtime.window_component;

pub const WINAPPSDK_VERSION = if (@hasDecl(zigwinui_reactor, "WINAPPSDK_VERSION"))
    zigwinui_reactor.WINAPPSDK_VERSION
else
    generated.WINAPPSDK_VERSION;

test {
    _ = @import("ui/ir.zig");
    _ = @import("ui/view.zig");
    _ = @import("ui/reconcile.zig");
    _ = @import("ui/recording.zig");
    _ = @import("ui/adapter.zig");
    _ = @import("ui/scroll_viewer_zoom.zig");
    _ = @import("ui/scroll_viewer_change_view.zig");
    _ = @import("ui/scroll_view_zoom.zig");
    _ = @import("ui/list_view_scroll.zig");
    _ = @import("ui/list_view_group_headers.zig");
    _ = @import("ui/stringable_box.zig");
    _ = @import("ui/annotated_label_box.zig");
    _ = @import("ui/factories.zig");
    _ = @import("ui/component.zig");
    _ = @import("ui/hooks.zig");
    _ = @import("ui/async.zig");
    _ = @import("ui/high_contrast.zig");
    _ = @import("ui/breakpoint.zig");
    _ = @import("ui/theme.zig");
    _ = @import("ui/clipboard.zig");
    _ = @import("ui/clipboard_data.zig");
    _ = @import("ui/brush_bridge.zig");
    _ = @import("ui/theme_shadow.zig");
    _ = @import("ui/animated_icon.zig");
    _ = @import("ui/content_dialog.zig");
    _ = @import("ui/rich_text_inline.zig");
    _ = @import("ui/storage_pickers.zig");
    _ = @import("ui/rich_edit_text.zig");
    _ = @import("ui/read.zig");
    _ = @import("ui/navigation.zig");
    _ = @import("ui/command.zig");
    _ = @import("ui/debounce.zig");
    _ = @import("ui/validation.zig");
    _ = @import("ui/infinite.zig");
    _ = @import("ui/command_bar_items.zig");
    _ = @import("ui/flyout_show.zig");
    _ = @import("runtime/host.zig");
    _ = @import("runtime/dispatcher.zig");
    _ = @import("winrt/xaml_converter_test.zig");
    _ = @import("winrt/selector_bridge.zig");
    _ = @import("runtime/window.zig");
    _ = @import("runtime/window_size.zig");
    _ = @import("runtime/persistence.zig");
    _ = @import("runtime/window_app.zig");
    _ = @import("runtime/window_component.zig");
    _ = @import("runtime/dpi.zig");
    _ = @import("devtools/mcp.zig");
}

test "generated IIDs match windows-rs authoritative values" {
    const b = std.mem.asBytes(&generated.IID_IButton);
    try std.testing.expectEqual(@as(u8, 0x3d), b[0]);
    try std.testing.expectEqual(@as(u8, 0x18), b[1]);
    try std.testing.expectEqual(@as(u8, 0x6c), b[2]);
    try std.testing.expectEqual(@as(u8, 0x21), b[3]);
    try std.testing.expectEqual(@as(u8, 0x87), b[15]);

    const o = std.mem.asBytes(&generated.IID_IApplicationOverrides);
    try std.testing.expectEqual(@as(u8, 0xef), o[0]);
    try std.testing.expectEqual(@as(u8, 0x06), o[15]);

    const bd = std.mem.asBytes(&generated.IID_IBorder);
    try std.testing.expectEqual(@as(u8, 0x47), bd[0]);
    try std.testing.expectEqual(@as(u8, 0x1c), bd[3]);
    try std.testing.expectEqual(@as(u8, 0xa9), bd[15]);

    const w2 = std.mem.asBytes(&generated.IID_IWindow2);
    try std.testing.expectEqual(@as(u8, 0xa5), w2[0]);
    try std.testing.expectEqual(@as(u8, 0x5d), w2[15]);

    const xm = std.mem.asBytes(&generated.IID_IXamlMetadataProvider);
    try std.testing.expectEqual(@as(u8, 0xf0), xm[0]);
    try std.testing.expectEqual(@as(u8, 0xd7), xm[15]);

    try std.testing.expectEqualStrings("2.6.5.0", WINAPPSDK_VERSION);
    try std.testing.expectEqual(@as(usize, 6), generated.WINMD_INPUTS.len);
}

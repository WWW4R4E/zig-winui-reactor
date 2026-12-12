const std = @import("std");

const gen = @import("zig_winui").gen;

const persistence = @import("../runtime/persistence.zig");
const window_mod = @import("../runtime/window.zig");
const adapter_mod = @import("adapter.zig");
const async_mod = @import("async.zig");
const auto_scope = @import("auto_scope.zig");
const breakpoint_mod = @import("breakpoint.zig");
const command_mod = @import("command.zig");
const debounce_mod = @import("debounce.zig");
const factories = @import("factories.zig");
const Click = factories.Click;
const flyout_show = @import("flyout_show.zig");
const gen_ctrl = @import("generated_controls.zig");
const gen_viewctx = @import("generated_viewctx.zig");
const gen_viewctx_full = @import("generated_viewctx_full.zig");
pub const SemanticZoomConfig = gen_viewctx_full.SemanticZoomConfig;
pub const AnimatedIconConfig = gen_viewctx_full.AnimatedIconConfig;
pub const AnnotatedScrollBarConfig = gen_viewctx_full.AnnotatedScrollBarConfig;
pub const AppBarButtonConfig = gen_viewctx_full.AppBarButtonConfig;
pub const AppBarSeparatorConfig = gen_viewctx_full.AppBarSeparatorConfig;
pub const ToggleButtonConfig = gen_viewctx_full.ToggleButtonConfig;
pub const AppBarToggleButtonConfig = gen_viewctx_full.AppBarToggleButtonConfig;
pub const AutoSuggestBoxConfig = gen_viewctx_full.AutoSuggestBoxConfig;
pub const BitmapIconConfig = gen_viewctx_full.BitmapIconConfig;
pub const BitmapIconSourceConfig = gen_viewctx_full.BitmapIconSourceConfig;
pub const BorderConfig = gen_viewctx_full.BorderConfig;
pub const BreadcrumbBarConfig = gen_viewctx_full.BreadcrumbBarConfig;
pub const CalendarDatePickerConfig = gen_viewctx_full.CalendarDatePickerConfig;
pub const CalendarViewConfig = gen_viewctx_full.CalendarViewConfig;
pub const CanvasConfig = gen_viewctx_full.CanvasConfig;
pub const ColorPickerConfig = gen_viewctx_full.ColorPickerConfig;
pub const CommandBarConfig = gen_viewctx_full.CommandBarConfig;
pub const CommandBarFlyoutConfig = gen_viewctx_full.CommandBarFlyoutConfig;
pub const ContentDialogConfig = gen_viewctx_full.ContentDialogConfig;
pub const ContentPresenterConfig = gen_viewctx_full.ContentPresenterConfig;
pub const DatePickerConfig = gen_viewctx_full.DatePickerConfig;
pub const DropDownButtonConfig = gen_viewctx_full.DropDownButtonConfig;
pub const ExpanderConfig = gen_viewctx_full.ExpanderConfig;
pub const FlipViewConfig = gen_viewctx_full.FlipViewConfig;
pub const FlyoutConfig = gen_viewctx_full.FlyoutConfig;
pub const FontIconConfig = gen_viewctx_full.FontIconConfig;
pub const FontIconSourceConfig = gen_viewctx_full.FontIconSourceConfig;
pub const FrameConfig = gen_viewctx_full.FrameConfig;
pub const GridViewConfig = gen_viewctx_full.GridViewConfig;
pub const GridViewPanelConfig = gen_viewctx_full.GridViewPanelConfig;
pub const HyperlinkButtonConfig = gen_viewctx_full.HyperlinkButtonConfig;
pub const ImageIconConfig = gen_viewctx_full.ImageIconConfig;
pub const ImageIconSourceConfig = gen_viewctx_full.ImageIconSourceConfig;
pub const InfoBadgeConfig = gen_viewctx_full.InfoBadgeConfig;
pub const ItemsRepeaterConfig = gen_viewctx_full.ItemsRepeaterConfig;
pub const ItemsViewConfig = gen_viewctx_full.ItemsViewConfig;
pub const MapControlConfig = gen_viewctx_full.MapControlConfig;
pub const MapElementsLayerConfig = gen_viewctx_full.MapElementsLayerConfig;
pub const MapIconConfig = gen_viewctx_full.MapIconConfig;
pub const MediaPlayerElementConfig = gen_viewctx_full.MediaPlayerElementConfig;
pub const MenuBarConfig = gen_viewctx_full.MenuBarConfig;
pub const MenuBarItemConfig = gen_viewctx_full.MenuBarItemConfig;
pub const MenuFlyoutConfig = gen_viewctx_full.MenuFlyoutConfig;
pub const MenuFlyoutItemConfig = gen_viewctx_full.MenuFlyoutItemConfig;
pub const MenuFlyoutSeparatorConfig = gen_viewctx_full.MenuFlyoutSeparatorConfig;
pub const MenuFlyoutSubItemConfig = gen_viewctx_full.MenuFlyoutSubItemConfig;
pub const NavigationViewItemConfig = gen_viewctx_full.NavigationViewItemConfig;
pub const NavigationViewItemHeaderConfig = gen_viewctx_full.NavigationViewItemHeaderConfig;
pub const NumberBoxConfig = gen_viewctx_full.NumberBoxConfig;
pub const PasswordBoxConfig = gen_viewctx_full.PasswordBoxConfig;
pub const PathIconConfig = gen_viewctx_full.PathIconConfig;
pub const PersonPictureConfig = gen_viewctx_full.PersonPictureConfig;
pub const PipsPagerConfig = gen_viewctx_full.PipsPagerConfig;
pub const PivotConfig = gen_viewctx_full.PivotConfig;
pub const PopupConfig = gen_viewctx_full.PopupConfig;
pub const RepeatButtonConfig = gen_viewctx_full.RepeatButtonConfig;
pub const ScrollBarConfig = gen_viewctx_full.ScrollBarConfig;
pub const ProgressBarConfig = gen_viewctx_full.ProgressBarConfig;
pub const ProgressRingConfig = gen_viewctx_full.ProgressRingConfig;
pub const RadioButtonsConfig = gen_viewctx_full.RadioButtonsConfig;
pub const RadioMenuFlyoutItemConfig = gen_viewctx_full.RadioMenuFlyoutItemConfig;
pub const RatingControlConfig = gen_viewctx_full.RatingControlConfig;
pub const RelativePanelConfig = gen_viewctx_full.RelativePanelConfig;
pub const RichEditBoxConfig = gen_viewctx_full.RichEditBoxConfig;
pub const RichTextBlockConfig = gen_viewctx_full.RichTextBlockConfig;
pub const RichTextBlockOverflowConfig = gen_viewctx_full.RichTextBlockOverflowConfig;
pub const ScrollViewConfig = gen_viewctx_full.ScrollViewConfig;
pub const SelectorBarConfig = gen_viewctx_full.SelectorBarConfig;
pub const SelectorBarItemConfig = gen_viewctx_full.SelectorBarItemConfig;
pub const SplitButtonConfig = gen_viewctx_full.SplitButtonConfig;
pub const SplitMenuFlyoutItemConfig = gen_viewctx_full.SplitMenuFlyoutItemConfig;
pub const SplitViewConfig = gen_viewctx_full.SplitViewConfig;
pub const StackPanelConfig = gen_viewctx_full.StackPanelConfig;
pub const SwipeControlConfig = gen_viewctx_full.SwipeControlConfig;
pub const SwipeItemConfig = gen_viewctx_full.SwipeItemConfig;
pub const SwipeItemsConfig = gen_viewctx_full.SwipeItemsConfig;
pub const SymbolIconConfig = gen_viewctx_full.SymbolIconConfig;
pub const SystemBackdropElementConfig = gen_viewctx_full.SystemBackdropElementConfig;
pub const TabViewConfig = gen_viewctx_full.TabViewConfig;
pub const TeachingTipConfig = gen_viewctx_full.TeachingTipConfig;
pub const TimePickerConfig = gen_viewctx_full.TimePickerConfig;
pub const ToggleMenuFlyoutItemConfig = gen_viewctx_full.ToggleMenuFlyoutItemConfig;
pub const ToggleSplitButtonConfig = gen_viewctx_full.ToggleSplitButtonConfig;
pub const TreeViewConfig = gen_viewctx_full.TreeViewConfig;
pub const VariableSizedWrapGridConfig = gen_viewctx_full.VariableSizedWrapGridConfig;
pub const ViewboxConfig = gen_viewctx_full.ViewboxConfig;
pub const WebView2Config = gen_viewctx_full.WebView2Config;
pub const KeyboardAcceleratorConfig = gen_viewctx_full.KeyboardAcceleratorConfig;
pub const XamlUICommandConfig = gen_viewctx_full.XamlUICommandConfig;
pub const StandardUICommandConfig = gen_viewctx_full.StandardUICommandConfig;
pub const AcrylicBrushConfig = gen_viewctx_full.AcrylicBrushConfig;
pub const GeometryGroupConfig = gen_viewctx_full.GeometryGroupConfig;
pub const EllipseConfig = gen_viewctx_full.EllipseConfig;
pub const LineConfig = gen_viewctx_full.LineConfig;
pub const PathConfig = gen_viewctx_full.PathConfig;
pub const PolygonConfig = gen_viewctx_full.PolygonConfig;
pub const PolylineConfig = gen_viewctx_full.PolylineConfig;
pub const RectangleConfig = gen_viewctx_full.RectangleConfig;
const generated = @import("generated_controls.zig");
const gen_controls = generated;
const high_contrast_mod = @import("high_contrast.zig");
const hooks_mod = @import("hooks.zig");
const i18n_mod = @import("i18n.zig");
const infinite_mod = @import("infinite.zig");
const instance_mod = @import("component_instance.zig");
const ir = @import("ir.zig");
pub const AnnotatedScrollBarLabelSpec = ir.AnnotatedScrollBarLabelSpec;
const MutationAdapter = ir.MutationAdapter;
const navigation_mod = @import("navigation.zig");
const read_mod = @import("read.zig");
const read_text_capacity = read_mod.TEXT_CAPACITY;
const reconcile_mod = @import("reconcile.zig");
const suppress_mod = @import("suppress.zig");
const theme_mod = @import("theme.zig");
const thread_pool = @import("thread_pool.zig");
const validation_mod = @import("validation.zig");
const view_mod = @import("view.zig");
const SwipeItemsSpec = view_mod.SwipeItemsSpec;
const GradientStopSpec = view_mod.GradientStopSpec;
pub const ToolTipAttach = view_mod.ToolTipAttach;
pub const ShadowAttach = view_mod.ShadowAttach;
pub const ToolTipPlacement = view_mod.ToolTipPlacement;
pub const RichInlineSpec = view_mod.RichInlineSpec;
pub const RichParagraphSpec = view_mod.RichParagraphSpec;
pub const RichRunSpec = view_mod.RichRunSpec;
pub const RichLinkSpec = view_mod.RichLinkSpec;
pub const RichInlineImageSpec = view_mod.RichInlineImageSpec;
const View = view_mod.View;
const Key = view_mod.Key;
const EventRole = view_mod.EventRole;
const Action = view_mod.Action;

pub const MenuBarWithConfig = struct {
    items: []const view_mod.MenuItemSpec = &.{},
};

pub const DRAIN_BUDGET: usize = 64;

pub const TitleBarConfig = struct {
    title: []const u8 = "",
    subtitle: []const u8 = "",
    back_button_visible: ?bool = null,
    back_button_enabled: ?bool = null,
    pane_toggle_visible: ?bool = null,
    pane_toggle_action: ?Action = null,
    height_option: ?window_mod.Window.TitleBarHeight = null,
    auto_refresh_drag_regions: ?bool = null,
    navigation: ?ir.NavChrome = null,
    content: ?View = null,
    left_header: ?View = null,
    right_header: ?View = null,
    icon_uri: ?[]const u8 = null,
    icon: ?View = null,
};
comptime {
    std.debug.assert(@backingInt(generated.NavigationViewPaneDisplayMode.left) == gen.NavigationViewPaneDisplayMode.Left);
    std.debug.assert(@backingInt(generated.NavigationViewBackButtonVisible.collapsed) == gen.NavigationViewBackButtonVisible.Collapsed);
    std.debug.assert(@backingInt(generated.NavigationViewSelectionFollowsFocus.enabled) == gen.NavigationViewSelectionFollowsFocus.Enabled);
}

pub const NavigationViewConfig = struct {
    items: []const View.NavItem = &.{},
    footer_items: []const View.NavItem = &.{},
    content: ?View = null,
    selected: i32 = 0,
    on_item_invoked: ?Click = null,
    on_selection_changed: ?Action = null,
    navigation: ?ir.NavChrome = null,
    is_pane_open: ?bool = null,
    is_settings_visible: ?bool = null,
    is_pane_toggle_button_visible: ?bool = null,
    pane_display_mode: ?generated.NavigationViewPaneDisplayMode = null,
    is_back_button_visible: ?generated.NavigationViewBackButtonVisible = null,
    is_back_enabled: ?bool = null,
    pane_title: ?[]const u8 = null,
    open_pane_length: ?f64 = null,
    compact_pane_length: ?f64 = null,
    compact_mode_threshold: ?f64 = null,
    expanded_mode_threshold: ?f64 = null,
    selection_follows_focus: ?generated.NavigationViewSelectionFollowsFocus = null,
    always_show_header: ?bool = null,
    is_tab_stop: ?bool = null,
    pane_footer: ?View = null,
    header: ?View = null,
    pane_header: ?View = null,
    pane_custom_content: ?View = null,
    auto_suggest_box: ?View = null,
    content_overlay: ?View = null,
};

pub fn Sender(comptime Msg: type) type {
    return struct {
        host: *anyopaque,
        push: *const fn (host: *anyopaque, msg: Msg) void,
        refresh: ?*const fn (host: *anyopaque) void = null,
        instance_id: instance_mod.InstanceId = 0,
        generation: instance_mod.Generation = 0,
        scope: u64 = 0,

        pub fn requestRefresh(self: Sender(Msg)) void {
            if (self.refresh) |r| r(self.host);
        }
    };
}

pub fn CallbackSlot(comptime Msg: type) type {
    return struct {
        const Self = @This();
        sender: Sender(Msg),
        msg: Msg,
        instance_id: instance_mod.InstanceId,
        generation: instance_mod.Generation,
        scope: u64,
        declared_frame: usize = 0,

        pub fn create(allocator: std.mem.Allocator, sender: Sender(Msg), msg: Msg) !*Self {
            const p = try allocator.create(Self);
            p.* = .{
                .sender = sender,
                .msg = msg,
                .instance_id = sender.instance_id,
                .generation = sender.generation,
                .scope = sender.scope,
            };
            return p;
        }

        pub fn thunk(ctx: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) u32 {
            const s: *Self = @ptrCast(@alignCast(ctx));
            s.sender.push(s.sender.host, s.msg);
            return 0;
        }
    };
}

pub fn SlotMap(comptime Msg: type) type {
    return std.StringHashMap(*CallbackSlot(Msg));
}

pub const PayloadSink = struct {
    host: *anyopaque,
    allocator: std.mem.Allocator,
};

pub const PayloadSlotKind = enum {
    sender,
    args,
    key_args,
};

pub fn PayloadSlot(comptime Msg: type) type {
    return struct {
        const Self = @This();

        sender: Sender(Msg),
        allocator: std.mem.Allocator,
        instance_id: instance_mod.InstanceId,
        generation: instance_mod.Generation,
        scope: u64,
        kind: PayloadSlotKind = .sender,
        fill: ?*const fn (sink: PayloadSink, sender: ?*anyopaque) Msg = null,
        fill_args: ?*const fn (sink: PayloadSink, sender: ?*anyopaque, args: ?*anyopaque) Msg = null,

        pub fn create(
            allocator: std.mem.Allocator,
            sender: Sender(Msg),
            fill: *const fn (PayloadSink, ?*anyopaque) Msg,
        ) !*Self {
            const p = try allocator.create(Self);
            p.* = .{
                .sender = sender,
                .allocator = allocator,
                .instance_id = sender.instance_id,
                .generation = sender.generation,
                .scope = sender.scope,
                .kind = .sender,
                .fill = fill,
            };
            return p;
        }

        pub fn createArgs(
            allocator: std.mem.Allocator,
            sender: Sender(Msg),
            fill_args: *const fn (PayloadSink, ?*anyopaque, ?*anyopaque) Msg,
        ) !*Self {
            const p = try allocator.create(Self);
            p.* = .{
                .sender = sender,
                .allocator = allocator,
                .instance_id = sender.instance_id,
                .generation = sender.generation,
                .scope = sender.scope,
                .kind = .args,
                .fill_args = fill_args,
            };
            return p;
        }

        pub fn createKeyArgs(
            allocator: std.mem.Allocator,
            sender: Sender(Msg),
            fill: *const fn (PayloadSink, ?*anyopaque) Msg,
        ) !*Self {
            const p = try allocator.create(Self);
            p.* = .{
                .sender = sender,
                .allocator = allocator,
                .instance_id = sender.instance_id,
                .generation = sender.generation,
                .scope = sender.scope,
                .kind = .key_args,
                .fill = fill,
            };
            return p;
        }

        pub fn thunk(ctx: *anyopaque, sender: ?*anyopaque, args: ?*anyopaque) callconv(.winapi) u32 {
            const s: *Self = @ptrCast(@alignCast(ctx));
            const sink = PayloadSink{ .host = s.sender.host, .allocator = s.allocator };
            const msg = switch (s.kind) {
                .sender => if (s.fill) |f| f(sink, sender) else return 0,
                .args => if (s.fill_args) |f| f(sink, sender, args) else return 0,
                .key_args => if (s.fill) |f| f(sink, args) else return 0,
            };
            s.sender.push(s.sender.host, msg);
            return 0;
        }
    };
}

pub fn PayloadMap(comptime Msg: type) type {
    return std.StringHashMap(*PayloadSlot(Msg));
}

pub const KeySlot = PayloadSlot;

pub fn KeySlotMap(comptime Msg: type) type {
    return PayloadMap(Msg);
}

const FocusTrapSlot = struct {
    const Self = @This();

    scope: *hooks_mod.FocusScope,
    vctx: *anyopaque,
    advance: *const fn (*anyopaque, *hooks_mod.FocusScope) void,

    fn thunk(ctx: *anyopaque, _: ?*anyopaque, args: ?*anyopaque) callconv(.winapi) u32 {
        const s: *Self = @ptrCast(@alignCast(ctx));
        const key = read_mod.keyOf(args);
        if (s.scope.handleKey(key)) s.advance(s.vctx, s.scope);
        return 0;
    }
};

fn PersistCell(comptime T: type) type {
    return struct {
        value: T,
        last_input: T,
    };
}

fn erasedCommandBody(comptime T: type, comptime body: *const fn (*T, u64) anyerror!void) *const fn (*anyopaque, u64) anyerror!void {
    const E = struct {
        fn f(raw: *anyopaque, generation: u64) anyerror!void {
            return body(@ptrCast(@alignCast(raw)), generation);
        }
    };
    return &E.f;
}

fn erasedCanExecute(comptime T: type, comptime can: *const fn (*T) bool) *const fn (*anyopaque) bool {
    const E = struct {
        fn f(raw: *anyopaque) bool {
            return can(@ptrCast(@alignCast(raw)));
        }
    };
    return &E.f;
}

pub const NavSlotKind = enum {
    back,
    pane_toggle,
    tag,
    tag_from_args,
};

pub fn NavSlot(comptime Msg: type) type {
    return struct {
        const Self = @This();
        sender: Sender(Msg),
        allocator: std.mem.Allocator,
        instance_id: instance_mod.InstanceId,
        generation: instance_mod.Generation,
        scope: u64,
        action_kind: NavSlotKind,
        chrome: ir.NavChrome,
        tag: []const u8 = "",
        tag_reader: ?*const fn (sink: PayloadSink, sender: ?*anyopaque, args: ?*anyopaque) read_mod.Text = null,

        pub fn create(allocator: std.mem.Allocator, sender: Sender(Msg), action_kind: NavSlotKind, chrome: ir.NavChrome, tag: []const u8) !*Self {
            const p = try allocator.create(Self);
            p.* = .{
                .sender = sender,
                .allocator = allocator,
                .instance_id = sender.instance_id,
                .generation = sender.generation,
                .scope = sender.scope,
                .action_kind = action_kind,
                .chrome = chrome,
                .tag = tag,
            };
            return p;
        }

        pub fn thunk(ctx: *anyopaque, sender: ?*anyopaque, args: ?*anyopaque) callconv(.winapi) u32 {
            const s: *Self = @ptrCast(@alignCast(ctx));
            const changed = switch (s.action_kind) {
                .back => s.chrome.go_back(s.chrome.ctx),
                .pane_toggle => if (s.chrome.toggle_pane) |toggle| toggle(s.chrome.ctx) else false,
                .tag => if (s.chrome.navigate_tag) |nav_tag| nav_tag(s.chrome.ctx, s.tag) else false,
                .tag_from_args => blk: {
                    const reader = s.tag_reader orelse break :blk false;
                    const nav_tag = s.chrome.navigate_tag orelse break :blk false;
                    const sink = PayloadSink{ .host = s.sender.host, .allocator = s.allocator };
                    const snapshot = reader(sink, sender, args);
                    const tag = snapshot.slice();
                    if (tag.len == 0) break :blk false;
                    break :blk nav_tag(s.chrome.ctx, tag);
                },
            };
            if (changed) s.sender.requestRefresh();
            return 0;
        }
    };
}

pub fn NavSlotMap(comptime Msg: type) type {
    return std.StringHashMap(*NavSlot(Msg));
}

const ImageCommandRequest = struct {
    ref: *ir.RefSlot,
    action: ir.ImageCommand,
};

pub fn ViewCtx(comptime Msg: type) type {
    return struct {
        const Self = @This();

        const gen_viewctx_glue = @import("generated_viewctx_glue.zig");
        pub fn animatedIcon(self: *Self, cfg: AnimatedIconConfig) View {
            return gen_viewctx_glue.animatedIcon(self, cfg);
        }
        pub fn annotatedScrollBar(self: *Self, cfg: AnnotatedScrollBarConfig) View {
            return gen_viewctx_glue.annotatedScrollBar(self, cfg);
        }
        pub fn appBarButton(self: *Self, content: View, cfg: AppBarButtonConfig) View {
            return gen_viewctx_glue.appBarButton(self, content, cfg);
        }
        pub fn appBarSeparator(self: *Self, cfg: AppBarSeparatorConfig) View {
            return gen_viewctx_glue.appBarSeparator(self, cfg);
        }
        pub fn toggleButton(self: *Self, content: View, cfg: ToggleButtonConfig) View {
            return gen_viewctx_glue.toggleButton(self, content, cfg);
        }
        pub fn appBarToggleButton(self: *Self, content: View, cfg: AppBarToggleButtonConfig) View {
            return gen_viewctx_glue.appBarToggleButton(self, content, cfg);
        }
        pub fn autoSuggestBox(self: *Self, cfg: AutoSuggestBoxConfig) View {
            return gen_viewctx_glue.autoSuggestBox(self, cfg);
        }
        pub fn bitmapIcon(self: *Self, cfg: BitmapIconConfig) View {
            return gen_viewctx_glue.bitmapIcon(self, cfg);
        }
        pub fn bitmapIconSource(self: *Self, cfg: BitmapIconSourceConfig) View {
            return gen_viewctx_glue.bitmapIconSource(self, cfg);
        }
        pub fn border(self: *Self, content: View, cfg: BorderConfig) View {
            return gen_viewctx_glue.border(self, content, cfg);
        }
        pub fn breadcrumbBar(self: *Self, cfg: BreadcrumbBarConfig) View {
            return gen_viewctx_glue.breadcrumbBar(self, cfg);
        }
        pub fn calendarDatePicker(self: *Self, cfg: CalendarDatePickerConfig) View {
            var c = cfg;
            if (c.language == null) c.language = self.dateTimeLanguage();
            if (c.calendar_identifier == null) c.calendar_identifier = "GregorianCalendar";
            return gen_viewctx_glue.calendarDatePicker(self, c);
        }
        pub fn calendarView(self: *Self, cfg: CalendarViewConfig) View {
            var c = cfg;
            if (c.language == null) c.language = self.dateTimeLanguage();
            return gen_viewctx_glue.calendarView(self, c);
        }
        pub fn canvas(self: *Self, children: anytype, cfg: CanvasConfig) View {
            return gen_viewctx_glue.canvas(self, children, cfg);
        }
        pub fn colorPicker(self: *Self, cfg: ColorPickerConfig) View {
            return gen_viewctx_glue.colorPicker(self, cfg);
        }
        pub fn commandBar(self: *Self, cfg: CommandBarConfig) View {
            return gen_viewctx_glue.commandBar(self, cfg);
        }
        pub fn commandBarFlyout(self: *Self, cfg: CommandBarFlyoutConfig) View {
            return gen_viewctx_glue.commandBarFlyout(self, cfg);
        }
        pub fn contentDialog(self: *Self, content: View, cfg: ContentDialogConfig) View {
            return gen_viewctx_glue.contentDialog(self, content, cfg);
        }
        pub fn contentPresenter(self: *Self, content: View, cfg: ContentPresenterConfig) View {
            return gen_viewctx_glue.contentPresenter(self, content, cfg);
        }
        pub fn datePicker(self: *Self, cfg: DatePickerConfig) View {
            var c = cfg;
            if (c.language == null) c.language = self.dateTimeLanguage();
            if (c.calendar_identifier == null) c.calendar_identifier = "GregorianCalendar";
            return gen_viewctx_glue.datePicker(self, c);
        }
        pub fn dropDownButton(self: *Self, content: View, child_flyout: View, cfg: DropDownButtonConfig) View {
            return gen_viewctx_glue.dropDownButton(self, content, child_flyout, cfg);
        }
        pub fn expander(self: *Self, header: View, content: View, cfg: ExpanderConfig) View {
            return gen_viewctx_glue.expander(self, header, content, cfg);
        }
        pub fn flipView(self: *Self, cfg: FlipViewConfig) View {
            return gen_viewctx_glue.flipView(self, cfg);
        }
        pub fn flyout(self: *Self, content: View, cfg: FlyoutConfig) View {
            return gen_viewctx_glue.flyout(self, content, cfg);
        }
        pub fn fontIcon(self: *Self, cfg: FontIconConfig) View {
            return gen_viewctx_glue.fontIcon(self, cfg);
        }
        pub fn fontIconSource(self: *Self, cfg: FontIconSourceConfig) View {
            return gen_viewctx_glue.fontIconSource(self, cfg);
        }
        pub fn frame(self: *Self, content: View, cfg: FrameConfig) View {
            return gen_viewctx_glue.frame(self, content, cfg);
        }
        pub fn gridView(self: *Self, cfg: GridViewConfig) View {
            return gen_viewctx_glue.gridView(self, cfg);
        }
        pub fn gridViewPanel(self: *Self, children: anytype, cfg: GridViewPanelConfig) View {
            return gen_viewctx_glue.gridViewPanel(self, children, cfg);
        }
        pub fn hyperlinkButton(self: *Self, content: View, cfg: HyperlinkButtonConfig) View {
            return gen_viewctx_glue.hyperlinkButton(self, content, cfg);
        }
        pub fn imageIcon(self: *Self, cfg: ImageIconConfig) View {
            return gen_viewctx_glue.imageIcon(self, cfg);
        }
        pub fn imageIconSource(self: *Self, cfg: ImageIconSourceConfig) View {
            return gen_viewctx_glue.imageIconSource(self, cfg);
        }
        pub fn infoBadge(self: *Self, content: View, cfg: InfoBadgeConfig) View {
            return gen_viewctx_glue.infoBadge(self, content, cfg);
        }
        pub fn itemsRepeater(self: *Self, cfg: ItemsRepeaterConfig) View {
            return gen_viewctx_glue.itemsRepeater(self, cfg);
        }
        pub fn itemsView(self: *Self, cfg: ItemsViewConfig) View {
            return gen_viewctx_glue.itemsView(self, cfg);
        }
        pub fn mapControl(self: *Self, cfg: MapControlConfig) View {
            return gen_viewctx_glue.mapControl(self, cfg);
        }
        pub fn mapElementsLayer(self: *Self, cfg: MapElementsLayerConfig) View {
            return gen_viewctx_glue.mapElementsLayer(self, cfg);
        }
        pub fn mapIcon(self: *Self, cfg: MapIconConfig) View {
            return gen_viewctx_glue.mapIcon(self, cfg);
        }
        pub fn mediaPlayerElement(self: *Self, cfg: MediaPlayerElementConfig) View {
            return gen_viewctx_glue.mediaPlayerElement(self, cfg);
        }
        pub fn menuBar(self: *Self, cfg: MenuBarConfig) View {
            return gen_viewctx_glue.menuBar(self, cfg);
        }
        pub fn menuBarItem(self: *Self, cfg: MenuBarItemConfig) View {
            return gen_viewctx_glue.menuBarItem(self, cfg);
        }
        pub fn menuFlyout(self: *Self, cfg: MenuFlyoutConfig) View {
            return gen_viewctx_glue.menuFlyout(self, cfg);
        }
        pub fn menuFlyoutItem(self: *Self, cfg: MenuFlyoutItemConfig) View {
            return gen_viewctx_glue.menuFlyoutItem(self, cfg);
        }
        pub fn menuFlyoutSeparator(self: *Self, cfg: MenuFlyoutSeparatorConfig) View {
            return gen_viewctx_glue.menuFlyoutSeparator(self, cfg);
        }
        pub fn menuFlyoutSubItem(self: *Self, cfg: MenuFlyoutSubItemConfig) View {
            return gen_viewctx_glue.menuFlyoutSubItem(self, cfg);
        }
        pub fn navigationViewItem(self: *Self, cfg: NavigationViewItemConfig) View {
            return gen_viewctx_glue.navigationViewItem(self, cfg);
        }
        pub fn navigationViewItemHeader(self: *Self, cfg: NavigationViewItemHeaderConfig) View {
            return gen_viewctx_glue.navigationViewItemHeader(self, cfg);
        }
        pub fn numberBox(self: *Self, cfg: NumberBoxConfig) View {
            return gen_viewctx_glue.numberBox(self, cfg);
        }
        pub fn passwordBox(self: *Self, cfg: PasswordBoxConfig) View {
            return gen_viewctx_glue.passwordBox(self, cfg);
        }
        pub fn pathIcon(self: *Self, cfg: PathIconConfig) View {
            return gen_viewctx_glue.pathIcon(self, cfg);
        }
        pub fn personPicture(self: *Self, cfg: PersonPictureConfig) View {
            return gen_viewctx_glue.personPicture(self, cfg);
        }
        pub fn pipsPager(self: *Self, cfg: PipsPagerConfig) View {
            return gen_viewctx_glue.pipsPager(self, cfg);
        }
        pub fn pivot(self: *Self, cfg: PivotConfig) View {
            return gen_viewctx_glue.pivot(self, cfg);
        }
        pub fn popup(self: *Self, content: View, cfg: PopupConfig) View {
            return gen_viewctx_glue.popup(self, content, cfg);
        }
        pub fn repeatButton(self: *Self, content: View, cfg: RepeatButtonConfig) View {
            return gen_viewctx_glue.repeatButton(self, content, cfg);
        }
        pub fn scrollBar(self: *Self, cfg: ScrollBarConfig) View {
            return gen_viewctx_glue.scrollBar(self, cfg);
        }
        pub fn progressBar(self: *Self, cfg: ProgressBarConfig) View {
            return gen_viewctx_glue.progressBar(self, cfg);
        }
        pub fn progressRing(self: *Self, cfg: ProgressRingConfig) View {
            return gen_viewctx_glue.progressRing(self, cfg);
        }
        pub fn radioButtons(self: *Self, cfg: RadioButtonsConfig) View {
            return gen_viewctx_glue.radioButtons(self, cfg);
        }
        pub fn radioMenuFlyoutItem(self: *Self, cfg: RadioMenuFlyoutItemConfig) View {
            return gen_viewctx_glue.radioMenuFlyoutItem(self, cfg);
        }
        pub fn ratingControl(self: *Self, cfg: RatingControlConfig) View {
            return gen_viewctx_glue.ratingControl(self, cfg);
        }
        pub fn relativePanel(self: *Self, children: anytype, cfg: RelativePanelConfig) View {
            return gen_viewctx_glue.relativePanel(self, children, cfg);
        }
        pub fn richEditBox(self: *Self, cfg: RichEditBoxConfig) View {
            return gen_viewctx_glue.richEditBox(self, cfg);
        }
        pub fn richTextBlock(self: *Self, cfg: RichTextBlockConfig) View {
            return gen_viewctx_glue.richTextBlock(self, cfg);
        }
        pub fn richTextBlockOverflow(self: *Self, cfg: RichTextBlockOverflowConfig) View {
            return gen_viewctx_glue.richTextBlockOverflow(self, cfg);
        }
        pub fn scrollView(self: *Self, content: View, cfg: ScrollViewConfig) View {
            return gen_viewctx_glue.scrollView(self, content, cfg);
        }
        pub fn selectorBar(self: *Self, cfg: SelectorBarConfig) View {
            return gen_viewctx_glue.selectorBar(self, cfg);
        }
        pub fn selectorBarItem(self: *Self, icon: View, cfg: SelectorBarItemConfig) View {
            return gen_viewctx_glue.selectorBarItem(self, icon, cfg);
        }
        pub fn splitButton(self: *Self, content: View, child_flyout: View, cfg: SplitButtonConfig) View {
            return gen_viewctx_glue.splitButton(self, content, child_flyout, cfg);
        }
        pub fn splitMenuFlyoutItem(self: *Self, cfg: SplitMenuFlyoutItemConfig) View {
            return gen_viewctx_glue.splitMenuFlyoutItem(self, cfg);
        }
        pub fn splitView(self: *Self, pane: View, content: View, cfg: SplitViewConfig) View {
            return gen_viewctx_glue.splitView(self, pane, content, cfg);
        }
        pub fn stackPanel(self: *Self, children: anytype, cfg: StackPanelConfig) View {
            return gen_viewctx_glue.stackPanel(self, children, cfg);
        }
        pub fn swipeControl(self: *Self, content: View, cfg: SwipeControlConfig) View {
            return gen_viewctx_glue.swipeControl(self, content, cfg);
        }
        pub fn swipeItem(self: *Self, cfg: SwipeItemConfig) View {
            return gen_viewctx_glue.swipeItem(self, cfg);
        }
        pub fn swipeItems(self: *Self, cfg: SwipeItemsConfig) View {
            return gen_viewctx_glue.swipeItems(self, cfg);
        }
        pub fn symbolIcon(self: *Self, cfg: SymbolIconConfig) View {
            return gen_viewctx_glue.symbolIcon(self, cfg);
        }
        pub fn systemBackdropElement(self: *Self, cfg: SystemBackdropElementConfig) View {
            return gen_viewctx_glue.systemBackdropElement(self, cfg);
        }
        pub fn tabView(self: *Self, cfg: TabViewConfig) View {
            return gen_viewctx_glue.tabView(self, cfg);
        }
        pub fn teachingTip(self: *Self, content: View, hero_content: View, cfg: TeachingTipConfig) View {
            return gen_viewctx_glue.teachingTip(self, content, hero_content, cfg);
        }
        pub fn timePicker(self: *Self, cfg: TimePickerConfig) View {
            var c = cfg;
            if (c.language == null) c.language = self.dateTimeLanguage();
            return gen_viewctx_glue.timePicker(self, c);
        }
        pub fn toggleMenuFlyoutItem(self: *Self, cfg: ToggleMenuFlyoutItemConfig) View {
            return gen_viewctx_glue.toggleMenuFlyoutItem(self, cfg);
        }
        pub fn toggleSplitButton(self: *Self, content: View, child_flyout: View, cfg: ToggleSplitButtonConfig) View {
            return gen_viewctx_glue.toggleSplitButton(self, content, child_flyout, cfg);
        }
        pub fn treeView(self: *Self, cfg: TreeViewConfig) View {
            return gen_viewctx_glue.treeView(self, cfg);
        }
        pub fn variableSizedWrapGrid(self: *Self, children: anytype, cfg: VariableSizedWrapGridConfig) View {
            return gen_viewctx_glue.variableSizedWrapGrid(self, children, cfg);
        }
        pub fn viewbox(self: *Self, content: View, cfg: ViewboxConfig) View {
            return gen_viewctx_glue.viewbox(self, content, cfg);
        }
        pub fn webView2(self: *Self, cfg: WebView2Config) View {
            return gen_viewctx_glue.webView2(self, cfg);
        }
        pub fn keyboardAccelerator(self: *Self, cfg: KeyboardAcceleratorConfig) View {
            return gen_viewctx_glue.keyboardAccelerator(self, cfg);
        }
        pub fn xamlUICommand(self: *Self, cfg: XamlUICommandConfig) View {
            return gen_viewctx_glue.xamlUICommand(self, cfg);
        }
        pub fn standardUICommand(self: *Self, cfg: StandardUICommandConfig) View {
            return gen_viewctx_glue.standardUICommand(self, cfg);
        }
        pub fn acrylicBrush(self: *Self, cfg: AcrylicBrushConfig) View {
            return gen_viewctx_glue.acrylicBrush(self, cfg);
        }
        pub fn geometryGroup(self: *Self, cfg: GeometryGroupConfig) View {
            return gen_viewctx_glue.geometryGroup(self, cfg);
        }
        pub fn ellipse(self: *Self, cfg: EllipseConfig) View {
            return gen_viewctx_glue.ellipse(self, cfg);
        }
        pub fn line(self: *Self, cfg: LineConfig) View {
            return gen_viewctx_glue.line(self, cfg);
        }
        pub fn path(self: *Self, cfg: PathConfig) View {
            return gen_viewctx_glue.path(self, cfg);
        }
        pub fn polygon(self: *Self, cfg: PolygonConfig) View {
            return gen_viewctx_glue.polygon(self, cfg);
        }
        pub fn polyline(self: *Self, cfg: PolylineConfig) View {
            return gen_viewctx_glue.polyline(self, cfg);
        }
        pub fn rectangle(self: *Self, cfg: RectangleConfig) View {
            return gen_viewctx_glue.rectangle(self, cfg);
        }
        pub fn openTeachingTipOnLoaded(self: *Self) Action {
            _ = self;
            const handler_ref = adapter_mod.teachingTipOpenOnLoadedRef();
            return .{ .ctx = handler_ref.ctx, .invoke = handler_ref.invoke };
        }

        pub fn setElementSoundState(self: *Self, state: i32) void {
            adapter_mod.setElementSoundState(self.allocator, state) catch {};
        }
        pub fn elementSoundState(self: *Self) i32 {
            return adapter_mod.elementSoundState(self.allocator) catch gen.ElementSoundPlayerState.Auto;
        }
        pub fn setElementSoundSpatialAudioMode(self: *Self, mode: i32) void {
            adapter_mod.setElementSoundSpatialAudioMode(self.allocator, mode) catch {};
        }
        pub fn elementSoundSpatialAudioMode(self: *Self) i32 {
            return adapter_mod.elementSoundSpatialAudioMode(self.allocator) catch gen.ElementSpatialAudioMode.Auto;
        }
        pub fn playElementSound(self: *Self, kind: i32) void {
            adapter_mod.playElementSound(self.allocator, kind) catch {};
        }

        pub fn appBarButtonWithFlyout(self: *Self, content: View, flyout_view: View, cfg: AppBarButtonConfig) View {
            var v = self.appBarButton(content, cfg);
            if (v != .generated or v.generated.children.len == 0) return v;
            const kids = self.aa().alloc(view_mod.GeneratedChild, 2) catch return v;
            kids[0] = .{ .slot = 0, .view = v.generated.children[0].view };
            kids[1] = .{ .slot = 1, .view = self.child(flyout_view) };
            v.generated.children = kids;
            return v;
        }

        pub fn menuBarWith(self: *Self, cfg: MenuBarWithConfig) View {
            const a = self.aa();
            var specs: []ir.MenuItemSpec = &.{};
            if (cfg.items.len != 0) {
                specs = a.alloc(ir.MenuItemSpec, cfg.items.len) catch &.{};
                for (cfg.items, 0..) |it, i| specs[i] = view_mod.toIRMenuItem(a, it);
            }
            const props = [_]ir.GeneratedProp{.{
                .slot = gen_ctrl.Prop.menu_bar.items,
                .value = .{ .menu_items = specs },
            }};
            return self.generatedNode(null, gen_ctrl.Desc.menu_bar, &props, &.{});
        }

        pub const command_prop_slot: usize = 5;

        pub const icon_prop_slot: usize = 6;

        pub fn command(self: *Self, key: Key, msg: Msg, label: []const u8) view_mod.CommandSpec {
            return .{ .label = label, .on_execute = self.bind(key, .primary, msg) };
        }

        pub fn commandSpec(
            self: *Self,
            label: []const u8,
            description: []const u8,
            icon: view_mod.NavIconSpec,
            accelerators: []const view_mod.KeyboardAcceleratorData,
            on_execute: Action,
        ) view_mod.CommandSpec {
            _ = self;
            return .{
                .label = label,
                .description = description,
                .icon = icon,
                .accelerators = accelerators,
                .on_execute = on_execute,
            };
        }

        pub fn commandExecutePayload(
            self: *Self,
            key: Key,
            comptime make: *const fn (read_mod.CommandSnapshot) Msg,
        ) Action {
            const S = struct {
                fn fill(_: PayloadSink, sender: ?*anyopaque) Msg {
                    return make(read_mod.commandExecuteOf(sender));
                }
            };
            return self.payload(key, S.fill);
        }

        pub fn appBarButtonWithCommand(
            self: *Self,
            content: View,
            cfg: AppBarButtonConfig,
            spec: view_mod.CommandSpec,
        ) View {
            var out = self.appBarButton(content, cfg);
            switch (out) {
                .generated => |*g| {
                    const props = self.aa().alloc(ir.GeneratedProp, g.props.len + 1) catch return out;
                    @memcpy(props[0..g.props.len], g.props);
                    props[g.props.len] = .{
                        .slot = command_prop_slot,
                        .value = .{ .command_object = view_mod.toIRCommand(self.aa(), spec) },
                    };
                    g.props = props;
                },
                else => {},
            }
            return out;
        }

        pub fn appBarButtonWithIcon(
            self: *Self,
            content: View,
            cfg: AppBarButtonConfig,
            icon: view_mod.NavIconSpec,
        ) View {
            var out = self.appBarButton(content, cfg);
            switch (out) {
                .generated => |*g| {
                    const props = self.aa().alloc(ir.GeneratedProp, g.props.len + 1) catch return out;
                    @memcpy(props[0..g.props.len], g.props);
                    props[g.props.len] = .{
                        .slot = icon_prop_slot,
                        .value = .{ .icon_element = icon },
                    };
                    g.props = props;
                },
                else => {},
            }
            return out;
        }

        fn withNavTabs(v: View, slot: usize, tabs: []const view_mod.NavItemSpec, a: std.mem.Allocator) View {
            var out = v;
            switch (out) {
                .generated => |*g| {
                    const p = a.alloc(ir.GeneratedProp, g.props.len) catch return out;
                    const owned = a.dupe(view_mod.NavItemSpec, tabs) catch return out;
                    for (g.props, 0..) |prop, i| {
                        p[i] = prop;
                        if (prop.slot == slot) p[i].value = .{ .nav_tabs = owned };
                    }
                    g.props = p;
                },
                else => {},
            }
            return out;
        }

        fn withStyledItems(
            v: View,
            slot: usize,
            items: []const []const u8,
            styles: []const ?[]const u8,
            a: std.mem.Allocator,
        ) View {
            var out = v;
            switch (out) {
                .generated => |*g| {
                    const owned_items = a.dupe([]const u8, items) catch return out;
                    for (owned_items) |*s| s.* = a.dupe(u8, s.*) catch return out;
                    var owned_styles = a.alloc(?[]const u8, styles.len) catch return out;
                    for (styles, 0..) |k, i| {
                        owned_styles[i] = if (k) |key| a.dupe(u8, key) catch return out else null;
                    }
                    const p = a.alloc(ir.GeneratedProp, g.props.len) catch return out;
                    for (g.props, 0..) |prop, i| {
                        p[i] = prop;
                        if (prop.slot == slot)
                            p[i].value = .{ .styled_items = .{ .items = owned_items, .apply_styles = owned_styles } };
                    }
                    g.props = p;
                },
                else => {},
            }
            return out;
        }

        pub fn selectorBarStyled(self: *Self, cfg: SelectorBarConfig, items: []const []const u8, styles: []const ?[]const u8) View {
            return withStyledItems(self.selectorBar(cfg), 0, items, styles, self.aa());
        }

        pub fn pivotStyled(self: *Self, cfg: PivotConfig, items: []const []const u8, styles: []const ?[]const u8) View {
            return withStyledItems(self.pivot(cfg), 3, items, styles, self.aa());
        }

        pub fn tabViewStyled(self: *Self, cfg: TabViewConfig, items: []const []const u8, styles: []const ?[]const u8) View {
            return withStyledItems(self.tabView(cfg), 7, items, styles, self.aa());
        }

        fn withNavItemSpecs(v: View, slot: usize, specs: []const view_mod.NavItemSpec, a: std.mem.Allocator) View {
            var out = v;
            switch (out) {
                .generated => |*g| {
                    const p = a.alloc(ir.GeneratedProp, g.props.len + 1) catch return out;
                    @memcpy(p[0..g.props.len], g.props);
                    const owned = a.dupe(view_mod.NavItemSpec, specs) catch return out;
                    var found = false;
                    for (p[0..g.props.len]) |*prop| {
                        if (prop.slot == slot) {
                            prop.value = .{ .nav_item_specs = owned };
                            found = true;
                            break;
                        }
                    }
                    if (found) {
                        g.props = p[0..g.props.len];
                    } else if (owned.len != 0) {
                        p[g.props.len] = .{ .slot = slot, .value = .{ .nav_item_specs = owned } };
                        g.props = p;
                    }
                },
                else => {},
            }
            return out;
        }

        pub fn navigationViewWithItems(
            self: *Self,
            key: Key,
            cfg: NavigationViewConfig,
            items: []const view_mod.NavItemSpec,
            footer_items: []const view_mod.NavItemSpec,
        ) View {
            var v = self.navigationViewNode(key, cfg);
            v = withNavItemSpecs(v, gen_controls.Prop.navigation_view.menu_items_source, items, self.aa());
            if (footer_items.len != 0)
                v = withNavItemSpecs(v, gen_controls.Prop.navigation_view.footer_menu_items_source, footer_items, self.aa());
            return v;
        }

        pub fn pivotWithTabs(self: *Self, cfg: PivotConfig, tabs: []const view_mod.NavItemSpec) View {
            return withNavTabs(self.pivot(cfg), 3, tabs, self.aa());
        }

        pub fn tabViewWithTabs(self: *Self, cfg: TabViewConfig, tabs: []const view_mod.NavItemSpec) View {
            return withNavTabs(self.tabView(cfg), 7, tabs, self.aa());
        }

        pub fn selectorBarWithIcons(self: *Self, cfg: SelectorBarConfig, items: []const view_mod.NavItemSpec) View {
            return withNavTabs(self.selectorBar(cfg), 0, items, self.aa());
        }

        fn withSelectedIndex(v: View, slot: usize, index: i32, a: std.mem.Allocator) View {
            var out = v;
            switch (out) {
                .generated => |*g| {
                    const p = a.alloc(ir.GeneratedProp, g.props.len + 1) catch return out;
                    @memcpy(p[0..g.props.len], g.props);
                    var found = false;
                    for (p[0..g.props.len]) |*prop| {
                        if (prop.slot == slot) {
                            prop.value = .{ .flag = index };
                            found = true;
                            break;
                        }
                    }
                    if (found) {
                        g.props = p[0..g.props.len];
                    } else {
                        p[g.props.len] = .{ .slot = slot, .value = .{ .flag = index } };
                        g.props = p;
                    }
                },
                else => {},
            }
            return out;
        }

        pub fn selectorBarSelected(self: *Self, cfg: SelectorBarConfig, index: i32) View {
            return withSelectedIndex(self.selectorBar(cfg), gen_controls.Prop.selector_bar.selected_item, index, self.aa());
        }

        pub fn selectNavItemTemplates(
            self: *Self,
            items: []const view_mod.NavItemSpec,
            selector: view_mod.TemplateSelector,
            payloads: []const ir.CellPayload,
            fallback: view_mod.CellBuilder,
        ) []const view_mod.NavItemSpec {
            const out = self.aa().alloc(view_mod.NavItemSpec, items.len) catch return items;
            for (items, 0..) |it, i| {
                out[i] = it;
                if (it.content == null) {
                    var cb = fallback;
                    cb.selector = selector;
                    cb.payloads = payloads;
                    out[i].content = cb.erase();
                }
            }
            return out;
        }

        fn attachTabStripView(self: *Self, v: View, slot: usize, b: view_mod.CellBuilder) View {
            var out = v;
            switch (out) {
                .generated => |*g| {
                    const p = self.aa().alloc(ir.GeneratedProp, g.props.len + 1) catch return out;
                    @memcpy(p[0..g.props.len], g.props);
                    p[g.props.len] = .{ .slot = slot, .value = .{ .tab_strip = .{
                        .is_header = slot == 8,
                        .build = b.erase(),
                    } } };
                    g.props = p;
                },
                else => {},
            }
            return out;
        }

        pub fn tabViewWithItems(
            self: *Self,
            cfg: TabViewConfig,
            spec: NavItemsTemplate,
            strip: TabStripSlots,
        ) View {
            var items = spec.items;
            if (spec.selector) |sel| {
                if (spec.fallback) |fb|
                    items = self.selectNavItemTemplates(spec.items, sel, spec.payloads, fb);
            }
            var v = self.tabViewWithTabs(cfg, items);
            if (strip.header) |hb| v = self.attachTabStripView(v, 8, hb);
            if (strip.footer) |fb| v = self.attachTabStripView(v, 9, fb);
            return v;
        }

        pub const AnnotatedScrollBarDetailLabelActions = struct {
            on_detail_label_requested: ?Action = null,
        };

        pub fn annotatedScrollBarWithDetailLabels(
            self: *Self,
            cfg: AnnotatedScrollBarConfig,
            actions: AnnotatedScrollBarDetailLabelActions,
        ) View {
            const v = gen_viewctx_glue.annotatedScrollBar(self, cfg);
            if (actions.on_detail_label_requested) |a| {
                return self.withEvents(v, &.{.{ .event = .annotated_scroll_bar_detail_label_requested, .action = a }});
            }
            return v;
        }

        pub fn detailLabelRequested(
            self: *Self,
            key: Key,
            comptime make_label: *const fn (offset: f64, buf: []u8) []const u8,
            comptime make: *const fn (offset: f64) Msg,
        ) Action {
            const S = struct {
                fn fill(_: PayloadSink, _: ?*anyopaque, args: ?*anyopaque) Msg {
                    const off = @import("read.zig").annotatedScrollBarDetailLabelOf(args) orelse 0;
                    var buf: [64]u8 = undefined;
                    const label = make_label(off, &buf);
                    _ = @import("read.zig").annotatedScrollBarDetailLabelSetContent(args, label);
                    return make(off);
                }
            };
            return self.payloadArgs(key, S.fill);
        }

        pub fn tabTearOutRequested(
            self: *Self,
            key: Key,
            comptime make: *const fn (read_mod.TabTearOutArgs) Msg,
        ) Action {
            const S = struct {
                fn fill(_: PayloadSink, _: ?*anyopaque, args: ?*anyopaque) Msg {
                    return make(read_mod.tabTearOutRequestedOf(args));
                }
            };
            return self.payloadArgs(key, S.fill);
        }

        pub fn tabTearOutWindowRequested(
            self: *Self,
            key: Key,
            comptime make: *const fn (read_mod.TabTearOutArgs) Msg,
        ) Action {
            const S = struct {
                fn fill(_: PayloadSink, _: ?*anyopaque, args: ?*anyopaque) Msg {
                    return make(read_mod.tabTearOutWindowRequestedOf(args));
                }
            };
            return self.payloadArgs(key, S.fill);
        }

        pub fn externalTornOutTabsDropping(
            self: *Self,
            key: Key,
            comptime make: *const fn (read_mod.TabDropArgs) Msg,
        ) Action {
            const S = struct {
                fn fill(_: PayloadSink, _: ?*anyopaque, args: ?*anyopaque) Msg {
                    return make(read_mod.externalTornOutTabsDroppingOf(args));
                }
            };
            return self.payloadArgs(key, S.fill);
        }

        pub fn externalTornOutTabsDropped(
            self: *Self,
            key: Key,
            comptime make: *const fn (read_mod.TabDropArgs) Msg,
        ) Action {
            const S = struct {
                fn fill(_: PayloadSink, _: ?*anyopaque, args: ?*anyopaque) Msg {
                    return make(read_mod.externalTornOutTabsDroppedOf(args));
                }
            };
            return self.payloadArgs(key, S.fill);
        }

        pub fn tabDroppedOutside(
            self: *Self,
            key: Key,
            comptime make: *const fn (read_mod.TabDroppedOutsideArgs) Msg,
        ) Action {
            const S = struct {
                fn fill(_: PayloadSink, _: ?*anyopaque, args: ?*anyopaque) Msg {
                    return make(read_mod.tabDroppedOutsideOf(args));
                }
            };
            return self.payloadArgs(key, S.fill);
        }

        pub const ScrollAnimationActions = struct {
            on_scroll_animation_starting: ?Action = null,
        };

        pub fn scrollViewWithAnimation(
            self: *Self,
            content: View,
            cfg: ScrollViewConfig,
            actions: ScrollAnimationActions,
        ) View {
            const v = gen_viewctx_glue.scrollView(self, content, cfg);
            if (actions.on_scroll_animation_starting) |a| {
                return self.withEvents(v, &.{.{ .event = .scroll_animation_starting, .action = a }});
            }
            return v;
        }

        pub fn scrollAnimationStarting(
            self: *Self,
            key: Key,
            comptime make: *const fn (positions: read_mod.ScrollAnimationPositions, correlation_id: i32) Msg,
        ) Action {
            const S = struct {
                fn fill(_: PayloadSink, _: ?*anyopaque, args: ?*anyopaque) Msg {
                    _ = adapter_mod.scroll_animation.customize(args, .{});
                    const positions = read_mod.scrollAnimationPositionOf(args) orelse read_mod.ScrollAnimationPositions{};
                    const correlation_id = read_mod.scrollAnimationCorrelationIdOf(args) orelse -1;
                    return make(positions, correlation_id);
                }
            };
            return self.payloadArgs(key, S.fill);
        }

        pub fn linkScrollController(self: *Self, bar: View, scroll_view_name: []const u8) View {
            var out = bar;
            if (out != .generated) return out;
            if (out.generated.descriptor != gen_ctrl.Desc.annotated_scroll_bar) return out;
            const bar_name = out.generated.style.element_name orelse "";
            const src = out.generated.props;
            const copy = self.aa().alloc(ir.GeneratedProp, src.len + 1) catch return out;
            @memcpy(copy[0..src.len], src);
            copy[src.len] = .{
                .slot = gen_ctrl.Prop.annotated_scroll_bar.labels,
                .value = .{ .annotated_scroll_controller_link = .{
                    .bar_name = bar_name,
                    .scroll_view_name = scroll_view_name,
                    .direction = .bar_to_scroll_view,
                } },
            };
            out.generated.props = copy;
            return out;
        }

        pub fn semanticZoom(
            self: *Self,
            zoomed_in: View,
            zoomed_out: View,
            cfg: SemanticZoomConfig,
        ) View {
            const in_ref = self.useRef(?*ir.RefSlot, "semantic_zoom_zoomed_in", null);
            if (in_ref.value == null) in_ref.value = self.elementRef();
            const out_ref = self.useRef(?*ir.RefSlot, "semantic_zoom_zoomed_out", null);
            if (out_ref.value == null) out_ref.value = self.elementRef();

            const in_view = self.ref(zoomed_in, in_ref.value.?);
            const out_view = self.ref(zoomed_out, out_ref.value.?);

            var p: [4]ir.GeneratedProp = undefined;
            var n: usize = 0;
            if (cfg.can_change_views) |v| {
                p[n] = .{ .slot = gen_ctrl.Prop.semantic_zoom.can_change_views, .value = .{ .flag = if (v) 1 else 0 } };
                n += 1;
            }
            if (cfg.is_zoomed_in_view_active) |v| {
                p[n] = .{ .slot = gen_ctrl.Prop.semantic_zoom.is_zoomed_in_view_active, .value = .{ .flag = if (v) 1 else 0 } };
                n += 1;
            }
            if (cfg.is_zoom_out_button_enabled) |v| {
                p[n] = .{ .slot = gen_ctrl.Prop.semantic_zoom.is_zoom_out_button_enabled, .value = .{ .flag = if (v) 1 else 0 } };
                n += 1;
            }
            p[n] = .{
                .slot = gen_ctrl.Prop.semantic_zoom.zoomed_in_view,
                .value = .{ .semantic_zoom_views = .{
                    .zoomed_in = in_ref.value.?,
                    .zoomed_out = out_ref.value.?,
                } },
            };
            n += 1;

            const kids = [_]view_mod.GeneratedChild{
                .{ .slot = 0, .view = self.child(in_view) },
                .{ .slot = 1, .view = self.child(out_view) },
            };
            const v = self.generatedNode(null, gen_ctrl.Desc.semantic_zoom, p[0..n], &kids);
            var evs: [2]View.GeneratedEvent = undefined;
            var en: usize = 0;
            if (cfg.on_view_change_started) |a| {
                evs[en] = .{ .event = .semantic_zoom_view_change_started, .action = a };
                en += 1;
            }
            if (cfg.on_view_change_completed) |a| {
                evs[en] = .{ .event = .semantic_zoom_view_change_completed, .action = a };
                en += 1;
            }
            return self.withEvents(v, evs[0..en]);
        }

        pub fn withSemanticZoomGroups(
            self: *Self,
            view: View,
            zoomed_in_groups: ?ir.GroupedItems,
            zoomed_out_groups: ?ir.GroupedItems,
        ) View {
            var out = view;
            if (out != .generated) return out;
            if (out.generated.descriptor != gen_ctrl.Desc.semantic_zoom) return out;
            const src = out.generated.props;
            for (src, 0..) |gp, i| {
                if (gp.slot != gen_ctrl.Prop.semantic_zoom.zoomed_in_view) continue;
                if (gp.value != .semantic_zoom_views) continue;
                const sz = gp.value.semantic_zoom_views;
                const copy = self.aa().alloc(ir.GeneratedProp, src.len) catch return out;
                @memcpy(copy, src);
                copy[i].value = .{ .semantic_zoom_views = .{
                    .zoomed_in = sz.zoomed_in,
                    .zoomed_out = sz.zoomed_out,
                    .zoomed_in_groups = zoomed_in_groups,
                    .zoomed_out_groups = zoomed_out_groups,
                } };
                out.generated.props = copy;
                return out;
            }
            return out;
        }

        pub fn annotatedScrollBarWithLabels(self: *Self, bar: View, labels: []const AnnotatedScrollBarLabelSpec) View {
            var out = bar;
            if (out != .generated) return out;
            if (out.generated.descriptor != gen_ctrl.Desc.annotated_scroll_bar) return out;
            const src = out.generated.props;
            const copy = self.aa().alloc(ir.GeneratedProp, src.len + 1) catch return out;
            @memcpy(copy[0..src.len], src);
            copy[src.len] = .{
                .slot = gen_ctrl.Prop.annotated_scroll_bar.label_template,
                .value = .{ .annotated_labels = labels },
            };
            out.generated.props = copy;
            return out;
        }

        pub fn pathGeometryGroup(self: *Self, children: []const ir.GeometryChild) View {
            const props = [_]ir.GeneratedProp{.{
                .slot = gen_ctrl.Prop.path.data,
                .value = .{ .geometry_group = children },
            }};
            return self.generatedNode(null, gen_ctrl.Desc.path, &props, &.{});
        }

        pub fn geometryGroupWithChildren(
            self: *Self,
            children: []const ir.GeometryChild,
            cfg: GeometryGroupConfig,
        ) View {
            var props: [2]ir.GeneratedProp = undefined;
            var n: usize = 0;
            if (cfg.fill_rule) |fr| {
                props[n] = .{ .slot = gen_ctrl.Prop.geometry_group.fill_rule, .value = .{ .flag = @backingInt(fr) } };
                n += 1;
            }
            props[n] = .{ .slot = gen_ctrl.Prop.geometry_group.children, .value = .{ .geometry_children = children } };
            n += 1;
            return self.generatedNode(null, gen_ctrl.Desc.geometry_group, props[0..n], &.{});
        }

        pub fn itemsRepeaterWithPayload(self: *Self, cfg: ItemsRepeaterPayloadConfig) View {
            var p: [5]ir.GeneratedProp = undefined;
            var n: usize = 0;
            p[n] = .{ .slot = gen_ctrl.Prop.items_repeater.horizontal_cache_length, .value = .{ .number = cfg.horizontal_cache_length orelse 0 } };
            n += 1;
            p[n] = .{ .slot = gen_ctrl.Prop.items_repeater.vertical_cache_length, .value = .{ .number = cfg.vertical_cache_length orelse 0 } };
            n += 1;
            p[n] = .{ .slot = gen_ctrl.Prop.items_repeater.layout, .value = .{ .text = cfg.layout orelse "" } };
            n += 1;
            if (cfg.item_template) |v| {
                p[n] = .{ .slot = 3, .value = .{ .cell_builder = v.erase() } };
                n += 1;
            }
            p[n] = .{ .slot = 2, .value = self.keyedItemsWithPayloadValue(cfg.items, cfg.selector, cfg.payloads) };
            n += 1;
            return self.generatedNode(null, gen_ctrl.Desc.items_repeater, p[0..n], &.{});
        }

        pub fn itemsViewWithPayload(self: *Self, cfg: ItemsViewPayloadConfig) View {
            var p: [5]ir.GeneratedProp = undefined;
            var n: usize = 0;
            p[n] = .{ .slot = gen_ctrl.Prop.items_view.is_item_invoked_enabled, .value = .{ .flag = if (cfg.is_item_invoked_enabled orelse false) 1 else 0 } };
            n += 1;
            const sm = cfg.selection_mode orelse @as(gen_ctrl.ItemsViewSelectionMode, @fromBackingInt(@intCast(0)));
            p[n] = .{ .slot = gen_ctrl.Prop.items_view.selection_mode, .value = .{ .flag = @backingInt(sm) } };
            n += 1;
            p[n] = .{ .slot = gen_ctrl.Prop.items_view.layout, .value = .{ .text = cfg.layout orelse "" } };
            n += 1;
            if (cfg.item_template) |v| {
                p[n] = .{ .slot = 3, .value = .{ .cell_builder = v.erase() } };
                n += 1;
            }
            p[n] = .{ .slot = 2, .value = self.keyedItemsWithPayloadValue(cfg.items, cfg.selector, cfg.payloads) };
            n += 1;
            return self.generatedNode(null, gen_ctrl.Desc.items_view, p[0..n], &.{});
        }
        allocator: std.mem.Allocator,
        arena: *std.heap.ArenaAllocator,
        slots: *SlotMap(Msg),
        payloads: *PayloadMap(Msg),
        nav_slots: *NavSlotMap(Msg),
        key_slots: *KeySlotMap(Msg),
        focus_traps: *std.StringHashMap(*FocusTrapSlot),
        persisted_store: ?*persistence.PersistedStore = null,
        hooks: *hooks_mod.HookState,
        image_commands: std.array_list.Managed(ImageCommandRequest) = undefined,
        sender: Sender(Msg),
        registry: ?*instance_mod.InstanceRegistry = null,
        auto_key: usize = 0,
        active_scope: view_mod.InstanceScope = 0,
        used_i18n: bool = false,
        locale_override: ?[]const u8 = null,
        title: []const u8 = "",

        pub fn init(
            allocator: std.mem.Allocator,
            arena: *std.heap.ArenaAllocator,
            slots: *SlotMap(Msg),
            payloads: *PayloadMap(Msg),
            nav_slots: *NavSlotMap(Msg),
            key_slots: *KeySlotMap(Msg),
            focus_traps: *std.StringHashMap(*FocusTrapSlot),
            hooks: *hooks_mod.HookState,
            sender: Sender(Msg),
        ) Self {
            return .{
                .allocator = allocator,
                .arena = arena,
                .slots = slots,
                .payloads = payloads,
                .nav_slots = nav_slots,
                .key_slots = key_slots,
                .focus_traps = focus_traps,
                .hooks = hooks,
                .image_commands = std.array_list.Managed(ImageCommandRequest).init(allocator),
                .sender = sender,
            };
        }

        pub fn beginFrame(self: *Self) void {
            _ = self.arena.reset(.retain_capacity);
            self.auto_key = 0;
            self.active_scope = 0;
            self.used_i18n = false;
            self.locale_override = null;
            self.hooks.beginFrame();
        }

        pub fn scopeOf(key: []const u8) view_mod.InstanceScope {
            var h: u64 = 0xcbf29ce484222325;
            for (key) |b| {
                h ^= b;
                h *%= 0x100000001b3;
            }
            return if (h == 0) 1 else h;
        }

        pub fn scoped(
            self: *Self,
            comptime C: type,
            key: []const u8,
            build: *const fn (*Self, *C) View,
            app_ctx: *C,
        ) View {
            return self.scopedWith(scopeOf(key), C, build, app_ctx);
        }

        pub fn scopedAuto(
            self: *Self,
            comptime C: type,
            build: *const fn (*Self, *C) View,
            app_ctx: *C,
        ) View {
            return self.scopedWith(auto_scope.autoScope(C, app_ctx), C, build, app_ctx);
        }

        fn scopedWith(
            self: *Self,
            id: view_mod.InstanceScope,
            comptime C: type,
            build: *const fn (*Self, *C) View,
            app_ctx: *C,
        ) View {
            const saved = self.active_scope;
            const saved_hooks = self.hooks.active_scope;
            self.active_scope = id;
            self.hooks.active_scope = id;
            defer {
                self.active_scope = saved;
                self.hooks.active_scope = saved_hooks;
            }
            var v = build(self, app_ctx);
            switch (v) {
                .empty => {},
                inline else => |*node| node.scope = self.active_scope,
            }
            return v;
        }

        pub fn component(
            self: *Self,
            comptime Comp: type,
            key: []const u8,
            props: ComponentProps(Comp),
        ) View {
            const reg = self.registry orelse @panic("ctx.component requires a ComponentHost-owned ViewCtx");
            const type_id = typeIdOf(Comp);
            const scope = scopeOf(key);
            const ik: instance_mod.InstanceKey = .{
                .component_type = type_id,
                .scope = scope,
                .key_hash = scope,
            };
            if (reg.get(ik)) |inst| {
                const typed: *InstanceFor(Comp) = @ptrCast(@alignCast(inst));
                var gate_props = props;
                const changed = inst.vtable.should_update(inst, @ptrCast(&gate_props));
                typed.typed_props = props;
                if (changed) inst.dirty = true;
                return .{ .component = .{
                    .key = key,
                    .scope = scope,
                    .instance = inst,
                    .vtable = inst.vtable,
                } };
            }
            const wrapper = createInstance(Comp, self.allocator, reg, scope, props, ik) catch
                @panic("ctx.component: out of memory");
            return .{ .component = .{
                .key = key,
                .scope = scope,
                .instance = &wrapper.base,
                .vtable = wrapper.base.vtable,
            } };
        }

        pub fn useMemo(
            self: *Self,
            comptime T: type,
            key: Key,
            fp: u64,
            compute_ctx: *anyopaque,
            compute: *const fn (*anyopaque) T,
        ) T {
            return self.hooks.memo(T, key, fp, compute_ctx, compute);
        }

        pub fn useRef(self: *Self, comptime T: type, key: Key, initial: T) *hooks_mod.Ref(T) {
            return self.hooks.ref(T, key, initial);
        }

        pub const EchoSuppressor = suppress_mod.EchoSuppressor;
        pub const SuppressToken = suppress_mod.Token;

        pub fn valueDiff(
            self: *Self,
            comptime T: type,
            current: T,
            next: T,
            write_ctx: *anyopaque,
            write: *const fn (*anyopaque, T) void,
            suppressor: ?*EchoSuppressor,
        ) bool {
            _ = self;
            return suppress_mod.valueDiff(T, current, next, write_ctx, write, suppressor);
        }

        pub fn elementRef(self: *Self) *ir.RefSlot {
            return self.hooks.elementRef();
        }

        pub fn ref(self: *Self, v: View, slot: *ir.RefSlot) View {
            _ = self;
            return v.withRef(slot);
        }

        pub fn toolTipAttach(self: *Self, v: View, spec: ToolTipAttach) View {
            _ = self;
            return v.withToolTip(spec);
        }

        pub fn richInlineAttach(self: *Self, v: View, spec: RichInlineSpec) View {
            _ = self;
            return v.withRichInline(spec);
        }

        pub fn richLink(self: *Self, uri: []const u8, action: Action) RichLinkSpec {
            _ = self;
            return .{ .uri = uri, .click = .{ .ctx = action.ctx, .invoke = action.invoke } };
        }

        pub fn contextFlyoutAttach(self: *Self, v: View, items: []const ir.MenuItemSpec) View {
            _ = self;
            return v.withContextFlyout(items);
        }

        pub fn themeShadowAttach(self: *Self, v: View, spec: ShadowAttach) View {
            var owned = spec;
            owned.receivers = self.aa().dupe(*ir.RefSlot, spec.receivers) catch spec.receivers;
            return v.withShadow(owned);
        }

        pub fn withEvents(self: *Self, v: View, events: []const View.GeneratedEvent) View {
            var out = v;
            switch (out) {
                .generated => |*g| g.events = self.aa().dupe(View.GeneratedEvent, events) catch &.{},
                .grid => |*g| g.events = self.aa().dupe(View.GeneratedEvent, events) catch &.{},
                else => {},
            }
            return out;
        }

        pub fn withKeyboardAccelerators(
            self: *Self,
            v: View,
            specs: []const ir.KeyboardAcceleratorData,
        ) View {
            var out = v;
            if (specs.len == 0) return out;
            if (out != .generated and out != .grid) return out;
            const a = self.aa();
            const accels = a.alloc(View, specs.len) catch return out;
            for (specs, 0..) |spec, i| {
                accels[i] = gen_viewctx_glue.keyboardAccelerator(self, .{
                    .key = @enumFromInt(spec.key),
                    .modifiers = @enumFromInt(spec.modifiers),
                    .is_enabled = spec.is_enabled,
                });
            }
            switch (out) {
                .generated => {
                    const kids = a.alloc(view_mod.GeneratedChild, out.generated.children.len + 1) catch return out;
                    @memcpy(kids[0..out.generated.children.len], out.generated.children);
                    kids[out.generated.children.len] = .{ .views = accels };
                    out.generated.children = kids;
                },
                .grid => {
                    const kids = a.alloc(View, out.grid.children.len + accels.len) catch return out;
                    @memcpy(kids[0..out.grid.children.len], out.grid.children);
                    @memcpy(kids[out.grid.children.len..], accels);
                    out.grid.children = kids;
                },
                else => unreachable,
            }
            return out;
        }

        pub fn useEffect(
            self: *Self,
            key: Key,
            fp: u64,
            effect_ctx: *anyopaque,
            run: *const fn (*anyopaque) ?*anyopaque,
            cleanup: ?*const fn (*anyopaque) void,
        ) void {
            self.hooks.effect(key, fp, effect_ctx, run, cleanup);
        }

        pub fn focus(self: *Self, slot: *ir.RefSlot, state: ir.FocusState) void {
            self.hooks.requestFocus(slot, state);
        }

        pub fn imagePlay(self: *Self, slot: *ir.RefSlot) void {
            self.image_commands.append(.{ .ref = slot, .action = .play }) catch {};
        }

        pub fn imageStop(self: *Self, slot: *ir.RefSlot) void {
            self.image_commands.append(.{ .ref = slot, .action = .stop }) catch {};
        }

        pub fn focusScope(self: *Self) *hooks_mod.FocusScope {
            return self.hooks.focusScope();
        }

        fn debounceSlotKey(key: Key, prefix: []const u8, buf: []u8) []const u8 {
            if (key) |k| return std.fmt.bufPrint(buf, "debounce:{s}:{s}", .{ prefix, k }) catch "";
            return std.fmt.bufPrint(buf, "debounce:{s}:default", .{prefix}) catch "";
        }

        fn textEqual(a: read_mod.Text, b: read_mod.Text) bool {
            return a.len == b.len and a.truncated == b.truncated and
                std.mem.eql(u8, a.buf[0..a.len], b.buf[0..b.len]);
        }

        fn DebouncedTextCell(comptime M: type) type {
            return struct {
                const Cell = @This();
                debounce: debounce_mod.TimerDebounce,
                sender: Sender(M),
                wrap: *const fn (debounce_mod.TextSnapshot) M,
                latest: debounce_mod.TextSnapshot = .{},
                published: debounce_mod.TextSnapshot = .{},

                fn fire(raw: *anyopaque, publish_gen: u64) callconv(.c) void {
                    const c: *Cell = @ptrCast(@alignCast(raw));
                    c.published = .{ .text = c.latest.text, .generation = publish_gen };
                    c.sender.push(c.sender.host, c.wrap(c.published));
                }

                fn destroy(raw: *anyopaque) void {
                    const c: *Cell = @ptrCast(@alignCast(raw));
                    c.debounce.deinit();
                }
            };
        }

        fn getDebouncedTextCell(
            self: *Self,
            k: []const u8,
            window_ms: u32,
            comptime wrap: *const fn (debounce_mod.TextSnapshot) Msg,
        ) ?*DebouncedTextCell(Msg) {
            if (self.hooks.infinites.get(k)) |slot| {
                return @ptrCast(@alignCast(slot.ptr));
            }
            const a = self.hooks.arena.allocator();
            const cell = a.create(DebouncedTextCell(Msg)) catch return null;
            cell.* = .{
                .debounce = debounce_mod.TimerDebounce.init(
                    a,
                    window_ms,
                    @ptrCast(cell),
                    DebouncedTextCell(Msg).fire,
                ),
                .sender = self.sender,
                .wrap = wrap,
            };
            self.hooks.infinitePut(self.hooks.dupeKey(k), @ptrCast(cell), DebouncedTextCell(Msg).destroy);
            return cell;
        }

        const DebouncedCommandCtx = struct {
            cell: *DebouncedCommandCell,
            inner_ctx: *anyopaque,
            inner_fn: *const fn (*anyopaque, u64) anyerror!void,
            can_execute: *const fn (*anyopaque) bool,
        };

        const DebouncedCommandCell = struct {
            const Cell = @This();
            debounce: debounce_mod.TimerDebounce,
            handle: command_mod.CommandHandle = undefined,
            wrapper: ?*DebouncedCommandCtx = null,

            fn fire(raw: *anyopaque, _: u64) callconv(.c) void {
                const c: *Cell = @ptrCast(@alignCast(raw));
                c.handle.endDebounce();
            }
            fn destroy(raw: *anyopaque) void {
                const c: *Cell = @ptrCast(@alignCast(raw));
                c.debounce.deinit();
            }
        };

        fn getDebouncedCommandCell(self: *Self, k: []const u8, window_ms: u32) ?*DebouncedCommandCell {
            if (self.hooks.infinites.get(k)) |slot| {
                return @ptrCast(@alignCast(slot.ptr));
            }
            const a = self.hooks.arena.allocator();
            const cell = a.create(DebouncedCommandCell) catch return null;
            cell.* = .{
                .debounce = debounce_mod.TimerDebounce.init(
                    a,
                    window_ms,
                    @ptrCast(cell),
                    DebouncedCommandCell.fire,
                ),
            };
            self.hooks.infinitePut(self.hooks.dupeKey(k), @ptrCast(cell), DebouncedCommandCell.destroy);
            return cell;
        }

        fn debouncedCommandBody(raw: *anyopaque, run_gen: u64) anyerror!void {
            const c: *DebouncedCommandCtx = @ptrCast(@alignCast(raw));
            c.cell.debounce.trigger() catch {};
            return c.inner_fn(c.inner_ctx, run_gen);
        }

        fn debouncedCommandCanExecute(raw: *anyopaque) bool {
            const c: *DebouncedCommandCtx = @ptrCast(@alignCast(raw));
            return c.can_execute(c.inner_ctx);
        }

        fn commandRefresh(raw: *anyopaque) void {
            const hooks: *hooks_mod.HookState = @ptrCast(@alignCast(raw));
            hooks.requestRefresh();
        }

        fn validationRefresh(raw: *anyopaque) void {
            const hooks: *hooks_mod.HookState = @ptrCast(@alignCast(raw));
            hooks.requestRefresh();
        }

        fn newValidationContext(self: *Self, k: []const u8) *validation_mod.ValidationContext {
            const cfg = validation_mod.Config{
                .allocator = self.hooks.arena.allocator(),
                .refresh = validationRefresh,
                .refresh_ctx = @ptrCast(self.hooks),
            };
            const p = self.hooks.arena.allocator().create(validation_mod.ValidationContext) catch
                return @ptrCast(@alignCast(&self.auto_key));
            p.* = validation_mod.ValidationContext.init(cfg);
            self.hooks.validations.put(self.hooks.dupeKey(k), p) catch {};
            return p;
        }

        pub fn useValidationContext(self: *Self, key: Key) *validation_mod.ValidationContext {
            var buf: [64]u8 = undefined;
            const k = self.hooks.resolveKey(key, "validation", &buf);
            if (self.hooks.validations.get(k)) |p| return p;
            return self.newValidationContext(k);
        }

        pub fn useChildValidationContext(
            self: *Self,
            key: Key,
            parent: *validation_mod.ValidationContext,
        ) validation_mod.ContextPair {
            var buf: [64]u8 = undefined;
            const k = self.hooks.resolveKey(key, "validation", &buf);
            const child_ctx = self.hooks.validations.get(k) orelse self.newValidationContext(k);
            return validation_mod.useChildValidationContext(parent, child_ctx, k);
        }

        pub fn useCommand(
            self: *Self,
            key: Key,
            cmd: command_mod.Command,
            debounce_ms: u32,
        ) command_mod.CommandHandle {
            const slot = self.hooks.commandSlot(key);
            slot.refresh = .{ .ctx = @ptrCast(self.hooks), .@"fn" = commandRefresh };
            var handle = command_mod.CommandHandle{ .slot = slot, .command = cmd };
            if (debounce_ms == 0) return handle;

            var buf: [96]u8 = undefined;
            const k = debounceSlotKey(key, "command", &buf);
            const cell = self.getDebouncedCommandCell(k, debounce_ms) orelse return handle;
            cell.handle = handle;
            const wrapper = cell.wrapper orelse blk: {
                const ctx_cell = self.hooks.arena.allocator().create(DebouncedCommandCtx) catch return handle;
                ctx_cell.* = .{
                    .cell = cell,
                    .inner_ctx = cmd.ctx,
                    .inner_fn = cmd.@"fn",
                    .can_execute = cmd.can_execute_fn,
                };
                cell.wrapper = ctx_cell;
                break :blk ctx_cell;
            };
            handle.command.ctx = @ptrCast(wrapper);
            handle.command.@"fn" = debouncedCommandBody;
            handle.command.can_execute_fn = debouncedCommandCanExecute;
            return handle;
        }

        pub fn useDebouncedText(
            self: *Self,
            window_ms: u32,
            key: Key,
            raw: read_mod.Text,
            comptime wrap: *const fn (debounce_mod.TextSnapshot) Msg,
        ) debounce_mod.TextSnapshot {
            var buf: [96]u8 = undefined;
            const k = debounceSlotKey(key, "text", &buf);
            const cell = self.getDebouncedTextCell(k, window_ms, wrap) orelse
                return .{};
            if (!textEqual(cell.latest.text, raw)) {
                cell.latest = .{ .text = raw };
                cell.debounce.trigger() catch {};
            }
            return cell.published;
        }

        pub fn useCommandT(
            self: *Self,
            comptime T: type,
            key: Key,
            ctx: *T,
            comptime run: *const fn (*T, u64) anyerror!void,
            comptime can_execute: *const fn (*T) bool,
            debounce_ms: u32,
        ) command_mod.CommandHandle {
            return self.useCommand(key, .{
                .ctx = @ptrCast(ctx),
                .@"fn" = erasedCommandBody(T, run),
                .can_execute_fn = erasedCanExecute(T, can_execute),
            }, debounce_ms);
        }

        pub fn usePersisted(self: *Self, comptime T: type, key: Key, initial: T) T {
            var buf: [64]u8 = undefined;
            const k = self.hooks.resolveKey(key, "persist", &buf);
            if (self.hooks.persisteds.get(k)) |raw| {
                const cell: *PersistCell(T) = @ptrCast(@alignCast(raw));
                if (!std.meta.eql(cell.last_input, initial)) {
                    cell.last_input = initial;
                    cell.value = initial;
                    if (self.persisted_store) |store| store.save(k, T, initial);
                }
                return cell.value;
            }
            var loaded = initial;
            if (self.persisted_store) |store| loaded = store.load(k, T, initial);
            const cell = self.hooks.arena.allocator().create(PersistCell(T)) catch return loaded;
            cell.* = .{ .value = loaded, .last_input = initial };
            self.hooks.persisteds.put(self.hooks.dupeKey(k), @ptrCast(cell)) catch {};
            return loaded;
        }

        pub fn keyPayload(
            self: *Self,
            key: Key,
            fill: *const fn (PayloadSink, ?*anyopaque) Msg,
        ) Action {
            const owned_key = self.familyKey("key", key, "key-auto");
            if (self.key_slots.get(owned_key)) |existing| {
                self.allocator.free(owned_key);
                existing.kind = .key_args;
                existing.fill = fill;
                existing.fill_args = null;
                return .{ .ctx = existing, .invoke = PayloadSlot(Msg).thunk };
            }
            const slot = PayloadSlot(Msg).createKeyArgs(self.allocator, self.sender, fill) catch {
                self.allocator.free(owned_key);
                return .{ .ctx = self, .invoke = noopInvoke };
            };
            self.key_slots.put(owned_key, slot) catch {
                self.allocator.destroy(slot);
                self.allocator.free(owned_key);
                return .{ .ctx = self, .invoke = noopInvoke };
            };
            return .{ .ctx = slot, .invoke = KeySlot(Msg).thunk };
        }

        pub fn keyDown(self: *Self, key: Key, action: Action) [1]View.GeneratedEvent {
            _ = self;
            _ = key;
            return .{.{ .event = .key_down, .action = action }};
        }

        pub fn keyUp(self: *Self, key: Key, action: Action) [1]View.GeneratedEvent {
            _ = self;
            _ = key;
            return .{.{ .event = .key_up, .action = action }};
        }

        pub fn keyDownPayload(
            self: *Self,
            key: Key,
            fill: *const fn (PayloadSink, ?*anyopaque) Msg,
        ) [1]View.GeneratedEvent {
            return self.keyDown(key, self.keyPayload(key, fill));
        }

        pub fn keyUpPayload(
            self: *Self,
            key: Key,
            fill: *const fn (PayloadSink, ?*anyopaque) Msg,
        ) [1]View.GeneratedEvent {
            return self.keyUp(key, self.keyPayload(key, fill));
        }

        pub fn pointerEntered(self: *Self, key: Key, msg: Msg) [1]View.GeneratedEvent {
            return .{.{ .event = .pointer_entered, .action = self.bind(key, .primary, msg) }};
        }

        pub fn pointerExited(self: *Self, key: Key, msg: Msg) [1]View.GeneratedEvent {
            return .{.{ .event = .pointer_exited, .action = self.bind(key, .primary, msg) }};
        }

        pub fn pointerEnteredAction(self: *Self, key: Key, action: Action) [1]View.GeneratedEvent {
            _ = self;
            _ = key;
            return .{.{ .event = .pointer_entered, .action = action }};
        }

        pub fn pointerExitedAction(self: *Self, key: Key, action: Action) [1]View.GeneratedEvent {
            _ = self;
            _ = key;
            return .{.{ .event = .pointer_exited, .action = action }};
        }

        pub fn bringIntoViewRequested(self: *Self, key: Key, msg: Msg) [1]View.GeneratedEvent {
            return .{.{ .event = .bring_into_view_requested, .action = self.bind(key, .primary, msg) }};
        }

        pub fn bringIntoViewRequestedAction(self: *Self, key: Key, action: Action) [1]View.GeneratedEvent {
            _ = self;
            _ = key;
            return .{.{ .event = .bring_into_view_requested, .action = action }};
        }

        pub fn tabViewAddTabButtonClick(self: *Self, key: Key, msg: Msg) [1]View.GeneratedEvent {
            return .{.{ .event = .tab_view_add_tab_button_click, .action = self.bind(key, .primary, msg) }};
        }

        pub fn tabViewAddTabButtonClickAction(self: *Self, key: Key, action: Action) [1]View.GeneratedEvent {
            _ = self;
            _ = key;
            return .{.{ .event = .tab_view_add_tab_button_click, .action = action }};
        }

        pub fn keyboardAcceleratorInvoked(self: *Self, key: Key, msg: Msg) [1]View.GeneratedEvent {
            return .{.{ .event = .keyboard_accelerator_invoked, .action = self.bind(key, .primary, msg) }};
        }

        pub fn keyboardAcceleratorInvokedAction(self: *Self, key: Key, action: Action) [1]View.GeneratedEvent {
            _ = self;
            _ = key;
            return .{.{ .event = .keyboard_accelerator_invoked, .action = action }};
        }

        pub fn contextRequested(self: *Self, key: Key, msg: Msg) [1]View.GeneratedEvent {
            return .{.{ .event = .context_requested, .action = self.bind(key, .primary, msg) }};
        }

        pub fn contextRequestedAction(self: *Self, key: Key, action: Action) [1]View.GeneratedEvent {
            _ = key;
            _ = self;
            return .{.{ .event = .context_requested, .action = action }};
        }

        pub fn showFlyoutAt(self: *Self, flyout_ref: *ir.RefSlot, target_ref: *ir.RefSlot) void {
            flyout_show.showAt(self.aa(), flyout_ref, target_ref) catch {};
        }

        pub fn showFlyoutAtWithOptions(
            self: *Self,
            flyout_ref: *ir.RefSlot,
            target_ref: *ir.RefSlot,
            placement: gen_ctrl.FlyoutPlacementMode,
            show_mode: gen_ctrl.FlyoutShowMode,
        ) void {
            flyout_show.showAtWithOptions(
                self.aa(),
                flyout_ref,
                target_ref,
                @backingInt(placement),
                @backingInt(show_mode),
            ) catch {};
        }

        pub fn showAttachedFlyout(self: *Self, target_ref: *ir.RefSlot) void {
            flyout_show.showAttachedFlyout(self.aa(), target_ref) catch {};
        }

        pub fn hideFlyout(self: *Self, flyout_ref: *ir.RefSlot) void {
            _ = self;
            flyout_show.hide(flyout_ref) catch {};
        }

        pub fn accelerator(key: i32, modifiers: i32) ir.KeyboardAcceleratorData {
            return ir.accelerator(key, modifiers);
        }

        pub fn keyboardAcceleratorInvokedPayload(
            self: *Self,
            key: Key,
            comptime make: *const fn (read_mod.AcceleratorSnapshot) Msg,
        ) [1]View.GeneratedEvent {
            const S = struct {
                fn fill(_: PayloadSink, sender: ?*anyopaque) Msg {
                    return make(read_mod.keyboardAcceleratorKeyOf(sender));
                }
            };
            return .{.{ .event = .keyboard_accelerator_invoked, .action = self.payload(key, S.fill) }};
        }

        pub const SwipeControlItemsConfig = struct {
            left: ?SwipeItemsSpec = null,
            right: ?SwipeItemsSpec = null,
            top: ?SwipeItemsSpec = null,
            bottom: ?SwipeItemsSpec = null,
        };

        pub fn swipeControlWithItems(
            self: *Self,
            content: View,
            cfg: SwipeControlItemsConfig,
        ) View {
            var props: [4]ir.GeneratedProp = undefined;
            var n: usize = 0;
            inline for (.{ cfg.left, cfg.right, cfg.top, cfg.bottom }, 0..) |maybe, slot| {
                if (maybe) |spec| {
                    props[n] = .{ .slot = slot, .value = .{ .swipe_items = spec } };
                    n += 1;
                }
            }
            const kids = [_]view_mod.GeneratedChild{.{ .slot = 0, .view = self.child(content) }};
            return self.generatedNode(
                null,
                gen_ctrl.Desc.swipe_control,
                props[0..n],
                &kids,
            );
        }

        pub fn gradient(
            start_point: [2]f32,
            end_point: [2]f32,
            stops: []const GradientStopSpec,
        ) view_mod.Brush {
            return .{ .gradient = .{
                .start_point = start_point,
                .end_point = end_point,
                .stops = stops,
            } };
        }

        pub fn containerContentChanging(self: *Self, key: Key, msg: Msg) [1]View.GeneratedEvent {
            return .{.{ .event = .container_content_changing, .action = self.bind(key, .primary, msg) }};
        }

        pub fn containerContentChangingPayload(
            self: *Self,
            key: Key,
            comptime make: *const fn (read_mod.ContainerContentChangingArgs) Msg,
        ) [1]View.GeneratedEvent {
            const S = struct {
                fn fill_args(_: PayloadSink, _: ?*anyopaque, args: ?*anyopaque) Msg {
                    return make(read_mod.containerContentChangingOf(args));
                }
            };
            return .{.{ .event = .container_content_changing, .action = self.payloadArgs(key, S.fill_args) }};
        }

        pub fn accessKeyInvoked(self: *Self, key: Key, msg: Msg) [1]View.GeneratedEvent {
            return .{.{ .event = .access_key_invoked, .action = self.bind(key, .primary, msg) }};
        }

        pub fn accessKeyInvokedPayload(
            self: *Self,
            key: Key,
            comptime make: *const fn (read_mod.AccessKeyInvokedArgs) Msg,
        ) [1]View.GeneratedEvent {
            const S = struct {
                fn fill_args(_: PayloadSink, _: ?*anyopaque, args: ?*anyopaque) Msg {
                    return make(read_mod.accessKeyInvokedOf(args));
                }
            };
            return .{.{ .event = .access_key_invoked, .action = self.payloadArgs(key, S.fill_args) }};
        }

        pub fn accessKeyDisplayRequested(self: *Self, key: Key, msg: Msg) [1]View.GeneratedEvent {
            return .{.{ .event = .access_key_display_requested, .action = self.bind(key, .primary, msg) }};
        }

        pub fn accessKeyDisplayRequestedPayload(
            self: *Self,
            key: Key,
            comptime make: *const fn (read_mod.AccessKeyDisplayRequestedArgs) Msg,
        ) [1]View.GeneratedEvent {
            const S = struct {
                fn fill_args(_: PayloadSink, _: ?*anyopaque, args: ?*anyopaque) Msg {
                    return make(read_mod.accessKeyDisplayRequestedOf(args));
                }
            };
            return .{.{ .event = .access_key_display_requested, .action = self.payloadArgs(key, S.fill_args) }};
        }

        pub fn breadcrumbItemClicked(
            self: *Self,
            key: Key,
            comptime make: *const fn (i32) Msg,
        ) [1]View.GeneratedEvent {
            const S = struct {
                fn fill(_: PayloadSink, _: ?*anyopaque, args: ?*anyopaque) Msg {
                    return make(read_mod.breadcrumbItemClickedIndexOf(args));
                }
            };
            return .{.{ .event = .breadcrumb_bar_item_clicked, .action = self.payloadArgs(key, S.fill) }};
        }

        pub fn tabViewCloseRequested(
            self: *Self,
            key: Key,
            comptime make: *const fn (i32) Msg,
        ) [1]View.GeneratedEvent {
            const S = struct {
                fn fill(_: PayloadSink, sender: ?*anyopaque, args: ?*anyopaque) Msg {
                    return make(read_mod.tabViewCloseRequestedIndexOf(sender, args));
                }
            };
            return .{.{ .event = .tab_view_tab_close_requested, .action = self.payloadArgs(key, S.fill) }};
        }

        pub fn navSelectionChanged(
            self: *Self,
            key: Key,
            comptime make: *const fn (read_mod.NavSelectionSnapshot) Msg,
        ) Action {
            const S = struct {
                fn fill(_: PayloadSink, _: ?*anyopaque, args: ?*anyopaque) Msg {
                    return make(read_mod.navSelectionChangedOf(args));
                }
            };
            return self.payloadArgs(key, S.fill);
        }

        fn focusTrapAdvance(raw: *anyopaque, scope: *hooks_mod.FocusScope) void {
            const ctx: *Self = @ptrCast(@alignCast(raw));
            if (scope.currentFocus()) |focus_ref| ctx.focus(focus_ref, .keyboard);
        }

        pub fn focusTrap(self: *Self, scope: *hooks_mod.FocusScope, active: bool) [1]View.GeneratedEvent {
            const was_active = scope.active;
            if (active) scope.activate() else scope.deactivate();
            if (active and !was_active and scope.currentFocus() == null) {
                if (scope.first()) |first| self.focus(first, .keyboard);
            }

            const owned_key = self.familyKey("focus-trap", null, "focus-trap-auto");
            if (self.focus_traps.get(owned_key)) |existing| {
                self.allocator.free(owned_key);
                existing.scope = scope;
                return .{.{ .event = .key_down, .action = .{ .ctx = existing, .invoke = FocusTrapSlot.thunk } }};
            }
            const slot = self.allocator.create(FocusTrapSlot) catch
                return .{.{ .event = .key_down, .action = .{ .ctx = self, .invoke = noopInvoke } }};
            slot.* = .{ .scope = scope, .vctx = @ptrCast(self), .advance = focusTrapAdvance };
            self.focus_traps.put(owned_key, slot) catch {
                self.allocator.free(owned_key);
                self.allocator.destroy(slot);
                return .{.{ .event = .key_down, .action = .{ .ctx = self, .invoke = noopInvoke } }};
            };
            return .{.{ .event = .key_down, .action = .{ .ctx = slot, .invoke = FocusTrapSlot.thunk } }};
        }

        pub fn useResource(
            self: *Self,
            comptime T: type,
            key: Key,
            fp: u64,
            ctx: anytype,
            fetch: *const fn (*anyopaque) anyerror!T,
        ) @import("async.zig").AsyncValue(T) {
            return self.hooks.resource(T, key, fp, ctx, fetch);
        }

        pub fn useMutation(
            self: *Self,
            comptime I: type,
            comptime R: type,
            key: Key,
            args: @import("async.zig").MutationArgs(I, R),
        ) @import("async.zig").Mutation(I, R) {
            return self.hooks.mutation(I, R, key, args);
        }

        fn destroyInfinite(comptime T: type, comptime Cursor: type) *const fn (*anyopaque) void {
            return struct {
                fn f(raw: *anyopaque) void {
                    const r: *infinite_mod.InfiniteResource(T, Cursor) = @ptrCast(@alignCast(raw));
                    r.deinit();
                }
            }.f;
        }

        pub fn useInfiniteResource(
            self: *Self,
            comptime T: type,
            comptime Cursor: type,
            fetch: ?*const fn (*anyopaque, Cursor, u64, infinite_mod.CancelToken) anyerror!infinite_mod.Page(T, Cursor),
            fetch_ctx: *anyopaque,
            first_cursor: Cursor,
            deps: u64,
            options: infinite_mod.Options,
        ) infinite_mod.InfiniteResource(T, Cursor) {
            const Resource = infinite_mod.InfiniteResource(T, Cursor);
            var buf: [64]u8 = undefined;
            const k = self.hooks.infiniteKey(&buf);
            if (self.hooks.infiniteGet(k)) |raw| {
                const r: *Resource = @ptrCast(@alignCast(raw));
                r.setFingerprint(deps);
                return r.*;
            }
            const cell = self.hooks.arena.allocator().create(Resource) catch
                return @as(*Resource, @ptrCast(@alignCast(&self.auto_key))).*;
            cell.* = Resource.init(
                std.heap.page_allocator,
                options,
                first_cursor,
                fetch,
                fetch_ctx,
            ) catch return @as(*Resource, @ptrCast(@alignCast(&self.auto_key))).*;
            self.hooks.infinitePut(k, @ptrCast(cell), destroyInfinite(T, Cursor));
            cell.setFingerprint(deps);
            return cell.*;
        }

        pub fn useDataSource(
            self: *Self,
            comptime T: type,
            source: infinite_mod.DataSource(T),
            request: infinite_mod.DataRequest,
            options: infinite_mod.Options,
        ) infinite_mod.InfiniteResource(T, usize) {
            const Resource = infinite_mod.InfiniteResource(T, usize);
            var buf: [64]u8 = undefined;
            const k = self.hooks.infiniteKey(&buf);
            const page_size: usize = if (request.page_size == 0) options.page_size else request.page_size;
            const fp = hooks_mod.fingerprint(&.{
                @as(u64, @intFromPtr(source.ctx)),
                @as(u64, @intCast(request.cursor)),
                @as(u64, @intCast(page_size)),
            });
            if (self.hooks.infiniteGet(k)) |raw| {
                const r: *Resource = @ptrCast(@alignCast(raw));
                r.setFingerprint(fp);
                return r.*;
            }
            var req = request;
            req.page_size = page_size;
            const resource = infinite_mod.useDataSource(T, std.heap.page_allocator, source, req) catch
                return @as(*Resource, @ptrCast(@alignCast(&self.auto_key))).*;
            const cell = self.hooks.arena.allocator().create(Resource) catch {
                resource.deinit();
                return @as(*Resource, @ptrCast(@alignCast(&self.auto_key))).*;
            };
            cell.* = resource;
            self.hooks.infinitePut(k, @ptrCast(cell), destroyInfinite(T, usize));
            cell.setFingerprint(fp);
            return cell.*;
        }

        pub fn useClosingGuard(
            self: *Self,
            key: []const u8,
            can_close: *const fn (*anyopaque) bool,
            guard_ctx: *anyopaque,
        ) void {
            self.hooks.close_guard_slot = .{
                .key = self.hooks.dupeKey(key),
                .can_close = can_close,
                .ctx = guard_ctx,
            };
        }

        fn destroyNavigation(comptime Route: type) *const fn (*anyopaque) void {
            return struct {
                fn f(raw: *anyopaque) void {
                    const h: *navigation_mod.Handle(Route) = @ptrCast(@alignCast(raw));
                    h.deinit();
                }
            }.f;
        }

        pub fn useNavigation(
            self: *Self,
            comptime Route: type,
            key: Key,
            config: navigation_mod.Handle(Route).Config,
        ) *navigation_mod.Handle(Route) {
            const Handle = navigation_mod.Handle(Route);
            var buf: [64]u8 = undefined;
            const k = self.hooks.resolveKey(key, "navigation", &buf);
            if (self.hooks.navigationGet(k)) |raw| {
                const h: *Handle = @ptrCast(@alignCast(raw));
                h.cfg = config;
                h.nav.cfg.equal = config.equal;
                h.nav.cfg.guard = config.guard;
                h.nav.cfg.guard_ctx = config.guard_ctx;
                h.nav.cfg.lifecycle = config.lifecycle;
                return h;
            }
            const cell = self.hooks.arena.allocator().create(Handle) catch
                return @ptrCast(@alignCast(&self.auto_key));
            cell.* = Handle.init(config);
            self.hooks.navigationPut(k, @ptrCast(cell), destroyNavigation(Route));
            return cell;
        }

        pub fn useNavigationLifecycle(
            self: *Self,
            comptime Route: type,
            key: Key,
            handle: *const navigation_mod.Handle(Route),
            lifecycle: navigation_mod.LifecycleHook,
        ) void {
            _ = self;
            _ = key;
            const h: *navigation_mod.Handle(Route) = @constCast(handle);
            h.nav.cfg.lifecycle = lifecycle;
            h.cfg.lifecycle = lifecycle;
        }

        pub fn pending(self: *Self, fallback: View, content: View) View {
            return if (self.hooks.anyPending()) fallback else content;
        }

        pub fn focusEvents(
            self: *Self,
            got_focus: ?Action,
            lost_focus: ?Action,
        ) [2]View.GeneratedEvent {
            _ = self;
            return .{
                .{ .event = .got_focus, .action = got_focus },
                .{ .event = .lost_focus, .action = lost_focus },
            };
        }

        pub fn aa(self: *Self) std.mem.Allocator {
            return self.arena.allocator();
        }

        pub fn fmt(self: *Self, comptime format: []const u8, args: anytype) []const u8 {
            return std.fmt.allocPrint(self.aa(), format, args) catch "";
        }

        fn intlFor(self: *Self) i18n_mod.Intl {
            const snapshot = if (self.locale_override) |lang|
                i18n_mod.forLocale(lang)
            else
                i18n_mod.current();
            return snapshot.withAllocator(self.aa());
        }

        fn dateTimeLanguage(self: *Self) []const u8 {
            self.used_i18n = true;
            const lang = self.intlFor().locale;
            return self.aa().dupe(u8, lang) catch lang;
        }

        pub fn useIntl(self: *Self) i18n_mod.Intl {
            self.used_i18n = true;
            return self.intlFor();
        }

        pub fn tr(self: *Self, key: i18n_mod.Key) []const u8 {
            self.used_i18n = true;
            return self.intlFor().tKey(key.index(), key.str());
        }

        pub fn trFmt(self: *Self, key: i18n_mod.Key, args: anytype) []const u8 {
            self.used_i18n = true;
            return self.intlFor().tFmtKey(self.aa(), key.index(), key.str(), args);
        }

        pub fn trPlural(self: *Self, key: i18n_mod.Key, count: anytype, args: anytype) []const u8 {
            self.used_i18n = true;
            return self.intlFor().tFmtPluralKey(self.aa(), key.index(), key.str(), count, args);
        }

        pub fn trNumber(self: *Self, value: anytype, option: []const u8) []const u8 {
            self.used_i18n = true;
            return self.intlFor().number(self.aa(), value, option);
        }

        pub fn trCurrency(self: *Self, value: anytype, code: []const u8) []const u8 {
            self.used_i18n = true;
            return self.intlFor().currency(self.aa(), value, code);
        }

        pub fn trDate(self: *Self, value: anytype, style: []const u8) []const u8 {
            self.used_i18n = true;
            return self.intlFor().date(self.aa(), value, style);
        }

        pub fn trList(self: *Self, items: []const []const u8, conj: []const u8) []const u8 {
            self.used_i18n = true;
            return self.intlFor().list(self.aa(), items, conj);
        }

        pub fn trSafe(self: *Self, key: i18n_mod.Key) []const u8 {
            self.used_i18n = true;
            return self.intlFor().withSanitize().tKey(key.index(), key.str());
        }

        pub fn trFmtSafe(self: *Self, key: i18n_mod.Key, args: anytype) []const u8 {
            self.used_i18n = true;
            return self.intlFor().withSanitize().tFmtKey(self.aa(), key.index(), key.str(), args);
        }

        pub fn richMessage(self: *Self, key: i18n_mod.Key, args: anytype, comptime style_fn: anytype) View {
            self.used_i18n = true;
            const intl = self.intlFor();
            const pattern = intl.tKey(key.index(), key.str());
            const formatted = i18n_mod.formatMessage(self.aa(), intl.locale, pattern, args);
            const safe = i18n_mod.sanitizeBidi(self.aa(), formatted);
            const segs = i18n_mod.parseRich(self.aa(), safe);
            var kids = std.array_list.Managed(View).init(self.aa());
            for (segs) |seg| {
                kids.append(self.text(seg.text).styled(style_fn(seg.tag))) catch {};
            }
            return self.hstack(0, kids.items);
        }

        pub fn provideLocale(
            self: *Self,
            lang: []const u8,
            compute_ctx: anytype,
            comptime build: anytype,
        ) View {
            const saved = self.locale_override;
            const owned = self.aa().dupe(u8, lang) catch lang;
            self.locale_override = owned;
            defer self.locale_override = saved;

            const v = build(compute_ctx, self);
            const style = v.styleOf();
            var patch = view_mod.Style{};
            if (style.language == null) patch.language = owned;
            if (style.flow_direction == null) {
                patch.flow_direction = if (i18n_mod.isRtlLocale(owned)) .right_to_left else .left_to_right;
            }
            return v.styled(patch);
        }

        pub fn list(self: *Self, children: []const View) []const View {
            return self.aa().dupe(View, children) catch &.{};
        }

        pub fn asChildren(self: *Self, children: anytype) []const View {
            const T = @TypeOf(children);
            if (T == []const View or T == []View) return self.list(children);
            if (@typeInfo(T) == .pointer) return self.list(children);
            const info = @typeInfo(T);
            const len = switch (info) {
                .array => |arr| arr.len,
                .@"struct" => |st| if (st.is_tuple) st.field_names.len else @compileError("asChildren expects a tuple of View"),
                else => @compileError("asChildren expects []const View, a tuple, or an array of View"),
            };
            const out = self.aa().alloc(View, len) catch return &.{};
            inline for (0..len) |i| out[i] = children[i];
            return out;
        }

        fn copyGeneratedProps(self: *Self, props: []const ir.GeneratedProp) []const ir.GeneratedProp {
            const copy = self.aa().dupe(ir.GeneratedProp, props) catch return &.{};
            for (copy) |*p| {
                switch (p.value) {
                    .geometry_group => |kids| {
                        p.value = .{ .geometry_group = self.aa().dupe(ir.GeometryChild, kids) catch kids };
                    },
                    .geometry_children => |kids| {
                        p.value = .{ .geometry_children = self.aa().dupe(ir.GeometryChild, kids) catch kids };
                    },
                    else => {},
                }
            }
            return copy;
        }

        pub fn generated(self: *Self, descriptor: usize, props: []const ir.GeneratedProp) View {
            const copy = self.copyGeneratedProps(props);
            return .{ .generated = .{ .descriptor = descriptor, .props = copy } };
        }

        pub fn generatedWithChildren(
            self: *Self,
            descriptor: usize,
            props: []const ir.GeneratedProp,
            children: []const view_mod.GeneratedChild,
        ) View {
            const copy = self.copyGeneratedProps(props);
            const kids = self.aa().alloc(view_mod.GeneratedChild, children.len) catch
                return .{ .generated = .{ .descriptor = descriptor, .props = copy } };
            for (children, 0..) |c, i| {
                kids[i] = c;
                if (c.views.len != 0) kids[i].views = self.aa().dupe(View, c.views) catch c.views;
            }
            return .{ .generated = .{ .descriptor = descriptor, .props = copy, .children = kids } };
        }

        pub fn child(self: *Self, v: View) *const View {
            const p = self.aa().create(View) catch return &View{ .empty = {} };
            p.* = v;
            return p;
        }

        pub fn generatedNode(
            self: *Self,
            key: Key,
            descriptor: usize,
            props: []const ir.GeneratedProp,
            children: []const view_mod.GeneratedChild,
        ) View {
            var v = self.generatedWithChildren(descriptor, props, children);
            v.generated.key = key;
            return v;
        }

        fn familyKey(
            self: *Self,
            family: []const u8,
            key: Key,
            auto_prefix: []const u8,
        ) []const u8 {
            if (key) |k|
                return std.fmt.allocPrint(self.allocator, "{x}|{s}|{s}", .{ self.active_scope, family, k }) catch "";
            self.auto_key += 1;
            return std.fmt.allocPrint(self.allocator, "{x}|{s}|{s}-{d}", .{ self.active_scope, family, auto_prefix, self.auto_key }) catch "";
        }

        pub fn bind(self: *Self, key: Key, role: EventRole, msg: Msg) Action {
            const owned_key: []const u8 = if (key) |k|
                std.fmt.allocPrint(self.allocator, "{x}|{s}|{s}", .{ self.active_scope, k, role.name() }) catch ""
            else blk: {
                self.auto_key += 1;
                break :blk std.fmt.allocPrint(self.allocator, "{x}|auto-{d}|{s}", .{ self.active_scope, self.auto_key, role.name() }) catch "";
            };

            if (self.slots.get(owned_key)) |existing| {
                std.debug.assert(existing.declared_frame != self.hooks.frame);
                existing.msg = msg;
                existing.declared_frame = self.hooks.frame;
                self.allocator.free(owned_key);
                return .{ .ctx = existing, .invoke = CallbackSlot(Msg).thunk };
            }

            const slot = CallbackSlot(Msg).create(self.allocator, self.sender, msg) catch {
                self.allocator.free(owned_key);
                return .{ .ctx = self, .invoke = noopInvoke };
            };
            slot.declared_frame = self.hooks.frame;
            self.slots.put(owned_key, slot) catch {
                self.allocator.destroy(slot);
                self.allocator.free(owned_key);
                return .{ .ctx = self, .invoke = noopInvoke };
            };
            return .{ .ctx = slot, .invoke = CallbackSlot(Msg).thunk };
        }

        pub fn click(self: *Self, msg: Msg) Click {
            return .{ .key = null, .action = self.bind(null, .primary, msg) };
        }

        pub fn bindAuto(self: *Self, msg: Msg) Action {
            return self.bind(null, .primary, msg);
        }

        pub fn clickRole(self: *Self, key: Key, role: EventRole, msg: Msg) Click {
            return .{ .key = key, .action = self.bind(key, role, msg) };
        }

        pub fn payload(
            self: *Self,
            key: Key,
            fill: *const fn (PayloadSink, ?*anyopaque) Msg,
        ) Action {
            const owned_key = self.familyKey("payload", key, "payload-auto");
            if (self.payloads.get(owned_key)) |existing| {
                self.allocator.free(owned_key);
                existing.kind = .sender;
                existing.fill = fill;
                existing.fill_args = null;
                return .{ .ctx = existing, .invoke = PayloadSlot(Msg).thunk };
            }
            const slot = PayloadSlot(Msg).create(self.allocator, self.sender, fill) catch {
                self.allocator.free(owned_key);
                return .{ .ctx = self, .invoke = noopInvoke };
            };
            self.payloads.put(owned_key, slot) catch {
                self.allocator.destroy(slot);
                self.allocator.free(owned_key);
                return .{ .ctx = self, .invoke = noopInvoke };
            };
            return .{ .ctx = slot, .invoke = PayloadSlot(Msg).thunk };
        }

        pub fn payloadClick(
            self: *Self,
            key: Key,
            fill: *const fn (PayloadSink, ?*anyopaque) Msg,
        ) Click {
            return .{ .key = key, .action = self.payload(key, fill) };
        }

        pub fn payloadArgs(
            self: *Self,
            key: Key,
            fill_args: *const fn (PayloadSink, ?*anyopaque, ?*anyopaque) Msg,
        ) Action {
            const owned_key = self.familyKey("payload", key, "payload-args-auto");
            if (self.payloads.get(owned_key)) |existing| {
                self.allocator.free(owned_key);
                existing.kind = .args;
                existing.fill = null;
                existing.fill_args = fill_args;
                return .{ .ctx = existing, .invoke = PayloadSlot(Msg).thunk };
            }
            const slot = PayloadSlot(Msg).createArgs(self.allocator, self.sender, fill_args) catch {
                self.allocator.free(owned_key);
                return .{ .ctx = self, .invoke = noopInvoke };
            };
            self.payloads.put(owned_key, slot) catch {
                self.allocator.destroy(slot);
                self.allocator.free(owned_key);
                return .{ .ctx = self, .invoke = noopInvoke };
            };
            return .{ .ctx = slot, .invoke = PayloadSlot(Msg).thunk };
        }

        pub fn payloadArgsClick(
            self: *Self,
            key: Key,
            fill_args: *const fn (PayloadSink, ?*anyopaque, ?*anyopaque) Msg,
        ) Click {
            return .{ .key = key, .action = self.payloadArgs(key, fill_args) };
        }

        pub fn ownedPayload(
            self: *Self,
            key: Key,
            comptime make: *const fn (read_mod.OwnedText) Msg,
        ) Action {
            const S = struct {
                fn fill(sink: PayloadSink, sender: ?*anyopaque) Msg {
                    const owned = read_mod.ownedTextOf(sink.allocator, sender) catch read_mod.OwnedText{};
                    return make(owned);
                }
            };
            return self.payload(key, S.fill);
        }

        fn navAction(self: *Self, key: Key, kind: NavSlotKind, chrome: ir.NavChrome, tag: []const u8, tag_reader: ?*const fn (PayloadSink, ?*anyopaque, ?*anyopaque) read_mod.Text) Action {
            const owned_key = self.familyKey("nav", key, "nav-auto");
            if (self.nav_slots.get(owned_key)) |existing| {
                self.allocator.free(owned_key);
                existing.chrome = chrome;
                existing.tag = tag;
                existing.action_kind = kind;
                existing.tag_reader = tag_reader;
                return .{ .ctx = existing, .invoke = NavSlot(Msg).thunk };
            }
            const slot = NavSlot(Msg).create(self.allocator, self.sender, kind, chrome, tag) catch {
                self.allocator.free(owned_key);
                return .{ .ctx = self, .invoke = noopInvoke };
            };
            slot.tag_reader = tag_reader;
            if (kind == .tag and tag.len != 0) slot.tag = self.allocator.dupe(u8, tag) catch "";
            self.nav_slots.put(owned_key, slot) catch {
                self.allocator.destroy(slot);
                self.allocator.free(owned_key);
                return .{ .ctx = self, .invoke = noopInvoke };
            };
            return .{ .ctx = slot, .invoke = NavSlot(Msg).thunk };
        }

        pub fn backClick(self: *Self, key: Key, chrome: ir.NavChrome) Click {
            return .{ .key = key, .action = self.navAction(key, .back, chrome, "", null) };
        }

        pub fn paneToggleClick(self: *Self, key: Key, chrome: ir.NavChrome) Click {
            return .{ .key = key, .action = self.navAction(key, .pane_toggle, chrome, "", null) };
        }

        pub fn navClick(self: *Self, key: Key, chrome: ir.NavChrome, tag: []const u8) Click {
            return .{ .key = key, .action = self.navAction(key, .tag, chrome, tag, null) };
        }

        pub fn navInvokedTagArgs(_: PayloadSink, _: ?*anyopaque, args: ?*anyopaque) read_mod.Text {
            return read_mod.navInvokedTagOf(args);
        }

        pub fn navTagClick(self: *Self, key: Key, chrome: ir.NavChrome, tag_reader: *const fn (PayloadSink, ?*anyopaque, ?*anyopaque) read_mod.Text) Click {
            return .{ .key = key, .action = self.navAction(key, .tag_from_args, chrome, "", tag_reader) };
        }

        pub fn textChanged(
            self: *Self,
            key: Key,
            comptime make: *const fn (text: []const u8) Msg,
        ) Click {
            const S = struct {
                fn fill(_: PayloadSink, sender: ?*anyopaque) Msg {
                    const t = @import("read.zig").textOf(sender);
                    return make(t.slice());
                }
            };
            return .{ .key = key, .action = self.payload(key, S.fill) };
        }

        pub fn valueChanged(
            self: *Self,
            key: Key,
            comptime make: *const fn (value: f64) Msg,
        ) Click {
            const S = struct {
                fn fill(_: PayloadSink, sender: ?*anyopaque) Msg {
                    return make(@import("read.zig").valueOf(sender));
                }
            };
            return .{ .key = key, .action = self.payload(key, S.fill) };
        }

        pub fn selectionChanged(
            self: *Self,
            key: Key,
            comptime make: *const fn (index: i32) Msg,
        ) Click {
            const S = struct {
                fn fill(_: PayloadSink, sender: ?*anyopaque) Msg {
                    return make(@import("read.zig").indexOf(sender));
                }
            };
            return .{ .key = key, .action = self.payload(key, S.fill) };
        }

        pub fn gridViewSelectionChanged(
            self: *Self,
            key: Key,
            comptime make: *const fn (count: ?u32) Msg,
        ) Click {
            const S = struct {
                fn fill(_: PayloadSink, sender: ?*anyopaque) Msg {
                    return make(@import("read.zig").listViewSelectedItemsCountOf(sender));
                }
            };
            return .{ .key = key, .action = self.payload(key, S.fill) };
        }

        pub fn scrollViewerViewChanged(
            self: *Self,
            key: Key,
            comptime make: *const fn (zoom: f64) Msg,
        ) Action {
            const S = struct {
                fn fill(_: PayloadSink, sender: ?*anyopaque) Msg {
                    return make(@floatCast(read_mod.scrollViewerZoomFactorOf(sender)));
                }
            };
            return self.payload(key, S.fill);
        }

        pub fn scrollViewerViewChangedIntermediate(
            self: *Self,
            key: Key,
            comptime make: *const fn (is_intermediate: ?bool) Msg,
        ) Action {
            const S = struct {
                fn fill_args(_: PayloadSink, _: ?*anyopaque, args: ?*anyopaque) Msg {
                    return make(read_mod.scrollViewerIsIntermediateOf(args));
                }
            };
            return self.payloadArgs(key, S.fill_args);
        }

        pub fn itemsRepeaterSizeChanged(
            self: *Self,
            key: Key,
            comptime make: *const fn (width: f64) Msg,
        ) Action {
            const S = struct {
                fn fill(_: PayloadSink, sender: ?*anyopaque) Msg {
                    return make(read_mod.actualWidthOf(sender));
                }
            };
            return self.payload(key, S.fill);
        }

        pub fn scrollViewerManipulationCompleted(self: *Self, key: Key, msg: Msg) Action {
            return self.bind(key, .primary, msg);
        }

        pub fn textSubmitted(
            self: *Self,
            key: Key,
            comptime make: *const fn (text: []const u8) Msg,
        ) Click {
            const S = struct {
                fn fill(_: PayloadSink, _: ?*anyopaque, args: ?*anyopaque) Msg {
                    const t = @import("read.zig").comboBoxTextSubmittedTextOf(args);
                    return make(t.slice());
                }
            };
            return .{ .key = key, .action = self.payloadArgs(key, S.fill) };
        }

        pub fn text(self: *Self, value: []const u8) View {
            _ = self;
            return factories.text(value);
        }

        pub const TextConfig = factories.TextConfig;

        pub fn textFull(self: *Self, cfg: TextConfig) View {
            _ = self;
            return factories.textFull(cfg);
        }

        fn rampText(self: *Self, value: []const u8, comptime style_key: []const u8) View {
            _ = self;
            return factories.text(value).styled(.{ .apply_style = style_key });
        }
        pub fn titleText(self: *Self, value: []const u8) View {
            return self.rampText(value, "TitleTextBlockStyle");
        }
        pub fn subtitle(self: *Self, value: []const u8) View {
            return self.rampText(value, "SubtitleTextBlockStyle");
        }
        pub fn heading(self: *Self, value: []const u8) View {
            return self.rampText(value, "TitleTextBlockStyle");
        }
        pub fn subheading(self: *Self, value: []const u8) View {
            return self.rampText(value, "SubtitleTextBlockStyle");
        }
        pub fn body(self: *Self, value: []const u8) View {
            return self.rampText(value, "BodyTextBlockStyle");
        }
        pub fn bodyStrong(self: *Self, value: []const u8) View {
            return self.rampText(value, "BodyStrongTextBlockStyle");
        }
        pub fn bodyLarge(self: *Self, value: []const u8) View {
            return self.rampText(value, "BodyLargeTextBlockStyle");
        }
        pub fn titleLarge(self: *Self, value: []const u8) View {
            return self.rampText(value, "TitleLargeTextBlockStyle");
        }
        pub fn display(self: *Self, value: []const u8) View {
            return self.rampText(value, "DisplayTextBlockStyle");
        }
        pub fn caption(self: *Self, value: []const u8) View {
            return self.rampText(value, "CaptionTextBlockStyle");
        }

        pub fn vstack(self: *Self, spacing: f64, children: anytype) View {
            return self.stackNode(null, spacing, .vertical, self.asChildren(children));
        }

        pub fn hstack(self: *Self, spacing: f64, children: anytype) View {
            return self.stackNode(null, spacing, .horizontal, self.asChildren(children));
        }

        fn stackNode(self: *Self, key: Key, spacing: f64, orientation: gen_controls.Orientation, children: []const View) View {
            const props = [_]ir.GeneratedProp{
                .{ .slot = gen_controls.Prop.stack_panel.spacing, .value = .{ .number = spacing } },
                .{ .slot = gen_controls.Prop.stack_panel.orientation, .value = .{ .flag = @backingInt(orientation) } },
            };
            const kids = [_]view_mod.GeneratedChild{
                .{ .slot = 0, .views = self.list(children) },
            };
            return self.generatedNode(key, gen_controls.Desc.stack_panel, &props, &kids);
        }

        pub fn button(self: *Self, label: []const u8, on_click: ?Msg) View {
            const content = self.child(self.text(label));
            return factories.button(content, if (on_click) |m| self.click(m) else null);
        }

        pub fn buttonPayload(self: *Self, label: []const u8, handler: Click) View {
            const content = self.child(self.text(label));
            return factories.button(content, handler);
        }

        pub fn buttonWith(self: *Self, content: View, on_click: ?Msg) View {
            const c = self.child(content);
            return factories.button(c, if (on_click) |m| self.click(m) else null);
        }

        pub const ButtonFullConfig = factories.ButtonFullConfig;

        pub fn buttonFull(self: *Self, label: []const u8, cfg: ButtonFullConfig) View {
            return self.buttonWithFull(self.text(label), cfg);
        }

        pub fn buttonWithFull(self: *Self, content: View, cfg: ButtonFullConfig) View {
            return factories.buttonFull(self.child(content), cfg);
        }

        pub fn buttonWithFlyout(self: *Self, content: View, flyout_view: View, on_click: ?Msg) View {
            return factories.buttonWithFlyout(self.child(content), self.child(flyout_view), if (on_click) |m| self.click(m) else null);
        }

        pub fn textBox(self: *Self, value: []const u8, on_text_changed: ?Msg) View {
            return factories.textBox(value, if (on_text_changed) |m| self.click(m) else null);
        }

        pub fn textBoxPayload(_: *Self, value: []const u8, handler: Click) View {
            return factories.textBox(value, handler);
        }

        pub const TextBoxConfig = factories.TextBoxConfig;

        pub fn textBoxConfig(self: *Self, cfg: TextBoxConfig) View {
            var owned = cfg;
            owned.header = self.dupeString(cfg.header);
            return factories.textBoxConfig(owned);
        }

        pub const TextBoxFullConfig = factories.TextBoxFullConfig;

        pub fn textBoxFull(self: *Self, cfg: TextBoxFullConfig) View {
            var owned = cfg;
            owned.value = self.allocator.dupe(u8, cfg.value) catch cfg.value;
            owned.placeholder_text = self.dupeString(cfg.placeholder_text);
            owned.header = self.dupeString(cfg.header);
            return factories.textBoxFull(owned);
        }

        pub fn checkBox(self: *Self, label: []const u8, on_checked: ?Msg, on_unchecked: ?Msg) View {
            return factories.checkBox(self.child(self.text(label)), if (on_checked) |m| self.click(m) else null, if (on_unchecked) |m| self.click(m) else null);
        }

        pub fn checkBoxPayload(self: *Self, label: []const u8, on_checked: Click, on_unchecked: Click) View {
            return factories.checkBox(self.child(self.text(label)), on_checked, on_unchecked);
        }

        pub const CheckBoxConfig = struct {
            key: Key = null,
            label: []const u8 = "",
            on_checked: ?Msg = null,
            on_unchecked: ?Msg = null,
            on_indeterminate: ?Msg = null,
        };

        pub fn checkBoxConfig(self: *Self, cfg: CheckBoxConfig) View {
            return .{ .check_box = .{
                .key = cfg.key,
                .content = self.child(self.text(cfg.label)),
                .on_checked = if (cfg.on_checked) |m| self.click(m).action else null,
                .on_unchecked = if (cfg.on_unchecked) |m| self.click(m).action else null,
                .on_indeterminate = if (cfg.on_indeterminate) |m| self.click(m).action else null,
            } };
        }

        pub const CheckBoxFullConfig = factories.CheckBoxFullConfig;

        pub fn checkBoxFull(self: *Self, label: []const u8, cfg: CheckBoxFullConfig) View {
            return factories.checkBoxFull(self.child(self.text(label)), cfg);
        }

        pub fn radioButton(self: *Self, label: []const u8, on_checked: ?Msg, on_unchecked: ?Msg) View {
            return factories.radioButton(self.child(self.text(label)), if (on_checked) |m| self.click(m) else null, if (on_unchecked) |m| self.click(m) else null);
        }

        pub const RadioButtonFullConfig = factories.RadioButtonFullConfig;

        pub fn radioButtonFull(self: *Self, label: []const u8, cfg: RadioButtonFullConfig) View {
            return factories.radioButtonFull(self.child(self.text(label)), cfg);
        }

        pub fn toggleSwitch(self: *Self, on_toggled: ?Msg) View {
            return factories.toggleSwitch(if (on_toggled) |m| self.click(m) else null);
        }

        pub fn toggleSwitchPayload(_: *Self, handler: Click) View {
            return factories.toggleSwitch(handler);
        }

        pub fn toggleSwitchWith(self: *Self, on_toggled: ?Msg, cfg: view_mod.ToggleSwitchConfig) View {
            return factories.toggleSwitchWith(if (on_toggled) |m| self.click(m) else null, self.dupeToggleConfig(cfg));
        }

        pub fn toggleSwitchWithPayload(self: *Self, handler: Click, cfg: view_mod.ToggleSwitchConfig) View {
            return factories.toggleSwitchWith(handler, self.dupeToggleConfig(cfg));
        }

        pub const ToggleSwitchFullConfig = factories.ToggleSwitchFullConfig;

        pub fn toggleSwitchFull(self: *Self, cfg: ToggleSwitchFullConfig) View {
            var owned = cfg;
            owned.header = self.dupeString(cfg.header);
            owned.on_content = self.dupeString(cfg.on_content);
            owned.off_content = self.dupeString(cfg.off_content);
            return factories.toggleSwitchFull(owned);
        }

        fn dupeString(self: *Self, s: ?[]const u8) ?[]const u8 {
            if (s) |v| return self.allocator.dupe(u8, v) catch v;
            return null;
        }

        fn dupeToggleConfig(self: *Self, cfg: view_mod.ToggleSwitchConfig) view_mod.ToggleSwitchConfig {
            return .{
                .header = self.dupeString(cfg.header),
                .on_content = self.dupeString(cfg.on_content),
                .off_content = self.dupeString(cfg.off_content),
            };
        }

        pub fn slider(self: *Self, on_value_changed: ?Msg) View {
            return factories.slider(if (on_value_changed) |m| self.click(m) else null);
        }

        pub fn sliderPayload(_: *Self, handler: Click) View {
            return factories.slider(handler);
        }

        pub const SliderFullConfig = factories.SliderFullConfig;

        pub fn sliderFull(self: *Self, cfg: SliderFullConfig) View {
            _ = self;
            return factories.sliderFull(cfg);
        }

        fn titleBarNode(self: *Self, key: Key, cfg: TitleBarConfig, back_action: ?Action, pane_action: ?Action) View {
            var kids: [4]view_mod.GeneratedChild = undefined;
            var n: usize = 0;
            if (cfg.content) |v| {
                kids[n] = .{ .slot = 0, .view = self.child(v) };
                n += 1;
            }
            if (cfg.left_header) |v| {
                kids[n] = .{ .slot = 1, .view = self.child(v) };
                n += 1;
            }
            if (cfg.right_header) |v| {
                kids[n] = .{ .slot = 2, .view = self.child(v) };
                n += 1;
            }
            if (cfg.icon) |v| {
                kids[n] = .{ .slot = 3, .view = self.child(v) };
                n += 1;
            } else if (cfg.icon_uri) |uri| {
                if (uri.len != 0) {
                    const src = self.imageIconSource(.{ .image_source = uri });
                    kids[n] = .{ .slot = 3, .view = self.child(src) };
                    n += 1;
                }
            }
            const nav_can_back: ?bool = if (cfg.navigation) |nav| nav.can_go_back(nav.ctx) else null;
            const back_visible = cfg.back_button_visible orelse (nav_can_back orelse false);
            const back_enabled = cfg.back_button_enabled orelse (nav_can_back orelse true);
            const pane_toggle = cfg.pane_toggle_visible orelse false;
            var props: [6]ir.GeneratedProp = undefined;
            var pn: usize = 0;
            props[pn] = .{ .slot = gen_controls.Prop.title_bar.title, .value = .{ .text = cfg.title } };
            pn += 1;
            props[pn] = .{ .slot = gen_controls.Prop.title_bar.subtitle, .value = .{ .text = cfg.subtitle } };
            pn += 1;
            props[pn] = .{ .slot = gen_controls.Prop.title_bar.is_back_button_visible, .value = .{ .flag = @intFromBool(back_visible) } };
            pn += 1;
            props[pn] = .{ .slot = gen_controls.Prop.title_bar.is_back_button_enabled, .value = .{ .flag = @intFromBool(back_enabled) } };
            pn += 1;
            props[pn] = .{ .slot = gen_controls.Prop.title_bar.is_pane_toggle_button_visible, .value = .{ .flag = @intFromBool(pane_toggle) } };
            pn += 1;
            if (cfg.auto_refresh_drag_regions) |refresh| {
                props[pn] = .{ .slot = gen_controls.Prop.title_bar.auto_refresh_drag_regions, .value = .{ .flag = @intFromBool(refresh) } };
                pn += 1;
            }
            var v = self.generatedNode(key, gen_controls.Desc.title_bar, props[0..pn], kids[0..n]);
            var evs_buf: [2]View.GeneratedEvent = undefined;
            var en: usize = 0;
            if (back_action) |a| {
                evs_buf[en] = .{ .event = .title_back_requested, .action = a };
                en += 1;
            }
            if (pane_action) |a| {
                evs_buf[en] = .{ .event = .title_pane_toggle_requested, .action = a };
                en += 1;
            }
            if (en != 0) v.generated.events = self.aa().dupe(View.GeneratedEvent, evs_buf[0..en]) catch return v;
            return v;
        }

        fn titleBarBindRef(self: *Self, slot: *ir.RefSlot, height_option: ?window_mod.Window.TitleBarHeight) void {
            self.hooks.requestTitleBar(slot, if (height_option) |o| @backingInt(o) else null);
        }

        pub fn titleBar(self: *Self, key: Key, cfg: TitleBarConfig) View {
            const slot = self.useRef(?*ir.RefSlot, key, null);
            if (slot.value == null) slot.value = self.elementRef();
            var back_action: ?Action = null;
            var pane_action: ?Action = cfg.pane_toggle_action;
            if (cfg.navigation) |nav| {
                const bk = self.backClick(key, nav);
                back_action = bk.action;
                if (pane_action == null and nav.toggle_pane != null) {
                    var pane_key_buf: [64]u8 = undefined;
                    const pane_key: Key = if (key) |k|
                        std.fmt.bufPrint(&pane_key_buf, "{s}#pane", .{k}) catch null
                    else
                        null;
                    pane_action = self.paneToggleClick(pane_key, nav).action;
                }
            }
            const v = self.ref(self.titleBarNode(key, cfg, back_action, pane_action), slot.value.?);
            self.titleBarBindRef(slot.value.?, cfg.height_option);
            return v;
        }

        pub fn grid(self: *Self, rows: []const view_mod.GridLength, columns: []const view_mod.GridLength, children: anytype) View {
            return factories.grid(rows, columns, self.asChildren(children));
        }

        pub fn gridTemplate(self: *Self, comptime rows: []const u8, comptime columns: []const u8, children: anytype) View {
            return factories.gridTemplate(rows, columns, self.asChildren(children));
        }

        pub const GridFullConfig = factories.GridFullConfig;

        pub fn gridFull(self: *Self, rows: []const view_mod.GridLength, columns: []const view_mod.GridLength, children: anytype, cfg: GridFullConfig) View {
            return factories.gridFull(rows, columns, self.asChildren(children), cfg);
        }

        pub fn scrollViewer(self: *Self, content: View) View {
            return factories.scrollViewer(self.child(content));
        }

        pub const ScrollViewerFullConfig = factories.ScrollViewerFullConfig;

        pub fn scrollViewerFull(self: *Self, content: View, cfg: ScrollViewerFullConfig) View {
            return factories.scrollViewerFull(self.child(content), cfg);
        }

        pub fn comboBox(self: *Self, items: []const []const u8, on_selection_changed: ?Msg) View {
            return factories.comboBox(self.listStr(items), if (on_selection_changed) |m| self.click(m) else null);
        }

        pub fn comboBoxPayload(self: *Self, items: []const []const u8, handler: Click) View {
            return factories.comboBox(self.listStr(items), handler);
        }

        pub fn comboBoxWithPayload(self: *Self, items: []const []const u8, handler: Click, cfg: view_mod.ComboBoxConfig) View {
            return factories.comboBoxWith(self.listStr(items), handler, .{
                .header = self.dupeString(cfg.header),
                .placeholder_text = self.dupeString(cfg.placeholder_text),
                .is_editable = cfg.is_editable,
                .display_member_path = self.dupeString(cfg.display_member_path),
                .selected_value_path = self.dupeString(cfg.selected_value_path),
                .on_text_submitted = cfg.on_text_submitted,
            });
        }

        pub fn comboBoxWith(self: *Self, items: []const []const u8, on_selection_changed: ?Msg, cfg: view_mod.ComboBoxConfig) View {
            return factories.comboBoxWith(self.listStr(items), if (on_selection_changed) |m| self.click(m) else null, .{
                .header = self.dupeString(cfg.header),
                .placeholder_text = self.dupeString(cfg.placeholder_text),
                .is_editable = cfg.is_editable,
                .display_member_path = self.dupeString(cfg.display_member_path),
                .selected_value_path = self.dupeString(cfg.selected_value_path),
                .on_text_submitted = cfg.on_text_submitted,
            });
        }

        pub fn comboBoxWithCellsPayload(
            self: *Self,
            items: []const []const u8,
            builder: view_mod.CellBuilder,
            handler: Click,
            cfg: view_mod.ComboBoxConfig,
        ) View {
            return factories.comboBoxWithCells(self.listStr(items), builder.erase(), handler, .{
                .header = self.dupeString(cfg.header),
                .placeholder_text = self.dupeString(cfg.placeholder_text),
                .is_editable = cfg.is_editable,
                .display_member_path = self.dupeString(cfg.display_member_path),
                .selected_value_path = self.dupeString(cfg.selected_value_path),
                .on_text_submitted = cfg.on_text_submitted,
            });
        }

        pub fn comboBoxWithCells(
            self: *Self,
            items: []const []const u8,
            builder: view_mod.CellBuilder,
            on_selection_changed: ?Msg,
            cfg: view_mod.ComboBoxConfig,
        ) View {
            return factories.comboBoxWithCells(self.listStr(items), builder.erase(), if (on_selection_changed) |m| self.click(m) else null, .{
                .header = self.dupeString(cfg.header),
                .placeholder_text = self.dupeString(cfg.placeholder_text),
                .is_editable = cfg.is_editable,
                .display_member_path = self.dupeString(cfg.display_member_path),
                .selected_value_path = self.dupeString(cfg.selected_value_path),
                .on_text_submitted = cfg.on_text_submitted,
            });
        }

        pub fn image(self: *Self, source: []const u8) View {
            _ = self;
            return factories.image(source);
        }

        pub const ImageFullConfig = factories.ImageFullConfig;

        pub fn imageFull(self: *Self, cfg: ImageFullConfig) View {
            var owned = cfg;
            owned.source = self.allocator.dupe(u8, cfg.source) catch cfg.source;
            owned.image_source = self.dupeString(cfg.image_source);
            return factories.imageFull(owned);
        }

        pub fn navigationView(self: *Self, key: Key, cfg: NavigationViewConfig) View {
            return self.navigationViewNode(key, cfg);
        }

        fn navigationViewNode(self: *Self, key: Key, cfg: NavigationViewConfig) View {
            const arena = self.aa();
            var props_buf: [17]ir.GeneratedProp = undefined;
            var n: usize = 0;
            const flag = struct {
                fn opt(b: bool) ir.Value {
                    return .{ .flag = @intFromBool(b) };
                }
            };
            const pane_open: ?bool = cfg.is_pane_open orelse blk: {
                if (cfg.navigation) |nav| {
                    if (nav.is_pane_open) |read_pane| break :blk read_pane(nav.ctx);
                }
                break :blk null;
            };
            if (pane_open) |v| {
                props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.is_pane_open, .value = flag.opt(v) };
                n += 1;
            }
            if (cfg.is_settings_visible) |v| {
                props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.is_settings_visible, .value = flag.opt(v) };
                n += 1;
            }
            if (cfg.is_pane_toggle_button_visible) |v| {
                props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.is_pane_toggle_button_visible, .value = flag.opt(v) };
                n += 1;
            }
            if (cfg.pane_display_mode) |v| {
                props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.pane_display_mode, .value = .{ .flag = @backingInt(v) } };
                n += 1;
            }
            const nav_can_back: ?bool = if (cfg.navigation) |nav| nav.can_go_back(nav.ctx) else null;
            if (cfg.is_back_button_visible) |v| {
                props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.is_back_button_visible, .value = .{ .flag = @backingInt(v) } };
                n += 1;
            } else if (nav_can_back) |can_back| {
                props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.is_back_button_visible, .value = .{ .flag = @backingInt(if (can_back) gen_controls.NavigationViewBackButtonVisible.auto else gen_controls.NavigationViewBackButtonVisible.collapsed) } };
                n += 1;
            }
            if (cfg.is_back_enabled) |v| {
                props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.is_back_enabled, .value = flag.opt(v) };
                n += 1;
            } else if (nav_can_back) |can_back| {
                props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.is_back_enabled, .value = flag.opt(can_back) };
                n += 1;
            }
            if (cfg.pane_title) |t| {
                props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.pane_title, .value = .{ .text = t } };
                n += 1;
            }
            if (cfg.open_pane_length) |v| {
                props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.open_pane_length, .value = .{ .number = v } };
                n += 1;
            }
            if (cfg.compact_pane_length) |v| {
                props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.compact_pane_length, .value = .{ .number = v } };
                n += 1;
            }
            if (cfg.compact_mode_threshold) |v| {
                props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.compact_mode_threshold_width, .value = .{ .number = v } };
                n += 1;
            }
            if (cfg.expanded_mode_threshold) |v| {
                props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.expanded_mode_threshold_width, .value = .{ .number = v } };
                n += 1;
            }
            if (cfg.selection_follows_focus) |v| {
                props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.selection_follows_focus, .value = .{ .flag = @backingInt(v) } };
                n += 1;
            }
            if (cfg.always_show_header) |v| {
                props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.always_show_header, .value = flag.opt(v) };
                n += 1;
            }
            if (cfg.is_tab_stop) |v| {
                props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.is_tab_stop, .value = flag.opt(v) };
                n += 1;
            }
            props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.menu_items_source, .value = .{ .nav_items = arena.dupe(View.NavItem, cfg.items) catch &.{} } };
            n += 1;
            props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.selected_item, .value = .{ .flag = cfg.selected } };
            n += 1;
            if (cfg.footer_items.len != 0) {
                props_buf[n] = .{ .slot = gen_controls.Prop.navigation_view.footer_menu_items_source, .value = .{ .nav_items = arena.dupe(View.NavItem, cfg.footer_items) catch &.{} } };
                n += 1;
            }

            var kids: [7]view_mod.GeneratedChild = undefined;
            var kn: usize = 0;
            if (cfg.content) |v| {
                kids[kn] = .{ .slot = 0, .view = self.child(v) };
                kn += 1;
            }
            if (cfg.pane_footer) |v| {
                kids[kn] = .{ .slot = 1, .view = self.child(v) };
                kn += 1;
            }
            if (cfg.header) |v| {
                kids[kn] = .{ .slot = 2, .view = self.child(v) };
                kn += 1;
            }
            if (cfg.pane_header) |v| {
                kids[kn] = .{ .slot = 3, .view = self.child(v) };
                kn += 1;
            }
            if (cfg.pane_custom_content) |v| {
                kids[kn] = .{ .slot = 4, .view = self.child(v) };
                kn += 1;
            }
            if (cfg.auto_suggest_box) |v| {
                kids[kn] = .{ .slot = 5, .view = self.child(v) };
                kn += 1;
            }
            if (cfg.content_overlay) |v| {
                kids[kn] = .{ .slot = 6, .view = self.child(v) };
                kn += 1;
            }

            var v = self.generatedNode(null, gen_controls.Desc.navigation_view, props_buf[0..n], kids[0..kn]);
            if (key) |k| v.generated.key = k;

            var evs_buf: [3]View.GeneratedEvent = undefined;
            var en: usize = 0;
            if (cfg.on_item_invoked) |c| {
                evs_buf[en] = .{ .event = .item_invoked, .action = c.action };
                en += 1;
            }
            if (cfg.on_selection_changed) |a| {
                evs_buf[en] = .{ .event = .navigation_view_selection_changed, .action = a };
                en += 1;
            }
            if (cfg.navigation) |nav| {
                const back = self.backClick(key, nav);
                evs_buf[en] = .{ .event = .nav_back_requested, .action = back.action };
                en += 1;
            }
            if (en != 0) v.generated.events = arena.dupe(View.GeneratedEvent, evs_buf[0..en]) catch &.{};
            return v;
        }

        pub fn infoBarWithSeverity(self: *Self, title: []const u8, message: []const u8, severity: gen_controls.InfoBarSeverity) View {
            return self.generatedNode(null, gen_controls.Desc.info_bar, &.{
                .{ .slot = gen_controls.Prop.info_bar.title, .value = .{ .text = title } },
                .{ .slot = gen_controls.Prop.info_bar.message, .value = .{ .text = message } },
                .{ .slot = gen_controls.Prop.info_bar.severity, .value = .{ .flag = @backingInt(severity) } },
                .{ .slot = gen_controls.Prop.info_bar.is_open, .value = .{ .flag = 1 } },
                .{ .slot = gen_controls.Prop.info_bar.is_closable, .value = .{ .flag = 1 } },
            }, &.{});
        }

        pub fn infoBar(self: *Self, title: []const u8, message: []const u8) View {
            return self.infoBarWithSeverity(title, message, .informational);
        }

        pub const InfoBarConfig = struct {
            severity: gen_controls.InfoBarSeverity = .informational,
            is_open: bool = true,
            is_closable: bool = true,
            is_icon_visible: ?bool = null,
            content: ?View = null,
            action_button: ?View = null,
            icon_source: ?View = null,
            on_closing: ?Msg = null,
            on_closed: ?Msg = null,
        };

        pub fn infoBarWith(self: *Self, title: []const u8, message: []const u8, cfg: InfoBarConfig) View {
            var p: [6]ir.GeneratedProp = undefined;
            var n: usize = 0;
            p[n] = .{ .slot = gen_controls.Prop.info_bar.title, .value = .{ .text = title } };
            n += 1;
            p[n] = .{ .slot = gen_controls.Prop.info_bar.message, .value = .{ .text = message } };
            n += 1;
            p[n] = .{ .slot = gen_controls.Prop.info_bar.severity, .value = .{ .flag = @backingInt(cfg.severity) } };
            n += 1;
            p[n] = .{ .slot = gen_controls.Prop.info_bar.is_open, .value = .{ .flag = if (cfg.is_open) 1 else 0 } };
            n += 1;
            p[n] = .{ .slot = gen_controls.Prop.info_bar.is_closable, .value = .{ .flag = if (cfg.is_closable) 1 else 0 } };
            n += 1;
            if (cfg.is_icon_visible) |v| {
                p[n] = .{ .slot = gen_controls.Prop.info_bar.is_icon_visible, .value = .{ .flag = if (v) 1 else 0 } };
                n += 1;
            }
            var kids: [3]view_mod.GeneratedChild = undefined;
            var kn: usize = 0;
            if (cfg.content) |v| {
                kids[kn] = .{ .slot = 0, .view = self.child(v) };
                kn += 1;
            }
            if (cfg.action_button) |v| {
                kids[kn] = .{ .slot = 1, .view = self.child(v) };
                kn += 1;
            }
            if (cfg.icon_source) |v| {
                kids[kn] = .{ .slot = 2, .view = self.child(v) };
                kn += 1;
            }
            var out = self.generatedNode(null, gen_controls.Desc.info_bar, p[0..n], kids[0..kn]);
            var evs: [2]View.GeneratedEvent = undefined;
            var en: usize = 0;
            if (cfg.on_closing) |m| {
                evs[en] = .{ .event = .info_bar_closing, .action = self.click(m).action };
                en += 1;
            }
            if (cfg.on_closed) |m| {
                evs[en] = .{ .event = .info_bar_closed, .action = self.click(m).action };
                en += 1;
            }
            if (en != 0) out = self.withEvents(out, evs[0..en]);
            return out;
        }

        pub const InfoBarPayloadConfig = struct {
            severity: gen_controls.InfoBarSeverity = .informational,
            is_open: bool = true,
            is_closable: bool = true,
            is_icon_visible: ?bool = null,
            content: ?View = null,
            action_button: ?View = null,
            icon_source: ?View = null,
            on_closing: ?Click = null,
            on_closed: ?Click = null,
        };

        pub fn infoBarPayloadWith(self: *Self, title: []const u8, message: []const u8, cfg: InfoBarPayloadConfig) View {
            var p: [6]ir.GeneratedProp = undefined;
            var n: usize = 0;
            p[n] = .{ .slot = gen_controls.Prop.info_bar.title, .value = .{ .text = title } };
            n += 1;
            p[n] = .{ .slot = gen_controls.Prop.info_bar.message, .value = .{ .text = message } };
            n += 1;
            p[n] = .{ .slot = gen_controls.Prop.info_bar.severity, .value = .{ .flag = @backingInt(cfg.severity) } };
            n += 1;
            p[n] = .{ .slot = gen_controls.Prop.info_bar.is_open, .value = .{ .flag = if (cfg.is_open) 1 else 0 } };
            n += 1;
            p[n] = .{ .slot = gen_controls.Prop.info_bar.is_closable, .value = .{ .flag = if (cfg.is_closable) 1 else 0 } };
            n += 1;
            if (cfg.is_icon_visible) |v| {
                p[n] = .{ .slot = gen_controls.Prop.info_bar.is_icon_visible, .value = .{ .flag = if (v) 1 else 0 } };
                n += 1;
            }
            var kids: [3]view_mod.GeneratedChild = undefined;
            var kn: usize = 0;
            if (cfg.content) |v| {
                kids[kn] = .{ .slot = 0, .view = self.child(v) };
                kn += 1;
            }
            if (cfg.action_button) |v| {
                kids[kn] = .{ .slot = 1, .view = self.child(v) };
                kn += 1;
            }
            if (cfg.icon_source) |v| {
                kids[kn] = .{ .slot = 2, .view = self.child(v) };
                kn += 1;
            }
            var out = self.generatedNode(null, gen_controls.Desc.info_bar, p[0..n], kids[0..kn]);
            var evs: [2]View.GeneratedEvent = undefined;
            var en: usize = 0;
            if (cfg.on_closing) |c| {
                if (c.action) |a| {
                    evs[en] = .{ .event = .info_bar_closing, .action = a };
                    en += 1;
                }
            }
            if (cfg.on_closed) |c| {
                if (c.action) |a| {
                    evs[en] = .{ .event = .info_bar_closed, .action = a };
                    en += 1;
                }
            }
            if (en != 0) out = self.withEvents(out, evs[0..en]);
            return out;
        }

        pub const ItemsViewLayout = enum { stack, uniform_grid };

        pub fn listView(self: *Self, items: []const []const u8) View {
            return factories.listView(self.listStr(items));
        }

        pub const ListViewFullConfig = factories.ListViewFullConfig;

        pub fn listViewFull(self: *Self, items: []const []const u8, cfg: ListViewFullConfig) View {
            return factories.listViewFull(self.listStr(items), cfg);
        }

        pub fn listViewSelection(self: *Self, items: []const []const u8, mode: i32) View {
            return factories.listView(self.listStr(items)).withSelectionMode(mode);
        }

        pub fn listViewTwoLine(
            self: *Self,
            items: []const []const u8,
            mode: i32,
            on_change: ?Action,
        ) View {
            var v = factories.listView(self.listStr(items));
            v.list_view.selection_mode = mode;
            v.list_view.template = "two_line";
            if (on_change) |action| {
                const one = [_]View.GeneratedEvent{.{ .event = .selection_changed, .action = action }};
                v.list_view.events = self.aa().dupe(View.GeneratedEvent, &one) catch &.{};
            }
            return v;
        }

        pub fn listViewWithCells(
            self: *Self,
            items: []const []const u8,
            builder: view_mod.CellBuilder,
            mode: i32,
            on_change: ?Action,
        ) View {
            var v = factories.listView(self.listStr(items));
            v.list_view.selection_mode = mode;
            v.list_view.builder = builder;
            if (on_change) |action| {
                const one = [_]View.GeneratedEvent{.{ .event = .selection_changed, .action = action }};
                v.list_view.events = self.aa().dupe(View.GeneratedEvent, &one) catch &.{};
            }
            return v;
        }

        pub const ListViewDragActions = struct {
            on_drag_items_starting: ?Action = null,
            on_drag_enter: ?Action = null,
            on_drag_over: ?Action = null,
            on_drop: ?Action = null,
        };

        pub fn listViewWithDragEvents(
            self: *Self,
            items: []const []const u8,
            cfg: factories.ListViewFullConfig,
            actions: ListViewDragActions,
        ) View {
            var v = factories.listViewFull(items, cfg);
            v.list_view.style.can_drag_items = cfg.can_drag_items;
            v.list_view.style.can_reorder_items = cfg.can_reorder_items;
            var buf: [4]View.GeneratedEvent = undefined;
            var n: usize = 0;
            if (actions.on_drag_items_starting) |a| {
                buf[n] = .{ .event = .drag_items_starting, .action = a };
                n += 1;
            }
            if (actions.on_drag_enter) |a| {
                buf[n] = .{ .event = .drag_enter, .action = a };
                n += 1;
            }
            if (actions.on_drag_over) |a| {
                buf[n] = .{ .event = .drag_over, .action = a };
                n += 1;
            }
            if (actions.on_drop) |a| {
                buf[n] = .{ .event = .drop, .action = a };
                n += 1;
            }
            if (n != 0) v.list_view.events = self.aa().dupe(View.GeneratedEvent, buf[0..n]) catch &.{};
            return v;
        }

        pub fn listStr(self: *Self, items: []const []const u8) []const []const u8 {
            return self.aa().dupe([]const u8, items) catch &.{};
        }

        pub fn treeNodes(self: *Self, nodes: []const ir.TreeNodeSpec) []const ir.TreeNodeSpec {
            return self.aa().dupe(ir.TreeNodeSpec, nodes) catch &.{};
        }

        pub fn keyedItemsValue(self: *Self, items: []const []const u8, selector: ?view_mod.KeySelector) ir.Value {
            const copied = self.listStr(items);
            const keys = self.aa().alloc([]const u8, items.len) catch return .{ .items = copied };
            if (selector) |sel| {
                for (items, 0..) |item, i| {
                    const k = sel.select(sel.ctx, i, item, self.aa()) catch "";
                    keys[i] = if (k.len == 0)
                        std.fmt.allocPrint(self.aa(), "__pos_{d}", .{i}) catch copied[i]
                    else
                        k;
                }
            } else {
                for (items, 0..) |_, i| keys[i] = std.fmt.allocPrint(self.aa(), "{d}", .{i}) catch "";
            }
            return .{ .keyed_items = .{ .items = copied, .keys = keys } };
        }

        pub fn keyedItemsWithPayloadValue(
            self: *Self,
            items: []const []const u8,
            selector: ?view_mod.KeySelector,
            payloads: []const ir.CellPayload,
        ) ir.Value {
            var v = self.keyedItemsValue(items, selector);
            if (v != .keyed_items) return v;
            const store = self.aa().alloc(ir.CellPayload, payloads.len) catch return v;
            for (payloads, 0..) |p, i| {
                const fs = self.aa().alloc(ir.CellField, p.fields.len) catch break;
                for (p.fields, 0..) |f, j| {
                    const nm = self.aa().dupe(u8, f.name) catch break;
                    const val: ir.CellFieldValue = switch (f.value) {
                        .text => |s| .{ .text = self.aa().dupe(u8, s) catch "" },
                        .number => |n| .{ .number = n },
                        .flag => |b| .{ .flag = b },
                    };
                    fs[j] = .{ .name = nm, .value = val };
                }
                store[i] = .{ .tag = p.tag, .fields = fs };
            }
            v.keyed_items.payloads = store;
            return v;
        }

        pub fn when(cond: bool, v: View) View {
            return factories.when(cond, v);
        }

        pub fn empty() View {
            return .{ .empty = {} };
        }
    };
}

pub const ItemsRepeaterPayloadConfig = struct {
    items: []const []const u8 = &.{},
    selector: ?view_mod.KeySelector = null,
    item_template: ?view_mod.CellBuilder = null,
    layout: ?[]const u8 = null,
    horizontal_cache_length: ?f64 = null,
    vertical_cache_length: ?f64 = null,
    payloads: []const ir.CellPayload = &.{},
};

pub const ItemsViewPayloadConfig = struct {
    items: []const []const u8 = &.{},
    selector: ?view_mod.KeySelector = null,
    item_template: ?view_mod.CellBuilder = null,
    layout: ?[]const u8 = null,
    is_item_invoked_enabled: ?bool = null,
    selection_mode: ?gen_ctrl.ItemsViewSelectionMode = null,
    payloads: []const ir.CellPayload = &.{},
};

pub const NavItemsTemplate = struct {
    items: []const view_mod.NavItemSpec = &.{},
    selector: ?view_mod.TemplateSelector = null,
    payloads: []const ir.CellPayload = &.{},
    fallback: ?view_mod.CellBuilder = null,
};

pub const TabStripSlots = struct {
    header: ?view_mod.CellBuilder = null,
    footer: ?view_mod.CellBuilder = null,
};

pub const CellViewCtxStore = struct {
    slots: SlotMap(void),
    payloads: PayloadMap(void),
    nav_slots: NavSlotMap(void),
    key_slots: KeySlotMap(void),
    focus_traps: std.StringHashMap(*FocusTrapSlot),
    hooks: hooks_mod.HookState,

    pub fn init(a: std.mem.Allocator) CellViewCtxStore {
        return .{
            .slots = SlotMap(void).init(a),
            .payloads = PayloadMap(void).init(a),
            .nav_slots = NavSlotMap(void).init(a),
            .key_slots = KeySlotMap(void).init(a),
            .focus_traps = std.StringHashMap(*FocusTrapSlot).init(a),
            .hooks = hooks_mod.HookState.init(a),
        };
    }

    pub fn deinit(self: *CellViewCtxStore, a: std.mem.Allocator) void {
        var it = self.slots.iterator();
        while (it.next()) |e| {
            a.free(e.key_ptr.*);
            a.destroy(e.value_ptr.*);
        }
        self.slots.deinit();
        var pit = self.payloads.iterator();
        while (pit.next()) |e| {
            a.free(e.key_ptr.*);
            a.destroy(e.value_ptr.*);
        }
        self.payloads.deinit();
        var nit = self.nav_slots.iterator();
        while (nit.next()) |e| {
            a.free(e.key_ptr.*);
            a.destroy(e.value_ptr.*);
        }
        self.nav_slots.deinit();
        var kit = self.key_slots.iterator();
        while (kit.next()) |e| {
            a.free(e.key_ptr.*);
            a.destroy(e.value_ptr.*);
        }
        self.key_slots.deinit();
        var fit = self.focus_traps.iterator();
        while (fit.next()) |e| {
            a.free(e.key_ptr.*);
            a.destroy(e.value_ptr.*);
        }
        self.focus_traps.deinit();
        self.hooks.deinit();
    }
};

pub const CellViewCtx = ViewCtx(void);

fn cellNoopPush(_: *anyopaque, _: void) void {}

pub fn makeCellViewCtx(a: std.mem.Allocator, arena: *std.heap.ArenaAllocator, store: *CellViewCtxStore) CellViewCtx {
    return .{
        .allocator = a,
        .arena = arena,
        .slots = &store.slots,
        .payloads = &store.payloads,
        .nav_slots = &store.nav_slots,
        .key_slots = &store.key_slots,
        .focus_traps = &store.focus_traps,
        .persisted_store = null,
        .hooks = &store.hooks,
        .sender = .{ .host = @ptrCast(store), .push = cellNoopPush, .refresh = null },
        .auto_key = 0,
        .used_i18n = false,
        .locale_override = null,
        .title = "",
    };
}

pub fn typedCellBuilder(
    comptime C: type,
    app_ctx: *C,
    comptime build: *const fn (
        *CellViewCtx,
        *C,
        i32,
        []const u8,
        std.mem.Allocator,
        view_mod.CellPayload,
    ) anyerror!View,
) view_mod.CellBuilder {
    const Thunk = struct {
        fn call(
            ctx: *anyopaque,
            index: i32,
            text: []const u8,
            arena: std.mem.Allocator,
            vctx: *anyopaque,
            payload: view_mod.CellPayload,
        ) anyerror!View {
            const c: *C = @ptrCast(@alignCast(ctx));
            const vc: *CellViewCtx = @ptrCast(@alignCast(vctx));
            return build(vc, c, index, text, arena, payload);
        }
    };
    return .{
        .ctx = app_ctx,
        .build = factories.textCell,
        .build_ex = Thunk.call,
    };
}

pub fn makeTypedCellViewCtx(comptime Msg: type, cell_ctx: *CellViewCtx) !ViewCtx(Msg) {
    const a = cell_ctx.allocator;
    const slots = try a.create(SlotMap(Msg));
    slots.* = SlotMap(Msg).init(a);
    const payloads = try a.create(PayloadMap(Msg));
    payloads.* = PayloadMap(Msg).init(a);
    const nav_slots = try a.create(NavSlotMap(Msg));
    nav_slots.* = NavSlotMap(Msg).init(a);
    const key_slots = try a.create(KeySlotMap(Msg));
    key_slots.* = KeySlotMap(Msg).init(a);

    const Noop = struct {
        fn push(_: *anyopaque, _: Msg) void {}
    };
    return .{
        .allocator = a,
        .arena = cell_ctx.arena,
        .slots = slots,
        .payloads = payloads,
        .nav_slots = nav_slots,
        .key_slots = key_slots,
        .focus_traps = cell_ctx.focus_traps,
        .persisted_store = null,
        .hooks = cell_ctx.hooks,
        .image_commands = std.array_list.Managed(ImageCommandRequest).init(a),
        .sender = .{
            .host = cell_ctx.sender.host,
            .push = Noop.push,
            .refresh = null,
            .scope = cell_ctx.active_scope,
        },
        .registry = null,
        .auto_key = 0,
        .active_scope = cell_ctx.active_scope,
        .used_i18n = false,
        .locale_override = null,
        .title = "",
    };
}

pub fn typedCellBuilderFor(
    comptime Msg: type,
    comptime C: type,
    app_ctx: *C,
    comptime build: *const fn (
        *ViewCtx(Msg),
        *C,
        i32,
        []const u8,
        std.mem.Allocator,
        view_mod.CellPayload,
    ) anyerror!View,
) view_mod.CellBuilder {
    const Thunk = struct {
        fn call(
            ctx: *anyopaque,
            index: i32,
            text: []const u8,
            arena: std.mem.Allocator,
            vctx: *anyopaque,
            payload: view_mod.CellPayload,
        ) anyerror!View {
            const c: *C = @ptrCast(@alignCast(ctx));
            const cell_vc: *CellViewCtx = @ptrCast(@alignCast(vctx));
            var typed_vc = try makeTypedCellViewCtx(Msg, cell_vc);
            return build(&typed_vc, c, index, text, arena, payload);
        }
    };
    return .{
        .ctx = app_ctx,
        .build = factories.textCell,
        .build_ex = Thunk.call,
    };
}

pub fn ComponentProps(comptime Comp: type) type {
    return if (@hasDecl(Comp, "Props")) Comp.Props else if (@hasDecl(Comp, "Input")) Comp.Input else void;
}

fn typeIdOf(comptime Comp: type) instance_mod.TypeId {
    const name = @typeName(Comp);
    var h: u64 = 0xcbf29ce484222325;
    for (name) |b| {
        h ^= b;
        h *%= 0x100000001b3;
    }
    return if (h == 0) 1 else h;
}

pub fn InstanceFor(comptime Comp: type) type {
    const Props = ComponentProps(Comp);
    const Msg = Comp.Msg;
    return struct {
        base: instance_mod.ComponentInstance,
        typed_state: Comp.State,
        typed_props: Props,
        hook_state: hooks_mod.HookState,
        render_arena: std.heap.ArenaAllocator,
        slots: SlotMap(Msg),
        payloads: PayloadMap(Msg),
        nav_slots: NavSlotMap(Msg),
        key_slots: KeySlotMap(Msg),
        focus_traps: std.StringHashMap(*FocusTrapSlot),
        vtable_storage: instance_mod.ComponentVTable,
        vctx: ViewCtx(Msg),
        backing_allocator: std.mem.Allocator,
    };
}

fn deinitInstanceSlotMaps(
    comptime Msg: type,
    slots: *SlotMap(Msg),
    payloads: *PayloadMap(Msg),
    nav_slots: *NavSlotMap(Msg),
    key_slots: *KeySlotMap(Msg),
    focus_traps: *std.StringHashMap(*FocusTrapSlot),
    a: std.mem.Allocator,
) void {
    var sit = slots.iterator();
    while (sit.next()) |e| {
        a.free(e.key_ptr.*);
        a.destroy(e.value_ptr.*);
    }
    slots.deinit();
    var pit = payloads.iterator();
    while (pit.next()) |e| {
        a.free(e.key_ptr.*);
        a.destroy(e.value_ptr.*);
    }
    payloads.deinit();
    var nit = nav_slots.iterator();
    while (nit.next()) |e| {
        a.free(e.key_ptr.*);
        a.destroy(e.value_ptr.*);
    }
    nav_slots.deinit();
    var kit = key_slots.iterator();
    while (kit.next()) |e| {
        a.free(e.key_ptr.*);
        a.destroy(e.value_ptr.*);
    }
    key_slots.deinit();
    var fit = focus_traps.iterator();
    while (fit.next()) |e| {
        a.free(e.key_ptr.*);
        a.destroy(e.value_ptr.*);
    }
    focus_traps.deinit();
}

fn RetiredSlotsFor(comptime Msg: type) type {
    return struct {
        const Self = @This();
        header: instance_mod.RetiredPayload,
        allocator: std.mem.Allocator,
        slots: SlotMap(Msg),
        payloads: PayloadMap(Msg),
        nav_slots: NavSlotMap(Msg),
        key_slots: KeySlotMap(Msg),
        focus_traps: std.StringHashMap(*FocusTrapSlot),

        fn freeOpaque(raw: *anyopaque) void {
            const self: *Self = @ptrCast(@alignCast(raw));
            const a = self.allocator;
            deinitInstanceSlotMaps(Msg, &self.slots, &self.payloads, &self.nav_slots, &self.key_slots, &self.focus_traps, a);
            a.destroy(self);
        }
    };
}

fn InstanceOps(comptime Comp: type) type {
    const Props = ComponentProps(Comp);
    const Msg = Comp.Msg;
    const Self = InstanceFor(Comp);
    const Envelope = instance_mod.Envelope;

    return struct {
        fn renderThunk(inst: *instance_mod.ComponentInstance, out: *anyopaque) void {
            const self: *Self = @ptrCast(@alignCast(inst));
            self.vctx.beginFrame();
            self.vctx.active_scope = inst.scope;
            self.hook_state.active_scope = inst.scope;
            const tree = Comp.view(&self.typed_state, self.typed_props, &self.vctx);
            const view_out: *view_mod.View = @ptrCast(@alignCast(out));
            view_out.* = tree;
        }

        fn updateThunk(inst: *instance_mod.ComponentInstance, env: Envelope) void {
            const self: *Self = @ptrCast(@alignCast(inst));
            const msg: *Msg = @ptrCast(@alignCast(env.msg));
            Comp.update(&self.typed_state, msg.*, @ptrCast(self));
            inst.dirty = true;
            if (inst.registry) |reg| {
                var pid = inst.parent_id;
                var guard: usize = 0;
                while (pid != 0 and guard < 64) : (guard += 1) {
                    const parent = reg.getById(pid) orelse break;
                    parent.dirty = true;
                    pid = parent.parent_id;
                }
            }
        }

        fn shouldUpdateThunk(inst: *instance_mod.ComponentInstance, new_props: *const anyopaque) bool {
            const self: *Self = @ptrCast(@alignCast(inst));
            const p: *const Props = @ptrCast(@alignCast(new_props));
            if (@hasDecl(Comp, "should_update")) return Comp.should_update(self.typed_props, p.*);
            if (Props == void) return false;
            return !std.meta.eql(self.typed_props, p.*);
        }

        fn unmountThunk(inst: *instance_mod.ComponentInstance) void {
            const self: *Self = @ptrCast(@alignCast(inst));
            if (@hasDecl(Comp, "unmount")) Comp.unmount(&self.typed_state, @ptrCast(self));
        }

        fn destroyThunk(inst: *instance_mod.ComponentInstance) void {
            const self: *Self = @ptrCast(@alignCast(inst));
            const a = self.backing_allocator;
            self.hook_state.deinit();
            const Bundle = RetiredSlotsFor(Msg);
            if (a.create(Bundle)) |bundle| {
                bundle.* = .{
                    .header = .{ .free = Bundle.freeOpaque },
                    .allocator = a,
                    .slots = self.slots,
                    .payloads = self.payloads,
                    .nav_slots = self.nav_slots,
                    .key_slots = self.key_slots,
                    .focus_traps = self.focus_traps,
                };
                if (self.vctx.registry) |reg| {
                    reg.retireSlots(&bundle.header);
                } else {
                    bundle.header.free(@ptrCast(bundle));
                }
            } else |_| {
                deinitInstanceSlotMaps(Msg, &self.slots, &self.payloads, &self.nav_slots, &self.key_slots, &self.focus_traps, a);
            }
            self.render_arena.deinit();
            inst.arena.deinit();
            a.destroy(self);
        }

        fn pushThunk(raw: *anyopaque, msg: Msg) void {
            const self: *Self = @ptrCast(@alignCast(raw));
            const cell = self.base.arena.allocator().create(Msg) catch return;
            cell.* = msg;
            self.base.mailbox.append(self.base.arena.allocator(), .{
                .instance_id = self.base.id,
                .generation = self.base.generation,
                .scope = self.base.scope,
                .msg = @ptrCast(cell),
            }) catch return;
            if (self.vctx.registry) |reg| reg.kick();
        }

        fn vtable() instance_mod.ComponentVTable {
            return .{
                .render = renderThunk,
                .update = updateThunk,
                .should_update = shouldUpdateThunk,
                .unmount = unmountThunk,
                .destroy = destroyThunk,
            };
        }
    };
}

fn createInstance(
    comptime Comp: type,
    backing: std.mem.Allocator,
    reg: *instance_mod.InstanceRegistry,
    scope: u64,
    props: ComponentProps(Comp),
    ik: instance_mod.InstanceKey,
) !*InstanceFor(Comp) {
    const Ops = InstanceOps(Comp);
    const Msg = Comp.Msg;
    const wrapper = try backing.create(InstanceFor(Comp));
    wrapper.* = .{
        .base = .{
            .id = reg.mintId(),
            .scope = scope,
            .key_hash = scope,
            .component_type = ik.component_type,
            .state = @ptrCast(&wrapper.typed_state),
            .props = @ptrCast(&wrapper.typed_props),
            .hooks = @ptrCast(&wrapper.hook_state),
            .arena = std.heap.ArenaAllocator.init(backing),
            .vtable = &wrapper.vtable_storage,
            .registry = reg,
        },
        .typed_state = undefined,
        .typed_props = props,
        .hook_state = hooks_mod.HookState.init(backing),
        .render_arena = std.heap.ArenaAllocator.init(backing),
        .slots = SlotMap(Msg).init(backing),
        .payloads = PayloadMap(Msg).init(backing),
        .nav_slots = NavSlotMap(Msg).init(backing),
        .key_slots = KeySlotMap(Msg).init(backing),
        .focus_traps = std.StringHashMap(*FocusTrapSlot).init(backing),
        .vtable_storage = Ops.vtable(),
        .vctx = undefined,
        .backing_allocator = backing,
    };
    errdefer {
        wrapper.hook_state.deinit();
        deinitInstanceSlotMaps(Msg, &wrapper.slots, &wrapper.payloads, &wrapper.nav_slots, &wrapper.key_slots, &wrapper.focus_traps, backing);
        wrapper.render_arena.deinit();
        wrapper.base.arena.deinit();
        backing.destroy(wrapper);
    }
    wrapper.base.vtable = &wrapper.vtable_storage;
    wrapper.vctx = ViewCtx(Msg).init(backing, &wrapper.render_arena, &wrapper.slots, &wrapper.payloads, &wrapper.nav_slots, &wrapper.key_slots, &wrapper.focus_traps, &wrapper.hook_state, .{
        .host = wrapper,
        .push = Ops.pushThunk,
        .refresh = null,
        .instance_id = wrapper.base.id,
        .generation = wrapper.base.generation,
        .scope = wrapper.base.scope,
    });
    wrapper.vctx.registry = reg;
    wrapper.typed_state = try Comp.create(props, @ptrCast(wrapper));
    try reg.put(ik, &wrapper.base);
    return wrapper;
}

fn noopInvoke(_: *anyopaque, _: ?*anyopaque, _: ?*anyopaque) callconv(.winapi) u32 {
    return 0;
}

pub fn ComponentHost(comptime Spec: type) type {
    const State = Spec.State;
    const Input = Spec.Input;
    const Msg = Spec.Msg;
    const VCtx = ViewCtx(Msg);
    const Slots = SlotMap(Msg);
    const NavSlots = NavSlotMap(Msg);
    const Mailbox = std.array_list.Managed(Msg);

    return struct {
        const Self = @This();

        pub const EnqueueFn = *const fn (ctx: *anyopaque, target: *anyopaque, invoke: *const fn (*anyopaque) callconv(.c) void) bool;

        allocator: std.mem.Allocator,
        state: State,
        input: Input,
        ctx: *anyopaque,
        mailbox: Mailbox,
        active: bool = false,
        refresh_pending: bool = false,
        budget_hits: usize = 0,
        renders: usize = 0,
        root_clear_ctx: ?*anyopaque = null,
        root_clear_fn: ?*const fn (ctx: *anyopaque) void = null,
        had_root: bool = false,
        enqueue_ctx: ?*anyopaque = null,
        enqueue_fn: ?EnqueueFn = null,
        watch_size_ctx: ?*anyopaque = null,
        watch_size_fn: ?*const fn (
            ctx: *anyopaque,
            allocator: std.mem.Allocator,
            enqueue_ctx: *anyopaque,
            enqueue_fn: EnqueueFn,
            on_sta: *const fn (width: f64, user: *anyopaque) void,
            user: *anyopaque,
        ) void = null,
        hc_window_ctx: ?*anyopaque = null,
        hc_window_fn: ?*const fn (
            ctx: *anyopaque,
            allocator: std.mem.Allocator,
            enqueue_ctx: *anyopaque,
            enqueue_fn: EnqueueFn,
            on_sta: *const fn (is_hc: bool, user: *anyopaque) void,
            user: *anyopaque,
        ) void = null,
        theme_root_ctx: ?*anyopaque = null,
        theme_root_fn: ?*const fn (
            ctx: *anyopaque,
            allocator: std.mem.Allocator,
            enqueue_ctx: *anyopaque,
            enqueue_fn: EnqueueFn,
            on_sta: *const fn (is_dark: bool, user: *anyopaque) void,
            user: *anyopaque,
        ) void = null,
        hc_scheme_window_ctx: ?*anyopaque = null,
        hc_scheme_window_fn: ?*const fn (
            ctx: *anyopaque,
            allocator: std.mem.Allocator,
            enqueue_ctx: *anyopaque,
            enqueue_fn: EnqueueFn,
            on_sta: *const fn (scheme: ?[]const u8, user: *anyopaque) void,
            user: *anyopaque,
        ) void = null,
        dpi_window_ctx: ?*anyopaque = null,
        dpi_window_fn: ?*const fn (
            ctx: *anyopaque,
            allocator: std.mem.Allocator,
            enqueue_ctx: *anyopaque,
            enqueue_fn: EnqueueFn,
            on_sta: *const fn (dpi: u32, user: *anyopaque) void,
            user: *anyopaque,
        ) void = null,
        last_width: f64 = 0,
        breakpoints: ?std.AutoHashMap(u64, breakpoint_mod.Breakpoint) = null,
        platform_ctx: ?*anyopaque = null,
        platform_fn: ?*const fn (
            ctx: *anyopaque,
            allocator: std.mem.Allocator,
            enqueue_ctx: *anyopaque,
            enqueue_fn: EnqueueFn,
            on_ready: *const fn (gen.WindowId, std.mem.Allocator, *anyopaque, EnqueueFn, *anyopaque) void,
            user: *anyopaque,
        ) void = null,

        arena: std.heap.ArenaAllocator,
        slots: Slots,
        sender: Sender(Msg),
        payloads: PayloadMap(Msg),
        nav_slots: NavSlots,
        key_slots: KeySlotMap(Msg),
        focus_traps: std.StringHashMap(*FocusTrapSlot),
        persisted_store: ?*persistence.PersistedStore = null,
        close_guard_ctx: ?*anyopaque = null,
        close_guard_fn: ?*const fn (
            ctx: *anyopaque,
            key: []const u8,
            can_close: *const fn (*anyopaque) bool,
            guard_ctx: *anyopaque,
        ) void = null,
        hooks: hooks_mod.HookState,
        registry: instance_mod.InstanceRegistry,
        retired_slots: std.ArrayListUnmanaged(*instance_mod.RetiredPayload) = .empty,
        vctx: VCtx,
        frame: reconcile_mod.Frame,
        adapter: MutationAdapter,

        pub fn create(
            allocator: std.mem.Allocator,
            input: Input,
            ctx: ?*anyopaque,
            adapter: MutationAdapter,
        ) !*Self {
            const self = try allocator.create(Self);
            errdefer allocator.destroy(self);
            self.* = .{
                .allocator = allocator,
                .state = undefined,
                .input = input,
                .ctx = ctx orelse @ptrCast(self),
                .mailbox = Mailbox.init(allocator),
                .arena = std.heap.ArenaAllocator.init(allocator),
                .slots = Slots.init(allocator),
                .sender = undefined,
                .payloads = PayloadMap(Msg).init(allocator),
                .nav_slots = NavSlots.init(allocator),
                .key_slots = KeySlotMap(Msg).init(allocator),
                .focus_traps = std.StringHashMap(*FocusTrapSlot).init(allocator),
                .hooks = hooks_mod.HookState.init(allocator),
                .registry = instance_mod.InstanceRegistry.init(allocator),
                .vctx = undefined,
                .frame = reconcile_mod.Frame.init(allocator),
                .adapter = adapter,
            };
            self.sender = .{ .host = self, .push = pushThunk, .refresh = refreshThunk };
            self.registry.setWake(@ptrCast(self), wakeThunk);
            self.registry.setRetire(@ptrCast(self), retireThunk);
            self.hooks.setRefreshBridge(@ptrCast(self), refreshThunk);
            self.vctx = VCtx.init(allocator, &self.arena, &self.slots, &self.payloads, &self.nav_slots, &self.key_slots, &self.focus_traps, &self.hooks, self.sender);
            self.vctx.registry = &self.registry;
            self.state = try Spec.create(input, self.ctx);
            i18n_mod.subscribe(.{ .ctx = @ptrCast(self), .notify = localeNotify });
            return self;
        }

        pub fn installPersistedStore(self: *Self, store: ?*persistence.PersistedStore) void {
            self.persisted_store = store;
            self.vctx.persisted_store = store;
        }

        pub fn setCloseGuardBridge(
            self: *Self,
            ctx: *anyopaque,
            bridge_fn: *const fn (
                ctx: *anyopaque,
                key: []const u8,
                can_close: *const fn (*anyopaque) bool,
                guard_ctx: *anyopaque,
            ) void,
        ) void {
            self.close_guard_ctx = ctx;
            self.close_guard_fn = bridge_fn;
        }

        fn localeNotify(raw: *anyopaque) void {
            const self: *Self = @ptrCast(@alignCast(raw));
            if (!self.vctx.used_i18n) return;
            self.refresh();
        }

        pub fn refresh(self: *Self) void {
            if (self.active) {
                self.refresh_pending = true;
                return;
            }
            if (self.enqueue_fn) |enq| {
                if (self.enqueue_ctx) |ctx| {
                    if (!enq(ctx, @ptrCast(self), drainThunk)) return;
                    return;
                }
            }
            self.drain();
        }

        pub fn deinit(self: *Self) void {
            const a = self.allocator;
            i18n_mod.unsubscribe(@ptrCast(self));
            var it = self.slots.iterator();
            while (it.next()) |e| {
                a.free(e.key_ptr.*);
                a.destroy(e.value_ptr.*);
            }
            self.slots.deinit();
            var pit = self.payloads.iterator();
            while (pit.next()) |e| {
                a.free(e.key_ptr.*);
                a.destroy(e.value_ptr.*);
            }
            self.payloads.deinit();
            var nit = self.nav_slots.iterator();
            while (nit.next()) |e| {
                a.free(e.key_ptr.*);
                a.destroy(e.value_ptr.*);
            }
            self.nav_slots.deinit();
            var kit = self.key_slots.iterator();
            while (kit.next()) |e| {
                a.free(e.key_ptr.*);
                a.destroy(e.value_ptr.*);
            }
            self.key_slots.deinit();
            var fit = self.focus_traps.iterator();
            while (fit.next()) |e| {
                a.free(e.key_ptr.*);
                a.destroy(e.value_ptr.*);
            }
            self.focus_traps.deinit();
            if (self.breakpoints) |*bps| bps.deinit();
            self.hooks.deinit();
            self.vctx.image_commands.deinit();
            self.registry.deinit();
            self.reclaimRetiredSlots();
            self.retired_slots.deinit(self.allocator);
            self.mailbox.deinit();
            self.frame.deinit();
            self.arena.deinit();
            const owned: *Self = self;
            a.destroy(owned);
        }

        fn pushThunk(host: *anyopaque, msg: Msg) void {
            const self: *Self = @ptrCast(@alignCast(host));
            self.send(msg);
        }

        fn refreshThunk(host: *anyopaque) void {
            const self: *Self = @ptrCast(@alignCast(host));
            self.refresh();
        }

        fn wakeThunk(owner: *anyopaque) void {
            const self: *Self = @ptrCast(@alignCast(owner));
            self.kick();
        }

        fn retireThunk(owner: *anyopaque, payload: *instance_mod.RetiredPayload) void {
            const self: *Self = @ptrCast(@alignCast(owner));
            self.retired_slots.append(self.allocator, payload) catch payload.free(@ptrCast(payload));
        }

        fn reclaimRetiredSlots(self: *Self) void {
            if (self.retired_slots.items.len == 0) return;
            for (self.retired_slots.items) |p| p.free(@ptrCast(p));
            self.retired_slots.clearRetainingCapacity();
        }

        fn kick(self: *Self) void {
            if (self.active) {
                self.refresh_pending = true;
                return;
            }
            if (self.enqueue_fn) |enq| {
                if (self.enqueue_ctx) |ctx| {
                    _ = enq(ctx, @ptrCast(self), drainThunk);
                    return;
                }
            }
            self.drain();
        }

        fn acceptsIdentity(self: *Self, id: instance_mod.InstanceId, generation: instance_mod.Generation) bool {
            if (id == 0) return true;
            const inst = self.registry.getById(id) orelse return false;
            return inst.acceptsIdentity(id, generation);
        }

        fn postToInstance(
            self: *Self,
            id: instance_mod.InstanceId,
            generation: instance_mod.Generation,
            scope: u64,
            msg: Msg,
        ) void {
            const inst = self.registry.getById(id) orelse return;
            const cell = inst.arena.allocator().create(Msg) catch return;
            cell.* = msg;
            inst.mailbox.append(inst.arena.allocator(), .{
                .instance_id = id,
                .generation = generation,
                .scope = scope,
                .msg = @ptrCast(cell),
            }) catch return;
            self.registry.kick();
        }

        pub fn send(self: *Self, msg: Msg) void {
            self.mailbox.append(msg) catch return;
            if (self.active) return;
            if (self.enqueue_fn) |enq| {
                if (self.enqueue_ctx) |ctx| {
                    if (!enq(ctx, @ptrCast(self), drainThunk)) {
                        _ = self.mailbox.orderedRemove(0);
                    }
                    return;
                }
            }
            self.drain();
        }

        fn drainThunk(raw: *anyopaque) callconv(.c) void {
            const self: *Self = @ptrCast(@alignCast(raw));
            self.drain();
        }

        pub fn drain(self: *Self) void {
            if (self.active) return;
            self.active = true;
            defer self.active = false;

            while (true) {
                var processed: usize = 0;
                while (processed < DRAIN_BUDGET) {
                    if (self.mailbox.items.len == 0) break;
                    const msg = self.mailbox.orderedRemove(0);
                    Spec.update(&self.state, msg, self.ctx);
                    if (@hasDecl(Spec, "releaseMsg")) Spec.releaseMsg(self.allocator, msg);
                    processed += 1;
                }
                if (processed == DRAIN_BUDGET) self.budget_hits += 1;
                self.drainInstances();
                self.render();
                if (!self.refresh_pending) break;
                self.refresh_pending = false;
            }
            self.reclaimRetiredSlots();
        }

        fn drainInstances(self: *Self) void {
            var it = self.registry.instances.iterator();
            while (it.next()) |e| {
                const inst = e.value_ptr.*;
                var n: usize = 0;
                while (n < DRAIN_BUDGET and inst.mailbox.items.len > 0) : (n += 1) {
                    const env = inst.mailbox.orderedRemove(0);
                    if (inst.accepts(env)) {
                        inst.vtable.update(inst, env);
                    } else if (env.release) |rel| {
                        rel(env.msg);
                    }
                }
                if (n == DRAIN_BUDGET) self.budget_hits += 1;
            }
        }

        pub fn render(self: *Self) void {
            self.vctx.beginFrame();
            const tree = Spec.view(&self.state, self.input, &self.vctx);
            self.frame.renderInto(tree, self.adapter) catch |e| {
                std.debug.print("component: render failed: {s}\n", .{@errorName(e)});
            };
            const has_root = self.frame.rootId() != null;
            if (self.had_root and !has_root) {
                if (self.root_clear_fn) |clear| {
                    if (self.root_clear_ctx) |ctx| clear(ctx);
                }
            }
            self.had_root = has_root;
            self.hooks.flushEffects();
            self.hooks.flushStale();
            self.flushFocusRequests();
            self.renders += 1;
        }

        fn flushFocusRequests(self: *Self) void {
            const has_focus = self.hooks.focus_requests.items.len != 0;
            const has_image = self.vctx.image_commands.items.len != 0;
            if (!has_focus and !has_image) return;
            var batch = std.array_list.Managed(ir.Mutation).init(self.allocator);
            defer batch.deinit();
            for (self.hooks.focus_requests.items) |r| {
                batch.append(.{ .focus = .{ .ref = r.ref, .state = r.state } }) catch {};
            }
            for (self.vctx.image_commands.items) |r| {
                batch.append(.{ .image_command = .{ .ref = r.ref, .action = r.action } }) catch {};
            }
            self.adapter.apply(batch.items) catch |e| {
                std.debug.print("component: focus/image command failed: {s}\n", .{@errorName(e)});
            };
            self.hooks.focus_requests.clearRetainingCapacity();
            self.vctx.image_commands.clearRetainingCapacity();
        }

        pub fn rootId(self: *const Self) ?ir.ObjectId {
            return self.frame.rootId();
        }

        pub fn setDispatcherBridge(
            self: *Self,
            enqueue_ctx: *anyopaque,
            enqueue_fn: EnqueueFn,
            refresh_ctx: *anyopaque,
            refresh_fn: *const fn (*anyopaque) void,
            sync: bool,
        ) void {
            self.enqueue_ctx = enqueue_ctx;
            self.enqueue_fn = enqueue_fn;
            self.hooks.setDispatcherBridge(.{
                .enqueue_ctx = enqueue_ctx,
                .enqueue_fn = enqueue_fn,
                .refresh_ctx = refresh_ctx,
                .refresh_fn = refresh_fn,
            }, sync);
        }

        pub fn setWindowSizeBridge(
            self: *Self,
            ctx: *anyopaque,
            watch_fn: *const fn (
                ctx: *anyopaque,
                allocator: std.mem.Allocator,
                enqueue_ctx: *anyopaque,
                enqueue_fn: EnqueueFn,
                on_sta: *const fn (width: f64, user: *anyopaque) void,
                user: *anyopaque,
            ) void,
        ) void {
            self.watch_size_ctx = ctx;
            self.watch_size_fn = watch_fn;
        }

        pub fn setHighContrastBridge(
            self: *Self,
            ctx: *anyopaque,
            watch_fn: *const fn (
                ctx: *anyopaque,
                allocator: std.mem.Allocator,
                enqueue_ctx: *anyopaque,
                enqueue_fn: EnqueueFn,
                on_sta: *const fn (is_hc: bool, user: *anyopaque) void,
                user: *anyopaque,
            ) void,
        ) void {
            self.hc_window_ctx = ctx;
            self.hc_window_fn = watch_fn;
        }

        pub fn setThemeRootBridge(
            self: *Self,
            ctx: *anyopaque,
            watch_fn: *const fn (
                ctx: *anyopaque,
                allocator: std.mem.Allocator,
                enqueue_ctx: *anyopaque,
                enqueue_fn: EnqueueFn,
                on_sta: *const fn (is_dark: bool, user: *anyopaque) void,
                user: *anyopaque,
            ) void,
        ) void {
            self.theme_root_ctx = ctx;
            self.theme_root_fn = watch_fn;
        }

        pub fn setRootClearBridge(self: *Self, ctx: *anyopaque, clear_fn: *const fn (ctx: *anyopaque) void) void {
            self.root_clear_ctx = ctx;
            self.root_clear_fn = clear_fn;
        }

        pub fn setHcSchemeBridge(
            self: *Self,
            ctx: *anyopaque,
            watch_fn: *const fn (
                ctx: *anyopaque,
                allocator: std.mem.Allocator,
                enqueue_ctx: *anyopaque,
                enqueue_fn: EnqueueFn,
                on_sta: *const fn (scheme: ?[]const u8, user: *anyopaque) void,
                user: *anyopaque,
            ) void,
        ) void {
            self.hc_scheme_window_ctx = ctx;
            self.hc_scheme_window_fn = watch_fn;
        }

        pub fn setDpiBridge(
            self: *Self,
            ctx: *anyopaque,
            watch_fn: *const fn (
                ctx: *anyopaque,
                allocator: std.mem.Allocator,
                enqueue_ctx: *anyopaque,
                enqueue_fn: EnqueueFn,
                on_sta: *const fn (dpi: u32, user: *anyopaque) void,
                user: *anyopaque,
            ) void,
        ) void {
            self.dpi_window_ctx = ctx;
            self.dpi_window_fn = watch_fn;
        }

        pub fn setPlatformBridge(
            self: *Self,
            ctx: *anyopaque,
            bridge_fn: *const fn (
                ctx: *anyopaque,
                allocator: std.mem.Allocator,
                enqueue_ctx: *anyopaque,
                enqueue_fn: EnqueueFn,
                on_ready: PlatformOnReady,
                user: *anyopaque,
            ) void,
        ) void {
            self.platform_ctx = ctx;
            self.platform_fn = bridge_fn;
        }

        pub const PlatformOnReady = *const fn (
            window_id: gen.WindowId,
            allocator: std.mem.Allocator,
            enqueue_ctx: *anyopaque,
            enqueue_fn: EnqueueFn,
            user: *anyopaque,
        ) void;

        pub fn withPlatform(self: *Self, on_ready: PlatformOnReady, user: *anyopaque) bool {
            if (self.platform_fn == null or self.enqueue_fn == null or self.platform_ctx == null) return false;
            self.platform_fn.?(
                self.platform_ctx.?,
                self.arena.allocator(),
                self.enqueue_ctx.?,
                self.enqueue_fn.?,
                on_ready,
                user,
            );
            return true;
        }

        pub fn spawnBackground(
            self: *Self,
            state: *anyopaque,
            task: *const fn (state: *anyopaque) Msg,
            cleanup: ?*const fn (self: *Self, state: *anyopaque) void,
        ) !void {
            return self.spawnBackgroundWithToken(state, task, cleanup, null);
        }

        pub fn spawnBackgroundWithToken(
            self: *Self,
            state: *anyopaque,
            task: *const fn (state: *anyopaque) Msg,
            cleanup: ?*const fn (self: *Self, state: *anyopaque) void,
            token: ?async_mod.CancellationToken,
        ) !void {
            return self.spawnBackgroundIdent(state, task, cleanup, token, 0, 0, 0);
        }

        pub fn spawnBackgroundForInstance(
            self: *Self,
            instance_id: instance_mod.InstanceId,
            generation: instance_mod.Generation,
            scope: u64,
            state: *anyopaque,
            task: *const fn (state: *anyopaque) Msg,
            cleanup: ?*const fn (self: *Self, state: *anyopaque) void,
        ) !void {
            return self.spawnBackgroundIdent(state, task, cleanup, null, instance_id, generation, scope);
        }

        fn spawnBackgroundIdent(
            self: *Self,
            state: *anyopaque,
            task: *const fn (state: *anyopaque) Msg,
            cleanup: ?*const fn (self: *Self, state: *anyopaque) void,
            token: ?async_mod.CancellationToken,
            instance_id: instance_mod.InstanceId,
            generation: instance_mod.Generation,
            scope: u64,
        ) !void {
            if (self.enqueue_fn == null or self.enqueue_ctx == null) return error.NoDispatcher;
            const work = try self.prepareJobIdent(state, task, cleanup, token, instance_id, generation, scope);
            const p = thread_pool.globalPool() orelse {
                self.freeJob(work);
                return error.PoolUnavailable;
            };
            p.submit(.{ .ctx = work, .run = poolRun, .cancel = poolCancel }) catch |e| {
                self.freeJob(work);
                return e;
            };
        }

        pub fn runBackgroundJobNow(
            self: *Self,
            state: *anyopaque,
            task: *const fn (state: *anyopaque) Msg,
            cleanup: ?*const fn (self: *Self, state: *anyopaque) void,
        ) !void {
            if (self.enqueue_fn == null or self.enqueue_ctx == null) return error.NoDispatcher;
            workerMain(try self.prepareJob(state, task, cleanup, null), false);
        }

        pub fn runBackgroundJobNowForInstance(
            self: *Self,
            instance_id: instance_mod.InstanceId,
            generation: instance_mod.Generation,
            scope: u64,
            state: *anyopaque,
            task: *const fn (state: *anyopaque) Msg,
            cleanup: ?*const fn (self: *Self, state: *anyopaque) void,
        ) !void {
            if (self.enqueue_fn == null or self.enqueue_ctx == null) return error.NoDispatcher;
            workerMain(try self.prepareJobIdent(state, task, cleanup, null, instance_id, generation, scope), false);
        }

        fn prepareJob(
            self: *Self,
            state: *anyopaque,
            task: *const fn (state: *anyopaque) Msg,
            cleanup: ?*const fn (self: *Self, state: *anyopaque) void,
            token: ?async_mod.CancellationToken,
        ) !*WorkerWork {
            return self.prepareJobIdent(state, task, cleanup, token, 0, 0, 0);
        }

        fn prepareJobIdent(
            self: *Self,
            state: *anyopaque,
            task: *const fn (state: *anyopaque) Msg,
            cleanup: ?*const fn (self: *Self, state: *anyopaque) void,
            token: ?async_mod.CancellationToken,
            instance_id: instance_mod.InstanceId,
            generation: instance_mod.Generation,
            scope: u64,
        ) !*WorkerWork {
            const done = try self.allocator.create(WorkerDone);
            errdefer self.allocator.destroy(done);
            done.* = .{
                .host = self,
                .state = state,
                .cleanup = cleanup,
                .msg = undefined,
                .instance_id = instance_id,
                .generation = generation,
                .scope = scope,
            };
            const work = try self.allocator.create(WorkerWork);
            errdefer self.allocator.destroy(work);
            var cancel = async_mod.CancellationToken{ .cell = &done.cancel_cell };
            if (token) |t| cancel = t;
            work.* = .{
                .host = self,
                .state = state,
                .task = task,
                .done = done,
                .cancel = cancel,
            };
            return work;
        }

        fn freeJob(self: *Self, work: *WorkerWork) void {
            self.allocator.destroy(work.done);
            self.allocator.destroy(work);
        }

        fn poolRun(raw: *anyopaque) void {
            workerMain(@ptrCast(@alignCast(raw)), true);
        }

        fn poolCancel(raw: *anyopaque) void {
            const work: *WorkerWork = @ptrCast(@alignCast(raw));
            work.cancel.cancel();
            runCleanup(work.host, work.done);
            work.host.allocator.destroy(work);
        }

        pub fn watchHighContrast(
            self: *Self,
            comptime make: *const fn (is_hc: bool) Msg,
        ) !void {
            if (self.enqueue_fn == null or self.enqueue_ctx == null) return error.NoDispatcher;
            const watch_fn = self.hc_window_fn orelse return error.NoWindowBridge;
            const window_ctx = self.hc_window_ctx orelse return error.NoWindowBridge;
            const user = try self.allocator.create(HcUser);
            user.* = .{ .host = self, .make = make };
            watch_fn(
                window_ctx,
                self.allocator,
                self.enqueue_ctx.?,
                self.enqueue_fn.?,
                onHcSta,
                @ptrCast(user),
            );
        }

        fn onHcSta(is_hc: bool, user_raw: *anyopaque) void {
            const user: *HcUser = @ptrCast(@alignCast(user_raw));
            user.host.send(user.make(is_hc));
        }

        pub fn watchIsDarkTheme(
            self: *Self,
            comptime make: *const fn (is_dark: bool) Msg,
        ) !void {
            if (self.enqueue_fn == null or self.enqueue_ctx == null) return error.NoDispatcher;
            const watch_fn = self.theme_root_fn orelse return error.NoWindowBridge;
            const root_ctx = self.theme_root_ctx orelse return error.NoWindowBridge;
            const user = try self.allocator.create(ThemeUser);
            user.* = .{ .host = self, .make = make };
            watch_fn(
                root_ctx,
                self.allocator,
                self.enqueue_ctx.?,
                self.enqueue_fn.?,
                onThemeSta,
                @ptrCast(user),
            );
        }

        pub fn watchColorScheme(
            self: *Self,
            comptime make: *const fn (scheme: theme_mod.ColorScheme) Msg,
        ) !void {
            if (self.enqueue_fn == null or self.enqueue_ctx == null) return error.NoDispatcher;
            const watch_fn = self.theme_root_fn orelse return error.NoWindowBridge;
            const root_ctx = self.theme_root_ctx orelse return error.NoWindowBridge;
            const user = try self.allocator.create(SchemeMsgUser);
            user.* = .{ .host = self, .make = make };
            watch_fn(
                root_ctx,
                self.allocator,
                self.enqueue_ctx.?,
                self.enqueue_fn.?,
                onSchemeMsgSta,
                @ptrCast(user),
            );
        }

        fn onThemeSta(is_dark: bool, user_raw: *anyopaque) void {
            const user: *ThemeUser = @ptrCast(@alignCast(user_raw));
            user.host.send(user.make(is_dark));
        }

        fn onSchemeMsgSta(is_dark: bool, user_raw: *anyopaque) void {
            const user: *SchemeMsgUser = @ptrCast(@alignCast(user_raw));
            user.host.send(user.make(if (is_dark) .dark else .light));
        }

        const ThemeUser = struct {
            host: *Self,
            make: *const fn (is_dark: bool) Msg,
        };

        const SchemeMsgUser = struct {
            host: *Self,
            make: *const fn (scheme: theme_mod.ColorScheme) Msg,
        };

        pub fn watchHighContrastScheme(
            self: *Self,
            comptime make: *const fn (scheme: ?[]const u8) Msg,
        ) !void {
            if (self.enqueue_fn == null or self.enqueue_ctx == null) return error.NoDispatcher;
            const watch_fn = self.hc_scheme_window_fn orelse return error.NoWindowBridge;
            const window_ctx = self.hc_scheme_window_ctx orelse return error.NoWindowBridge;
            const user = try self.allocator.create(HcSchemeUser);
            user.* = .{ .host = self, .make = make };
            watch_fn(
                window_ctx,
                self.allocator,
                self.enqueue_ctx.?,
                self.enqueue_fn.?,
                onHcSchemeSta,
                @ptrCast(user),
            );
        }

        fn onHcSchemeSta(scheme: ?[]const u8, user_raw: *anyopaque) void {
            const user: *HcSchemeUser = @ptrCast(@alignCast(user_raw));
            const owned: ?[]const u8 = if (scheme) |s|
                user.host.allocator.dupe(u8, s) catch null
            else
                null;
            user.host.send(user.make(owned));
        }

        const HcSchemeUser = struct {
            host: *Self,
            make: *const fn (scheme: ?[]const u8) Msg,
        };

        pub fn watchDpi(
            self: *Self,
            comptime make: *const fn (dpi: u32) Msg,
        ) !void {
            if (self.enqueue_fn == null or self.enqueue_ctx == null) return error.NoDispatcher;
            const watch_fn = self.dpi_window_fn orelse return error.NoWindowBridge;
            const window_ctx = self.dpi_window_ctx orelse return error.NoWindowBridge;
            const user = try self.allocator.create(DpiUser);
            user.* = .{ .host = self, .make = make };
            watch_fn(
                window_ctx,
                self.allocator,
                self.enqueue_ctx.?,
                self.enqueue_fn.?,
                onDpiSta,
                @ptrCast(user),
            );
        }

        fn onDpiSta(dpi: u32, user_raw: *anyopaque) void {
            const user: *DpiUser = @ptrCast(@alignCast(user_raw));
            user.host.send(user.make(dpi));
        }

        const DpiUser = struct {
            host: *Self,
            make: *const fn (dpi: u32) Msg,
        };

        pub fn watchBreakpoint(self: *Self, min_width: f64) bool {
            if (self.breakpoints == null)
                self.breakpoints = std.AutoHashMap(u64, breakpoint_mod.Breakpoint).init(self.allocator);
            const key: u64 = @bitCast(min_width);
            const gop = self.breakpoints.?.getOrPut(key) catch return min_width <= self.last_width;
            if (!gop.found_existing) gop.value_ptr.* = breakpoint_mod.Breakpoint.init(min_width);
            _ = gop.value_ptr.eval(self.last_width);
            return gop.value_ptr.isActive();
        }

        pub fn watchWindowSize(
            self: *Self,
            comptime make: *const fn (width: f64) Msg,
        ) !void {
            if (self.enqueue_fn == null or self.enqueue_ctx == null) return error.NoDispatcher;
            const watch_fn = self.watch_size_fn orelse return error.NoWindowBridge;
            const window_ctx = self.watch_size_ctx orelse return error.NoWindowBridge;
            const user = try self.allocator.create(WindowSizeUser);
            user.* = .{ .host = self, .make = make };
            watch_fn(
                window_ctx,
                self.allocator,
                self.enqueue_ctx.?,
                self.enqueue_fn.?,
                onWindowSizeSta,
                @ptrCast(user),
            );
        }

        fn onWindowSizeSta(width: f64, user_raw: *anyopaque) void {
            const user: *WindowSizeUser = @ptrCast(@alignCast(user_raw));
            user.host.last_width = width;
            user.host.send(user.make(width));
        }

        const WindowSizeUser = struct {
            host: *Self,
            make: *const fn (width: f64) Msg,
        };

        const HcUser = struct {
            host: *Self,
            make: *const fn (is_hc: bool) Msg,
        };

        fn workerMain(work: *WorkerWork, init_apartment: bool) void {
            _ = init_apartment;
            const token = work.cancel;
            const host = work.host;
            const done = work.done;
            const state = work.state;
            const task = work.task;
            host.allocator.destroy(work);

            if (token.is_cancelled()) {
                runCleanup(host, done);
                return;
            }

            async_mod.setCurrentToken(token);
            done.msg = task(state);
            async_mod.setCurrentToken(.{});

            if (token.is_cancelled()) {
                runCleanup(host, done);
                return;
            }

            const enq = host.enqueue_fn orelse {
                runCleanup(host, done);
                return;
            };
            if (!enq(host.enqueue_ctx.?, done, completionThunk)) {
                runCleanup(host, done);
            }
        }

        fn runCleanup(host: *Self, done: *WorkerDone) void {
            if (done.cleanup) |c| c(host, done.state);
            host.allocator.destroy(done);
        }

        fn completionThunk(raw: *anyopaque) callconv(.c) void {
            const done: *WorkerDone = @ptrCast(@alignCast(raw));
            const host = done.host;
            const msg = done.msg;
            const instance_id = done.instance_id;
            const generation = done.generation;
            const scope = done.scope;
            runCleanup(host, done);
            if (!host.acceptsIdentity(instance_id, generation)) return;
            if (instance_id == 0) {
                host.send(msg);
            } else {
                host.postToInstance(instance_id, generation, scope, msg);
            }
        }

        const WorkerWork = struct {
            host: *Self,
            state: *anyopaque,
            task: *const fn (*anyopaque) Msg,
            done: *WorkerDone,
            cancel: async_mod.CancellationToken = .{},
        };
        const WorkerDone = struct {
            host: *Self,
            state: *anyopaque,
            cleanup: ?*const fn (*Self, *anyopaque) void,
            msg: Msg,
            instance_id: instance_mod.InstanceId = 0,
            generation: instance_mod.Generation = 0,
            scope: u64 = 0,
            cancel_cell: std.atomic.Value(bool) = .init(false),
        };
    };
}

const Wp10Root = struct {
    pub const State = void;
    pub const Input = void;
    pub const Msg = void;
    pub fn create(_: Input, _: *anyopaque) !State {
        return;
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.text("root");
    }
};

const Wp10Counter = struct {
    pub const Props = struct { n: u32 = 0 };
    pub const State = struct { count: u32 = 0 };
    pub const Msg = enum { inc };

    pub fn create(_: Props, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
        if (msg == .inc) s.count += 1;
    }
    pub fn view(s: *const State, props: Props, ctx: *ViewCtx(Msg)) View {
        return ctx.text(ctx.fmt("{d}:{d}", .{ props.n, s.count }));
    }
};

const Wp10Other = struct {
    pub const Props = void;
    pub const State = struct { count: u32 = 0 };
    pub const Msg = enum { inc };

    pub fn create(_: Props, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
        if (msg == .inc) s.count += 1;
    }
    pub fn view(s: *const State, _: Props, ctx: *ViewCtx(Msg)) View {
        return ctx.text(ctx.fmt("other:{d}", .{s.count}));
    }
};

test "WP10: ctx.component reuses by (type, scope, key); two keys own distinct State" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(Wp10Root).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    host.vctx.beginFrame();
    const left = host.vctx.component(Wp10Counter, "left", .{ .n = 1 });
    const right = host.vctx.component(Wp10Counter, "right", .{ .n = 2 });
    try std.testing.expect(left == .component);
    try std.testing.expect(right == .component);
    try std.testing.expect(left.component.instance != right.component.instance);
    try std.testing.expect(left.component.scope != right.component.scope);
    try std.testing.expectEqual(ViewCtx(void).scopeOf("left"), left.component.scope);
    try std.testing.expectEqual(ViewCtx(void).scopeOf("right"), right.component.scope);

    const li: *InstanceFor(Wp10Counter) = @ptrCast(@alignCast(left.component.instance));
    const ri: *InstanceFor(Wp10Counter) = @ptrCast(@alignCast(right.component.instance));
    try std.testing.expect(&li.typed_state != &ri.typed_state);
    try std.testing.expect(&li.hook_state != &ri.hook_state);
    try std.testing.expect(&li.slots != &ri.slots);
    try std.testing.expectEqual(@as(u32, 1), li.typed_props.n);
    try std.testing.expectEqual(@as(u32, 2), ri.typed_props.n);
    try std.testing.expectEqual(@as(instance_mod.InstanceId, 1), li.base.id);
    try std.testing.expectEqual(@as(instance_mod.InstanceId, 2), ri.base.id);
    try std.testing.expectEqual(@as(instance_mod.Generation, 1), li.base.generation);

    var inc: Wp10Counter.Msg = .inc;
    const env: instance_mod.Envelope = .{
        .instance_id = left.component.instance.id,
        .generation = left.component.instance.generation,
        .scope = left.component.scope,
        .msg = @ptrCast(&inc),
    };
    left.component.vtable.update(left.component.instance, env);
    try std.testing.expectEqual(@as(u32, 1), li.typed_state.count);
    try std.testing.expectEqual(@as(u32, 0), ri.typed_state.count);

    var left_view: View = .empty;
    var right_view: View = .empty;
    left.component.vtable.render(left.component.instance, &left_view);
    right.component.vtable.render(right.component.instance, &right_view);
    try std.testing.expect(left_view == .text);
    try std.testing.expect(right_view == .text);

    host.vctx.beginFrame();
    const left2 = host.vctx.component(Wp10Counter, "left", .{ .n = 3 });
    const right2 = host.vctx.component(Wp10Counter, "right", .{ .n = 4 });
    try std.testing.expectEqual(left.component.instance, left2.component.instance);
    try std.testing.expectEqual(right.component.instance, right2.component.instance);
    try std.testing.expectEqual(@as(u32, 1), (@as(*InstanceFor(Wp10Counter), @ptrCast(@alignCast(left2.component.instance)))).typed_state.count);
    try std.testing.expectEqual(@as(u32, 3), li.typed_props.n);
    try std.testing.expectEqual(@as(u32, 4), ri.typed_props.n);
    try std.testing.expectEqual(@as(usize, 2), host.registry.instances.count());

    var same: Wp10Counter.Props = .{ .n = 3 };
    var changed: Wp10Counter.Props = .{ .n = 9 };
    try std.testing.expect(!left.component.vtable.should_update(left.component.instance, @ptrCast(&same)));
    try std.testing.expect(left.component.vtable.should_update(left.component.instance, @ptrCast(&changed)));
}

const EffectBind = struct {
    slot: ir.RefSlot = .{},
    hits: *usize = undefined,
    mounted: *usize = undefined,
};

fn markChildEffect(raw: *anyopaque) ?*anyopaque {
    const b: *EffectBind = @ptrCast(@alignCast(raw));
    b.hits.* += 1;
    if (b.slot.obj != null) b.mounted.* += 1;
    return null;
}

const EffectChild = struct {
    pub const Props = struct { hits: *usize, mounted: *usize };
    pub const State = struct { hits: *usize, mounted: *usize };
    pub const Msg = void;
    pub fn create(p: Props, _: *anyopaque) !State {
        return .{ .hits = p.hits, .mounted = p.mounted };
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(s: *const State, _: Props, ctx: *ViewCtx(Msg)) View {
        const b = ctx.useRef(EffectBind, "child-bind", .{ .hits = s.hits, .mounted = s.mounted });
        ctx.useEffect("effect-child", 1, @ptrCast(&b.value), markChildEffect, null);
        return ctx.ref(ctx.text("child"), &b.value.slot);
    }
};

const EffectRoot = struct {
    pub const State = void;
    pub const Input = struct { hits: *usize, mounted: *usize };
    pub const Msg = void;
    pub fn create(_: Input, _: *anyopaque) !State {
        return;
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(_: *const State, in: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.component(EffectChild, "effect-child", .{ .hits = in.hits, .mounted = in.mounted });
    }
};

test "child component useEffect runs after host render commit with mounted ref" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var hits: usize = 0;
    var mounted: usize = 0;
    var host = try ComponentHost(EffectRoot).create(gpa, .{ .hits = &hits, .mounted = &mounted }, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    host.render();
    try std.testing.expectEqual(@as(usize, 1), hits);
    try std.testing.expectEqual(@as(usize, 1), mounted);
}

const AutoPageCtx = struct {
    tag: []const u8,
    index: usize,

    fn build(ctx: *ViewCtx(void), c: *AutoPageCtx) View {
        return ctx.text(c.tag);
    }
};

test "#277: scopedAuto stamps a stable content scope without a hand-written key" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(Wp10Root).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    var page1 = AutoPageCtx{ .tag = "sample-page-1", .index = 0 };
    var page4 = AutoPageCtx{ .tag = "sample-page-4", .index = 1 };

    host.vctx.beginFrame();
    const v1 = host.vctx.scopedAuto(AutoPageCtx, AutoPageCtx.build, &page1);
    const v4 = host.vctx.scopedAuto(AutoPageCtx, AutoPageCtx.build, &page4);
    try std.testing.expect(v1.scopeOrNull() != 0);
    try std.testing.expect(v1.scopeOrNull() != v4.scopeOrNull());
    try std.testing.expectEqual(auto_scope.autoScope(AutoPageCtx, &page1), v1.scopeOrNull());

    var page1_copy = AutoPageCtx{ .tag = "sample-page-1", .index = 0 };
    host.vctx.beginFrame();
    const v1b = host.vctx.scopedAuto(AutoPageCtx, AutoPageCtx.build, &page1_copy);
    try std.testing.expectEqual(v1.scopeOrNull(), v1b.scopeOrNull());

    host.vctx.beginFrame();
    const vkey = host.vctx.scoped(AutoPageCtx, "sample-page-1", AutoPageCtx.build, &page1);
    try std.testing.expectEqual(ViewCtx(void).scopeOf("sample-page-1"), vkey.scopeOrNull());
}

test "WP10: component identity includes the type; destroy is idempotent" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(Wp10Root).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    host.vctx.beginFrame();
    const a = host.vctx.component(Wp10Counter, "same", .{ .n = 1 });
    const b = host.vctx.component(Wp10Other, "same", {});
    try std.testing.expectEqual(a.component.scope, b.component.scope);
    try std.testing.expect(a.component.instance != b.component.instance);
    try std.testing.expect(a.component.instance.component_type != b.component.instance.component_type);
    try std.testing.expectEqual(@as(usize, 2), host.registry.instances.count());

    const inst = a.component.instance;
    const gen0 = inst.generation;
    inst.destroy();
    try std.testing.expect(inst.unmounted);
    try std.testing.expectEqual(gen0 +% 1, inst.generation);
    inst.destroy();
    try std.testing.expectEqual(gen0 +% 1, inst.generation);
}

test "WP12: instance Sender.push reaches its own update thunk via the single drain" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(Wp10Root).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    host.vctx.beginFrame();
    const v = host.vctx.component(Wp10Counter, "wp12-live", .{});
    const inst = v.component.instance;
    const typed: *InstanceFor(Wp10Counter) = @ptrCast(@alignCast(inst));
    try std.testing.expectEqual(inst.id, typed.vctx.sender.instance_id);
    try std.testing.expectEqual(inst.generation, typed.vctx.sender.generation);

    const msg: Wp10Counter.Msg = .inc;
    typed.vctx.sender.push(typed.vctx.sender.host, msg);
    try std.testing.expectEqual(@as(u32, 1), typed.typed_state.count);
    try std.testing.expectEqual(@as(usize, 0), inst.mailbox.items.len);
}

test "WP12: message posted to a dead generation is never delivered" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(Wp10Root).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    host.vctx.beginFrame();
    const v = host.vctx.component(Wp10Counter, "wp12-dead", .{});
    const inst = v.component.instance;
    const typed: *InstanceFor(Wp10Counter) = @ptrCast(@alignCast(inst));
    const dead_gen = inst.generation;
    const cell = inst.arena.allocator().create(Wp10Counter.Msg) catch unreachable;
    cell.* = .inc;
    inst.mailbox.append(inst.arena.allocator(), .{
        .instance_id = inst.id,
        .generation = dead_gen,
        .scope = inst.scope,
        .msg = @ptrCast(cell),
    }) catch unreachable;
    try std.testing.expectEqual(@as(usize, 1), inst.mailbox.items.len);

    inst.destroy();
    try std.testing.expectEqual(dead_gen +% 1, inst.generation);

    host.drain();
    try std.testing.expectEqual(@as(u32, 0), typed.typed_state.count);
    try std.testing.expectEqual(@as(usize, 0), inst.mailbox.items.len);
}

test "WP12: late worker completion for an unmounted instance is dropped, cleanup still runs" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(BgSpec).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();
    host.render();

    const Bridge = struct {
        fn runNow(_: *anyopaque, target: *anyopaque, invoke: *const fn (*anyopaque) callconv(.c) void) bool {
            invoke(target);
            return true;
        }
    };
    var dummy: u8 = 0;
    host.enqueue_ctx = @ptrCast(&dummy);
    host.enqueue_fn = Bridge.runNow;

    host.vctx.beginFrame();
    const v = host.vctx.component(Wp10Counter, "wp12-worker", .{});
    const inst = v.component.instance;
    const typed: *InstanceFor(Wp10Counter) = @ptrCast(@alignCast(inst));
    const dead_gen = inst.generation;
    inst.destroy();
    var cleaned = false;
    var job = BgJob{ .value = 7, .cleaned = &cleaned };
    try host.runBackgroundJobNowForInstance(inst.id, dead_gen, inst.scope, @ptrCast(&job), bgTask, bgCleanup);

    try std.testing.expect(cleaned);
    try std.testing.expectEqual(@as(u32, 0), typed.typed_state.count);
    try std.testing.expectEqual(@as(usize, 0), inst.mailbox.items.len);
    try std.testing.expectEqual(@as(u32, 0), host.state.value);
}

const Wp13Root = struct {
    pub const State = void;
    pub const Input = void;
    pub const Msg = void;
    pub fn create(_: Input, _: *anyopaque) !State {
        return {};
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(_: *const State, _: Input, _: *ViewCtx(Msg)) View {
        return .empty;
    }
};

fn wp13EffectRun(ctx: *anyopaque) ?*anyopaque {
    return ctx;
}
fn wp13EffectCleanup(raw: *anyopaque) void {
    const n: *usize = @ptrCast(@alignCast(raw));
    n.* += 1;
}

test "WP13: unmount runs cleanup once, retires C-family slots, reclaims after the callback stack" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(Wp13Root).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    host.vctx.beginFrame();
    const v = host.vctx.component(Wp10Counter, "wp13-cleanup", .{});
    const inst = v.component.instance;
    const typed: *InstanceFor(Wp10Counter) = @ptrCast(@alignCast(inst));

    var cleanups: usize = 0;
    typed.hook_state.effect("wp13-effect", 1, @ptrCast(&cleanups), wp13EffectRun, wp13EffectCleanup);
    typed.hook_state.flushEffects();
    _ = typed.vctx.clickRole("wp13-slot", .primary, .inc);
    try std.testing.expectEqual(@as(usize, 1), typed.slots.count());

    inst.unmount();
    try std.testing.expectEqual(@as(usize, 1), cleanups);
    try std.testing.expectEqual(@as(usize, 1), host.retired_slots.items.len);
    try std.testing.expectEqual(@as(usize, 0), host.registry.instances.count());

    host.drain();
    try std.testing.expectEqual(@as(usize, 0), host.retired_slots.items.len);
}

const Wp13Tracker = struct {
    app_unmounts: usize = 0,
    effect_cleanups: usize = 0,
    gen_at_unmount: instance_mod.Generation = 0,
};

const Wp13Reentrant = struct {
    pub const Props = struct { tracker: *Wp13Tracker };
    pub const State = struct { tracker: *Wp13Tracker };
    pub const Msg = enum { noop };

    pub fn create(p: Props, _: *anyopaque) !State {
        return .{ .tracker = p.tracker };
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(_: *const State, _: Props, ctx: *ViewCtx(Msg)) View {
        return ctx.text("wp13");
    }
    pub fn unmount(s: *State, ctx: *anyopaque) void {
        const typed: *InstanceFor(Wp13Reentrant) = @ptrCast(@alignCast(ctx));
        s.tracker.app_unmounts += 1;
        s.tracker.gen_at_unmount = typed.base.generation;
        typed.base.unmount();
    }
};

fn wp13ReentrantEffectCleanup(raw: *anyopaque) void {
    const t: *Wp13Tracker = @ptrCast(@alignCast(raw));
    t.effect_cleanups += 1;
}

test "WP13: re-entrant unmount is safe — cleanup runs once, generation bumps once" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(Wp13Root).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    var tracker = Wp13Tracker{};
    host.vctx.beginFrame();
    const v = host.vctx.component(Wp13Reentrant, "wp13-reentrant", .{ .tracker = &tracker });
    const inst = v.component.instance;
    const typed: *InstanceFor(Wp13Reentrant) = @ptrCast(@alignCast(inst));
    typed.hook_state.effect("wp13-effect", 1, @ptrCast(&tracker), wp13EffectRun, wp13ReentrantEffectCleanup);
    typed.hook_state.flushEffects();

    inst.unmount();
    try std.testing.expectEqual(@as(usize, 1), tracker.app_unmounts);
    try std.testing.expectEqual(@as(instance_mod.Generation, 2), tracker.gen_at_unmount);
    try std.testing.expectEqual(@as(usize, 1), tracker.effect_cleanups);
    try std.testing.expectEqual(@as(usize, 0), host.registry.instances.count());
    host.drain();
    try std.testing.expectEqual(@as(usize, 0), host.retired_slots.items.len);
}

const Wp14Tracker = struct {
    owner_renders: usize = 0,
    child_renders: usize = 0,
};
var wp14_tracker: ?*Wp14Tracker = null;
var wp14_owner: ?*instance_mod.ComponentInstance = null;
var wp14_child: ?*instance_mod.ComponentInstance = null;

const Wp14Gated = struct {
    pub const Props = struct { tag: u32, tracker: *Wp14Tracker };
    pub const State = struct { local: u32 = 0 };
    pub const Msg = enum { bump };

    pub fn create(_: Props, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
        if (msg == .bump) s.local +%= 1;
    }
    pub fn should_update(a: Props, b: Props) bool {
        return a.tag != b.tag;
    }
    pub fn view(s: *const State, p: Props, ctx: *ViewCtx(Msg)) View {
        p.tracker.child_renders += 1;
        return ctx.text(ctx.fmt("gated {d}/{d}", .{ p.tag, s.local }));
    }
};

const Wp14Owner = struct {
    pub const Props = struct { tracker: *Wp14Tracker, child_tag: u32 };
    pub const State = struct { clicks: u32 = 0 };
    pub const Msg = enum { click };

    pub fn create(_: Props, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
        if (msg == .click) s.clicks += 1;
    }
    pub fn view(s: *const State, p: Props, ctx: *ViewCtx(Msg)) View {
        p.tracker.owner_renders += 1;
        const child = ctx.component(Wp14Gated, "gated", .{ .tag = p.child_tag, .tracker = p.tracker });
        wp14_child = child.component.instance;
        return ctx.vstack(8, &.{
            ctx.text(ctx.fmt("owner {d}", .{s.clicks})),
            child,
        });
    }
};

const Wp14Root = struct {
    pub const State = struct { child_tag: u32 = 1 };
    pub const Input = void;
    pub const Msg = enum { retag };

    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
        if (msg == .retag) s.child_tag += 1;
    }
    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        const owner = ctx.component(Wp14Owner, "wp14-owner", .{
            .tracker = wp14_tracker.?,
            .child_tag = s.child_tag,
        });
        wp14_owner = owner.component.instance;
        return owner;
    }
};

test "WP14: props gate skips child view(); state change and ancestor chain still render" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var tracker = Wp14Tracker{};
    wp14_tracker = &tracker;
    wp14_owner = null;
    wp14_child = null;
    defer wp14_tracker = null;

    var host = try ComponentHost(Wp14Root).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    host.render();

    const owner_inst = wp14_owner.?;
    const child_inst = wp14_child.?;
    const owner_typed: *InstanceFor(Wp14Owner) = @ptrCast(@alignCast(owner_inst));
    const child_typed: *InstanceFor(Wp14Gated) = @ptrCast(@alignCast(child_inst));
    try std.testing.expectEqual(@as(usize, 1), tracker.owner_renders);
    try std.testing.expectEqual(@as(usize, 1), tracker.child_renders);

    const bump: Wp14Gated.Msg = .bump;
    child_typed.vctx.sender.push(child_typed.vctx.sender.host, bump);
    try std.testing.expectEqual(@as(u32, 1), child_typed.typed_state.local);
    const child_renders_after_bump = tracker.child_renders;
    try std.testing.expect(child_renders_after_bump > 1);
    try std.testing.expect(tracker.owner_renders > 1);

    const click: Wp14Owner.Msg = .click;
    owner_typed.vctx.sender.push(owner_typed.vctx.sender.host, click);
    try std.testing.expectEqual(@as(u32, 1), owner_typed.typed_state.clicks);
    try std.testing.expect(tracker.owner_renders > 2);
    try std.testing.expectEqual(child_renders_after_bump, tracker.child_renders);
    try std.testing.expectEqual(child_inst, wp14_child.?);
    try std.testing.expectEqual(@as(u32, 1), child_typed.typed_state.local);

    host.send(.retag);
    try std.testing.expect(tracker.child_renders > child_renders_after_bump);
    try std.testing.expectEqual(child_inst, wp14_child.?);
    try std.testing.expectEqual(@as(u32, 1), child_typed.typed_state.local);
    try std.testing.expectEqual(@as(u32, 2), child_typed.typed_props.tag);
}

const PayloadSpec = struct {
    pub const State = struct { hits: usize = 0, from_sender: bool = false };
    pub const Input = void;
    pub const Msg = struct { from_sender: bool };

    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
        s.hits += 1;
        s.from_sender = msg.from_sender;
    }
    fn fill(_: PayloadSink, sender: ?*anyopaque) Msg {
        return .{ .from_sender = sender != null };
    }
    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.vstack(4, &.{
            ctx.text(ctx.fmt("hits={d}", .{s.hits})),
            ctx.textBoxPayload("", ctx.payloadClick("payload", fill)),
        });
    }
};

test "payload events compute the message from the sender and reuse their slot" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(PayloadSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    host.render();
    var handler: ?ir.HandlerRef = null;
    for (rec.recorded.items) |m| {
        if (m == .add_event) handler = m.add_event.handler;
    }
    try std.testing.expect(handler != null);
    const slot_before = host.payloads.get("0|payload|payload").?;

    const hr = handler.?.invoke(handler.?.ctx, @ptrFromInt(0x1000), null);
    try std.testing.expectEqual(@as(u32, 0), hr);
    try std.testing.expectEqual(@as(usize, 1), host.state.hits);
    try std.testing.expect(host.state.from_sender);

    rec.reset();
    host.render();
    try std.testing.expectEqual(slot_before, host.payloads.get("0|payload|payload").?);
    try std.testing.expectEqual(@as(usize, 0), rec.countKind(.add_event));
}

test "KeySlot: fill reads the args snapshot inside Invoke, never the sender" {
    const gpa = std.testing.allocator;
    const KeyMsg = struct { key: i32 = 0 };
    const Capture = struct {
        const Self = @This();

        out: *KeyMsg,
        calls: *usize,

        fn push(host: *anyopaque, msg: KeyMsg) void {
            const c: *Self = @ptrCast(@alignCast(host));
            c.out.* = msg;
            c.calls.* += 1;
        }
        fn fill(_: PayloadSink, args: ?*anyopaque) KeyMsg {
            const key: *const i32 = @ptrCast(@alignCast(args.?));
            return .{ .key = key.* };
        }
    };

    var out = KeyMsg{};
    var calls: usize = 0;
    var capture = Capture{ .out = &out, .calls = &calls };
    const sender = Sender(KeyMsg){ .host = @ptrCast(&capture), .push = Capture.push };
    const slot = try KeySlot(KeyMsg).createKeyArgs(gpa, sender, Capture.fill);
    defer gpa.destroy(slot);

    var sender_value: i32 = 99;
    var args_key: i32 = 9;
    const hr = KeySlot(KeyMsg).thunk(@ptrCast(slot), @ptrCast(&sender_value), @ptrCast(&args_key));
    try std.testing.expectEqual(@as(u32, 0), hr);
    try std.testing.expectEqual(@as(usize, 1), calls);
    try std.testing.expectEqual(@as(i32, 9), out.key);
    args_key = 27;
    try std.testing.expectEqual(@as(i32, 9), out.key);
}

const ArgsPayloadSpec = struct {
    pub const State = struct {
        hits: usize = 0,
        from_sender: bool = false,
        key: i32 = 0,
    };
    pub const Input = void;
    pub const Msg = struct { from_sender: bool, key: i32 };

    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
        s.hits += 1;
        s.from_sender = msg.from_sender;
        s.key = msg.key;
    }
    fn fillArgs(_: PayloadSink, sender: ?*anyopaque, args: ?*anyopaque) Msg {
        const key: *const i32 = @ptrCast(@alignCast(args.?));
        return .{ .from_sender = sender != null, .key = key.* };
    }
    pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.vstack(4, &.{
            ctx.textBoxPayload("", ctx.payloadArgsClick("args", fillArgs)),
        });
    }
};

test "ctx.payloadArgs forwards the 3rd ABI arg into Msg and snapshots it" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(ArgsPayloadSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    host.render();

    var handler: ?ir.HandlerRef = null;
    for (rec.recorded.items) |m| {
        if (m == .add_event) handler = m.add_event.handler;
    }
    try std.testing.expect(handler != null);

    const slot = host.payloads.get("0|payload|args").?;
    try std.testing.expectEqual(PayloadSlotKind.args, slot.kind);
    try std.testing.expect(slot.fill_args != null);
    try std.testing.expect(slot.fill == null);

    var args_cell: i32 = 42;
    const hr = handler.?.invoke(handler.?.ctx, @ptrFromInt(0x1000), @ptrCast(&args_cell));
    try std.testing.expectEqual(@as(u32, 0), hr);
    try std.testing.expectEqual(@as(usize, 1), host.state.hits);
    try std.testing.expect(host.state.from_sender);
    try std.testing.expectEqual(@as(i32, 42), host.state.key);
    args_cell = 7;
    try std.testing.expectEqual(@as(i32, 42), host.state.key);

    inline for (@typeInfo(ArgsPayloadSpec.Msg).@"struct".field_types) |T| {
        try std.testing.expect(T == bool or T == i32);
    }
}

const DetailLabelSpec = struct {
    pub const State = struct { offset: f64 = -1 };
    pub const Input = void;
    pub const Msg = struct { offset: f64 };
    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, m: Msg, _: *anyopaque) void {
        s.offset = m.offset;
    }
    fn label(_: f64, buf: []u8) []const u8 {
        return std.fmt.bufPrint(buf, "detail", .{}) catch "";
    }
    fn make(off: f64) Msg {
        return .{ .offset = off };
    }
    pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.annotatedScrollBarWithDetailLabels(.{ .small_change = 1 }, .{
            .on_detail_label_requested = ctx.detailLabelRequested("detail", label, make),
        });
    }
};

test "ctx.annotatedScrollBarWithDetailLabels attaches DetailLabelRequested EventId" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(DetailLabelSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    host.render();

    var hits: usize = 0;
    for (rec.recorded.items) |m| {
        if (m == .add_event and m.add_event.event == .annotated_scroll_bar_detail_label_requested) hits += 1;
    }
    try std.testing.expectEqual(@as(usize, 1), hits);

    const slot = host.payloads.get("0|payload|detail").?;
    try std.testing.expectEqual(PayloadSlotKind.args, slot.kind);
    try std.testing.expect(slot.fill_args != null);
}

const ScrollAnimSpec = struct {
    pub const State = struct { correlation: i32 = -1 };
    pub const Input = void;
    pub const Msg = struct { correlation: i32 = -1 };
    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, m: Msg, _: *anyopaque) void {
        s.correlation = m.correlation;
    }
    fn make(_: read_mod.ScrollAnimationPositions, correlation: i32) Msg {
        return .{ .correlation = correlation };
    }
    pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.scrollViewWithAnimation(ctx.text("content"), .{}, .{
            .on_scroll_animation_starting = ctx.scrollAnimationStarting("anim", make),
        });
    }
};

test "ctx.scrollViewWithAnimation attaches ScrollAnimationStarting EventId" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(ScrollAnimSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    host.render();

    var hits: usize = 0;
    for (rec.recorded.items) |m| {
        if (m == .add_event and m.add_event.event == .scroll_animation_starting) hits += 1;
    }
    try std.testing.expectEqual(@as(usize, 1), hits);

    const slot = host.payloads.get("0|payload|anim").?;
    try std.testing.expectEqual(PayloadSlotKind.args, slot.kind);
    try std.testing.expect(slot.fill_args != null);
}

const ScrollViewChangedSpec = struct {
    pub const State = struct { zoom: f64 = 0 };
    pub const Input = void;
    pub const Msg = struct { zoom: f64 = 0 };
    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, m: Msg, _: *anyopaque) void {
        s.zoom = m.zoom;
    }
    fn make(zoom: f64) Msg {
        return .{ .zoom = zoom };
    }
    pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.scrollViewerFull(ctx.text("content"), .{
            .on_view_changed = ctx.scrollViewerViewChanged("zoom", make),
        });
    }
};

test "ctx.scrollViewerViewChanged attaches ViewChanged EventId via scrollViewerFull" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(ScrollViewChangedSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    host.render();

    var hits: usize = 0;
    for (rec.recorded.items) |m| {
        if (m == .add_event and m.add_event.event == .scroll_viewer_view_changed) hits += 1;
    }
    try std.testing.expectEqual(@as(usize, 1), hits);

    const slot = host.payloads.get("0|payload|zoom").?;
    try std.testing.expectEqual(PayloadSlotKind.sender, slot.kind);
    try std.testing.expect(slot.fill != null);
}

const ManipulationCompletedSpec = struct {
    pub const State = struct { hits: u32 = 0 };
    pub const Input = void;
    pub const Msg = struct { done: bool = false };
    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, m: Msg, _: *anyopaque) void {
        if (m.done) s.hits += 1;
    }
    fn make() Msg {
        return .{ .done = true };
    }
    pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.scrollViewerFull(ctx.text("content"), .{
            .on_manipulation_completed = ctx.scrollViewerManipulationCompleted("manip", make()),
        });
    }
};

test "ctx.scrollViewerManipulationCompleted attaches ManipulationCompleted EventId via scrollViewerFull" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(ManipulationCompletedSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    host.render();

    var hits: usize = 0;
    for (rec.recorded.items) |m| {
        if (m == .add_event and m.add_event.event == .manipulation_completed) hits += 1;
    }
    try std.testing.expectEqual(@as(usize, 1), hits);

    try std.testing.expect(host.payloads.get("0|payload|manip") == null);
}

const ScrollLinkSpec = struct {
    pub const State = struct {};
    pub const Input = void;
    pub const Msg = struct {};
    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        const bar = ctx.linkScrollController(
            ctx.annotatedScrollBar(.{ .small_change = 1 }).named("bar"),
            "scroller",
        );
        const sv = ctx.scrollView(ctx.text("content"), .{}).named("scroller");
        return ctx.vstack(0, &.{ bar, sv });
    }
};

test "ctx.linkScrollController emits the generated link Value on the bar slot" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(ScrollLinkSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    host.render();

    var hits: usize = 0;
    for (rec.recorded.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .generated and
            m.set_prop.value == .annotated_scroll_controller_link)
        {
            const link = m.set_prop.value.annotated_scroll_controller_link;
            try std.testing.expectEqualStrings("bar", link.bar_name);
            try std.testing.expectEqualStrings("scroller", link.scroll_view_name);
            try std.testing.expectEqual(@as(usize, 1), m.set_prop.gen_slot.?);
            hits += 1;
        }
    }
    try std.testing.expectEqual(@as(usize, 1), hits);
}

const LabelsSpec = struct {
    pub const State = struct {};
    pub const Input = void;
    pub const Msg = struct {};
    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.annotatedScrollBarWithLabels(
            ctx.annotatedScrollBar(.{ .small_change = 1 }),
            &.{
                .{ .name = "Jan", .offset = 0 },
                .{ .name = "Jun", .offset = 150 },
            },
        );
    }
};

test "ctx.annotatedScrollBarWithLabels emits the generated labels Value on slot 2" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(LabelsSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    host.render();

    var hits: usize = 0;
    for (rec.recorded.items) |m| {
        if (m == .set_prop and m.set_prop.prop == .generated and
            m.set_prop.value == .annotated_labels)
        {
            const labels = m.set_prop.value.annotated_labels;
            try std.testing.expectEqual(@as(usize, 2), labels.len);
            try std.testing.expectEqualStrings("Jan", labels[0].name);
            try std.testing.expectEqual(@as(f64, 0), labels[0].offset);
            try std.testing.expectEqualStrings("Jun", labels[1].name);
            try std.testing.expectEqual(@as(f64, 150), labels[1].offset);
            try std.testing.expectEqual(@as(usize, 2), m.set_prop.gen_slot.?);
            hits += 1;
        }
    }
    try std.testing.expectEqual(@as(usize, 1), hits);
}

test "ctx.themeShadowAttach copies receivers out of caller-owned storage" {
    const gpa = std.testing.allocator;
    var store = CellViewCtxStore.init(gpa);
    defer store.deinit(gpa);
    var arena = std.heap.ArenaAllocator.init(gpa);
    defer arena.deinit();
    var vc = makeCellViewCtx(arena.allocator(), &arena, &store);

    var receiver: ir.RefSlot = .{};
    const backing = try gpa.create([1]*ir.RefSlot);
    backing.* = .{&receiver};
    const caller_ptr = @intFromPtr(backing.ptr);
    const v = vc.themeShadowAttach(vc.border(vc.text(""), .{}), .{
        .receivers = backing[0..],
        .translation = 32,
    });
    gpa.destroy(backing);

    const shadow = v.generated.style.shadow.?;
    try std.testing.expectEqual(@as(usize, 1), shadow.receivers.len);
    try std.testing.expect(@intFromPtr(shadow.receivers.ptr) != caller_ptr);
    try std.testing.expectEqual(@as(*ir.RefSlot, &receiver), shadow.receivers[0]);
}

const PointerSpec = struct {
    pub const State = struct {};
    pub const Input = void;
    pub const Msg = struct { entered: bool };
    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.withEvents(ctx.border(ctx.text("hover"), .{}), &.{
            ctx.pointerEntered("pe", .{ .entered = true })[0],
            ctx.pointerExited("px", .{ .entered = false })[0],
        });
    }
};

test "ctx.pointerEntered/pointerExited attach the EventIds via withEvents" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(PointerSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    host.render();

    var entered: usize = 0;
    var exited: usize = 0;
    for (rec.recorded.items) |m| {
        if (m == .add_event) {
            if (m.add_event.event == .pointer_entered) entered += 1;
            if (m.add_event.event == .pointer_exited) exited += 1;
        }
    }
    try std.testing.expectEqual(@as(usize, 1), entered);
    try std.testing.expectEqual(@as(usize, 1), exited);
}

const NavEventSpec = struct {
    pub const State = struct {};
    pub const Input = void;
    pub const Msg = struct { kind: u8 = 0, index: i32 = 0, settings: bool = false, key: i32 = 0 };
    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.withEvents(ctx.border(ctx.text("nav"), .{}), &.{
            ctx.bringIntoViewRequested("biv", .{ .kind = 1 })[0],
            ctx.tabViewAddTabButtonClick("add", .{ .kind = 2 })[0],
            ctx.keyboardAcceleratorInvoked("inv", .{ .kind = 3 })[0],
            ctx.breadcrumbItemClicked("crumb", struct {
                fn make(idx: i32) Msg {
                    return .{ .kind = 4, .index = idx };
                }
            }.make)[0],
            ctx.tabViewCloseRequested("close", struct {
                fn make(idx: i32) Msg {
                    return .{ .kind = 5, .index = idx };
                }
            }.make)[0],
            ctx.keyboardAcceleratorInvokedPayload("accel-payload", struct {
                fn make(s: read_mod.AcceleratorSnapshot) Msg {
                    return .{ .kind = 6, .key = s.key };
                }
            }.make)[0],
            .{
                .event = .navigation_view_selection_changed,
                .action = ctx.navSelectionChanged("navsel", struct {
                    fn make(s: read_mod.NavSelectionSnapshot) Msg {
                        return .{ .kind = 7, .settings = s.is_settings_selected };
                    }
                }.make),
            },
        });
    }
};

test "W3 navigation ctx bindings attach all six EventIds via withEvents" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(NavEventSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    host.render();

    const ids = [_]ir.EventId{
        .bring_into_view_requested,
        .tab_view_add_tab_button_click,
        .keyboard_accelerator_invoked,
        .breadcrumb_bar_item_clicked,
        .tab_view_tab_close_requested,
        .navigation_view_selection_changed,
    };
    for (ids) |id| {
        var hits: usize = 0;
        for (rec.recorded.items) |m| if (m == .add_event and m.add_event.event == id) {
            hits += 1;
        };
        const expected: usize = if (id == .keyboard_accelerator_invoked) 2 else 1;
        try std.testing.expectEqual(expected, hits);
    }
}

const GeometrySpec = struct {
    pub const State = struct {};
    pub const Input = void;
    pub const Msg = struct {};
    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        const path = ctx.pathGeometryGroup(&.{
            .{ .line_geometry = .{ .start = .{ 10, 10 }, .end = .{ 50, 30 } } },
            .{ .ellipse_geometry = .{ .center = .{ 40, 70 }, .radius_x = 12, .radius_y = 6 } },
        });
        const group = ctx.geometryGroupWithChildren(&.{
            .{ .rectangle_geometry = .{ .rect = .{ 30, 55, 100, 30 } } },
            .{ .rect = .{ 1, 2, 3, 4 } },
        }, .{ .fill_rule = .even_odd });
        return ctx.vstack(0, &.{ path, group });
    }
};

test "ctx.pathGeometryGroup / geometryGroupWithChildren emit typed geometry Values" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(GeometrySpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    host.render();

    var path_hits: usize = 0;
    var group_hits: usize = 0;
    var fill_rule_hits: usize = 0;
    for (rec.recorded.items) |m| {
        if (m != .set_prop or m.set_prop.prop != .generated) continue;
        switch (m.set_prop.value) {
            .geometry_group => |children| {
                try std.testing.expectEqual(@as(usize, 2), children.len);
                try std.testing.expectEqual(std.meta.Tag(ir.GeometryChild).line_geometry, std.meta.activeTag(children[0]));
                try std.testing.expectEqual(@as(f64, 10), children[0].line_geometry.start[0]);
                try std.testing.expectEqual(@as(f64, 30), children[0].line_geometry.end[1]);
                try std.testing.expectEqual(std.meta.Tag(ir.GeometryChild).ellipse_geometry, std.meta.activeTag(children[1]));
                try std.testing.expectEqual(@as(f64, 12), children[1].ellipse_geometry.radius_x);
                try std.testing.expectEqual(@as(f64, 6), children[1].ellipse_geometry.radius_y);
                path_hits += 1;
            },
            .geometry_children => |children| {
                try std.testing.expectEqual(@as(usize, 2), children.len);
                try std.testing.expectEqual(std.meta.Tag(ir.GeometryChild).rectangle_geometry, std.meta.activeTag(children[0]));
                try std.testing.expectEqual(@as(f64, 100), children[0].rectangle_geometry.rect[2]);
                try std.testing.expectEqual(std.meta.Tag(ir.GeometryChild).rect, std.meta.activeTag(children[1]));
                try std.testing.expectEqual(@as(f64, 1), children[1].rect[0]);
                group_hits += 1;
            },
            .flag => |fr| {
                if (m.set_prop.gen_slot != null and
                    m.set_prop.gen_slot.? == gen_ctrl.Prop.geometry_group.fill_rule and
                    fr == @as(i32, @backingInt(gen_ctrl.FillRule.even_odd))) fill_rule_hits += 1;
            },
            else => {},
        }
    }
    try std.testing.expectEqual(@as(usize, 1), path_hits);
    try std.testing.expectEqual(@as(usize, 1), group_hits);
    try std.testing.expectEqual(@as(usize, 1), fill_rule_hits);
}

test "PayloadSlot dispatches by kind: sender-only ignores args, args-kind sees both" {
    const gpa = std.testing.allocator;
    const M = struct { a: i32 = 0, b: i32 = 0 };
    const Sink = struct {
        const Self = @This();
        out: *M,
        fn push(host: *anyopaque, msg: M) void {
            const self: *Self = @ptrCast(@alignCast(host));
            self.out.* = msg;
        }
        fn bySender(_: PayloadSink, sender: ?*anyopaque) M {
            const v: *const i32 = @ptrCast(@alignCast(sender.?));
            return .{ .a = v.* };
        }
        fn byArgs(_: PayloadSink, sender: ?*anyopaque, args: ?*anyopaque) M {
            const sv: *const i32 = @ptrCast(@alignCast(sender.?));
            const av: *const i32 = @ptrCast(@alignCast(args.?));
            return .{ .a = sv.*, .b = av.* };
        }
    };

    var out1 = M{};
    var sink1 = Sink{ .out = &out1 };
    const sender1 = Sender(M){ .host = @ptrCast(&sink1), .push = Sink.push };
    const sender_only = try PayloadSlot(M).create(gpa, sender1, Sink.bySender);
    defer gpa.destroy(sender_only);
    var sender_v: i32 = 11;
    var args_v: i32 = 22;
    _ = PayloadSlot(M).thunk(@ptrCast(sender_only), @ptrCast(&sender_v), @ptrCast(&args_v));
    try std.testing.expectEqual(@as(i32, 11), out1.a);
    try std.testing.expectEqual(@as(i32, 0), out1.b);
    var out2 = M{};
    var sink2 = Sink{ .out = &out2 };
    const sender2 = Sender(M){ .host = @ptrCast(&sink2), .push = Sink.push };
    const args_aware = try PayloadSlot(M).createArgs(gpa, sender2, Sink.byArgs);
    defer gpa.destroy(args_aware);
    _ = PayloadSlot(M).thunk(@ptrCast(args_aware), @ptrCast(&sender_v), @ptrCast(&args_v));
    try std.testing.expectEqual(@as(i32, 11), out2.a);
    try std.testing.expectEqual(@as(i32, 22), out2.b);
}

const W2CmdCtx = struct { calls: usize = 0 };
var w2_cmd_ctx = W2CmdCtx{};

fn w2CmdBody(raw: *anyopaque, _: u64) anyerror!void {
    const c: *W2CmdCtx = @ptrCast(@alignCast(raw));
    c.calls += 1;
}
fn w2CmdCan(_: *anyopaque) bool {
    return true;
}

const W2Spec = struct {
    pub const State = struct { seen: i32 = 0 };
    pub const Input = void;
    pub const Msg = struct { key: i32 = 0 };

    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
        s.seen = msg.key;
    }
    fn fill(_: PayloadSink, args: ?*anyopaque) Msg {
        const k: *const i32 = @ptrCast(@alignCast(args.?));
        return .{ .key = k.* };
    }
    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        _ = ctx.usePersisted(i32, "count", s.seen);
        _ = ctx.useCommand("save", .{
            .ctx = @ptrCast(&w2_cmd_ctx),
            .@"fn" = w2CmdBody,
            .can_execute_fn = w2CmdCan,
        }, 100);
        _ = ctx.useValidationContext("form");
        const scope = ctx.focusScope();
        _ = scope.add(ctx.elementRef());
        _ = ctx.focusTrap(scope, true);
        return ctx.withEvents(ctx.text("x"), &ctx.keyDownPayload("kd", fill));
    }
};

test "W2 wiring: engine slots are created once and reused across renders" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(W2Spec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    host.render();
    try std.testing.expectEqual(@as(usize, 1), host.hooks.persisteds.count());
    try std.testing.expectEqual(@as(usize, 1), host.hooks.commands.count());
    try std.testing.expectEqual(@as(usize, 1), host.hooks.validations.count());
    try std.testing.expectEqual(@as(usize, 1), host.key_slots.count());
    try std.testing.expectEqual(@as(usize, 1), host.focus_traps.count());
    const slot_before = host.key_slots.get("0|key|kd").?;

    try std.testing.expectEqual(@as(i32, 7), host.vctx.usePersisted(i32, "count", 7));
    try std.testing.expectEqual(@as(i32, 7), host.vctx.usePersisted(i32, "count", 7));

    host.render();
    try std.testing.expectEqual(slot_before, host.key_slots.get("0|key|kd").?);
    try std.testing.expectEqual(@as(usize, 1), host.hooks.commands.count());
    try std.testing.expectEqual(@as(usize, 1), host.hooks.validations.count());
    try std.testing.expectEqual(@as(usize, 1), host.focus_traps.count());

    var key: i32 = 9;
    _ = KeySlot(W2Spec.Msg).thunk(@ptrCast(slot_before), @ptrCast(&key), @ptrCast(&key));
    try std.testing.expectEqual(@as(i32, 9), host.state.seen);
}

const InfFetchCtx = struct { calls: usize = 0 };
fn infFetch(raw: *anyopaque, pi: usize, _: u64, _: infinite_mod.CancelToken) anyerror!infinite_mod.Page(i32, usize) {
    const c: *InfFetchCtx = @ptrCast(@alignCast(raw));
    c.calls += 1;
    const start = pi * 2;
    const items = try std.heap.page_allocator.alloc(i32, 2);
    items[0] = @intCast(start);
    items[1] = @intCast(start + 1);
    return .{ .items = items, .next_cursor = pi + 1, .total_count = 6 };
}

const InfSpec = struct {
    pub const State = struct { deps: u64 = 1 };
    pub const Input = void;
    pub const Msg = enum { noop };
    var fetch_ctx = InfFetchCtx{};

    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        const r = ctx.useInfiniteResource(i32, usize, infFetch, @ptrCast(&fetch_ctx), 0, s.deps, .{ .page_size = 2 });
        _ = r.ItemAt(0);
        _ = ctx.useDataSource(i32, .{
            .ctx = @ptrCast(&fetch_ctx),
            .load = struct {
                fn f(raw: *anyopaque, pi: usize, ps: usize) anyerror!infinite_mod.DataPage(i32) {
                    const c: *InfFetchCtx = @ptrCast(@alignCast(raw));
                    c.calls += 1;
                    const items = try std.heap.page_allocator.alloc(i32, ps);
                    for (items, 0..) |*it, i| it.* = @intCast(pi * ps + i);
                    return .{ .items = items, .total_count = 4 };
                }
            }.f,
        }, .{}, .{ .page_size = 2 });
        return ctx.text("inf");
    }
};

test "W2b wiring: useInfiniteResource/useDataSource reuse keyed slots and reset on deps change" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(InfSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    const ctx = &host.vctx;

    ctx.beginFrame();
    const a = ctx.useInfiniteResource(i32, usize, infFetch, @ptrCast(&InfSpec.fetch_ctx), 0, 1, .{ .page_size = 2 });
    const ds = ctx.useDataSource(i32, .{
        .ctx = @ptrCast(&InfSpec.fetch_ctx),
        .load = struct {
            fn f(raw: *anyopaque, pi: usize, ps: usize) anyerror!infinite_mod.DataPage(i32) {
                const cc: *InfFetchCtx = @ptrCast(@alignCast(raw));
                cc.calls += 1;
                const items = try std.heap.page_allocator.alloc(i32, ps);
                for (items, 0..) |*it, i| it.* = @intCast(pi * ps + i);
                return .{ .items = items, .total_count = 4 };
            }
        }.f,
    }, .{}, .{ .page_size = 2 });
    try std.testing.expectEqual(@as(usize, 2), host.hooks.infinites.count());
    try std.testing.expect(a.ItemAt(0) == null);
    try std.testing.expectEqual(@as(i32, 0), a.ItemAt(0).?);
    _ = ds.ItemAt(0);

    ctx.beginFrame();
    const b = ctx.useInfiniteResource(i32, usize, infFetch, @ptrCast(&InfSpec.fetch_ctx), 0, 1, .{ .page_size = 2 });
    _ = ctx.useDataSource(i32, .{
        .ctx = @ptrCast(&InfSpec.fetch_ctx),
        .load = struct {
            fn f2(raw: *anyopaque, pi: usize, ps: usize) anyerror!infinite_mod.DataPage(i32) {
                const cc: *InfFetchCtx = @ptrCast(@alignCast(raw));
                cc.calls += 1;
                const items = try std.heap.page_allocator.alloc(i32, ps);
                for (items, 0..) |*it, i| it.* = @intCast(pi * ps + i);
                return .{ .items = items, .total_count = 4 };
            }
        }.f2,
    }, .{}, .{ .page_size = 2 });
    try std.testing.expectEqual(a.engine, b.engine);
    try std.testing.expectEqual(@as(usize, 2), host.hooks.infinites.count());

    ctx.beginFrame();
    const c = ctx.useInfiniteResource(i32, usize, infFetch, @ptrCast(&InfSpec.fetch_ctx), 0, 2, .{ .page_size = 2 });
    try std.testing.expectEqual(a.engine, c.engine);
    try std.testing.expectEqual(@as(u64, 2), c.generation());
    try std.testing.expectEqual(@as(usize, 2), host.hooks.infinites.count());
}

const NavTestSpec = struct {
    const NavState = struct { depth: u32 = 2 };

    pub const State = struct {
        nav: *NavState,

        fn chrome(s: *const State) ir.NavChrome {
            return .{ .ctx = s.nav, .can_go_back = canBack, .go_back = goBack };
        }
        fn canBack(ctx: *anyopaque) bool {
            const n: *NavState = @ptrCast(@alignCast(ctx));
            return n.depth > 0;
        }
        fn goBack(ctx: *anyopaque) bool {
            const n: *NavState = @ptrCast(@alignCast(ctx));
            if (n.depth == 0) return false;
            n.depth -= 1;
            return true;
        }
    };
    pub const Input = *NavState;
    pub const Msg = enum { noop };

    pub fn create(input: Input, _: *anyopaque) !State {
        input.* = .{};
        return .{ .nav = input };
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.vstack(4, &.{
            ctx.text(ctx.fmt("depth={d}", .{s.nav.depth})),
            ctx.buttonPayload("Back", ctx.backClick("back", s.chrome())),
        });
    }
};

test "ctx.backClick mutates nav state and requests a re-render with zero Msg logic" {
    const gpa = std.testing.allocator;
    var nav = NavTestSpec.NavState{};
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(NavTestSpec).create(gpa, &nav, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    host.render();
    try std.testing.expectEqual(@as(u32, 2), nav.depth);
    const renders_before = host.renders;

    var handler: ?ir.HandlerRef = null;
    for (rec.recorded.items) |m| {
        if (m == .add_event) handler = m.add_event.handler;
    }
    try std.testing.expect(handler != null);
    const hr = handler.?.invoke(handler.?.ctx, null, null);
    try std.testing.expectEqual(@as(u32, 0), hr);

    try std.testing.expectEqual(@as(u32, 1), nav.depth);
    try std.testing.expectEqual(renders_before + 1, host.renders);
}

const NavTagSpec = struct {
    const NavState = struct { current: u8 = 0, navigations: u32 = 0 };
    pub const State = struct {
        nav: *NavState,
        fn chrome(s: *const State) ir.NavChrome {
            return .{ .ctx = s.nav, .can_go_back = canBack, .go_back = goBack, .navigate_tag = navTag };
        }
        fn canBack(ctx: *anyopaque) bool {
            const n: *NavState = @ptrCast(@alignCast(ctx));
            return n.current != 0;
        }
        fn goBack(_: *anyopaque) bool {
            return false;
        }
        fn navTag(ctx: *anyopaque, tag: []const u8) bool {
            const n: *NavState = @ptrCast(@alignCast(ctx));
            if (tag.len == 0) return false;
            n.navigations += 1;
            n.current = if (std.mem.eql(u8, tag, "detail")) 1 else 2;
            return true;
        }
    };
    pub const Input = *NavState;
    pub const Msg = enum { noop };
    pub fn create(input: Input, _: *anyopaque) !State {
        input.* = .{};
        return .{ .nav = input };
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.vstack(4, &.{
            ctx.buttonPayload("nav", ctx.navTagClick("nav-tag", s.chrome(), struct {
                fn reader(_: PayloadSink, _: ?*anyopaque, arg: ?*anyopaque) @import("read.zig").Text {
                    const SENTINEL: ?*anyopaque = @ptrFromInt(0xBEEF);
                    const tag: []const u8 = if (arg == SENTINEL) "detail" else "";
                    return @import("read.zig").Text.fromSlice(tag);
                }
            }.reader)),
        });
    }
};

test "ctx.navTagClick reads tag from args, ignores empty (spurious) tags" {
    const gpa = std.testing.allocator;
    var nav = NavTagSpec.NavState{};
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(NavTagSpec).create(gpa, &nav, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    host.render();

    var handler: ?ir.HandlerRef = null;
    for (rec.recorded.items) |m| {
        if (m == .add_event) handler = m.add_event.handler;
    }
    try std.testing.expect(handler != null);

    const hr_spurious = handler.?.invoke(handler.?.ctx, @ptrFromInt(0xBEEF), null);
    try std.testing.expectEqual(@as(u32, 0), hr_spurious);
    try std.testing.expectEqual(@as(u32, 0), nav.navigations);

    const hr_real = handler.?.invoke(handler.?.ctx, null, @ptrFromInt(0xBEEF));
    try std.testing.expectEqual(@as(u32, 0), hr_real);
    try std.testing.expectEqual(@as(u32, 1), nav.navigations);
    try std.testing.expectEqual(@as(u8, 1), nav.current);
}

const NavHookSpec = struct {
    const Route = enum { home, detail, settings };
    const GuardCtx = struct { allow: bool = true, hits: usize = 0, lifecycle_hits: usize = 0 };
    const State = struct { guard: *GuardCtx };
    pub const Input = *GuardCtx;
    pub const Msg = enum { noop };

    fn eq(a: Route, b: Route) bool {
        return a == b;
    }
    fn routeKey(r: Route) []const u8 {
        return @tagName(r);
    }
    fn fromTag(tag: []const u8) ?Route {
        if (std.mem.eql(u8, tag, "detail")) return .detail;
        if (std.mem.eql(u8, tag, "settings")) return .settings;
        return null;
    }
    fn guard(raw: *anyopaque, _: Route, _: Route, _: navigation_mod.Mode) bool {
        const g: *GuardCtx = @ptrCast(@alignCast(raw));
        g.hits += 1;
        return g.allow;
    }
    fn lifecycle(raw: *anyopaque, _: navigation_mod.Lifecycle, _: navigation_mod.Mode) void {
        const g: *GuardCtx = @ptrCast(@alignCast(raw));
        g.lifecycle_hits += 1;
    }

    pub fn create(input: Input, _: *anyopaque) !State {
        return .{ .guard = input };
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        const h = ctx.useNavigation(Route, "root", .{
            .allocator = std.heap.page_allocator,
            .initial = .home,
            .equal = eq,
            .key = routeKey,
            .from_tag = fromTag,
            .guard = guard,
            .guard_ctx = @ptrCast(s.guard),
        });
        ctx.useNavigationLifecycle(Route, "root", h, .{
            .ctx = @ptrCast(s.guard),
            .invoke = lifecycle,
        });
        return ctx.buttonPayload("Back", ctx.backClick("back", h.chrome()));
    }
};

test "W2b: useNavigation reuses one Handle; guard vetoes navigation (no double stack)" {
    const gpa = std.testing.allocator;
    var guard = NavHookSpec.GuardCtx{};
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(NavHookSpec).create(gpa, &guard, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    host.render();
    try std.testing.expectEqual(@as(usize, 1), host.hooks.navigations.count());
    const raw = host.hooks.navigationGet("root") orelse return error.MissingNavSlot;
    const h: *navigation_mod.Handle(NavHookSpec.Route) = @ptrCast(@alignCast(raw));
    try std.testing.expectEqual(NavHookSpec.Route.home, h.current());
    try std.testing.expect(h.nav.cfg.lifecycle != null);
    try std.testing.expectEqual(@as(usize, 1), h.depth());

    try std.testing.expect(h.navigate(.detail, .{}));
    try std.testing.expectEqual(NavHookSpec.Route.detail, h.current());
    try std.testing.expectEqual(@as(usize, 2), h.depth());
    try std.testing.expect(guard.lifecycle_hits > 0);

    guard.allow = false;
    try std.testing.expect(!h.navigate(.settings, .{}));
    try std.testing.expectEqual(NavHookSpec.Route.detail, h.current());
    try std.testing.expectEqual(@as(usize, 2), h.depth());

    host.render();
    const raw2 = host.hooks.navigationGet("root") orelse return error.MissingNavSlot;
    const h2: *navigation_mod.Handle(NavHookSpec.Route) = @ptrCast(@alignCast(raw2));
    try std.testing.expectEqual(h, h2);
    try std.testing.expectEqual(@as(usize, 1), host.hooks.navigations.count());
    try std.testing.expectEqual(NavHookSpec.Route.detail, h2.current());
    try std.testing.expectEqual(@as(usize, 2), h2.depth());
}

const ChromeCfgSpec = struct {
    const NavState = struct { depth: u32 = 2 };
    const Mode = enum { explicit_false, explicit_true, nav_derived, default };
    const Input = struct { mode: Mode, nav: *NavState };

    pub const State = struct {
        mode: Mode,
        nav: *NavState,
        fn chrome(s: *const State) ir.NavChrome {
            return .{ .ctx = s.nav, .can_go_back = canBack, .go_back = goBack };
        }
        fn canBack(ctx: *anyopaque) bool {
            const n: *NavState = @ptrCast(@alignCast(ctx));
            return n.depth > 0;
        }
        fn goBack(ctx: *anyopaque) bool {
            const n: *NavState = @ptrCast(@alignCast(ctx));
            if (n.depth == 0) return false;
            n.depth -= 1;
            return true;
        }
    };
    pub const Msg = enum { noop };

    pub fn create(input: Input, _: *anyopaque) !State {
        return .{ .mode = input.mode, .nav = input.nav };
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        const cfg: TitleBarConfig = switch (s.mode) {
            .explicit_false => .{ .back_button_visible = false, .navigation = s.chrome() },
            .explicit_true => .{ .back_button_visible = true, .navigation = s.chrome() },
            .nav_derived => .{ .navigation = s.chrome() },
            .default => .{},
        };
        return ctx.titleBar("tb", cfg);
    }
};

fn chromeSlotFlag(rec: *const @import("recording.zig").RecordingAdapter, slot: usize) ?i32 {
    var found: ?i32 = null;
    for (rec.recorded.items) |m| {
        if (m == .set_prop and ir.isGeneratedProperty(m.set_prop.prop) and
            m.set_prop.gen_slot.? == slot)
        {
            switch (m.set_prop.value) {
                .flag => |v| found = v,
                else => {},
            }
        }
    }
    return found;
}

test "TitleBarConfig: explicit back_button_visible wins over .navigation derivation" {
    const gpa = std.testing.allocator;
    {
        var nav = ChromeCfgSpec.NavState{ .depth = 2 };
        var rec = @import("recording.zig").RecordingAdapter.init(gpa);
        defer rec.deinit();
        var host = try ComponentHost(ChromeCfgSpec).create(gpa, .{ .mode = .explicit_false, .nav = &nav }, @ptrCast(&rec), rec.asAdapter());
        defer host.deinit();
        host.render();
        try std.testing.expectEqual(@as(?i32, 0), chromeSlotFlag(&rec, 2));
    }
    {
        var nav = ChromeCfgSpec.NavState{ .depth = 0 };
        var rec = @import("recording.zig").RecordingAdapter.init(gpa);
        defer rec.deinit();
        var host = try ComponentHost(ChromeCfgSpec).create(gpa, .{ .mode = .explicit_true, .nav = &nav }, @ptrCast(&rec), rec.asAdapter());
        defer host.deinit();
        host.render();
        try std.testing.expectEqual(@as(?i32, 1), chromeSlotFlag(&rec, 2));
    }
}

test "TitleBarConfig: .navigation derives back visibility from canGoBack when unset" {
    const gpa = std.testing.allocator;
    {
        var nav = ChromeCfgSpec.NavState{ .depth = 2 };
        var rec = @import("recording.zig").RecordingAdapter.init(gpa);
        defer rec.deinit();
        var host = try ComponentHost(ChromeCfgSpec).create(gpa, .{ .mode = .nav_derived, .nav = &nav }, @ptrCast(&rec), rec.asAdapter());
        defer host.deinit();
        host.render();
        try std.testing.expectEqual(@as(?i32, 1), chromeSlotFlag(&rec, 2));
    }
    {
        var nav = ChromeCfgSpec.NavState{ .depth = 0 };
        var rec = @import("recording.zig").RecordingAdapter.init(gpa);
        defer rec.deinit();
        var host = try ComponentHost(ChromeCfgSpec).create(gpa, .{ .mode = .nav_derived, .nav = &nav }, @ptrCast(&rec), rec.asAdapter());
        defer host.deinit();
        host.render();
        try std.testing.expectEqual(@as(?i32, 0), chromeSlotFlag(&rec, 2));
    }
}

const PaneCfgSpec = struct {
    const NavState = struct { depth: u32 = 1, pane_open: bool = true };
    const Input = struct { nav: *NavState };
    pub const State = struct {
        nav: *NavState,
        fn chrome(s: *const State) ir.NavChrome {
            return .{
                .ctx = s.nav,
                .can_go_back = canBack,
                .go_back = goBack,
                .is_pane_open = isOpen,
                .toggle_pane = toggle,
            };
        }
        fn canBack(ctx: *anyopaque) bool {
            const n: *NavState = @ptrCast(@alignCast(ctx));
            return n.depth > 0;
        }
        fn goBack(ctx: *anyopaque) bool {
            const n: *NavState = @ptrCast(@alignCast(ctx));
            if (n.depth == 0) return false;
            n.depth -= 1;
            return true;
        }
        fn isOpen(ctx: *anyopaque) bool {
            const n: *NavState = @ptrCast(@alignCast(ctx));
            return n.pane_open;
        }
        fn toggle(ctx: *anyopaque) bool {
            const n: *NavState = @ptrCast(@alignCast(ctx));
            n.pane_open = !n.pane_open;
            return true;
        }
    };
    pub const Msg = enum { noop };
    pub fn create(input: Input, _: *anyopaque) !State {
        return .{ .nav = input.nav };
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.titleBar("tb", .{ .navigation = s.chrome(), .pane_toggle_visible = true });
    }
};

test "TitleBarConfig: .navigation auto-wires PaneToggleRequested to toggle_pane" {
    const gpa = std.testing.allocator;
    var nav = PaneCfgSpec.NavState{};
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(PaneCfgSpec).create(gpa, .{ .nav = &nav }, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    host.render();

    var handler: ?ir.HandlerRef = null;
    for (rec.recorded.items) |m| {
        if (m == .add_event and m.add_event.event == .title_pane_toggle_requested)
            handler = m.add_event.handler;
    }
    const h = handler orelse return error.MissingPaneToggleEvent;

    try std.testing.expect(nav.pane_open);
    _ = h.invoke(h.ctx, null, null);
    try std.testing.expect(!nav.pane_open);
}

const TitleIconCfgSpec = struct {
    const Mode = enum { uri, empty, explicit };
    pub const Input = Mode;
    pub const State = struct { mode: Mode };
    pub const Msg = enum { noop };
    pub fn create(input: Mode, _: *anyopaque) !State {
        return .{ .mode = input };
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(s: *const State, _: Mode, ctx: *ViewCtx(Msg)) View {
        const cfg: TitleBarConfig = switch (s.mode) {
            .uri => .{ .icon_uri = "ms-appx:///titlebar-icon.png" },
            .empty => .{ .icon_uri = "" },
            .explicit => .{
                .icon_uri = "ms-appx:///ignored.png",
                .icon = ctx.text("manual-icon"),
            },
        };
        return ctx.titleBar("tb", cfg);
    }
};

fn titleIconChild(rec: *const @import("recording.zig").RecordingAdapter) ?ir.ObjectId {
    for (rec.recorded.items) |m| {
        if (m == .set_relation and ir.isGeneratedRelation(m.set_relation.rel) and
            m.set_relation.gen_slot != null and m.set_relation.gen_slot.? == 3)
            return m.set_relation.child;
    }
    return null;
}

fn iconChildFlag(rec: *const @import("recording.zig").RecordingAdapter, id: ir.ObjectId, slot: usize) ?i32 {
    for (rec.recorded.items) |m| {
        if (m == .set_prop and m.set_prop.id == id and
            m.set_prop.gen_slot != null and m.set_prop.gen_slot.? == slot)
            switch (m.set_prop.value) {
                .flag => |v| return v,
                else => {},
            };
    }
    return null;
}

fn iconChildText(rec: *const @import("recording.zig").RecordingAdapter, id: ir.ObjectId, slot: usize) ?[]const u8 {
    for (rec.recorded.items) |m| {
        if (m == .set_prop and m.set_prop.id == id and
            m.set_prop.gen_slot != null and m.set_prop.gen_slot.? == slot)
            switch (m.set_prop.value) {
                .text => |v| return v,
                else => {},
            };
    }
    return null;
}

test "TitleBarConfig.icon_uri wraps an ImageIconSource" {
    const gpa = std.testing.allocator;
    const Rec = @import("recording.zig").RecordingAdapter;

    {
        var rec = Rec.init(gpa);
        defer rec.deinit();
        var host = try ComponentHost(TitleIconCfgSpec).create(gpa, .uri, @ptrCast(&rec), rec.asAdapter());
        defer host.deinit();
        host.render();
        const id = titleIconChild(&rec) orelse return error.MissingIconChild;
        try std.testing.expectEqualStrings("ms-appx:///titlebar-icon.png", iconChildText(&rec, id, 0).?);
        try std.testing.expect(iconChildFlag(&rec, id, 1) == null);
    }
    {
        var rec = Rec.init(gpa);
        defer rec.deinit();
        var host = try ComponentHost(TitleIconCfgSpec).create(gpa, .empty, @ptrCast(&rec), rec.asAdapter());
        defer host.deinit();
        host.render();
        try std.testing.expect(titleIconChild(&rec) == null);
    }
    {
        var rec = Rec.init(gpa);
        defer rec.deinit();
        var host = try ComponentHost(TitleIconCfgSpec).create(gpa, .explicit, @ptrCast(&rec), rec.asAdapter());
        defer host.deinit();
        host.render();
        const id = titleIconChild(&rec) orelse return error.MissingIconChild;
        try std.testing.expect(iconChildFlag(&rec, id, 1) == null);
        try std.testing.expect(iconChildText(&rec, id, 0) == null);
    }
}

test "asChildren accepts both slice and tuple forms" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(TestSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    const ctx = &host.vctx;
    const a = ctx.text("a");
    const b = ctx.text("b");

    const from_slice = ctx.asChildren(&.{ a, b });
    const from_tuple = ctx.asChildren(.{ a, b });
    try std.testing.expectEqual(@as(usize, 2), from_slice.len);
    try std.testing.expectEqual(@as(usize, 2), from_tuple.len);
    try std.testing.expectEqualStrings("a", from_tuple[0].text.value);
    try std.testing.expectEqualStrings("b", from_tuple[1].text.value);
}

test "ctx full-config helpers return bare Views (textFull/buttonFull/checkBoxFull)" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(TestSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    const ctx = &host.vctx;

    const t = ctx.textFull(.{ .key = "t", .value = "Hi", .font_size = 18, .max_lines = 1 });
    try std.testing.expect(t == .text);
    try std.testing.expectEqualStrings("Hi", t.text.value);
    try std.testing.expectEqual(@as(?f64, 18), t.text.style.font_size);
    try std.testing.expectEqual(@as(?i32, 1), t.text.style.max_lines);

    const kids = ctx.asChildren(.{ t, ctx.buttonFull("OK", .{ .key = "b" }) });
    try std.testing.expectEqual(@as(usize, 2), kids.len);
    try std.testing.expect(kids[0] == .text);
    try std.testing.expect(kids[1] == .button);
    try std.testing.expectEqualStrings("OK", kids[1].button.content.text.value);

    const cb = ctx.checkBoxFull("Agree", .{ .key = "cb", .font_size = 14 });
    try std.testing.expect(cb == .check_box);
    try std.testing.expectEqualStrings("Agree", cb.check_box.content.text.value);
    try std.testing.expectEqual(@as(?f64, 14), cb.check_box.style.font_size);
}

test "ctx.textFull accepts an IsTextTrimmedChanged payload (TextBlock DSL entry)" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(TestSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    const ctx = &host.vctx;

    const S = struct {
        fn fill(_: PayloadSink, _: ?*anyopaque) TestSpec.Msg {
            return .inc;
        }
    };
    const v = ctx.textFull(.{
        .value = "clipped text",
        .on_is_text_trimmed_changed = ctx.payload("trim", S.fill),
    });
    try std.testing.expect(v == .text);
    try std.testing.expectEqualStrings("clipped text", v.text.value);
    try std.testing.expect(v.text.on_is_text_trimmed_changed != null);
}

test "back event slot reuses its stable ctx across renders" {
    const gpa = std.testing.allocator;
    var nav = NavTestSpec.NavState{};
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(NavTestSpec).create(gpa, &nav, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    host.render();
    const slot_before = host.nav_slots.get("0|nav|back").?;
    rec.reset();
    host.render();
    try std.testing.expectEqual(slot_before, host.nav_slots.get("0|nav|back").?);
    try std.testing.expectEqual(@as(usize, 0), rec.countKind(.add_event));
}

const TestSpec = struct {
    pub const State = struct { count: u32 = 0 };
    pub const Input = void;
    pub const Msg = enum { inc, inc_twice };

    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, msg: Msg, host: *anyopaque) void {
        _ = host;
        switch (msg) {
            .inc => s.count += 1,
            .inc_twice => s.count += 2,
        }
    }
    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        const label = ctx.fmt("Count: {d}", .{s.count});
        return ctx.border(ctx.vstack(12, &.{
            ctx.text(label),
            ctx.button("+", .inc),
        }), .{});
    }
};

test "ComponentHost mounts, updates, and renders minimal mutations" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();

    var host = try ComponentHost(TestSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    host.render();
    try std.testing.expectEqual(@as(usize, 1), host.renders);
    try std.testing.expect(host.rootId() != null);
    const first = rec.recorded.items.len;
    try std.testing.expect(first > 0);
    try std.testing.expect(rec.countKind(.create) > 0);
    try std.testing.expectEqual(@as(usize, 1), rec.countKind(.add_event));

    rec.reset();
    host.send(.inc);
    try std.testing.expectEqual(@as(u32, 1), host.state.count);
    try std.testing.expectEqual(@as(usize, 2), host.renders);
    try std.testing.expectEqual(@as(usize, 1), rec.countKind(.set_prop));
    try std.testing.expectEqual(@as(usize, 0), rec.countKind(.create));
    try std.testing.expectEqual(@as(usize, 0), rec.countKind(.destroy));
    try std.testing.expectEqual(@as(usize, 0), rec.countKind(.add_event));
}

test "drain batches multiple messages and guards re-entrancy" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(TestSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    host.render();
    rec.reset();
    host.send(.inc);
    host.send(.inc_twice);
    try std.testing.expectEqual(@as(u32, 3), host.state.count);
    try std.testing.expectEqual(@as(usize, 3), host.renders);
    try std.testing.expectEqual(@as(usize, 0), host.budget_hits);
}

var owned_release_calls: usize = 0;

const OwnedSpec = struct {
    pub const State = struct {
        owned_len: usize = 0,
        plain_count: usize = 0,
    };
    pub const Input = void;
    pub const Msg = union(enum) {
        owned_text: read_mod.OwnedText,
        plain: void,
    };

    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn releaseMsg(allocator: std.mem.Allocator, msg: Msg) void {
        owned_release_calls += 1;
        switch (msg) {
            .owned_text => |owned| {
                var copy = owned;
                copy.deinit(allocator);
            },
            .plain => {},
        }
    }
    pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
        switch (msg) {
            .owned_text => |owned| s.owned_len = owned.slice().len,
            .plain => s.plain_count += 1,
        }
    }
    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.text(ctx.fmt("owned={d}", .{s.owned_len}));
    }
};

test "owned Msg is deinit'd exactly once after update (no leak/double-free)" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(OwnedSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    host.render();

    var long: [read_mod.TEXT_CAPACITY + 40]u8 = undefined;
    @memset(&long, 'z');
    var owned = try read_mod.ownedTextFromUtf8(gpa, &long);
    const expected_len = owned.slice().len;
    try std.testing.expect(expected_len > read_mod.TEXT_CAPACITY);

    owned_release_calls = 0;
    host.send(.{ .owned_text = owned });
    owned = .{};
    try std.testing.expectEqual(@as(usize, 1), owned_release_calls);
    try std.testing.expectEqual(expected_len, host.state.owned_len);

    host.send(.plain);
    try std.testing.expectEqual(@as(usize, 2), owned_release_calls);
    try std.testing.expectEqual(@as(usize, 1), host.state.plain_count);
}

fn makeOwnedText(owned: read_mod.OwnedText) OwnedSpec.Msg {
    return .{ .owned_text = owned };
}

test "ownedPayload binds an owned slot and wraps the callback snapshot" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(OwnedSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    host.render();

    const action = host.vctx.ownedPayload("owned-in", makeOwnedText);
    try std.testing.expect(action.invoke != noopInvoke);
    const slot = host.payloads.get("0|payload|owned-in");
    try std.testing.expect(slot != null);

    const msg = slot.?.fill.?(.{ .host = @ptrCast(&rec), .allocator = gpa }, null);
    switch (msg) {
        .owned_text => |owned| try std.testing.expectEqual(@as(usize, 0), owned.slice().len),
        .plain => unreachable,
    }
}

const LoopSpec = struct {
    pub const State = struct { n: usize = 0 };
    pub const Input = void;
    pub const Msg = struct { again: bool = true };
    pub const HostCtx = struct { host: ?*anyopaque = null };

    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
        s.n += 1;
        _ = msg;
    }
    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.text(ctx.fmt("n={d}", .{s.n}));
    }
};

test "drain budget caps runaway message loops" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(LoopSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    for (0..DRAIN_BUDGET + 10) |_| {
        try host.mailbox.append(.{});
    }
    host.drain();
    try std.testing.expectEqual(DRAIN_BUDGET, host.state.n);
    try std.testing.expectEqual(@as(usize, 1), host.budget_hits);
    try std.testing.expectEqual(@as(usize, 10), host.mailbox.items.len);
}

test "callback slots are reused across renders (stable identity)" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(TestSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    host.render();
    const slot1 = host.slots.get("0|auto-1|primary").?;
    host.render();
    const slot2 = host.slots.get("0|auto-1|primary").?;
    try std.testing.expectEqual(@as(*anyopaque, @ptrCast(slot1)), @as(*anyopaque, @ptrCast(slot2)));
    try std.testing.expectEqual(@as(usize, 1), host.slots.count());
}

test "MVU: two plain-Msg handlers get distinct auto slots (#276)" {
    const RoleSpec = struct {
        pub const State = struct { value: u32 = 0 };
        pub const Input = void;
        pub const Msg = enum { turn_on, turn_off };

        pub fn create(_: Input, _: *anyopaque) !State {
            return .{};
        }
        pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
            s.value = if (msg == .turn_on) 1 else 0;
        }
        pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
            return ctx.hstack(8, &.{
                ctx.button("on", .turn_on),
                ctx.button("off", .turn_off),
            });
        }
    };

    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(RoleSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();

    host.render();
    try std.testing.expectEqual(@as(usize, 2), host.slots.count());
    const on_slot = host.slots.get("0|auto-1|primary").?;
    const off_slot = host.slots.get("0|auto-2|primary").?;
    try std.testing.expect(on_slot != off_slot);

    host.render();
    try std.testing.expectEqual(@as(usize, 2), host.slots.count());
    try std.testing.expectEqual(on_slot, host.slots.get("0|auto-1|primary").?);
    try std.testing.expectEqual(off_slot, host.slots.get("0|auto-2|primary").?);
}

const BgSpec = struct {
    pub const State = struct { value: u32 = 0, updates: usize = 0 };
    pub const Input = void;
    pub const Msg = u32;

    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
        s.value = msg;
        s.updates += 1;
    }
    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.text(ctx.fmt("v={d}", .{s.value}));
    }
};

const BgJob = struct {
    value: u32,
    cleaned: *bool,
};

fn bgTask(state: *anyopaque) u32 {
    const job: *BgJob = @ptrCast(@alignCast(state));
    return job.value;
}

fn bgCleanup(_: *ComponentHost(BgSpec), state: *anyopaque) void {
    const job: *BgJob = @ptrCast(@alignCast(state));
    job.cleaned.* = true;
}

test "spawnBackground: worker Msg reaches update through the enqueue bridge" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(BgSpec).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();
    host.render();

    const Bridge = struct {
        fn runNow(_: *anyopaque, target: *anyopaque, invoke: *const fn (*anyopaque) callconv(.c) void) bool {
            invoke(target);
            return true;
        }
    };
    var dummy: u8 = 0;
    host.enqueue_ctx = @ptrCast(&dummy);
    host.enqueue_fn = Bridge.runNow;

    var cleaned = false;
    var job = BgJob{ .value = 42, .cleaned = &cleaned };
    try host.runBackgroundJobNow(@ptrCast(&job), bgTask, bgCleanup);

    try std.testing.expect(cleaned);
    try std.testing.expectEqual(@as(u32, 42), host.state.value);
    try std.testing.expectEqual(@as(usize, 1), host.state.updates);
    try std.testing.expectEqual(@as(usize, 0), host.mailbox.items.len);
}

test "spawnBackground: false enqueue = shutdown race; cleanup runs, no message" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(BgSpec).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();
    host.render();

    const Bridge = struct {
        fn deny(_: *anyopaque, _: *anyopaque, _: *const fn (*anyopaque) callconv(.c) void) bool {
            return false;
        }
    };
    var dummy: u8 = 0;
    host.enqueue_ctx = @ptrCast(&dummy);
    host.enqueue_fn = Bridge.deny;

    var cleaned = false;
    var job = BgJob{ .value = 7, .cleaned = &cleaned };
    try host.runBackgroundJobNow(@ptrCast(&job), bgTask, bgCleanup);

    try std.testing.expect(cleaned);
    try std.testing.expectEqual(@as(usize, 0), host.state.updates);
    try std.testing.expectEqual(@as(usize, 0), host.mailbox.items.len);
}

test "spawnBackground without a dispatcher fails fast" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(BgSpec).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();

    var cleaned = false;
    var job = BgJob{ .value = 1, .cleaned = &cleaned };
    try std.testing.expectError(
        error.NoDispatcher,
        host.runBackgroundJobNow(@ptrCast(&job), bgTask, bgCleanup),
    );
    try std.testing.expect(!cleaned);
}

const MigratedSpec = struct {
    const Kind = enum { rating, menu, pivot, toggle, command, app_bar_button_flyout, menu_bar_with };
    const Input = struct { kind: Kind };
    pub const State = struct { kind: Kind };
    pub const Msg = enum { noop };

    pub fn create(input: Input, _: *anyopaque) !State {
        return .{ .kind = input.kind };
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return switch (s.kind) {
            .rating => ctx.ratingControl(.{}),
            .menu => ctx.menuFlyout(.{ .items = &.{.{ .text = "A" }} }),
            .pivot => ctx.pivot(.{ .items = &.{"A"} }),
            .toggle => ctx.toggleButton(ctx.text("T"), .{ .is_checked = true, .is_three_state = false }),
            .command => ctx.appBarButtonWithCommand(ctx.text("Save"), .{}, .{ .label = "Save" }),
            .app_bar_button_flyout => ctx.appBarButtonWithFlyout(
                ctx.text("Sort"),
                ctx.menuFlyout(.{ .items = &.{.{ .text = "A" }} }),
                .{},
            ),
            .menu_bar_with => ctx.menuBarWith(.{ .items = &.{.{
                .text = "File",
                .access_key = "F",
                .children = &.{.{ .text = "New" }},
            }} }),
        };
    }
};

fn recordedGenValue(rec: *const @import("recording.zig").RecordingAdapter, slot: usize) ?ir.Value {
    for (rec.recorded.items) |m| {
        if (m == .set_prop and ir.isGeneratedProperty(m.set_prop.prop) and
            m.set_prop.gen_slot.? == slot) return m.set_prop.value;
    }
    return null;
}

test "docs/19 §2.3: migrated helpers emit required props and native payload slots" {
    const gpa = std.testing.allocator;
    const recording = @import("recording.zig");

    {
        var rec = recording.RecordingAdapter.init(gpa);
        defer rec.deinit();
        var host = try ComponentHost(MigratedSpec).create(gpa, .{ .kind = .rating }, @ptrCast(&rec), rec.asAdapter());
        defer host.deinit();
        host.render();
        const v = recordedGenValue(&rec, gen_controls.Prop.rating_control.value).?;
        try std.testing.expect(v == .number);
        try std.testing.expectEqual(@as(f64, 0), v.number);
    }
    {
        var rec = recording.RecordingAdapter.init(gpa);
        defer rec.deinit();
        var host = try ComponentHost(MigratedSpec).create(gpa, .{ .kind = .menu }, @ptrCast(&rec), rec.asAdapter());
        defer host.deinit();
        host.render();
        const v = recordedGenValue(&rec, 0).?;
        try std.testing.expect(v == .menu_items);
        try std.testing.expectEqual(@as(usize, 1), v.menu_items.len);
    }
    {
        var rec = recording.RecordingAdapter.init(gpa);
        defer rec.deinit();
        var host = try ComponentHost(MigratedSpec).create(gpa, .{ .kind = .pivot }, @ptrCast(&rec), rec.asAdapter());
        defer host.deinit();
        host.render();
        const v = recordedGenValue(&rec, gen_controls.Prop.pivot.items).?;
        try std.testing.expect(v == .items);
        try std.testing.expectEqual(@as(usize, 1), v.items.len);
    }
    {
        var rec = recording.RecordingAdapter.init(gpa);
        defer rec.deinit();
        var host = try ComponentHost(MigratedSpec).create(gpa, .{ .kind = .toggle }, @ptrCast(&rec), rec.asAdapter());
        defer host.deinit();
        host.render();
        const v = recordedGenValue(&rec, gen_controls.Prop.toggle_button.is_checked).?;
        try std.testing.expect(v == .opt_bool);
        try std.testing.expectEqual(@as(?bool, true), v.opt_bool);
    }
    {
        var rec = recording.RecordingAdapter.init(gpa);
        defer rec.deinit();
        var host = try ComponentHost(MigratedSpec).create(gpa, .{ .kind = .command }, @ptrCast(&rec), rec.asAdapter());
        defer host.deinit();
        host.render();
        const v = recordedGenValue(&rec, ViewCtx(MigratedSpec.Msg).command_prop_slot).?;
        try std.testing.expect(v == .command_object);
        try std.testing.expectEqualStrings("Save", v.command_object.label);
    }
}

test "menuBarWith: a submenu tree rides the MenuBar .menu_items payload" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(MigratedSpec).create(
        gpa,
        .{ .kind = .menu_bar_with },
        @ptrCast(&rec),
        rec.asAdapter(),
    );
    defer host.deinit();
    host.render();
    const v = recordedGenValue(&rec, gen_ctrl.Prop.menu_bar.items).?;
    try std.testing.expect(v == .menu_items);
    try std.testing.expectEqual(@as(usize, 1), v.menu_items.len);
    try std.testing.expectEqualStrings("File", v.menu_items[0].text);
    try std.testing.expectEqualStrings("F", v.menu_items[0].access_key);
    try std.testing.expectEqual(@as(usize, 1), v.menu_items[0].children.len);
}

test "W7: appBarButtonWithFlyout compiles and mounts slot 0 + slot 1 children" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(MigratedSpec).create(
        gpa,
        .{ .kind = .app_bar_button_flyout },
        @ptrCast(&rec),
        rec.asAdapter(),
    );
    defer host.deinit();
    host.render();
}

const DateTimeCfgSpec = struct {
    const Kind = enum { date_picker, calendar_date_picker, calendar_view, time_picker };
    const Input = struct {
        kind: Kind,
        explicit: bool = false,
        override: bool = false,
    };
    pub const State = Input;
    pub const Msg = enum { noop };

    pub fn create(input: Input, _: *anyopaque) !State {
        return input;
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    fn overrideBuild(_: void, c: *ViewCtx(Msg)) View {
        return c.datePicker(.{});
    }
    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        if (s.override) return ctx.provideLocale("fr-FR", {}, overrideBuild);
        return switch (s.kind) {
            .date_picker => ctx.datePicker(if (s.explicit)
                .{ .language = "fr-FR", .calendar_identifier = "PersianCalendar" }
            else
                .{}),
            .calendar_date_picker => ctx.calendarDatePicker(if (s.explicit)
                .{ .language = "fr-FR", .calendar_identifier = "PersianCalendar" }
            else
                .{}),
            .calendar_view => ctx.calendarView(if (s.explicit)
                .{ .language = "fr-FR", .calendar_identifier = "PersianCalendar" }
            else
                .{}),
            .time_picker => ctx.timePicker(if (s.explicit) .{ .language = "fr-FR" } else .{}),
        };
    }
};

fn recordedGenText(rec: *const @import("recording.zig").RecordingAdapter, slot: usize) ?[]const u8 {
    const v = recordedGenValue(rec, slot) orelse return null;
    return switch (v) {
        .text => |t| t,
        else => null,
    };
}

test "#199: date/time configs inherit the framework locale; explicit config wins" {
    const gpa = std.testing.allocator;
    const i18n = @import("i18n.zig");
    const catalog = i18n.Catalog{ .bundles = &.{}, .default_locale = "en-US" };
    i18n.resetForTests();
    defer i18n.resetForTests();
    i18n.install(&catalog, "zh-CN");

    {
        var rec = @import("recording.zig").RecordingAdapter.init(gpa);
        defer rec.deinit();
        var host = try ComponentHost(DateTimeCfgSpec).create(gpa, .{ .kind = .date_picker }, @ptrCast(&rec), rec.asAdapter());
        defer host.deinit();
        host.render();
        try std.testing.expectEqualStrings("zh-CN", recordedGenText(&rec, gen_controls.Prop.date_picker.language).?);
        try std.testing.expectEqualStrings("GregorianCalendar", recordedGenText(&rec, gen_controls.Prop.date_picker.calendar_identifier).?);
    }
    {
        var rec = @import("recording.zig").RecordingAdapter.init(gpa);
        defer rec.deinit();
        var host = try ComponentHost(DateTimeCfgSpec).create(gpa, .{ .kind = .date_picker, .explicit = true }, @ptrCast(&rec), rec.asAdapter());
        defer host.deinit();
        host.render();
        try std.testing.expectEqualStrings("fr-FR", recordedGenText(&rec, gen_controls.Prop.date_picker.language).?);
        try std.testing.expectEqualStrings("PersianCalendar", recordedGenText(&rec, gen_controls.Prop.date_picker.calendar_identifier).?);
    }
    {
        var rec = @import("recording.zig").RecordingAdapter.init(gpa);
        defer rec.deinit();
        var host = try ComponentHost(DateTimeCfgSpec).create(gpa, .{ .kind = .calendar_view }, @ptrCast(&rec), rec.asAdapter());
        defer host.deinit();
        host.render();
        try std.testing.expectEqualStrings("zh-CN", recordedGenText(&rec, gen_controls.Prop.calendar_view.language).?);
        try std.testing.expect(recordedGenText(&rec, gen_controls.Prop.calendar_view.calendar_identifier) == null);
    }
    {
        var rec = @import("recording.zig").RecordingAdapter.init(gpa);
        defer rec.deinit();
        var host = try ComponentHost(DateTimeCfgSpec).create(gpa, .{ .kind = .date_picker, .override = true }, @ptrCast(&rec), rec.asAdapter());
        defer host.deinit();
        host.render();
        try std.testing.expectEqualStrings("fr-FR", recordedGenText(&rec, gen_controls.Prop.date_picker.language).?);
    }
}

const HooksSpec = struct {
    pub const State = struct { count: u32 = 0, show: bool = true };
    pub const Input = void;
    pub const Msg = enum { inc, toggle };

    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
        switch (msg) {
            .inc => s.count += 1,
            .toggle => s.show = !s.show,
        }
    }
    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        const renders = ctx.useRef(u32, "renders", 0);
        renders.value += 1;

        const doubled = ctx.useMemo(u32, "doubled", @as(u64, s.count), @ptrCast(renders), computeDoubled);
        const label = ctx.text(ctx.fmt("c={d} d={d} r={d}", .{ s.count, doubled, renders.value }));
        if (!s.show) return label;

        const slot = ctx.useRef(?*ir.RefSlot, "elref", null);
        if (slot.value == null) slot.value = ctx.elementRef();
        const box = ctx.vstack(8, &.{label});
        return ctx.ref(box, slot.value.?);
    }
    fn computeDoubled(p: *anyopaque) u32 {
        const r: *hooks_mod.Ref(u32) = @ptrCast(@alignCast(p));
        return r.value * 2;
    }
};

test "ComponentHost: useMemo/useRef persist across renders through ViewCtx" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(HooksSpec).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();

    host.render();
    try std.testing.expectEqual(@as(usize, 2), host.hooks.refs.count());
    try std.testing.expectEqual(@as(usize, 1), host.hooks.memos.count());

    const r1 = host.hooks.refs.get("renders").?;
    host.render();
    const r2 = host.hooks.refs.get("renders").?;
    try std.testing.expectEqual(r1, r2);
    try std.testing.expectEqual(@as(u32, 2), @as(*hooks_mod.Ref(u32), @ptrCast(@alignCast(r2))).value);

    host.send(.inc);
    try std.testing.expectEqual(@as(usize, 2), host.hooks.refs.count());
    try std.testing.expectEqual(@as(usize, 1), host.hooks.memos.count());
}

test "ElementRef: adapter writes back on mount, ref survives re-render, clears on unmount" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(HooksSpec).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();

    host.render();
    const cell = @as(*hooks_mod.Ref(?*ir.RefSlot), @ptrCast(@alignCast(host.hooks.refs.get("elref").?)));
    const slot = cell.value.?;
    try std.testing.expect(slot.obj != null);
    host.send(.inc);
    try std.testing.expectEqual(slot, cell.value.?);
    try std.testing.expect(slot.obj != null);

    host.send(.toggle);
    try std.testing.expect(slot.obj == null);
}

test "ElementRef: generated Flyout (descriptor 36) gets a native pointer too, not just FrameworkElement" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();

    const FlyoutRefSpec = struct {
        pub const State = struct { show: bool = true };
        pub const Input = void;
        pub const Msg = enum { toggle };
        pub fn create(_: Input, _: *anyopaque) !State {
            return .{};
        }
        pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
            if (msg == .toggle) s.show = !s.show;
        }
        pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
            const cell = ctx.useRef(?*ir.RefSlot, "flyout-ref", null);
            if (cell.value == null) cell.value = ctx.elementRef();
            if (!s.show) return ctx.text("no flyout");
            const fly = ctx.flyout(ctx.text("inside"), .{ .placement = .bottom });
            return ctx.ref(fly, cell.value.?);
        }
    };

    var host = try ComponentHost(FlyoutRefSpec).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();
    host.render();

    const cell = @as(*hooks_mod.Ref(?*ir.RefSlot), @ptrCast(@alignCast(host.hooks.refs.get("flyout-ref").?)));
    const slot = cell.value.?;
    try std.testing.expect(slot.obj != null);

    var saw_ref_on_generated_create = false;
    for (rec.recorded.items) |m| switch (m) {
        .create => |c| if (c.ref != null and c.kind == .generated) {
            saw_ref_on_generated_create = true;
        },
        else => {},
    };
    try std.testing.expect(saw_ref_on_generated_create);

    host.send(.toggle);
    try std.testing.expect(slot.obj == null);
}

const EffectSpec = struct {
    pub const State = struct { n: u32 = 0 };
    pub const Input = void;
    pub const Msg = enum { inc };

    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
        if (msg == .inc) s.n += 1;
    }
    var counter: *usize = undefined;

    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        ctx.useEffect("on-n", @as(u64, s.n), @ptrCast(counter), onNEffect, null);
        const slot = ctx.useRef(?*ir.RefSlot, "focus-slot", null);
        if (slot.value == null) slot.value = ctx.elementRef();
        ctx.focus(slot.value.?, .programmatic);
        const box = ctx.ref(ctx.border(ctx.text(ctx.fmt("n={d}", .{s.n})), .{}), slot.value.?);
        return box;
    }
    fn onNEffect(p: *anyopaque) ?*anyopaque {
        const c: *usize = @ptrCast(@alignCast(p));
        c.* += 1;
        return null;
    }
};

test "ComponentHost: useEffect runs after commit and focus requests reach the adapter" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(EffectSpec).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();

    var runs: usize = 0;
    EffectSpec.counter = &runs;

    host.render();
    try std.testing.expectEqual(@as(usize, 1), runs);
    try std.testing.expect(!host.hooks.effects.getPtr("on-n").?.pending);
    try std.testing.expectEqual(@as(usize, 1), rec.countKind(.focus));
    try std.testing.expectEqual(@as(usize, 0), host.hooks.focus_requests.items.len);

    host.render();
    try std.testing.expectEqual(@as(usize, 1), runs);
    try std.testing.expectEqual(@as(usize, 2), rec.countKind(.focus));

    host.send(.inc);
    try std.testing.expectEqual(@as(usize, 2), runs);
}

const I18nGateCatalog = i18n_mod.Catalog{
    .default_locale = "en-US",
    .bundles = &.{
        .{ .lang = "en-US", .entries = &.{.{ .k = "App.Title", .v = "Title" }} },
        .{ .lang = "zh-CN", .entries = &.{.{ .k = "App.Title", .v = "标题" }} },
    },
};

test "A5: setLocale re-renders only hosts that consumed i18n in their last view" {
    const gpa = std.testing.allocator;
    i18n_mod.resetForTests();
    defer i18n_mod.resetForTests();
    i18n_mod.install(&I18nGateCatalog, "en-US");
    const ConsumerSpec = struct {
        pub const State = void;
        pub const Input = void;
        pub const Msg = enum { tick };
        pub fn create(_: Input, _: *anyopaque) !State {
            return {};
        }
        pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
        pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
            return ctx.text(ctx.tr(.app_title));
        }
    };
    const PlainSpec = struct {
        pub const State = void;
        pub const Input = void;
        pub const Msg = enum { tick };
        pub fn create(_: Input, _: *anyopaque) !State {
            return {};
        }
        pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
        pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
            return ctx.text("literal");
        }
    };

    var consumer_rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer consumer_rec.deinit();
    var plain_rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer plain_rec.deinit();
    var consumer = try ComponentHost(ConsumerSpec).create(gpa, {}, null, consumer_rec.asAdapter());
    defer consumer.deinit();
    var plain = try ComponentHost(PlainSpec).create(gpa, {}, null, plain_rec.asAdapter());
    defer plain.deinit();

    consumer.render();
    plain.render();
    try std.testing.expectEqual(@as(usize, 1), consumer.renders);
    try std.testing.expectEqual(@as(usize, 1), plain.renders);
    try std.testing.expect(consumer.vctx.used_i18n);
    try std.testing.expect(!plain.vctx.used_i18n);

    i18n_mod.setLocale("zh-CN");
    try std.testing.expectEqual(@as(usize, 2), consumer.renders);
    try std.testing.expectEqual(@as(usize, 1), plain.renders);
}

test "A5: a host that starts consuming i18n later is picked up on the next switch" {
    const gpa = std.testing.allocator;
    i18n_mod.resetForTests();
    defer i18n_mod.resetForTests();
    i18n_mod.install(&I18nGateCatalog, "en-US");

    const ToggleSpec = struct {
        pub const State = struct { use_i18n: bool = false };
        pub const Input = void;
        pub const Msg = enum { enable };
        pub fn create(_: Input, _: *anyopaque) !State {
            return .{};
        }
        pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
            if (msg == .enable) s.use_i18n = true;
        }
        pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
            return ctx.text(if (s.use_i18n) ctx.tr(.app_title) else "literal");
        }
    };

    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(ToggleSpec).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();

    host.render();
    try std.testing.expect(!host.vctx.used_i18n);
    try std.testing.expectEqual(@as(usize, 1), host.renders);

    i18n_mod.setLocale("zh-CN");
    try std.testing.expectEqual(@as(usize, 1), host.renders);
    host.send(.enable);
    try std.testing.expectEqual(@as(usize, 2), host.renders);
    try std.testing.expect(host.vctx.used_i18n);

    i18n_mod.setLocale("fr-FR");
    try std.testing.expectEqual(@as(usize, 3), host.renders);
}

const I18nSubtreeCatalog = i18n_mod.Catalog{
    .default_locale = "en-US",
    .bundles = &.{
        .{ .lang = "en-US", .entries = &.{
            .{ .k = "App.Title", .v = "Title" },
            .{ .k = "App.Count", .v = "Count" },
            .{ .k = "App.ItemCount", .v = "{n, plural, one{# item} other{# items}}" },
        } },
        .{
            .lang = "zh-CN",
            .entries = &.{
                .{ .k = "App.Title", .v = "标题" },
                .{ .k = "App.ItemCount", .v = "{n, plural, other{# 个项目}}" },
            },
        },
        .{ .lang = "ar-SA", .entries = &.{
            .{ .k = "App.Title", .v = "عنوان" },
        } },
    },
};

fn countTextMutation(rec: *const @import("recording.zig").RecordingAdapter, needle: []const u8) usize {
    var n: usize = 0;
    for (rec.recorded.items) |m| {
        switch (m) {
            .set_prop => |sp| switch (sp.value) {
                .text => |t| if (std.mem.eql(u8, t, needle)) {
                    n += 1;
                },
                else => {},
            },
            else => {},
        }
    }
    return n;
}

test "E74: one view() renders two sibling subtrees in different locales at once" {
    const gpa = std.testing.allocator;
    i18n_mod.resetForTests();
    defer i18n_mod.resetForTests();
    i18n_mod.install(&I18nSubtreeCatalog, "en-US");

    const SideBySide = struct {
        pub const State = void;
        pub const Input = void;
        pub const Msg = enum { tick };
        pub fn create(_: Input, _: *anyopaque) !State {
            return {};
        }
        pub fn update(_: *State, _: Msg, _: *anyopaque) void {}

        const Column = struct {
            fn build(_: void, ctx: *ViewCtx(Msg)) View {
                return ctx.text(ctx.tr(.app_title));
            }
        };

        pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
            return ctx.vstack(8, &.{
                ctx.provideLocale("zh-CN", {}, Column.build),
                ctx.provideLocale("en-US", {}, Column.build),
            });
        }
    };

    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(SideBySide).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();
    host.render();

    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "标题"));
    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "Title"));
    try std.testing.expect(host.vctx.used_i18n);
    try std.testing.expect(host.vctx.locale_override == null);
}

test "E74: nested provideLocale saves/restores the outer override" {
    const gpa = std.testing.allocator;
    i18n_mod.resetForTests();
    defer i18n_mod.resetForTests();
    i18n_mod.install(&I18nSubtreeCatalog, "en-US");

    const Nested = struct {
        pub const State = void;
        pub const Input = void;
        pub const Msg = enum { tick };
        pub fn create(_: Input, _: *anyopaque) !State {
            return {};
        }
        pub fn update(_: *State, _: Msg, _: *anyopaque) void {}

        const Inner = struct {
            fn build(_: void, ctx: *ViewCtx(Msg)) View {
                return ctx.text(ctx.tr(.app_title));
            }
        };
        const Outer = struct {
            fn build(_: void, ctx: *ViewCtx(Msg)) View {
                return ctx.vstack(4, &.{
                    ctx.text(ctx.tr(.app_title)),
                    ctx.provideLocale("en-US", {}, Inner.build),
                    ctx.text(ctx.tr(.app_title)),
                });
            }
        };

        pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
            return ctx.provideLocale("zh-CN", {}, Outer.build);
        }
    };

    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(Nested).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();
    host.render();

    try std.testing.expectEqual(@as(usize, 2), countTextMutation(&rec, "标题"));
    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "Title"));
    try std.testing.expect(host.vctx.locale_override == null);
}

test "E74: override missing key falls back to default locale, truly absent key markers" {
    const gpa = std.testing.allocator;
    i18n_mod.resetForTests();
    defer i18n_mod.resetForTests();
    i18n_mod.install(&I18nSubtreeCatalog, "en-US");

    const Fallback = struct {
        pub const State = void;
        pub const Input = void;
        pub const Msg = enum { tick };
        pub fn create(_: Input, _: *anyopaque) !State {
            return {};
        }
        pub fn update(_: *State, _: Msg, _: *anyopaque) void {}

        const Present = struct {
            fn build(_: void, ctx: *ViewCtx(Msg)) View {
                return ctx.text(ctx.tr(.app_count));
            }
        };
        const Absent = struct {
            fn build(_: void, ctx: *ViewCtx(Msg)) View {
                return ctx.text(ctx.tr(.app_switch));
            }
        };

        pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
            return ctx.vstack(4, &.{
                ctx.provideLocale("zh-CN", {}, Present.build),
                ctx.provideLocale("zh-CN", {}, Absent.build),
            });
        }
    };

    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(Fallback).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();
    host.render();

    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "Count"));
    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "[?? App.Switch ??]"));
}

test "E74: a global setLocale re-renders but never changes provider overrides" {
    const gpa = std.testing.allocator;
    i18n_mod.resetForTests();
    defer i18n_mod.resetForTests();
    i18n_mod.install(&I18nSubtreeCatalog, "zh-CN");
    const Mixed = struct {
        pub const State = void;
        pub const Input = void;
        pub const Msg = enum { tick };
        pub fn create(_: Input, _: *anyopaque) !State {
            return {};
        }
        pub fn update(_: *State, _: Msg, _: *anyopaque) void {}

        const Zh = struct {
            fn build(_: void, ctx: *ViewCtx(Msg)) View {
                return ctx.text(ctx.tr(.app_title));
            }
        };
        const En = struct {
            fn build(_: void, ctx: *ViewCtx(Msg)) View {
                return ctx.text(ctx.tr(.app_title));
            }
        };

        pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
            return ctx.vstack(4, &.{
                ctx.text(ctx.tr(.app_title)),             ctx.provideLocale("zh-CN", {}, Zh.build),
                ctx.provideLocale("en-US", {}, En.build),
            });
        }
    };

    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(Mixed).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();
    host.render();
    try std.testing.expectEqual(@as(usize, 2), countTextMutation(&rec, "标题"));
    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "Title"));

    i18n_mod.setLocale("en-US");
    try std.testing.expectEqual(@as(usize, 2), host.renders);
    try std.testing.expectEqual(@as(usize, 2), countTextMutation(&rec, "标题"));
    try std.testing.expectEqual(@as(usize, 2), countTextMutation(&rec, "Title"));
}

test "E74: provider root auto-sets language and RTL flow_direction" {
    const gpa = std.testing.allocator;
    i18n_mod.resetForTests();
    defer i18n_mod.resetForTests();
    i18n_mod.install(&I18nSubtreeCatalog, "en-US");

    const Rtl = struct {
        pub const State = void;
        pub const Input = void;
        pub const Msg = enum { tick };
        pub fn create(_: Input, _: *anyopaque) !State {
            return {};
        }
        pub fn update(_: *State, _: Msg, _: *anyopaque) void {}

        const Column = struct {
            fn build(_: void, ctx: *ViewCtx(Msg)) View {
                return ctx.text(ctx.tr(.app_title));
            }
        };

        pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
            return ctx.provideLocale("ar-SA", {}, Column.build);
        }
    };

    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(Rtl).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();
    host.render();

    var found_lang = false;
    var found_rtl = false;
    for (rec.recorded.items) |m| {
        switch (m) {
            .set_prop => |sp| {
                if (sp.prop == .language) {
                    switch (sp.value) {
                        .str => |s| if (std.mem.eql(u8, s, "ar-SA")) {
                            found_lang = true;
                        },
                        else => {},
                    }
                }
                if (sp.prop == .flow_direction) {
                    switch (sp.value) {
                        .flag => |v| if (v == @as(i32, @backingInt(view_mod.FlowDirection.right_to_left))) {
                            found_rtl = true;
                        },
                        else => {},
                    }
                }
            },
            else => {},
        }
    }
    try std.testing.expect(found_lang);
    try std.testing.expect(found_rtl);
}

test "D71: trPlural picks the subtree locale and stays behind the used_i18n gate" {
    const gpa = std.testing.allocator;
    i18n_mod.resetForTests();
    defer i18n_mod.resetForTests();
    i18n_mod.install(&I18nSubtreeCatalog, "en-US");

    const Plurals = struct {
        pub const State = void;
        pub const Input = void;
        pub const Msg = enum { tick };
        pub fn create(_: Input, _: *anyopaque) !State {
            return {};
        }
        pub fn update(_: *State, _: Msg, _: *anyopaque) void {}

        const Column = struct {
            fn build(_: void, ctx: *ViewCtx(Msg)) View {
                return ctx.text(ctx.trPlural(.app_itemcount, 1, .{}));
            }
        };

        pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
            return ctx.vstack(8, &.{
                ctx.provideLocale("zh-CN", {}, Column.build),
                ctx.provideLocale("en-US", {}, Column.build),
            });
        }
    };

    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(Plurals).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();
    host.render();

    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "1 个项目"));
    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "1 item"));
    try std.testing.expect(host.vctx.used_i18n);
    try std.testing.expect(host.vctx.locale_override == null);
}

test "D71: trNumber/trCurrency/trDate/trList honor provideLocale + used_i18n gate" {
    const gpa = std.testing.allocator;
    i18n_mod.resetForTests();
    defer i18n_mod.resetForTests();
    i18n_mod.install(&I18nSubtreeCatalog, "en-US");

    const Fmts = struct {
        pub const State = void;
        pub const Input = void;
        pub const Msg = enum { tick };
        pub fn create(_: Input, _: *anyopaque) !State {
            return {};
        }
        pub fn update(_: *State, _: Msg, _: *anyopaque) void {}

        const Column = struct {
            fn build(_: void, ctx: *ViewCtx(Msg)) View {
                const xs = [_][]const u8{ "A", "B", "C" };
                return ctx.vstack(4, &.{
                    ctx.text(ctx.trNumber(1234.5, "")),
                    ctx.text(ctx.trCurrency(8, "USD")),
                    ctx.text(ctx.trDate(1767225600, "short")),
                    ctx.text(ctx.trList(&xs, "and")),
                });
            }
        };

        pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
            return ctx.vstack(8, &.{
                ctx.provideLocale("en-US", {}, Column.build),
                ctx.provideLocale("zh-CN", {}, Column.build),
            });
        }
    };

    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(Fmts).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();
    host.render();

    try std.testing.expectEqual(@as(usize, 2), countTextMutation(&rec, "1,234.5"));
    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "$8.00"));
    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "US$8.00"));
    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "1/1/2026"));
    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "2026/1/1"));
    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "A, B, and C"));
    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "A、B和C"));
    try std.testing.expect(host.vctx.used_i18n);
    try std.testing.expect(host.vctx.locale_override == null);
}

fn ignoredRichStyle(_: i18n_mod.RichTag) view_mod.Style {
    return .{};
}

fn demoRichStyle(tag: i18n_mod.RichTag) view_mod.Style {
    return switch (tag) {
        .plain => .{},
        .bold => .{ .font_weight = 700 },
        .italic => .{ .font_style = .italic },
        .link => .{ .text_decorations = .underline },
    };
}

const I18n72Catalog = i18n_mod.Catalog{
    .default_locale = "en-US",
    .bundles = &.{
        .{ .lang = "en-US", .entries = &.{
            .{ .k = "App.Title", .v = "Safe\xE2\x80\xAEtext" },
            .{ .k = "App.Count", .v = "User: {name}" },
            .{ .k = "App.Rich", .v = "Hello <b>{name}</b>, tap <link>here</link>" },
        } },
        .{ .lang = "zh-CN", .entries = &.{
            .{ .k = "App.Rich", .v = "你好 <b>{name}</b>，点击<link>这里</link>" },
        } },
    },
};

test "D72: ctx.trSafe/trFmtSafe strip overrides, stay behind the used_i18n gate" {
    const gpa = std.testing.allocator;
    i18n_mod.resetForTests();
    defer i18n_mod.resetForTests();
    i18n_mod.install(&I18n72Catalog, "en-US");

    const Safe = struct {
        pub const State = void;
        pub const Input = void;
        pub const Msg = enum { noop };
        pub fn create(_: Input, _: *anyopaque) !State {
            return {};
        }
        pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
        pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
            return ctx.vstack(4, &.{
                ctx.text(ctx.trSafe(.app_title)),
                ctx.text(ctx.trFmtSafe(.app_count, .{ .name = "A\xE2\x80\xAERLO" })),
            });
        }
    };

    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(Safe).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();
    host.render();

    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "Safetext"));
    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "User: ARLO"));
    try std.testing.expect(host.vctx.used_i18n);
}

test "D72: ctx.richMessage composes styled text segments into a View tree" {
    const gpa = std.testing.allocator;
    i18n_mod.resetForTests();
    defer i18n_mod.resetForTests();
    i18n_mod.install(&I18n72Catalog, "en-US");

    const Rich = struct {
        pub const State = void;
        pub const Input = void;
        pub const Msg = enum { noop };
        pub fn create(_: Input, _: *anyopaque) !State {
            return {};
        }
        pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
        pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
            return ctx.richMessage(.app_rich, .{ .name = "Ann" }, demoRichStyle);
        }
    };

    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(Rich).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();
    host.render();

    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "Hello "));
    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "Ann"));
    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, ", tap "));
    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "here"));
    var bold_seen = false;
    var underline_seen = false;
    for (rec.recorded.items) |m| switch (m) {
        .set_prop => |sp| {
            if (sp.prop == .font_weight) switch (sp.value) {
                .flag => |v| if (v == 700) {
                    bold_seen = true;
                },
                else => {},
            };
            if (sp.prop == .text_decorations) switch (sp.value) {
                .flag => |v| if (v == @as(i32, @backingInt(view_mod.TextDecorations.underline))) {
                    underline_seen = true;
                },
                else => {},
            };
        },
        else => {},
    };
    try std.testing.expect(bold_seen);
    try std.testing.expect(underline_seen);
    try std.testing.expect(host.vctx.used_i18n);
}

test "D72: ctx.richMessage inherits the provideLocale subtree locale" {
    const gpa = std.testing.allocator;
    i18n_mod.resetForTests();
    defer i18n_mod.resetForTests();
    i18n_mod.install(&I18n72Catalog, "en-US");

    const RichSubtree = struct {
        pub const State = void;
        pub const Input = void;
        pub const Msg = enum { noop };
        pub fn create(_: Input, _: *anyopaque) !State {
            return {};
        }
        pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
        const Column = struct {
            fn build(_: void, ctx: *ViewCtx(Msg)) View {
                return ctx.richMessage(.app_rich, .{ .name = "Ann" }, ignoredRichStyle);
            }
        };
        pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
            return ctx.provideLocale("zh-CN", {}, Column.build);
        }
    };

    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(RichSubtree).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();
    host.render();

    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "你好 "));
    try std.testing.expectEqual(@as(usize, 1), countTextMutation(&rec, "这里"));
    try std.testing.expect(host.vctx.locale_override == null);
}

const ValueDiffSpec = struct {
    pub const State = struct { current: u32 = 42, next: u32 = 42 };
    pub const Input = void;
    pub const Msg = enum { set_different };

    var writes: std.ArrayListUnmanaged(u32) = .empty;
    var suppressor: suppress_mod.EchoSuppressor = .{};

    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
        if (msg == .set_different) s.next = s.current + 1;
    }
    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        _ = ctx.valueDiff(u32, s.current, s.next, @ptrCast(&writes), recordWrite, &suppressor);
        return ctx.text("value-diff");
    }
    fn recordWrite(ctx: *anyopaque, v: u32) void {
        const list: *std.ArrayListUnmanaged(u32) = @ptrCast(@alignCast(ctx));
        list.append(std.testing.allocator, v) catch unreachable;
    }
};

test "ctx.valueDiff: equal value short-circuits; different value emits exactly one write" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();

    ValueDiffSpec.writes = .empty;
    defer ValueDiffSpec.writes.deinit(gpa);
    ValueDiffSpec.suppressor = .{};

    var host = try ComponentHost(ValueDiffSpec).create(gpa, {}, null, rec.asAdapter());
    defer host.deinit();

    host.render();
    try std.testing.expectEqual(@as(usize, 0), ValueDiffSpec.writes.items.len);
    try std.testing.expectEqual(@as(usize, 0), ValueDiffSpec.suppressor.pendingCount());

    host.send(.set_different);
    try std.testing.expectEqual(@as(usize, 1), ValueDiffSpec.writes.items.len);
    try std.testing.expectEqual(@as(u32, 43), ValueDiffSpec.writes.items[0]);
    try std.testing.expectEqual(@as(usize, 1), ValueDiffSpec.suppressor.pendingCount());
    try std.testing.expect(ValueDiffSpec.suppressor.shouldSuppress(.{}));
    try std.testing.expectEqual(@as(usize, 0), ValueDiffSpec.suppressor.pendingCount());
}

fn cellTestBuild(_: *anyopaque, _: i32, _: []const u8, _: std.mem.Allocator) anyerror!View {
    return .{ .text = .{ .value = "" } };
}

test "#220: makeCellViewCtx builds a full ItemsRepeater View with typed payloads" {
    const gpa = std.testing.allocator;
    var store = CellViewCtxStore.init(gpa);
    defer store.deinit(gpa);
    var arena = std.heap.ArenaAllocator.init(gpa);
    defer arena.deinit();
    var vc = makeCellViewCtx(arena.allocator(), &arena, &store);

    var app_ctx: i32 = 0;
    const items = [_][]const u8{ "a", "b" };
    const plds = [_]ir.CellPayload{
        .{ .tag = 1, .fields = &.{.{ .name = "n", .value = .{ .number = 3 } }} },
        .{ .tag = 2 },
    };
    const v = vc.itemsRepeaterWithPayload(.{
        .items = &items,
        .payloads = &plds,
        .layout = "stack:h:0",
        .item_template = .{
            .ctx = &app_ctx,
            .build = cellTestBuild,
            .payloads = &plds,
        },
    });
    try std.testing.expect(v == .generated);
    try std.testing.expectEqual(@import("generated_controls.zig").Desc.items_repeater, v.generated.descriptor);
    var found_items = false;
    var found_builder = false;
    for (v.generated.props) |p| {
        if (p.slot == 2) {
            try std.testing.expect(p.value == .keyed_items);
            const kp = p.value.keyed_items.payloads.?;
            try std.testing.expectEqual(@as(usize, 2), kp.len);
            try std.testing.expectEqual(@as(u32, 2), kp[1].tag);
            try std.testing.expectEqual(@as(f64, 3), kp[0].fields[0].value.number);
            found_items = true;
        }
        if (p.slot == 3) {
            try std.testing.expect(p.value == .cell_builder);
            try std.testing.expect(p.value.cell_builder.ex == false);
            found_builder = true;
        }
    }
    try std.testing.expect(found_items);
    try std.testing.expect(found_builder);
}

test "#279 stage 1: ctx.navigationViewItem projects the standalone descriptor" {
    const gpa = std.testing.allocator;
    var store = CellViewCtxStore.init(gpa);
    defer store.deinit(gpa);
    var arena = std.heap.ArenaAllocator.init(gpa);
    defer arena.deinit();
    var vc = makeCellViewCtx(arena.allocator(), &arena, &store);

    const v = vc.navigationViewItem(.{});
    try std.testing.expect(v == .generated);
    try std.testing.expectEqual(@import("generated_controls.zig").Desc.navigation_view_item, v.generated.descriptor);
}

test "#279 phase 2: ctx.frame projects descriptor 96 with its declarative page child" {
    const gpa = std.testing.allocator;
    var store = CellViewCtxStore.init(gpa);
    defer store.deinit(gpa);
    var arena = std.heap.ArenaAllocator.init(gpa);
    defer arena.deinit();
    var vc = makeCellViewCtx(arena.allocator(), &arena, &store);

    const page: View = .{ .text = .{ .value = "Page body" } };
    const v = vc.frame(page, .{ .cache_size = 2, .is_navigation_stack_enabled = false });
    try std.testing.expect(v == .generated);
    try std.testing.expectEqual(@import("generated_controls.zig").Desc.frame, v.generated.descriptor);
    try std.testing.expectEqual(@as(usize, 1), v.generated.children.len);
    try std.testing.expectEqual(@as(usize, 0), v.generated.children[0].slot);
    try std.testing.expectEqual(@as(usize, 2), v.generated.props.len);
}

test "#279 phase 2: navigationViewWithItems swaps menu/footer slots to nav_item_specs" {
    const gpa = std.testing.allocator;
    var store = CellViewCtxStore.init(gpa);
    defer store.deinit(gpa);
    var arena = std.heap.ArenaAllocator.init(gpa);
    defer arena.deinit();
    var vc = makeCellViewCtx(arena.allocator(), &arena, &store);

    const specs = [_]view_mod.NavItemSpec{
        .{ .header = "Inbox", .key = "inbox" },
        .{ .header = "Sent", .key = "sent", .separator = true },
    };
    const footer = [_]view_mod.NavItemSpec{.{ .header = "Settings", .key = "settings" }};
    const v = vc.navigationViewWithItems(null, .{}, &specs, &footer);
    try std.testing.expect(v == .generated);

    var found_menu = false;
    var found_footer = false;
    for (v.generated.props) |p| {
        if (p.slot == gen_controls.Prop.navigation_view.menu_items_source) {
            try std.testing.expect(p.value == .nav_item_specs);
            try std.testing.expectEqual(@as(usize, 2), p.value.nav_item_specs.len);
            found_menu = true;
        }
        if (p.slot == gen_controls.Prop.navigation_view.footer_menu_items_source) {
            try std.testing.expect(p.value == .nav_item_specs);
            try std.testing.expectEqual(@as(usize, 1), p.value.nav_item_specs.len);
            found_footer = true;
        }
    }
    try std.testing.expect(found_menu);
    try std.testing.expect(found_footer);
}

test "fix-navitem-hash-tag: navigationViewWithItems arena-owns caller spec slices" {
    const gpa = std.testing.allocator;
    var store = CellViewCtxStore.init(gpa);
    defer store.deinit(gpa);
    var arena = std.heap.ArenaAllocator.init(gpa);
    defer arena.deinit();
    var vc = makeCellViewCtx(arena.allocator(), &arena, &store);

    var menu = [_]view_mod.NavItemSpec{
        .{ .header = "A", .key = "a" },
        .{ .header = "B", .key = "b", .tag = "" },
    };
    const caller_ptr: [*]const view_mod.NavItemSpec = &menu;
    const v = vc.navigationViewWithItems(null, .{}, &menu, &.{});

    var owned: ?[]const view_mod.NavItemSpec = null;
    for (v.generated.props) |p| {
        if (p.slot == gen_controls.Prop.navigation_view.menu_items_source) {
            try std.testing.expect(p.value == .nav_item_specs);
            owned = p.value.nav_item_specs;
        }
    }
    const specs = owned.?;
    try std.testing.expectEqual(@as(usize, 2), specs.len);
    try std.testing.expect(@intFromPtr(specs.ptr) != @intFromPtr(caller_ptr));

    @memset(std.mem.asBytes(&menu), 0xAA);

    const fresh = [_]view_mod.NavItemSpec{
        .{ .header = "A", .key = "a" },
        .{ .header = "B", .key = "b", .tag = "" },
    };
    try std.testing.expectEqual(
        ir.hashGeneratedValue(.{ .nav_item_specs = specs }),
        ir.hashGeneratedValue(.{ .nav_item_specs = &fresh }),
    );
}

test "WP5: typedCellBuilder gives build_ex a typed ctx and typed ViewCtx" {
    const Ctx = struct { base: u32 = 10 };
    var app_ctx = Ctx{};
    var store = CellViewCtxStore.init(std.testing.allocator);
    defer store.deinit(std.testing.allocator);
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var vc = makeCellViewCtx(arena.allocator(), &arena, &store);

    const Build = struct {
        fn call(
            _: *CellViewCtx,
            c: *Ctx,
            index: i32,
            text: []const u8,
            _: std.mem.Allocator,
            _: view_mod.CellPayload,
        ) anyerror!View {
            return View{ .text = .{ .value = text, .key = null, .scope = @intCast(c.base + @as(u32, @intCast(index))) } };
        }
    }.call;

    const b = typedCellBuilder(Ctx, &app_ctx, Build);
    try std.testing.expect(b.ctx == @as(*anyopaque, @ptrCast(&app_ctx)));
    try std.testing.expect(b.build_ex != null);
    const built = try b.build_ex.?(@ptrCast(&app_ctx), 2, "hello", arena.allocator(), @ptrCast(&vc), .{});
    try std.testing.expect(built == .text);
    try std.testing.expectEqualStrings("hello", built.text.value);
    try std.testing.expectEqual(@as(view_mod.InstanceScope, 12), built.text.scope);
}

test "#278: typedCellBuilderFor renders a shared page view through a typed ViewCtx(Msg)" {
    const PageMsg = union(enum) { noop };
    const PageView = struct {
        fn view(ctx: *ViewCtx(PageMsg)) View {
            const rows = [_]view_mod.GridLength{.{ .star = 1 }};
            const cols = [_]view_mod.GridLength{.{ .star = 1 }};
            const kids = [_]View{ctx.text("page body")};
            return ctx.scrollViewer(ctx.grid(&rows, &cols, &kids));
        }
    };

    const Ctx = struct { seen_index: i32 = -1 };
    var app_ctx = Ctx{};
    var store = CellViewCtxStore.init(std.testing.allocator);
    defer store.deinit(std.testing.allocator);
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var vc = makeCellViewCtx(arena.allocator(), &arena, &store);

    const Build = struct {
        fn call(
            typed_vc: *ViewCtx(PageMsg),
            c: *Ctx,
            index: i32,
            _: []const u8,
            _: std.mem.Allocator,
            _: view_mod.CellPayload,
        ) anyerror!View {
            c.seen_index = index;
            return PageView.view(typed_vc);
        }
    }.call;

    const b = typedCellBuilderFor(PageMsg, Ctx, &app_ctx, Build);
    try std.testing.expect(b.build_ex != null);
    const built = try b.build_ex.?(@ptrCast(&app_ctx), 3, "ignored", arena.allocator(), @ptrCast(&vc), .{});
    try std.testing.expectEqual(@as(i32, 3), app_ctx.seen_index);
    try std.testing.expect(built == .scroll_viewer);
    try std.testing.expect(built.scroll_viewer.child.* == .grid);
    try std.testing.expectEqual(@as(usize, 1), built.scroll_viewer.child.grid.children.len);
}

test "#278: typed cell ViewCtx keeps cell scope and drops messages (negative)" {
    const Msg = enum { ping };
    var store = CellViewCtxStore.init(std.testing.allocator);
    defer store.deinit(std.testing.allocator);
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    var vc = makeCellViewCtx(arena.allocator(), &arena, &store);
    vc.hooks.beginFrame();
    vc.active_scope = 7;
    vc.hooks.active_scope = 7;

    var typed = try makeTypedCellViewCtx(Msg, &vc);
    try std.testing.expectEqual(@as(view_mod.InstanceScope, 7), typed.active_scope);
    const action = typed.click(.ping).action.?;
    try std.testing.expectEqual(@as(u32, 0), action.invoke(action.ctx, null, null));
}

test "#278 negative: typedCellBuilderFor keeps the required 4-arg fallback (no arity UB)" {
    const Msg = enum { ping };
    var no_state: u8 = 0;
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();

    const Build = struct {
        fn call(
            _: *ViewCtx(Msg),
            _: *u8,
            _: i32,
            _: []const u8,
            _: std.mem.Allocator,
            _: view_mod.CellPayload,
        ) anyerror!View {
            return error.ShouldNotBeCalledViaBuild;
        }
    }.call;

    const b = typedCellBuilderFor(Msg, u8, &no_state, Build);
    try std.testing.expectEqual(@intFromPtr(&factories.textCell), @intFromPtr(b.build));
    try std.testing.expect(b.build_ex != null);
    const v = try b.build(@ptrCast(&no_state), 0, "fallback", arena.allocator());
    try std.testing.expect(v == .text);
    try std.testing.expectEqualStrings("#1  fallback", v.text.value);
}

const SemanticZoomSpec = struct {
    pub const State = struct {};
    pub const Input = void;
    pub const Msg = struct { started: bool };
    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.semanticZoom(ctx.text("zoomed-in"), ctx.text("zoomed-out"), .{
            .can_change_views = true,
            .is_zoom_out_button_enabled = false,
            .on_view_change_started = ctx.bindAuto(.{ .started = true }),
        });
    }
};

test "ctx.semanticZoom emits the manual view Value slot, bools, children and events" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(SemanticZoomSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    host.render();

    var view_slot = false;
    var bool_slot = false;
    var started = false;
    var relations: usize = 0;
    for (rec.recorded.items) |m| {
        switch (m) {
            .set_prop => |p| {
                if (p.prop != .generated) continue;
                if (p.gen_slot.? == 3) {
                    try std.testing.expect(p.value == .semantic_zoom_views);
                    view_slot = true;
                }
                if (p.gen_slot.? == 0) bool_slot = true;
            },
            .add_event => |e| {
                if (e.event == .semantic_zoom_view_change_started) started = true;
            },
            .set_relation => relations += 1,
            else => {},
        }
    }
    try std.testing.expect(view_slot);
    try std.testing.expect(bool_slot);
    try std.testing.expect(started);
    try std.testing.expectEqual(@as(usize, 2), relations);
}

const sz_group_in = [_]ir.GroupedItems.Group{.{ .key = "A", .items = &.{ "A-0", "A-1" } }};
const sz_group_out = [_]ir.GroupedItems.Group{.{ .key = "B", .items = &.{"B-0"} }};

const SemanticZoomGroupedSpec = struct {
    pub const State = struct {};
    pub const Input = void;
    pub const Msg = struct {};
    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }
    pub fn update(_: *State, _: Msg, _: *anyopaque) void {}
    pub fn view(_: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        const sz = ctx.semanticZoom(ctx.text("in"), ctx.text("out"), .{});
        const grouped = ctx.withSemanticZoomGroups(
            sz,
            .{ .groups = &sz_group_in },
            .{ .groups = &sz_group_out },
        );
        const plain = ctx.withSemanticZoomGroups(ctx.text("plain"), .{ .groups = &sz_group_in }, null);
        if (plain != .text) unreachable;
        return grouped;
    }
};

test "ctx.withSemanticZoomGroups carries both grouped sources on the manual slot" {
    const gpa = std.testing.allocator;
    var rec = @import("recording.zig").RecordingAdapter.init(gpa);
    defer rec.deinit();
    var host = try ComponentHost(SemanticZoomGroupedSpec).create(gpa, {}, @ptrCast(&rec), rec.asAdapter());
    defer host.deinit();
    host.render();

    var found = false;
    for (rec.recorded.items) |m| {
        switch (m) {
            .set_prop => |p| {
                if (p.prop != .generated or p.gen_slot.? != 3) continue;
                try std.testing.expect(p.value == .semantic_zoom_views);
                const sz = p.value.semantic_zoom_views;
                try std.testing.expect(sz.zoomed_in_groups != null);
                try std.testing.expect(sz.zoomed_out_groups != null);
                try std.testing.expectEqualStrings("A", sz.zoomed_in_groups.?.groups[0].key);
                try std.testing.expectEqualStrings("B-0", sz.zoomed_out_groups.?.groups[0].items[0]);
                found = true;
            },
            else => {},
        }
    }
    try std.testing.expect(found);
}

test "IB-4: infoBarWith projects IconSource into named child slot 2" {
    const gpa = std.testing.allocator;
    var store = CellViewCtxStore.init(gpa);
    defer store.deinit(gpa);
    var arena = std.heap.ArenaAllocator.init(gpa);
    defer arena.deinit();
    var vc = makeCellViewCtx(arena.allocator(), &arena, &store);

    const icon = vc.fontIconSource(.{ .glyph = "\u{E8A5}" });
    const v = vc.infoBarWith("title", "message", .{ .icon_source = icon });
    try std.testing.expect(v == .generated);
    try std.testing.expectEqual(@import("generated_controls.zig").Desc.info_bar, v.generated.descriptor);
    try std.testing.expectEqual(@as(usize, 1), v.generated.children.len);
    try std.testing.expectEqual(@as(usize, 2), v.generated.children[0].slot);
    try std.testing.expectEqual(@as(usize, gen_controls.Desc.font_icon_source), v.generated.children[0].view.?.generated.descriptor);

    const bare = vc.infoBarWith("title", "message", .{});
    try std.testing.expectEqual(@as(usize, 0), bare.generated.children.len);
}

test "scopeOf: stable across calls, distinct per key, never 0 (root reserved)" {
    const Dummy = enum { noop };
    const VCtx = ViewCtx(Dummy);
    const a = VCtx.scopeOf("sample-page-4");
    const b = VCtx.scopeOf("sample-page-4");
    const c = VCtx.scopeOf("sample-page-5");
    try std.testing.expectEqual(a, b);
    try std.testing.expect(a != c);
    try std.testing.expect(a != 0);
    try std.testing.expect(c != 0);
}

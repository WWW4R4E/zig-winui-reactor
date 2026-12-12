const std = @import("std");

const gir = @import("zigwinui_core").graph_ir;

const Error = gir.Error || error{
    EventIdListMissing,
    EventDecisionMissing,
    EventDecisionUnexpected,
    DuplicateEventId,
    EventNotFound,
    MissingAccessor,
    BadAbiFlag,
    WriteFailed,
};

pub const EventDecision = struct {
    event_id: []const u8,
    target: []const u8,
    iface: []const u8,
    name: []const u8,
    reader: []const u8,
    flags: []const []const u8 = &.{},

    pub fn hasFlag(self: EventDecision, flag: []const u8) bool {
        for (self.flags) |f| if (std.mem.eql(u8, f, flag)) return true;
        return false;
    }
};

const abi_flags = [_][]const u8{
    "routed", "typed", "typed_piid", "bare_iunknown", "descriptor27", "multiple_delegates",
};

pub const decisions = [_]EventDecision{
    .{ .event_id = "click", .target = "Microsoft.UI.Xaml.Controls.Primitives.IButtonBase.Click", .iface = "Microsoft.UI.Xaml.Controls.Primitives.IButtonBase", .name = "Click", .reader = "-", .flags = &.{ "routed", "multiple_delegates" } },
    .{ .event_id = "checked", .target = "Microsoft.UI.Xaml.Controls.Primitives.IToggleButton.Checked", .iface = "Microsoft.UI.Xaml.Controls.Primitives.IToggleButton", .name = "Checked", .reader = "isCheckedOf", .flags = &.{"routed"} },
    .{ .event_id = "unchecked", .target = "Microsoft.UI.Xaml.Controls.Primitives.IToggleButton.Unchecked", .iface = "Microsoft.UI.Xaml.Controls.Primitives.IToggleButton", .name = "Unchecked", .reader = "isCheckedOf", .flags = &.{"routed"} },
    .{ .event_id = "indeterminate", .target = "Microsoft.UI.Xaml.Controls.Primitives.IToggleButton.Indeterminate", .iface = "Microsoft.UI.Xaml.Controls.Primitives.IToggleButton", .name = "Indeterminate", .reader = "isCheckedOf", .flags = &.{"routed"} },
    .{ .event_id = "toggled", .target = "Microsoft.UI.Xaml.Controls.IToggleSwitch.Toggled", .iface = "Microsoft.UI.Xaml.Controls.IToggleSwitch", .name = "Toggled", .reader = "isOnOf", .flags = &.{"routed"} },
    .{ .event_id = "got_focus", .target = "Microsoft.UI.Xaml.IUIElement.GotFocus", .iface = "Microsoft.UI.Xaml.IUIElement", .name = "GotFocus", .reader = "-", .flags = &.{"routed"} },
    .{ .event_id = "lost_focus", .target = "Microsoft.UI.Xaml.IUIElement.LostFocus", .iface = "Microsoft.UI.Xaml.IUIElement", .name = "LostFocus", .reader = "-", .flags = &.{"routed"} },
    .{ .event_id = "key_down", .target = "Microsoft.UI.Xaml.IUIElement.KeyDown", .iface = "Microsoft.UI.Xaml.IUIElement", .name = "KeyDown", .reader = "keyOf", .flags = &.{"routed"} },
    .{ .event_id = "key_up", .target = "Microsoft.UI.Xaml.IUIElement.KeyUp", .iface = "Microsoft.UI.Xaml.IUIElement", .name = "KeyUp", .reader = "keyOf", .flags = &.{"routed"} },
    .{ .event_id = "text_changed", .target = "Microsoft.UI.Xaml.Controls.ITextBox.TextChanged", .iface = "Microsoft.UI.Xaml.Controls.ITextBox", .name = "TextChanged", .reader = "-", .flags = &.{ "routed", "typed_piid", "descriptor27", "multiple_delegates" } },
    .{ .event_id = "rich_edit_text_changed", .target = "Microsoft.UI.Xaml.Controls.IRichEditBox.TextChanged", .iface = "Microsoft.UI.Xaml.Controls.IRichEditBox", .name = "TextChanged", .reader = "richEditTextOf", .flags = &.{ "routed", "multiple_delegates" } },
    .{ .event_id = "number_box_value_changed", .target = "Microsoft.UI.Xaml.Controls.INumberBox.ValueChanged", .iface = "Microsoft.UI.Xaml.Controls.INumberBox", .name = "ValueChanged", .reader = "numberBoxValueOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "value_changed", .target = "Microsoft.UI.Xaml.Controls.Primitives.IRangeBase.ValueChanged", .iface = "Microsoft.UI.Xaml.Controls.Primitives.IRangeBase", .name = "ValueChanged", .reader = "valueOf", .flags = &.{"routed"} },
    .{ .event_id = "rating_value_changed", .target = "Microsoft.UI.Xaml.Controls.IRatingControl.ValueChanged", .iface = "Microsoft.UI.Xaml.Controls.IRatingControl", .name = "ValueChanged", .reader = "ratingValueOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "selection_changed", .target = "Microsoft.UI.Xaml.Controls.Primitives.ISelector.SelectionChanged", .iface = "Microsoft.UI.Xaml.Controls.Primitives.ISelector", .name = "SelectionChanged", .reader = "indexOf", .flags = &.{ "routed", "multiple_delegates" } },
    .{ .event_id = "item_invoked", .target = "Microsoft.UI.Xaml.Controls.INavigationView.ItemInvoked", .iface = "Microsoft.UI.Xaml.Controls.INavigationView", .name = "ItemInvoked", .reader = "navInvokedTagOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "selector_bar_selection_changed", .target = "Microsoft.UI.Xaml.Controls.ISelectorBar.SelectionChanged", .iface = "Microsoft.UI.Xaml.Controls.ISelectorBar", .name = "SelectionChanged", .reader = "selectorBarTextOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "pivot_selection_changed", .target = "Microsoft.UI.Xaml.Controls.IPivot.SelectionChanged", .iface = "Microsoft.UI.Xaml.Controls.IPivot", .name = "SelectionChanged", .reader = "pivotSelectedIndexOf", .flags = &.{"routed"} },
    .{ .event_id = "tab_view_selection_changed", .target = "Microsoft.UI.Xaml.Controls.ITabView.SelectionChanged", .iface = "Microsoft.UI.Xaml.Controls.ITabView", .name = "SelectionChanged", .reader = "tabViewSelectedIndexOf", .flags = &.{"routed"} },
    .{ .event_id = "radio_buttons_selection_changed", .target = "Microsoft.UI.Xaml.Controls.IRadioButtons.SelectionChanged", .iface = "Microsoft.UI.Xaml.Controls.IRadioButtons", .name = "SelectionChanged", .reader = "radioButtonsSelectedIndexOf", .flags = &.{"routed"} },
    .{ .event_id = "items_view_selection_changed", .target = "Microsoft.UI.Xaml.Controls.IItemsView.SelectionChanged", .iface = "Microsoft.UI.Xaml.Controls.IItemsView", .name = "SelectionChanged", .reader = "itemsViewCurrentIndexOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "items_view_item_invoked", .target = "Microsoft.UI.Xaml.Controls.IItemsView.ItemInvoked", .iface = "Microsoft.UI.Xaml.Controls.IItemsView", .name = "ItemInvoked", .reader = "itemsViewCurrentIndexOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "tsb_is_checked_changed", .target = "Microsoft.UI.Xaml.Controls.IToggleSplitButton.IsCheckedChanged", .iface = "Microsoft.UI.Xaml.Controls.IToggleSplitButton", .name = "IsCheckedChanged", .reader = "tsbIsCheckedOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "nav_back_requested", .target = "Microsoft.UI.Xaml.Controls.INavigationView2.BackRequested", .iface = "Microsoft.UI.Xaml.Controls.INavigationView2", .name = "BackRequested", .reader = "-", .flags = &.{ "typed", "typed_piid", "multiple_delegates" } },
    .{ .event_id = "title_back_requested", .target = "Microsoft.UI.Xaml.Controls.ITitleBar.BackRequested", .iface = "Microsoft.UI.Xaml.Controls.ITitleBar", .name = "BackRequested", .reader = "-", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "color_picker_color_changed", .target = "Microsoft.UI.Xaml.Controls.IColorPicker.ColorChanged", .iface = "Microsoft.UI.Xaml.Controls.IColorPicker", .name = "ColorChanged", .reader = "colorPickerColorOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "date_changed", .target = "Microsoft.UI.Xaml.Controls.IDatePicker.DateChanged", .iface = "Microsoft.UI.Xaml.Controls.IDatePicker", .name = "DateChanged", .reader = "datePickerDateOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "info_bar_closing", .target = "Microsoft.UI.Xaml.Controls.IInfoBar.Closing", .iface = "Microsoft.UI.Xaml.Controls.IInfoBar", .name = "Closing", .reader = "infoBarIsOpenOf", .flags = &.{ "typed", "typed_piid", "bare_iunknown" } },
    .{ .event_id = "info_bar_closed", .target = "Microsoft.UI.Xaml.Controls.IInfoBar.Closed", .iface = "Microsoft.UI.Xaml.Controls.IInfoBar", .name = "Closed", .reader = "infoBarIsOpenOf", .flags = &.{ "typed", "typed_piid", "bare_iunknown" } },
    .{ .event_id = "item_click", .target = "Microsoft.UI.Xaml.Controls.IListViewBase.ItemClick", .iface = "Microsoft.UI.Xaml.Controls.IListViewBase", .name = "ItemClick", .reader = "listViewSelectedIndexOf", .flags = &.{"typed"} },
    .{ .event_id = "loaded", .target = "Microsoft.UI.Xaml.IFrameworkElement.Loaded", .iface = "Microsoft.UI.Xaml.IFrameworkElement", .name = "Loaded", .reader = "-", .flags = &.{"routed"} },
    .{ .event_id = "text_submitted", .target = "Microsoft.UI.Xaml.Controls.IComboBox.TextSubmitted", .iface = "Microsoft.UI.Xaml.Controls.IComboBox", .name = "TextSubmitted", .reader = "comboBoxTextSubmittedTextOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "is_text_trimmed_changed", .target = "Microsoft.UI.Xaml.Controls.ITextBlock.IsTextTrimmedChanged", .iface = "Microsoft.UI.Xaml.Controls.ITextBlock", .name = "IsTextTrimmedChanged", .reader = "isTextTrimmedOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "tree_view_item_invoked", .target = "Microsoft.UI.Xaml.Controls.ITreeView.ItemInvoked", .iface = "Microsoft.UI.Xaml.Controls.ITreeView", .name = "ItemInvoked", .reader = "treeViewInvokedTokenOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "tree_view_expanding", .target = "Microsoft.UI.Xaml.Controls.ITreeView.Expanding", .iface = "Microsoft.UI.Xaml.Controls.ITreeView", .name = "Expanding", .reader = "treeViewExpandingTokenOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "grid_view_selection_changed", .target = "Microsoft.UI.Xaml.Controls.Primitives.ISelector.SelectionChanged", .iface = "Microsoft.UI.Xaml.Controls.Primitives.ISelector", .name = "SelectionChanged", .reader = "listViewSelectedItemsCountOf", .flags = &.{"routed"} },
    .{ .event_id = "drag_items_starting", .target = "Microsoft.UI.Xaml.Controls.IListViewBase.DragItemsStarting", .iface = "Microsoft.UI.Xaml.Controls.IListViewBase", .name = "DragItemsStarting", .reader = "dragItemsStartingTextOf", .flags = &.{"typed"} },
    .{ .event_id = "drag_enter", .target = "Microsoft.UI.Xaml.IUIElement.DragEnter", .iface = "Microsoft.UI.Xaml.IUIElement", .name = "DragEnter", .reader = "dragArgsSnapshotOf", .flags = &.{"routed"} },
    .{ .event_id = "drag_over", .target = "Microsoft.UI.Xaml.IUIElement.DragOver", .iface = "Microsoft.UI.Xaml.IUIElement", .name = "DragOver", .reader = "dragArgsSnapshotOf", .flags = &.{"routed"} },
    .{ .event_id = "drop", .target = "Microsoft.UI.Xaml.IUIElement.Drop", .iface = "Microsoft.UI.Xaml.IUIElement", .name = "Drop", .reader = "dragArgsSnapshotOf", .flags = &.{"routed"} },
    .{ .event_id = "popup_closed", .target = "Microsoft.UI.Xaml.Controls.Primitives.IPopup.Closed", .iface = "Microsoft.UI.Xaml.Controls.Primitives.IPopup", .name = "Closed", .reader = "-", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "element_prepared", .target = "Microsoft.UI.Xaml.Controls.IItemsRepeater.ElementPrepared", .iface = "Microsoft.UI.Xaml.Controls.IItemsRepeater", .name = "ElementPrepared", .reader = "itemsRepeaterPreparedIndexOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "element_clearing", .target = "Microsoft.UI.Xaml.Controls.IItemsRepeater.ElementClearing", .iface = "Microsoft.UI.Xaml.Controls.IItemsRepeater", .name = "ElementClearing", .reader = "-", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "password_changed", .target = "Microsoft.UI.Xaml.Controls.IPasswordBox.PasswordChanged", .iface = "Microsoft.UI.Xaml.Controls.IPasswordBox", .name = "PasswordChanged", .reader = "passwordOf", .flags = &.{"routed"} },
    .{ .event_id = "asb_suggestion_chosen", .target = "Microsoft.UI.Xaml.Controls.IAutoSuggestBox.SuggestionChosen", .iface = "Microsoft.UI.Xaml.Controls.IAutoSuggestBox", .name = "SuggestionChosen", .reader = "selectedItemTextOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "asb_query_submitted", .target = "Microsoft.UI.Xaml.Controls.IAutoSuggestBox.QuerySubmitted", .iface = "Microsoft.UI.Xaml.Controls.IAutoSuggestBox", .name = "QuerySubmitted", .reader = "queryTextOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "annotated_scroll_bar_detail_label_requested", .target = "Microsoft.UI.Xaml.Controls.IAnnotatedScrollBar.DetailLabelRequested", .iface = "Microsoft.UI.Xaml.Controls.IAnnotatedScrollBar", .name = "DetailLabelRequested", .reader = "annotatedScrollBarDetailLabelOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "pips_pager_selected_index_changed", .target = "Microsoft.UI.Xaml.Controls.IPipsPager.SelectedIndexChanged", .iface = "Microsoft.UI.Xaml.Controls.IPipsPager", .name = "SelectedIndexChanged", .reader = "pipsPagerSelectedIndexOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "scroll_animation_starting", .target = "Microsoft.UI.Xaml.Controls.IScrollView.ScrollAnimationStarting", .iface = "Microsoft.UI.Xaml.Controls.IScrollView", .name = "ScrollAnimationStarting", .reader = "-", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "scroll_viewer_view_changed", .target = "Microsoft.UI.Xaml.Controls.IScrollViewer.ViewChanged", .iface = "Microsoft.UI.Xaml.Controls.IScrollViewer", .name = "ViewChanged", .reader = "scrollViewerZoomFactorOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "manipulation_completed", .target = "Microsoft.UI.Xaml.IUIElement.ManipulationCompleted", .iface = "Microsoft.UI.Xaml.IUIElement", .name = "ManipulationCompleted", .reader = "-", .flags = &.{"typed"} },
    .{ .event_id = "pointer_entered", .target = "Microsoft.UI.Xaml.IUIElement.PointerEntered", .iface = "Microsoft.UI.Xaml.IUIElement", .name = "PointerEntered", .reader = "-", .flags = &.{"typed"} },
    .{ .event_id = "pointer_exited", .target = "Microsoft.UI.Xaml.IUIElement.PointerExited", .iface = "Microsoft.UI.Xaml.IUIElement", .name = "PointerExited", .reader = "-", .flags = &.{"typed"} },
    .{ .event_id = "semantic_zoom_view_change_started", .target = "Microsoft.UI.Xaml.Controls.ISemanticZoom.ViewChangeStarted", .iface = "Microsoft.UI.Xaml.Controls.ISemanticZoom", .name = "ViewChangeStarted", .reader = "semanticZoomSourceIsZoomedInOf", .flags = &.{"typed"} },
    .{ .event_id = "semantic_zoom_view_change_completed", .target = "Microsoft.UI.Xaml.Controls.ISemanticZoom.ViewChangeCompleted", .iface = "Microsoft.UI.Xaml.Controls.ISemanticZoom", .name = "ViewChangeCompleted", .reader = "semanticZoomSourceIsZoomedInOf", .flags = &.{"typed"} },
    .{ .event_id = "breadcrumb_bar_item_clicked", .target = "Microsoft.UI.Xaml.Controls.IBreadcrumbBar.ItemClicked", .iface = "Microsoft.UI.Xaml.Controls.IBreadcrumbBar", .name = "ItemClicked", .reader = "breadcrumbItemClickedIndexOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "tab_view_add_tab_button_click", .target = "Microsoft.UI.Xaml.Controls.ITabView.AddTabButtonClick", .iface = "Microsoft.UI.Xaml.Controls.ITabView", .name = "AddTabButtonClick", .reader = "-", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "tab_view_tab_close_requested", .target = "Microsoft.UI.Xaml.Controls.ITabView.TabCloseRequested", .iface = "Microsoft.UI.Xaml.Controls.ITabView", .name = "TabCloseRequested", .reader = "tabViewCloseRequestedIndexOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "navigation_view_selection_changed", .target = "Microsoft.UI.Xaml.Controls.INavigationView.SelectionChanged", .iface = "Microsoft.UI.Xaml.Controls.INavigationView", .name = "SelectionChanged", .reader = "navSelectionChangedOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "bring_into_view_requested", .target = "Microsoft.UI.Xaml.IUIElement.BringIntoViewRequested", .iface = "Microsoft.UI.Xaml.IUIElement", .name = "BringIntoViewRequested", .reader = "-", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "keyboard_accelerator_invoked", .target = "Microsoft.UI.Xaml.Input.IKeyboardAccelerator.Invoked", .iface = "Microsoft.UI.Xaml.Input.IKeyboardAccelerator", .name = "Invoked", .reader = "keyboardAcceleratorKeyOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "xaml_ui_command_execute", .target = "Microsoft.UI.Xaml.Input.IXamlUICommand.ExecuteRequested", .iface = "Microsoft.UI.Xaml.Input.IXamlUICommand", .name = "ExecuteRequested", .reader = "-", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "teaching_tip_closed", .target = "Microsoft.UI.Xaml.Controls.ITeachingTip.Closed", .iface = "Microsoft.UI.Xaml.Controls.ITeachingTip", .name = "Closed", .reader = "-", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "tab_view_tab_tear_out_requested", .target = "Microsoft.UI.Xaml.Controls.ITabView2.TabTearOutRequested", .iface = "Microsoft.UI.Xaml.Controls.ITabView2", .name = "TabTearOutRequested", .reader = "tabTearOutRequestedOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "tab_view_tab_tear_out_window_requested", .target = "Microsoft.UI.Xaml.Controls.ITabView2.TabTearOutWindowRequested", .iface = "Microsoft.UI.Xaml.Controls.ITabView2", .name = "TabTearOutWindowRequested", .reader = "tabTearOutWindowRequestedOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "tab_view_external_torn_out_tabs_dropping", .target = "Microsoft.UI.Xaml.Controls.ITabView2.ExternalTornOutTabsDropping", .iface = "Microsoft.UI.Xaml.Controls.ITabView2", .name = "ExternalTornOutTabsDropping", .reader = "externalTornOutTabsDroppingOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "tab_view_external_torn_out_tabs_dropped", .target = "Microsoft.UI.Xaml.Controls.ITabView2.ExternalTornOutTabsDropped", .iface = "Microsoft.UI.Xaml.Controls.ITabView2", .name = "ExternalTornOutTabsDropped", .reader = "externalTornOutTabsDroppedOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "tab_view_tab_dropped_outside", .target = "Microsoft.UI.Xaml.Controls.ITabView.TabDroppedOutside", .iface = "Microsoft.UI.Xaml.Controls.ITabView", .name = "TabDroppedOutside", .reader = "tabDroppedOutsideOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "swipe_item_invoked", .target = "Microsoft.UI.Xaml.Controls.ISwipeItem.Invoked", .iface = "Microsoft.UI.Xaml.Controls.ISwipeItem", .name = "Invoked", .reader = "-", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "container_content_changing", .target = "Microsoft.UI.Xaml.Controls.IListViewBase.ContainerContentChanging", .iface = "Microsoft.UI.Xaml.Controls.IListViewBase", .name = "ContainerContentChanging", .reader = "containerContentChangingOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "access_key_invoked", .target = "Microsoft.UI.Xaml.IUIElement.AccessKeyInvoked", .iface = "Microsoft.UI.Xaml.IUIElement", .name = "AccessKeyInvoked", .reader = "accessKeyInvokedOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "access_key_display_requested", .target = "Microsoft.UI.Xaml.IUIElement.AccessKeyDisplayRequested", .iface = "Microsoft.UI.Xaml.IUIElement", .name = "AccessKeyDisplayRequested", .reader = "accessKeyDisplayRequestedOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "context_requested", .target = "Microsoft.UI.Xaml.IUIElement.ContextRequested", .iface = "Microsoft.UI.Xaml.IUIElement", .name = "ContextRequested", .reader = "-", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "title_pane_toggle_requested", .target = "Microsoft.UI.Xaml.Controls.ITitleBar.PaneToggleRequested", .iface = "Microsoft.UI.Xaml.Controls.ITitleBar", .name = "PaneToggleRequested", .reader = "-", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "items_repeater_size_changed", .target = "Microsoft.UI.Xaml.IFrameworkElement.SizeChanged", .iface = "Microsoft.UI.Xaml.IFrameworkElement", .name = "SizeChanged", .reader = "actualWidthOf", .flags = &.{"typed"} },
    .{ .event_id = "scroll_viewer_view_changed_intermediate", .target = "Microsoft.UI.Xaml.Controls.IScrollViewer.ViewChanged", .iface = "Microsoft.UI.Xaml.Controls.IScrollViewer", .name = "ViewChanged", .reader = "scrollViewerIsIntermediateOf", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "flyout_opening", .target = "Microsoft.UI.Xaml.Controls.Primitives.IFlyoutBase.Opening", .iface = "Microsoft.UI.Xaml.Controls.Primitives.IFlyoutBase", .name = "Opening", .reader = "-", .flags = &.{ "typed", "typed_piid" } },
    .{ .event_id = "tree_view_item_drag_starting", .target = "Microsoft.UI.Xaml.Controls.ITreeView2.DragItemsStarting", .iface = "Microsoft.UI.Xaml.Controls.ITreeView2", .name = "DragItemsStarting", .reader = "-", .flags = &.{ "typed", "typed_piid" } },
};

pub fn parseEventIds(a: std.mem.Allocator, data: []const u8) Error!std.ArrayListUnmanaged([]const u8) {
    const start_marker = "pub const EventId = enum {";
    const start = std.mem.indexOf(u8, data, start_marker) orelse return error.EventIdListMissing;
    const after_start = start + start_marker.len;
    const rest = data[after_start..];
    const end_rel = std.mem.indexOf(u8, rest, "\n};") orelse return error.EventIdListMissing;
    const body = rest[0..end_rel];

    var out: std.ArrayListUnmanaged([]const u8) = .empty;
    errdefer out.deinit(a);
    var it = std.mem.splitScalar(u8, body, '\n');
    while (it.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \t\r");
        if (line.len < 2 or line[line.len - 1] != ',') continue;
        var valid = true;
        for (line[0 .. line.len - 1]) |c| {
            if (!((c >= 'a' and c <= 'z') or (c >= '0' and c <= '9') or c == '_')) {
                valid = false;
                break;
            }
        }
        if (!valid) continue;
        const name = line[0 .. line.len - 1];
        for (out.items) |prior| if (std.mem.eql(u8, prior, name)) return error.DuplicateEventId;
        try out.append(a, try a.dupe(u8, name));
    }
    if (out.items.len == 0) return error.EventIdListMissing;
    return out;
}

pub fn isEventIdIn(ids: []const []const u8, s: []const u8) bool {
    for (ids) |id| if (std.mem.eql(u8, id, s)) return true;
    return false;
}

pub fn isEventId(s: []const u8) bool {
    for (decisions) |d| if (std.mem.eql(u8, d.event_id, s)) return true;
    return false;
}

pub fn checkCoverage(ids: []const []const u8) Error!void {
    for (decisions) |d| {
        for (d.flags) |f| {
            var known_flag = false;
            for (abi_flags) |k| if (std.mem.eql(u8, k, f)) {
                known_flag = true;
                break;
            };
            if (!known_flag) {
                std.debug.print("events: unknown abi flag '{s}' on {s}\n", .{ f, d.event_id });
                return error.BadAbiFlag;
            }
        }
        if (!isEventIdIn(ids, d.event_id)) {
            std.debug.print("events: decision '{s}' has no matching ir.zig EventId\n", .{d.event_id});
            return error.EventDecisionUnexpected;
        }
    }
    for (ids, 0..) |id, i| {
        for (ids[0..i]) |prior| if (std.mem.eql(u8, prior, id)) {
            std.debug.print("events: ir.zig EventId '{s}' listed more than once\n", .{id});
            return error.DuplicateEventId;
        };
        var count: usize = 0;
        for (decisions) |d| if (std.mem.eql(u8, d.event_id, id)) {
            count += 1;
        };
        if (count == 0) {
            std.debug.print("events: ir.zig EventId '{s}' has no decision row\n", .{id});
            return error.EventDecisionMissing;
        }
        if (count > 1) {
            std.debug.print("events: ir.zig EventId '{s}' has {d} decision rows\n", .{ id, count });
            return error.DuplicateEventId;
        }
    }
}

pub fn validate(a: std.mem.Allocator, index: *const std.StringHashMapUnmanaged(*const gir.TypeNode), decisions_slice: []const EventDecision) Error!void {
    for (decisions_slice) |d| {
        const node = index.get(d.iface) orelse {
            std.debug.print("events: interface '{s}' NOT FOUND for {s}\n", .{ d.iface, d.event_id });
            return error.EventNotFound;
        };
        const ev = gir.eventOn(node, d.iface, d.name) orelse {
            std.debug.print("events: '{s}' has no event '{s}'\n", .{ d.iface, d.name });
            return error.EventNotFound;
        };
        const add = try std.fmt.allocPrint(a, "add_{s}", .{d.name});
        const remove = try std.fmt.allocPrint(a, "remove_{s}", .{d.name});
        if (ev.add.len == 0 or ev.remove.len == 0 or
            !gir.hasMethod(node, add) or !gir.hasMethod(node, remove))
        {
            std.debug.print("events: '{s}' incomplete add/remove pair\n", .{d.target});
            return error.MissingAccessor;
        }
        if (!std.mem.eql(u8, ev.add, add) or !std.mem.eql(u8, ev.remove, remove)) {
            std.debug.print("events: '{s}' accessor names disagree with graph ({s}/{s})\n", .{ d.target, ev.add, ev.remove });
            return error.MissingAccessor;
        }
    }
}

pub fn emit(w: *std.Io.Writer, a: std.mem.Allocator, index: *const std.StringHashMapUnmanaged(*const gir.TypeNode), decisions_slice: []const EventDecision) !void {
    try w.writeAll("//! DO NOT EDIT — generated by `zig build gen-events` (docs/21 phase C).\n");
    try w.writeAll("//! Event decisions (events.txt) joined with graph EventFacts. ABI exceptions\n");
    try w.writeAll("//! stay hand-written in adapter.zig (descriptor-27 / typed PIID / bare IUnknown / mask).\n\n");
    try w.writeAll("pub const EventInfo = struct {\n");
    try w.writeAll("    target: []const u8,\n    delegate: []const u8,\n    reader: []const u8,\n    abi: []const u8,\n};\n\n");
    for (decisions_slice) |d| {
        const node = index.get(d.iface).?;
        const ev = gir.eventOn(node, d.iface, d.name).?;
        var abi: std.ArrayListUnmanaged(u8) = .empty;
        for (d.flags, 0..) |f, i| {
            if (i != 0) try abi.append(a, ',');
            try abi.appendSlice(a, f);
        }
        try w.print("pub const {s} = EventInfo{{ .target = \"{s}\", .delegate = \"{s}\", .reader = \"{s}\", .abi = \"{s}\" }};\n", .{
            d.event_id, d.target, ev.delegate, d.reader, abi.items,
        });
    }
}

pub fn main(init: std.process.Init) !void {
    const a = init.arena.allocator();
    const argv = try init.minimal.args.toSlice(a);
    if (argv.len < 5) {
        std.debug.print("usage: zigwinui-reactor-events-gen <graph.json> <ir.zig> <out.zig> <version>\n", .{});
        return error.BadArguments;
    }
    const io = init.io;
    const cwd = std.Io.Dir.cwd();
    const graph = try gir.load(a, io, cwd, argv[1]);
    try gir.requireVersion(graph, argv[4]);
    const index = try gir.byFull(a, graph);
    const ir_source = try cwd.readFileAlloc(io, argv[2], a, .limited(1 << 20));
    var ids = try parseEventIds(a, ir_source);
    defer ids.deinit(a);
    try checkCoverage(ids.items);
    try validate(a, &index, &decisions);

    var file = try cwd.createFile(io, argv[3], .{ .truncate = true });
    defer file.close(io);
    var buf: [16384]u8 = undefined;
    var fw = file.writer(io, &buf);
    try emit(&fw.interface, a, &index, &decisions);
    try fw.interface.flush();
    std.debug.print("gen-events: wrote {s} ({d} events)\n", .{ argv[3], decisions.len });
}

fn fixtureGraph(a: std.mem.Allocator) !gir.Graph {
    return std.json.parseFromSliceLeaky(gir.Graph, a,
        \\{"version":"2.6.5.0","types":[
        \\{"full":"Demo.IButton","kind":"interface","extends":"","methods_names":["add_Click","remove_Click"],"events":[{"name":"Click","iface":"Demo.IButton","add":"add_Click","remove":"remove_Click","delegate":"Demo.RoutedEventHandler"}]}
        \\]}
    , .{ .ignore_unknown_fields = true, .allocate = .alloc_if_needed });
}

const synthetic_ir =
    \\// generated test input — only the enum matters
    \\pub const EventId = enum {
    \\    click,
    \\    checked,
    \\    // a comment that must not be parsed as an id
    \\    indeterminate,
    \\};
    \\
;

test "events_main parses EventIds from ir.zig text" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var ids = try parseEventIds(a, synthetic_ir);
    defer ids.deinit(a);
    try std.testing.expectEqual(@as(usize, 3), ids.items.len);
    try std.testing.expectEqualStrings("click", ids.items[0]);
    try std.testing.expectEqualStrings("checked", ids.items[1]);
    try std.testing.expectEqualStrings("indeterminate", ids.items[2]);
    try std.testing.expectError(error.EventIdListMissing, parseEventIds(a, "pub const Other = enum { a, b };\n"));
}

test "events_main built-in table covers synthetic EventIds exactly" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    var ids: std.ArrayListUnmanaged([]const u8) = .empty;
    defer ids.deinit(a);
    for (decisions) |d| try ids.append(a, d.event_id);
    try checkCoverage(ids.items);

    var extra: std.ArrayListUnmanaged([]const u8) = .empty;
    defer extra.deinit(a);
    try extra.appendSlice(a, ids.items);
    try extra.append(a, "not_a_decision");
    try std.testing.expectError(error.EventDecisionMissing, checkCoverage(extra.items));
    try std.testing.expectError(error.EventDecisionUnexpected, checkCoverage(ids.items[0 .. ids.items.len - 1]));
    var dup: std.ArrayListUnmanaged([]const u8) = .empty;
    defer dup.deinit(a);
    try dup.appendSlice(a, ids.items);
    try dup.append(a, "click");
    try std.testing.expectError(error.DuplicateEventId, checkCoverage(dup.items));
}

test "events_main validates all decisions and emits one EventInfo each" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const g = try gir.load(a, std.testing.io, std.Io.Dir.cwd(), "docs/winmd-graph.json");
    const index = try gir.byFull(a, g);
    try validate(a, &index, &decisions);

    var out = std.Io.Writer.Allocating.init(a);
    defer out.deinit();
    try emit(&out.writer, a, &index, &decisions);
    const text = out.written();
    var count: usize = 0;
    var it = std.mem.splitScalar(u8, text, '\n');
    while (it.next()) |line| if (std.mem.startsWith(u8, line, "pub const ") and std.mem.indexOf(u8, line, "EventInfo{") != null) {
        count += 1;
    };
    try std.testing.expectEqual(decisions.len, count);
    try std.testing.expect(std.mem.indexOf(u8, text, ".delegate = \"Windows.Foundation.TypedEventHandler`2\"") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const is_text_trimmed_changed = ") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".reader = \"isTextTrimmedOf\"") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".reader = \"navInvokedTagOf\"") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".abi = \"typed,typed_piid,bare_iunknown\"") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".delegate = \"Microsoft.UI.Xaml.Controls.ItemClickEventHandler\"") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".reader = \"listViewSelectedIndexOf\"") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, ".abi = \"typed\"") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const grid_view_selection_changed = EventInfo{ .target = \"Microsoft.UI.Xaml.Controls.Primitives.ISelector.SelectionChanged\", .delegate = \"Microsoft.UI.Xaml.Controls.SelectionChangedEventHandler\", .reader = \"listViewSelectedItemsCountOf\", .abi = \"routed\" }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const drag_items_starting = EventInfo{ .target = \"Microsoft.UI.Xaml.Controls.IListViewBase.DragItemsStarting\", .delegate = \"Microsoft.UI.Xaml.Controls.DragItemsStartingEventHandler\", .reader = \"dragItemsStartingTextOf\", .abi = \"typed\" }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const drag_enter = EventInfo{ .target = \"Microsoft.UI.Xaml.IUIElement.DragEnter\", .delegate = \"Microsoft.UI.Xaml.DragEventHandler\", .reader = \"dragArgsSnapshotOf\", .abi = \"routed\" }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const drag_over = EventInfo{ .target = \"Microsoft.UI.Xaml.IUIElement.DragOver\", .delegate = \"Microsoft.UI.Xaml.DragEventHandler\", .reader = \"dragArgsSnapshotOf\", .abi = \"routed\" }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const drop = EventInfo{ .target = \"Microsoft.UI.Xaml.IUIElement.Drop\", .delegate = \"Microsoft.UI.Xaml.DragEventHandler\", .reader = \"dragArgsSnapshotOf\", .abi = \"routed\" }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const popup_closed = EventInfo{ .target = \"Microsoft.UI.Xaml.Controls.Primitives.IPopup.Closed\", .delegate = \"Windows.Foundation.EventHandler`1\", .reader = \"-\", .abi = \"typed,typed_piid\" }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const element_prepared = EventInfo{ .target = \"Microsoft.UI.Xaml.Controls.IItemsRepeater.ElementPrepared\", .delegate = \"Windows.Foundation.TypedEventHandler`2\", .reader = \"itemsRepeaterPreparedIndexOf\", .abi = \"typed,typed_piid\" }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const element_clearing = EventInfo{ .target = \"Microsoft.UI.Xaml.Controls.IItemsRepeater.ElementClearing\", .delegate = \"Windows.Foundation.TypedEventHandler`2\", .reader = \"-\", .abi = \"typed,typed_piid\" }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const annotated_scroll_bar_detail_label_requested = EventInfo{ .target = \"Microsoft.UI.Xaml.Controls.IAnnotatedScrollBar.DetailLabelRequested\", .delegate = \"Windows.Foundation.TypedEventHandler`2\", .reader = \"annotatedScrollBarDetailLabelOf\", .abi = \"typed,typed_piid\" }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const pips_pager_selected_index_changed = EventInfo{ .target = \"Microsoft.UI.Xaml.Controls.IPipsPager.SelectedIndexChanged\", .delegate = \"Windows.Foundation.TypedEventHandler`2\", .reader = \"pipsPagerSelectedIndexOf\", .abi = \"typed,typed_piid\" }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const breadcrumb_bar_item_clicked = EventInfo{ .target = \"Microsoft.UI.Xaml.Controls.IBreadcrumbBar.ItemClicked\", .delegate = \"Windows.Foundation.TypedEventHandler`2\", .reader = \"breadcrumbItemClickedIndexOf\", .abi = \"typed,typed_piid\" }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const tab_view_add_tab_button_click = EventInfo{ .target = \"Microsoft.UI.Xaml.Controls.ITabView.AddTabButtonClick\", .delegate = \"Windows.Foundation.TypedEventHandler`2\", .reader = \"-\", .abi = \"typed,typed_piid\" }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const tab_view_tab_close_requested = EventInfo{ .target = \"Microsoft.UI.Xaml.Controls.ITabView.TabCloseRequested\", .delegate = \"Windows.Foundation.TypedEventHandler`2\", .reader = \"tabViewCloseRequestedIndexOf\", .abi = \"typed,typed_piid\" }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const navigation_view_selection_changed = EventInfo{ .target = \"Microsoft.UI.Xaml.Controls.INavigationView.SelectionChanged\", .delegate = \"Windows.Foundation.TypedEventHandler`2\", .reader = \"navSelectionChangedOf\", .abi = \"typed,typed_piid\" }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const bring_into_view_requested = EventInfo{ .target = \"Microsoft.UI.Xaml.IUIElement.BringIntoViewRequested\", .delegate = \"Windows.Foundation.TypedEventHandler`2\", .reader = \"-\", .abi = \"typed,typed_piid\" }") != null);
    try std.testing.expect(std.mem.indexOf(u8, text, "pub const keyboard_accelerator_invoked = EventInfo{ .target = \"Microsoft.UI.Xaml.Input.IKeyboardAccelerator.Invoked\", .delegate = \"Windows.Foundation.TypedEventHandler`2\", .reader = \"keyboardAcceleratorKeyOf\", .abi = \"typed,typed_piid\" }") != null);
}

test "events_main validate rejects a missing graph event" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const g = try fixtureGraph(a);
    const index = try gir.byFull(a, g);
    var bad = decisions;
    bad[0] = .{
        .event_id = "click",
        .target = "Demo.IButton.NoSuch",
        .iface = "Demo.IButton",
        .name = "NoSuch",
        .reader = "-",
        .flags = &.{"routed"},
    };
    try std.testing.expectError(error.EventNotFound, validate(a, &index, &bad));
}

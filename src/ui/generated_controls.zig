const std = @import("std");
const abi = @import("zig_winrt").abi;
const gen = @import("zig_winui").gen;
const ir = @import("ir.zig");
const desc = @import("generated_descriptor.zig");
const iref = @import("../winrt/iref.zig");
const hstring = @import("zig_winrt").hstring;
const w = @import("win32");

const core = w.api_ms_win.core_winrt;
const Value = ir.Value;

pub const count: usize = 104;

pub const StructKind = enum { thickness, corner_radius, font_weight, color };

pub const Desc = struct {
    pub const animated_icon: usize = 0;
    pub const annotated_scroll_bar: usize = 1;
    pub const app_bar_button: usize = 2;
    pub const app_bar_separator: usize = 3;
    pub const toggle_button: usize = 4;
    pub const app_bar_toggle_button: usize = 5;
    pub const auto_suggest_box: usize = 6;
    pub const bitmap_icon: usize = 7;
    pub const bitmap_icon_source: usize = 8;
    pub const border: usize = 9;
    pub const breadcrumb_bar: usize = 10;
    pub const calendar_date_picker: usize = 11;
    pub const calendar_view: usize = 12;
    pub const canvas: usize = 13;
    pub const color_picker: usize = 14;
    pub const combo_box: usize = 15;
    pub const command_bar: usize = 16;
    pub const command_bar_flyout: usize = 17;
    pub const content_dialog: usize = 18;
    pub const content_presenter: usize = 19;
    pub const date_picker: usize = 20;
    pub const drop_down_button: usize = 21;
    pub const expander: usize = 22;
    pub const flip_view: usize = 23;
    pub const flyout: usize = 24;
    pub const font_icon: usize = 25;
    pub const font_icon_source: usize = 26;
    pub const frame: usize = 27;
    pub const grid: usize = 28;
    pub const grid_view: usize = 29;
    pub const grid_view_panel: usize = 30;
    pub const hyperlink_button: usize = 31;
    pub const image_icon: usize = 32;
    pub const image_icon_source: usize = 33;
    pub const info_badge: usize = 34;
    pub const info_bar: usize = 35;
    pub const items_repeater: usize = 36;
    pub const items_view: usize = 37;
    pub const map_control: usize = 38;
    pub const map_elements_layer: usize = 39;
    pub const map_icon: usize = 40;
    pub const media_player_element: usize = 41;
    pub const menu_bar: usize = 42;
    pub const menu_bar_item: usize = 43;
    pub const menu_flyout: usize = 44;
    pub const menu_flyout_item: usize = 45;
    pub const menu_flyout_separator: usize = 46;
    pub const menu_flyout_sub_item: usize = 47;
    pub const navigation_view: usize = 48;
    pub const navigation_view_item: usize = 49;
    pub const navigation_view_item_header: usize = 50;
    pub const number_box: usize = 51;
    pub const password_box: usize = 52;
    pub const path_icon: usize = 53;
    pub const person_picture: usize = 54;
    pub const pips_pager: usize = 55;
    pub const pivot: usize = 56;
    pub const popup: usize = 57;
    pub const repeat_button: usize = 58;
    pub const scroll_bar: usize = 59;
    pub const progress_bar: usize = 60;
    pub const progress_ring: usize = 61;
    pub const radio_buttons: usize = 62;
    pub const radio_menu_flyout_item: usize = 63;
    pub const rating_control: usize = 64;
    pub const relative_panel: usize = 65;
    pub const rich_edit_box: usize = 66;
    pub const rich_text_block: usize = 67;
    pub const rich_text_block_overflow: usize = 68;
    pub const scroll_view: usize = 69;
    pub const selector_bar: usize = 70;
    pub const selector_bar_item: usize = 71;
    pub const semantic_zoom: usize = 72;
    pub const split_button: usize = 73;
    pub const split_menu_flyout_item: usize = 74;
    pub const split_view: usize = 75;
    pub const stack_panel: usize = 76;
    pub const swipe_control: usize = 77;
    pub const swipe_item: usize = 78;
    pub const swipe_items: usize = 79;
    pub const symbol_icon: usize = 80;
    pub const system_backdrop_element: usize = 81;
    pub const tab_view: usize = 82;
    pub const teaching_tip: usize = 83;
    pub const time_picker: usize = 84;
    pub const title_bar: usize = 85;
    pub const toggle_menu_flyout_item: usize = 86;
    pub const toggle_split_button: usize = 87;
    pub const tool_tip: usize = 88;
    pub const tree_view: usize = 89;
    pub const variable_sized_wrap_grid: usize = 90;
    pub const viewbox: usize = 91;
    pub const web_view2: usize = 92;
    pub const keyboard_accelerator: usize = 93;
    pub const xaml_ui_command: usize = 94;
    pub const standard_ui_command: usize = 95;
    pub const acrylic_brush: usize = 96;
    pub const geometry_group: usize = 97;
    pub const ellipse: usize = 98;
    pub const line: usize = 99;
    pub const path: usize = 100;
    pub const polygon: usize = 101;
    pub const polyline: usize = 102;
    pub const rectangle: usize = 103;
};

pub const Prop = struct {
    pub const animated_icon = struct {
        pub const source: usize = 0;
        pub const fallback_icon_source: usize = 1;
        pub const mirrored_when_right_to_left: usize = 2;
        pub const tag: usize = 3;
        pub const data_context: usize = 4;
        pub const language: usize = 5;
        pub const resources: usize = 6;
    };
    pub const annotated_scroll_bar = struct {
        pub const labels: usize = 1;
        pub const label_template: usize = 2;
        pub const small_change: usize = 0;
        pub const detail_label_template: usize = 3;
        pub const is_focus_engaged: usize = 4;
        pub const is_focus_engagement_enabled: usize = 5;
        pub const tab_navigation: usize = 6;
        pub const tag: usize = 7;
        pub const data_context: usize = 8;
        pub const language: usize = 9;
        pub const resources: usize = 10;
        pub const default_style_resource_uri: usize = 11;
        pub const template: usize = 12;
    };
    pub const app_bar_button = struct {
        pub const label: usize = 0;
        pub const label_position: usize = 1;
        pub const keyboard_accelerator_text_override: usize = 2;
        pub const dynamic_overflow_order: usize = 4;
        pub const is_compact: usize = 5;
        pub const content: usize = 6;
        pub const content_template: usize = 7;
        pub const content_transitions: usize = 8;
        pub const is_focus_engaged: usize = 9;
        pub const is_focus_engagement_enabled: usize = 10;
        pub const tab_navigation: usize = 11;
        pub const click_mode: usize = 12;
        pub const command_parameter: usize = 13;
        pub const tag: usize = 14;
        pub const data_context: usize = 15;
        pub const language: usize = 16;
        pub const resources: usize = 17;
        pub const icon: usize = 18;
        pub const content_template_selector: usize = 19;
        pub const default_style_resource_uri: usize = 20;
        pub const template: usize = 21;
        pub const command: usize = 22;
    };
    pub const app_bar_separator = struct {
        pub const dynamic_overflow_order: usize = 1;
        pub const is_compact: usize = 2;
        pub const is_focus_engaged: usize = 3;
        pub const is_focus_engagement_enabled: usize = 4;
        pub const tab_navigation: usize = 5;
        pub const tag: usize = 6;
        pub const data_context: usize = 7;
        pub const language: usize = 8;
        pub const resources: usize = 9;
        pub const default_style_resource_uri: usize = 10;
        pub const template: usize = 11;
    };
    pub const toggle_button = struct {
        pub const is_checked: usize = 1;
        pub const content: usize = 2;
        pub const content_template: usize = 3;
        pub const content_transitions: usize = 4;
        pub const is_focus_engaged: usize = 5;
        pub const is_focus_engagement_enabled: usize = 6;
        pub const tab_navigation: usize = 7;
        pub const click_mode: usize = 8;
        pub const command_parameter: usize = 9;
        pub const is_three_state: usize = 10;
        pub const tag: usize = 11;
        pub const data_context: usize = 12;
        pub const language: usize = 13;
        pub const resources: usize = 14;
        pub const content_template_selector: usize = 15;
        pub const default_style_resource_uri: usize = 16;
        pub const template: usize = 17;
        pub const command: usize = 18;
    };
    pub const app_bar_toggle_button = struct {
        pub const label: usize = 0;
        pub const label_position: usize = 1;
        pub const keyboard_accelerator_text_override: usize = 2;
        pub const is_checked: usize = 5;
        pub const dynamic_overflow_order: usize = 6;
        pub const is_compact: usize = 7;
        pub const content: usize = 8;
        pub const content_template: usize = 9;
        pub const content_transitions: usize = 10;
        pub const is_focus_engaged: usize = 11;
        pub const is_focus_engagement_enabled: usize = 12;
        pub const tab_navigation: usize = 13;
        pub const click_mode: usize = 14;
        pub const command_parameter: usize = 15;
        pub const is_three_state: usize = 16;
        pub const tag: usize = 17;
        pub const data_context: usize = 18;
        pub const language: usize = 19;
        pub const resources: usize = 20;
        pub const icon: usize = 21;
        pub const content_template_selector: usize = 22;
        pub const default_style_resource_uri: usize = 23;
        pub const template: usize = 24;
        pub const command: usize = 25;
    };
    pub const auto_suggest_box = struct {
        pub const text: usize = 0;
        pub const placeholder_text: usize = 1;
        pub const header: usize = 2;
        pub const is_suggestion_list_open: usize = 3;
        pub const update_text_on_select: usize = 4;
        pub const text_member_path: usize = 5;
        pub const max_suggestion_list_height: usize = 6;
        pub const auto_maximize_suggestion_area: usize = 7;
        pub const light_dismiss_overlay_mode: usize = 8;
        pub const query_icon: usize = 9;
        pub const text_box_style: usize = 10;
        pub const description: usize = 11;
        pub const items_source: usize = 12;
        pub const keyboard_accelerator_placement_mode: usize = 13;
        pub const is_focus_engaged: usize = 14;
        pub const is_focus_engagement_enabled: usize = 15;
        pub const tab_navigation: usize = 16;
        pub const display_member_path: usize = 17;
        pub const items_panel: usize = 18;
        pub const item_template: usize = 19;
        pub const item_container_transitions: usize = 20;
        pub const item_container_style: usize = 21;
        pub const tag: usize = 22;
        pub const data_context: usize = 23;
        pub const language: usize = 24;
        pub const resources: usize = 25;
        pub const default_style_resource_uri: usize = 26;
        pub const template: usize = 27;
        pub const item_template_selector: usize = 28;
        pub const items: usize = 12;
    };
    pub const bitmap_icon = struct {
        pub const uri_source: usize = 0;
        pub const show_as_monochrome: usize = 1;
        pub const tag: usize = 2;
        pub const data_context: usize = 3;
        pub const language: usize = 4;
        pub const resources: usize = 5;
    };
    pub const bitmap_icon_source = struct {
        pub const uri_source: usize = 0;
        pub const show_as_monochrome: usize = 1;
    };
    pub const border = struct {
        pub const background_transition: usize = 0;
        pub const child_transitions: usize = 1;
        pub const tag: usize = 2;
        pub const data_context: usize = 3;
        pub const language: usize = 4;
        pub const resources: usize = 5;
    };
    pub const breadcrumb_bar = struct {
        pub const items_source: usize = 0;
        pub const item_template: usize = 1;
        pub const is_focus_engaged: usize = 2;
        pub const is_focus_engagement_enabled: usize = 3;
        pub const tab_navigation: usize = 4;
        pub const tag: usize = 5;
        pub const data_context: usize = 6;
        pub const language: usize = 7;
        pub const resources: usize = 8;
        pub const default_style_resource_uri: usize = 9;
        pub const template: usize = 10;
        pub const items: usize = 0;
    };
    pub const calendar_date_picker = struct {
        pub const date: usize = 0;
        pub const is_calendar_open: usize = 1;
        pub const date_format: usize = 2;
        pub const placeholder_text: usize = 3;
        pub const header: usize = 4;
        pub const header_template: usize = 5;
        pub const calendar_view_style: usize = 6;
        pub const light_dismiss_overlay_mode: usize = 7;
        pub const description: usize = 8;
        pub const min_date: usize = 9;
        pub const max_date: usize = 10;
        pub const is_today_highlighted: usize = 11;
        pub const display_mode: usize = 12;
        pub const first_day_of_week: usize = 13;
        pub const day_of_week_format: usize = 14;
        pub const calendar_identifier: usize = 15;
        pub const is_out_of_scope_enabled: usize = 16;
        pub const is_group_label_visible: usize = 17;
        pub const is_focus_engaged: usize = 18;
        pub const is_focus_engagement_enabled: usize = 19;
        pub const tab_navigation: usize = 20;
        pub const tag: usize = 21;
        pub const data_context: usize = 22;
        pub const language: usize = 23;
        pub const resources: usize = 24;
        pub const default_style_resource_uri: usize = 25;
        pub const template: usize = 26;
    };
    pub const calendar_view = struct {
        pub const calendar_identifier: usize = 0;
        pub const day_of_week_format: usize = 1;
        pub const is_group_label_visible: usize = 2;
        pub const display_mode: usize = 3;
        pub const first_day_of_week: usize = 4;
        pub const is_out_of_scope_enabled: usize = 5;
        pub const is_today_highlighted: usize = 6;
        pub const number_of_weeks_in_view: usize = 7;
        pub const selection_mode: usize = 8;
        pub const max_date: usize = 9;
        pub const min_date: usize = 10;
        pub const day_item_font_size: usize = 12;
        pub const day_item_font_style: usize = 13;
        pub const first_of_month_label_font_size: usize = 14;
        pub const first_of_month_label_font_style: usize = 15;
        pub const month_year_item_font_size: usize = 16;
        pub const month_year_item_font_style: usize = 17;
        pub const first_of_year_decade_label_font_size: usize = 18;
        pub const first_of_year_decade_label_font_style: usize = 19;
        pub const horizontal_day_item_alignment: usize = 20;
        pub const vertical_day_item_alignment: usize = 21;
        pub const horizontal_first_of_month_label_alignment: usize = 22;
        pub const vertical_first_of_month_label_alignment: usize = 23;
        pub const blackout_background: usize = 24;
        pub const blackout_foreground: usize = 25;
        pub const blackout_strikethrough_brush: usize = 26;
        pub const calendar_item_background: usize = 27;
        pub const calendar_item_border_brush: usize = 28;
        pub const calendar_item_disabled_background: usize = 29;
        pub const calendar_item_foreground: usize = 30;
        pub const calendar_item_hover_background: usize = 31;
        pub const calendar_item_pressed_background: usize = 32;
        pub const disabled_foreground: usize = 33;
        pub const focus_border_brush: usize = 34;
        pub const hover_border_brush: usize = 35;
        pub const out_of_scope_background: usize = 36;
        pub const out_of_scope_foreground: usize = 37;
        pub const out_of_scope_hover_foreground: usize = 38;
        pub const out_of_scope_pressed_foreground: usize = 39;
        pub const pressed_border_brush: usize = 40;
        pub const pressed_foreground: usize = 41;
        pub const selected_border_brush: usize = 42;
        pub const selected_disabled_border_brush: usize = 43;
        pub const selected_disabled_foreground: usize = 44;
        pub const selected_foreground: usize = 45;
        pub const selected_hover_border_brush: usize = 46;
        pub const selected_hover_foreground: usize = 47;
        pub const selected_pressed_border_brush: usize = 48;
        pub const selected_pressed_foreground: usize = 49;
        pub const today_background: usize = 50;
        pub const today_blackout_background: usize = 51;
        pub const today_blackout_foreground: usize = 52;
        pub const today_disabled_background: usize = 53;
        pub const today_foreground: usize = 54;
        pub const today_hover_background: usize = 55;
        pub const today_pressed_background: usize = 56;
        pub const today_selected_inner_border_brush: usize = 57;
        pub const calendar_item_border_thickness: usize = 58;
        pub const calendar_item_corner_radius: usize = 59;
        pub const day_item_font_weight: usize = 60;
        pub const day_item_margin: usize = 61;
        pub const first_of_month_label_font_weight: usize = 62;
        pub const first_of_month_label_margin: usize = 63;
        pub const first_of_year_decade_label_font_weight: usize = 64;
        pub const first_of_year_decade_label_margin: usize = 65;
        pub const month_year_item_font_weight: usize = 66;
        pub const month_year_item_margin: usize = 67;
        pub const today_font_weight: usize = 68;
        pub const calendar_view_day_item_style: usize = 69;
        pub const is_focus_engaged: usize = 70;
        pub const is_focus_engagement_enabled: usize = 71;
        pub const tab_navigation: usize = 72;
        pub const tag: usize = 73;
        pub const data_context: usize = 74;
        pub const language: usize = 75;
        pub const resources: usize = 76;
        pub const day_item_font_family: usize = 77;
        pub const first_of_month_label_font_family: usize = 78;
        pub const first_of_year_decade_label_font_family: usize = 79;
        pub const month_year_item_font_family: usize = 80;
        pub const default_style_resource_uri: usize = 81;
        pub const template: usize = 82;
    };
    pub const canvas = struct {
        pub const background_transition: usize = 0;
        pub const children_transitions: usize = 1;
        pub const tag: usize = 2;
        pub const data_context: usize = 3;
        pub const language: usize = 4;
        pub const resources: usize = 5;
    };
    pub const color_picker = struct {
        pub const is_alpha_enabled: usize = 0;
        pub const is_color_spectrum_visible: usize = 1;
        pub const is_color_preview_visible: usize = 2;
        pub const is_color_slider_visible: usize = 3;
        pub const is_alpha_slider_visible: usize = 4;
        pub const is_more_button_visible: usize = 5;
        pub const is_color_channel_text_input_visible: usize = 6;
        pub const is_alpha_text_input_visible: usize = 7;
        pub const is_hex_input_visible: usize = 8;
        pub const min_hue: usize = 9;
        pub const max_hue: usize = 10;
        pub const min_saturation: usize = 11;
        pub const max_saturation: usize = 12;
        pub const min_value: usize = 13;
        pub const max_value: usize = 14;
        pub const color_spectrum_shape: usize = 15;
        pub const color_spectrum_components: usize = 16;
        pub const orientation: usize = 17;
        pub const color: usize = 18;
        pub const previous_color: usize = 19;
        pub const is_focus_engaged: usize = 20;
        pub const is_focus_engagement_enabled: usize = 21;
        pub const tab_navigation: usize = 22;
        pub const tag: usize = 23;
        pub const data_context: usize = 24;
        pub const language: usize = 25;
        pub const resources: usize = 26;
        pub const default_style_resource_uri: usize = 27;
        pub const template: usize = 28;
    };
    pub const combo_box = struct {
        pub const is_drop_down_open: usize = 0;
        pub const is_editable: usize = 1;
        pub const is_text_search_enabled: usize = 2;
        pub const light_dismiss_overlay_mode: usize = 3;
        pub const max_drop_down_height: usize = 4;
        pub const selection_changed_trigger: usize = 5;
        pub const text: usize = 6;
        pub const description: usize = 7;
        pub const placeholder_foreground: usize = 8;
        pub const header_template: usize = 9;
        pub const text_box_style: usize = 10;
        pub const is_focus_engaged: usize = 11;
        pub const is_focus_engagement_enabled: usize = 12;
        pub const tab_navigation: usize = 13;
        pub const display_member_path: usize = 14;
        pub const items_panel: usize = 15;
        pub const item_template: usize = 16;
        pub const item_container_transitions: usize = 17;
        pub const item_container_style: usize = 18;
        pub const selected_value_path: usize = 19;
        pub const selected_value: usize = 20;
        pub const selected_item: usize = 21;
        pub const is_synchronized_with_current_item: usize = 22;
        pub const tag: usize = 23;
        pub const data_context: usize = 24;
        pub const language: usize = 25;
        pub const resources: usize = 26;
        pub const default_style_resource_uri: usize = 27;
        pub const template: usize = 28;
        pub const item_template_selector: usize = 29;
        pub const items: usize = 0;
    };
    pub const command_bar = struct {
        pub const default_label_position: usize = 0;
        pub const is_dynamic_overflow_enabled: usize = 1;
        pub const overflow_button_visibility: usize = 2;
        pub const closed_display_mode: usize = 3;
        pub const is_open: usize = 4;
        pub const is_sticky: usize = 5;
        pub const light_dismiss_overlay_mode: usize = 6;
        pub const command_bar_overflow_presenter_style: usize = 7;
        pub const content: usize = 8;
        pub const content_template: usize = 9;
        pub const content_transitions: usize = 10;
        pub const is_focus_engaged: usize = 11;
        pub const is_focus_engagement_enabled: usize = 12;
        pub const tab_navigation: usize = 13;
        pub const tag: usize = 14;
        pub const data_context: usize = 15;
        pub const language: usize = 16;
        pub const resources: usize = 17;
        pub const content_template_selector: usize = 18;
        pub const default_style_resource_uri: usize = 19;
        pub const template: usize = 20;
        pub const items: usize = 3;
    };
    pub const command_bar_flyout = struct {
        pub const show_mode: usize = 3;
        pub const always_expanded: usize = 0;
        pub const are_open_close_animations_enabled: usize = 4;
        pub const light_dismiss_overlay_mode: usize = 5;
        pub const should_constrain_to_root_bounds: usize = 6;
        pub const placement: usize = 7;
        pub const system_backdrop: usize = 8;
        pub const xaml_root: usize = 9;
        pub const overlay_input_pass_through_element: usize = 10;
        pub const items: usize = 1;
    };
    pub const content_dialog = struct {
        pub const title: usize = 0;
        pub const title_template: usize = 1;
        pub const full_size_desired: usize = 2;
        pub const primary_button_text: usize = 3;
        pub const secondary_button_text: usize = 4;
        pub const close_button_text: usize = 5;
        pub const primary_button_command: usize = 6;
        pub const secondary_button_command: usize = 7;
        pub const close_button_command: usize = 8;
        pub const is_primary_button_enabled: usize = 9;
        pub const is_secondary_button_enabled: usize = 10;
        pub const primary_button_style: usize = 11;
        pub const secondary_button_style: usize = 12;
        pub const close_button_style: usize = 13;
        pub const default_button: usize = 14;
        pub const content: usize = 15;
        pub const content_template: usize = 16;
        pub const content_transitions: usize = 17;
        pub const secondary_button_command_parameter: usize = 18;
        pub const primary_button_command_parameter: usize = 19;
        pub const close_button_command_parameter: usize = 20;
        pub const is_focus_engaged: usize = 21;
        pub const is_focus_engagement_enabled: usize = 22;
        pub const tab_navigation: usize = 23;
        pub const tag: usize = 24;
        pub const data_context: usize = 25;
        pub const language: usize = 26;
        pub const resources: usize = 27;
        pub const content_template_selector: usize = 28;
        pub const default_style_resource_uri: usize = 29;
        pub const template: usize = 30;
    };
    pub const content_presenter = struct {
        pub const vertical_content_alignment: usize = 0;
        pub const text_wrapping: usize = 1;
        pub const text_line_bounds: usize = 2;
        pub const padding: usize = 3;
        pub const optical_margin_alignment: usize = 4;
        pub const max_lines: usize = 5;
        pub const line_stacking_strategy: usize = 6;
        pub const line_height: usize = 7;
        pub const is_text_scale_factor_enabled: usize = 8;
        pub const horizontal_content_alignment: usize = 9;
        pub const foreground: usize = 10;
        pub const font_weight: usize = 11;
        pub const font_style: usize = 12;
        pub const font_stretch: usize = 13;
        pub const font_size: usize = 14;
        pub const font_family: usize = 15;
        pub const corner_radius: usize = 16;
        pub const content_transitions: usize = 17;
        pub const content_template_selector: usize = 18;
        pub const content_template: usize = 19;
        pub const content: usize = 20;
        pub const character_spacing: usize = 21;
        pub const border_thickness: usize = 22;
        pub const border_brush: usize = 23;
        pub const background_transition: usize = 24;
        pub const background_sizing: usize = 25;
        pub const background: usize = 26;
        pub const tag: usize = 27;
        pub const data_context: usize = 28;
        pub const language: usize = 29;
        pub const resources: usize = 30;
    };
    pub const date_picker = struct {
        pub const header: usize = 0;
        pub const header_template: usize = 1;
        pub const calendar_identifier: usize = 2;
        pub const date: usize = 3;
        pub const day_visible: usize = 4;
        pub const month_visible: usize = 5;
        pub const year_visible: usize = 6;
        pub const day_format: usize = 7;
        pub const month_format: usize = 8;
        pub const year_format: usize = 9;
        pub const min_year: usize = 10;
        pub const max_year: usize = 11;
        pub const orientation: usize = 12;
        pub const light_dismiss_overlay_mode: usize = 13;
        pub const selected_date: usize = 14;
        pub const is_focus_engaged: usize = 15;
        pub const is_focus_engagement_enabled: usize = 16;
        pub const tab_navigation: usize = 17;
        pub const tag: usize = 18;
        pub const data_context: usize = 19;
        pub const language: usize = 20;
        pub const resources: usize = 21;
        pub const default_style_resource_uri: usize = 22;
        pub const template: usize = 23;
    };
    pub const drop_down_button = struct {
        pub const content: usize = 0;
        pub const content_template: usize = 1;
        pub const content_transitions: usize = 2;
        pub const is_focus_engaged: usize = 3;
        pub const is_focus_engagement_enabled: usize = 4;
        pub const tab_navigation: usize = 5;
        pub const click_mode: usize = 6;
        pub const command_parameter: usize = 7;
        pub const tag: usize = 8;
        pub const data_context: usize = 9;
        pub const language: usize = 10;
        pub const resources: usize = 11;
        pub const content_template_selector: usize = 12;
        pub const default_style_resource_uri: usize = 13;
        pub const template: usize = 14;
        pub const command: usize = 15;
    };
    pub const expander = struct {
        pub const is_expanded: usize = 0;
        pub const expand_direction: usize = 1;
        pub const content: usize = 2;
        pub const content_template: usize = 3;
        pub const content_transitions: usize = 4;
        pub const is_focus_engaged: usize = 5;
        pub const is_focus_engagement_enabled: usize = 6;
        pub const tab_navigation: usize = 7;
        pub const header_template: usize = 8;
        pub const tag: usize = 9;
        pub const data_context: usize = 10;
        pub const language: usize = 11;
        pub const resources: usize = 12;
        pub const content_template_selector: usize = 13;
        pub const default_style_resource_uri: usize = 14;
        pub const template: usize = 15;
        pub const header_template_selector: usize = 16;
    };
    pub const flip_view = struct {
        pub const use_touch_animations_for_all_navigation: usize = 0;
        pub const item_template: usize = 2;
        pub const is_focus_engaged: usize = 3;
        pub const is_focus_engagement_enabled: usize = 4;
        pub const tab_navigation: usize = 5;
        pub const display_member_path: usize = 6;
        pub const items_panel: usize = 7;
        pub const item_container_transitions: usize = 8;
        pub const item_container_style: usize = 9;
        pub const selected_value_path: usize = 10;
        pub const selected_value: usize = 11;
        pub const selected_item: usize = 12;
        pub const is_synchronized_with_current_item: usize = 13;
        pub const tag: usize = 14;
        pub const data_context: usize = 15;
        pub const language: usize = 16;
        pub const resources: usize = 17;
        pub const default_style_resource_uri: usize = 18;
        pub const template: usize = 19;
        pub const item_template_selector: usize = 20;
        pub const items: usize = 1;
    };
    pub const flyout = struct {
        pub const allow_focus_on_interaction: usize = 1;
        pub const light_dismiss_overlay_mode: usize = 2;
        pub const allow_focus_when_disabled: usize = 3;
        pub const show_mode: usize = 4;
        pub const are_open_close_animations_enabled: usize = 5;
        pub const should_constrain_to_root_bounds: usize = 6;
        pub const element_sound_mode: usize = 7;
        pub const flyout_presenter_style: usize = 8;
        pub const placement: usize = 9;
        pub const system_backdrop: usize = 10;
        pub const xaml_root: usize = 11;
        pub const overlay_input_pass_through_element: usize = 12;
    };
    pub const font_icon = struct {
        pub const glyph: usize = 0;
        pub const font_size: usize = 1;
        pub const mirrored_when_right_to_left: usize = 2;
        pub const font_weight: usize = 3;
        pub const tag: usize = 4;
        pub const data_context: usize = 5;
        pub const language: usize = 6;
        pub const resources: usize = 7;
        pub const font_family: usize = 8;
    };
    pub const font_icon_source = struct {
        pub const glyph: usize = 0;
        pub const font_size: usize = 1;
        pub const font_family: usize = 2;
        pub const font_weight: usize = 3;
        pub const font_style: usize = 4;
        pub const is_text_scale_factor_enabled: usize = 5;
        pub const mirrored_when_right_to_left: usize = 6;
    };
    pub const frame = struct {
        pub const source_page_type: usize = 0;
        pub const is_navigation_stack_enabled: usize = 1;
        pub const cache_size: usize = 2;
        pub const content: usize = 3;
        pub const content_template: usize = 4;
        pub const content_transitions: usize = 5;
        pub const is_focus_engaged: usize = 6;
        pub const is_focus_engagement_enabled: usize = 7;
        pub const tab_navigation: usize = 8;
        pub const tag: usize = 9;
        pub const data_context: usize = 10;
        pub const language: usize = 11;
        pub const resources: usize = 12;
        pub const content_template_selector: usize = 13;
        pub const default_style_resource_uri: usize = 14;
        pub const template: usize = 15;
    };
    pub const grid = struct {
        pub const row_spacing: usize = 0;
        pub const padding: usize = 1;
        pub const corner_radius: usize = 2;
        pub const column_spacing: usize = 3;
        pub const border_thickness: usize = 4;
        pub const border_brush: usize = 5;
        pub const background_sizing: usize = 6;
        pub const background_transition: usize = 7;
        pub const children_transitions: usize = 8;
        pub const tag: usize = 9;
        pub const data_context: usize = 10;
        pub const language: usize = 11;
        pub const resources: usize = 12;
    };
    pub const grid_view = struct {
        pub const is_item_click_enabled: usize = 3;
        pub const can_drag_items: usize = 4;
        pub const can_reorder_items: usize = 5;
        pub const selection_mode: usize = 0;
        pub const item_template: usize = 2;
        pub const is_focus_engaged: usize = 6;
        pub const is_focus_engagement_enabled: usize = 7;
        pub const tab_navigation: usize = 8;
        pub const display_member_path: usize = 9;
        pub const items_panel: usize = 10;
        pub const item_container_transitions: usize = 11;
        pub const item_container_style: usize = 12;
        pub const data_fetch_size: usize = 13;
        pub const incremental_loading_threshold: usize = 14;
        pub const incremental_loading_trigger: usize = 15;
        pub const is_multi_select_check_box_enabled: usize = 16;
        pub const is_swipe_enabled: usize = 17;
        pub const reorder_mode: usize = 18;
        pub const shows_scrolling_placeholders: usize = 19;
        pub const single_selection_follows_focus: usize = 20;
        pub const footer: usize = 21;
        pub const footer_template: usize = 22;
        pub const header_template: usize = 23;
        pub const header_transitions: usize = 24;
        pub const footer_transitions: usize = 25;
        pub const is_active_view: usize = 26;
        pub const is_zoomed_in_view: usize = 27;
        pub const selected_value_path: usize = 28;
        pub const selected_value: usize = 29;
        pub const selected_item: usize = 30;
        pub const is_synchronized_with_current_item: usize = 31;
        pub const tag: usize = 32;
        pub const data_context: usize = 33;
        pub const language: usize = 34;
        pub const resources: usize = 35;
        pub const default_style_resource_uri: usize = 36;
        pub const template: usize = 37;
        pub const item_template_selector: usize = 38;
        pub const semantic_zoom_owner: usize = 39;
        pub const items: usize = 1;
    };
    pub const grid_view_panel = struct {
        pub const is_item_click_enabled: usize = 3;
        pub const can_drag_items: usize = 4;
        pub const can_reorder_items: usize = 5;
        pub const is_focus_engaged: usize = 6;
        pub const is_focus_engagement_enabled: usize = 7;
        pub const tab_navigation: usize = 8;
        pub const display_member_path: usize = 9;
        pub const items_panel: usize = 10;
        pub const item_template: usize = 11;
        pub const item_container_transitions: usize = 12;
        pub const item_container_style: usize = 13;
        pub const data_fetch_size: usize = 14;
        pub const incremental_loading_threshold: usize = 15;
        pub const incremental_loading_trigger: usize = 16;
        pub const is_multi_select_check_box_enabled: usize = 17;
        pub const is_swipe_enabled: usize = 18;
        pub const reorder_mode: usize = 19;
        pub const selection_mode: usize = 20;
        pub const shows_scrolling_placeholders: usize = 21;
        pub const single_selection_follows_focus: usize = 22;
        pub const footer: usize = 23;
        pub const footer_template: usize = 24;
        pub const header_template: usize = 25;
        pub const header_transitions: usize = 26;
        pub const footer_transitions: usize = 27;
        pub const is_active_view: usize = 28;
        pub const is_zoomed_in_view: usize = 29;
        pub const selected_value_path: usize = 30;
        pub const selected_value: usize = 31;
        pub const selected_item: usize = 32;
        pub const is_synchronized_with_current_item: usize = 33;
        pub const tag: usize = 34;
        pub const data_context: usize = 35;
        pub const language: usize = 36;
        pub const resources: usize = 37;
        pub const default_style_resource_uri: usize = 38;
        pub const template: usize = 39;
        pub const item_template_selector: usize = 40;
        pub const semantic_zoom_owner: usize = 41;
    };
    pub const hyperlink_button = struct {
        pub const navigate_uri: usize = 0;
        pub const content: usize = 1;
        pub const content_template: usize = 2;
        pub const content_transitions: usize = 3;
        pub const is_focus_engaged: usize = 4;
        pub const is_focus_engagement_enabled: usize = 5;
        pub const tab_navigation: usize = 6;
        pub const click_mode: usize = 7;
        pub const command_parameter: usize = 8;
        pub const tag: usize = 9;
        pub const data_context: usize = 10;
        pub const language: usize = 11;
        pub const resources: usize = 12;
        pub const content_template_selector: usize = 13;
        pub const default_style_resource_uri: usize = 14;
        pub const template: usize = 15;
        pub const command: usize = 16;
    };
    pub const image_icon = struct {
        pub const source: usize = 0;
        pub const tag: usize = 1;
        pub const data_context: usize = 2;
        pub const language: usize = 3;
        pub const resources: usize = 4;
    };
    pub const image_icon_source = struct {
        pub const image_source: usize = 0;
    };
    pub const info_badge = struct {
        pub const value: usize = 0;
        pub const is_focus_engaged: usize = 1;
        pub const is_focus_engagement_enabled: usize = 2;
        pub const tab_navigation: usize = 3;
        pub const tag: usize = 4;
        pub const data_context: usize = 5;
        pub const language: usize = 6;
        pub const resources: usize = 7;
        pub const default_style_resource_uri: usize = 8;
        pub const template: usize = 9;
        pub const icon_source: usize = 10;
    };
    pub const info_bar = struct {
        pub const title: usize = 0;
        pub const message: usize = 1;
        pub const severity: usize = 2;
        pub const is_open: usize = 3;
        pub const is_closable: usize = 4;
        pub const is_icon_visible: usize = 5;
        pub const is_focus_engaged: usize = 6;
        pub const is_focus_engagement_enabled: usize = 7;
        pub const tab_navigation: usize = 8;
        pub const content: usize = 9;
        pub const close_button_command_parameter: usize = 10;
        pub const content_template: usize = 11;
        pub const close_button_style: usize = 12;
        pub const tag: usize = 13;
        pub const data_context: usize = 14;
        pub const language: usize = 15;
        pub const resources: usize = 16;
        pub const default_style_resource_uri: usize = 17;
        pub const template: usize = 18;
        pub const close_button_command: usize = 19;
        pub const icon_source: usize = 20;
    };
    pub const items_repeater = struct {
        pub const horizontal_cache_length: usize = 0;
        pub const vertical_cache_length: usize = 1;
        pub const items_source: usize = 2;
        pub const item_template: usize = 3;
        pub const layout: usize = 4;
        pub const tag: usize = 5;
        pub const data_context: usize = 6;
        pub const language: usize = 7;
        pub const resources: usize = 8;
        pub const item_transition_provider: usize = 9;
    };
    pub const items_view = struct {
        pub const is_item_invoked_enabled: usize = 0;
        pub const selection_mode: usize = 1;
        pub const items_source: usize = 2;
        pub const item_template: usize = 3;
        pub const layout: usize = 4;
        pub const is_focus_engaged: usize = 5;
        pub const is_focus_engagement_enabled: usize = 6;
        pub const tab_navigation: usize = 7;
        pub const tag: usize = 8;
        pub const data_context: usize = 9;
        pub const language: usize = 10;
        pub const resources: usize = 11;
        pub const default_style_resource_uri: usize = 12;
        pub const template: usize = 13;
        pub const item_transition_provider: usize = 14;
        pub const vertical_scroll_controller: usize = 15;
    };
    pub const map_control = struct {
        pub const zoom_level: usize = 0;
        pub const map_service_token: usize = 1;
        pub const layers: usize = 2;
        pub const interactive_controls_visible: usize = 3;
        pub const center: usize = 4;
        pub const is_focus_engaged: usize = 5;
        pub const is_focus_engagement_enabled: usize = 6;
        pub const tab_navigation: usize = 7;
        pub const tag: usize = 8;
        pub const data_context: usize = 9;
        pub const language: usize = 10;
        pub const resources: usize = 11;
        pub const default_style_resource_uri: usize = 12;
        pub const template: usize = 13;
    };
    pub const map_elements_layer = struct {
        pub const map_elements: usize = 0;
    };
    pub const map_icon = struct {
        pub const location: usize = 0;
    };
    pub const media_player_element = struct {
        pub const are_transport_controls_enabled: usize = 0;
        pub const auto_play: usize = 1;
        pub const stretch: usize = 2;
        pub const source: usize = 3;
        pub const is_full_window: usize = 4;
        pub const is_focus_engaged: usize = 5;
        pub const is_focus_engagement_enabled: usize = 6;
        pub const tab_navigation: usize = 7;
        pub const tag: usize = 8;
        pub const data_context: usize = 9;
        pub const language: usize = 10;
        pub const resources: usize = 11;
        pub const default_style_resource_uri: usize = 12;
        pub const template: usize = 13;
        pub const poster_source: usize = 14;
        pub const transport_controls: usize = 15;
    };
    pub const menu_bar = struct {
        pub const is_focus_engaged: usize = 0;
        pub const is_focus_engagement_enabled: usize = 1;
        pub const tab_navigation: usize = 2;
        pub const tag: usize = 3;
        pub const data_context: usize = 4;
        pub const language: usize = 5;
        pub const resources: usize = 6;
        pub const default_style_resource_uri: usize = 7;
        pub const template: usize = 8;
        pub const items: usize = 0;
    };
    pub const menu_bar_item = struct {
        pub const title: usize = 0;
        pub const is_focus_engaged: usize = 1;
        pub const is_focus_engagement_enabled: usize = 2;
        pub const tab_navigation: usize = 3;
        pub const tag: usize = 4;
        pub const data_context: usize = 5;
        pub const language: usize = 6;
        pub const resources: usize = 7;
        pub const default_style_resource_uri: usize = 8;
        pub const template: usize = 9;
        pub const items: usize = 1;
    };
    pub const menu_flyout = struct {
        pub const menu_flyout_presenter_style: usize = 0;
        pub const are_open_close_animations_enabled: usize = 1;
        pub const light_dismiss_overlay_mode: usize = 2;
        pub const should_constrain_to_root_bounds: usize = 3;
        pub const show_mode: usize = 4;
        pub const placement: usize = 5;
        pub const system_backdrop: usize = 6;
        pub const xaml_root: usize = 7;
        pub const overlay_input_pass_through_element: usize = 8;
        pub const items: usize = 0;
    };
    pub const menu_flyout_item = struct {
        pub const text: usize = 0;
        pub const is_focus_engaged: usize = 1;
        pub const is_focus_engagement_enabled: usize = 2;
        pub const tab_navigation: usize = 3;
        pub const keyboard_accelerator_text_override: usize = 4;
        pub const command_parameter: usize = 5;
        pub const tag: usize = 6;
        pub const data_context: usize = 7;
        pub const language: usize = 8;
        pub const resources: usize = 9;
        pub const default_style_resource_uri: usize = 10;
        pub const template: usize = 11;
        pub const command: usize = 12;
        pub const icon: usize = 13;
    };
    pub const menu_flyout_separator = struct {
        pub const is_focus_engaged: usize = 0;
        pub const is_focus_engagement_enabled: usize = 1;
        pub const tab_navigation: usize = 2;
        pub const tag: usize = 3;
        pub const data_context: usize = 4;
        pub const language: usize = 5;
        pub const resources: usize = 6;
        pub const default_style_resource_uri: usize = 7;
        pub const template: usize = 8;
    };
    pub const menu_flyout_sub_item = struct {
        pub const text: usize = 0;
        pub const icon: usize = 1;
        pub const is_focus_engaged: usize = 2;
        pub const is_focus_engagement_enabled: usize = 3;
        pub const tab_navigation: usize = 4;
        pub const tag: usize = 5;
        pub const data_context: usize = 6;
        pub const language: usize = 7;
        pub const resources: usize = 8;
        pub const default_style_resource_uri: usize = 9;
        pub const template: usize = 10;
    };
    pub const navigation_view = struct {
        pub const always_show_header: usize = 15;
        pub const is_tab_stop: usize = 16;
        pub const is_pane_open: usize = 0;
        pub const is_settings_visible: usize = 1;
        pub const is_pane_toggle_button_visible: usize = 2;
        pub const pane_display_mode: usize = 3;
        pub const is_back_button_visible: usize = 4;
        pub const is_back_enabled: usize = 5;
        pub const pane_title: usize = 6;
        pub const open_pane_length: usize = 7;
        pub const compact_pane_length: usize = 8;
        pub const compact_mode_threshold_width: usize = 9;
        pub const expanded_mode_threshold_width: usize = 10;
        pub const selection_follows_focus: usize = 11;
        pub const menu_items_source: usize = 12;
        pub const selected_item: usize = 13;
        pub const footer_menu_items_source: usize = 14;
        pub const content: usize = 17;
        pub const content_template: usize = 18;
        pub const content_transitions: usize = 19;
        pub const is_focus_engaged: usize = 20;
        pub const is_focus_engagement_enabled: usize = 21;
        pub const tab_navigation: usize = 22;
        pub const is_title_bar_auto_padding_enabled: usize = 23;
        pub const header_template: usize = 24;
        pub const menu_item_template: usize = 25;
        pub const menu_item_container_style: usize = 26;
        pub const pane_toggle_button_style: usize = 27;
        pub const is_pane_visible: usize = 28;
        pub const overflow_label_mode: usize = 29;
        pub const shoulder_navigation_enabled: usize = 30;
        pub const tag: usize = 31;
        pub const data_context: usize = 32;
        pub const language: usize = 33;
        pub const resources: usize = 34;
        pub const content_template_selector: usize = 35;
        pub const default_style_resource_uri: usize = 36;
        pub const template: usize = 37;
        pub const menu_item_template_selector: usize = 38;
    };
    pub const navigation_view_item = struct {
        pub const menu_items_source: usize = 2;
        pub const icon: usize = 0;
        pub const selects_on_invoked: usize = 1;
        pub const is_expanded: usize = 3;
        pub const is_child_selected: usize = 4;
        pub const has_unrealized_children: usize = 5;
        pub const info_badge: usize = 6;
        pub const content: usize = 7;
        pub const content_template: usize = 8;
        pub const content_transitions: usize = 9;
        pub const is_focus_engaged: usize = 10;
        pub const is_focus_engagement_enabled: usize = 11;
        pub const tab_navigation: usize = 12;
        pub const is_selected: usize = 13;
        pub const tag: usize = 14;
        pub const data_context: usize = 15;
        pub const language: usize = 16;
        pub const resources: usize = 17;
        pub const content_template_selector: usize = 18;
        pub const default_style_resource_uri: usize = 19;
        pub const template: usize = 20;
    };
    pub const navigation_view_item_header = struct {
        pub const content: usize = 0;
        pub const content_template: usize = 1;
        pub const content_transitions: usize = 2;
        pub const is_focus_engaged: usize = 3;
        pub const is_focus_engagement_enabled: usize = 4;
        pub const tab_navigation: usize = 5;
        pub const is_selected: usize = 6;
        pub const tag: usize = 7;
        pub const data_context: usize = 8;
        pub const language: usize = 9;
        pub const resources: usize = 10;
        pub const content_template_selector: usize = 11;
        pub const default_style_resource_uri: usize = 12;
        pub const template: usize = 13;
    };
    pub const number_box = struct {
        pub const value: usize = 0;
        pub const minimum: usize = 1;
        pub const maximum: usize = 2;
        pub const small_change: usize = 3;
        pub const large_change: usize = 4;
        pub const text: usize = 5;
        pub const header: usize = 6;
        pub const placeholder_text: usize = 7;
        pub const spin_button_placement_mode: usize = 8;
        pub const validation_mode: usize = 9;
        pub const is_wrap_enabled: usize = 10;
        pub const accepts_expression: usize = 11;
        pub const prevent_keyboard_display_on_programmatic_focus: usize = 12;
        pub const text_reading_order: usize = 13;
        pub const description: usize = 14;
        pub const number_formatter: usize = 15;
        pub const header_template: usize = 16;
        pub const selection_flyout: usize = 17;
        pub const selection_highlight_color: usize = 18;
        pub const is_focus_engaged: usize = 19;
        pub const is_focus_engagement_enabled: usize = 20;
        pub const tab_navigation: usize = 21;
        pub const tag: usize = 22;
        pub const data_context: usize = 23;
        pub const language: usize = 24;
        pub const resources: usize = 25;
        pub const default_style_resource_uri: usize = 26;
        pub const template: usize = 27;
    };
    pub const password_box = struct {
        pub const password: usize = 0;
        pub const password_char: usize = 1;
        pub const max_length: usize = 2;
        pub const header: usize = 3;
        pub const placeholder_text: usize = 4;
        pub const is_password_reveal_button_enabled: usize = 5;
        pub const password_reveal_mode: usize = 6;
        pub const prevent_keyboard_display_on_programmatic_focus: usize = 7;
        pub const text_reading_order: usize = 8;
        pub const description: usize = 9;
        pub const header_template: usize = 10;
        pub const selection_highlight_color: usize = 11;
        pub const input_scope: usize = 12;
        pub const selection_flyout: usize = 13;
        pub const is_focus_engaged: usize = 14;
        pub const is_focus_engagement_enabled: usize = 15;
        pub const tab_navigation: usize = 16;
        pub const tag: usize = 17;
        pub const data_context: usize = 18;
        pub const language: usize = 19;
        pub const resources: usize = 20;
        pub const default_style_resource_uri: usize = 21;
        pub const template: usize = 22;
    };
    pub const path_icon = struct {
        pub const data: usize = 0;
        pub const tag: usize = 1;
        pub const data_context: usize = 2;
        pub const language: usize = 3;
        pub const resources: usize = 4;
    };
    pub const person_picture = struct {
        pub const badge_number: usize = 0;
        pub const badge_glyph: usize = 1;
        pub const badge_image_source: usize = 2;
        pub const badge_text: usize = 3;
        pub const is_group: usize = 4;
        pub const contact: usize = 5;
        pub const display_name: usize = 6;
        pub const initials: usize = 7;
        pub const prefer_small_image: usize = 8;
        pub const profile_picture: usize = 9;
        pub const is_focus_engaged: usize = 10;
        pub const is_focus_engagement_enabled: usize = 11;
        pub const tab_navigation: usize = 12;
        pub const tag: usize = 13;
        pub const data_context: usize = 14;
        pub const language: usize = 15;
        pub const resources: usize = 16;
        pub const default_style_resource_uri: usize = 17;
        pub const template: usize = 18;
    };
    pub const pips_pager = struct {
        pub const normal_pip_style: usize = 7;
        pub const selected_pip_style: usize = 8;
        pub const previous_button_style: usize = 9;
        pub const next_button_style: usize = 10;
        pub const number_of_pages: usize = 0;
        pub const selected_page_index: usize = 1;
        pub const max_visible_pips: usize = 2;
        pub const orientation: usize = 3;
        pub const previous_button_visibility: usize = 4;
        pub const next_button_visibility: usize = 5;
        pub const wrap_mode: usize = 6;
        pub const is_focus_engaged: usize = 11;
        pub const is_focus_engagement_enabled: usize = 12;
        pub const tab_navigation: usize = 13;
        pub const tag: usize = 14;
        pub const data_context: usize = 15;
        pub const language: usize = 16;
        pub const resources: usize = 17;
        pub const default_style_resource_uri: usize = 18;
        pub const template: usize = 19;
    };
    pub const pivot = struct {
        pub const selected_index: usize = 0;
        pub const is_locked: usize = 1;
        pub const title: usize = 2;
        pub const items_source: usize = 15;
        pub const is_focus_engaged: usize = 16;
        pub const is_focus_engagement_enabled: usize = 17;
        pub const tab_navigation: usize = 18;
        pub const display_member_path: usize = 19;
        pub const items_panel: usize = 20;
        pub const item_template: usize = 21;
        pub const item_container_transitions: usize = 22;
        pub const item_container_style: usize = 23;
        pub const header_focus_visual_placement: usize = 24;
        pub const is_header_items_carousel_enabled: usize = 25;
        pub const right_header: usize = 26;
        pub const selected_item: usize = 27;
        pub const left_header: usize = 28;
        pub const header_template: usize = 29;
        pub const left_header_template: usize = 30;
        pub const right_header_template: usize = 31;
        pub const title_template: usize = 32;
        pub const tag: usize = 33;
        pub const data_context: usize = 34;
        pub const language: usize = 35;
        pub const resources: usize = 36;
        pub const default_style_resource_uri: usize = 37;
        pub const template: usize = 38;
        pub const item_template_selector: usize = 39;
        pub const items: usize = 3;
    };
    pub const popup = struct {
        pub const is_open: usize = 0;
        pub const horizontal_offset: usize = 1;
        pub const vertical_offset: usize = 2;
        pub const is_light_dismiss_enabled: usize = 3;
        pub const light_dismiss_overlay_mode: usize = 4;
        pub const should_constrain_to_root_bounds: usize = 5;
        pub const placement_target: usize = 6;
        pub const desired_placement: usize = 7;
        pub const system_backdrop: usize = 8;
        pub const child_transitions: usize = 9;
        pub const tag: usize = 10;
        pub const data_context: usize = 11;
        pub const language: usize = 12;
        pub const resources: usize = 13;
    };
    pub const repeat_button = struct {
        pub const delay: usize = 0;
        pub const interval: usize = 1;
        pub const content: usize = 2;
        pub const content_template: usize = 3;
        pub const content_transitions: usize = 4;
        pub const is_focus_engaged: usize = 5;
        pub const is_focus_engagement_enabled: usize = 6;
        pub const tab_navigation: usize = 7;
        pub const click_mode: usize = 8;
        pub const command_parameter: usize = 9;
        pub const tag: usize = 10;
        pub const data_context: usize = 11;
        pub const language: usize = 12;
        pub const resources: usize = 13;
        pub const content_template_selector: usize = 14;
        pub const default_style_resource_uri: usize = 15;
        pub const template: usize = 16;
        pub const command: usize = 17;
    };
    pub const scroll_bar = struct {
        pub const viewport_size: usize = 0;
        pub const orientation: usize = 1;
        pub const indicator_mode: usize = 2;
        pub const is_focus_engaged: usize = 3;
        pub const is_focus_engagement_enabled: usize = 4;
        pub const tab_navigation: usize = 5;
        pub const large_change: usize = 6;
        pub const tag: usize = 7;
        pub const data_context: usize = 8;
        pub const language: usize = 9;
        pub const resources: usize = 10;
        pub const default_style_resource_uri: usize = 11;
        pub const template: usize = 12;
    };
    pub const progress_bar = struct {
        pub const is_indeterminate: usize = 0;
        pub const show_error: usize = 1;
        pub const show_paused: usize = 2;
        pub const is_focus_engaged: usize = 3;
        pub const is_focus_engagement_enabled: usize = 4;
        pub const tab_navigation: usize = 5;
        pub const large_change: usize = 6;
        pub const tag: usize = 7;
        pub const data_context: usize = 8;
        pub const language: usize = 9;
        pub const resources: usize = 10;
        pub const default_style_resource_uri: usize = 11;
        pub const template: usize = 12;
    };
    pub const progress_ring = struct {
        pub const is_focus_engaged: usize = 0;
        pub const is_focus_engagement_enabled: usize = 1;
        pub const tab_navigation: usize = 2;
        pub const tag: usize = 3;
        pub const data_context: usize = 4;
        pub const language: usize = 5;
        pub const resources: usize = 6;
        pub const default_style_resource_uri: usize = 7;
        pub const template: usize = 8;
    };
    pub const radio_buttons = struct {
        pub const selected_index: usize = 0;
        pub const max_columns: usize = 1;
        pub const header: usize = 2;
        pub const is_focus_engaged: usize = 3;
        pub const is_focus_engagement_enabled: usize = 4;
        pub const tab_navigation: usize = 5;
        pub const selected_item: usize = 6;
        pub const items_source: usize = 7;
        pub const item_template: usize = 8;
        pub const header_template: usize = 9;
        pub const tag: usize = 10;
        pub const data_context: usize = 11;
        pub const language: usize = 12;
        pub const resources: usize = 13;
        pub const default_style_resource_uri: usize = 14;
        pub const template: usize = 15;
        pub const items: usize = 0;
    };
    pub const radio_menu_flyout_item = struct {
        pub const is_checked: usize = 0;
        pub const group_name: usize = 1;
        pub const is_focus_engaged: usize = 2;
        pub const is_focus_engagement_enabled: usize = 3;
        pub const tab_navigation: usize = 4;
        pub const keyboard_accelerator_text_override: usize = 5;
        pub const text: usize = 6;
        pub const command_parameter: usize = 7;
        pub const tag: usize = 8;
        pub const data_context: usize = 9;
        pub const language: usize = 10;
        pub const resources: usize = 11;
        pub const default_style_resource_uri: usize = 12;
        pub const template: usize = 13;
        pub const command: usize = 14;
        pub const icon: usize = 15;
    };
    pub const rating_control = struct {
        pub const caption: usize = 0;
        pub const initial_set_value: usize = 1;
        pub const is_clear_enabled: usize = 2;
        pub const is_read_only: usize = 3;
        pub const max_rating: usize = 4;
        pub const placeholder_value: usize = 5;
        pub const value: usize = 6;
        pub const is_focus_engaged: usize = 7;
        pub const is_focus_engagement_enabled: usize = 8;
        pub const tab_navigation: usize = 9;
        pub const tag: usize = 10;
        pub const data_context: usize = 11;
        pub const language: usize = 12;
        pub const resources: usize = 13;
        pub const default_style_resource_uri: usize = 14;
        pub const template: usize = 15;
        pub const item_info: usize = 16;
    };
    pub const relative_panel = struct {
        pub const background_sizing: usize = 0;
        pub const border_brush: usize = 1;
        pub const border_thickness: usize = 2;
        pub const corner_radius: usize = 3;
        pub const padding: usize = 4;
        pub const background_transition: usize = 5;
        pub const children_transitions: usize = 6;
        pub const tag: usize = 7;
        pub const data_context: usize = 8;
        pub const language: usize = 9;
        pub const resources: usize = 10;
    };
    pub const rich_edit_box = struct {
        pub const is_read_only: usize = 0;
        pub const accepts_return: usize = 1;
        pub const text_alignment: usize = 2;
        pub const text_wrapping: usize = 3;
        pub const is_spell_check_enabled: usize = 4;
        pub const is_text_prediction_enabled: usize = 5;
        pub const input_scope: usize = 6;
        pub const header: usize = 7;
        pub const header_template: usize = 8;
        pub const placeholder_text: usize = 9;
        pub const selection_highlight_color: usize = 10;
        pub const prevent_keyboard_display_on_programmatic_focus: usize = 11;
        pub const is_color_font_enabled: usize = 12;
        pub const selection_highlight_color_when_not_focused: usize = 13;
        pub const max_length: usize = 14;
        pub const horizontal_text_alignment: usize = 15;
        pub const character_casing: usize = 16;
        pub const disabled_formatting_accelerators: usize = 17;
        pub const selection_flyout: usize = 18;
        pub const description: usize = 19;
        pub const text_reading_order: usize = 20;
        pub const is_focus_engaged: usize = 21;
        pub const is_focus_engagement_enabled: usize = 22;
        pub const tab_navigation: usize = 23;
        pub const clipboard_copy_format: usize = 24;
        pub const desired_candidate_window_alignment: usize = 25;
        pub const tag: usize = 26;
        pub const data_context: usize = 27;
        pub const language: usize = 28;
        pub const resources: usize = 29;
        pub const default_style_resource_uri: usize = 30;
        pub const template: usize = 31;
    };
    pub const rich_text_block = struct {
        pub const font_size: usize = 0;
        pub const font_family: usize = 1;
        pub const font_weight: usize = 2;
        pub const font_style: usize = 3;
        pub const font_stretch: usize = 4;
        pub const foreground: usize = 5;
        pub const text_wrapping: usize = 6;
        pub const text_trimming: usize = 7;
        pub const text_alignment: usize = 8;
        pub const padding: usize = 9;
        pub const line_height: usize = 10;
        pub const line_stacking_strategy: usize = 11;
        pub const character_spacing: usize = 12;
        pub const is_text_selection_enabled: usize = 13;
        pub const max_lines: usize = 14;
        pub const text_line_bounds: usize = 15;
        pub const selection_highlight_color: usize = 16;
        pub const optical_margin_alignment: usize = 17;
        pub const is_color_font_enabled: usize = 18;
        pub const text_reading_order: usize = 19;
        pub const is_text_scale_factor_enabled: usize = 20;
        pub const text_decorations: usize = 21;
        pub const horizontal_text_alignment: usize = 22;
        pub const text_indent: usize = 23;
        pub const tag: usize = 24;
        pub const data_context: usize = 25;
        pub const language: usize = 26;
        pub const resources: usize = 27;
        pub const overflow_content_target: usize = 28;
        pub const selection_flyout: usize = 29;
    };
    pub const rich_text_block_overflow = struct {
        pub const padding: usize = 0;
        pub const overflow_content_target: usize = 1;
        pub const max_lines: usize = 2;
        pub const tag: usize = 3;
        pub const data_context: usize = 4;
        pub const language: usize = 5;
        pub const resources: usize = 6;
    };
    pub const scroll_view = struct {
        pub const horizontal_scroll_bar_visibility: usize = 0;
        pub const vertical_scroll_bar_visibility: usize = 1;
        pub const content_orientation: usize = 2;
        pub const zoom_mode: usize = 3;
        pub const min_zoom_factor: usize = 4;
        pub const max_zoom_factor: usize = 5;
        pub const is_focus_engaged: usize = 6;
        pub const is_focus_engagement_enabled: usize = 7;
        pub const tab_navigation: usize = 8;
        pub const horizontal_anchor_ratio: usize = 9;
        pub const horizontal_scroll_chain_mode: usize = 10;
        pub const horizontal_scroll_mode: usize = 11;
        pub const horizontal_scroll_rail_mode: usize = 12;
        pub const ignored_input_kinds: usize = 13;
        pub const vertical_anchor_ratio: usize = 14;
        pub const vertical_scroll_chain_mode: usize = 15;
        pub const vertical_scroll_mode: usize = 16;
        pub const vertical_scroll_rail_mode: usize = 17;
        pub const zoom_chain_mode: usize = 18;
        pub const tag: usize = 19;
        pub const data_context: usize = 20;
        pub const language: usize = 21;
        pub const resources: usize = 22;
        pub const default_style_resource_uri: usize = 23;
        pub const template: usize = 24;
    };
    pub const selector_bar = struct {
        pub const selected_item: usize = 1;
        pub const is_focus_engaged: usize = 2;
        pub const is_focus_engagement_enabled: usize = 3;
        pub const tab_navigation: usize = 4;
        pub const tag: usize = 5;
        pub const data_context: usize = 6;
        pub const language: usize = 7;
        pub const resources: usize = 8;
        pub const default_style_resource_uri: usize = 9;
        pub const template: usize = 10;
        pub const items: usize = 0;
    };
    pub const selector_bar_item = struct {
        pub const text: usize = 0;
        pub const is_focus_engaged: usize = 1;
        pub const is_focus_engagement_enabled: usize = 2;
        pub const tab_navigation: usize = 3;
        pub const is_selected: usize = 4;
        pub const tag: usize = 5;
        pub const data_context: usize = 6;
        pub const language: usize = 7;
        pub const resources: usize = 8;
        pub const default_style_resource_uri: usize = 9;
        pub const template: usize = 10;
        pub const child: usize = 11;
        pub const icon: usize = 12;
    };
    pub const semantic_zoom = struct {
        pub const can_change_views: usize = 0;
        pub const is_zoomed_in_view_active: usize = 1;
        pub const is_zoom_out_button_enabled: usize = 2;
        pub const zoomed_in_view: usize = 3;
        pub const zoomed_out_view: usize = 4;
        pub const is_focus_engaged: usize = 5;
        pub const is_focus_engagement_enabled: usize = 6;
        pub const tab_navigation: usize = 7;
        pub const tag: usize = 8;
        pub const data_context: usize = 9;
        pub const language: usize = 10;
        pub const resources: usize = 11;
        pub const default_style_resource_uri: usize = 12;
        pub const template: usize = 13;
    };
    pub const split_button = struct {
        pub const flyout: usize = 0;
        pub const command: usize = 1;
        pub const command_parameter: usize = 2;
        pub const content: usize = 3;
        pub const content_template: usize = 4;
        pub const content_transitions: usize = 5;
        pub const is_focus_engaged: usize = 6;
        pub const is_focus_engagement_enabled: usize = 7;
        pub const tab_navigation: usize = 8;
        pub const tag: usize = 9;
        pub const data_context: usize = 10;
        pub const language: usize = 11;
        pub const resources: usize = 12;
        pub const content_template_selector: usize = 13;
        pub const default_style_resource_uri: usize = 14;
        pub const template: usize = 15;
    };
    pub const split_menu_flyout_item = struct {
        pub const sub_menu_presenter_style: usize = 0;
        pub const sub_menu_item_style: usize = 1;
        pub const is_focus_engaged: usize = 2;
        pub const is_focus_engagement_enabled: usize = 3;
        pub const tab_navigation: usize = 4;
        pub const keyboard_accelerator_text_override: usize = 5;
        pub const text: usize = 6;
        pub const command_parameter: usize = 7;
        pub const tag: usize = 8;
        pub const data_context: usize = 9;
        pub const language: usize = 10;
        pub const resources: usize = 11;
        pub const default_style_resource_uri: usize = 12;
        pub const template: usize = 13;
        pub const command: usize = 14;
        pub const icon: usize = 15;
    };
    pub const split_view = struct {
        pub const is_pane_open: usize = 0;
        pub const pane_placement: usize = 1;
        pub const open_pane_length: usize = 2;
        pub const compact_pane_length: usize = 3;
        pub const display_mode: usize = 4;
        pub const light_dismiss_overlay_mode: usize = 5;
        pub const is_focus_engaged: usize = 6;
        pub const is_focus_engagement_enabled: usize = 7;
        pub const tab_navigation: usize = 8;
        pub const tag: usize = 9;
        pub const data_context: usize = 10;
        pub const language: usize = 11;
        pub const resources: usize = 12;
        pub const default_style_resource_uri: usize = 13;
        pub const template: usize = 14;
    };
    pub const stack_panel = struct {
        pub const spacing: usize = 0;
        pub const orientation: usize = 1;
        pub const background_transition: usize = 2;
        pub const children_transitions: usize = 3;
        pub const are_scroll_snap_points_regular: usize = 4;
        pub const tag: usize = 5;
        pub const data_context: usize = 6;
        pub const language: usize = 7;
        pub const resources: usize = 8;
    };
    pub const swipe_control = struct {
        pub const left_items: usize = 0;
        pub const right_items: usize = 1;
        pub const top_items: usize = 2;
        pub const bottom_items: usize = 3;
        pub const content: usize = 4;
        pub const content_template: usize = 5;
        pub const content_transitions: usize = 6;
        pub const is_focus_engaged: usize = 7;
        pub const is_focus_engagement_enabled: usize = 8;
        pub const tab_navigation: usize = 9;
        pub const tag: usize = 10;
        pub const data_context: usize = 11;
        pub const language: usize = 12;
        pub const resources: usize = 13;
        pub const content_template_selector: usize = 14;
        pub const default_style_resource_uri: usize = 15;
        pub const template: usize = 16;
    };
    pub const swipe_item = struct {
        pub const text: usize = 0;
        pub const icon_source: usize = 1;
        pub const foreground: usize = 2;
        pub const command_parameter: usize = 3;
        pub const command: usize = 4;
        pub const behavior_on_invoked: usize = 5;
        pub const background: usize = 6;
    };
    pub const swipe_items = struct {
        pub const mode: usize = 0;
    };
    pub const symbol_icon = struct {
        pub const symbol: usize = 0;
        pub const tag: usize = 1;
        pub const data_context: usize = 2;
        pub const language: usize = 3;
        pub const resources: usize = 4;
    };
    pub const system_backdrop_element = struct {
        pub const system_backdrop: usize = 0;
        pub const corner_radius: usize = 1;
        pub const tag: usize = 2;
        pub const data_context: usize = 3;
        pub const language: usize = 4;
        pub const resources: usize = 5;
    };
    pub const tab_view = struct {
        pub const tab_strip_header: usize = 8;
        pub const tab_strip_footer: usize = 9;
        pub const tab_width_mode: usize = 0;
        pub const close_button_overlay_mode: usize = 1;
        pub const is_add_tab_button_visible: usize = 2;
        pub const can_reorder_tabs: usize = 3;
        pub const can_drag_tabs: usize = 4;
        pub const selected_index: usize = 5;
        pub const can_tear_out_tabs: usize = 6;
        pub const is_focus_engaged: usize = 10;
        pub const is_focus_engagement_enabled: usize = 11;
        pub const tab_navigation: usize = 12;
        pub const allow_drop_tabs: usize = 13;
        pub const selected_item: usize = 14;
        pub const add_tab_button_command_parameter: usize = 15;
        pub const tab_items_source: usize = 16;
        pub const tab_item_template: usize = 17;
        pub const tab_strip_footer_template: usize = 18;
        pub const tab_strip_header_template: usize = 19;
        pub const tag: usize = 20;
        pub const data_context: usize = 21;
        pub const language: usize = 22;
        pub const resources: usize = 23;
        pub const default_style_resource_uri: usize = 24;
        pub const template: usize = 25;
        pub const add_tab_button_command: usize = 26;
        pub const tab_item_template_selector: usize = 27;
        pub const items: usize = 7;
    };
    pub const teaching_tip = struct {
        pub const title: usize = 0;
        pub const subtitle: usize = 1;
        pub const is_open: usize = 2;
        pub const target: usize = 3;
        pub const tail_visibility: usize = 4;
        pub const action_button_content: usize = 5;
        pub const action_button_style: usize = 6;
        pub const action_button_command: usize = 7;
        pub const action_button_command_parameter: usize = 8;
        pub const close_button_content: usize = 9;
        pub const close_button_style: usize = 10;
        pub const close_button_command: usize = 11;
        pub const close_button_command_parameter: usize = 12;
        pub const placement_margin: usize = 13;
        pub const should_constrain_to_root_bounds: usize = 14;
        pub const is_light_dismiss_enabled: usize = 15;
        pub const preferred_placement: usize = 16;
        pub const hero_content_placement: usize = 17;
        pub const icon_source: usize = 18;
        pub const content: usize = 19;
        pub const content_template: usize = 20;
        pub const content_transitions: usize = 21;
        pub const is_focus_engaged: usize = 22;
        pub const is_focus_engagement_enabled: usize = 23;
        pub const tab_navigation: usize = 24;
        pub const tag: usize = 25;
        pub const data_context: usize = 26;
        pub const language: usize = 27;
        pub const resources: usize = 28;
        pub const content_template_selector: usize = 29;
        pub const default_style_resource_uri: usize = 30;
        pub const template: usize = 31;
    };
    pub const time_picker = struct {
        pub const header: usize = 0;
        pub const header_template: usize = 1;
        pub const clock_identifier: usize = 2;
        pub const minute_increment: usize = 3;
        pub const time: usize = 4;
        pub const light_dismiss_overlay_mode: usize = 5;
        pub const selected_time: usize = 6;
        pub const is_focus_engaged: usize = 7;
        pub const is_focus_engagement_enabled: usize = 8;
        pub const tab_navigation: usize = 9;
        pub const tag: usize = 10;
        pub const data_context: usize = 11;
        pub const language: usize = 12;
        pub const resources: usize = 13;
        pub const default_style_resource_uri: usize = 14;
        pub const template: usize = 15;
    };
    pub const title_bar = struct {
        pub const title: usize = 0;
        pub const subtitle: usize = 1;
        pub const is_back_button_visible: usize = 2;
        pub const is_back_button_enabled: usize = 3;
        pub const is_pane_toggle_button_visible: usize = 4;
        pub const is_focus_engaged: usize = 5;
        pub const is_focus_engagement_enabled: usize = 6;
        pub const tab_navigation: usize = 7;
        pub const auto_refresh_drag_regions: usize = 8;
        pub const tag: usize = 9;
        pub const data_context: usize = 10;
        pub const language: usize = 11;
        pub const resources: usize = 12;
        pub const default_style_resource_uri: usize = 13;
        pub const template: usize = 14;
        pub const icon_source: usize = 15;
    };
    pub const toggle_menu_flyout_item = struct {
        pub const is_checked: usize = 0;
        pub const is_focus_engaged: usize = 1;
        pub const is_focus_engagement_enabled: usize = 2;
        pub const tab_navigation: usize = 3;
        pub const keyboard_accelerator_text_override: usize = 4;
        pub const text: usize = 5;
        pub const command_parameter: usize = 6;
        pub const tag: usize = 7;
        pub const data_context: usize = 8;
        pub const language: usize = 9;
        pub const resources: usize = 10;
        pub const default_style_resource_uri: usize = 11;
        pub const template: usize = 12;
        pub const command: usize = 13;
        pub const icon: usize = 14;
    };
    pub const toggle_split_button = struct {
        pub const is_checked: usize = 0;
        pub const content: usize = 1;
        pub const content_template: usize = 2;
        pub const content_transitions: usize = 3;
        pub const is_focus_engaged: usize = 4;
        pub const is_focus_engagement_enabled: usize = 5;
        pub const tab_navigation: usize = 6;
        pub const command_parameter: usize = 7;
        pub const tag: usize = 8;
        pub const data_context: usize = 9;
        pub const language: usize = 10;
        pub const resources: usize = 11;
        pub const content_template_selector: usize = 12;
        pub const default_style_resource_uri: usize = 13;
        pub const template: usize = 14;
        pub const command: usize = 15;
    };
    pub const tool_tip = struct {
        pub const is_open: usize = 0;
        pub const placement: usize = 1;
        pub const vertical_offset: usize = 2;
        pub const placement_rect: usize = 3;
        pub const content: usize = 4;
        pub const content_template: usize = 5;
        pub const content_transitions: usize = 6;
        pub const is_focus_engaged: usize = 7;
        pub const is_focus_engagement_enabled: usize = 8;
        pub const tab_navigation: usize = 9;
        pub const horizontal_offset: usize = 10;
        pub const tag: usize = 11;
        pub const data_context: usize = 12;
        pub const language: usize = 13;
        pub const resources: usize = 14;
        pub const content_template_selector: usize = 15;
        pub const default_style_resource_uri: usize = 16;
        pub const template: usize = 17;
        pub const placement_target: usize = 18;
    };
    pub const tree_view = struct {
        pub const selection_mode: usize = 0;
        pub const can_drag_items: usize = 1;
        pub const can_reorder_items: usize = 2;
        pub const items_source: usize = 3;
        pub const item_template: usize = 4;
        pub const selected_node: usize = 5;
        pub const is_focus_engaged: usize = 6;
        pub const is_focus_engagement_enabled: usize = 7;
        pub const tab_navigation: usize = 8;
        pub const selected_item: usize = 9;
        pub const item_container_transitions: usize = 10;
        pub const item_container_style: usize = 11;
        pub const tag: usize = 12;
        pub const data_context: usize = 13;
        pub const language: usize = 14;
        pub const resources: usize = 15;
        pub const default_style_resource_uri: usize = 16;
        pub const template: usize = 17;
        pub const item_template_selector: usize = 18;
    };
    pub const variable_sized_wrap_grid = struct {
        pub const item_height: usize = 0;
        pub const item_width: usize = 1;
        pub const orientation: usize = 2;
        pub const horizontal_children_alignment: usize = 3;
        pub const vertical_children_alignment: usize = 4;
        pub const maximum_rows_or_columns: usize = 5;
        pub const background_transition: usize = 6;
        pub const children_transitions: usize = 7;
        pub const tag: usize = 8;
        pub const data_context: usize = 9;
        pub const language: usize = 10;
        pub const resources: usize = 11;
    };
    pub const viewbox = struct {
        pub const stretch: usize = 0;
        pub const stretch_direction: usize = 1;
        pub const tag: usize = 2;
        pub const data_context: usize = 3;
        pub const language: usize = 4;
        pub const resources: usize = 5;
    };
    pub const web_view2 = struct {
        pub const source: usize = 0;
        pub const can_go_back: usize = 1;
        pub const can_go_forward: usize = 2;
        pub const default_background_color: usize = 3;
        pub const tag: usize = 4;
        pub const data_context: usize = 5;
        pub const language: usize = 6;
        pub const resources: usize = 7;
    };
    pub const keyboard_accelerator = struct {
        pub const scope_owner: usize = 0;
        pub const modifiers: usize = 1;
        pub const key: usize = 2;
        pub const is_enabled: usize = 3;
    };
    pub const xaml_ui_command = struct {
        pub const label: usize = 0;
        pub const access_key: usize = 1;
        pub const description: usize = 2;
        pub const icon_source: usize = 3;
        pub const command: usize = 4;
    };
    pub const standard_ui_command = struct {
        pub const kind: usize = 0;
        pub const description: usize = 1;
        pub const label: usize = 2;
        pub const command: usize = 3;
        pub const icon_source: usize = 4;
    };
    pub const acrylic_brush = struct {
        pub const tint_color: usize = 0;
        pub const tint_opacity: usize = 1;
        pub const tint_transition_duration: usize = 2;
        pub const always_use_fallback: usize = 3;
        pub const tint_luminosity_opacity: usize = 4;
        pub const fallback_color: usize = 5;
    };
    pub const geometry_group = struct {
        pub const fill_rule: usize = 0;
        pub const children: usize = 1;
        pub const transform: usize = 2;
    };
    pub const ellipse = struct {
        pub const tag: usize = 0;
        pub const data_context: usize = 1;
        pub const language: usize = 2;
        pub const resources: usize = 3;
        pub const stretch: usize = 4;
        pub const stroke_dash_cap: usize = 5;
        pub const stroke_dash_offset: usize = 6;
        pub const stroke_end_line_cap: usize = 7;
        pub const stroke_line_join: usize = 8;
        pub const stroke_miter_limit: usize = 9;
        pub const stroke_start_line_cap: usize = 10;
        pub const stroke_thickness: usize = 11;
        pub const stroke_dash_array: usize = 12;
    };
    pub const line = struct {
        pub const x1: usize = 0;
        pub const y1: usize = 1;
        pub const x2: usize = 2;
        pub const y2: usize = 3;
        pub const tag: usize = 4;
        pub const data_context: usize = 5;
        pub const language: usize = 6;
        pub const resources: usize = 7;
        pub const stretch: usize = 8;
        pub const stroke_dash_cap: usize = 9;
        pub const stroke_dash_offset: usize = 10;
        pub const stroke_end_line_cap: usize = 11;
        pub const stroke_line_join: usize = 12;
        pub const stroke_miter_limit: usize = 13;
        pub const stroke_start_line_cap: usize = 14;
        pub const stroke_thickness: usize = 15;
        pub const stroke_dash_array: usize = 16;
    };
    pub const path = struct {
        pub const data: usize = 0;
        pub const tag: usize = 1;
        pub const data_context: usize = 2;
        pub const language: usize = 3;
        pub const resources: usize = 4;
        pub const stretch: usize = 5;
        pub const stroke_dash_cap: usize = 6;
        pub const stroke_dash_offset: usize = 7;
        pub const stroke_end_line_cap: usize = 8;
        pub const stroke_line_join: usize = 9;
        pub const stroke_miter_limit: usize = 10;
        pub const stroke_start_line_cap: usize = 11;
        pub const stroke_thickness: usize = 12;
        pub const stroke_dash_array: usize = 13;
    };
    pub const polygon = struct {
        pub const fill_rule: usize = 0;
        pub const points: usize = 1;
        pub const tag: usize = 2;
        pub const data_context: usize = 3;
        pub const language: usize = 4;
        pub const resources: usize = 5;
        pub const stretch: usize = 6;
        pub const stroke_dash_cap: usize = 7;
        pub const stroke_dash_offset: usize = 8;
        pub const stroke_end_line_cap: usize = 9;
        pub const stroke_line_join: usize = 10;
        pub const stroke_miter_limit: usize = 11;
        pub const stroke_start_line_cap: usize = 12;
        pub const stroke_thickness: usize = 13;
        pub const stroke_dash_array: usize = 14;
    };
    pub const polyline = struct {
        pub const fill_rule: usize = 0;
        pub const points: usize = 1;
        pub const tag: usize = 2;
        pub const data_context: usize = 3;
        pub const language: usize = 4;
        pub const resources: usize = 5;
        pub const stretch: usize = 6;
        pub const stroke_dash_cap: usize = 7;
        pub const stroke_dash_offset: usize = 8;
        pub const stroke_end_line_cap: usize = 9;
        pub const stroke_line_join: usize = 10;
        pub const stroke_miter_limit: usize = 11;
        pub const stroke_start_line_cap: usize = 12;
        pub const stroke_thickness: usize = 13;
        pub const stroke_dash_array: usize = 14;
    };
    pub const rectangle = struct {
        pub const radius_x: usize = 0;
        pub const radius_y: usize = 1;
        pub const tag: usize = 2;
        pub const data_context: usize = 3;
        pub const language: usize = 4;
        pub const resources: usize = 5;
        pub const stretch: usize = 6;
        pub const stroke_dash_cap: usize = 7;
        pub const stroke_dash_offset: usize = 8;
        pub const stroke_end_line_cap: usize = 9;
        pub const stroke_line_join: usize = 10;
        pub const stroke_miter_limit: usize = 11;
        pub const stroke_start_line_cap: usize = 12;
        pub const stroke_thickness: usize = 13;
        pub const stroke_dash_array: usize = 14;
    };
};

pub const ManualOp = struct {
    pub const rich_edit_box = struct {
        pub const document_text: usize = 1048576;
        pub const selection_text: usize = 1048577;
        pub const selection_foreground_color: usize = 1048578;
        pub const paragraph_list_type: usize = 1048579;
        pub const math_mode: usize = 1048580;
        pub const math: usize = 1048581;
    };
};

pub const KeyboardNavigationMode = enum(i32) {
    local = 0,
    cycle = 1,
    once = 2,
};

pub const CommandBarLabelPosition = enum(i32) {
    default = 0,
    collapsed = 1,
};

pub const ClickMode = enum(i32) {
    release = 0,
    press = 1,
    hover = 2,
};

pub const LightDismissOverlayMode = enum(i32) {
    auto = 0,
    on = 1,
    off = 2,
};

pub const KeyboardAcceleratorPlacementMode = enum(i32) {
    auto = 0,
    hidden = 1,
};

pub const CalendarViewDisplayMode = enum(i32) {
    month = 0,
    year = 1,
    decade = 2,
};

pub const DayOfWeek = enum(i32) {
    sunday = 0,
    monday = 1,
    tuesday = 2,
    wednesday = 3,
    thursday = 4,
    friday = 5,
    saturday = 6,
};

pub const CalendarViewSelectionMode = enum(i32) {
    none = 0,
    single = 1,
    multiple = 2,
};

pub const FontStyle = enum(i32) {
    normal = 0,
    oblique = 1,
    italic = 2,
};

pub const HorizontalAlignment = enum(i32) {
    left = 0,
    center = 1,
    right = 2,
    stretch = 3,
};

pub const VerticalAlignment = enum(i32) {
    top = 0,
    center = 1,
    bottom = 2,
    stretch = 3,
};

pub const ColorSpectrumShape = enum(i32) {
    box = 0,
    ring = 1,
};

pub const ColorSpectrumComponents = enum(i32) {
    hue_value = 0,
    value_hue = 1,
    hue_saturation = 2,
    saturation_hue = 3,
    saturation_value = 4,
    value_saturation = 5,
};

pub const Orientation = enum(i32) {
    vertical = 0,
    horizontal = 1,
};

pub const ComboBoxSelectionChangedTrigger = enum(i32) {
    committed = 0,
    always = 1,
};

pub const CommandBarDefaultLabelPosition = enum(i32) {
    bottom = 0,
    right = 1,
    collapsed = 2,
};

pub const CommandBarOverflowButtonVisibility = enum(i32) {
    auto = 0,
    visible = 1,
    collapsed = 2,
};

pub const AppBarClosedDisplayMode = enum(i32) {
    compact = 0,
    minimal = 1,
    hidden = 2,
};

pub const FlyoutShowMode = enum(i32) {
    auto = 0,
    standard = 1,
    transient = 2,
    transient_with_dismiss_on_pointer_move_away = 3,
};

pub const FlyoutPlacementMode = enum(i32) {
    top = 0,
    bottom = 1,
    left = 2,
    right = 3,
    full = 4,
    top_edge_aligned_left = 5,
    top_edge_aligned_right = 6,
    bottom_edge_aligned_left = 7,
    bottom_edge_aligned_right = 8,
    left_edge_aligned_top = 9,
    left_edge_aligned_bottom = 10,
    right_edge_aligned_top = 11,
    right_edge_aligned_bottom = 12,
    auto = 13,
};

pub const ContentDialogButton = enum(i32) {
    none = 0,
    primary = 1,
    secondary = 2,
    close = 3,
};

pub const TextWrapping = enum(i32) {
    no_wrap = 1,
    wrap = 2,
    wrap_whole_words = 3,
};

pub const TextLineBounds = enum(i32) {
    full = 0,
    trim_to_cap_height = 1,
    trim_to_baseline = 2,
    tight = 3,
};

pub const OpticalMarginAlignment = enum(i32) {
    none = 0,
    trim_side_bearings = 1,
};

pub const LineStackingStrategy = enum(i32) {
    max_height = 0,
    block_line_height = 1,
    baseline_to_baseline = 2,
};

pub const FontStretch = enum(i32) {
    undefined = 0,
    ultra_condensed = 1,
    extra_condensed = 2,
    condensed = 3,
    semi_condensed = 4,
    normal = 5,
    semi_expanded = 6,
    expanded = 7,
    extra_expanded = 8,
    ultra_expanded = 9,
};

pub const BackgroundSizing = enum(i32) {
    inner_border_edge = 0,
    outer_border_edge = 1,
};

pub const ExpandDirection = enum(i32) {
    down = 0,
    up = 1,
};

pub const ElementSoundMode = enum(i32) {
    default = 0,
    focus_only = 1,
    off = 2,
};

pub const ListViewSelectionMode = enum(i32) {
    none = 0,
    single = 1,
    multiple = 2,
    extended = 3,
};

pub const IncrementalLoadingTrigger = enum(i32) {
    none = 0,
    edge = 1,
};

pub const ListViewReorderMode = enum(i32) {
    disabled = 0,
    enabled = 1,
};

pub const InfoBarSeverity = enum(i32) {
    informational = 0,
    success = 1,
    warning = 2,
    @"error" = 3,
};

pub const ItemsViewSelectionMode = enum(i32) {
    none = 0,
    single = 1,
    multiple = 2,
    extended = 3,
};

pub const Stretch = enum(i32) {
    none = 0,
    fill = 1,
    uniform = 2,
    uniform_to_fill = 3,
};

pub const NavigationViewPaneDisplayMode = enum(i32) {
    auto = 0,
    left = 1,
    top = 2,
    left_compact = 3,
    left_minimal = 4,
};

pub const NavigationViewBackButtonVisible = enum(i32) {
    collapsed = 0,
    visible = 1,
    auto = 2,
};

pub const NavigationViewSelectionFollowsFocus = enum(i32) {
    disabled = 0,
    enabled = 1,
};

pub const NavigationViewOverflowLabelMode = enum(i32) {
    more_label = 0,
    no_label = 1,
};

pub const NavigationViewShoulderNavigationEnabled = enum(i32) {
    when_selection_follows_focus = 0,
    always = 1,
    never = 2,
};

pub const NumberBoxSpinButtonPlacementMode = enum(i32) {
    hidden = 0,
    compact = 1,
    @"inline" = 2,
};

pub const NumberBoxValidationMode = enum(i32) {
    invalid_input_overwritten = 0,
    disabled = 1,
};

pub const TextReadingOrder = enum(i32) {
    default = 0,
    detect_from_content = 1,
};

pub const PasswordRevealMode = enum(i32) {
    peek = 0,
    hidden = 1,
    visible = 2,
};

pub const PipsPagerButtonVisibility = enum(i32) {
    visible = 0,
    visible_on_pointer_over = 1,
    collapsed = 2,
};

pub const PipsPagerWrapMode = enum(i32) {
    none = 0,
    wrap = 1,
};

pub const PivotHeaderFocusVisualPlacement = enum(i32) {
    item_headers = 0,
    selected_item_header = 1,
};

pub const PopupPlacementMode = enum(i32) {
    auto = 0,
    top = 1,
    bottom = 2,
    left = 3,
    right = 4,
    top_edge_aligned_left = 5,
    top_edge_aligned_right = 6,
    bottom_edge_aligned_left = 7,
    bottom_edge_aligned_right = 8,
    left_edge_aligned_top = 9,
    left_edge_aligned_bottom = 10,
    right_edge_aligned_top = 11,
    right_edge_aligned_bottom = 12,
};

pub const ScrollingIndicatorMode = enum(i32) {
    none = 0,
    touch_indicator = 1,
    mouse_indicator = 2,
};

pub const TextAlignment = enum(i32) {
    center = 0,
    left = 1,
    right = 2,
    justify = 3,
    detect_from_content = 4,
};

pub const CharacterCasing = enum(i32) {
    normal = 0,
    lower = 1,
    upper = 2,
};

pub const DisabledFormattingAccelerators = enum(i32) {
    none = 0,
    bold = 1,
    italic = 2,
    underline = 4,
    all = -1,
};

pub const RichEditClipboardFormat = enum(i32) {
    all_formats = 0,
    plain_text = 1,
};

pub const CandidateWindowAlignment = enum(i32) {
    default = 0,
    bottom_edge = 1,
};

pub const TextTrimming = enum(i32) {
    none = 0,
    character_ellipsis = 1,
    word_ellipsis = 2,
    clip = 3,
};

pub const TextDecorations = enum(i32) {
    none = 0,
    underline = 1,
    strikethrough = 2,
};

pub const ScrollingScrollBarVisibility = enum(i32) {
    auto = 0,
    visible = 1,
    hidden = 2,
};

pub const ScrollingContentOrientation = enum(i32) {
    vertical = 0,
    horizontal = 1,
    none = 2,
    both = 3,
};

pub const ScrollingZoomMode = enum(i32) {
    enabled = 0,
    disabled = 1,
};

pub const ScrollingChainMode = enum(i32) {
    auto = 0,
    always = 1,
    never = 2,
};

pub const ScrollingScrollMode = enum(i32) {
    enabled = 0,
    disabled = 1,
    auto = 2,
};

pub const ScrollingRailMode = enum(i32) {
    enabled = 0,
    disabled = 1,
};

pub const ScrollingInputKinds = enum(i32) {
    none = 0,
    touch = 1,
    pen = 2,
    mouse_wheel = 4,
    keyboard = 8,
    gamepad = 16,
    all = 255,
};

pub const SplitViewPanePlacement = enum(i32) {
    left = 0,
    right = 1,
};

pub const SplitViewDisplayMode = enum(i32) {
    overlay = 0,
    @"inline" = 1,
    compact_overlay = 2,
    compact_inline = 3,
};

pub const SwipeBehaviorOnInvoked = enum(i32) {
    auto = 0,
    close = 1,
    remain_open = 2,
};

pub const SwipeMode = enum(i32) {
    reveal = 0,
    execute = 1,
};

pub const Symbol = enum(i32) {
    previous = 57600,
    next = 57601,
    play = 57602,
    pause = 57603,
    edit = 57604,
    save = 57605,
    clear = 57606,
    delete = 57607,
    remove = 57608,
    add = 57609,
    cancel = 57610,
    accept = 57611,
    more = 57612,
    redo = 57613,
    undo = 57614,
    home = 57615,
    up = 57616,
    forward = 57617,
    back = 57618,
    favorite = 57619,
    camera = 57620,
    setting = 57621,
    video = 57622,
    sync = 57623,
    download = 57624,
    mail = 57625,
    find = 57626,
    help = 57627,
    upload = 57628,
    emoji = 57629,
    two_page = 57630,
    leave_chat = 57631,
    mail_forward = 57632,
    clock = 57633,
    send = 57634,
    crop = 57635,
    rotate_camera = 57636,
    people = 57637,
    open_pane = 57638,
    close_pane = 57639,
    world = 57640,
    flag = 57641,
    preview_link = 57642,
    globe = 57643,
    trim = 57644,
    attach_camera = 57645,
    zoom_in = 57646,
    bookmarks = 57647,
    document = 57648,
    protected_document = 57649,
    page = 57650,
    bullets = 57651,
    comment = 57652,
    mail_filled = 57653,
    contact_info = 57654,
    hang_up = 57655,
    view_all = 57656,
    map_pin = 57657,
    phone = 57658,
    video_chat = 57659,
    @"switch" = 57660,
    contact = 57661,
    rename = 57662,
    pin = 57665,
    music_info = 57666,
    go = 57667,
    keyboard = 57668,
    dock_left = 57669,
    dock_right = 57670,
    dock_bottom = 57671,
    remote = 57672,
    refresh = 57673,
    rotate = 57674,
    shuffle = 57675,
    list = 57676,
    shop = 57677,
    select_all = 57678,
    orientation = 57679,
    import = 57680,
    import_all = 57681,
    browse_photos = 57685,
    web_cam = 57686,
    pictures = 57688,
    save_local = 57689,
    caption = 57690,
    stop = 57691,
    show_results = 57692,
    volume = 57693,
    repair = 57694,
    message = 57695,
    page2 = 57696,
    calendar_day = 57697,
    calendar_week = 57698,
    calendar = 57699,
    character = 57700,
    mail_reply_all = 57701,
    read = 57702,
    link = 57703,
    account = 57704,
    show_bcc = 57705,
    hide_bcc = 57706,
    cut = 57707,
    attach = 57708,
    paste = 57709,
    filter = 57710,
    copy = 57711,
    emoji2 = 57712,
    important = 57713,
    mail_reply = 57714,
    slide_show = 57715,
    sort = 57716,
    manage = 57720,
    all_apps = 57721,
    disconnect_drive = 57722,
    map_drive = 57723,
    new_window = 57724,
    open_with = 57725,
    contact_presence = 57729,
    priority = 57730,
    go_to_today = 57732,
    font = 57733,
    font_color = 57734,
    contact2 = 57735,
    folder = 57736,
    audio = 57737,
    placeholder = 57738,
    view = 57739,
    set_lock_screen = 57740,
    set_tile = 57741,
    closed_caption = 57744,
    stop_slide_show = 57745,
    permissions = 57746,
    highlight = 57747,
    disable_updates = 57748,
    un_favorite = 57749,
    un_pin = 57750,
    open_local = 57751,
    mute = 57752,
    italic = 57753,
    underline = 57754,
    bold = 57755,
    move_to_folder = 57756,
    like_dislike = 57757,
    dislike = 57758,
    like = 57759,
    align_right = 57760,
    align_center = 57761,
    align_left = 57762,
    zoom = 57763,
    zoom_out = 57764,
    open_file = 57765,
    other_user = 57766,
    admin = 57767,
    street = 57795,
    map = 57796,
    clear_selection = 57797,
    font_decrease = 57798,
    font_increase = 57799,
    font_size = 57800,
    cell_phone = 57801,
    re_share = 57802,
    tag = 57803,
    repeat_one = 57804,
    repeat_all = 57805,
    outline_star = 57806,
    solid_star = 57807,
    calculator = 57808,
    directions = 57809,
    target = 57810,
    library = 57811,
    phone_book = 57812,
    memo = 57813,
    microphone = 57814,
    post_update = 57815,
    back_to_window = 57816,
    full_screen = 57817,
    new_folder = 57818,
    calendar_reply = 57819,
    un_sync_folder = 57821,
    report_hacked = 57822,
    sync_folder = 57823,
    block_contact = 57824,
    switch_apps = 57825,
    add_friend = 57826,
    touch_pointer = 57827,
    go_to_start = 57828,
    zero_bars = 57829,
    one_bar = 57830,
    two_bars = 57831,
    three_bars = 57832,
    four_bars = 57833,
    scan = 58004,
    preview = 58005,
    global_navigation_button = 59136,
    share = 59181,
    print = 59209,
    xbox_one_console = 59792,
};

pub const TabViewWidthMode = enum(i32) {
    equal = 0,
    size_to_content = 1,
    compact = 2,
};

pub const TabViewCloseButtonOverlayMode = enum(i32) {
    auto = 0,
    on_pointer_over = 1,
    always = 2,
};

pub const TeachingTipTailVisibility = enum(i32) {
    auto = 0,
    visible = 1,
    collapsed = 2,
};

pub const TeachingTipPlacementMode = enum(i32) {
    auto = 0,
    top = 1,
    bottom = 2,
    left = 3,
    right = 4,
    top_right = 5,
    top_left = 6,
    bottom_right = 7,
    bottom_left = 8,
    left_top = 9,
    left_bottom = 10,
    right_top = 11,
    right_bottom = 12,
    center = 13,
};

pub const TeachingTipHeroContentPlacementMode = enum(i32) {
    auto = 0,
    top = 1,
    bottom = 2,
};

pub const PlacementMode = enum(i32) {
    bottom = 2,
    left = 9,
    mouse = 7,
    right = 4,
    top = 10,
};

pub const TreeViewSelectionMode = enum(i32) {
    none = 0,
    single = 1,
    multiple = 2,
};

pub const StretchDirection = enum(i32) {
    up_only = 0,
    down_only = 1,
    both = 2,
};

pub const VirtualKeyModifiers = enum(i32) {
    none = 0,
    control = 1,
    menu = 2,
    shift = 4,
    windows = 8,
};

pub const VirtualKey = enum(i32) {
    none = 0,
    left_button = 1,
    right_button = 2,
    cancel = 3,
    middle_button = 4,
    x_button1 = 5,
    x_button2 = 6,
    back = 8,
    tab = 9,
    clear = 12,
    enter = 13,
    shift = 16,
    control = 17,
    menu = 18,
    pause = 19,
    capital_lock = 20,
    kana = 21,
    ime_on = 22,
    junja = 23,
    final = 24,
    hanja = 25,
    ime_off = 26,
    escape = 27,
    convert = 28,
    non_convert = 29,
    accept = 30,
    mode_change = 31,
    space = 32,
    page_up = 33,
    page_down = 34,
    end = 35,
    home = 36,
    left = 37,
    up = 38,
    right = 39,
    down = 40,
    select = 41,
    print = 42,
    execute = 43,
    snapshot = 44,
    insert = 45,
    delete = 46,
    help = 47,
    number0 = 48,
    number1 = 49,
    number2 = 50,
    number3 = 51,
    number4 = 52,
    number5 = 53,
    number6 = 54,
    number7 = 55,
    number8 = 56,
    number9 = 57,
    a = 65,
    b = 66,
    c = 67,
    d = 68,
    e = 69,
    f = 70,
    g = 71,
    h = 72,
    i = 73,
    j = 74,
    k = 75,
    l = 76,
    m = 77,
    n = 78,
    o = 79,
    p = 80,
    q = 81,
    r = 82,
    s = 83,
    t = 84,
    u = 85,
    v = 86,
    w = 87,
    x = 88,
    y = 89,
    z = 90,
    left_windows = 91,
    right_windows = 92,
    application = 93,
    sleep = 95,
    number_pad0 = 96,
    number_pad1 = 97,
    number_pad2 = 98,
    number_pad3 = 99,
    number_pad4 = 100,
    number_pad5 = 101,
    number_pad6 = 102,
    number_pad7 = 103,
    number_pad8 = 104,
    number_pad9 = 105,
    multiply = 106,
    add = 107,
    separator = 108,
    subtract = 109,
    decimal = 110,
    divide = 111,
    f1 = 112,
    f2 = 113,
    f3 = 114,
    f4 = 115,
    f5 = 116,
    f6 = 117,
    f7 = 118,
    f8 = 119,
    f9 = 120,
    f10 = 121,
    f11 = 122,
    f12 = 123,
    f13 = 124,
    f14 = 125,
    f15 = 126,
    f16 = 127,
    f17 = 128,
    f18 = 129,
    f19 = 130,
    f20 = 131,
    f21 = 132,
    f22 = 133,
    f23 = 134,
    f24 = 135,
    navigation_view = 136,
    navigation_menu = 137,
    navigation_up = 138,
    navigation_down = 139,
    navigation_left = 140,
    navigation_right = 141,
    navigation_accept = 142,
    navigation_cancel = 143,
    number_key_lock = 144,
    scroll = 145,
    left_shift = 160,
    right_shift = 161,
    left_control = 162,
    right_control = 163,
    left_menu = 164,
    right_menu = 165,
    go_back = 166,
    go_forward = 167,
    refresh = 168,
    stop = 169,
    search = 170,
    favorites = 171,
    go_home = 172,
    gamepad_a = 195,
    gamepad_b = 196,
    gamepad_x = 197,
    gamepad_y = 198,
    gamepad_right_shoulder = 199,
    gamepad_left_shoulder = 200,
    gamepad_left_trigger = 201,
    gamepad_right_trigger = 202,
    gamepad_d_pad_up = 203,
    gamepad_d_pad_down = 204,
    gamepad_d_pad_left = 205,
    gamepad_d_pad_right = 206,
    gamepad_menu = 207,
    gamepad_view = 208,
    gamepad_left_thumbstick_button = 209,
    gamepad_right_thumbstick_button = 210,
    gamepad_left_thumbstick_up = 211,
    gamepad_left_thumbstick_down = 212,
    gamepad_left_thumbstick_right = 213,
    gamepad_left_thumbstick_left = 214,
    gamepad_right_thumbstick_up = 215,
    gamepad_right_thumbstick_down = 216,
    gamepad_right_thumbstick_right = 217,
    gamepad_right_thumbstick_left = 218,
};

pub const StandardUICommandKind = enum(i32) {
    none = 0,
    cut = 1,
    copy = 2,
    paste = 3,
    select_all = 4,
    delete = 5,
    share = 6,
    save = 7,
    open = 8,
    close = 9,
    pause = 10,
    play = 11,
    stop = 12,
    forward = 13,
    backward = 14,
    undo = 15,
    redo = 16,
};

pub const FillRule = enum(i32) {
    even_odd = 0,
    nonzero = 1,
};

pub const PenLineCap = enum(i32) {
    flat = 0,
    square = 1,
    round = 2,
    triangle = 3,
};

pub const PenLineJoin = enum(i32) {
    miter = 0,
    bevel = 1,
    round = 2,
};

pub fn descriptor(index: usize) desc.Descriptor {
    return switch (index) {
        0 => .{ .name = "AnimatedIcon", .target_type = "AnimatedIcon", .prop_count = 7, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        1 => .{ .name = "AnnotatedScrollBar", .target_type = "AnnotatedScrollBar", .prop_count = 13, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        2 => .{ .name = "AppBarButton", .target_type = "AppBarButton", .prop_count = 22, .children = .single_content, .child_slots = &.{ "content", "flyout", "icon", }, .items_prop_slot = null, .default_style_key = "DefaultAppBarButtonStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        3 => .{ .name = "AppBarSeparator", .target_type = "AppBarSeparator", .prop_count = 11, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = "DefaultAppBarSeparatorStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        4 => .{ .name = "ToggleButton", .target_type = "ToggleButton", .prop_count = 18, .children = .named_slots, .child_slots = &.{ "content", }, .items_prop_slot = null, .default_style_key = "DefaultToggleButtonStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        5 => .{ .name = "AppBarToggleButton", .target_type = "AppBarToggleButton", .prop_count = 24, .children = .named_slots, .child_slots = &.{ "content", }, .items_prop_slot = null, .default_style_key = "DefaultAppBarToggleButtonStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        6 => .{ .name = "AutoSuggestBox", .target_type = "AutoSuggestBox", .prop_count = 29, .children = .items_host, .child_slots = &.{}, .items_prop_slot = 12, .default_style_key = "DefaultAutoSuggestBoxStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        7 => .{ .name = "BitmapIcon", .target_type = "BitmapIcon", .prop_count = 6, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        8 => .{ .name = "BitmapIconSource", .target_type = "BitmapIconSource", .prop_count = 2, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        9 => .{ .name = "Border", .target_type = "Border", .prop_count = 6, .children = .single_content, .child_slots = &.{ "child", }, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = false, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        10 => .{ .name = "BreadcrumbBar", .target_type = "BreadcrumbBar", .prop_count = 11, .children = .none, .child_slots = &.{}, .items_prop_slot = 0, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        11 => .{ .name = "CalendarDatePicker", .target_type = "CalendarDatePicker", .prop_count = 27, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        12 => .{ .name = "CalendarView", .target_type = "CalendarView", .prop_count = 82, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = "DefaultCalendarViewStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        13 => .{ .name = "Canvas", .target_type = "Canvas", .prop_count = 6, .children = .panel, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        14 => .{ .name = "ColorPicker", .target_type = "ColorPicker", .prop_count = 29, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = "DefaultColorPickerStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        15 => .{ .name = "ComboBox", .target_type = "ComboBox", .prop_count = 30, .children = .items_host, .child_slots = &.{}, .items_prop_slot = 0, .default_style_key = "DefaultComboBoxStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        16 => .{ .name = "CommandBar", .target_type = "CommandBar", .prop_count = 21, .children = .native_items, .child_slots = &.{}, .items_prop_slot = 3, .default_style_key = "DefaultCommandBarStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        17 => .{ .name = "CommandBarFlyout", .target_type = "CommandBarFlyout", .prop_count = 9, .children = .native_items, .child_slots = &.{}, .items_prop_slot = 1, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        18 => .{ .name = "ContentDialog", .target_type = "ContentDialog", .prop_count = 31, .children = .single_content, .child_slots = &.{ "content", }, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        19 => .{ .name = "ContentPresenter", .target_type = "ContentPresenter", .prop_count = 31, .children = .single_content, .child_slots = &.{ "content", }, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        20 => .{ .name = "DatePicker", .target_type = "DatePicker", .prop_count = 24, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        21 => .{ .name = "DropDownButton", .target_type = "DropDownButton", .prop_count = 16, .children = .named_slots, .child_slots = &.{ "content", "flyout", }, .items_prop_slot = null, .default_style_key = "DefaultDropDownButtonStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        22 => .{ .name = "Expander", .target_type = "Expander", .prop_count = 17, .children = .named_slots, .child_slots = &.{ "header", "content", }, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        23 => .{ .name = "FlipView", .target_type = "FlipView", .prop_count = 20, .children = .items_host, .child_slots = &.{}, .items_prop_slot = 1, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        24 => .{ .name = "Flyout", .target_type = "Flyout", .prop_count = 12, .children = .single_content, .child_slots = &.{ "content", }, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        25 => .{ .name = "FontIcon", .target_type = "FontIcon", .prop_count = 9, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = false, .corner_radius = false, .border_thickness = false, .selection_highlight = false } },
        26 => .{ .name = "FontIconSource", .target_type = "FontIconSource", .prop_count = 7, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        27 => .{ .name = "Frame", .target_type = "Frame", .prop_count = 16, .children = .single_content, .child_slots = &.{ "content", }, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        28 => .{ .name = "Grid", .target_type = "Grid", .prop_count = 13, .children = .panel, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        29 => .{ .name = "GridView", .target_type = "GridView", .prop_count = 39, .children = .items_host, .child_slots = &.{}, .items_prop_slot = 1, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        30 => .{ .name = "GridViewPanel", .target_type = "GridView", .prop_count = 39, .children = .panel, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        31 => .{ .name = "HyperlinkButton", .target_type = "HyperlinkButton", .prop_count = 17, .children = .named_slots, .child_slots = &.{ "content", }, .items_prop_slot = null, .default_style_key = "DefaultHyperlinkButtonStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        32 => .{ .name = "ImageIcon", .target_type = "ImageIcon", .prop_count = 5, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        33 => .{ .name = "ImageIconSource", .target_type = "ImageIconSource", .prop_count = 1, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        34 => .{ .name = "InfoBadge", .target_type = "InfoBadge", .prop_count = 11, .children = .single_content, .child_slots = &.{ "content", }, .items_prop_slot = null, .default_style_key = "DefaultInfoBadgeStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        35 => .{ .name = "InfoBar", .target_type = "InfoBar", .prop_count = 21, .children = .named_slots, .child_slots = &.{ "content", "action_button", "icon_source", }, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        36 => .{ .name = "ItemsRepeater", .target_type = "ItemsRepeater", .prop_count = 10, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        37 => .{ .name = "ItemsView", .target_type = "ItemsView", .prop_count = 16, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        38 => .{ .name = "MapControl", .target_type = "MapControl", .prop_count = 14, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        39 => .{ .name = "MapElementsLayer", .target_type = "MapElementsLayer", .prop_count = 1, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        40 => .{ .name = "MapIcon", .target_type = "MapIcon", .prop_count = 1, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        41 => .{ .name = "MediaPlayerElement", .target_type = "MediaPlayerElement", .prop_count = 16, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        42 => .{ .name = "MenuBar", .target_type = "MenuBar", .prop_count = 9, .children = .native_items, .child_slots = &.{}, .items_prop_slot = 0, .default_style_key = "DefaultMenuBarStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        43 => .{ .name = "MenuBarItem", .target_type = "MenuBarItem", .prop_count = 10, .children = .native_items, .child_slots = &.{}, .items_prop_slot = 1, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        44 => .{ .name = "MenuFlyout", .target_type = "MenuFlyout", .prop_count = 9, .children = .native_items, .child_slots = &.{}, .items_prop_slot = 0, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        45 => .{ .name = "MenuFlyoutItem", .target_type = "MenuFlyoutItem", .prop_count = 14, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        46 => .{ .name = "MenuFlyoutSeparator", .target_type = "MenuFlyoutSeparator", .prop_count = 9, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        47 => .{ .name = "MenuFlyoutSubItem", .target_type = "MenuFlyoutSubItem", .prop_count = 11, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        48 => .{ .name = "NavigationView", .target_type = "NavigationView", .prop_count = 39, .children = .named_slots, .child_slots = &.{ "content", "pane_footer", "header", "pane_header", "pane_custom_content", "auto_suggest_box", "content_overlay", }, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        49 => .{ .name = "NavigationViewItem", .target_type = "NavigationViewItem", .prop_count = 21, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        50 => .{ .name = "NavigationViewItemHeader", .target_type = "NavigationViewItemHeader", .prop_count = 14, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = false, .corner_radius = false, .border_thickness = false, .selection_highlight = false } },
        51 => .{ .name = "NumberBox", .target_type = "NumberBox", .prop_count = 28, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        52 => .{ .name = "PasswordBox", .target_type = "PasswordBox", .prop_count = 23, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = "DefaultPasswordBoxStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        53 => .{ .name = "PathIcon", .target_type = "PathIcon", .prop_count = 5, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        54 => .{ .name = "PersonPicture", .target_type = "PersonPicture", .prop_count = 19, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        55 => .{ .name = "PipsPager", .target_type = "PipsPager", .prop_count = 20, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        56 => .{ .name = "Pivot", .target_type = "Pivot", .prop_count = 28, .children = .native_items, .child_slots = &.{}, .items_prop_slot = 3, .default_style_key = "DefaultPivotStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        57 => .{ .name = "Popup", .target_type = "Popup", .prop_count = 14, .children = .single_content, .child_slots = &.{ "child", }, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        58 => .{ .name = "RepeatButton", .target_type = "RepeatButton", .prop_count = 18, .children = .named_slots, .child_slots = &.{ "content", }, .items_prop_slot = null, .default_style_key = "DefaultRepeatButtonStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        59 => .{ .name = "ScrollBar", .target_type = "ScrollBar", .prop_count = 13, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        60 => .{ .name = "ProgressBar", .target_type = "ProgressBar", .prop_count = 13, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = "DefaultProgressBarStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        61 => .{ .name = "ProgressRing", .target_type = "ProgressRing", .prop_count = 9, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        62 => .{ .name = "RadioButtons", .target_type = "RadioButtons", .prop_count = 16, .children = .items_host, .child_slots = &.{}, .items_prop_slot = 0, .default_style_key = "DefaultRadioButtonsStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        63 => .{ .name = "RadioMenuFlyoutItem", .target_type = "RadioMenuFlyoutItem", .prop_count = 16, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        64 => .{ .name = "RatingControl", .target_type = "RatingControl", .prop_count = 17, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        65 => .{ .name = "RelativePanel", .target_type = "RelativePanel", .prop_count = 11, .children = .panel, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        66 => .{ .name = "RichEditBox", .target_type = "RichEditBox", .prop_count = 32, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = "DefaultRichEditBoxStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        67 => .{ .name = "RichTextBlock", .target_type = "RichTextBlock", .prop_count = 30, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = true } },
        68 => .{ .name = "RichTextBlockOverflow", .target_type = "RichTextBlockOverflow", .prop_count = 7, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        69 => .{ .name = "ScrollView", .target_type = "ScrollView", .prop_count = 25, .children = .single_content, .child_slots = &.{ "content", }, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        70 => .{ .name = "SelectorBar", .target_type = "SelectorBar", .prop_count = 10, .children = .native_items, .child_slots = &.{}, .items_prop_slot = 0, .default_style_key = "DefaultSelectorBarStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        71 => .{ .name = "SelectorBarItem", .target_type = "SelectorBarItem", .prop_count = 13, .children = .named_slots, .child_slots = &.{ "icon", }, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = false, .corner_radius = false, .border_thickness = false, .selection_highlight = false } },
        72 => .{ .name = "SemanticZoom", .target_type = "SemanticZoom", .prop_count = 14, .children = .named_slots, .child_slots = &.{ "zoomed_in_view", "zoomed_out_view", }, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        73 => .{ .name = "SplitButton", .target_type = "SplitButton", .prop_count = 16, .children = .named_slots, .child_slots = &.{ "content", "flyout", }, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        74 => .{ .name = "SplitMenuFlyoutItem", .target_type = "SplitMenuFlyoutItem", .prop_count = 16, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        75 => .{ .name = "SplitView", .target_type = "SplitView", .prop_count = 15, .children = .named_slots, .child_slots = &.{ "pane", "content", }, .items_prop_slot = null, .default_style_key = "DefaultSplitViewStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = false, .corner_radius = false, .border_thickness = false, .selection_highlight = false } },
        76 => .{ .name = "StackPanel", .target_type = "StackPanel", .prop_count = 9, .children = .panel, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = false, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        77 => .{ .name = "SwipeControl", .target_type = "SwipeControl", .prop_count = 17, .children = .single_content, .child_slots = &.{ "content", }, .items_prop_slot = null, .default_style_key = "DefaultSwipeControlStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        78 => .{ .name = "SwipeItem", .target_type = "SwipeItem", .prop_count = 7, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        79 => .{ .name = "SwipeItems", .target_type = "SwipeItems", .prop_count = 1, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        80 => .{ .name = "SymbolIcon", .target_type = "SymbolIcon", .prop_count = 5, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        81 => .{ .name = "SystemBackdropElement", .target_type = "SystemBackdropElement", .prop_count = 6, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        82 => .{ .name = "TabView", .target_type = "TabView", .prop_count = 27, .children = .native_items, .child_slots = &.{}, .items_prop_slot = 7, .default_style_key = "DefaultTabViewStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        83 => .{ .name = "TeachingTip", .target_type = "TeachingTip", .prop_count = 32, .children = .named_slots, .child_slots = &.{ "content", "hero_content", }, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        84 => .{ .name = "TimePicker", .target_type = "TimePicker", .prop_count = 16, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        85 => .{ .name = "TitleBar", .target_type = "TitleBar", .prop_count = 16, .children = .named_slots, .child_slots = &.{ "content", "left_header", "right_header", "icon_source", }, .items_prop_slot = null, .default_style_key = "DefaultTitleBarStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        86 => .{ .name = "ToggleMenuFlyoutItem", .target_type = "ToggleMenuFlyoutItem", .prop_count = 15, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        87 => .{ .name = "ToggleSplitButton", .target_type = "ToggleSplitButton", .prop_count = 16, .children = .named_slots, .child_slots = &.{ "content", "flyout", }, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        88 => .{ .name = "ToolTip", .target_type = "ToolTip", .prop_count = 19, .children = .single_content, .child_slots = &.{ "content", }, .items_prop_slot = null, .default_style_key = "DefaultToolTipStyle", .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        89 => .{ .name = "TreeView", .target_type = "TreeView", .prop_count = 19, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        90 => .{ .name = "VariableSizedWrapGrid", .target_type = "VariableSizedWrapGrid", .prop_count = 12, .children = .panel, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        91 => .{ .name = "Viewbox", .target_type = "Viewbox", .prop_count = 6, .children = .single_content, .child_slots = &.{ "child", }, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        92 => .{ .name = "WebView2", .target_type = "WebView2", .prop_count = 8, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        93 => .{ .name = "KeyboardAccelerator", .target_type = "KeyboardAccelerator", .prop_count = 4, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        94 => .{ .name = "XamlUICommand", .target_type = "XamlUICommand", .prop_count = 5, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        95 => .{ .name = "StandardUICommand", .target_type = "StandardUICommand", .prop_count = 5, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        96 => .{ .name = "AcrylicBrush", .target_type = "AcrylicBrush", .prop_count = 6, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = false, .stroke = false, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        97 => .{ .name = "GeometryGroup", .target_type = "GeometryGroup", .prop_count = 3, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = true, .stroke = true, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        98 => .{ .name = "Ellipse", .target_type = "Ellipse", .prop_count = 13, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = true, .stroke = true, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        99 => .{ .name = "Line", .target_type = "Line", .prop_count = 17, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = true, .stroke = true, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        100 => .{ .name = "Path", .target_type = "Path", .prop_count = 14, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = true, .stroke = true, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        101 => .{ .name = "Polygon", .target_type = "Polygon", .prop_count = 15, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = true, .stroke = true, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        102 => .{ .name = "Polyline", .target_type = "Polyline", .prop_count = 15, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = true, .stroke = true, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        103 => .{ .name = "Rectangle", .target_type = "Rectangle", .prop_count = 15, .children = .none, .child_slots = &.{}, .items_prop_slot = null, .default_style_key = null, .style_dps = .{ .fill = true, .stroke = true, .foreground = true, .padding = true, .corner_radius = true, .border_thickness = true, .selection_highlight = false } },
        else => .{ .name = "", .target_type = "", .prop_count = 0, .children = .none },
    };
}

/// Virtualization strategy for a generated descriptor, or null.
/// Hand-written assembler in adapter.zig interprets this DATA (docs/19 §2.5).
pub fn virtualization(index: usize) ?desc.VirtualizationSpec {
    return switch (index) {
        36 => .{ .root_kind = .border, .layout = .stack, .orientation = 0, .spacing = 8, .layout_guard = false, .factory_before_items = true },
        37 => .{ .root_kind = .item_container, .layout = .stack, .orientation = 0, .spacing = 8, .layout_guard = true, .factory_before_items = true },
        else => null,
    };
}

pub fn create(allocator: std.mem.Allocator, index: usize) !*anyopaque {
    return switch (index) {
        0 => try activateComposable(allocator, gen.class_id_AnimatedIcon, &gen.IID_IAnimatedIconFactory, gen.IAnimatedIconFactory_Vtbl),
        1 => try activateComposable(allocator, gen.class_id_AnnotatedScrollBar, &gen.IID_IAnnotatedScrollBarFactory, gen.IAnnotatedScrollBarFactory_Vtbl),
        2 => try activateComposable(allocator, gen.class_id_AppBarButton, &gen.IID_IAppBarButtonFactory, gen.IAppBarButtonFactory_Vtbl),
        3 => try activateComposable(allocator, gen.class_id_AppBarSeparator, &gen.IID_IAppBarSeparatorFactory, gen.IAppBarSeparatorFactory_Vtbl),
        4 => try activateComposable(allocator, gen.class_id_ToggleButton, &gen.IID_IToggleButtonFactory, gen.IToggleButtonFactory_Vtbl),
        5 => try activateComposable(allocator, gen.class_id_AppBarToggleButton, &gen.IID_IAppBarToggleButtonFactory, gen.IAppBarToggleButtonFactory_Vtbl),
        6 => try activateInstance(allocator, gen.class_id_AutoSuggestBox),
        7 => try activateComposable(allocator, gen.class_id_BitmapIcon, &gen.IID_IBitmapIconFactory, gen.IBitmapIconFactory_Vtbl),
        8 => try activateComposable(allocator, gen.class_id_BitmapIconSource, &gen.IID_IBitmapIconSourceFactory, gen.IBitmapIconSourceFactory_Vtbl),
        9 => try activateInstance(allocator, gen.class_id_Border),
        10 => try activateComposable(allocator, gen.class_id_BreadcrumbBar, &gen.IID_IBreadcrumbBarFactory, gen.IBreadcrumbBarFactory_Vtbl),
        11 => try activateComposable(allocator, gen.class_id_CalendarDatePicker, &gen.IID_ICalendarDatePickerFactory, gen.ICalendarDatePickerFactory_Vtbl),
        12 => try activateComposable(allocator, gen.class_id_CalendarView, &gen.IID_ICalendarViewFactory, gen.ICalendarViewFactory_Vtbl),
        13 => try activateComposable(allocator, gen.class_id_Canvas, &gen.IID_ICanvasFactory, gen.ICanvasFactory_Vtbl),
        14 => try activateComposable(allocator, gen.class_id_ColorPicker, &gen.IID_IColorPickerFactory, gen.IColorPickerFactory_Vtbl),
        15 => try activateComposable(allocator, gen.class_id_ComboBox, &gen.IID_IComboBoxFactory, gen.IComboBoxFactory_Vtbl),
        16 => try activateComposable(allocator, gen.class_id_CommandBar, &gen.IID_ICommandBarFactory, gen.ICommandBarFactory_Vtbl),
        17 => try activateComposable(allocator, gen.class_id_CommandBarFlyout, &gen.IID_ICommandBarFlyoutFactory, gen.ICommandBarFlyoutFactory_Vtbl),
        18 => try activateComposable(allocator, gen.class_id_ContentDialog, &gen.IID_IContentDialogFactory, gen.IContentDialogFactory_Vtbl),
        19 => try activateComposable(allocator, gen.class_id_ContentPresenter, &gen.IID_IContentPresenterFactory, gen.IContentPresenterFactory_Vtbl),
        20 => try activateComposable(allocator, gen.class_id_DatePicker, &gen.IID_IDatePickerFactory, gen.IDatePickerFactory_Vtbl),
        21 => try activateComposable(allocator, gen.class_id_DropDownButton, &gen.IID_IDropDownButtonFactory, gen.IDropDownButtonFactory_Vtbl),
        22 => try activateComposable(allocator, gen.class_id_Expander, &gen.IID_IExpanderFactory, gen.IExpanderFactory_Vtbl),
        23 => try activateComposable(allocator, gen.class_id_FlipView, &gen.IID_IFlipViewFactory, gen.IFlipViewFactory_Vtbl),
        24 => try activateComposable(allocator, gen.class_id_Flyout, &gen.IID_IFlyoutFactory, gen.IFlyoutFactory_Vtbl),
        25 => try activateComposable(allocator, gen.class_id_FontIcon, &gen.IID_IFontIconFactory, gen.IFontIconFactory_Vtbl),
        26 => try activateComposable(allocator, gen.class_id_FontIconSource, &gen.IID_IFontIconSourceFactory, gen.IFontIconSourceFactory_Vtbl),
        27 => try activateComposable(allocator, gen.class_id_Frame, &gen.IID_IFrameFactory, gen.IFrameFactory_Vtbl),
        28 => try activateComposable(allocator, gen.class_id_Grid, &gen.IID_IGridFactory, gen.IGridFactory_Vtbl),
        29 => try activateComposable(allocator, gen.class_id_GridView, &gen.IID_IGridViewFactory, gen.IGridViewFactory_Vtbl),
        30 => try activateComposable(allocator, gen.class_id_GridView, &gen.IID_IGridViewFactory, gen.IGridViewFactory_Vtbl),
        31 => try activateComposable(allocator, gen.class_id_HyperlinkButton, &gen.IID_IHyperlinkButtonFactory, gen.IHyperlinkButtonFactory_Vtbl),
        32 => try activateComposable(allocator, gen.class_id_ImageIcon, &gen.IID_IImageIconFactory, gen.IImageIconFactory_Vtbl),
        33 => try activateComposable(allocator, gen.class_id_ImageIconSource, &gen.IID_IImageIconSourceFactory, gen.IImageIconSourceFactory_Vtbl),
        34 => try activateComposable(allocator, gen.class_id_InfoBadge, &gen.IID_IInfoBadgeFactory, gen.IInfoBadgeFactory_Vtbl),
        35 => try activateComposable(allocator, gen.class_id_InfoBar, &gen.IID_IInfoBarFactory, gen.IInfoBarFactory_Vtbl),
        36 => try activateComposable(allocator, gen.class_id_ItemsRepeater, &gen.IID_IItemsRepeaterFactory, gen.IItemsRepeaterFactory_Vtbl),
        37 => try activateComposable(allocator, gen.class_id_ItemsView, &gen.IID_IItemsViewFactory, gen.IItemsViewFactory_Vtbl),
        38 => try activateComposable(allocator, gen.class_id_MapControl, &gen.IID_IMapControlFactory, gen.IMapControlFactory_Vtbl),
        39 => try activateComposable(allocator, gen.class_id_MapElementsLayer, &gen.IID_IMapElementsLayerFactory, gen.IMapElementsLayerFactory_Vtbl),
        40 => try activateComposable(allocator, gen.class_id_MapIcon, &gen.IID_IMapIconFactory, gen.IMapIconFactory_Vtbl),
        41 => try activateComposable(allocator, gen.class_id_MediaPlayerElement, &gen.IID_IMediaPlayerElementFactory, gen.IMediaPlayerElementFactory_Vtbl),
        42 => try activateComposable(allocator, gen.class_id_MenuBar, &gen.IID_IMenuBarFactory, gen.IMenuBarFactory_Vtbl),
        43 => try activateComposable(allocator, gen.class_id_MenuBarItem, &gen.IID_IMenuBarItemFactory, gen.IMenuBarItemFactory_Vtbl),
        44 => try activateComposable(allocator, gen.class_id_MenuFlyout, &gen.IID_IMenuFlyoutFactory, gen.IMenuFlyoutFactory_Vtbl),
        45 => try activateComposable(allocator, gen.class_id_MenuFlyoutItem, &gen.IID_IMenuFlyoutItemFactory, gen.IMenuFlyoutItemFactory_Vtbl),
        46 => try activateComposable(allocator, gen.class_id_MenuFlyoutSeparator, &gen.IID_IMenuFlyoutSeparatorFactory, gen.IMenuFlyoutSeparatorFactory_Vtbl),
        47 => try activateInstance(allocator, gen.class_id_MenuFlyoutSubItem),
        48 => try activateComposable(allocator, gen.class_id_NavigationView, &gen.IID_INavigationViewFactory, gen.INavigationViewFactory_Vtbl),
        49 => try activateComposable(allocator, gen.class_id_NavigationViewItem, &gen.IID_INavigationViewItemFactory, gen.INavigationViewItemFactory_Vtbl),
        50 => try activateComposable(allocator, gen.class_id_NavigationViewItemHeader, &gen.IID_INavigationViewItemHeaderFactory, gen.INavigationViewItemHeaderFactory_Vtbl),
        51 => try activateComposable(allocator, gen.class_id_NumberBox, &gen.IID_INumberBoxFactory, gen.INumberBoxFactory_Vtbl),
        52 => try activateInstance(allocator, gen.class_id_PasswordBox),
        53 => try activateComposable(allocator, gen.class_id_PathIcon, &gen.IID_IPathIconFactory, gen.IPathIconFactory_Vtbl),
        54 => try activateComposable(allocator, gen.class_id_PersonPicture, &gen.IID_IPersonPictureFactory, gen.IPersonPictureFactory_Vtbl),
        55 => try activateComposable(allocator, gen.class_id_PipsPager, &gen.IID_IPipsPagerFactory, gen.IPipsPagerFactory_Vtbl),
        56 => try activateComposable(allocator, gen.class_id_Pivot, &gen.IID_IPivotFactory, gen.IPivotFactory_Vtbl),
        57 => try activateInstance(allocator, gen.class_id_Popup),
        58 => try activateInstance(allocator, gen.class_id_RepeatButton),
        59 => try activateInstance(allocator, gen.class_id_ScrollBar),
        60 => try activateComposable(allocator, gen.class_id_ProgressBar, &gen.IID_IProgressBarFactory, gen.IProgressBarFactory_Vtbl),
        61 => try activateComposable(allocator, gen.class_id_ProgressRing, &gen.IID_IProgressRingFactory, gen.IProgressRingFactory_Vtbl),
        62 => try activateComposable(allocator, gen.class_id_RadioButtons, &gen.IID_IRadioButtonsFactory, gen.IRadioButtonsFactory_Vtbl),
        63 => try activateComposable(allocator, gen.class_id_RadioMenuFlyoutItem, &gen.IID_IRadioMenuFlyoutItemFactory, gen.IRadioMenuFlyoutItemFactory_Vtbl),
        64 => try activateComposable(allocator, gen.class_id_RatingControl, &gen.IID_IRatingControlFactory, gen.IRatingControlFactory_Vtbl),
        65 => try activateComposable(allocator, gen.class_id_RelativePanel, &gen.IID_IRelativePanelFactory, gen.IRelativePanelFactory_Vtbl),
        66 => try activateComposable(allocator, gen.class_id_RichEditBox, &gen.IID_IRichEditBoxFactory, gen.IRichEditBoxFactory_Vtbl),
        67 => try activateInstance(allocator, gen.class_id_RichTextBlock),
        68 => try activateInstance(allocator, gen.class_id_RichTextBlockOverflow),
        69 => try activateComposable(allocator, gen.class_id_ScrollView, &gen.IID_IScrollViewFactory, gen.IScrollViewFactory_Vtbl),
        70 => try activateComposable(allocator, gen.class_id_SelectorBar, &gen.IID_ISelectorBarFactory, gen.ISelectorBarFactory_Vtbl),
        71 => try activateComposable(allocator, gen.class_id_SelectorBarItem, &gen.IID_ISelectorBarItemFactory, gen.ISelectorBarItemFactory_Vtbl),
        72 => try activateInstance(allocator, gen.class_id_SemanticZoom),
        73 => try activateComposable(allocator, gen.class_id_SplitButton, &gen.IID_ISplitButtonFactory, gen.ISplitButtonFactory_Vtbl),
        74 => try activateComposable(allocator, gen.class_id_SplitMenuFlyoutItem, &gen.IID_ISplitMenuFlyoutItemFactory, gen.ISplitMenuFlyoutItemFactory_Vtbl),
        75 => try activateComposable(allocator, gen.class_id_SplitView, &gen.IID_ISplitViewFactory, gen.ISplitViewFactory_Vtbl),
        76 => try activateInstance(allocator, gen.class_id_StackPanel),
        77 => try activateComposable(allocator, gen.class_id_SwipeControl, &gen.IID_ISwipeControlFactory, gen.ISwipeControlFactory_Vtbl),
        78 => try activateComposable(allocator, gen.class_id_SwipeItem, &gen.IID_ISwipeItemFactory, gen.ISwipeItemFactory_Vtbl),
        79 => try activateComposable(allocator, gen.class_id_SwipeItems, &gen.IID_ISwipeItemsFactory, gen.ISwipeItemsFactory_Vtbl),
        80 => try activateInstance(allocator, gen.class_id_SymbolIcon),
        81 => try activateComposable(allocator, gen.class_id_SystemBackdropElement, &gen.IID_ISystemBackdropElementFactory, gen.ISystemBackdropElementFactory_Vtbl),
        82 => try activateComposable(allocator, gen.class_id_TabView, &gen.IID_ITabViewFactory, gen.ITabViewFactory_Vtbl),
        83 => try activateComposable(allocator, gen.class_id_TeachingTip, &gen.IID_ITeachingTipFactory, gen.ITeachingTipFactory_Vtbl),
        84 => try activateComposable(allocator, gen.class_id_TimePicker, &gen.IID_ITimePickerFactory, gen.ITimePickerFactory_Vtbl),
        85 => try activateComposable(allocator, gen.class_id_TitleBar, &gen.IID_ITitleBarFactory, gen.ITitleBarFactory_Vtbl),
        86 => try activateComposable(allocator, gen.class_id_ToggleMenuFlyoutItem, &gen.IID_IToggleMenuFlyoutItemFactory, gen.IToggleMenuFlyoutItemFactory_Vtbl),
        87 => try activateComposable(allocator, gen.class_id_ToggleSplitButton, &gen.IID_IToggleSplitButtonFactory, gen.IToggleSplitButtonFactory_Vtbl),
        88 => try activateComposable(allocator, gen.class_id_ToolTip, &gen.IID_IToolTipFactory, gen.IToolTipFactory_Vtbl),
        89 => try activateComposable(allocator, gen.class_id_TreeView, &gen.IID_ITreeViewFactory, gen.ITreeViewFactory_Vtbl),
        90 => try activateInstance(allocator, gen.class_id_VariableSizedWrapGrid),
        91 => try activateInstance(allocator, gen.class_id_Viewbox),
        92 => try activateComposable(allocator, gen.class_id_WebView2, &gen.IID_IWebView2Factory, gen.IWebView2Factory_Vtbl),
        93 => try activateComposable(allocator, gen.class_id_KeyboardAccelerator, &gen.IID_IKeyboardAcceleratorFactory, gen.IKeyboardAcceleratorFactory_Vtbl),
        94 => try activateComposable(allocator, gen.class_id_XamlUICommand, &gen.IID_IXamlUICommandFactory, gen.IXamlUICommandFactory_Vtbl),
        95 => try activateComposable(allocator, gen.class_id_StandardUICommand, &gen.IID_IStandardUICommandFactory, gen.IStandardUICommandFactory_Vtbl),
        96 => try activateComposable(allocator, gen.class_id_AcrylicBrush, &gen.IID_IAcrylicBrushFactory, gen.IAcrylicBrushFactory_Vtbl),
        97 => try activateInstance(allocator, gen.class_id_GeometryGroup),
        98 => try activateInstance(allocator, gen.class_id_Ellipse),
        99 => try activateInstance(allocator, gen.class_id_Line),
        100 => try activateComposable(allocator, gen.class_id_Path, &gen.IID_IPathFactory, gen.IPathFactory_Vtbl),
        101 => try activateInstance(allocator, gen.class_id_Polygon),
        102 => try activateInstance(allocator, gen.class_id_Polyline),
        103 => try activateInstance(allocator, gen.class_id_Rectangle),
        else => error.UnknownGeneratedControl,
    };
}

pub fn setProp(obj: *anyopaque, allocator: std.mem.Allocator, index: usize, slot: usize, value: Value) !void {
    switch (index) {
        0 => {
            switch (slot) {
                2 => try putOn(obj, &gen.IID_IAnimatedIcon, gen.IAnimatedIcon_Vtbl, "put_MirroredWhenRightToLeft", value.flag != 0),
                3 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                4 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                5 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        1 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IAnnotatedScrollBar, gen.IAnnotatedScrollBar_Vtbl, "put_SmallChange", value.number),
                4 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                7 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                9 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        2 => {
            switch (slot) {
                0 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IAppBarButton, gen.IAppBarButton_Vtbl, "put_Label", hs.handle);
                },
                1 => try putOn(obj, &gen.IID_IAppBarButton, gen.IAppBarButton_Vtbl, "put_LabelPosition", value.flag),
                2 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IAppBarButton, gen.IAppBarButton_Vtbl, "put_KeyboardAcceleratorTextOverride", hs.handle);
                },
                4 => try putOn(obj, &gen.IID_ICommandBarElement, gen.ICommandBarElement_Vtbl, "put_DynamicOverflowOrder", value.flag),
                5 => try putOn(obj, &gen.IID_ICommandBarElement, gen.ICommandBarElement_Vtbl, "put_IsCompact", value.flag != 0),
                6 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                9 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                10 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                11 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                12 => try putOn(obj, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl, "put_ClickMode", value.flag),
                13 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl, "put_CommandParameter", boxed);
                },
                14 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                15 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                16 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        3 => {
            switch (slot) {
                1 => try putOn(obj, &gen.IID_ICommandBarElement, gen.ICommandBarElement_Vtbl, "put_DynamicOverflowOrder", value.flag),
                2 => try putOn(obj, &gen.IID_ICommandBarElement, gen.ICommandBarElement_Vtbl, "put_IsCompact", value.flag != 0),
                3 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                6 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                7 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                8 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        4 => {
            switch (slot) {
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                8 => try putOn(obj, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl, "put_ClickMode", value.flag),
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl, "put_CommandParameter", boxed);
                },
                10 => try putOn(obj, &gen.IID_IToggleButton, gen.IToggleButton_Vtbl, "put_IsThreeState", value.flag != 0),
                11 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                12 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                13 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        5 => {
            switch (slot) {
                0 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IAppBarToggleButton, gen.IAppBarToggleButton_Vtbl, "put_Label", hs.handle);
                },
                1 => try putOn(obj, &gen.IID_IAppBarToggleButton, gen.IAppBarToggleButton_Vtbl, "put_LabelPosition", value.flag),
                2 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IAppBarToggleButton, gen.IAppBarToggleButton_Vtbl, "put_KeyboardAcceleratorTextOverride", hs.handle);
                },
                6 => try putOn(obj, &gen.IID_ICommandBarElement, gen.ICommandBarElement_Vtbl, "put_DynamicOverflowOrder", value.flag),
                7 => try putOn(obj, &gen.IID_ICommandBarElement, gen.ICommandBarElement_Vtbl, "put_IsCompact", value.flag != 0),
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                11 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                13 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                14 => try putOn(obj, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl, "put_ClickMode", value.flag),
                15 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl, "put_CommandParameter", boxed);
                },
                16 => try putOn(obj, &gen.IID_IToggleButton, gen.IToggleButton_Vtbl, "put_IsThreeState", value.flag != 0),
                17 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                18 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                19 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        6 => {
            switch (slot) {
                0 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IAutoSuggestBox, gen.IAutoSuggestBox_Vtbl, "put_Text", hs.handle);
                },
                1 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IAutoSuggestBox, gen.IAutoSuggestBox_Vtbl, "put_PlaceholderText", hs.handle);
                },
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IAutoSuggestBox, gen.IAutoSuggestBox_Vtbl, "put_Header", boxed);
                },
                3 => try putOn(obj, &gen.IID_IAutoSuggestBox, gen.IAutoSuggestBox_Vtbl, "put_IsSuggestionListOpen", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IAutoSuggestBox, gen.IAutoSuggestBox_Vtbl, "put_UpdateTextOnSelect", value.flag != 0),
                5 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IAutoSuggestBox, gen.IAutoSuggestBox_Vtbl, "put_TextMemberPath", hs.handle);
                },
                6 => try putOn(obj, &gen.IID_IAutoSuggestBox, gen.IAutoSuggestBox_Vtbl, "put_MaxSuggestionListHeight", value.number),
                7 => try putOn(obj, &gen.IID_IAutoSuggestBox, gen.IAutoSuggestBox_Vtbl, "put_AutoMaximizeSuggestionArea", value.flag != 0),
                8 => try putOn(obj, &gen.IID_IAutoSuggestBox, gen.IAutoSuggestBox_Vtbl, "put_LightDismissOverlayMode", value.flag),
                11 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IAutoSuggestBox, gen.IAutoSuggestBox_Vtbl, "put_Description", boxed);
                },
                13 => try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_KeyboardAcceleratorPlacementMode", value.flag),
                14 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                15 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                16 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                17 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_DisplayMemberPath", hs.handle);
                },
                22 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                23 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                24 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        7 => {
            switch (slot) {
                1 => try putOn(obj, &gen.IID_IBitmapIcon, gen.IBitmapIcon_Vtbl, "put_ShowAsMonochrome", value.flag != 0),
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                3 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                4 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        8 => {
            switch (slot) {
                1 => try putOn(obj, &gen.IID_IBitmapIconSource, gen.IBitmapIconSource_Vtbl, "put_ShowAsMonochrome", value.flag != 0),
                else => return error.UnknownGeneratedProperty,
            }
        },
        9 => {
            switch (slot) {
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                3 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                4 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        10 => {
            switch (slot) {
                2 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                3 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                5 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                6 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                7 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        11 => {
            switch (slot) {
                1 => try putOn(obj, &gen.IID_ICalendarDatePicker, gen.ICalendarDatePicker_Vtbl, "put_IsCalendarOpen", value.flag != 0),
                2 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_ICalendarDatePicker, gen.ICalendarDatePicker_Vtbl, "put_DateFormat", hs.handle);
                },
                3 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_ICalendarDatePicker, gen.ICalendarDatePicker_Vtbl, "put_PlaceholderText", hs.handle);
                },
                4 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ICalendarDatePicker, gen.ICalendarDatePicker_Vtbl, "put_Header", boxed);
                },
                7 => try putOn(obj, &gen.IID_ICalendarDatePicker, gen.ICalendarDatePicker_Vtbl, "put_LightDismissOverlayMode", value.flag),
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ICalendarDatePicker, gen.ICalendarDatePicker_Vtbl, "put_Description", boxed);
                },
                11 => try putOn(obj, &gen.IID_ICalendarDatePicker, gen.ICalendarDatePicker_Vtbl, "put_IsTodayHighlighted", value.flag != 0),
                12 => try putOn(obj, &gen.IID_ICalendarDatePicker, gen.ICalendarDatePicker_Vtbl, "put_DisplayMode", value.flag),
                13 => try putOn(obj, &gen.IID_ICalendarDatePicker, gen.ICalendarDatePicker_Vtbl, "put_FirstDayOfWeek", value.flag),
                14 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_ICalendarDatePicker, gen.ICalendarDatePicker_Vtbl, "put_DayOfWeekFormat", hs.handle);
                },
                15 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_ICalendarDatePicker, gen.ICalendarDatePicker_Vtbl, "put_CalendarIdentifier", hs.handle);
                },
                16 => try putOn(obj, &gen.IID_ICalendarDatePicker, gen.ICalendarDatePicker_Vtbl, "put_IsOutOfScopeEnabled", value.flag != 0),
                17 => try putOn(obj, &gen.IID_ICalendarDatePicker, gen.ICalendarDatePicker_Vtbl, "put_IsGroupLabelVisible", value.flag != 0),
                18 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                19 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                20 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                21 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                22 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                23 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        12 => {
            switch (slot) {
                0 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_CalendarIdentifier", hs.handle);
                },
                1 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_DayOfWeekFormat", hs.handle);
                },
                2 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_IsGroupLabelVisible", value.flag != 0),
                3 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_DisplayMode", value.flag),
                4 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_FirstDayOfWeek", value.flag),
                5 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_IsOutOfScopeEnabled", value.flag != 0),
                6 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_IsTodayHighlighted", value.flag != 0),
                7 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_NumberOfWeeksInView", value.flag),
                8 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_SelectionMode", value.flag),
                12 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_DayItemFontSize", value.number),
                13 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_DayItemFontStyle", value.flag),
                14 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_FirstOfMonthLabelFontSize", value.number),
                15 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_FirstOfMonthLabelFontStyle", value.flag),
                16 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_MonthYearItemFontSize", value.number),
                17 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_MonthYearItemFontStyle", value.flag),
                18 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_FirstOfYearDecadeLabelFontSize", value.number),
                19 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_FirstOfYearDecadeLabelFontStyle", value.flag),
                20 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_HorizontalDayItemAlignment", value.flag),
                21 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_VerticalDayItemAlignment", value.flag),
                22 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_HorizontalFirstOfMonthLabelAlignment", value.flag),
                23 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_VerticalFirstOfMonthLabelAlignment", value.flag),
                70 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                71 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                72 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                73 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                74 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                75 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        13 => {
            switch (slot) {
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                3 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                4 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        14 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_IsAlphaEnabled", value.flag != 0),
                1 => try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_IsColorSpectrumVisible", value.flag != 0),
                2 => try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_IsColorPreviewVisible", value.flag != 0),
                3 => try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_IsColorSliderVisible", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_IsAlphaSliderVisible", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_IsMoreButtonVisible", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_IsColorChannelTextInputVisible", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_IsAlphaTextInputVisible", value.flag != 0),
                8 => try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_IsHexInputVisible", value.flag != 0),
                9 => try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_MinHue", value.flag),
                10 => try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_MaxHue", value.flag),
                11 => try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_MinSaturation", value.flag),
                12 => try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_MaxSaturation", value.flag),
                13 => try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_MinValue", value.flag),
                14 => try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_MaxValue", value.flag),
                15 => try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_ColorSpectrumShape", value.flag),
                16 => try putOn(obj, &gen.IID_IColorPicker, gen.IColorPicker_Vtbl, "put_ColorSpectrumComponents", value.flag),
                17 => try putOn(obj, &gen.IID_IColorPicker2, gen.IColorPicker2_Vtbl, "put_Orientation", value.flag),
                20 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                21 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                22 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                23 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                24 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                25 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        15 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IComboBox, gen.IComboBox_Vtbl, "put_IsDropDownOpen", value.flag != 0),
                1 => try putOn(obj, &gen.IID_IComboBox, gen.IComboBox_Vtbl, "put_IsEditable", value.flag != 0),
                2 => try putOn(obj, &gen.IID_IComboBox, gen.IComboBox_Vtbl, "put_IsTextSearchEnabled", value.flag != 0),
                3 => try putOn(obj, &gen.IID_IComboBox, gen.IComboBox_Vtbl, "put_LightDismissOverlayMode", value.flag),
                4 => try putOn(obj, &gen.IID_IComboBox, gen.IComboBox_Vtbl, "put_MaxDropDownHeight", value.number),
                5 => try putOn(obj, &gen.IID_IComboBox, gen.IComboBox_Vtbl, "put_SelectionChangedTrigger", value.flag),
                6 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IComboBox, gen.IComboBox_Vtbl, "put_Text", hs.handle);
                },
                7 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IComboBox, gen.IComboBox_Vtbl, "put_Description", boxed);
                },
                11 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                13 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                14 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_DisplayMemberPath", hs.handle);
                },
                19 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_SelectedValuePath", hs.handle);
                },
                20 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_SelectedValue", boxed);
                },
                21 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_SelectedItem", boxed);
                },
                23 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                24 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                25 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        16 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_ICommandBar, gen.ICommandBar_Vtbl, "put_DefaultLabelPosition", value.flag),
                1 => try putOn(obj, &gen.IID_ICommandBar, gen.ICommandBar_Vtbl, "put_IsDynamicOverflowEnabled", value.flag != 0),
                2 => try putOn(obj, &gen.IID_ICommandBar, gen.ICommandBar_Vtbl, "put_OverflowButtonVisibility", value.flag),
                3 => try putOn(obj, &gen.IID_IAppBar, gen.IAppBar_Vtbl, "put_ClosedDisplayMode", value.flag),
                4 => try putOn(obj, &gen.IID_IAppBar, gen.IAppBar_Vtbl, "put_IsOpen", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IAppBar, gen.IAppBar_Vtbl, "put_IsSticky", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IAppBar, gen.IAppBar_Vtbl, "put_LightDismissOverlayMode", value.flag),
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                11 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                13 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                14 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                15 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                16 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        17 => {
            switch (slot) {
                3 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_ShowMode", value.flag),
                0 => try putOn(obj, &gen.IID_ICommandBarFlyout2, gen.ICommandBarFlyout2_Vtbl, "put_AlwaysExpanded", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_AreOpenCloseAnimationsEnabled", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_LightDismissOverlayMode", value.flag),
                6 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_ShouldConstrainToRootBounds", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_Placement", value.flag),
                else => return error.UnknownGeneratedProperty,
            }
        },
        18 => {
            switch (slot) {
                0 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentDialog, gen.IContentDialog_Vtbl, "put_Title", boxed);
                },
                2 => try putOn(obj, &gen.IID_IContentDialog, gen.IContentDialog_Vtbl, "put_FullSizeDesired", value.flag != 0),
                3 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IContentDialog, gen.IContentDialog_Vtbl, "put_PrimaryButtonText", hs.handle);
                },
                4 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IContentDialog, gen.IContentDialog_Vtbl, "put_SecondaryButtonText", hs.handle);
                },
                5 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IContentDialog, gen.IContentDialog_Vtbl, "put_CloseButtonText", hs.handle);
                },
                9 => try putOn(obj, &gen.IID_IContentDialog, gen.IContentDialog_Vtbl, "put_IsPrimaryButtonEnabled", value.flag != 0),
                10 => try putOn(obj, &gen.IID_IContentDialog, gen.IContentDialog_Vtbl, "put_IsSecondaryButtonEnabled", value.flag != 0),
                14 => try putOn(obj, &gen.IID_IContentDialog, gen.IContentDialog_Vtbl, "put_DefaultButton", value.flag),
                15 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                18 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentDialog, gen.IContentDialog_Vtbl, "put_SecondaryButtonCommandParameter", boxed);
                },
                19 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentDialog, gen.IContentDialog_Vtbl, "put_PrimaryButtonCommandParameter", boxed);
                },
                20 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentDialog, gen.IContentDialog_Vtbl, "put_CloseButtonCommandParameter", boxed);
                },
                21 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                22 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                23 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                24 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                25 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                26 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        19 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl, "put_VerticalContentAlignment", value.flag),
                1 => try putOn(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl, "put_TextWrapping", value.flag),
                2 => try putOn(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl, "put_TextLineBounds", value.flag),
                4 => try putOn(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl, "put_OpticalMarginAlignment", value.flag),
                5 => try putOn(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl, "put_MaxLines", value.flag),
                6 => try putOn(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl, "put_LineStackingStrategy", value.flag),
                7 => try putOn(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl, "put_LineHeight", value.number),
                8 => try putOn(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl, "put_IsTextScaleFactorEnabled", value.flag != 0),
                9 => try putOn(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl, "put_HorizontalContentAlignment", value.flag),
                12 => try putOn(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl, "put_FontStyle", value.flag),
                13 => try putOn(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl, "put_FontStretch", value.flag),
                14 => try putOn(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl, "put_FontSize", value.number),
                20 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl, "put_Content", boxed);
                },
                21 => try putOn(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl, "put_CharacterSpacing", value.flag),
                25 => try putOn(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl, "put_BackgroundSizing", value.flag),
                27 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                28 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                29 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        20 => {
            switch (slot) {
                0 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IDatePicker, gen.IDatePicker_Vtbl, "put_Header", boxed);
                },
                2 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IDatePicker, gen.IDatePicker_Vtbl, "put_CalendarIdentifier", hs.handle);
                },
                4 => try putOn(obj, &gen.IID_IDatePicker, gen.IDatePicker_Vtbl, "put_DayVisible", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IDatePicker, gen.IDatePicker_Vtbl, "put_MonthVisible", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IDatePicker, gen.IDatePicker_Vtbl, "put_YearVisible", value.flag != 0),
                7 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IDatePicker, gen.IDatePicker_Vtbl, "put_DayFormat", hs.handle);
                },
                8 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IDatePicker, gen.IDatePicker_Vtbl, "put_MonthFormat", hs.handle);
                },
                9 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IDatePicker, gen.IDatePicker_Vtbl, "put_YearFormat", hs.handle);
                },
                12 => try putOn(obj, &gen.IID_IDatePicker, gen.IDatePicker_Vtbl, "put_Orientation", value.flag),
                13 => try putOn(obj, &gen.IID_IDatePicker, gen.IDatePicker_Vtbl, "put_LightDismissOverlayMode", value.flag),
                15 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                16 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                17 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                18 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                19 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                20 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        21 => {
            switch (slot) {
                0 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                3 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                6 => try putOn(obj, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl, "put_ClickMode", value.flag),
                7 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl, "put_CommandParameter", boxed);
                },
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                10 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        22 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IExpander, gen.IExpander_Vtbl, "put_IsExpanded", value.flag != 0),
                1 => try putOn(obj, &gen.IID_IExpander, gen.IExpander_Vtbl, "put_ExpandDirection", value.flag),
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                10 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                11 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        23 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IFlipView, gen.IFlipView_Vtbl, "put_UseTouchAnimationsForAllNavigation", value.flag != 0),
                3 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                6 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_DisplayMemberPath", hs.handle);
                },
                10 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_SelectedValuePath", hs.handle);
                },
                11 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_SelectedValue", boxed);
                },
                12 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_SelectedItem", boxed);
                },
                14 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                15 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                16 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        24 => {
            switch (slot) {
                1 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_AllowFocusOnInteraction", value.flag != 0),
                2 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_LightDismissOverlayMode", value.flag),
                3 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_AllowFocusWhenDisabled", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_ShowMode", value.flag),
                5 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_AreOpenCloseAnimationsEnabled", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_ShouldConstrainToRootBounds", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_ElementSoundMode", value.flag),
                9 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_Placement", value.flag),
                else => return error.UnknownGeneratedProperty,
            }
        },
        25 => {
            switch (slot) {
                0 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFontIcon, gen.IFontIcon_Vtbl, "put_Glyph", hs.handle);
                },
                1 => try putOn(obj, &gen.IID_IFontIcon, gen.IFontIcon_Vtbl, "put_FontSize", value.number),
                2 => try putOn(obj, &gen.IID_IFontIcon, gen.IFontIcon_Vtbl, "put_MirroredWhenRightToLeft", value.flag != 0),
                4 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                5 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                6 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        26 => {
            switch (slot) {
                0 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFontIconSource, gen.IFontIconSource_Vtbl, "put_Glyph", hs.handle);
                },
                1 => try putOn(obj, &gen.IID_IFontIconSource, gen.IFontIconSource_Vtbl, "put_FontSize", value.number),
                4 => try putOn(obj, &gen.IID_IFontIconSource, gen.IFontIconSource_Vtbl, "put_FontStyle", value.flag),
                5 => try putOn(obj, &gen.IID_IFontIconSource, gen.IFontIconSource_Vtbl, "put_IsTextScaleFactorEnabled", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IFontIconSource, gen.IFontIconSource_Vtbl, "put_MirroredWhenRightToLeft", value.flag != 0),
                else => return error.UnknownGeneratedProperty,
            }
        },
        27 => {
            switch (slot) {
                1 => try putOn(obj, &gen.IID_IFrame, gen.IFrame_Vtbl, "put_IsNavigationStackEnabled", value.flag != 0),
                2 => try putOn(obj, &gen.IID_IFrame, gen.IFrame_Vtbl, "put_CacheSize", value.flag),
                3 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                8 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                10 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                11 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        28 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IGrid, gen.IGrid_Vtbl, "put_RowSpacing", value.number),
                3 => try putOn(obj, &gen.IID_IGrid, gen.IGrid_Vtbl, "put_ColumnSpacing", value.number),
                6 => try putOn(obj, &gen.IID_IGrid, gen.IGrid_Vtbl, "put_BackgroundSizing", value.flag),
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                10 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                11 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        29 => {
            switch (slot) {
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                8 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                9 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_DisplayMemberPath", hs.handle);
                },
                13 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_DataFetchSize", value.number),
                14 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_IncrementalLoadingThreshold", value.number),
                15 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_IncrementalLoadingTrigger", value.flag),
                16 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_IsMultiSelectCheckBoxEnabled", value.flag != 0),
                17 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_IsSwipeEnabled", value.flag != 0),
                18 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_ReorderMode", value.flag),
                19 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_ShowsScrollingPlaceholders", value.flag != 0),
                20 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_SingleSelectionFollowsFocus", value.flag != 0),
                21 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_Footer", boxed);
                },
                26 => try putOn(obj, &gen.IID_ISemanticZoomInformation, gen.ISemanticZoomInformation_Vtbl, "put_IsActiveView", value.flag != 0),
                27 => try putOn(obj, &gen.IID_ISemanticZoomInformation, gen.ISemanticZoomInformation_Vtbl, "put_IsZoomedInView", value.flag != 0),
                28 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_SelectedValuePath", hs.handle);
                },
                29 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_SelectedValue", boxed);
                },
                30 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_SelectedItem", boxed);
                },
                32 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                33 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                34 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        30 => {
            switch (slot) {
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                8 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                9 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_DisplayMemberPath", hs.handle);
                },
                14 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_DataFetchSize", value.number),
                15 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_IncrementalLoadingThreshold", value.number),
                16 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_IncrementalLoadingTrigger", value.flag),
                17 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_IsMultiSelectCheckBoxEnabled", value.flag != 0),
                18 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_IsSwipeEnabled", value.flag != 0),
                19 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_ReorderMode", value.flag),
                20 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_SelectionMode", value.flag),
                21 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_ShowsScrollingPlaceholders", value.flag != 0),
                22 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_SingleSelectionFollowsFocus", value.flag != 0),
                23 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_Footer", boxed);
                },
                28 => try putOn(obj, &gen.IID_ISemanticZoomInformation, gen.ISemanticZoomInformation_Vtbl, "put_IsActiveView", value.flag != 0),
                29 => try putOn(obj, &gen.IID_ISemanticZoomInformation, gen.ISemanticZoomInformation_Vtbl, "put_IsZoomedInView", value.flag != 0),
                30 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_SelectedValuePath", hs.handle);
                },
                31 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_SelectedValue", boxed);
                },
                32 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_SelectedItem", boxed);
                },
                34 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                35 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                36 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        31 => {
            switch (slot) {
                1 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                4 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                7 => try putOn(obj, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl, "put_ClickMode", value.flag),
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl, "put_CommandParameter", boxed);
                },
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                10 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                11 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        32 => {
            switch (slot) {
                1 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                3 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        33 => {
            switch (slot) {
                else => return error.UnknownGeneratedProperty,
            }
        },
        34 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IInfoBadge, gen.IInfoBadge_Vtbl, "put_Value", value.flag),
                1 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                2 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                3 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                4 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                5 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                6 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        35 => {
            switch (slot) {
                0 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl, "put_Title", hs.handle);
                },
                1 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl, "put_Message", hs.handle);
                },
                2 => try putOn(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl, "put_Severity", value.flag),
                3 => try putOn(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl, "put_IsOpen", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl, "put_IsClosable", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl, "put_IsIconVisible", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                8 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl, "put_Content", boxed);
                },
                10 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl, "put_CloseButtonCommandParameter", boxed);
                },
                13 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                14 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                15 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        36 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IItemsRepeater, gen.IItemsRepeater_Vtbl, "put_HorizontalCacheLength", value.number),
                1 => try putOn(obj, &gen.IID_IItemsRepeater, gen.IItemsRepeater_Vtbl, "put_VerticalCacheLength", value.number),
                5 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                6 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                7 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        37 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IItemsView, gen.IItemsView_Vtbl, "put_IsItemInvokedEnabled", value.flag != 0),
                1 => try putOn(obj, &gen.IID_IItemsView, gen.IItemsView_Vtbl, "put_SelectionMode", value.flag),
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                10 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        38 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IMapControl, gen.IMapControl_Vtbl, "put_ZoomLevel", value.number),
                1 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IMapControl, gen.IMapControl_Vtbl, "put_MapServiceToken", hs.handle);
                },
                3 => try putOn(obj, &gen.IID_IMapControl, gen.IMapControl_Vtbl, "put_InteractiveControlsVisible", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                10 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        39 => {
            switch (slot) {
                else => return error.UnknownGeneratedProperty,
            }
        },
        40 => {
            switch (slot) {
                else => return error.UnknownGeneratedProperty,
            }
        },
        41 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IMediaPlayerElement, gen.IMediaPlayerElement_Vtbl, "put_AreTransportControlsEnabled", value.flag != 0),
                1 => try putOn(obj, &gen.IID_IMediaPlayerElement, gen.IMediaPlayerElement_Vtbl, "put_AutoPlay", value.flag != 0),
                2 => try putOn(obj, &gen.IID_IMediaPlayerElement, gen.IMediaPlayerElement_Vtbl, "put_Stretch", value.flag),
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                10 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        42 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                1 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                2 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                3 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                4 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                5 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        43 => {
            switch (slot) {
                0 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IMenuBarItem, gen.IMenuBarItem_Vtbl, "put_Title", hs.handle);
                },
                1 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                2 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                3 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                4 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                5 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                6 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        44 => {
            switch (slot) {
                1 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_AreOpenCloseAnimationsEnabled", value.flag != 0),
                2 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_LightDismissOverlayMode", value.flag),
                3 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_ShouldConstrainToRootBounds", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_ShowMode", value.flag),
                5 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_Placement", value.flag),
                else => return error.UnknownGeneratedProperty,
            }
        },
        45 => {
            switch (slot) {
                0 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl, "put_Text", hs.handle);
                },
                1 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                2 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                3 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                4 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl, "put_KeyboardAcceleratorTextOverride", hs.handle);
                },
                5 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl, "put_CommandParameter", boxed);
                },
                6 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                7 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                8 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        46 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                1 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                2 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                3 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                4 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                5 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        47 => {
            switch (slot) {
                0 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IMenuFlyoutSubItem, gen.IMenuFlyoutSubItem_Vtbl, "put_Text", hs.handle);
                },
                2 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                3 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                5 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                6 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                7 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        48 => {
            switch (slot) {
                15 => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_AlwaysShowHeader", value.flag != 0),
                16 => try putOn(obj, &gen.IID_IUIElement, gen.IUIElement_Vtbl, "put_IsTabStop", value.flag != 0),
                0 => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_IsPaneOpen", value.flag != 0),
                1 => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_IsSettingsVisible", value.flag != 0),
                2 => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_IsPaneToggleButtonVisible", value.flag != 0),
                3 => try putOn(obj, &gen.IID_INavigationView2, gen.INavigationView2_Vtbl, "put_PaneDisplayMode", value.flag),
                4 => try putOn(obj, &gen.IID_INavigationView2, gen.INavigationView2_Vtbl, "put_IsBackButtonVisible", value.flag),
                5 => try putOn(obj, &gen.IID_INavigationView2, gen.INavigationView2_Vtbl, "put_IsBackEnabled", value.flag != 0),
                6 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_INavigationView2, gen.INavigationView2_Vtbl, "put_PaneTitle", hs.handle);
                },
                7 => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_OpenPaneLength", value.number),
                8 => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_CompactPaneLength", value.number),
                9 => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_CompactModeThresholdWidth", value.number),
                10 => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_ExpandedModeThresholdWidth", value.number),
                11 => try putOn(obj, &gen.IID_INavigationView2, gen.INavigationView2_Vtbl, "put_SelectionFollowsFocus", value.flag),
                17 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                20 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                21 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                22 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                23 => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_IsTitleBarAutoPaddingEnabled", value.flag != 0),
                28 => try putOn(obj, &gen.IID_INavigationView2, gen.INavigationView2_Vtbl, "put_IsPaneVisible", value.flag != 0),
                29 => try putOn(obj, &gen.IID_INavigationView2, gen.INavigationView2_Vtbl, "put_OverflowLabelMode", value.flag),
                30 => try putOn(obj, &gen.IID_INavigationView2, gen.INavigationView2_Vtbl, "put_ShoulderNavigationEnabled", value.flag),
                31 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                32 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                33 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        49 => {
            switch (slot) {
                1 => try putOn(obj, &gen.IID_INavigationViewItem2, gen.INavigationViewItem2_Vtbl, "put_SelectsOnInvoked", value.flag != 0),
                3 => try putOn(obj, &gen.IID_INavigationViewItem2, gen.INavigationViewItem2_Vtbl, "put_IsExpanded", value.flag != 0),
                4 => try putOn(obj, &gen.IID_INavigationViewItem2, gen.INavigationViewItem2_Vtbl, "put_IsChildSelected", value.flag != 0),
                5 => try putOn(obj, &gen.IID_INavigationViewItem2, gen.INavigationViewItem2_Vtbl, "put_HasUnrealizedChildren", value.flag != 0),
                7 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                10 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                11 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                13 => try putOn(obj, &gen.IID_INavigationViewItemBase2, gen.INavigationViewItemBase2_Vtbl, "put_IsSelected", value.flag != 0),
                14 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                15 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                16 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        50 => {
            switch (slot) {
                0 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                3 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                6 => try putOn(obj, &gen.IID_INavigationViewItemBase2, gen.INavigationViewItemBase2_Vtbl, "put_IsSelected", value.flag != 0),
                7 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                9 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        51 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl, "put_Value", value.number),
                1 => try putOn(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl, "put_Minimum", value.number),
                2 => try putOn(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl, "put_Maximum", value.number),
                3 => try putOn(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl, "put_SmallChange", value.number),
                4 => try putOn(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl, "put_LargeChange", value.number),
                5 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl, "put_Text", hs.handle);
                },
                6 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl, "put_Header", boxed);
                },
                7 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl, "put_PlaceholderText", hs.handle);
                },
                8 => try putOn(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl, "put_SpinButtonPlacementMode", value.flag),
                9 => try putOn(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl, "put_ValidationMode", value.flag),
                10 => try putOn(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl, "put_IsWrapEnabled", value.flag != 0),
                11 => try putOn(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl, "put_AcceptsExpression", value.flag != 0),
                12 => try putOn(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl, "put_PreventKeyboardDisplayOnProgrammaticFocus", value.flag != 0),
                13 => try putOn(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl, "put_TextReadingOrder", value.flag),
                14 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl, "put_Description", boxed);
                },
                19 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                20 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                21 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                22 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                23 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                24 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        52 => {
            switch (slot) {
                0 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IPasswordBox, gen.IPasswordBox_Vtbl, "put_Password", hs.handle);
                },
                1 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IPasswordBox, gen.IPasswordBox_Vtbl, "put_PasswordChar", hs.handle);
                },
                2 => try putOn(obj, &gen.IID_IPasswordBox, gen.IPasswordBox_Vtbl, "put_MaxLength", value.flag),
                3 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IPasswordBox, gen.IPasswordBox_Vtbl, "put_Header", boxed);
                },
                4 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IPasswordBox, gen.IPasswordBox_Vtbl, "put_PlaceholderText", hs.handle);
                },
                5 => try putOn(obj, &gen.IID_IPasswordBox, gen.IPasswordBox_Vtbl, "put_IsPasswordRevealButtonEnabled", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IPasswordBox, gen.IPasswordBox_Vtbl, "put_PasswordRevealMode", value.flag),
                7 => try putOn(obj, &gen.IID_IPasswordBox, gen.IPasswordBox_Vtbl, "put_PreventKeyboardDisplayOnProgrammaticFocus", value.flag != 0),
                8 => try putOn(obj, &gen.IID_IPasswordBox, gen.IPasswordBox_Vtbl, "put_TextReadingOrder", value.flag),
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IPasswordBox, gen.IPasswordBox_Vtbl, "put_Description", boxed);
                },
                14 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                15 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                16 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                17 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                18 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                19 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        53 => {
            switch (slot) {
                1 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                3 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        54 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IPersonPicture, gen.IPersonPicture_Vtbl, "put_BadgeNumber", value.flag),
                1 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IPersonPicture, gen.IPersonPicture_Vtbl, "put_BadgeGlyph", hs.handle);
                },
                3 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IPersonPicture, gen.IPersonPicture_Vtbl, "put_BadgeText", hs.handle);
                },
                4 => try putOn(obj, &gen.IID_IPersonPicture, gen.IPersonPicture_Vtbl, "put_IsGroup", value.flag != 0),
                6 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IPersonPicture, gen.IPersonPicture_Vtbl, "put_DisplayName", hs.handle);
                },
                7 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IPersonPicture, gen.IPersonPicture_Vtbl, "put_Initials", hs.handle);
                },
                8 => try putOn(obj, &gen.IID_IPersonPicture, gen.IPersonPicture_Vtbl, "put_PreferSmallImage", value.flag != 0),
                10 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                11 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                13 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                14 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                15 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        55 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IPipsPager, gen.IPipsPager_Vtbl, "put_NumberOfPages", value.flag),
                1 => try putOn(obj, &gen.IID_IPipsPager, gen.IPipsPager_Vtbl, "put_SelectedPageIndex", value.flag),
                2 => try putOn(obj, &gen.IID_IPipsPager, gen.IPipsPager_Vtbl, "put_MaxVisiblePips", value.flag),
                3 => try putOn(obj, &gen.IID_IPipsPager, gen.IPipsPager_Vtbl, "put_Orientation", value.flag),
                4 => try putOn(obj, &gen.IID_IPipsPager, gen.IPipsPager_Vtbl, "put_PreviousButtonVisibility", value.flag),
                5 => try putOn(obj, &gen.IID_IPipsPager, gen.IPipsPager_Vtbl, "put_NextButtonVisibility", value.flag),
                6 => try putOn(obj, &gen.IID_IPipsPager2, gen.IPipsPager2_Vtbl, "put_WrapMode", value.flag),
                11 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                13 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                14 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                15 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                16 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        56 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IPivot, gen.IPivot_Vtbl, "put_SelectedIndex", value.flag),
                1 => try putOn(obj, &gen.IID_IPivot, gen.IPivot_Vtbl, "put_IsLocked", value.flag != 0),
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IPivot, gen.IPivot_Vtbl, "put_Title", boxed);
                },
                16 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                17 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                18 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                19 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_DisplayMemberPath", hs.handle);
                },
                24 => try putOn(obj, &gen.IID_IPivot, gen.IPivot_Vtbl, "put_HeaderFocusVisualPlacement", value.flag),
                25 => try putOn(obj, &gen.IID_IPivot, gen.IPivot_Vtbl, "put_IsHeaderItemsCarouselEnabled", value.flag != 0),
                26 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IPivot, gen.IPivot_Vtbl, "put_RightHeader", boxed);
                },
                27 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IPivot, gen.IPivot_Vtbl, "put_SelectedItem", boxed);
                },
                28 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IPivot, gen.IPivot_Vtbl, "put_LeftHeader", boxed);
                },
                33 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                34 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                35 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        57 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IPopup, gen.IPopup_Vtbl, "put_IsOpen", value.flag != 0),
                1 => try putOn(obj, &gen.IID_IPopup, gen.IPopup_Vtbl, "put_HorizontalOffset", value.number),
                2 => try putOn(obj, &gen.IID_IPopup, gen.IPopup_Vtbl, "put_VerticalOffset", value.number),
                3 => try putOn(obj, &gen.IID_IPopup, gen.IPopup_Vtbl, "put_IsLightDismissEnabled", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IPopup, gen.IPopup_Vtbl, "put_LightDismissOverlayMode", value.flag),
                5 => try putOn(obj, &gen.IID_IPopup, gen.IPopup_Vtbl, "put_ShouldConstrainToRootBounds", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IPopup2, gen.IPopup2_Vtbl, "put_DesiredPlacement", value.flag),
                10 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                11 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                12 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        58 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IRepeatButton, gen.IRepeatButton_Vtbl, "put_Delay", value.flag),
                1 => try putOn(obj, &gen.IID_IRepeatButton, gen.IRepeatButton_Vtbl, "put_Interval", value.flag),
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                8 => try putOn(obj, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl, "put_ClickMode", value.flag),
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IButtonBase, gen.IButtonBase_Vtbl, "put_CommandParameter", boxed);
                },
                10 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                11 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                12 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        59 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IScrollBar, gen.IScrollBar_Vtbl, "put_ViewportSize", value.number),
                1 => try putOn(obj, &gen.IID_IScrollBar, gen.IScrollBar_Vtbl, "put_Orientation", value.flag),
                2 => try putOn(obj, &gen.IID_IScrollBar, gen.IScrollBar_Vtbl, "put_IndicatorMode", value.flag),
                3 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                6 => try putOn(obj, &gen.IID_IRangeBase, gen.IRangeBase_Vtbl, "put_LargeChange", value.number),
                7 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                9 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        60 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IProgressBar, gen.IProgressBar_Vtbl, "put_IsIndeterminate", value.flag != 0),
                1 => try putOn(obj, &gen.IID_IProgressBar, gen.IProgressBar_Vtbl, "put_ShowError", value.flag != 0),
                2 => try putOn(obj, &gen.IID_IProgressBar, gen.IProgressBar_Vtbl, "put_ShowPaused", value.flag != 0),
                3 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                6 => try putOn(obj, &gen.IID_IRangeBase, gen.IRangeBase_Vtbl, "put_LargeChange", value.number),
                7 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                9 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        61 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                1 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                2 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                3 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                4 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                5 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        62 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IRadioButtons, gen.IRadioButtons_Vtbl, "put_SelectedIndex", value.flag),
                1 => try putOn(obj, &gen.IID_IRadioButtons, gen.IRadioButtons_Vtbl, "put_MaxColumns", value.flag),
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IRadioButtons, gen.IRadioButtons_Vtbl, "put_Header", boxed);
                },
                3 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                6 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IRadioButtons, gen.IRadioButtons_Vtbl, "put_SelectedItem", boxed);
                },
                10 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                11 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                12 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        63 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IRadioMenuFlyoutItem, gen.IRadioMenuFlyoutItem_Vtbl, "put_IsChecked", value.flag != 0),
                1 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IRadioMenuFlyoutItem, gen.IRadioMenuFlyoutItem_Vtbl, "put_GroupName", hs.handle);
                },
                2 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                3 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                5 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl, "put_KeyboardAcceleratorTextOverride", hs.handle);
                },
                6 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl, "put_Text", hs.handle);
                },
                7 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl, "put_CommandParameter", boxed);
                },
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                10 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        64 => {
            switch (slot) {
                0 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IRatingControl, gen.IRatingControl_Vtbl, "put_Caption", hs.handle);
                },
                1 => try putOn(obj, &gen.IID_IRatingControl, gen.IRatingControl_Vtbl, "put_InitialSetValue", value.flag),
                2 => try putOn(obj, &gen.IID_IRatingControl, gen.IRatingControl_Vtbl, "put_IsClearEnabled", value.flag != 0),
                3 => try putOn(obj, &gen.IID_IRatingControl, gen.IRatingControl_Vtbl, "put_IsReadOnly", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IRatingControl, gen.IRatingControl_Vtbl, "put_MaxRating", value.flag),
                5 => try putOn(obj, &gen.IID_IRatingControl, gen.IRatingControl_Vtbl, "put_PlaceholderValue", value.number),
                6 => try putOn(obj, &gen.IID_IRatingControl, gen.IRatingControl_Vtbl, "put_Value", value.number),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                8 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                9 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                10 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                11 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                12 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        65 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IRelativePanel, gen.IRelativePanel_Vtbl, "put_BackgroundSizing", value.flag),
                7 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                9 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        66 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_IsReadOnly", value.flag != 0),
                1 => try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_AcceptsReturn", value.flag != 0),
                2 => try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_TextAlignment", value.flag),
                3 => try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_TextWrapping", value.flag),
                4 => try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_IsSpellCheckEnabled", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_IsTextPredictionEnabled", value.flag != 0),
                7 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_Header", boxed);
                },
                9 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_PlaceholderText", hs.handle);
                },
                11 => try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_PreventKeyboardDisplayOnProgrammaticFocus", value.flag != 0),
                12 => try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_IsColorFontEnabled", value.flag != 0),
                14 => try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_MaxLength", value.flag),
                15 => try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_HorizontalTextAlignment", value.flag),
                16 => try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_CharacterCasing", value.flag),
                17 => try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_DisabledFormattingAccelerators", value.flag),
                19 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_Description", boxed);
                },
                20 => try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_TextReadingOrder", value.flag),
                21 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                22 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                23 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                24 => try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_ClipboardCopyFormat", value.flag),
                25 => try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_DesiredCandidateWindowAlignment", value.flag),
                26 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                27 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                28 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        67 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_FontSize", value.number),
                3 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_FontStyle", value.flag),
                4 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_FontStretch", value.flag),
                6 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_TextWrapping", value.flag),
                7 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_TextTrimming", value.flag),
                8 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_TextAlignment", value.flag),
                10 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_LineHeight", value.number),
                11 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_LineStackingStrategy", value.flag),
                12 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_CharacterSpacing", value.flag),
                13 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_IsTextSelectionEnabled", value.flag != 0),
                14 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_MaxLines", value.flag),
                15 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_TextLineBounds", value.flag),
                17 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_OpticalMarginAlignment", value.flag),
                18 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_IsColorFontEnabled", value.flag != 0),
                19 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_TextReadingOrder", value.flag),
                20 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_IsTextScaleFactorEnabled", value.flag != 0),
                21 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_TextDecorations", value.flag),
                22 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_HorizontalTextAlignment", value.flag),
                23 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_TextIndent", value.number),
                24 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                25 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                26 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        68 => {
            switch (slot) {
                2 => try putOn(obj, &gen.IID_IRichTextBlockOverflow, gen.IRichTextBlockOverflow_Vtbl, "put_MaxLines", value.flag),
                3 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                4 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                5 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        69 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl, "put_HorizontalScrollBarVisibility", value.flag),
                1 => try putOn(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl, "put_VerticalScrollBarVisibility", value.flag),
                2 => try putOn(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl, "put_ContentOrientation", value.flag),
                3 => try putOn(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl, "put_ZoomMode", value.flag),
                4 => try putOn(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl, "put_MinZoomFactor", value.number),
                5 => try putOn(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl, "put_MaxZoomFactor", value.number),
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                8 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                9 => try putOn(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl, "put_HorizontalAnchorRatio", value.number),
                10 => try putOn(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl, "put_HorizontalScrollChainMode", value.flag),
                11 => try putOn(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl, "put_HorizontalScrollMode", value.flag),
                12 => try putOn(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl, "put_HorizontalScrollRailMode", value.flag),
                13 => try putOn(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl, "put_IgnoredInputKinds", value.flag),
                14 => try putOn(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl, "put_VerticalAnchorRatio", value.number),
                15 => try putOn(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl, "put_VerticalScrollChainMode", value.flag),
                16 => try putOn(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl, "put_VerticalScrollMode", value.flag),
                17 => try putOn(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl, "put_VerticalScrollRailMode", value.flag),
                18 => try putOn(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl, "put_ZoomChainMode", value.flag),
                19 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                20 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                21 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        70 => {
            switch (slot) {
                2 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                3 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                5 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                6 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                7 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        71 => {
            switch (slot) {
                0 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_ISelectorBarItem, gen.ISelectorBarItem_Vtbl, "put_Text", hs.handle);
                },
                1 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                2 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                3 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                4 => try putOn(obj, &gen.IID_IItemContainer, gen.IItemContainer_Vtbl, "put_IsSelected", value.flag != 0),
                5 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                6 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                7 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        72 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_ISemanticZoom, gen.ISemanticZoom_Vtbl, "put_CanChangeViews", value.flag != 0),
                1 => try putOn(obj, &gen.IID_ISemanticZoom, gen.ISemanticZoom_Vtbl, "put_IsZoomedInViewActive", value.flag != 0),
                2 => try putOn(obj, &gen.IID_ISemanticZoom, gen.ISemanticZoom_Vtbl, "put_IsZoomOutButtonEnabled", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                10 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        73 => {
            switch (slot) {
                3 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                8 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                10 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                11 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        74 => {
            switch (slot) {
                2 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                3 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                4 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                5 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl, "put_KeyboardAcceleratorTextOverride", hs.handle);
                },
                6 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl, "put_Text", hs.handle);
                },
                7 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl, "put_CommandParameter", boxed);
                },
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                10 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        75 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_ISplitView, gen.ISplitView_Vtbl, "put_IsPaneOpen", value.flag != 0),
                1 => try putOn(obj, &gen.IID_ISplitView, gen.ISplitView_Vtbl, "put_PanePlacement", value.flag),
                2 => try putOn(obj, &gen.IID_ISplitView, gen.ISplitView_Vtbl, "put_OpenPaneLength", value.number),
                3 => try putOn(obj, &gen.IID_ISplitView, gen.ISplitView_Vtbl, "put_CompactPaneLength", value.number),
                4 => try putOn(obj, &gen.IID_ISplitView, gen.ISplitView_Vtbl, "put_DisplayMode", value.flag),
                5 => try putOn(obj, &gen.IID_ISplitView, gen.ISplitView_Vtbl, "put_LightDismissOverlayMode", value.flag),
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                8 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                10 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                11 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        76 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IStackPanel, gen.IStackPanel_Vtbl, "put_Spacing", value.number),
                1 => try putOn(obj, &gen.IID_IStackPanel, gen.IStackPanel_Vtbl, "put_Orientation", value.flag),
                4 => try putOn(obj, &gen.IID_IStackPanel, gen.IStackPanel_Vtbl, "put_AreScrollSnapPointsRegular", value.flag != 0),
                5 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                6 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                7 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        77 => {
            switch (slot) {
                4 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                8 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                9 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                10 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                11 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                12 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        78 => {
            switch (slot) {
                0 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_ISwipeItem, gen.ISwipeItem_Vtbl, "put_Text", hs.handle);
                },
                3 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ISwipeItem, gen.ISwipeItem_Vtbl, "put_CommandParameter", boxed);
                },
                5 => try putOn(obj, &gen.IID_ISwipeItem, gen.ISwipeItem_Vtbl, "put_BehaviorOnInvoked", value.flag),
                else => return error.UnknownGeneratedProperty,
            }
        },
        79 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_ISwipeItems, gen.ISwipeItems_Vtbl, "put_Mode", value.flag),
                else => return error.UnknownGeneratedProperty,
            }
        },
        80 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_ISymbolIcon, gen.ISymbolIcon_Vtbl, "put_Symbol", value.flag),
                1 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                3 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        81 => {
            switch (slot) {
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                3 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                4 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        82 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_ITabView, gen.ITabView_Vtbl, "put_TabWidthMode", value.flag),
                1 => try putOn(obj, &gen.IID_ITabView, gen.ITabView_Vtbl, "put_CloseButtonOverlayMode", value.flag),
                2 => try putOn(obj, &gen.IID_ITabView, gen.ITabView_Vtbl, "put_IsAddTabButtonVisible", value.flag != 0),
                3 => try putOn(obj, &gen.IID_ITabView, gen.ITabView_Vtbl, "put_CanReorderTabs", value.flag != 0),
                4 => try putOn(obj, &gen.IID_ITabView, gen.ITabView_Vtbl, "put_CanDragTabs", value.flag != 0),
                5 => try putOn(obj, &gen.IID_ITabView, gen.ITabView_Vtbl, "put_SelectedIndex", value.flag),
                6 => try putOn(obj, &gen.IID_ITabView2, gen.ITabView2_Vtbl, "put_CanTearOutTabs", value.flag != 0),
                10 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                11 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                13 => try putOn(obj, &gen.IID_ITabView, gen.ITabView_Vtbl, "put_AllowDropTabs", value.flag != 0),
                14 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ITabView, gen.ITabView_Vtbl, "put_SelectedItem", boxed);
                },
                15 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ITabView, gen.ITabView_Vtbl, "put_AddTabButtonCommandParameter", boxed);
                },
                20 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                21 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                22 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        83 => {
            switch (slot) {
                0 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl, "put_Title", hs.handle);
                },
                1 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl, "put_Subtitle", hs.handle);
                },
                2 => try putOn(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl, "put_IsOpen", value.flag != 0),
                4 => try putOn(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl, "put_TailVisibility", value.flag),
                5 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl, "put_ActionButtonContent", boxed);
                },
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl, "put_ActionButtonCommandParameter", boxed);
                },
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl, "put_CloseButtonContent", boxed);
                },
                12 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl, "put_CloseButtonCommandParameter", boxed);
                },
                14 => try putOn(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl, "put_ShouldConstrainToRootBounds", value.flag != 0),
                15 => try putOn(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl, "put_IsLightDismissEnabled", value.flag != 0),
                16 => try putOn(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl, "put_PreferredPlacement", value.flag),
                17 => try putOn(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl, "put_HeroContentPlacement", value.flag),
                19 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                22 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                23 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                24 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                25 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                26 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                27 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        84 => {
            switch (slot) {
                0 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ITimePicker, gen.ITimePicker_Vtbl, "put_Header", boxed);
                },
                2 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_ITimePicker, gen.ITimePicker_Vtbl, "put_ClockIdentifier", hs.handle);
                },
                3 => try putOn(obj, &gen.IID_ITimePicker, gen.ITimePicker_Vtbl, "put_MinuteIncrement", value.flag),
                5 => try putOn(obj, &gen.IID_ITimePicker, gen.ITimePicker_Vtbl, "put_LightDismissOverlayMode", value.flag),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                8 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                9 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                10 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                11 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                12 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        85 => {
            switch (slot) {
                0 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_ITitleBar, gen.ITitleBar_Vtbl, "put_Title", hs.handle);
                },
                1 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_ITitleBar, gen.ITitleBar_Vtbl, "put_Subtitle", hs.handle);
                },
                2 => try putOn(obj, &gen.IID_ITitleBar, gen.ITitleBar_Vtbl, "put_IsBackButtonVisible", value.flag != 0),
                3 => try putOn(obj, &gen.IID_ITitleBar, gen.ITitleBar_Vtbl, "put_IsBackButtonEnabled", value.flag != 0),
                4 => try putOn(obj, &gen.IID_ITitleBar, gen.ITitleBar_Vtbl, "put_IsPaneToggleButtonVisible", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                8 => try putOn(obj, &gen.IID_ITitleBar2, gen.ITitleBar2_Vtbl, "put_AutoRefreshDragRegions", value.flag != 0),
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                10 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                11 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        86 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IToggleMenuFlyoutItem, gen.IToggleMenuFlyoutItem_Vtbl, "put_IsChecked", value.flag != 0),
                1 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                2 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                3 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                4 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl, "put_KeyboardAcceleratorTextOverride", hs.handle);
                },
                5 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl, "put_Text", hs.handle);
                },
                6 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl, "put_CommandParameter", boxed);
                },
                7 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                9 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        87 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IToggleSplitButton, gen.IToggleSplitButton_Vtbl, "put_IsChecked", value.flag != 0),
                1 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                4 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                5 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                7 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ISplitButton, gen.ISplitButton_Vtbl, "put_CommandParameter", boxed);
                },
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                10 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        88 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IToolTip, gen.IToolTip_Vtbl, "put_IsOpen", value.flag != 0),
                1 => try putOn(obj, &gen.IID_IToolTip, gen.IToolTip_Vtbl, "put_Placement", value.flag),
                2 => try putOn(obj, &gen.IID_IToolTip, gen.IToolTip_Vtbl, "put_VerticalOffset", value.number),
                4 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", boxed);
                },
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                8 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                9 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                10 => try putOn(obj, &gen.IID_IToolTip, gen.IToolTip_Vtbl, "put_HorizontalOffset", value.number),
                11 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                12 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                13 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        89 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_ITreeView, gen.ITreeView_Vtbl, "put_SelectionMode", value.flag),
                1 => try putOn(obj, &gen.IID_ITreeView2, gen.ITreeView2_Vtbl, "put_CanDragItems", value.flag != 0),
                2 => try putOn(obj, &gen.IID_ITreeView2, gen.ITreeView2_Vtbl, "put_CanReorderItems", value.flag != 0),
                6 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngaged", value.flag != 0),
                7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_IsFocusEngagementEnabled", value.flag != 0),
                8 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_TabNavigation", value.flag),
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_ITreeView2, gen.ITreeView2_Vtbl, "put_SelectedItem", boxed);
                },
                12 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                13 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                14 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        90 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IVariableSizedWrapGrid, gen.IVariableSizedWrapGrid_Vtbl, "put_ItemHeight", value.number),
                1 => try putOn(obj, &gen.IID_IVariableSizedWrapGrid, gen.IVariableSizedWrapGrid_Vtbl, "put_ItemWidth", value.number),
                2 => try putOn(obj, &gen.IID_IVariableSizedWrapGrid, gen.IVariableSizedWrapGrid_Vtbl, "put_Orientation", value.flag),
                3 => try putOn(obj, &gen.IID_IVariableSizedWrapGrid, gen.IVariableSizedWrapGrid_Vtbl, "put_HorizontalChildrenAlignment", value.flag),
                4 => try putOn(obj, &gen.IID_IVariableSizedWrapGrid, gen.IVariableSizedWrapGrid_Vtbl, "put_VerticalChildrenAlignment", value.flag),
                5 => try putOn(obj, &gen.IID_IVariableSizedWrapGrid, gen.IVariableSizedWrapGrid_Vtbl, "put_MaximumRowsOrColumns", value.flag),
                8 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                9 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                10 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        91 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IViewbox, gen.IViewbox_Vtbl, "put_Stretch", value.flag),
                1 => try putOn(obj, &gen.IID_IViewbox, gen.IViewbox_Vtbl, "put_StretchDirection", value.flag),
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                3 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                4 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        92 => {
            switch (slot) {
                1 => try putOn(obj, &gen.IID_IWebView2, gen.IWebView2_Vtbl, "put_CanGoBack", value.flag != 0),
                2 => try putOn(obj, &gen.IID_IWebView2, gen.IWebView2_Vtbl, "put_CanGoForward", value.flag != 0),
                4 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                5 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                6 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        93 => {
            switch (slot) {
                1 => try putOn(obj, &gen.IID_IKeyboardAccelerator, gen.IKeyboardAccelerator_Vtbl, "put_Modifiers", value.flag),
                2 => try putOn(obj, &gen.IID_IKeyboardAccelerator, gen.IKeyboardAccelerator_Vtbl, "put_Key", value.flag),
                3 => try putOn(obj, &gen.IID_IKeyboardAccelerator, gen.IKeyboardAccelerator_Vtbl, "put_IsEnabled", value.flag != 0),
                else => return error.UnknownGeneratedProperty,
            }
        },
        94 => {
            switch (slot) {
                0 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IXamlUICommand, gen.IXamlUICommand_Vtbl, "put_Label", hs.handle);
                },
                1 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IXamlUICommand, gen.IXamlUICommand_Vtbl, "put_AccessKey", hs.handle);
                },
                2 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IXamlUICommand, gen.IXamlUICommand_Vtbl, "put_Description", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        95 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IStandardUICommand, gen.IStandardUICommand_Vtbl, "put_Kind", value.flag),
                1 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IXamlUICommand, gen.IXamlUICommand_Vtbl, "put_Description", hs.handle);
                },
                2 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IXamlUICommand, gen.IXamlUICommand_Vtbl, "put_Label", hs.handle);
                },
                else => return error.UnknownGeneratedProperty,
            }
        },
        96 => {
            switch (slot) {
                1 => try putOn(obj, &gen.IID_IAcrylicBrush, gen.IAcrylicBrush_Vtbl, "put_TintOpacity", value.number),
                3 => try putOn(obj, &gen.IID_IAcrylicBrush, gen.IAcrylicBrush_Vtbl, "put_AlwaysUseFallback", value.flag != 0),
                else => return error.UnknownGeneratedProperty,
            }
        },
        97 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IGeometryGroup, gen.IGeometryGroup_Vtbl, "put_FillRule", value.flag),
                else => return error.UnknownGeneratedProperty,
            }
        },
        98 => {
            switch (slot) {
                0 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                1 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                2 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                4 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_Stretch", value.flag),
                5 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashCap", value.flag),
                6 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashOffset", value.number),
                7 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeEndLineCap", value.flag),
                8 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeLineJoin", value.flag),
                9 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeMiterLimit", value.number),
                10 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeStartLineCap", value.flag),
                11 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeThickness", value.number),
                else => return error.UnknownGeneratedProperty,
            }
        },
        99 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_ILine, gen.ILine_Vtbl, "put_X1", value.number),
                1 => try putOn(obj, &gen.IID_ILine, gen.ILine_Vtbl, "put_Y1", value.number),
                2 => try putOn(obj, &gen.IID_ILine, gen.ILine_Vtbl, "put_X2", value.number),
                3 => try putOn(obj, &gen.IID_ILine, gen.ILine_Vtbl, "put_Y2", value.number),
                4 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                5 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                6 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                8 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_Stretch", value.flag),
                9 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashCap", value.flag),
                10 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashOffset", value.number),
                11 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeEndLineCap", value.flag),
                12 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeLineJoin", value.flag),
                13 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeMiterLimit", value.number),
                14 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeStartLineCap", value.flag),
                15 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeThickness", value.number),
                else => return error.UnknownGeneratedProperty,
            }
        },
        100 => {
            switch (slot) {
                1 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                3 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                5 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_Stretch", value.flag),
                6 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashCap", value.flag),
                7 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashOffset", value.number),
                8 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeEndLineCap", value.flag),
                9 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeLineJoin", value.flag),
                10 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeMiterLimit", value.number),
                11 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeStartLineCap", value.flag),
                12 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeThickness", value.number),
                else => return error.UnknownGeneratedProperty,
            }
        },
        101 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IPolygon, gen.IPolygon_Vtbl, "put_FillRule", value.flag),
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                3 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                4 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                6 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_Stretch", value.flag),
                7 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashCap", value.flag),
                8 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashOffset", value.number),
                9 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeEndLineCap", value.flag),
                10 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeLineJoin", value.flag),
                11 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeMiterLimit", value.number),
                12 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeStartLineCap", value.flag),
                13 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeThickness", value.number),
                else => return error.UnknownGeneratedProperty,
            }
        },
        102 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IPolyline, gen.IPolyline_Vtbl, "put_FillRule", value.flag),
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                3 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                4 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                6 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_Stretch", value.flag),
                7 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashCap", value.flag),
                8 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashOffset", value.number),
                9 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeEndLineCap", value.flag),
                10 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeLineJoin", value.flag),
                11 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeMiterLimit", value.number),
                12 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeStartLineCap", value.flag),
                13 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeThickness", value.number),
                else => return error.UnknownGeneratedProperty,
            }
        },
        103 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IRectangle, gen.IRectangle_Vtbl, "put_RadiusX", value.number),
                1 => try putOn(obj, &gen.IID_IRectangle, gen.IRectangle_Vtbl, "put_RadiusY", value.number),
                2 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Tag", boxed);
                },
                3 => {
                    const boxed = try boxString(allocator, value.text);
                    defer releaseObject(boxed);
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_DataContext", boxed);
                },
                4 => {
                    var hs = try hstring.HString.initUtf8(allocator, value.text);
                    defer hs.deinit();
                    try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Language", hs.handle);
                },
                6 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_Stretch", value.flag),
                7 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashCap", value.flag),
                8 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashOffset", value.number),
                9 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeEndLineCap", value.flag),
                10 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeLineJoin", value.flag),
                11 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeMiterLimit", value.number),
                12 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeStartLineCap", value.flag),
                13 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeThickness", value.number),
                else => return error.UnknownGeneratedProperty,
            }
        },
        else => return error.UnknownGeneratedControl,
    }
}

pub fn setChild(obj: *anyopaque, allocator: std.mem.Allocator, index: usize, slot: usize, child: ?*anyopaque) !void {
    _ = allocator; // child is already a native pointer; no boxing needed
    switch (index) {
        2 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", child),
                1 => try putOn(obj, &gen.IID_IButton, gen.IButton_Vtbl, "put_Flyout", child),
                2 => try putTypedChild(obj, &gen.IID_IAppBarButton, gen.IAppBarButton_Vtbl, "put_Icon", child, &gen.IID_IIconElement, gen.IIconElement_Vtbl),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        4 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        5 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        9 => {
            switch (slot) {
                0 => try putTypedChild(obj, &gen.IID_IBorder, gen.IBorder_Vtbl, "put_Child", child, &gen.IID_IUIElement, gen.IUIElement_Vtbl),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        18 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        19 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl, "put_Content", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        21 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", child),
                1 => try putOn(obj, &gen.IID_IButton, gen.IButton_Vtbl, "put_Flyout", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        22 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IExpander, gen.IExpander_Vtbl, "put_Header", child),
                1 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        24 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IFlyout, gen.IFlyout_Vtbl, "put_Content", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        27 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        31 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        34 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IInfoBadge, gen.IInfoBadge_Vtbl, "put_IconSource", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        35 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl, "put_Content", child),
                1 => try putOn(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl, "put_ActionButton", child),
                2 => try putOn(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl, "put_IconSource", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        48 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", child),
                1 => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_PaneFooter", child),
                2 => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_Header", child),
                3 => try putOn(obj, &gen.IID_INavigationView2, gen.INavigationView2_Vtbl, "put_PaneHeader", child),
                4 => try putOn(obj, &gen.IID_INavigationView2, gen.INavigationView2_Vtbl, "put_PaneCustomContent", child),
                5 => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_AutoSuggestBox", child),
                6 => try putOn(obj, &gen.IID_INavigationView2, gen.INavigationView2_Vtbl, "put_ContentOverlay", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        57 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IPopup, gen.IPopup_Vtbl, "put_Child", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        58 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        69 => {
            switch (slot) {
                0 => try putTypedChild(obj, &gen.IID_IScrollView, gen.IScrollView_Vtbl, "put_Content", child, &gen.IID_IUIElement, gen.IUIElement_Vtbl),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        71 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_ISelectorBarItem, gen.ISelectorBarItem_Vtbl, "put_Icon", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        72 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_ISemanticZoom, gen.ISemanticZoom_Vtbl, "put_ZoomedInView", child),
                1 => try putOn(obj, &gen.IID_ISemanticZoom, gen.ISemanticZoom_Vtbl, "put_ZoomedOutView", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        73 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", child),
                1 => try putOn(obj, &gen.IID_ISplitButton, gen.ISplitButton_Vtbl, "put_Flyout", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        75 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_ISplitView, gen.ISplitView_Vtbl, "put_Pane", child),
                1 => try putOn(obj, &gen.IID_ISplitView, gen.ISplitView_Vtbl, "put_Content", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        77 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        83 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", child),
                1 => try putOn(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl, "put_HeroContent", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        85 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_ITitleBar, gen.ITitleBar_Vtbl, "put_Content", child),
                1 => try putOn(obj, &gen.IID_ITitleBar, gen.ITitleBar_Vtbl, "put_LeftHeader", child),
                2 => try putOn(obj, &gen.IID_ITitleBar, gen.ITitleBar_Vtbl, "put_RightHeader", child),
                3 => try putOn(obj, &gen.IID_ITitleBar, gen.ITitleBar_Vtbl, "put_IconSource", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        87 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", child),
                1 => try putOn(obj, &gen.IID_ISplitButton, gen.ISplitButton_Vtbl, "put_Flyout", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        88 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_Content", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        91 => {
            switch (slot) {
                0 => try putOn(obj, &gen.IID_IViewbox, gen.IViewbox_Vtbl, "put_Child", child),
                else => return error.UnknownGeneratedChildSlot,
            }
        },
        else => return error.UnknownGeneratedControl,
    }
}

pub fn themeTargetType(index: usize) []const u8 {
    return switch (index) {
        0 => "AnimatedIcon",
        1 => "AnnotatedScrollBar",
        2 => "AppBarButton",
        3 => "AppBarSeparator",
        4 => "ToggleButton",
        5 => "AppBarToggleButton",
        6 => "AutoSuggestBox",
        7 => "BitmapIcon",
        8 => "BitmapIconSource",
        9 => "Border",
        10 => "BreadcrumbBar",
        11 => "CalendarDatePicker",
        12 => "CalendarView",
        13 => "Canvas",
        14 => "ColorPicker",
        15 => "ComboBox",
        16 => "CommandBar",
        17 => "CommandBarFlyout",
        18 => "ContentDialog",
        19 => "ContentPresenter",
        20 => "DatePicker",
        21 => "DropDownButton",
        22 => "Expander",
        23 => "FlipView",
        24 => "Flyout",
        25 => "FontIcon",
        26 => "FontIconSource",
        27 => "Frame",
        28 => "Grid",
        29 => "GridView",
        30 => "GridView",
        31 => "HyperlinkButton",
        32 => "ImageIcon",
        33 => "ImageIconSource",
        34 => "InfoBadge",
        35 => "InfoBar",
        36 => "ItemsRepeater",
        37 => "ItemsView",
        38 => "MapControl",
        39 => "MapElementsLayer",
        40 => "MapIcon",
        41 => "MediaPlayerElement",
        42 => "MenuBar",
        43 => "MenuBarItem",
        44 => "MenuFlyout",
        45 => "MenuFlyoutItem",
        46 => "MenuFlyoutSeparator",
        47 => "MenuFlyoutSubItem",
        48 => "NavigationView",
        49 => "NavigationViewItem",
        50 => "NavigationViewItemHeader",
        51 => "NumberBox",
        52 => "PasswordBox",
        53 => "PathIcon",
        54 => "PersonPicture",
        55 => "PipsPager",
        56 => "Pivot",
        57 => "Popup",
        58 => "RepeatButton",
        59 => "ScrollBar",
        60 => "ProgressBar",
        61 => "ProgressRing",
        62 => "RadioButtons",
        63 => "RadioMenuFlyoutItem",
        64 => "RatingControl",
        65 => "RelativePanel",
        66 => "RichEditBox",
        67 => "RichTextBlock",
        68 => "RichTextBlockOverflow",
        69 => "ScrollView",
        70 => "SelectorBar",
        71 => "SelectorBarItem",
        72 => "SemanticZoom",
        73 => "SplitButton",
        74 => "SplitMenuFlyoutItem",
        75 => "SplitView",
        76 => "StackPanel",
        77 => "SwipeControl",
        78 => "SwipeItem",
        79 => "SwipeItems",
        80 => "SymbolIcon",
        81 => "SystemBackdropElement",
        82 => "TabView",
        83 => "TeachingTip",
        84 => "TimePicker",
        85 => "TitleBar",
        86 => "ToggleMenuFlyoutItem",
        87 => "ToggleSplitButton",
        88 => "ToolTip",
        89 => "TreeView",
        90 => "VariableSizedWrapGrid",
        91 => "Viewbox",
        92 => "WebView2",
        93 => "KeyboardAccelerator",
        94 => "XamlUICommand",
        95 => "StandardUICommand",
        96 => "AcrylicBrush",
        97 => "GeometryGroup",
        98 => "Ellipse",
        99 => "Line",
        100 => "Path",
        101 => "Polygon",
        102 => "Polyline",
        103 => "Rectangle",
        else => "",
    };
}

pub const StructSpec = struct { kind: StructKind, setter: *const fn (*anyopaque, Value) anyerror!void };
pub fn structSetter(index: usize, slot: usize) ?StructSpec {
    return switch (index) {
        12 => switch (slot) {
            58 => .{ .kind = .thickness, .setter = struct_set_12_58 },
            59 => .{ .kind = .corner_radius, .setter = struct_set_12_59 },
            60 => .{ .kind = .font_weight, .setter = struct_set_12_60 },
            61 => .{ .kind = .thickness, .setter = struct_set_12_61 },
            62 => .{ .kind = .font_weight, .setter = struct_set_12_62 },
            63 => .{ .kind = .thickness, .setter = struct_set_12_63 },
            64 => .{ .kind = .font_weight, .setter = struct_set_12_64 },
            65 => .{ .kind = .thickness, .setter = struct_set_12_65 },
            66 => .{ .kind = .font_weight, .setter = struct_set_12_66 },
            67 => .{ .kind = .thickness, .setter = struct_set_12_67 },
            68 => .{ .kind = .font_weight, .setter = struct_set_12_68 },
            else => null,
        },
        25 => switch (slot) {
            3 => .{ .kind = .font_weight, .setter = struct_set_25_3 },
            else => null,
        },
        92 => switch (slot) {
            3 => .{ .kind = .color, .setter = struct_set_92_3 },
            else => null,
        },
        96 => switch (slot) {
            5 => .{ .kind = .color, .setter = struct_set_96_5 },
            else => null,
        },
        else => null,
    };
}

fn struct_set_12_58(obj: *anyopaque, value: Value) anyerror!void {
    try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_CalendarItemBorderThickness", gen.Thickness{ .Left = @floatCast(value.four[0]), .Top = @floatCast(value.four[1]), .Right = @floatCast(value.four[2]), .Bottom = @floatCast(value.four[3]) });
}
fn struct_set_12_59(obj: *anyopaque, value: Value) anyerror!void {
    try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_CalendarItemCornerRadius", gen.CornerRadius{ .TopLeft = @floatCast(value.four[0]), .TopRight = @floatCast(value.four[1]), .BottomLeft = @floatCast(value.four[2]), .BottomRight = @floatCast(value.four[3]) });
}
fn struct_set_12_60(obj: *anyopaque, value: Value) anyerror!void {
    try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_DayItemFontWeight", gen.FontWeight{ .Weight = @intCast(value.flag) });
}
fn struct_set_12_61(obj: *anyopaque, value: Value) anyerror!void {
    try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_DayItemMargin", gen.Thickness{ .Left = @floatCast(value.four[0]), .Top = @floatCast(value.four[1]), .Right = @floatCast(value.four[2]), .Bottom = @floatCast(value.four[3]) });
}
fn struct_set_12_62(obj: *anyopaque, value: Value) anyerror!void {
    try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_FirstOfMonthLabelFontWeight", gen.FontWeight{ .Weight = @intCast(value.flag) });
}
fn struct_set_12_63(obj: *anyopaque, value: Value) anyerror!void {
    try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_FirstOfMonthLabelMargin", gen.Thickness{ .Left = @floatCast(value.four[0]), .Top = @floatCast(value.four[1]), .Right = @floatCast(value.four[2]), .Bottom = @floatCast(value.four[3]) });
}
fn struct_set_12_64(obj: *anyopaque, value: Value) anyerror!void {
    try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_FirstOfYearDecadeLabelFontWeight", gen.FontWeight{ .Weight = @intCast(value.flag) });
}
fn struct_set_12_65(obj: *anyopaque, value: Value) anyerror!void {
    try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_FirstOfYearDecadeLabelMargin", gen.Thickness{ .Left = @floatCast(value.four[0]), .Top = @floatCast(value.four[1]), .Right = @floatCast(value.four[2]), .Bottom = @floatCast(value.four[3]) });
}
fn struct_set_12_66(obj: *anyopaque, value: Value) anyerror!void {
    try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_MonthYearItemFontWeight", gen.FontWeight{ .Weight = @intCast(value.flag) });
}
fn struct_set_12_67(obj: *anyopaque, value: Value) anyerror!void {
    try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_MonthYearItemMargin", gen.Thickness{ .Left = @floatCast(value.four[0]), .Top = @floatCast(value.four[1]), .Right = @floatCast(value.four[2]), .Bottom = @floatCast(value.four[3]) });
}
fn struct_set_12_68(obj: *anyopaque, value: Value) anyerror!void {
    try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_TodayFontWeight", gen.FontWeight{ .Weight = @intCast(value.flag) });
}
fn struct_set_25_3(obj: *anyopaque, value: Value) anyerror!void {
    try putOn(obj, &gen.IID_IFontIcon, gen.IFontIcon_Vtbl, "put_FontWeight", gen.FontWeight{ .Weight = @intCast(value.flag) });
}
fn struct_set_92_3(obj: *anyopaque, value: Value) anyerror!void {
    try putOn(obj, &gen.IID_IWebView2, gen.IWebView2_Vtbl, "put_DefaultBackgroundColor", gen.Color{ .A = @intCast((value.color >> 24) & 0xff), .R = @intCast((value.color >> 16) & 0xff), .G = @intCast((value.color >> 8) & 0xff), .B = @intCast(value.color & 0xff) });
}
fn struct_set_96_5(obj: *anyopaque, value: Value) anyerror!void {
    try putOn(obj, &gen.IID_IXamlCompositionBrushBase, gen.IXamlCompositionBrushBase_Vtbl, "put_FallbackColor", gen.Color{ .A = @intCast((value.color >> 24) & 0xff), .R = @intCast((value.color >> 16) & 0xff), .G = @intCast((value.color >> 8) & 0xff), .B = @intCast(value.color & 0xff) });
}
pub fn putIrefBoolProp(obj: *anyopaque, allocator: std.mem.Allocator, index: usize, slot: usize, value: Value) !bool {
    switch (index) {
        15 => switch (slot) {
            22 => {
                const b: ?bool = switch (value) { .opt_bool => |v| v, .flag => |v| v != 0, else => null };
                const boxed: ?*anyopaque = if (b) |v| try boxBoolIref(allocator, v) else null;
                defer if (boxed) |p| releaseObject(p);
                try putOn(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_IsSynchronizedWithCurrentItem", boxed);
                return true;
            },
            else => {},
        },
        23 => switch (slot) {
            13 => {
                const b: ?bool = switch (value) { .opt_bool => |v| v, .flag => |v| v != 0, else => null };
                const boxed: ?*anyopaque = if (b) |v| try boxBoolIref(allocator, v) else null;
                defer if (boxed) |p| releaseObject(p);
                try putOn(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_IsSynchronizedWithCurrentItem", boxed);
                return true;
            },
            else => {},
        },
        29 => switch (slot) {
            31 => {
                const b: ?bool = switch (value) { .opt_bool => |v| v, .flag => |v| v != 0, else => null };
                const boxed: ?*anyopaque = if (b) |v| try boxBoolIref(allocator, v) else null;
                defer if (boxed) |p| releaseObject(p);
                try putOn(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_IsSynchronizedWithCurrentItem", boxed);
                return true;
            },
            else => {},
        },
        30 => switch (slot) {
            33 => {
                const b: ?bool = switch (value) { .opt_bool => |v| v, .flag => |v| v != 0, else => null };
                const boxed: ?*anyopaque = if (b) |v| try boxBoolIref(allocator, v) else null;
                defer if (boxed) |p| releaseObject(p);
                try putOn(obj, &gen.IID_ISelector, gen.ISelector_Vtbl, "put_IsSynchronizedWithCurrentItem", boxed);
                return true;
            },
            else => {},
        },
        else => {},
    }
    return false;
}

pub fn brushSetter(index: usize, slot: usize) ?[]const u8 {
    return switch (index) {
        12 => switch (slot) {
            24 => "BlackoutBackground",
            25 => "BlackoutForeground",
            26 => "BlackoutStrikethroughBrush",
            27 => "CalendarItemBackground",
            28 => "CalendarItemBorderBrush",
            29 => "CalendarItemDisabledBackground",
            30 => "CalendarItemForeground",
            31 => "CalendarItemHoverBackground",
            32 => "CalendarItemPressedBackground",
            33 => "DisabledForeground",
            34 => "FocusBorderBrush",
            35 => "HoverBorderBrush",
            36 => "OutOfScopeBackground",
            37 => "OutOfScopeForeground",
            38 => "OutOfScopeHoverForeground",
            39 => "OutOfScopePressedForeground",
            40 => "PressedBorderBrush",
            41 => "PressedForeground",
            42 => "SelectedBorderBrush",
            43 => "SelectedDisabledBorderBrush",
            44 => "SelectedDisabledForeground",
            45 => "SelectedForeground",
            46 => "SelectedHoverBorderBrush",
            47 => "SelectedHoverForeground",
            48 => "SelectedPressedBorderBrush",
            49 => "SelectedPressedForeground",
            50 => "TodayBackground",
            51 => "TodayBlackoutBackground",
            52 => "TodayBlackoutForeground",
            53 => "TodayDisabledBackground",
            54 => "TodayForeground",
            55 => "TodayHoverBackground",
            56 => "TodayPressedBackground",
            57 => "TodaySelectedInnerBorderBrush",
            else => null,
        },
        15 => switch (slot) {
            8 => "PlaceholderForeground",
            else => null,
        },
        else => null,
    };
}

pub fn itemsSourceSetter(index: usize, slot: usize) ?[]const u8 {
    return switch (index) {
        56 => switch (slot) {
            15 => "ItemsSource",
            else => null,
        },
        62 => switch (slot) {
            7 => "ItemsSource",
            else => null,
        },
        82 => switch (slot) {
            16 => "TabItemsSource",
            else => null,
        },
        else => null,
    };
}

pub fn putItemsSource(obj: *anyopaque, index: usize, slot: usize, vec: *anyopaque) !void {
    switch (index) {
        56 => switch (slot) {
            15 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemsSource", vec),
            else => {},
        },
        62 => switch (slot) {
            7 => try putOn(obj, &gen.IID_IRadioButtons, gen.IRadioButtons_Vtbl, "put_ItemsSource", vec),
            else => {},
        },
        82 => switch (slot) {
            16 => try putOn(obj, &gen.IID_ITabView, gen.ITabView_Vtbl, "put_TabItemsSource", vec),
            else => {},
        },
        else => {},
    }
}

pub fn templateSetter(index: usize, slot: usize) ?[]const u8 {
    return switch (index) {
        0 => switch (slot) {
            6 => "Resources",
            else => null,
        },
        1 => switch (slot) {
            3 => "DetailLabelTemplate",
            10 => "Resources",
            12 => "Template",
            else => null,
        },
        2 => switch (slot) {
            7 => "ContentTemplate",
            8 => "ContentTransitions",
            17 => "Resources",
            21 => "Template",
            else => null,
        },
        3 => switch (slot) {
            9 => "Resources",
            11 => "Template",
            else => null,
        },
        4 => switch (slot) {
            3 => "ContentTemplate",
            4 => "ContentTransitions",
            14 => "Resources",
            17 => "Template",
            else => null,
        },
        5 => switch (slot) {
            9 => "ContentTemplate",
            10 => "ContentTransitions",
            20 => "Resources",
            24 => "Template",
            else => null,
        },
        6 => switch (slot) {
            18 => "ItemsPanel",
            19 => "ItemTemplate",
            20 => "ItemContainerTransitions",
            21 => "ItemContainerStyle",
            25 => "Resources",
            27 => "Template",
            else => null,
        },
        7 => switch (slot) {
            5 => "Resources",
            else => null,
        },
        9 => switch (slot) {
            0 => "BackgroundTransition",
            1 => "ChildTransitions",
            5 => "Resources",
            else => null,
        },
        10 => switch (slot) {
            1 => "ItemTemplate",
            8 => "Resources",
            10 => "Template",
            else => null,
        },
        11 => switch (slot) {
            5 => "HeaderTemplate",
            24 => "Resources",
            26 => "Template",
            else => null,
        },
        12 => switch (slot) {
            69 => "CalendarViewDayItemStyle",
            76 => "Resources",
            82 => "Template",
            else => null,
        },
        13 => switch (slot) {
            0 => "BackgroundTransition",
            1 => "ChildrenTransitions",
            5 => "Resources",
            else => null,
        },
        14 => switch (slot) {
            26 => "Resources",
            28 => "Template",
            else => null,
        },
        15 => switch (slot) {
            9 => "HeaderTemplate",
            10 => "TextBoxStyle",
            15 => "ItemsPanel",
            16 => "ItemTemplate",
            17 => "ItemContainerTransitions",
            18 => "ItemContainerStyle",
            26 => "Resources",
            28 => "Template",
            else => null,
        },
        16 => switch (slot) {
            7 => "CommandBarOverflowPresenterStyle",
            9 => "ContentTemplate",
            10 => "ContentTransitions",
            17 => "Resources",
            20 => "Template",
            else => null,
        },
        17 => switch (slot) {
            8 => "SystemBackdrop",
            else => null,
        },
        18 => switch (slot) {
            1 => "TitleTemplate",
            16 => "ContentTemplate",
            17 => "ContentTransitions",
            27 => "Resources",
            30 => "Template",
            else => null,
        },
        19 => switch (slot) {
            30 => "Resources",
            else => null,
        },
        20 => switch (slot) {
            1 => "HeaderTemplate",
            21 => "Resources",
            23 => "Template",
            else => null,
        },
        21 => switch (slot) {
            1 => "ContentTemplate",
            2 => "ContentTransitions",
            11 => "Resources",
            14 => "Template",
            else => null,
        },
        22 => switch (slot) {
            3 => "ContentTemplate",
            4 => "ContentTransitions",
            8 => "HeaderTemplate",
            12 => "Resources",
            15 => "Template",
            else => null,
        },
        23 => switch (slot) {
            7 => "ItemsPanel",
            8 => "ItemContainerTransitions",
            9 => "ItemContainerStyle",
            17 => "Resources",
            19 => "Template",
            else => null,
        },
        24 => switch (slot) {
            10 => "SystemBackdrop",
            else => null,
        },
        25 => switch (slot) {
            7 => "Resources",
            else => null,
        },
        27 => switch (slot) {
            4 => "ContentTemplate",
            5 => "ContentTransitions",
            12 => "Resources",
            15 => "Template",
            else => null,
        },
        28 => switch (slot) {
            7 => "BackgroundTransition",
            8 => "ChildrenTransitions",
            12 => "Resources",
            else => null,
        },
        29 => switch (slot) {
            10 => "ItemsPanel",
            11 => "ItemContainerTransitions",
            12 => "ItemContainerStyle",
            22 => "FooterTemplate",
            23 => "HeaderTemplate",
            24 => "HeaderTransitions",
            25 => "FooterTransitions",
            35 => "Resources",
            37 => "Template",
            else => null,
        },
        30 => switch (slot) {
            10 => "ItemsPanel",
            11 => "ItemTemplate",
            12 => "ItemContainerTransitions",
            13 => "ItemContainerStyle",
            24 => "FooterTemplate",
            25 => "HeaderTemplate",
            26 => "HeaderTransitions",
            27 => "FooterTransitions",
            37 => "Resources",
            39 => "Template",
            else => null,
        },
        31 => switch (slot) {
            2 => "ContentTemplate",
            3 => "ContentTransitions",
            12 => "Resources",
            15 => "Template",
            else => null,
        },
        32 => switch (slot) {
            4 => "Resources",
            else => null,
        },
        34 => switch (slot) {
            7 => "Resources",
            9 => "Template",
            else => null,
        },
        35 => switch (slot) {
            11 => "ContentTemplate",
            12 => "CloseButtonStyle",
            16 => "Resources",
            18 => "Template",
            else => null,
        },
        36 => switch (slot) {
            8 => "Resources",
            else => null,
        },
        37 => switch (slot) {
            11 => "Resources",
            13 => "Template",
            else => null,
        },
        38 => switch (slot) {
            11 => "Resources",
            13 => "Template",
            else => null,
        },
        41 => switch (slot) {
            11 => "Resources",
            13 => "Template",
            else => null,
        },
        42 => switch (slot) {
            6 => "Resources",
            8 => "Template",
            else => null,
        },
        43 => switch (slot) {
            7 => "Resources",
            9 => "Template",
            else => null,
        },
        44 => switch (slot) {
            0 => "MenuFlyoutPresenterStyle",
            6 => "SystemBackdrop",
            else => null,
        },
        45 => switch (slot) {
            9 => "Resources",
            11 => "Template",
            else => null,
        },
        46 => switch (slot) {
            6 => "Resources",
            8 => "Template",
            else => null,
        },
        47 => switch (slot) {
            8 => "Resources",
            10 => "Template",
            else => null,
        },
        48 => switch (slot) {
            18 => "ContentTemplate",
            19 => "ContentTransitions",
            24 => "HeaderTemplate",
            25 => "MenuItemTemplate",
            26 => "MenuItemContainerStyle",
            27 => "PaneToggleButtonStyle",
            34 => "Resources",
            37 => "Template",
            else => null,
        },
        49 => switch (slot) {
            8 => "ContentTemplate",
            9 => "ContentTransitions",
            17 => "Resources",
            20 => "Template",
            else => null,
        },
        50 => switch (slot) {
            1 => "ContentTemplate",
            2 => "ContentTransitions",
            10 => "Resources",
            13 => "Template",
            else => null,
        },
        51 => switch (slot) {
            16 => "HeaderTemplate",
            25 => "Resources",
            27 => "Template",
            else => null,
        },
        52 => switch (slot) {
            10 => "HeaderTemplate",
            20 => "Resources",
            22 => "Template",
            else => null,
        },
        53 => switch (slot) {
            4 => "Resources",
            else => null,
        },
        54 => switch (slot) {
            16 => "Resources",
            18 => "Template",
            else => null,
        },
        55 => switch (slot) {
            17 => "Resources",
            19 => "Template",
            else => null,
        },
        56 => switch (slot) {
            20 => "ItemsPanel",
            21 => "ItemTemplate",
            22 => "ItemContainerTransitions",
            23 => "ItemContainerStyle",
            29 => "HeaderTemplate",
            30 => "LeftHeaderTemplate",
            31 => "RightHeaderTemplate",
            32 => "TitleTemplate",
            36 => "Resources",
            38 => "Template",
            else => null,
        },
        57 => switch (slot) {
            9 => "ChildTransitions",
            13 => "Resources",
            else => null,
        },
        58 => switch (slot) {
            3 => "ContentTemplate",
            4 => "ContentTransitions",
            13 => "Resources",
            16 => "Template",
            else => null,
        },
        59 => switch (slot) {
            10 => "Resources",
            12 => "Template",
            else => null,
        },
        60 => switch (slot) {
            10 => "Resources",
            12 => "Template",
            else => null,
        },
        61 => switch (slot) {
            6 => "Resources",
            8 => "Template",
            else => null,
        },
        62 => switch (slot) {
            8 => "ItemTemplate",
            9 => "HeaderTemplate",
            13 => "Resources",
            15 => "Template",
            else => null,
        },
        63 => switch (slot) {
            11 => "Resources",
            13 => "Template",
            else => null,
        },
        64 => switch (slot) {
            13 => "Resources",
            15 => "Template",
            else => null,
        },
        65 => switch (slot) {
            5 => "BackgroundTransition",
            6 => "ChildrenTransitions",
            10 => "Resources",
            else => null,
        },
        66 => switch (slot) {
            8 => "HeaderTemplate",
            29 => "Resources",
            31 => "Template",
            else => null,
        },
        67 => switch (slot) {
            27 => "Resources",
            else => null,
        },
        68 => switch (slot) {
            6 => "Resources",
            else => null,
        },
        69 => switch (slot) {
            22 => "Resources",
            24 => "Template",
            else => null,
        },
        70 => switch (slot) {
            8 => "Resources",
            10 => "Template",
            else => null,
        },
        71 => switch (slot) {
            8 => "Resources",
            10 => "Template",
            else => null,
        },
        72 => switch (slot) {
            11 => "Resources",
            13 => "Template",
            else => null,
        },
        73 => switch (slot) {
            4 => "ContentTemplate",
            5 => "ContentTransitions",
            12 => "Resources",
            15 => "Template",
            else => null,
        },
        74 => switch (slot) {
            11 => "Resources",
            13 => "Template",
            else => null,
        },
        75 => switch (slot) {
            12 => "Resources",
            14 => "Template",
            else => null,
        },
        76 => switch (slot) {
            2 => "BackgroundTransition",
            3 => "ChildrenTransitions",
            8 => "Resources",
            else => null,
        },
        77 => switch (slot) {
            5 => "ContentTemplate",
            6 => "ContentTransitions",
            13 => "Resources",
            16 => "Template",
            else => null,
        },
        80 => switch (slot) {
            4 => "Resources",
            else => null,
        },
        81 => switch (slot) {
            5 => "Resources",
            else => null,
        },
        82 => switch (slot) {
            17 => "TabItemTemplate",
            18 => "TabStripFooterTemplate",
            19 => "TabStripHeaderTemplate",
            23 => "Resources",
            25 => "Template",
            else => null,
        },
        83 => switch (slot) {
            20 => "ContentTemplate",
            21 => "ContentTransitions",
            28 => "Resources",
            31 => "Template",
            else => null,
        },
        84 => switch (slot) {
            1 => "HeaderTemplate",
            13 => "Resources",
            15 => "Template",
            else => null,
        },
        85 => switch (slot) {
            12 => "Resources",
            14 => "Template",
            else => null,
        },
        86 => switch (slot) {
            10 => "Resources",
            12 => "Template",
            else => null,
        },
        87 => switch (slot) {
            2 => "ContentTemplate",
            3 => "ContentTransitions",
            11 => "Resources",
            14 => "Template",
            else => null,
        },
        88 => switch (slot) {
            5 => "ContentTemplate",
            6 => "ContentTransitions",
            14 => "Resources",
            17 => "Template",
            else => null,
        },
        89 => switch (slot) {
            10 => "ItemContainerTransitions",
            11 => "ItemContainerStyle",
            15 => "Resources",
            17 => "Template",
            else => null,
        },
        90 => switch (slot) {
            6 => "BackgroundTransition",
            7 => "ChildrenTransitions",
            11 => "Resources",
            else => null,
        },
        91 => switch (slot) {
            5 => "Resources",
            else => null,
        },
        92 => switch (slot) {
            7 => "Resources",
            else => null,
        },
        97 => switch (slot) {
            2 => "Transform",
            else => null,
        },
        98 => switch (slot) {
            3 => "Resources",
            12 => "StrokeDashArray",
            else => null,
        },
        99 => switch (slot) {
            7 => "Resources",
            16 => "StrokeDashArray",
            else => null,
        },
        100 => switch (slot) {
            4 => "Resources",
            13 => "StrokeDashArray",
            else => null,
        },
        101 => switch (slot) {
            5 => "Resources",
            14 => "StrokeDashArray",
            else => null,
        },
        102 => switch (slot) {
            5 => "Resources",
            14 => "StrokeDashArray",
            else => null,
        },
        103 => switch (slot) {
            5 => "Resources",
            14 => "StrokeDashArray",
            else => null,
        },
        else => null,
    };
}

pub fn putTemplate(obj: *anyopaque, index: usize, slot: usize, tmpl: *anyopaque) !void {
    switch (index) {
        0 => switch (slot) {
            6 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        1 => switch (slot) {
            3 => try putOn(obj, &gen.IID_IAnnotatedScrollBar, gen.IAnnotatedScrollBar_Vtbl, "put_DetailLabelTemplate", tmpl),
            10 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        2 => switch (slot) {
            7 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            8 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            17 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            21 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        3 => switch (slot) {
            9 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            11 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        4 => switch (slot) {
            3 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            4 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            14 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            17 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        5 => switch (slot) {
            9 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            10 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            20 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            24 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        6 => switch (slot) {
            18 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemsPanel", tmpl),
            19 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemTemplate", tmpl),
            20 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemContainerTransitions", tmpl),
            21 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemContainerStyle", tmpl),
            25 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            27 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        7 => switch (slot) {
            5 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        9 => switch (slot) {
            0 => try putOn(obj, &gen.IID_IBorder, gen.IBorder_Vtbl, "put_BackgroundTransition", tmpl),
            1 => try putOn(obj, &gen.IID_IBorder, gen.IBorder_Vtbl, "put_ChildTransitions", tmpl),
            5 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        10 => switch (slot) {
            1 => try putOn(obj, &gen.IID_IBreadcrumbBar, gen.IBreadcrumbBar_Vtbl, "put_ItemTemplate", tmpl),
            8 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            10 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        11 => switch (slot) {
            5 => try putOn(obj, &gen.IID_ICalendarDatePicker, gen.ICalendarDatePicker_Vtbl, "put_HeaderTemplate", tmpl),
            24 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            26 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        12 => switch (slot) {
            69 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_CalendarViewDayItemStyle", tmpl),
            76 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            82 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        13 => switch (slot) {
            0 => try putOn(obj, &gen.IID_IPanel, gen.IPanel_Vtbl, "put_BackgroundTransition", tmpl),
            1 => try putOn(obj, &gen.IID_IPanel, gen.IPanel_Vtbl, "put_ChildrenTransitions", tmpl),
            5 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        14 => switch (slot) {
            26 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            28 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        15 => switch (slot) {
            9 => try putOn(obj, &gen.IID_IComboBox, gen.IComboBox_Vtbl, "put_HeaderTemplate", tmpl),
            10 => try putOn(obj, &gen.IID_IComboBox, gen.IComboBox_Vtbl, "put_TextBoxStyle", tmpl),
            15 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemsPanel", tmpl),
            16 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemTemplate", tmpl),
            17 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemContainerTransitions", tmpl),
            18 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemContainerStyle", tmpl),
            26 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            28 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        16 => switch (slot) {
            7 => try putOn(obj, &gen.IID_ICommandBar, gen.ICommandBar_Vtbl, "put_CommandBarOverflowPresenterStyle", tmpl),
            9 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            10 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            17 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            20 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        17 => switch (slot) {
            8 => try putOn(obj, &gen.IID_IFlyoutBase2, gen.IFlyoutBase2_Vtbl, "put_SystemBackdrop", tmpl),
            else => {},
        },
        18 => switch (slot) {
            1 => try putOn(obj, &gen.IID_IContentDialog, gen.IContentDialog_Vtbl, "put_TitleTemplate", tmpl),
            16 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            17 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            27 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            30 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        19 => switch (slot) {
            30 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        20 => switch (slot) {
            1 => try putOn(obj, &gen.IID_IDatePicker, gen.IDatePicker_Vtbl, "put_HeaderTemplate", tmpl),
            21 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            23 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        21 => switch (slot) {
            1 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            2 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            11 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            14 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        22 => switch (slot) {
            3 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            4 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            8 => try putOn(obj, &gen.IID_IExpander, gen.IExpander_Vtbl, "put_HeaderTemplate", tmpl),
            12 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            15 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        23 => switch (slot) {
            2 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemTemplate", tmpl),
            7 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemsPanel", tmpl),
            8 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemContainerTransitions", tmpl),
            9 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemContainerStyle", tmpl),
            17 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            19 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        24 => switch (slot) {
            10 => try putOn(obj, &gen.IID_IFlyoutBase2, gen.IFlyoutBase2_Vtbl, "put_SystemBackdrop", tmpl),
            else => {},
        },
        25 => switch (slot) {
            7 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        27 => switch (slot) {
            4 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            5 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            12 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            15 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        28 => switch (slot) {
            7 => try putOn(obj, &gen.IID_IPanel, gen.IPanel_Vtbl, "put_BackgroundTransition", tmpl),
            8 => try putOn(obj, &gen.IID_IPanel, gen.IPanel_Vtbl, "put_ChildrenTransitions", tmpl),
            12 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        29 => switch (slot) {
            2 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemTemplate", tmpl),
            10 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemsPanel", tmpl),
            11 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemContainerTransitions", tmpl),
            12 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemContainerStyle", tmpl),
            22 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_FooterTemplate", tmpl),
            23 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_HeaderTemplate", tmpl),
            24 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_HeaderTransitions", tmpl),
            25 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_FooterTransitions", tmpl),
            35 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            37 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        30 => switch (slot) {
            10 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemsPanel", tmpl),
            11 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemTemplate", tmpl),
            12 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemContainerTransitions", tmpl),
            13 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemContainerStyle", tmpl),
            24 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_FooterTemplate", tmpl),
            25 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_HeaderTemplate", tmpl),
            26 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_HeaderTransitions", tmpl),
            27 => try putOn(obj, &gen.IID_IListViewBase, gen.IListViewBase_Vtbl, "put_FooterTransitions", tmpl),
            37 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            39 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        31 => switch (slot) {
            2 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            3 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            12 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            15 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        32 => switch (slot) {
            4 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        34 => switch (slot) {
            7 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            9 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        35 => switch (slot) {
            11 => try putOn(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl, "put_ContentTemplate", tmpl),
            12 => try putOn(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl, "put_CloseButtonStyle", tmpl),
            16 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            18 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        36 => switch (slot) {
            8 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        37 => switch (slot) {
            11 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            13 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        38 => switch (slot) {
            11 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            13 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        41 => switch (slot) {
            11 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            13 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        42 => switch (slot) {
            6 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            8 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        43 => switch (slot) {
            7 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            9 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        44 => switch (slot) {
            0 => try putOn(obj, &gen.IID_IMenuFlyout, gen.IMenuFlyout_Vtbl, "put_MenuFlyoutPresenterStyle", tmpl),
            6 => try putOn(obj, &gen.IID_IFlyoutBase2, gen.IFlyoutBase2_Vtbl, "put_SystemBackdrop", tmpl),
            else => {},
        },
        45 => switch (slot) {
            9 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            11 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        46 => switch (slot) {
            6 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            8 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        47 => switch (slot) {
            8 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            10 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        48 => switch (slot) {
            18 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            19 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            24 => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_HeaderTemplate", tmpl),
            25 => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_MenuItemTemplate", tmpl),
            26 => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_MenuItemContainerStyle", tmpl),
            27 => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_PaneToggleButtonStyle", tmpl),
            34 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            37 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        49 => switch (slot) {
            8 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            9 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            17 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            20 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        50 => switch (slot) {
            1 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            2 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            10 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            13 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        51 => switch (slot) {
            16 => try putOn(obj, &gen.IID_INumberBox, gen.INumberBox_Vtbl, "put_HeaderTemplate", tmpl),
            25 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            27 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        52 => switch (slot) {
            10 => try putOn(obj, &gen.IID_IPasswordBox, gen.IPasswordBox_Vtbl, "put_HeaderTemplate", tmpl),
            20 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            22 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        53 => switch (slot) {
            4 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        54 => switch (slot) {
            16 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            18 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        55 => switch (slot) {
            17 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            19 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        56 => switch (slot) {
            20 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemsPanel", tmpl),
            21 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemTemplate", tmpl),
            22 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemContainerTransitions", tmpl),
            23 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemContainerStyle", tmpl),
            29 => try putOn(obj, &gen.IID_IPivot, gen.IPivot_Vtbl, "put_HeaderTemplate", tmpl),
            30 => try putOn(obj, &gen.IID_IPivot, gen.IPivot_Vtbl, "put_LeftHeaderTemplate", tmpl),
            31 => try putOn(obj, &gen.IID_IPivot, gen.IPivot_Vtbl, "put_RightHeaderTemplate", tmpl),
            32 => try putOn(obj, &gen.IID_IPivot, gen.IPivot_Vtbl, "put_TitleTemplate", tmpl),
            36 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            38 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        57 => switch (slot) {
            9 => try putOn(obj, &gen.IID_IPopup, gen.IPopup_Vtbl, "put_ChildTransitions", tmpl),
            13 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        58 => switch (slot) {
            3 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            4 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            13 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            16 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        59 => switch (slot) {
            10 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        60 => switch (slot) {
            10 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        61 => switch (slot) {
            6 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            8 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        62 => switch (slot) {
            8 => try putOn(obj, &gen.IID_IRadioButtons, gen.IRadioButtons_Vtbl, "put_ItemTemplate", tmpl),
            9 => try putOn(obj, &gen.IID_IRadioButtons, gen.IRadioButtons_Vtbl, "put_HeaderTemplate", tmpl),
            13 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            15 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        63 => switch (slot) {
            11 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            13 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        64 => switch (slot) {
            13 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            15 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        65 => switch (slot) {
            5 => try putOn(obj, &gen.IID_IPanel, gen.IPanel_Vtbl, "put_BackgroundTransition", tmpl),
            6 => try putOn(obj, &gen.IID_IPanel, gen.IPanel_Vtbl, "put_ChildrenTransitions", tmpl),
            10 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        66 => switch (slot) {
            8 => try putOn(obj, &gen.IID_IRichEditBox, gen.IRichEditBox_Vtbl, "put_HeaderTemplate", tmpl),
            29 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            31 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        67 => switch (slot) {
            27 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        68 => switch (slot) {
            6 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        69 => switch (slot) {
            22 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            24 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        70 => switch (slot) {
            8 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            10 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        71 => switch (slot) {
            8 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            10 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        72 => switch (slot) {
            11 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            13 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        73 => switch (slot) {
            4 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            5 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            12 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            15 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        74 => switch (slot) {
            11 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            13 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        75 => switch (slot) {
            12 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            14 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        76 => switch (slot) {
            2 => try putOn(obj, &gen.IID_IPanel, gen.IPanel_Vtbl, "put_BackgroundTransition", tmpl),
            3 => try putOn(obj, &gen.IID_IPanel, gen.IPanel_Vtbl, "put_ChildrenTransitions", tmpl),
            8 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        77 => switch (slot) {
            5 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            6 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            13 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            16 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        80 => switch (slot) {
            4 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        81 => switch (slot) {
            5 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        82 => switch (slot) {
            17 => try putOn(obj, &gen.IID_ITabView, gen.ITabView_Vtbl, "put_TabItemTemplate", tmpl),
            18 => try putOn(obj, &gen.IID_ITabView, gen.ITabView_Vtbl, "put_TabStripFooterTemplate", tmpl),
            19 => try putOn(obj, &gen.IID_ITabView, gen.ITabView_Vtbl, "put_TabStripHeaderTemplate", tmpl),
            23 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            25 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        83 => switch (slot) {
            20 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            21 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            28 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            31 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        84 => switch (slot) {
            1 => try putOn(obj, &gen.IID_ITimePicker, gen.ITimePicker_Vtbl, "put_HeaderTemplate", tmpl),
            13 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            15 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        85 => switch (slot) {
            12 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            14 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        86 => switch (slot) {
            10 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        87 => switch (slot) {
            2 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            3 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            11 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            14 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        88 => switch (slot) {
            5 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplate", tmpl),
            6 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTransitions", tmpl),
            14 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            17 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        89 => switch (slot) {
            10 => try putOn(obj, &gen.IID_ITreeView2, gen.ITreeView2_Vtbl, "put_ItemContainerTransitions", tmpl),
            11 => try putOn(obj, &gen.IID_ITreeView2, gen.ITreeView2_Vtbl, "put_ItemContainerStyle", tmpl),
            15 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            17 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_Template", tmpl),
            else => {},
        },
        90 => switch (slot) {
            6 => try putOn(obj, &gen.IID_IPanel, gen.IPanel_Vtbl, "put_BackgroundTransition", tmpl),
            7 => try putOn(obj, &gen.IID_IPanel, gen.IPanel_Vtbl, "put_ChildrenTransitions", tmpl),
            11 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        91 => switch (slot) {
            5 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        92 => switch (slot) {
            7 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            else => {},
        },
        97 => switch (slot) {
            2 => try putOn(obj, &gen.IID_IGeometry, gen.IGeometry_Vtbl, "put_Transform", tmpl),
            else => {},
        },
        98 => switch (slot) {
            3 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            12 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashArray", tmpl),
            else => {},
        },
        99 => switch (slot) {
            7 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            16 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashArray", tmpl),
            else => {},
        },
        100 => switch (slot) {
            4 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            13 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashArray", tmpl),
            else => {},
        },
        101 => switch (slot) {
            5 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            14 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashArray", tmpl),
            else => {},
        },
        102 => switch (slot) {
            5 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            14 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashArray", tmpl),
            else => {},
        },
        103 => switch (slot) {
            5 => try putOn(obj, &gen.IID_IFrameworkElement, gen.IFrameworkElement_Vtbl, "put_Resources", tmpl),
            14 => try putOn(obj, &gen.IID_IShape, gen.IShape_Vtbl, "put_StrokeDashArray", tmpl),
            else => {},
        },
        else => {},
    }
}

pub fn uriSetter(index: usize, slot: usize) ?[]const u8 {
    return switch (index) {
        1 => switch (slot) {
            11 => "DefaultStyleResourceUri",
            else => null,
        },
        2 => switch (slot) {
            20 => "DefaultStyleResourceUri",
            else => null,
        },
        3 => switch (slot) {
            10 => "DefaultStyleResourceUri",
            else => null,
        },
        4 => switch (slot) {
            16 => "DefaultStyleResourceUri",
            else => null,
        },
        5 => switch (slot) {
            23 => "DefaultStyleResourceUri",
            else => null,
        },
        6 => switch (slot) {
            26 => "DefaultStyleResourceUri",
            else => null,
        },
        10 => switch (slot) {
            9 => "DefaultStyleResourceUri",
            else => null,
        },
        11 => switch (slot) {
            25 => "DefaultStyleResourceUri",
            else => null,
        },
        12 => switch (slot) {
            81 => "DefaultStyleResourceUri",
            else => null,
        },
        14 => switch (slot) {
            27 => "DefaultStyleResourceUri",
            else => null,
        },
        15 => switch (slot) {
            27 => "DefaultStyleResourceUri",
            else => null,
        },
        16 => switch (slot) {
            19 => "DefaultStyleResourceUri",
            else => null,
        },
        18 => switch (slot) {
            29 => "DefaultStyleResourceUri",
            else => null,
        },
        20 => switch (slot) {
            22 => "DefaultStyleResourceUri",
            else => null,
        },
        21 => switch (slot) {
            13 => "DefaultStyleResourceUri",
            else => null,
        },
        22 => switch (slot) {
            14 => "DefaultStyleResourceUri",
            else => null,
        },
        23 => switch (slot) {
            18 => "DefaultStyleResourceUri",
            else => null,
        },
        27 => switch (slot) {
            14 => "DefaultStyleResourceUri",
            else => null,
        },
        29 => switch (slot) {
            36 => "DefaultStyleResourceUri",
            else => null,
        },
        30 => switch (slot) {
            38 => "DefaultStyleResourceUri",
            else => null,
        },
        31 => switch (slot) {
            14 => "DefaultStyleResourceUri",
            else => null,
        },
        34 => switch (slot) {
            8 => "DefaultStyleResourceUri",
            else => null,
        },
        35 => switch (slot) {
            17 => "DefaultStyleResourceUri",
            else => null,
        },
        37 => switch (slot) {
            12 => "DefaultStyleResourceUri",
            else => null,
        },
        38 => switch (slot) {
            12 => "DefaultStyleResourceUri",
            else => null,
        },
        41 => switch (slot) {
            12 => "DefaultStyleResourceUri",
            else => null,
        },
        42 => switch (slot) {
            7 => "DefaultStyleResourceUri",
            else => null,
        },
        43 => switch (slot) {
            8 => "DefaultStyleResourceUri",
            else => null,
        },
        45 => switch (slot) {
            10 => "DefaultStyleResourceUri",
            else => null,
        },
        46 => switch (slot) {
            7 => "DefaultStyleResourceUri",
            else => null,
        },
        47 => switch (slot) {
            9 => "DefaultStyleResourceUri",
            else => null,
        },
        48 => switch (slot) {
            36 => "DefaultStyleResourceUri",
            else => null,
        },
        49 => switch (slot) {
            19 => "DefaultStyleResourceUri",
            else => null,
        },
        50 => switch (slot) {
            12 => "DefaultStyleResourceUri",
            else => null,
        },
        51 => switch (slot) {
            26 => "DefaultStyleResourceUri",
            else => null,
        },
        52 => switch (slot) {
            21 => "DefaultStyleResourceUri",
            else => null,
        },
        54 => switch (slot) {
            17 => "DefaultStyleResourceUri",
            else => null,
        },
        55 => switch (slot) {
            18 => "DefaultStyleResourceUri",
            else => null,
        },
        56 => switch (slot) {
            37 => "DefaultStyleResourceUri",
            else => null,
        },
        58 => switch (slot) {
            15 => "DefaultStyleResourceUri",
            else => null,
        },
        59 => switch (slot) {
            11 => "DefaultStyleResourceUri",
            else => null,
        },
        60 => switch (slot) {
            11 => "DefaultStyleResourceUri",
            else => null,
        },
        61 => switch (slot) {
            7 => "DefaultStyleResourceUri",
            else => null,
        },
        62 => switch (slot) {
            14 => "DefaultStyleResourceUri",
            else => null,
        },
        63 => switch (slot) {
            12 => "DefaultStyleResourceUri",
            else => null,
        },
        64 => switch (slot) {
            14 => "DefaultStyleResourceUri",
            else => null,
        },
        66 => switch (slot) {
            30 => "DefaultStyleResourceUri",
            else => null,
        },
        69 => switch (slot) {
            23 => "DefaultStyleResourceUri",
            else => null,
        },
        70 => switch (slot) {
            9 => "DefaultStyleResourceUri",
            else => null,
        },
        71 => switch (slot) {
            9 => "DefaultStyleResourceUri",
            else => null,
        },
        72 => switch (slot) {
            12 => "DefaultStyleResourceUri",
            else => null,
        },
        73 => switch (slot) {
            14 => "DefaultStyleResourceUri",
            else => null,
        },
        74 => switch (slot) {
            12 => "DefaultStyleResourceUri",
            else => null,
        },
        75 => switch (slot) {
            13 => "DefaultStyleResourceUri",
            else => null,
        },
        77 => switch (slot) {
            15 => "DefaultStyleResourceUri",
            else => null,
        },
        82 => switch (slot) {
            24 => "DefaultStyleResourceUri",
            else => null,
        },
        83 => switch (slot) {
            30 => "DefaultStyleResourceUri",
            else => null,
        },
        84 => switch (slot) {
            14 => "DefaultStyleResourceUri",
            else => null,
        },
        85 => switch (slot) {
            13 => "DefaultStyleResourceUri",
            else => null,
        },
        86 => switch (slot) {
            11 => "DefaultStyleResourceUri",
            else => null,
        },
        87 => switch (slot) {
            13 => "DefaultStyleResourceUri",
            else => null,
        },
        88 => switch (slot) {
            16 => "DefaultStyleResourceUri",
            else => null,
        },
        89 => switch (slot) {
            16 => "DefaultStyleResourceUri",
            else => null,
        },
        else => null,
    };
}

pub fn putUri(obj: *anyopaque, index: usize, slot: usize, uri: ?*anyopaque) !void {
    switch (index) {
        1 => switch (slot) {
            11 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        2 => switch (slot) {
            20 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        3 => switch (slot) {
            10 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        4 => switch (slot) {
            16 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        5 => switch (slot) {
            23 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        6 => switch (slot) {
            26 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        10 => switch (slot) {
            9 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        11 => switch (slot) {
            25 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        12 => switch (slot) {
            81 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        14 => switch (slot) {
            27 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        15 => switch (slot) {
            27 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        16 => switch (slot) {
            19 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        18 => switch (slot) {
            29 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        20 => switch (slot) {
            22 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        21 => switch (slot) {
            13 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        22 => switch (slot) {
            14 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        23 => switch (slot) {
            18 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        27 => switch (slot) {
            14 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        29 => switch (slot) {
            36 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        30 => switch (slot) {
            38 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        31 => switch (slot) {
            14 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        34 => switch (slot) {
            8 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        35 => switch (slot) {
            17 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        37 => switch (slot) {
            12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        38 => switch (slot) {
            12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        41 => switch (slot) {
            12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        42 => switch (slot) {
            7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        43 => switch (slot) {
            8 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        45 => switch (slot) {
            10 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        46 => switch (slot) {
            7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        47 => switch (slot) {
            9 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        48 => switch (slot) {
            36 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        49 => switch (slot) {
            19 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        50 => switch (slot) {
            12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        51 => switch (slot) {
            26 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        52 => switch (slot) {
            21 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        54 => switch (slot) {
            17 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        55 => switch (slot) {
            18 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        56 => switch (slot) {
            37 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        58 => switch (slot) {
            15 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        59 => switch (slot) {
            11 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        60 => switch (slot) {
            11 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        61 => switch (slot) {
            7 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        62 => switch (slot) {
            14 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        63 => switch (slot) {
            12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        64 => switch (slot) {
            14 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        66 => switch (slot) {
            30 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        69 => switch (slot) {
            23 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        70 => switch (slot) {
            9 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        71 => switch (slot) {
            9 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        72 => switch (slot) {
            12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        73 => switch (slot) {
            14 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        74 => switch (slot) {
            12 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        75 => switch (slot) {
            13 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        77 => switch (slot) {
            15 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        82 => switch (slot) {
            24 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        83 => switch (slot) {
            30 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        84 => switch (slot) {
            14 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        85 => switch (slot) {
            13 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        86 => switch (slot) {
            11 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        87 => switch (slot) {
            13 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        88 => switch (slot) {
            16 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        89 => switch (slot) {
            16 => try putOn(obj, &gen.IID_IControl, gen.IControl_Vtbl, "put_DefaultStyleResourceUri", uri),
            else => {},
        },
        else => {},
    }
}

pub fn commandSetter(index: usize, slot: usize) ?[]const u8 {
    return switch (index) {
        2 => switch (slot) {
            22 => "Command",
            else => null,
        },
        4 => switch (slot) {
            18 => "Command",
            else => null,
        },
        5 => switch (slot) {
            25 => "Command",
            else => null,
        },
        21 => switch (slot) {
            15 => "Command",
            else => null,
        },
        31 => switch (slot) {
            16 => "Command",
            else => null,
        },
        35 => switch (slot) {
            19 => "CloseButtonCommand",
            else => null,
        },
        45 => switch (slot) {
            12 => "Command",
            else => null,
        },
        58 => switch (slot) {
            17 => "Command",
            else => null,
        },
        63 => switch (slot) {
            14 => "Command",
            else => null,
        },
        73 => switch (slot) {
            1 => "Command",
            else => null,
        },
        74 => switch (slot) {
            14 => "Command",
            else => null,
        },
        82 => switch (slot) {
            26 => "AddTabButtonCommand",
            else => null,
        },
        86 => switch (slot) {
            13 => "Command",
            else => null,
        },
        87 => switch (slot) {
            15 => "Command",
            else => null,
        },
        94 => switch (slot) {
            4 => "Command",
            else => null,
        },
        95 => switch (slot) {
            3 => "Command",
            else => null,
        },
        else => null,
    };
}

pub fn fontFamilySetter(index: usize, slot: usize) ?[]const u8 {
    return switch (index) {
        12 => switch (slot) {
            77 => "DayItemFontFamily",
            78 => "FirstOfMonthLabelFontFamily",
            79 => "FirstOfYearDecadeLabelFontFamily",
            80 => "MonthYearItemFontFamily",
            else => null,
        },
        25 => switch (slot) {
            8 => "FontFamily",
            else => null,
        },
        else => null,
    };
}

pub fn putFontFamily(obj: *anyopaque, index: usize, slot: usize, ff: *anyopaque) !void {
    switch (index) {
        12 => switch (slot) {
            77 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_DayItemFontFamily", ff),
            78 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_FirstOfMonthLabelFontFamily", ff),
            79 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_FirstOfYearDecadeLabelFontFamily", ff),
            80 => try putOn(obj, &gen.IID_ICalendarView, gen.ICalendarView_Vtbl, "put_MonthYearItemFontFamily", ff),
            else => {},
        },
        25 => switch (slot) {
            8 => try putOn(obj, &gen.IID_IFontIcon, gen.IFontIcon_Vtbl, "put_FontFamily", ff),
            else => {},
        },
        else => {},
    }
}

pub fn iconSetter(index: usize, slot: usize) ?[]const u8 {
    return switch (index) {
        2 => switch (slot) {
            18 => "Icon",
            else => null,
        },
        5 => switch (slot) {
            21 => "Icon",
            else => null,
        },
        45 => switch (slot) {
            13 => "Icon",
            else => null,
        },
        63 => switch (slot) {
            15 => "Icon",
            else => null,
        },
        71 => switch (slot) {
            12 => "Icon",
            else => null,
        },
        74 => switch (slot) {
            15 => "Icon",
            else => null,
        },
        86 => switch (slot) {
            14 => "Icon",
            else => null,
        },
        else => null,
    };
}

pub fn putIcon(obj: *anyopaque, index: usize, slot: usize, icon: *anyopaque) !void {
    switch (index) {
        2 => switch (slot) {
            18 => try putOn(obj, &gen.IID_IAppBarButton, gen.IAppBarButton_Vtbl, "put_Icon", icon),
            else => {},
        },
        5 => switch (slot) {
            21 => try putOn(obj, &gen.IID_IAppBarToggleButton, gen.IAppBarToggleButton_Vtbl, "put_Icon", icon),
            else => {},
        },
        45 => switch (slot) {
            13 => try putOn(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl, "put_Icon", icon),
            else => {},
        },
        63 => switch (slot) {
            15 => try putOn(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl, "put_Icon", icon),
            else => {},
        },
        71 => switch (slot) {
            12 => try putOn(obj, &gen.IID_ISelectorBarItem, gen.ISelectorBarItem_Vtbl, "put_Icon", icon),
            else => {},
        },
        74 => switch (slot) {
            15 => try putOn(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl, "put_Icon", icon),
            else => {},
        },
        86 => switch (slot) {
            14 => try putOn(obj, &gen.IID_IMenuFlyoutItem, gen.IMenuFlyoutItem_Vtbl, "put_Icon", icon),
            else => {},
        },
        else => {},
    }
}

pub fn iconSourceSetter(index: usize, slot: usize) ?[]const u8 {
    return switch (index) {
        34 => switch (slot) {
            10 => "IconSource",
            else => null,
        },
        35 => switch (slot) {
            20 => "IconSource",
            else => null,
        },
        83 => switch (slot) {
            18 => "IconSource",
            else => null,
        },
        85 => switch (slot) {
            15 => "IconSource",
            else => null,
        },
        94 => switch (slot) {
            3 => "IconSource",
            else => null,
        },
        95 => switch (slot) {
            4 => "IconSource",
            else => null,
        },
        else => null,
    };
}

pub fn putIconSource(obj: *anyopaque, index: usize, slot: usize, icon_source: *anyopaque) !void {
    switch (index) {
        34 => switch (slot) {
            10 => try putOn(obj, &gen.IID_IInfoBadge, gen.IInfoBadge_Vtbl, "put_IconSource", icon_source),
            else => {},
        },
        35 => switch (slot) {
            20 => try putOn(obj, &gen.IID_IInfoBar, gen.IInfoBar_Vtbl, "put_IconSource", icon_source),
            else => {},
        },
        83 => switch (slot) {
            18 => try putOn(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl, "put_IconSource", icon_source),
            else => {},
        },
        85 => switch (slot) {
            15 => try putOn(obj, &gen.IID_ITitleBar, gen.ITitleBar_Vtbl, "put_IconSource", icon_source),
            else => {},
        },
        94 => switch (slot) {
            3 => try putOn(obj, &gen.IID_IXamlUICommand, gen.IXamlUICommand_Vtbl, "put_IconSource", icon_source),
            else => {},
        },
        95 => switch (slot) {
            4 => try putOn(obj, &gen.IID_IXamlUICommand, gen.IXamlUICommand_Vtbl, "put_IconSource", icon_source),
            else => {},
        },
        else => {},
    }
}

pub fn elementRefSetter(index: usize, slot: usize) ?[]const u8 {
    return switch (index) {
        17 => switch (slot) {
            9 => "XamlRoot",
            10 => "OverlayInputPassThroughElement",
            else => null,
        },
        24 => switch (slot) {
            11 => "XamlRoot",
            12 => "OverlayInputPassThroughElement",
            else => null,
        },
        29 => switch (slot) {
            39 => "SemanticZoomOwner",
            else => null,
        },
        30 => switch (slot) {
            41 => "SemanticZoomOwner",
            else => null,
        },
        36 => switch (slot) {
            9 => "ItemTransitionProvider",
            else => null,
        },
        37 => switch (slot) {
            14 => "ItemTransitionProvider",
            15 => "VerticalScrollController",
            else => null,
        },
        41 => switch (slot) {
            14 => "PosterSource",
            15 => "TransportControls",
            else => null,
        },
        44 => switch (slot) {
            7 => "XamlRoot",
            8 => "OverlayInputPassThroughElement",
            else => null,
        },
        64 => switch (slot) {
            16 => "ItemInfo",
            else => null,
        },
        67 => switch (slot) {
            28 => "OverflowContentTarget",
            29 => "SelectionFlyout",
            else => null,
        },
        71 => switch (slot) {
            11 => "Child",
            else => null,
        },
        83 => switch (slot) {
            3 => "Target",
            else => null,
        },
        88 => switch (slot) {
            18 => "PlacementTarget",
            else => null,
        },
        else => null,
    };
}

pub fn putElementRef(obj: *anyopaque, index: usize, slot: usize, target: ?*anyopaque) !void {
    switch (index) {
        17 => switch (slot) {
            9 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_XamlRoot", target),
            10 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_OverlayInputPassThroughElement", target),
            else => {},
        },
        24 => switch (slot) {
            11 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_XamlRoot", target),
            12 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_OverlayInputPassThroughElement", target),
            else => {},
        },
        29 => switch (slot) {
            39 => try putOn(obj, &gen.IID_ISemanticZoomInformation, gen.ISemanticZoomInformation_Vtbl, "put_SemanticZoomOwner", target),
            else => {},
        },
        30 => switch (slot) {
            41 => try putOn(obj, &gen.IID_ISemanticZoomInformation, gen.ISemanticZoomInformation_Vtbl, "put_SemanticZoomOwner", target),
            else => {},
        },
        36 => switch (slot) {
            9 => try putOn(obj, &gen.IID_IItemsRepeater2, gen.IItemsRepeater2_Vtbl, "put_ItemTransitionProvider", target),
            else => {},
        },
        37 => switch (slot) {
            14 => try putOn(obj, &gen.IID_IItemsView, gen.IItemsView_Vtbl, "put_ItemTransitionProvider", target),
            15 => try putOn(obj, &gen.IID_IItemsView, gen.IItemsView_Vtbl, "put_VerticalScrollController", target),
            else => {},
        },
        41 => switch (slot) {
            14 => try putOn(obj, &gen.IID_IMediaPlayerElement, gen.IMediaPlayerElement_Vtbl, "put_PosterSource", target),
            15 => try putOn(obj, &gen.IID_IMediaPlayerElement, gen.IMediaPlayerElement_Vtbl, "put_TransportControls", target),
            else => {},
        },
        44 => switch (slot) {
            7 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_XamlRoot", target),
            8 => try putOn(obj, &gen.IID_IFlyoutBase, gen.IFlyoutBase_Vtbl, "put_OverlayInputPassThroughElement", target),
            else => {},
        },
        64 => switch (slot) {
            16 => try putOn(obj, &gen.IID_IRatingControl, gen.IRatingControl_Vtbl, "put_ItemInfo", target),
            else => {},
        },
        67 => switch (slot) {
            28 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_OverflowContentTarget", target),
            29 => try putOn(obj, &gen.IID_IRichTextBlock, gen.IRichTextBlock_Vtbl, "put_SelectionFlyout", target),
            else => {},
        },
        71 => switch (slot) {
            11 => try putOn(obj, &gen.IID_IItemContainer, gen.IItemContainer_Vtbl, "put_Child", target),
            else => {},
        },
        83 => switch (slot) {
            3 => try putOn(obj, &gen.IID_ITeachingTip, gen.ITeachingTip_Vtbl, "put_Target", target),
            else => {},
        },
        88 => switch (slot) {
            18 => try putOn(obj, &gen.IID_IToolTip, gen.IToolTip_Vtbl, "put_PlacementTarget", target),
            else => {},
        },
        else => {},
    }
}

pub fn selectorSetter(index: usize, slot: usize) ?[]const u8 {
    return switch (index) {
        2 => switch (slot) {
            19 => "ContentTemplateSelector",
            else => null,
        },
        4 => switch (slot) {
            15 => "ContentTemplateSelector",
            else => null,
        },
        5 => switch (slot) {
            22 => "ContentTemplateSelector",
            else => null,
        },
        6 => switch (slot) {
            28 => "ItemTemplateSelector",
            else => null,
        },
        15 => switch (slot) {
            29 => "ItemTemplateSelector",
            else => null,
        },
        16 => switch (slot) {
            18 => "ContentTemplateSelector",
            else => null,
        },
        18 => switch (slot) {
            28 => "ContentTemplateSelector",
            else => null,
        },
        19 => switch (slot) {
            18 => "ContentTemplateSelector",
            else => null,
        },
        21 => switch (slot) {
            12 => "ContentTemplateSelector",
            else => null,
        },
        22 => switch (slot) {
            13 => "ContentTemplateSelector",
            16 => "HeaderTemplateSelector",
            else => null,
        },
        23 => switch (slot) {
            20 => "ItemTemplateSelector",
            else => null,
        },
        27 => switch (slot) {
            13 => "ContentTemplateSelector",
            else => null,
        },
        29 => switch (slot) {
            38 => "ItemTemplateSelector",
            else => null,
        },
        30 => switch (slot) {
            40 => "ItemTemplateSelector",
            else => null,
        },
        31 => switch (slot) {
            13 => "ContentTemplateSelector",
            else => null,
        },
        48 => switch (slot) {
            35 => "ContentTemplateSelector",
            38 => "MenuItemTemplateSelector",
            else => null,
        },
        49 => switch (slot) {
            18 => "ContentTemplateSelector",
            else => null,
        },
        50 => switch (slot) {
            11 => "ContentTemplateSelector",
            else => null,
        },
        56 => switch (slot) {
            39 => "ItemTemplateSelector",
            else => null,
        },
        58 => switch (slot) {
            14 => "ContentTemplateSelector",
            else => null,
        },
        73 => switch (slot) {
            13 => "ContentTemplateSelector",
            else => null,
        },
        77 => switch (slot) {
            14 => "ContentTemplateSelector",
            else => null,
        },
        82 => switch (slot) {
            27 => "TabItemTemplateSelector",
            else => null,
        },
        83 => switch (slot) {
            29 => "ContentTemplateSelector",
            else => null,
        },
        87 => switch (slot) {
            12 => "ContentTemplateSelector",
            else => null,
        },
        88 => switch (slot) {
            15 => "ContentTemplateSelector",
            else => null,
        },
        89 => switch (slot) {
            18 => "ItemTemplateSelector",
            else => null,
        },
        else => null,
    };
}

pub fn putSelector(obj: *anyopaque, index: usize, slot: usize, selector: *anyopaque) !void {
    switch (index) {
        2 => switch (slot) {
            19 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            else => {},
        },
        4 => switch (slot) {
            15 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            else => {},
        },
        5 => switch (slot) {
            22 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            else => {},
        },
        6 => switch (slot) {
            28 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemTemplateSelector", selector),
            else => {},
        },
        15 => switch (slot) {
            29 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemTemplateSelector", selector),
            else => {},
        },
        16 => switch (slot) {
            18 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            else => {},
        },
        18 => switch (slot) {
            28 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            else => {},
        },
        19 => switch (slot) {
            18 => try putOn(obj, &gen.IID_IContentPresenter, gen.IContentPresenter_Vtbl, "put_ContentTemplateSelector", selector),
            else => {},
        },
        21 => switch (slot) {
            12 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            else => {},
        },
        22 => switch (slot) {
            13 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            16 => try putOn(obj, &gen.IID_IExpander, gen.IExpander_Vtbl, "put_HeaderTemplateSelector", selector),
            else => {},
        },
        23 => switch (slot) {
            20 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemTemplateSelector", selector),
            else => {},
        },
        27 => switch (slot) {
            13 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            else => {},
        },
        29 => switch (slot) {
            38 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemTemplateSelector", selector),
            else => {},
        },
        30 => switch (slot) {
            40 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemTemplateSelector", selector),
            else => {},
        },
        31 => switch (slot) {
            13 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            else => {},
        },
        48 => switch (slot) {
            35 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            38 => try putOn(obj, &gen.IID_INavigationView, gen.INavigationView_Vtbl, "put_MenuItemTemplateSelector", selector),
            else => {},
        },
        49 => switch (slot) {
            18 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            else => {},
        },
        50 => switch (slot) {
            11 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            else => {},
        },
        56 => switch (slot) {
            39 => try putOn(obj, &gen.IID_IItemsControl, gen.IItemsControl_Vtbl, "put_ItemTemplateSelector", selector),
            else => {},
        },
        58 => switch (slot) {
            14 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            else => {},
        },
        73 => switch (slot) {
            13 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            else => {},
        },
        77 => switch (slot) {
            14 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            else => {},
        },
        82 => switch (slot) {
            27 => try putOn(obj, &gen.IID_ITabView, gen.ITabView_Vtbl, "put_TabItemTemplateSelector", selector),
            else => {},
        },
        83 => switch (slot) {
            29 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            else => {},
        },
        87 => switch (slot) {
            12 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            else => {},
        },
        88 => switch (slot) {
            15 => try putOn(obj, &gen.IID_IContentControl, gen.IContentControl_Vtbl, "put_ContentTemplateSelector", selector),
            else => {},
        },
        89 => switch (slot) {
            18 => try putOn(obj, &gen.IID_ITreeView2, gen.ITreeView2_Vtbl, "put_ItemTemplateSelector", selector),
            else => {},
        },
        else => {},
    }
}

pub fn descriptorByName(name: []const u8) ?usize {
    const names = [_][]const u8{
        "AnimatedIcon",
        "AnnotatedScrollBar",
        "AppBarButton",
        "AppBarSeparator",
        "ToggleButton",
        "AppBarToggleButton",
        "AutoSuggestBox",
        "BitmapIcon",
        "BitmapIconSource",
        "Border",
        "BreadcrumbBar",
        "CalendarDatePicker",
        "CalendarView",
        "Canvas",
        "ColorPicker",
        "ComboBox",
        "CommandBar",
        "CommandBarFlyout",
        "ContentDialog",
        "ContentPresenter",
        "DatePicker",
        "DropDownButton",
        "Expander",
        "FlipView",
        "Flyout",
        "FontIcon",
        "FontIconSource",
        "Frame",
        "Grid",
        "GridView",
        "GridViewPanel",
        "HyperlinkButton",
        "ImageIcon",
        "ImageIconSource",
        "InfoBadge",
        "InfoBar",
        "ItemsRepeater",
        "ItemsView",
        "MapControl",
        "MapElementsLayer",
        "MapIcon",
        "MediaPlayerElement",
        "MenuBar",
        "MenuBarItem",
        "MenuFlyout",
        "MenuFlyoutItem",
        "MenuFlyoutSeparator",
        "MenuFlyoutSubItem",
        "NavigationView",
        "NavigationViewItem",
        "NavigationViewItemHeader",
        "NumberBox",
        "PasswordBox",
        "PathIcon",
        "PersonPicture",
        "PipsPager",
        "Pivot",
        "Popup",
        "RepeatButton",
        "ScrollBar",
        "ProgressBar",
        "ProgressRing",
        "RadioButtons",
        "RadioMenuFlyoutItem",
        "RatingControl",
        "RelativePanel",
        "RichEditBox",
        "RichTextBlock",
        "RichTextBlockOverflow",
        "ScrollView",
        "SelectorBar",
        "SelectorBarItem",
        "SemanticZoom",
        "SplitButton",
        "SplitMenuFlyoutItem",
        "SplitView",
        "StackPanel",
        "SwipeControl",
        "SwipeItem",
        "SwipeItems",
        "SymbolIcon",
        "SystemBackdropElement",
        "TabView",
        "TeachingTip",
        "TimePicker",
        "TitleBar",
        "ToggleMenuFlyoutItem",
        "ToggleSplitButton",
        "ToolTip",
        "TreeView",
        "VariableSizedWrapGrid",
        "Viewbox",
        "WebView2",
        "KeyboardAccelerator",
        "XamlUICommand",
        "StandardUICommand",
        "AcrylicBrush",
        "GeometryGroup",
        "Ellipse",
        "Line",
        "Path",
        "Polygon",
        "Polyline",
        "Rectangle",
    };
    for (names, 0..) |n, i| if (std.mem.eql(u8, n, name)) return i;
    return null;
}

fn activateInstance(allocator: std.mem.Allocator, class_id: []const u8) !*anyopaque {
    var hs = try hstring.HString.initUtf8(allocator, class_id);
    defer hs.deinit();
    var raw: *w.system.win_rt.IInspectable = undefined;
    try abi.check(core.RoActivateInstance(hs.handle, &raw));
    return @ptrCast(raw);
}

fn activateComposable(allocator: std.mem.Allocator, class_id: []const u8, factory_iid: *const abi.Guid, comptime FactoryVtbl: type) !*anyopaque {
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

fn queryInterface(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type) !abi.ComPtr(Vtbl) {
    const base = abi.ComPtr(abi.IInspectable_Vtbl).init(obj, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, iid, &out));
    return abi.ComPtr(Vtbl).init(out, abi.currentThreadId());
}

fn putOn(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type, comptime name: []const u8, arg: anytype) !void {
    var iface = try queryInterface(obj, iid, Vtbl);
    defer iface.deinit();
    const f = @field(iface.vtbl, name);
    try abi.check(f(iface.ptr, arg));
}

fn putTypedChild(obj: *anyopaque, iid: *const abi.Guid, comptime Vtbl: type, comptime name: []const u8, child: ?*anyopaque, child_iid: *const abi.Guid, comptime ChildVtbl: type) !void {
    if (child) |c| {
        var iface = try queryInterface(c, child_iid, ChildVtbl);
        defer iface.deinit();
        try putOn(obj, iid, Vtbl, name, iface.ptr);
    } else {
        try putOn(obj, iid, Vtbl, name, null);
    }
}

fn releaseObject(ptr: *anyopaque) void {
    const slot: *const *const abi.IUnknown_Vtbl = @ptrCast(@alignCast(ptr));
    const unknown: *const abi.IUnknown_Vtbl = @ptrCast(slot.*);
    _ = unknown.Release(ptr);
}

const IID_IPropertyValueStatics = abi.Guid.initString("629bdbc8-d932-4ff4-96b9-8d96c5c1e858");
const PropertyValueStaticsVtbl = extern struct {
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
fn boxString(allocator: std.mem.Allocator, s: []const u8) !*anyopaque {
    var cid = try hstring.HString.initUtf8(allocator, "Windows.Foundation.PropertyValue");
    defer cid.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &IID_IPropertyValueStatics, &raw));
    var f = abi.ComPtr(PropertyValueStaticsVtbl).init(raw, abi.currentThreadId());
    defer f.deinit();
    var hs = try hstring.HString.initUtf8(allocator, s);
    defer hs.deinit();
    var out: ?*anyopaque = null;
    try abi.check(f.vtbl.CreateString(f.ptr, hs.handle, &out));
    return out.?;
}
fn boxBool(allocator: std.mem.Allocator, v: bool) !*anyopaque {
    var cid = try hstring.HString.initUtf8(allocator, "Windows.Foundation.PropertyValue");
    defer cid.deinit();
    var raw: *anyopaque = undefined;
    try abi.check(core.RoGetActivationFactory(cid.handle, &IID_IPropertyValueStatics, &raw));
    var f = abi.ComPtr(PropertyValueStaticsVtbl).init(raw, abi.currentThreadId());
    defer f.deinit();
    var out: ?*anyopaque = null;
    try abi.check(f.vtbl.CreateBoolean(f.ptr, v, &out));
    return out.?;
}

fn boxBoolIref(allocator: std.mem.Allocator, v: bool) !*anyopaque {
    const boxed = try boxBool(allocator, v);
    defer releaseObject(boxed);
    var base = abi.ComPtr(abi.IInspectable_Vtbl).init(boxed, abi.currentThreadId());
    var out: *anyopaque = undefined;
    try abi.check(base.vtbl.base.QueryInterface(base.ptr, &iref.IID_IReference_Boolean, &out));
    return out;
}

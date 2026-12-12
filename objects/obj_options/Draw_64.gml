var _gui_width = display_get_gui_width();
var _gui_height = display_get_gui_height();

var _mouse_x = device_mouse_x_to_gui(0);
var _mouse_y = device_mouse_y_to_gui(0);

draw_set_alpha(1);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

// ==================================
// BACKGROUND
// ==================================

draw_night_background(background_timer);

// ==================================
// MAIN OPTIONS PANEL
// ==================================

draw_set_color(make_color_rgb(5, 10, 30));

draw_roundrect(
    panel_left,
    18,
    panel_right,
    _gui_height - 6,
    false
);

draw_set_color(make_color_rgb(65, 115, 195));

draw_roundrect(
    panel_left,
    12,
    panel_right,
    _gui_height - 12,
    false
);

draw_set_color(make_color_rgb(12, 25, 60));

draw_roundrect(
    panel_left + 3,
    15,
    panel_right - 3,
    _gui_height - 15,
    false
);

draw_set_color(make_color_rgb(40, 75, 135));

draw_roundrect(
    panel_left + 9,
    21,
    panel_right - 9,
    _gui_height - 21,
    true
);

// ==================================
// TITLE
// ==================================

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

draw_set_color(make_color_rgb(155, 200, 255));

draw_text_transformed(
    _gui_width * 0.5,
    31,
    "OPTIONS",
    1.5,
    1.5,
    0
);

draw_set_color(make_color_rgb(65, 120, 200));

draw_rectangle(
    panel_left + 25,
    51,
    panel_right - 25,
    53,
    false
);

// ==================================
// FULLSCREEN
// ==================================

var _fullscreen_label_x = panel_left + 20;

var _fullscreen_label_width = max(
    1,
    fullscreen_button_left - _fullscreen_label_x - 12
);

var _fullscreen_label_scale = min(
    1,
    _fullscreen_label_width / max(1, string_width("FULLSCREEN"))
);

draw_set_halign(fa_left);
draw_set_color(make_color_rgb(205, 225, 255));

draw_text_transformed(
    _fullscreen_label_x,
    82,
    "FULLSCREEN",
    _fullscreen_label_scale,
    _fullscreen_label_scale,
    0
);

var _fs_hover = point_in_rectangle(
    _mouse_x,
    _mouse_y,
    fullscreen_button_left,
    fullscreen_button_top,
    fullscreen_button_right,
    fullscreen_button_bottom
);

draw_option_button(
    fullscreen_button_left,
    fullscreen_button_top,
    fullscreen_button_right,
    fullscreen_button_bottom,
    global.fullscreen_enabled ? "ON" : "OFF",
    _fs_hover || keyboard_focus == 0
);

// ==================================
// MASTER VOLUME
// ==================================

var _volume_percentage =
    string(round(global.master_volume * 100)) + "%";

var _volume_label = "VOLUME " + _volume_percentage;

var _volume_label_x = panel_left + 20;

var _volume_label_width = max(
    1,
    volume_slider_left - _volume_label_x - 12
);

var _volume_label_scale = min(
    1,
    _volume_label_width / max(1, string_width(_volume_label))
);

draw_set_halign(fa_left);
draw_set_color(make_color_rgb(205, 225, 255));

draw_text_transformed(
    _volume_label_x,
    volume_slider_y,
    _volume_label,
    _volume_label_scale,
    _volume_label_scale,
    0
);

// Slider dimensions
var _slider_left = volume_slider_left;
var _slider_right = volume_slider_right;
var _slider_y = volume_slider_y;

var _slider_width = max(
    1,
    _slider_right - _slider_left
);

var _knob_x =
    _slider_left + _slider_width * global.master_volume;

// Slider shadow
draw_set_color(make_color_rgb(5, 12, 35));

draw_roundrect(
    _slider_left,
    _slider_y - 5,
    _slider_right,
    _slider_y + 5,
    false
);

// Slider border
draw_set_color(
    keyboard_focus == 1
    ? make_color_rgb(120, 195, 255)
    : make_color_rgb(55, 100, 175)
);

draw_roundrect(
    _slider_left,
    _slider_y - 4,
    _slider_right,
    _slider_y + 4,
    false
);

// Dark track
draw_set_color(make_color_rgb(13, 29, 65));

draw_roundrect(
    _slider_left + 2,
    _slider_y - 2,
    _slider_right - 2,
    _slider_y + 2,
    false
);

// Filled track
if (global.master_volume > 0.015)
{
    draw_set_color(make_color_rgb(65, 145, 235));

    draw_roundrect(
        _slider_left + 2,
        _slider_y - 2,
        max(_slider_left + 3, _knob_x),
        _slider_y + 2,
        false
    );
}

// Slider markers
for (var i = 0; i <= 4; i++)
{
    var _marker_x =
        _slider_left + _slider_width * (i / 4);

    draw_set_color(make_color_rgb(125, 165, 210));

    draw_rectangle(
        _marker_x - 1,
        _slider_y - 9,
        _marker_x + 1,
        _slider_y - 6,
        false
    );
}

// Knob shadow
draw_set_color(make_color_rgb(5, 12, 35));

draw_circle(
    _knob_x,
    _slider_y + 2,
    keyboard_focus == 1 ? 11 : 9,
    false
);

// Knob outline
draw_set_color(make_color_rgb(95, 160, 235));

draw_circle(
    _knob_x,
    _slider_y,
    keyboard_focus == 1 ? 10 : 8,
    false
);

// Knob center
draw_set_color(make_color_rgb(210, 230, 255));

draw_circle(
    _knob_x,
    _slider_y,
    5,
    false
);

// ==================================
// PLAYER CONTROLS
// ==================================

var _pc_left = panel_left + 20;

var _pc_available = max(
    1,
    reset_button_left - _pc_left - 12
);

var _pc_scale = min(
    1,
    _pc_available / max(1, string_width("PLAYER CONTROLS"))
);

draw_set_halign(fa_left);
draw_set_color(make_color_rgb(155, 200, 255));

draw_text_transformed(
    _pc_left,
    158,
    "PLAYER CONTROLS",
    _pc_scale,
    _pc_scale,
    0
);

// ==================================
// RESET BUTTON
// ==================================

var _reset_hover = point_in_rectangle(
    _mouse_x,
    _mouse_y,
    reset_button_left,
    reset_button_top,
    reset_button_right,
    reset_button_bottom
);

draw_option_button(
    reset_button_left,
    reset_button_top,
    reset_button_right,
    reset_button_bottom,
    "RESET",
    _reset_hover || keyboard_focus == 2
);

// ==================================
// COLUMN HEADINGS
// ==================================

var _primary_center_x =
    (primary_button_left[0] + primary_button_right[0]) * 0.5;

var _secondary_center_x =
    (secondary_button_left[0] + secondary_button_right[0]) * 0.5;

var _column_width =
    primary_button_right[0] - primary_button_left[0];

var _primary_header_scale = min(
    0.8,
    max(0, (_column_width - 12) / max(1, string_width("PRIMARY")))
);

var _secondary_header_scale = min(
    0.8,
    max(0, (_column_width - 12) / max(1, string_width("SECONDARY")))
);

// Action heading
draw_set_halign(fa_left);
draw_set_color(make_color_rgb(130, 180, 245));

draw_text(
    panel_left + 20,
    184,
    "ACTION"
);

// Primary heading
draw_set_halign(fa_center);

draw_text_transformed(
    _primary_center_x,
    184,
    "PRIMARY",
    _primary_header_scale,
    _primary_header_scale,
    0
);

// Secondary heading
draw_text_transformed(
    _secondary_center_x,
    184,
    "SECONDARY",
    _secondary_header_scale,
    _secondary_header_scale,
    0
);

// Header separators
draw_set_color(make_color_rgb(45, 80, 140));

draw_rectangle(
    primary_button_left[0],
    191,
    primary_button_right[0],
    192,
    false
);

draw_rectangle(
    secondary_button_left[0],
    191,
    secondary_button_right[0],
    192,
    false
);

// ==================================
// CONTROL ROWS
// ==================================

for (var i = 0; i < 5; i++)
{
    var _row_y =
        (primary_button_top[i] + primary_button_bottom[i]) * 0.5;

    var _primary_focus = 3 + i * 2;
    var _secondary_focus = 4 + i * 2;

    // ACTION LABEL
    var _action_x = panel_left + 20;

    var _action_available = max(
        1,
        primary_button_left[i] - _action_x - 12
    );

    var _action_scale = min(
        1,
        _action_available / max(1, string_width(control_labels[i]))
    );

    draw_set_halign(fa_left);
    draw_set_color(make_color_rgb(210, 230, 255));

    draw_text_transformed(
        _action_x,
        _row_y,
        control_labels[i],
        _action_scale,
        _action_scale,
        0
    );

    // PRIMARY KEY
    var _primary_hover = point_in_rectangle(
        _mouse_x,
        _mouse_y,
        primary_button_left[i],
        primary_button_top[i],
        primary_button_right[i],
        primary_button_bottom[i]
    );

    var _primary_waiting =
        waiting_for == i && waiting_slot == 0;

    var _primary_text = _primary_waiting
        ? "PRESS KEY"
        : key_to_text(global.control_primary[i]);

    draw_option_button(
        primary_button_left[i],
        primary_button_top[i],
        primary_button_right[i],
        primary_button_bottom[i],
        _primary_text,
        _primary_hover ||
        keyboard_focus == _primary_focus ||
        _primary_waiting
    );

    // SECONDARY KEY
    var _secondary_hover = point_in_rectangle(
        _mouse_x,
        _mouse_y,
        secondary_button_left[i],
        secondary_button_top[i],
        secondary_button_right[i],
        secondary_button_bottom[i]
    );

    var _secondary_waiting =
        waiting_for == i && waiting_slot == 1;

    var _secondary_text = _secondary_waiting
        ? "PRESS KEY"
        : key_to_text(global.control_secondary[i]);

    draw_option_button(
        secondary_button_left[i],
        secondary_button_top[i],
        secondary_button_right[i],
        secondary_button_bottom[i],
        _secondary_text,
        _secondary_hover ||
        keyboard_focus == _secondary_focus ||
        _secondary_waiting
    );
}

// ==================================
// BACK BUTTON
// ==================================

var _back_hover = point_in_rectangle(
    _mouse_x,
    _mouse_y,
    back_button_left,
    back_button_top,
    back_button_right,
    back_button_bottom
);

draw_option_button(
    back_button_left,
    back_button_top,
    back_button_right,
    back_button_bottom,
    "BACK",
    _back_hover || keyboard_focus == 13
);

// ==================================
// KEYBOARD INSTRUCTIONS
// ==================================

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

draw_set_color(make_color_rgb(125, 165, 215));

if (waiting_for != -1)
{
    draw_text(
        _gui_width * 0.5,
        _gui_height - 65,
        "PRESS A KEY  -  ESC TO CANCEL"
    );
}

// ==================================
// TRANSITION FADE
// ==================================

if (transition_alpha > 0)
{
    draw_set_alpha(transition_alpha);
    draw_set_color(c_black);

    draw_rectangle(
        0,
        0,
        _gui_width,
        _gui_height,
        false
    );
}

// ==================================
// RESET DRAW SETTINGS
// ==================================

draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
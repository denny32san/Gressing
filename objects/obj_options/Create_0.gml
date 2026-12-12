// ==================================
// CONTROL LABELS
// ==================================

control_labels = [
    "UP",
    "DOWN",
    "LEFT",
    "RIGHT",
    "RUN"
];

// ==================================
// DEFAULT CONTROLS
// ==================================

var _default_primary = [
    ord("W"),
    ord("S"),
    ord("A"),
    ord("D"),
    ord("X")
];

var _default_secondary = [
    vk_up,
    vk_down,
    vk_left,
    vk_right,
    vk_shift
];

if (!variable_global_exists("control_primary"))
{
    global.control_primary = _default_primary;
}

if (!variable_global_exists("control_secondary"))
{
    global.control_secondary = _default_secondary;
}

if (!variable_global_exists("fullscreen_enabled"))
{
    global.fullscreen_enabled = false;
}

// ==================================
// TRANSITIONS
// ==================================

transitioning_out = false;
fading_in = true;

transition_alpha = 1;
transition_speed = 2.2;
target_room = -1;

// ==================================
// ANIMATIONS
// ==================================

background_timer = 0;

// ==================================
// KEY REBINDING
// ==================================

waiting_for = -1;
waiting_slot = -1;

// ==================================
// BUTTON POSITION ARRAYS
// ==================================

primary_button_left = array_create(5, 0);
primary_button_top = array_create(5, 0);
primary_button_right = array_create(5, 0);
primary_button_bottom = array_create(5, 0);

secondary_button_left = array_create(5, 0);
secondary_button_top = array_create(5, 0);
secondary_button_right = array_create(5, 0);
secondary_button_bottom = array_create(5, 0);

// ==================================
// LOAD SETTINGS
// ==================================

ini_open("settings.ini");

global.fullscreen_enabled =
    ini_read_real("Video", "fullscreen", 0) != 0;

var _settings_repaired = false;

for (var i = 0; i < 5; i++)
{
    global.control_primary[i] = ini_read_real(
        "Controls",
        "primary_" + string(i),
        _default_primary[i]
    );

    global.control_secondary[i] = ini_read_real(
        "Controls",
        "secondary_" + string(i),
        _default_secondary[i]
    );

    // Repair invalid keys
    if (global.control_primary[i] <= vk_anykey)
    {
        global.control_primary[i] = _default_primary[i];
        _settings_repaired = true;
    }

    if (global.control_secondary[i] <= vk_anykey)
    {
        global.control_secondary[i] = _default_secondary[i];
        _settings_repaired = true;
    }
}

ini_close();

window_set_fullscreen(global.fullscreen_enabled);

// ==================================
// SAVE SETTINGS FUNCTION
// ==================================

save_settings = function()
{
    ini_open("settings.ini");

    ini_write_real(
        "Video",
        "fullscreen",
        global.fullscreen_enabled ? 1 : 0
    );

    for (var i = 0; i < 5; i++)
    {
        ini_write_real(
            "Controls",
            "primary_" + string(i),
            global.control_primary[i]
        );

        ini_write_real(
            "Controls",
            "secondary_" + string(i),
            global.control_secondary[i]
        );
    }

    ini_close();
};

// Save repaired settings
if (_settings_repaired)
{
    save_settings();
}

// ==================================
// KEY DISPLAY FUNCTION
// ==================================

key_to_text = function(_key)
{
    switch (_key)
    {
        case vk_up:        return "UP";
        case vk_down:      return "DOWN";
        case vk_left:      return "LEFT";
        case vk_right:     return "RIGHT";

        case vk_shift:     return "SHIFT";
        case vk_control:   return "CTRL";
        case vk_alt:       return "ALT";

        case vk_space:     return "SPACE";
        case vk_enter:     return "ENTER";
        case vk_escape:    return "ESC";
        case vk_tab:       return "TAB";
        case vk_backspace: return "BKSP";
        case vk_delete:    return "DEL";

        case vk_insert:    return "INSERT";
        case vk_home:      return "HOME";
        case vk_end:       return "END";
        case vk_pageup:    return "PGUP";
        case vk_pagedown:  return "PGDN";
        case vk_pause:     return "PAUSE";

        case vk_f1:  return "F1";
        case vk_f2:  return "F2";
        case vk_f3:  return "F3";
        case vk_f4:  return "F4";
        case vk_f5:  return "F5";
        case vk_f6:  return "F6";
        case vk_f7:  return "F7";
        case vk_f8:  return "F8";
        case vk_f9:  return "F9";
        case vk_f10: return "F10";
        case vk_f11: return "F11";
        case vk_f12: return "F12";

        case vk_numpad0: return "NUM 0";
        case vk_numpad1: return "NUM 1";
        case vk_numpad2: return "NUM 2";
        case vk_numpad3: return "NUM 3";
        case vk_numpad4: return "NUM 4";
        case vk_numpad5: return "NUM 5";
        case vk_numpad6: return "NUM 6";
        case vk_numpad7: return "NUM 7";
        case vk_numpad8: return "NUM 8";
        case vk_numpad9: return "NUM 9";
    }

    if (_key >= ord("A") && _key <= ord("Z"))
    {
        return chr(_key);
    }

    if (_key >= ord("0") && _key <= ord("9"))
    {
        return chr(_key);
    }

    return "KEY " + string(_key);
};

// ==================================
// BLUE PIXEL-THEMED BUTTON FUNCTION
// ==================================

draw_option_button = function(
    _left,
    _top,
    _right,
    _bottom,
    _label,
    _hover
)
{
    var _width = _right - _left;
    var _center_x = (_left + _right) * 0.5;
    var _center_y = (_top + _bottom) * 0.5;

    // Shadow
    draw_set_color(make_color_rgb(5, 12, 35));

    draw_roundrect(
        _left,
        _top + 5,
        _right,
        _bottom + 5,
        false
    );

    // Outer border
    draw_set_color(
        _hover
        ? make_color_rgb(120, 195, 255)
        : make_color_rgb(55, 100, 175)
    );

    draw_roundrect(
        _left,
        _top,
        _right,
        _bottom,
        false
    );

    // Main panel
    draw_set_color(
        _hover
        ? make_color_rgb(55, 115, 195)
        : make_color_rgb(22, 45, 92)
    );

    draw_roundrect(
        _left + 3,
        _top + 3,
        _right - 3,
        _bottom - 3,
        false
    );

    // Inner border
    draw_set_color(
        _hover
        ? make_color_rgb(140, 200, 255)
        : make_color_rgb(55, 95, 155)
    );

    draw_roundrect(
        _left + 7,
        _top + 7,
        _right - 7,
        _bottom - 7,
        true
    );

    // Top highlight
    draw_set_alpha(0.4);
    draw_set_color(make_color_rgb(155, 205, 255));

    draw_roundrect(
        _left + 11,
        _top + 6,
        _right - 11,
        _top + 10,
        false
    );

    draw_set_alpha(1);

    // Side pixels
    draw_set_color(make_color_rgb(105, 175, 245));

    draw_rectangle(
        _left + 11,
        _center_y - 2,
        _left + 15,
        _center_y + 2,
        false
    );

    draw_rectangle(
        _right - 15,
        _center_y - 2,
        _right - 11,
        _center_y + 2,
        false
    );

    // Fit text inside the button
    var _text_width = string_width(_label);

    var _text_scale = min(
        1,
        (_width - 28) / max(1, _text_width)
    );

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    draw_set_color(
        _hover
        ? make_color_rgb(255, 245, 190)
        : make_color_rgb(210, 230, 255)
    );

    draw_text_transformed(
        _center_x,
        _center_y,
        _label,
        _text_scale,
        _text_scale,
        0
    );
};

// ==================================
// PIXEL ART BACKGROUND FUNCTION
// ==================================

draw_night_background = function(_time)
{
    var _w = display_get_gui_width();
    var _h = display_get_gui_height();

    var _unit = max(2, floor(min(_w, _h) / 180));

    // SKY
    draw_set_alpha(1);

    draw_rectangle_color(
        0, 0, _w, _h,
        make_color_rgb(10, 19, 48),
        make_color_rgb(10, 19, 48),
        make_color_rgb(31, 54, 100),
        make_color_rgb(31, 54, 100),
        false
    );

    // Atmospheric band
    draw_set_alpha(0.22);
    draw_set_color(make_color_rgb(75, 110, 165));

    draw_rectangle(
        0,
        _h * 0.35,
        _w,
        _h * 0.57,
        false
    );

    draw_set_alpha(1);

    // STARS
    for (var i = 0; i < 55; i++)
    {
        var _sx = (i * 137 + 43) mod _w;
        var _sy = (i * 79 + 19) mod max(1, floor(_h * 0.48));

        var _twinkle =
            0.35 + 0.65 * abs(sin(_time * 0.035 + i));

        var _size = (i mod 5 == 0) ? _unit : max(2, _unit * 0.5);

        draw_set_alpha(_twinkle);
        draw_set_color(make_color_rgb(190, 215, 255));

        draw_rectangle(
            _sx,
            _sy,
            _sx + _size,
            _sy + _size,
            false
        );
    }

    draw_set_alpha(1);

    // PIXEL MOON
    var _moon_x = _w * 0.81;
    var _moon_y = _h * 0.19;

    draw_set_alpha(0.07);
    draw_set_color(make_color_rgb(150, 190, 255));
    draw_circle(_moon_x, _moon_y, _unit * 13, false);

    draw_set_alpha(0.12);
    draw_circle(_moon_x, _moon_y, _unit * 9, false);

    draw_set_alpha(1);

    var _moon_rows = [2, 4, 6, 7, 7, 6, 4, 2];

    draw_set_color(make_color_rgb(170, 205, 245));

    for (var r = 0; r < array_length(_moon_rows); r++)
    {
        var _mw = _moon_rows[r] * _unit;

        draw_rectangle(
            _moon_x - _mw * 0.5,
            _moon_y + (r - 4) * _unit,
            _moon_x + _mw * 0.5,
            _moon_y + (r - 3) * _unit,
            false
        );
    }

    draw_set_color(make_color_rgb(215, 230, 255));

    draw_rectangle(
        _moon_x - _unit * 2,
        _moon_y - _unit,
        _moon_x + _unit * 2,
        _moon_y + _unit * 2,
        false
    );

    // DRIFTING PIXEL CLOUDS
    for (var i = 0; i < 4; i++)
    {
        var _cloud_width = _unit * 12;

        var _cloud_x =
            ((_time * (0.25 + i * 0.07) + i * _w * 0.29)
            mod (_w + _cloud_width * 2))
            - _cloud_width;

        var _cloud_y = _h * (0.11 + (i mod 3) * 0.085);

        draw_set_alpha(0.16);
        draw_set_color(make_color_rgb(125, 160, 215));

        draw_rectangle(
            _cloud_x,
            _cloud_y,
            _cloud_x + _unit * 8,
            _cloud_y + _unit * 2,
            false
        );

        draw_rectangle(
            _cloud_x + _unit * 2,
            _cloud_y - _unit * 2,
            _cloud_x + _unit * 9,
            _cloud_y + _unit * 2,
            false
        );

        draw_rectangle(
            _cloud_x + _unit * 7,
            _cloud_y - _unit,
            _cloud_x + _unit * 13,
            _cloud_y + _unit,
            false
        );
    }

    draw_set_alpha(1);

    // DISTANT MOUNTAINS
    var _mountain_x = [
        _w * 0.14,
        _w * 0.49,
        _w * 0.85
    ];

    var _mountain_peak = [
        _h * 0.56,
        _h * 0.50,
        _h * 0.55
    ];

    var _mountain_base = [
        _h * 0.83,
        _h * 0.80,
        _h * 0.84
    ];

    var _mountain_colors = [
        make_color_rgb(43, 67, 117),
        make_color_rgb(36, 58, 105),
        make_color_rgb(29, 49, 94)
    ];

    for (var m = 0; m < 3; m++)
    {
        var _step_h = (_mountain_base[m] - _mountain_peak[m]) / 18;

        draw_set_color(_mountain_colors[m]);

        for (var r = 0; r < 18; r++)
        {
            var _yy = _mountain_peak[m] + r * _step_h;
            var _half_width = r * _w * 0.009;

            draw_rectangle(
                _mountain_x[m] - _half_width,
                _yy,
                _mountain_x[m] + _half_width,
                _yy + _step_h + 1,
                false
            );
        }

        // Snow caps
        draw_set_color(make_color_rgb(125, 155, 195));

        for (var r = 0; r < 4; r++)
        {
            var _yy = _mountain_peak[m] + r * _step_h;
            var _half_width = r * _w * 0.006;

            draw_rectangle(
                _mountain_x[m] - _half_width,
                _yy,
                _mountain_x[m] + _half_width,
                _yy + _step_h,
                false
            );
        }
    }

    // FOREST FLOOR
    draw_set_color(make_color_rgb(16, 35, 68));

    draw_rectangle(
        0,
        _h * 0.82,
        _w,
        _h,
        false
    );

    // PIXEL PINE TREES
    for (var i = 0; i < 12; i++)
    {
        var _side_index = i mod 6;
        var _tree_x;

        if (i < 6)
        {
            _tree_x = _w * (0.025 + _side_index * 0.045);
        }
        else
        {
            _tree_x = _w * (0.975 - _side_index * 0.045);
        }

        var _tree_base = _h * 0.91;
        var _tree_height = _unit * (8 + (_side_index mod 3) * 2);

        draw_set_color(make_color_rgb(65, 54, 58));

        draw_rectangle(
            _tree_x - _unit,
            _tree_base - _unit * 2,
            _tree_x + _unit,
            _tree_base,
            false
        );

        draw_set_color(make_color_rgb(19, 67, 72));

        // IMPORTANT: Do not use "layer" as a variable name.
        for (var _branch_layer = 0; _branch_layer < 4; _branch_layer++)
        {
            var _branch_width = (_branch_layer + 1) * _unit * 2;

            var _branch_y =
                _tree_base - _tree_height + _branch_layer * _unit * 2;

            draw_rectangle(
                _tree_x - _branch_width,
                _branch_y,
                _tree_x + _branch_width,
                _branch_y + _unit * 3,
                false
            );
        }

        draw_set_color(make_color_rgb(29, 91, 88));

        draw_rectangle(
            _tree_x - _unit,
            _tree_base - _tree_height + _unit * 3,
            _tree_x + _unit,
            _tree_base - _tree_height + _unit * 5,
            false
        );
    }

    // PIXEL WATER REFLECTIONS
    draw_set_color(make_color_rgb(28, 61, 104));

    for (var i = 0; i < 12; i++)
    {
        var _water_x =
            (i * _unit * 19 + _time * (0.4 + (i mod 3) * 0.12))
            mod max(1, _w * 0.27);

        var _water_y = _h * (0.86 + (i mod 4) * 0.025);

        var _line_width = _unit * (3 + (i mod 4));

        draw_rectangle(
            _water_x,
            _water_y,
            _water_x + _line_width,
            _water_y + _unit,
            false
        );

        draw_rectangle(
            _w - _water_x - _line_width,
            _water_y + _unit * 2,
            _w - _water_x,
            _water_y + _unit * 3,
            false
        );
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
};
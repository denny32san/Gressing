// ==================================
// PROPORTIONAL GUI SCALING
// ==================================

var _window_w = max(1, window_get_width());
var _window_h = max(1, window_get_height());

var _gui_scale = min(
    _window_w / 960,
    _window_h / 540
);

_gui_scale = max(0.01, _gui_scale);

display_set_gui_maximise(_gui_scale, _gui_scale);

// ==================================
// LOAD MASTER VOLUME
// ==================================

if (!variable_global_exists("master_volume"))
{
    ini_open("settings.ini");

    global.master_volume = clamp(
        ini_read_real("Audio", "volume", 1),
        0,
        1
    );

    ini_close();

    audio_master_gain(global.master_volume);
}

// ==================================
// INITIALIZE INTERACTION STATE
// ==================================

if (!variable_instance_exists(id, "volume_dragging"))
{
    volume_dragging = false;
}

if (!variable_instance_exists(id, "keyboard_focus"))
{
    keyboard_focus = 0;
}

// ==================================
// ANIMATION
// ==================================

var _dt = delta_time / 1000000;

background_timer += _dt * 60;

// ==================================
// TRANSITION OUT
// ==================================

if (transitioning_out)
{
    transition_alpha += _dt * transition_speed;
    transition_alpha = min(transition_alpha, 1);

    if (transition_alpha >= 1)
    {
        room_goto(target_room);
    }

    exit;
}

// ==================================
// FADE IN
// ==================================

if (fading_in)
{
    transition_alpha -= _dt * transition_speed;
    transition_alpha = max(transition_alpha, 0);

    if (transition_alpha <= 0)
    {
        fading_in = false;
    }
}

// ==================================
// CURRENT GUI DIMENSIONS
// ==================================

var _gui_width = display_get_gui_width();
var _gui_height = display_get_gui_height();

var _mouse_x = device_mouse_x_to_gui(0);
var _mouse_y = device_mouse_y_to_gui(0);

// ==================================
// RESPONSIVE PANEL
// ==================================

var _side_margin = min(16, _gui_width * 0.04);

panel_width = min(
    620,
    max(1, _gui_width - _side_margin * 2)
);

panel_left = (_gui_width - panel_width) * 0.5;
panel_right = panel_left + panel_width;

var _right_margin = min(18, panel_width * 0.06);

// ==================================
// FULLSCREEN BUTTON
// ==================================

var _fullscreen_width = min(130, panel_width * 0.30);

fullscreen_button_left =
    panel_right - _right_margin - _fullscreen_width;

fullscreen_button_top = 67;
fullscreen_button_right = panel_right - _right_margin;
fullscreen_button_bottom = 97;

// ==================================
// VOLUME SLIDER
// ==================================

volume_slider_left =
    panel_left + min(170, panel_width * 0.32);

volume_slider_right =
    panel_right - _right_margin - 8;

volume_slider_y = 119;

// ==================================
// RESET BUTTON
// ==================================

var _reset_width = min(92, panel_width * 0.25);

reset_button_left =
    panel_right - _right_margin - _reset_width;

reset_button_top = 144;
reset_button_right = panel_right - _right_margin;
reset_button_bottom = 172;

// ==================================
// CONTROL COLUMN LAYOUT
// ==================================

var _column_gap = min(18, max(8, panel_width * 0.025));

var _button_width = min(
    108,
    max(42, floor((panel_width - 157) * 0.5))
);

var _button_height = 27;

var _buttons_start =
    panel_right -
    _right_margin -
    (_button_width * 2) -
    _column_gap;

var _row_start = 198;
var _row_gap = 34;

for (var i = 0; i < 5; i++)
{
    var _top = _row_start + i * _row_gap;

    // Primary
    primary_button_left[i] = _buttons_start;
    primary_button_top[i] = _top;
    primary_button_right[i] = _buttons_start + _button_width;
    primary_button_bottom[i] = _top + _button_height;

    // Secondary
    secondary_button_left[i] =
        _buttons_start + _button_width + _column_gap;

    secondary_button_top[i] = _top;

    secondary_button_right[i] =
        _buttons_start + (_button_width * 2) + _column_gap;

    secondary_button_bottom[i] = _top + _button_height;
}

// ==================================
// BACK BUTTON
// ==================================

var _back_width = min(150, _gui_width * 0.4);

back_button_left = (_gui_width - _back_width) * 0.5;
back_button_top = _gui_height - 40;
back_button_right = back_button_left + _back_width;
back_button_bottom = _gui_height - 12;

// ==================================
// WAITING FOR A KEY
// ==================================

if (waiting_for != -1)
{
    // Escape cancels
    if (keyboard_check_pressed(vk_escape))
    {
        audio_play_sound(snd_click, 0, false);

        waiting_for = -1;
        waiting_slot = -1;

        keyboard_lastkey = vk_nokey;

        exit;
    }

    var _pressed_key = keyboard_lastkey;

    if (_pressed_key > vk_anykey)
    {
        if (waiting_slot == 0)
        {
            global.control_primary[waiting_for] = _pressed_key;
        }
        else
        {
            global.control_secondary[waiting_for] = _pressed_key;
        }

        save_settings();

        audio_play_sound(snd_click, 0, false);

        waiting_for = -1;
        waiting_slot = -1;
    }

    keyboard_lastkey = vk_nokey;

    exit;
}

// ==================================
// MOUSE HOVER DETECTION
// ==================================

var _fs_hover = point_in_rectangle(
    _mouse_x,
    _mouse_y,
    fullscreen_button_left,
    fullscreen_button_top,
    fullscreen_button_right,
    fullscreen_button_bottom
);

var _volume_hover = point_in_rectangle(
    _mouse_x,
    _mouse_y,
    volume_slider_left - 8,
    volume_slider_y - 13,
    volume_slider_right + 8,
    volume_slider_y + 13
);

var _reset_hover = point_in_rectangle(
    _mouse_x,
    _mouse_y,
    reset_button_left,
    reset_button_top,
    reset_button_right,
    reset_button_bottom
);

var _back_hover = point_in_rectangle(
    _mouse_x,
    _mouse_y,
    back_button_left,
    back_button_top,
    back_button_right,
    back_button_bottom
);

// ==================================
// UPDATE KEYBOARD FOCUS FROM MOUSE
// ==================================

if (!volume_dragging)
{
    if (_fs_hover)
    {
        keyboard_focus = 0;
    }
    else if (_volume_hover)
    {
        keyboard_focus = 1;
    }
    else if (_reset_hover)
    {
        keyboard_focus = 2;
    }
    else if (_back_hover)
    {
        keyboard_focus = 13;
    }
    else
    {
        for (var i = 0; i < 5; i++)
        {
            if (point_in_rectangle(
                _mouse_x,
                _mouse_y,
                primary_button_left[i],
                primary_button_top[i],
                primary_button_right[i],
                primary_button_bottom[i]
            ))
            {
                keyboard_focus = 3 + i * 2;
                break;
            }

            if (point_in_rectangle(
                _mouse_x,
                _mouse_y,
                secondary_button_left[i],
                secondary_button_top[i],
                secondary_button_right[i],
                secondary_button_bottom[i]
            ))
            {
                keyboard_focus = 4 + i * 2;
                break;
            }
        }
    }
}

// ==================================
// MOUSE VOLUME DRAGGING
// ==================================

if (mouse_check_button_pressed(mb_left) && _volume_hover)
{
    volume_dragging = true;
    keyboard_focus = 1;

    audio_play_sound(snd_click, 0, false);
}

if (volume_dragging)
{
    var _slider_width = max(
        1,
        volume_slider_right - volume_slider_left
    );

    global.master_volume = clamp(
        (_mouse_x - volume_slider_left) / _slider_width,
        0,
        1
    );

    audio_master_gain(global.master_volume);

    if (!mouse_check_button(mb_left))
    {
        volume_dragging = false;

        ini_open("settings.ini");

        ini_write_real(
            "Audio",
            "volume",
            global.master_volume
        );

        ini_close();
    }
}

// ==================================
// KEYBOARD NAVIGATION
// ==================================

if (keyboard_check_pressed(vk_up) ||
    keyboard_check_pressed(ord("W")))
{
    keyboard_focus = (keyboard_focus + 13) mod 14;

    audio_play_sound(snd_click, 0, false);
}

if (keyboard_check_pressed(vk_down) ||
    keyboard_check_pressed(ord("S")))
{
    keyboard_focus = (keyboard_focus + 1) mod 14;

    audio_play_sound(snd_click, 0, false);
}

// ==================================
// LEFT / RIGHT CONTROLS
// ==================================

var _volume_changed = false;

if (keyboard_check_pressed(vk_left) ||
    keyboard_check_pressed(vk_right))
{
    var _direction = keyboard_check_pressed(vk_right) ? 1 : -1;

    if (keyboard_focus == 1)
    {
        global.master_volume = clamp(
            global.master_volume + _direction * 0.05,
            0,
            1
        );

        audio_master_gain(global.master_volume);

        _volume_changed = true;

        audio_play_sound(snd_click, 0, false);
    }
    else if (keyboard_focus >= 3 && keyboard_focus <= 12)
    {
        if ((keyboard_focus - 3) mod 2 == 0)
        {
            keyboard_focus += 1;
        }
        else
        {
            keyboard_focus -= 1;
        }

        audio_play_sound(snd_click, 0, false);
    }
}

// Save keyboard volume adjustment
if (_volume_changed)
{
    ini_open("settings.ini");

    ini_write_real(
        "Audio",
        "volume",
        global.master_volume
    );

    ini_close();
}

// ==================================
// KEYBOARD ACTIVATION
// ==================================

var _activate =
    keyboard_check_pressed(ord("Z")) ||
    keyboard_check_pressed(vk_enter);

if (_activate)
{
    audio_play_sound(snd_click, 0, false);

    // FULLSCREEN
    if (keyboard_focus == 0)
    {
        global.fullscreen_enabled = !global.fullscreen_enabled;

        window_set_fullscreen(global.fullscreen_enabled);

        save_settings();
    }

    // VOLUME
    else if (keyboard_focus == 1)
    {
        // Adjust with LEFT and RIGHT.
    }

    // RESET
    else if (keyboard_focus == 2)
    {
        global.control_primary = [
            ord("W"),
            ord("S"),
            ord("A"),
            ord("D"),
            ord("X")
        ];

        global.control_secondary = [
            vk_up,
            vk_down,
            vk_left,
            vk_right,
            vk_shift
        ];

        save_settings();
    }

    // CONTROL BUTTONS
    else if (keyboard_focus >= 3 && keyboard_focus <= 12)
    {
        waiting_for = floor((keyboard_focus - 3) / 2);

        waiting_slot = (keyboard_focus - 3) mod 2;

        keyboard_lastkey = vk_nokey;
    }

    // BACK
    else if (keyboard_focus == 13)
    {
        var _menu_room = asset_get_index("rm_menu");

        if (_menu_room != -1)
        {
            target_room = _menu_room;
            transitioning_out = true;
            transition_alpha = 0;
        }
    }
}

// ==================================
// ESCAPE TO RETURN TO MENU
// ==================================

if (keyboard_check_pressed(vk_escape) &&
    !transitioning_out)
{
    audio_play_sound(snd_click, 0, false);

    var _menu_room = asset_get_index("rm_menu");

    if (_menu_room != -1)
    {
        target_room = _menu_room;
        transitioning_out = true;
        transition_alpha = 0;
    }
}

// ==================================
// MOUSE ACTIVATION
// ==================================

if (mouse_check_button_pressed(mb_left) &&
    !_volume_hover)
{
    // FULLSCREEN
    if (_fs_hover)
    {
        audio_play_sound(snd_click, 0, false);

        keyboard_focus = 0;

        global.fullscreen_enabled = !global.fullscreen_enabled;

        window_set_fullscreen(global.fullscreen_enabled);

        save_settings();
    }

    // RESET
    else if (_reset_hover)
    {
        audio_play_sound(snd_click, 0, false);

        keyboard_focus = 2;

        global.control_primary = [
            ord("W"),
            ord("S"),
            ord("A"),
            ord("D"),
            ord("X")
        ];

        global.control_secondary = [
            vk_up,
            vk_down,
            vk_left,
            vk_right,
            vk_shift
        ];

        save_settings();
    }

    // BACK
    else if (_back_hover)
    {
        audio_play_sound(snd_click, 0, false);

        keyboard_focus = 13;

        var _menu_room = asset_get_index("rm_menu");

        if (_menu_room != -1)
        {
            target_room = _menu_room;
            transitioning_out = true;
            transition_alpha = 0;
        }
    }

    // CONTROL BUTTONS
    else
    {
        for (var i = 0; i < 5; i++)
        {
            // PRIMARY
            if (point_in_rectangle(
                _mouse_x,
                _mouse_y,
                primary_button_left[i],
                primary_button_top[i],
                primary_button_right[i],
                primary_button_bottom[i]
            ))
            {
                audio_play_sound(snd_click, 0, false);

                keyboard_focus = 3 + i * 2;

                waiting_for = i;
                waiting_slot = 0;

                keyboard_lastkey = vk_nokey;

                break;
            }

            // SECONDARY
            if (point_in_rectangle(
                _mouse_x,
                _mouse_y,
                secondary_button_left[i],
                secondary_button_top[i],
                secondary_button_right[i],
                secondary_button_bottom[i]
            ))
            {
                audio_play_sound(snd_click, 0, false);

                keyboard_focus = 4 + i * 2;

                waiting_for = i;
                waiting_slot = 1;

                keyboard_lastkey = vk_nokey;

                break;
            }
        }
    }
}
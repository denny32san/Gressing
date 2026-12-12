// ==================================
// PROPORTIONAL GUI SCALING
// Reference resolution: 960 x 540
// ==================================

var _window_w = max(1, window_get_width());
var _window_h = max(1, window_get_height());

var _scale_x = _window_w / 960;
var _scale_y = _window_h / 540;

var _gui_scale = max(0.01, min(_scale_x, _scale_y));

display_set_gui_maximise(_gui_scale, _gui_scale);

// ==================================
// LOAD SAVED MASTER VOLUME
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
// BACKGROUND ANIMATION
// ==================================

background_timer += 1;

// ==================================
// CURRENT GUI DIMENSIONS
// ==================================

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

// ==================================
// BUTTON POSITIONS
// ==================================

play_x = _gw * 0.5;
options_x = _gw * 0.5;

play_w = 230;
options_w = 210;

play_h = 64;
options_h = 56;

var _button_gap = 72;
var _button_center = _gh * 0.78;

play_y = _button_center - _button_gap * 0.5;
options_y = _button_center + _button_gap * 0.5;

// ==================================
// PREVENT INPUT DURING TRANSITION
// ==================================

if (instance_exists(obj_pixel_transition))
{
    exit;
}

// ==================================
// MOUSE POSITION
// ==================================

var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);

var _play_hover =
    _mx >= play_x - play_w / 2 &&
    _mx <= play_x + play_w / 2 &&
    _my >= play_y - play_h / 2 &&
    _my <= play_y + play_h / 2;

var _options_hover =
    _mx >= options_x - options_w / 2 &&
    _mx <= options_x + options_w / 2 &&
    _my >= options_y - options_h / 2 &&
    _my <= options_y + options_h / 2;

// ==================================
// MOUSE SELECTION
// ==================================

if (_play_hover)
{
    selected_option = 0;
}
else if (_options_hover)
{
    selected_option = 1;
}

// ==================================
// KEYBOARD NAVIGATION
// ==================================

if (keyboard_check_pressed(vk_up) ||
    keyboard_check_pressed(ord("W")))
{
    selected_option = 0;
    audio_play_sound(snd_click, 0, false);
}

if (keyboard_check_pressed(vk_down) ||
    keyboard_check_pressed(ord("S")))
{
    selected_option = 1;
    audio_play_sound(snd_click, 0, false);
}

// ==================================
// KEYBOARD ACTIVATION
// ==================================

if (keyboard_check_pressed(ord("Z")) ||
    keyboard_check_pressed(vk_enter))
{
    audio_play_sound(snd_click, 0, false);

    if (selected_option == 0)
    {
        audio_stop_sound(snd_menu);

        instance_create_depth(
            0,
            0,
            -1000000,
            obj_pixel_transition
        );
    }
    else
    {
        room_goto(rm_options);
    }
}

// ==================================
// MOUSE ACTIVATION
// ==================================

if (mouse_check_button_pressed(mb_left))
{
    if (_play_hover)
    {
        audio_play_sound(snd_click, 0, false);
        audio_stop_sound(snd_menu);

        instance_create_depth(
            0,
            0,
            -1000000,
            obj_pixel_transition
        );
    }
    else if (_options_hover)
    {
        audio_play_sound(snd_click, 0, false);
        room_goto(rm_options);
    }
}
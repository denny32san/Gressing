
/// obj_savepoint Step

// ===================== NOTIFICATION =====================

if (save_notice_timer > 0) {
    save_notice_timer--;
} else {
    save_notice = "";
}

// ===================== FIND PLAYER =====================

var _player = instance_nearest(x, y, obj_player);

player_near = false;

if (_player == noone) {

    if (menu_open) {
        menu_open = false;
        global.save_menu_open = false;
    }

    exit;
}

// ===================== DISTANCE =====================

var _dx = max(
    max(bbox_left - _player.bbox_right,
        _player.bbox_left - bbox_right),
    0
);

var _dy = max(
    max(bbox_top - _player.bbox_bottom,
        _player.bbox_top - bbox_bottom),
    0
);

var _distance = point_distance(0, 0, _dx, _dy);

player_near = (_distance <= interaction_range);

// ===================== INPUT =====================

var _confirm =
    keyboard_check_pressed(90)
    || keyboard_check_pressed(13);

var _cancel =
    keyboard_check_pressed(88)
    || keyboard_check_pressed(27);

var _up = keyboard_check_pressed(38);
var _down = keyboard_check_pressed(40);

// ===================== MENU OPEN =====================

if (menu_open) {

    global.save_menu_open = true;

    // Selection.
    if (_up || _down) {
        menu_cursor = 1 - menu_cursor;
    }

    // Cancel menu.
    if (_cancel) {

        audio_play_sound(snd_click, 10, false);

        menu_open = false;
        global.save_menu_open = false;

        exit;
    }

    // Confirm selection.
    if (_confirm) {

        // ================= SAVE =================

        if (menu_cursor == 0) {

            audio_play_sound(snd_save_click, 10, false);

            if (scr_save_game(_player)) {

                save_notice = "GAME SAVED!";
                save_notice_timer = room_speed * 2;

            } else {

                save_notice = "SAVE FAILED!";
                save_notice_timer = room_speed * 2;
            }

            menu_open = false;
            global.save_menu_open = false;
        }

        // ================= BACK =================

        else {

            audio_play_sound(snd_click, 10, false);

            menu_open = false;
            global.save_menu_open = false;
        }
    }

    exit;
}

// ===================== OPEN MENU =====================

if (
    variable_global_exists("in_battle")
    && global.in_battle
) {
    exit;
}

// Press Z or Enter near the save point.
if (player_near && _confirm) {

    audio_play_sound(snd_click, 10, false);

    menu_open = true;
    menu_cursor = 0;

    global.save_menu_open = true;
}


/// NAME CHOOSER - STEP

// Skip room if name already exists
if (saved_name_found)
{
    room_goto_next();
    exit;
}

// --------------------------------------------------
// GRID LAYOUT
// --------------------------------------------------

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

cell_gap = 7;

cell_size = floor(min(
    48,
    (_gw * 0.80 - 6 * cell_gap) / 7,
    (_gh * 0.42 - 3 * cell_gap) / 4
));

cell_size = max(24, cell_size);

grid_cols = 7;

grid_x = (_gw - (7 * cell_size + 6 * cell_gap)) * 0.5;
grid_y = _gh * 0.35;

// --------------------------------------------------
// TRANSITION
// --------------------------------------------------

if (transitioning)
{
    transition_timer++;

    if (transition_timer >= transition_duration)
    {
        audio_stop_sound(music_id);
        room_goto_next();
    }
}
else
{
    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);

    // MOUSE HOVER
    for (var i = 0; i < key_count; i++)
    {
        var _col = i mod 7;
        var _row = floor(i / 7);

        var _x1 = grid_x + _col * (cell_size + cell_gap);
        var _y1 = grid_y + _row * (cell_size + cell_gap);

        if (point_in_rectangle(
            _mx, _my,
            _x1, _y1,
            _x1 + cell_size,
            _y1 + cell_size
        ))
        {
            selected_index = i;
        }
    }

    // MOUSE CLICK
    var _activate = false;

    if (mouse_check_button_pressed(mb_left))
    {
        for (var i = 0; i < key_count; i++)
        {
            var _col = i mod 7;
            var _row = floor(i / 7);

            var _x1 = grid_x + _col * (cell_size + cell_gap);
            var _y1 = grid_y + _row * (cell_size + cell_gap);

            if (point_in_rectangle(
                _mx, _my,
                _x1, _y1,
                _x1 + cell_size,
                _y1 + cell_size
            ))
            {
                selected_index = i;
                _activate = true;
                break;
            }
        }
    }

    // ARROW NAVIGATION
    if (keyboard_check_pressed(vk_left))
        selected_index = (selected_index + 27) mod 28;

    if (keyboard_check_pressed(vk_right))
        selected_index = (selected_index + 1) mod 28;

    if (keyboard_check_pressed(vk_up))
        selected_index = (selected_index + 21) mod 28;

    if (keyboard_check_pressed(vk_down))
        selected_index = (selected_index + 7) mod 28;

    // DIRECT KEYBOARD TYPING
    for (var i = 0; i < 26; i++)
    {
        var _letter = string_char_at(alphabet, i + 1);

        if (keyboard_check_pressed(ord(_letter)))
        {
            selected_index = i;

            if (string_length(name_text) < max_name_length)
            {
                name_text += _letter;

                tile_bounce[i] = 1;
                name_pulse = 1;
            }
            else
            {
                status_message = "NAME IS FULL!";
                status_timer = 45;
                flash_timer = 12;
            }
        }
    }

    // BACKSPACE
    if (keyboard_check_pressed(vk_backspace))
    {
        if (string_length(name_text) > 0)
        {
            name_text = string_delete(
                name_text,
                string_length(name_text),
                1
            );

            name_pulse = 1;
        }
    }

    // SPACE TO CONFIRM
    if (keyboard_check_pressed(vk_space))
    {
        if (string_length(name_text) > 0)
        {
            if (save_player_name(name_text))
            {
                chosen_name = name_text;
                global.player_name = chosen_name;

                transitioning = true;
                transition_timer = 0;
            }
            else
            {
                status_message = "SAVE FAILED!";
                status_timer = 90;
                flash_timer = 12;
            }
        }
        else
        {
            status_message = "ENTER A NAME FIRST!";
            status_timer = 60;
        }
    }

    // ACTIVATE SELECTED KEY
    if (_activate)
    {
        // LETTERS
        if (selected_index < 26)
        {
            if (string_length(name_text) < max_name_length)
            {
                name_text += string_char_at(
                    alphabet,
                    selected_index + 1
                );

                tile_bounce[selected_index] = 1;
                name_pulse = 1;
            }
            else
            {
                status_message = "NAME IS FULL!";
                status_timer = 45;
                flash_timer = 12;
            }
        }

        // DELETE
        else if (selected_index == 26)
        {
            if (string_length(name_text) > 0)
            {
                name_text = string_delete(
                    name_text,
                    string_length(name_text),
                    1
                );

                name_pulse = 1;
            }
        }

        // ENTER
        else if (selected_index == 27)
        {
            if (string_length(name_text) > 0)
            {
                if (save_player_name(name_text))
                {
                    chosen_name = name_text;
                    global.player_name = chosen_name;

                    transitioning = true;
                    transition_timer = 0;
                }
                else
                {
                    status_message = "SAVE FAILED!";
                    status_timer = 90;
                    flash_timer = 12;
                }
            }
            else
            {
                status_message = "ENTER A NAME FIRST!";
                status_timer = 60;
                flash_timer = 12;
            }
        }
    }
}

// --------------------------------------------------
// ANIMATIONS
// --------------------------------------------------

for (var i = 0; i < key_count; i++)
{
    tile_bounce[i] = max(0, tile_bounce[i] - 0.10);
}

name_pulse = max(0, name_pulse - 0.12);

if (status_timer > 0)
    status_timer--;

flash_timer = max(0, flash_timer - 1);

// --------------------------------------------------
// PARTICLES
// --------------------------------------------------

for (var i = 0; i < spark_count; i++)
{
    if (spark_life[i] > 0)
    {
        spark_x[i] += spark_vx[i];
        spark_y[i] += spark_vy[i];

        spark_vy[i] += 0.035;

        spark_life[i]--;
    }
}

if (!transitioning && random(1) < 0.20)
{
    var _row = floor(selected_index / 7);
    var _col = selected_index mod 7;

    var _cx = grid_x + _col * (cell_size + cell_gap)
        + cell_size * 0.5;

    var _cy = grid_y + _row * (cell_size + cell_gap)
        + cell_size * 0.5;

    for (var i = 0; i < spark_count; i++)
    {
        if (spark_life[i] <= 0)
        {
            spark_x[i] = _cx;
            spark_y[i] = _cy;

            spark_vx[i] = random_range(-1.4, 1.4);
            spark_vy[i] = random_range(-1.8, -0.4);

            spark_life[i] = irandom_range(15, 30);

            break;
        }
    }
}

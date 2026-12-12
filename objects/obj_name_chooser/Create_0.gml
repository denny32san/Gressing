
/// NAME CHOOSER - CREATE

// --------------------------------------------------
// SAVE SYSTEM
// --------------------------------------------------

save_file_name = "player_name.txt";

saved_name_found = false;

// Function to save the name
save_player_name = function(_name)
{
    var _file = file_text_open_write(save_file_name);

    if (_file == -1)
        return false;

    file_text_write_string(_file, _name);

    return file_text_close(_file);
};

// Check for an existing saved name
if (file_exists(save_file_name))
{
    var _read_file = file_text_open_read(save_file_name);

    if (_read_file != -1)
    {
        var _saved_name = file_text_read_string(_read_file);

        file_text_close(_read_file);

        if (string_length(_saved_name) > 0)
        {
            global.player_name = _saved_name;

            saved_name_found = true;

            // Skip the name selection room
            exit;
        }
    }
}

// --------------------------------------------------
// NAME CHOOSER INITIALIZATION
// --------------------------------------------------

alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";

name_text = "";
chosen_name = "";
max_name_length = 8;

selected_index = 0;
key_count = 28;
grid_cols = 7;

cell_size = 48;
cell_gap = 7;

grid_x = 0;
grid_y = 0;

// Animations
tile_bounce = array_create(28, 0);
name_pulse = 0;
flash_timer = 0;

// Status
status_message = "";
status_timer = 0;

// Background music
music_id = audio_play_sound(snd_name, 10, true);

// Transition
transitioning = false;
transition_timer = 0;
transition_duration = 78;

// Stars
star_count = 35;

star_x = array_create(star_count, 0);
star_y = array_create(star_count, 0);
star_phase = array_create(star_count, 0);

for (var i = 0; i < star_count; i++)
{
    star_x[i] = random(1);
    star_y[i] = random(1);
    star_phase[i] = random(360);
}

// Particles
spark_count = 14;

spark_x = array_create(spark_count, 0);
spark_y = array_create(spark_count, 0);

spark_vx = array_create(spark_count, 0);
spark_vy = array_create(spark_count, 0);

spark_life = array_create(spark_count, 0);

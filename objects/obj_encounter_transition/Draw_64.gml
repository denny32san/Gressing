/// obj_encounter_transition Draw GUI

// Get the entire GUI area.
// This automatically adapts to the game window.
var gui_width = display_get_gui_width();
var gui_height = display_get_gui_height();

if (gui_width <= 0 || gui_height <= 0) exit;

// ----------------------------------------
// WHITE FLASH
// ----------------------------------------

var flash_frames = 5;

if (transition_timer < flash_frames)
{
    var flash_alpha = 1 - (transition_timer / flash_frames);

    draw_set_color(c_white);
    draw_set_alpha(flash_alpha);

    draw_rectangle(
        0,
        0,
        gui_width,
        gui_height,
        false
    );
}

// ----------------------------------------
// POKEMON-STYLE SHUTTER TRANSITION
// ----------------------------------------

draw_set_alpha(1);
draw_set_color(c_black);

var shutter_progress = clamp(
    (transition_timer - flash_frames) /
    (transition_duration - flash_frames),
    0,
    1
);

var band_count = 12;

for (var i = 0; i < band_count; i++)
{
    // Slightly stagger each horizontal band
    var stagger = (i mod 3) * 0.035;

    var band_progress = clamp(
        (shutter_progress - stagger) / (1 - stagger),
        0,
        1
    );

    var band_width = gui_width * band_progress;

    var band_top = (gui_height / band_count) * i;
    var band_bottom = (gui_height / band_count) * (i + 1);

    if ((i mod 2) == 0)
    {
        // Move from left to right
        draw_rectangle(
            0,
            band_top,
            band_width,
            band_bottom,
            false
        );
    }
    else
    {
        // Move from right to left
        draw_rectangle(
            gui_width - band_width,
            band_top,
            gui_width,
            band_bottom,
            false
        );
    }
}

// Restore drawing settings
draw_set_alpha(1);
draw_set_color(c_white);
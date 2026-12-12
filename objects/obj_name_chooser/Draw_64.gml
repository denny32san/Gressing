
/// NAME CHOOSER - DRAW GUI

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

// Soft pastel palette
var _white = make_color_rgb(245, 240, 250);
var _pink = make_color_rgb(235, 159, 199);
var _lavender = make_color_rgb(175, 158, 222);
var _cream = make_color_rgb(255, 222, 173);
var _gray = make_color_rgb(145, 139, 164);
var _dark = make_color_rgb(14, 13, 25);

draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

// --------------------------------------------------
// BACKGROUND
// --------------------------------------------------

draw_set_color(_dark);
draw_rectangle(0, 0, _gw, _gh, false);

// Stars
for (var i = 0; i < star_count; i++)
{
    var _twinkle = 0.15 + 0.45 *
        (0.5 + 0.5 * sin(current_time * 0.08 + star_phase[i]));

    draw_set_alpha(_twinkle);
    draw_set_color(i mod 2 == 0 ? _pink : _lavender);

    draw_circle(
        star_x[i] * _gw,
        star_y[i] * _gh,
        1.3,
        false
    );
}

draw_set_alpha(1);

// Subtle frame
draw_set_alpha(0.35);
draw_set_color(_lavender);

draw_roundrect(
    12, 12,
    _gw - 12,
    _gh - 12,
    true
);

draw_set_alpha(1);

// --------------------------------------------------
// TITLE
// --------------------------------------------------

draw_set_color(_white);

draw_text_transformed(
    _gw * 0.5,
    _gh * 0.085,
    "NAME YOUR CHARACTER",
    0.95,
    0.95,
    0
);

// Subtitle
draw_set_color(_gray);

draw_text_transformed(
    _gw * 0.5,
    _gh * 0.125,
    "Choose a name",
    0.72,
    0.72,
    0
);

// Decorative underline
var _line_width = 65 + 15 * sin(current_time * 0.10);

draw_set_color(_pink);

draw_line(
    _gw * 0.5 - _line_width,
    _gh * 0.155,
    _gw * 0.5 + _line_width,
    _gh * 0.155
);

// Small decorative dots
draw_set_color(_lavender);

draw_circle(
    _gw * 0.5 - _line_width - 7,
    _gh * 0.155,
    2,
    false
);

draw_circle(
    _gw * 0.5 + _line_width + 7,
    _gh * 0.155,
    2,
    false
);

// --------------------------------------------------
// NAME BOX
// --------------------------------------------------

var _box_x1 = _gw * 0.15;
var _box_x2 = _gw * 0.85;

var _box_y1 = _gh * 0.18;
var _box_y2 = _box_y1 + 48;

// Soft shadow
draw_set_alpha(0.35);
draw_set_color(c_black);

draw_roundrect(
    _box_x1 + 2,
    _box_y1 + 3,
    _box_x2 + 2,
    _box_y2 + 3,
    false
);

// Background
draw_set_alpha(1);
draw_set_color(make_color_rgb(29, 26, 43));

draw_roundrect(
    _box_x1,
    _box_y1,
    _box_x2,
    _box_y2,
    false
);

// Border
draw_set_color(_lavender);

draw_roundrect(
    _box_x1,
    _box_y1,
    _box_x2,
    _box_y2,
    true
);

// Name preview
var _preview = name_text;

if (string_length(name_text) == 0)
{
    _preview = "Enter your name...";
}
else if (floor(current_time / 350) mod 2 == 0)
{
    _preview += "_";
}

draw_set_color(_cream);

var _name_scale = 0.95 + name_pulse * 0.06;

draw_text_transformed(
    _gw * 0.5,
    (_box_y1 + _box_y2) * 0.5,
    _preview,
    _name_scale,
    _name_scale,
    0
);

// Character counter
draw_set_color(_gray);

draw_text_transformed(
    _box_x2 - 35,
    _box_y2 - 9,
    string(string_length(name_text)) + " / 8",
    0.62,
    0.62,
    0
);

// --------------------------------------------------
// LETTER GRID
// --------------------------------------------------

for (var i = 0; i < key_count; i++)
{
    var _col = i mod 7;
    var _row = floor(i / 7);

    var _x = grid_x + _col * (cell_size + cell_gap);
    var _y = grid_y + _row * (cell_size + cell_gap);

    var _selected = (i == selected_index);

    var _bounce = tile_bounce[i] * 3;

    var _pulse = _selected
        ? 0.04 * sin(current_time * 0.16)
        : 0;

    var _x1 = _x - _bounce;
    var _y1 = _y - _bounce;

    var _x2 = _x + cell_size + _bounce;
    var _y2 = _y + cell_size + _bounce;

    // Selection glow
    if (_selected)
    {
        draw_set_alpha(0.18);
        draw_set_color(_pink);

        draw_roundrect(
            _x1 - 4,
            _y1 - 4,
            _x2 + 4,
            _y2 + 4,
            false
        );
    }

    draw_set_alpha(1);

    // Soft shadow
    draw_set_color(make_color_rgb(7, 7, 15));

    draw_roundrect(
        _x1 + 2,
        _y1 + 2,
        _x2 + 2,
        _y2 + 2,
        false
    );

    // Key background
    draw_set_color(
        _selected
        ? make_color_rgb(65, 48, 73)
        : make_color_rgb(28, 26, 42)
    );

    draw_roundrect(
        _x1,
        _y1,
        _x2,
        _y2,
        false
    );

    // Key border
    draw_set_color(_selected ? _pink : make_color_rgb(91, 81, 116));

    draw_roundrect(
        _x1,
        _y1,
        _x2,
        _y2,
        true
    );

    // Key label
    var _label = "";

    if (i < 26)
        _label = string_char_at(alphabet, i + 1);
    else if (i == 26)
        _label = "DEL";
    else
        _label = "ENTER";

    draw_set_color(_selected ? _cream : _white);

    var _scale = i >= 26 ? 0.52 : 0.88;

    _scale += _pulse + _bounce * 0.025;

    draw_text_transformed(
        _x + cell_size * 0.5,
        _y + cell_size * 0.5,
        _label,
        _scale,
        _scale,
        0
    );
}

// --------------------------------------------------
// PARTICLES
// --------------------------------------------------

draw_set_color(_cream);

for (var i = 0; i < spark_count; i++)
{
    if (spark_life[i] > 0)
    {
        draw_set_alpha(spark_life[i] / 30);

        draw_line(
            spark_x[i] - 2,
            spark_y[i],
            spark_x[i] + 2,
            spark_y[i]
        );

        draw_line(
            spark_x[i],
            spark_y[i] - 2,
            spark_x[i],
            spark_y[i] + 2
        );
    }
}

draw_set_alpha(1);

// --------------------------------------------------
// INSTRUCTIONS
// --------------------------------------------------

if (status_timer > 0)
{
    draw_set_color(
        flash_timer > 0
        ? make_color_rgb(255, 110, 130)
        : _pink
    );

    draw_text_transformed(
        _gw * 0.5,
        _gh - 23,
        status_message,
        0.72,
        0.72,
        0
    );
}
else
{
    draw_set_color(_gray);

    draw_text_transformed(
        _gw * 0.5,
        _gh - 35,
        "ARROWS: MOVE   ENTER: SELECT",
        0.65,
        0.65,
        0
    );

    draw_set_color(_lavender);

    draw_text_transformed(
        _gw * 0.5,
        _gh - 15,
        "BACKSPACE: DELETE   SPACE: CONFIRM",
        0.65,
        0.65,
        0
    );
}

// --------------------------------------------------
// DARKNESS TRANSITION
// --------------------------------------------------

if (transitioning)
{
    var _fade_end = max(1, transition_duration - 8);

    var _progress = clamp(
        transition_timer / _fade_end,
        0,
        1
    );

    var _darkness = _progress * _progress *
        (3 - 2 * _progress);

    draw_set_alpha(_darkness);
    draw_set_color(c_black);

    draw_rectangle(
        0, 0,
        _gw, _gh,
        false
    );
}

// --------------------------------------------------
// RESET DRAWING STATE
// --------------------------------------------------

draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

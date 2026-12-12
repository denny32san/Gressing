// ==================================
// MENU SETTINGS
// ==================================

selected_option = 0;

play_x = 0;
play_y = 0;
options_x = 0;
options_y = 0;

play_w = 230;
play_h = 64;
options_w = 210;
options_h = 56;

play_text = "Play";
options_text = "Options";

play_scale = 1.5;
options_scale = 1.1;

// ==================================
// COLORS
// ==================================

normal_color = make_color_rgb(22, 45, 92);
options_color = make_color_rgb(27, 53, 105);
selected_color = make_color_rgb(55, 115, 195);

outline_color = make_color_rgb(15, 30, 75);
shadow_color = make_color_rgb(5, 12, 35);

normal_text_color = make_color_rgb(210, 230, 255);
selected_text_color = make_color_rgb(255, 245, 190);

highlight_color = make_color_rgb(125, 185, 250);

// ==================================
// ANIMATION
// ==================================

logo_timer = 0;
background_timer = 0;

// ==================================
// MENU MUSIC
// ==================================

if (!audio_is_playing(snd_menu))
{
    audio_play_sound(snd_menu, 0, true);
}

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
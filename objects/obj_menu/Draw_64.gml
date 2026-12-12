var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

draw_set_alpha(1);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

// ==================================
// PIXEL ART BACKGROUND
// ==================================

draw_night_background(background_timer);

// ==================================
// GRESSING LOGO
// STATIC PIXEL DESIGN
// ==================================

var _logo = "Gressing";

var _logo_scale = min(
    3.2,
    (_gw - 100) / max(1, string_width(_logo))
);

var _logo_x = _gw * 0.5;
var _logo_y = _gh * 0.37;

var _logo_width = string_width(_logo) * _logo_scale;

var _logo_w = min(
    _gw - 24,
    max(300, _logo_width + 100)
);

var _logo_h = 96;

// Top pixel highlight
draw_set_color(make_color_rgb(100, 155, 235));

draw_rectangle(
    _logo_x - _logo_w / 2 + 7,
    _logo_y - _logo_h / 2 + 7,
    _logo_x + _logo_w / 2 - 7,
    _logo_y - _logo_h / 2 + 11,
    false
);

// Bottom shadow strip
draw_set_color(make_color_rgb(28, 65, 135));

draw_rectangle(
    _logo_x - _logo_w / 2 + 7,
    _logo_y + _logo_h / 2 - 10,
    _logo_x + _logo_w / 2 - 7,
    _logo_y + _logo_h / 2 - 6,
    false
);

// Pixel decorations
draw_set_color(make_color_rgb(240, 75, 90));

draw_rectangle(
    _logo_x - _logo_w / 2 + 17,
    _logo_y - 3,
    _logo_x - _logo_w / 2 + 23,
    _logo_y + 3,
    false
);

draw_set_color(make_color_rgb(80, 210, 125));

draw_rectangle(
    _logo_x + _logo_w / 2 - 23,
    _logo_y - 3,
    _logo_x + _logo_w / 2 - 17,
    _logo_y + 3,
    false
);

// ==================================
// COLORED LOGO LETTERS
// ==================================

draw_set_halign(fa_left);
draw_set_valign(fa_middle);

var _cursor_x = _logo_x - _logo_width / 2;

for (var i = 1; i <= string_length(_logo); i++)
{
    var _character = string_char_at(_logo, i);
    var _letter_color;

    switch (i mod 3)
    {
        case 1:
            _letter_color = make_color_rgb(255, 85, 100);
        break;

        case 2:
            _letter_color = make_color_rgb(95, 225, 135);
        break;

        case 0:
            _letter_color = make_color_rgb(130, 175, 255);
        break;
    }

    // Pixel-style letter outline
    draw_set_color(make_color_rgb(20, 45, 100));

    draw_text_transformed(
        _cursor_x + 2,
        _logo_y + 2,
        _character,
        _logo_scale,
        _logo_scale,
        0
    );

    draw_text_transformed(
        _cursor_x - 2,
        _logo_y,
        _character,
        _logo_scale,
        _logo_scale,
        0
    );

    draw_text_transformed(
        _cursor_x + 2,
        _logo_y,
        _character,
        _logo_scale,
        _logo_scale,
        0
    );

    draw_text_transformed(
        _cursor_x,
        _logo_y - 2,
        _character,
        _logo_scale,
        _logo_scale,
        0
    );

    draw_text_transformed(
        _cursor_x,
        _logo_y + 2,
        _character,
        _logo_scale,
        _logo_scale,
        0
    );

    // Main letter
    draw_set_color(_letter_color);

    draw_text_transformed(
        _cursor_x,
        _logo_y,
        _character,
        _logo_scale,
        _logo_scale,
        0
    );

    _cursor_x += string_width(_character) * _logo_scale;
}


// ==================================
// PLAY BUTTON
// SQUARE PIXEL DESIGN
// ==================================

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

var _px1 = play_x - play_w / 2;
var _py1 = play_y - play_h / 2;
var _px2 = play_x + play_w / 2;
var _py2 = play_y + play_h / 2;

var _play_selected = selected_option == 0;

// Shadow
draw_set_color(shadow_color);

draw_rectangle(
    _px1 + 5,
    _py1 + 6,
    _px2 + 5,
    _py2 + 6,
    false
);

// Outer frame
draw_set_color(
    _play_selected
    ? make_color_rgb(120, 195, 255)
    : outline_color
);

draw_rectangle(
    _px1,
    _py1,
    _px2,
    _py2,
    false
);

// Main blue panel
draw_set_color(
    _play_selected
    ? selected_color
    : normal_color
);

draw_rectangle(
    _px1 + 3,
    _py1 + 3,
    _px2 - 3,
    _py2 - 3,
    false
);

// Inner pixel border
draw_set_color(make_color_rgb(105, 165, 225));

draw_rectangle(
    _px1 + 7,
    _py1 + 7,
    _px2 - 7,
    _py2 - 7,
    true
);

// Top highlight strip
draw_set_color(highlight_color);

draw_rectangle(
    _px1 + 8,
    _py1 + 7,
    _px2 - 8,
    _py1 + 10,
    false
);

// Bottom pixel shadow
draw_set_color(make_color_rgb(25, 65, 130));

draw_rectangle(
    _px1 + 8,
    _py2 - 10,
    _px2 - 8,
    _py2 - 7,
    false
);

// Side pixel decorations
draw_set_color(make_color_rgb(160, 205, 255));

draw_rectangle(
    _px1 + 12,
    play_y - 3,
    _px1 + 18,
    play_y + 3,
    false
);

draw_rectangle(
    _px2 - 18,
    play_y - 3,
    _px2 - 12,
    play_y + 3,
    false
);

// Text
draw_set_color(
    _play_selected
    ? selected_text_color
    : normal_text_color
);

draw_text_transformed(
    play_x,
    play_y,
    play_text,
    play_scale,
    play_scale,
    0
);


// ==================================
// OPTIONS BUTTON
// SQUARE PIXEL DESIGN
// ==================================

var _ox1 = options_x - options_w / 2;
var _oy1 = options_y - options_h / 2;
var _ox2 = options_x + options_w / 2;
var _oy2 = options_y + options_h / 2;

var _options_selected = selected_option == 1;

// Shadow
draw_set_color(shadow_color);

draw_rectangle(
    _ox1 + 5,
    _oy1 + 6,
    _ox2 + 5,
    _oy2 + 6,
    false
);

// Outer frame
draw_set_color(
    _options_selected
    ? make_color_rgb(120, 195, 255)
    : outline_color
);

draw_rectangle(
    _ox1,
    _oy1,
    _ox2,
    _oy2,
    false
);

// Main blue panel
draw_set_color(
    _options_selected
    ? selected_color
    : options_color
);

draw_rectangle(
    _ox1 + 3,
    _oy1 + 3,
    _ox2 - 3,
    _oy2 - 3,
    false
);

// Inner border
draw_set_color(make_color_rgb(105, 165, 225));

draw_rectangle(
    _ox1 + 7,
    _oy1 + 7,
    _ox2 - 7,
    _oy2 - 7,
    true
);

// Top highlight
draw_set_color(highlight_color);

draw_rectangle(
    _ox1 + 8,
    _oy1 + 7,
    _ox2 - 8,
    _oy1 + 10,
    false
);

// Bottom shadow
draw_set_color(make_color_rgb(25, 65, 130));

draw_rectangle(
    _ox1 + 8,
    _oy2 - 10,
    _ox2 - 8,
    _oy2 - 7,
    false
);

// Side pixel decorations
draw_set_color(make_color_rgb(160, 205, 255));

draw_rectangle(
    _ox1 + 12,
    options_y - 3,
    _ox1 + 18,
    options_y + 3,
    false
);

draw_rectangle(
    _ox2 - 18,
    options_y - 3,
    _ox2 - 12,
    options_y + 3,
    false
);

// Text
draw_set_color(
    _options_selected
    ? selected_text_color
    : normal_text_color
);

draw_text_transformed(
    options_x,
    options_y,
    options_text,
    options_scale,
    options_scale,
    0
);


// ==================================
// RESET DRAW SETTINGS
// ==================================

draw_set_color(c_white);
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
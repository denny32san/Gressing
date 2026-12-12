
// =====================================================
// STORY PRESENTATION - DRAW EVENT
// =====================================================

// -------------------- IMAGE --------------------

var _w = sprite_get_width(story_spr);
var _h = sprite_get_height(story_spr);

var _cx = room_width * 0.5;

var _max_image_height = room_height * 0.58;

var _s = min(
    room_width * 0.9 / _w,
    _max_image_height / _h
);

var _top = room_height * 0.06;

// Draw the story image.
// Particles are behind this image.

draw_sprite_ext(
    story_spr,
    panel,

    _cx - _w * _s * 0.5
        + sprite_get_xoffset(story_spr) * _s,

    _top + sprite_get_yoffset(story_spr) * _s,

    _s,
    _s,

    0,
    c_white,
    panel_alpha
);

// -------------------- STORY TEXT --------------------

var _txt = story_text[panel];

var _shown = string_copy(
    _txt,
    1,
    floor(clamp(
        typed[panel],
        0,
        string_length(_txt)
    ))
);

draw_set_font(fnt_pixel);

draw_set_halign(fa_center);
draw_set_valign(fa_top);

draw_set_colour(c_white);
draw_set_alpha(panel_alpha);

draw_text_ext(
    _cx,
    _top + _h * _s + 24,
    _shown,
    -1,
    room_width * 0.8
);

// -------------------- RESET --------------------

draw_set_alpha(1);
draw_set_colour(c_white);

draw_set_halign(fa_left);
draw_set_valign(fa_top);

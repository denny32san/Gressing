
// =====================================================
// STORY PRESENTATION - DRAW GUI EVENT
// =====================================================

if (finished) exit;

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

var _full = string_length(story_text[panel]);

// -------------------- CONTROL HINT --------------------

draw_set_font(fnt_pixel);

draw_set_halign(fa_center);
draw_set_valign(fa_bottom);

draw_set_colour(c_white);
draw_set_alpha(0.8);

if (floor(typed[panel]) < _full) {

    draw_text(
        _gw * 0.5,
        _gh - 24,
        "Z / ENTER: REVEAL TEXT"
    );

} else {

    draw_text(
        _gw * 0.5,
        _gh - 24,
        "Z / ENTER: NEXT SLIDE"
    );
}

// -------------------- RESET --------------------

draw_set_alpha(1);
draw_set_colour(c_white);

draw_set_halign(fa_left);
draw_set_valign(fa_top);

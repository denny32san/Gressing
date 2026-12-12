
/// obj_savepoint Draw GUI

// ===================== FONT / PIXEL FILTER =====================

var _old_font = draw_get_font();
var _old_filter = gpu_get_texfilter();

draw_set_font(fnt_pixel);
gpu_set_texfilter(false);

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

// Responsive scaling.
var _scale = min(_gw / 640, _gh / 480);
_scale = max(0.1, _scale);

// Keep text at whole-number scales for crisp pixels.
var _text_scale = max(1, round(_scale));

var _cx = _gw * 0.5;
var _cy = _gh * 0.5;

// ===================== PIXEL DRAW HELPERS =====================

function save_text(_x, _y, _str, _col, _scale = 1) {

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    // Tiny pixel shadow.
    draw_set_colour(c_black);

    draw_text_transformed(
        _x + 2 * _scale,
        _y + 2 * _scale,
        _str,
        _scale,
        _scale,
        0
    );

    draw_set_colour(_col);

    draw_text_transformed(
        _x,
        _y,
        _str,
        _scale,
        _scale,
        0
    );
}

// ===================== INTERACTION PROMPT =====================

if (player_near && !menu_open) {

    var _prompt_w = 340 * _scale;
    var _prompt_h = 34 * _scale;

    var _px = _cx;
    var _py = _gh - 48 * _scale;

    draw_set_alpha(0.85);
    draw_set_colour(make_colour_rgb(18, 18, 28));

    draw_rectangle(
        _px - _prompt_w * 0.5,
        _py - _prompt_h * 0.5,
        _px + _prompt_w * 0.5,
        _py + _prompt_h * 0.5,
        false
    );

    draw_set_alpha(1);

    draw_set_colour(make_colour_rgb(90, 90, 115));

    draw_rectangle(
        _px - _prompt_w * 0.5,
        _py - _prompt_h * 0.5,
        _px + _prompt_w * 0.5,
        _py + _prompt_h * 0.5,
        true
    );

    save_text(
        _px,
        _py,
        "Z / ENTER - INTERACT",
        c_white,
        _text_scale
    );
}

// ===================== SAVE MENU =====================

if (menu_open) {

    // ===================== DARK OVERLAY =====================

    draw_set_alpha(0.76);
    draw_set_colour(c_black);

    draw_rectangle(
        0, 0,
        _gw, _gh,
        false
    );

    draw_set_alpha(1);

    // ===================== PANEL DIMENSIONS =====================

    var _panel_w = 500 * _scale;
    var _panel_h = 300 * _scale;

    var _left = _cx - _panel_w * 0.5;
    var _right = _cx + _panel_w * 0.5;

    var _top = _cy - _panel_h * 0.5;
    var _bottom = _cy + _panel_h * 0.5;

    // ===================== PANEL SHADOW =====================

    draw_set_colour(c_black);

    draw_rectangle(
        _left + 7 * _scale,
        _top + 7 * _scale,
        _right + 7 * _scale,
        _bottom + 7 * _scale,
        false
    );

    // ===================== PANEL BACKGROUND =====================

    draw_set_colour(make_colour_rgb(22, 22, 34));

    draw_rectangle(
        _left,
        _top,
        _right,
        _bottom,
        false
    );

    // Outer frame.
    draw_set_colour(make_colour_rgb(235, 230, 215));

    draw_rectangle(
        _left,
        _top,
        _right,
        _bottom,
        true
    );

    // Inner frame.
    draw_set_colour(make_colour_rgb(75, 75, 105));

    draw_rectangle(
        _left + 5 * _scale,
        _top + 5 * _scale,
        _right - 5 * _scale,
        _bottom - 5 * _scale,
        true
    );

    // ===================== DECORATIVE CORNERS =====================

    var _corner = 15 * _scale;
    var _thick = 3 * _scale;

    draw_set_colour(make_colour_rgb(255, 201, 60));

    // Top-left.
    draw_rectangle(
        _left,
        _top,
        _left + _corner,
        _top + _thick,
        false
    );

    draw_rectangle(
        _left,
        _top,
        _left + _thick,
        _top + _corner,
        false
    );

    // Top-right.
    draw_rectangle(
        _right - _corner,
        _top,
        _right,
        _top + _thick,
        false
    );

    draw_rectangle(
        _right - _thick,
        _top,
        _right,
        _top + _corner,
        false
    );

    // Bottom-left.
    draw_rectangle(
        _left,
        _bottom - _thick,
        _left + _corner,
        _bottom,
        false
    );

    draw_rectangle(
        _left,
        _bottom - _corner,
        _left + _thick,
        _bottom,
        false
    );

    // Bottom-right.
    draw_rectangle(
        _right - _corner,
        _bottom - _thick,
        _right,
        _bottom,
        false
    );

    draw_rectangle(
        _right - _thick,
        _bottom - _corner,
        _right,
        _bottom,
        false
    );

    // ===================== TITLE =====================

    save_text(
        _cx,
        _top + 43 * _scale,
        "SAVE POINT",
        make_colour_rgb(255, 201, 60),
        _text_scale * 2
    );

    // Decorative separator.
    draw_set_colour(make_colour_rgb(95, 95, 125));

    draw_rectangle(
        _left + 45 * _scale,
        _top + 74 * _scale,
        _right - 45 * _scale,
        _top + 75 * _scale,
        false
    );

    // ===================== BUTTON SETTINGS =====================

    var _button_w = 340 * _scale;
    var _button_h = 59 * _scale;

    var _button_x = _cx - _button_w * 0.5;

    var _save_y = _top + 100 * _scale;
    var _back_y = _top + 178 * _scale;

    // ===================== SAVE BUTTON =====================

    var _save_selected = (menu_cursor == 0);

    // Outer button shadow.
    draw_set_colour(c_black);

    draw_rectangle(
        _button_x + 4 * _scale,
        _save_y + 4 * _scale,
        _button_x + _button_w + 4 * _scale,
        _save_y + _button_h + 4 * _scale,
        false
    );

    // Button background.
    draw_set_colour(
        _save_selected
        ? make_colour_rgb(255, 201, 60)
        : make_colour_rgb(42, 42, 61)
    );

    draw_rectangle(
        _button_x,
        _save_y,
        _button_x + _button_w,
        _save_y + _button_h,
        false
    );

    // Button border.
    draw_set_colour(
        _save_selected
        ? c_white
        : make_colour_rgb(90, 90, 120)
    );

    draw_rectangle(
        _button_x,
        _save_y,
        _button_x + _button_w,
        _save_y + _button_h,
        true
    );

    // Selected left marker.
    if (_save_selected) {

        draw_set_colour(make_colour_rgb(255, 255, 255));

        draw_rectangle(
            _button_x - 9 * _scale,
            _save_y + 12 * _scale,
            _button_x - 4 * _scale,
            _save_y + _button_h - 12 * _scale,
            false
        );
    }

    save_text(
        _cx,
        _save_y + _button_h * 0.5,
        _save_selected ? "> SAVE <" : "SAVE",
        _save_selected
        ? make_colour_rgb(30, 25, 25)
        : c_white,
        _text_scale * 2
    );

    // ===================== BACK BUTTON =====================

    var _back_selected = (menu_cursor == 1);

    // Button shadow.
    draw_set_colour(c_black);

    draw_rectangle(
        _button_x + 4 * _scale,
        _back_y + 4 * _scale,
        _button_x + _button_w + 4 * _scale,
        _back_y + _button_h + 4 * _scale,
        false
    );

    // Button background.
    draw_set_colour(
        _back_selected
        ? make_colour_rgb(255, 201, 60)
        : make_colour_rgb(42, 42, 61)
    );

    draw_rectangle(
        _button_x,
        _back_y,
        _button_x + _button_w,
        _back_y + _button_h,
        false
    );

    // Button border.
    draw_set_colour(
        _back_selected
        ? c_white
        : make_colour_rgb(90, 90, 120)
    );

    draw_rectangle(
        _button_x,
        _back_y,
        _button_x + _button_w,
        _back_y + _button_h,
        true
    );

    // Selected left marker.
    if (_back_selected) {

        draw_set_colour(c_white);

        draw_rectangle(
            _button_x - 9 * _scale,
            _back_y + 12 * _scale,
            _button_x - 4 * _scale,
            _back_y + _button_h - 12 * _scale,
            false
        );
    }

    save_text(
        _cx,
        _back_y + _button_h * 0.5,
        _back_selected ? "> BACK <" : "BACK",
        _back_selected
        ? make_colour_rgb(30, 25, 25)
        : c_white,
        _text_scale * 2
    );

    // ===================== FOOTER =====================

    save_text(
        _cx,
        _bottom - 24 * _scale,
        "UP / DOWN: SELECT     Z: CONFIRM",
        make_colour_rgb(155, 155, 180),
        _text_scale
    );
}

// ===================== SAVE NOTIFICATION =====================

if (save_notice_timer > 0 && !menu_open) {

    var _notice_w = 280 * _scale;
    var _notice_h = 45 * _scale;

    var _notice_y = _gh - 48 * _scale;

    draw_set_colour(make_colour_rgb(22, 22, 34));

    draw_rectangle(
        _cx - _notice_w * 0.5,
        _notice_y - _notice_h * 0.5,
        _cx + _notice_w * 0.5,
        _notice_y + _notice_h * 0.5,
        false
    );

    draw_set_colour(make_colour_rgb(255, 201, 60));

    draw_rectangle(
        _cx - _notice_w * 0.5,
        _notice_y - _notice_h * 0.5,
        _cx + _notice_w * 0.5,
        _notice_y + _notice_h * 0.5,
        true
    );

    save_text(
        _cx,
        _notice_y,
        save_notice,
        save_notice == "GAME SAVED!"
        ? make_colour_rgb(100, 240, 160)
        : make_colour_rgb(255, 90, 90),
        _text_scale * 1.3
    );
}

// ===================== RESET DRAW STATE =====================

draw_set_alpha(1);
draw_set_colour(c_white);

draw_set_halign(fa_left);
draw_set_valign(fa_top);

// Restore the previous font and texture filtering.
draw_set_font(_old_font);
gpu_set_texfilter(_old_filter);

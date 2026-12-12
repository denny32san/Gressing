if (alpha <= 0) exit;


// FONT
draw_set_font(fnt_pixel);


// GUI SIZE
var _w = display_get_gui_width();
var _h = display_get_gui_height();


// KEY SIZE
var _s = ceil(string_height("W") / 2) * 2 + 8;
var _gap = 4;


// KEY ORDER: LEFT, UP, DOWN, RIGHT
var _order = [2, 0, 1, 3];


// ----------------------------------
// CALCULATE KEY WIDTHS
// ----------------------------------

var _primary_width = 0;
var _secondary_width = 0;

for (var i = 0; i < 4; i++)
{
    var _index = _order[i];

    var _key1 = global.control_primary[_index];
    var _key2 = global.control_secondary[_index];

    var _width1 = _s;
    var _width2 = _s;

    if (_key1 != vk_left && _key1 != vk_right
    && _key1 != vk_up && _key1 != vk_down)
    {
        _width1 = max(_s, string_width(key_to_text(_key1)) + 8);
    }

    if (_key2 != vk_left && _key2 != vk_right
    && _key2 != vk_up && _key2 != vk_down)
    {
        _width2 = max(_s, string_width(key_to_text(_key2)) + 8);
    }

    _primary_width += _width1;
    _secondary_width += _width2;
}

_primary_width += _gap * 3;
_secondary_width += _gap * 3;


// ----------------------------------
// TEXT
// ----------------------------------

var _t1 = "To move, press ";
var _t2 = " or ";

var _total =
    string_width(_t1)
    + _primary_width
    + string_width(_t2)
    + _secondary_width;


// POSITION
var _x = round((_w - _total) / 2);
var _y = round(_h - 50 + sin(t * 0.06) * 4);

var _ky = _y - _s / 2;


// ----------------------------------
// DRAW TEXT
// ----------------------------------

draw_set_alpha(alpha);
draw_set_halign(fa_left);
draw_set_valign(fa_middle);


// SHADOW
draw_set_color(c_black);

draw_text(_x + 1, _y + 1, _t1);

draw_text(
    _x + string_width(_t1) + _primary_width + 1,
    _y + 1,
    _t2
);


// TEXT
draw_set_color(c_white);

draw_text(_x, _y, _t1);


// ----------------------------------
// DRAW PRIMARY KEYS
// ----------------------------------

var _kx = _x + string_width(_t1);

for (var i = 0; i < 4; i++)
{
    var _index = _order[i];
    var _key = global.control_primary[_index];

    var _key_width = _s;

    if (_key != vk_left && _key != vk_right
    && _key != vk_up && _key != vk_down)
    {
        _key_width = max(_s, string_width(key_to_text(_key)) + 8);
    }

    draw_set_color(c_black);

    draw_rectangle(
        _kx + 1,
        _ky + 1,
        _kx + _key_width + 1,
        _ky + _s + 1,
        true
    );

    draw_set_color(c_white);

    draw_rectangle(
        _kx,
        _ky,
        _kx + _key_width,
        _ky + _s,
        true
    );

    draw_control_key(_kx, _ky, _key, _key_width);

    _kx += _key_width + _gap;
}


// ----------------------------------
// DRAW "OR"
// ----------------------------------

var _ox = _x + string_width(_t1) + _primary_width;

draw_set_color(c_white);
draw_text(_ox, _y, _t2);


// ----------------------------------
// DRAW SECONDARY KEYS
// ----------------------------------

var _wx = _ox + string_width(_t2);

for (var i = 0; i < 4; i++)
{
    var _index = _order[i];
    var _key = global.control_secondary[_index];

    var _key_width = _s;

    if (_key != vk_left && _key != vk_right
    && _key != vk_up && _key != vk_down)
    {
        _key_width = max(_s, string_width(key_to_text(_key)) + 8);
    }

    draw_set_color(c_black);

    draw_rectangle(
        _wx + 1,
        _ky + 1,
        _wx + _key_width + 1,
        _ky + _s + 1,
        true
    );

    draw_set_color(c_white);

    draw_rectangle(
        _wx,
        _ky,
        _wx + _key_width,
        _ky + _s,
        true
    );

    draw_control_key(_wx, _ky, _key, _key_width);

    _wx += _key_width + _gap;
}


// ----------------------------------
// RESET DRAW SETTINGS
// ----------------------------------

draw_set_alpha(1);
draw_set_valign(fa_top);
draw_set_halign(fa_left);
draw_set_font(-1);
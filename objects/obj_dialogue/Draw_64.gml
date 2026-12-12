var _ease = 1 - power(1 - open_amount, 3);
var _slide = (1 - _ease) * 40;
var _x1 = box_x1, _x2 = box_x2;
var _y1 = box_y1 + _slide, _y2 = box_y2 + _slide;

draw_set_alpha(_ease);
draw_set_font(fnt_pixel);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// Drop shadow
draw_set_color(c_black);
draw_set_alpha(_ease * 0.5);
draw_rectangle(_x1 + 4, _y1 + 4, _x2 + 4, _y2 + 4, false);
draw_set_alpha(_ease);

// Box: background, white border, gap, accent inner border
draw_set_color(col_bg);
draw_rectangle(_x1, _y1, _x2, _y2, false);
draw_set_color(col_border);
draw_rectangle(_x1, _y1, _x2, _y2, true);
draw_rectangle(_x1 + 1, _y1 + 1, _x2 - 1, _y2 - 1, true);
draw_set_color(col_accent);
draw_rectangle(_x1 + 4, _y1 + 4, _x2 - 4, _y2 - 4, true);

// Name plate
if (current_name != "")
{
    var _nw = string_width(current_name) + 24;
    var _nh = string_height(current_name) + 12;
    var _ny1 = _y1 - _nh + 2;

    draw_set_color(col_bg);
    draw_rectangle(_x1 + 12, _ny1, _x1 + 12 + _nw, _y1 + 2, false);
    draw_set_color(col_border);
    draw_rectangle(_x1 + 12, _ny1, _x1 + 12 + _nw, _y1 + 2, true);
    draw_rectangle(_x1 + 13, _ny1 + 1, _x1 + 11 + _nw, _y1 + 2, true);

    draw_set_color(c_black);
    draw_text(_x1 + 25, _ny1 + 7, current_name);
    draw_set_color(col_name);
    draw_text(_x1 + 24, _ny1 + 6, current_name);
}

// Portrait in a frame, scaled to fit without distortion
var _text_x = _x1 + padding;
if (current_portrait != -1)
{
    var _px = _x1 + padding;
    var _py = _y1 + (box_h - portrait_size) div 2;

    draw_set_color(c_black);
    draw_rectangle(_px, _py, _px + portrait_size, _py + portrait_size, false);

    var _sw = sprite_get_width(current_portrait);
    var _sh = sprite_get_height(current_portrait);
    var _s = min(portrait_size / _sw, portrait_size / _sh);
    draw_sprite_ext(
        current_portrait, 0,
        _px + (portrait_size - _sw * _s) / 2 + sprite_get_xoffset(current_portrait) * _s,
        _py + (portrait_size - _sh * _s) / 2 + sprite_get_yoffset(current_portrait) * _s,
        _s, _s, 0, c_white, _ease
    );

    draw_set_color(col_border);
    draw_rectangle(_px - 1, _py - 1, _px + portrait_size + 1, _py + portrait_size + 1, true);

    _text_x += portrait_size + padding;
}

// Text with 1px shadow
var _visible = string_copy(current_text, 1, floor(text_position));
var _ty = _y1 + padding;
draw_set_color(c_black);
draw_text(_text_x + 1, _ty + 1, _visible);
draw_set_color(c_white);
draw_text(_text_x, _ty, _visible);

// Blinking "continue" arrow when the line is complete
if (text_position >= string_length(current_text) && (blink_timer div 20) mod 2 == 0)
{
    draw_set_color(col_name);
    draw_triangle(_x2 - 28, _y2 - 22, _x2 - 16, _y2 - 22, _x2 - 22, _y2 - 13, false);
}

// Reset draw state
draw_set_alpha(1);
draw_set_color(c_white);
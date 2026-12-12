// --- SETTINGS ---
show_seconds = 4;
wait_seconds = 5;
max_alpha = 0.7;
fade_speed = 0.04;


// --- INTERNAL ---
fps_ = game_get_speed(gamespeed_fps);
state = "fade_in";
alpha = 0;
timer = 0;
t = 0;


// --- DEFAULT CONTROLS ---
if (!variable_global_exists("control_primary"))
{
    global.control_primary = [
        ord("W"), ord("S"), ord("A"), ord("D"), ord("X")
    ];
}

if (!variable_global_exists("control_secondary"))
{
    global.control_secondary = [
        vk_up, vk_down, vk_left, vk_right, vk_shift
    ];
}


// --- KEY DISPLAY FUNCTION ---
key_to_text = function(_key)
{
    switch (_key)
    {
        case vk_up: return "UP";
        case vk_down: return "DOWN";
        case vk_left: return "LEFT";
        case vk_right: return "RIGHT";
        case vk_shift: return "SHIFT";
        case vk_control: return "CTRL";
        case vk_alt: return "ALT";
        case vk_space: return "SPACE";
        case vk_enter: return "ENTER";
        case vk_tab: return "TAB";
        case vk_backspace: return "BKSP";
        case vk_delete: return "DEL";
    }

    if (_key >= ord("A") && _key <= ord("Z"))
        return chr(_key);

    if (_key >= ord("0") && _key <= ord("9"))
        return chr(_key);

    return "KEY " + string(_key);
};


// --- DRAW KEY FUNCTION ---
draw_control_key = function(_x, _y, _key, _s)
{
    draw_set_color(c_white);

    draw_rectangle(
        _x,
        _y,
        _x + _s,
        _y + _s,
        true
    );

    draw_set_color(c_white);

    // ARROW KEYS
    var _angle = -1;

    switch (_key)
    {
        case vk_left:  _angle = 180; break;
        case vk_up:    _angle = 90;  break;
        case vk_down:  _angle = 270; break;
        case vk_right: _angle = 0;   break;
    }

    if (_angle != -1)
    {
        var _cx = _x + _s / 2;
        var _cy = _y + _s / 2;

        var _r = _s * 0.32;
        var _b = _s * 0.27;

        draw_triangle(
            _cx + lengthdir_x(_r, _angle),
            _cy + lengthdir_y(_r, _angle),

            _cx + lengthdir_x(_b, _angle + 130),
            _cy + lengthdir_y(_b, _angle + 130),

            _cx + lengthdir_x(_b, _angle - 130),
            _cy + lengthdir_y(_b, _angle - 130),
            false
        );
    }
    else
    {
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);

        draw_text(
            _x + _s / 2,
            _y + _s / 2,
            key_to_text(_key)
        );

        draw_set_halign(fa_left);
    }
};
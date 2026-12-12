/// obj_dialogue - Create Event

dialogue_position = 0;

current_name = "";
current_portrait = -1;
current_text = "";

text_position = 0;
text_speed = 1;

blink_timer = 0;
open_amount = 0;


// ============================================
// LOAD DIALOGUE DATA
// ============================================

if (variable_global_exists("dialogue_data"))
{
    dialogue = global.dialogue_data;
}
else
{
    dialogue = [];
}

global.dialogue_finished = false;


// ============================================
// LAYOUT
// ============================================

gui_w = display_get_gui_width();
gui_h = display_get_gui_height();

box_margin = 20;
box_h = 120;

box_x1 = box_margin;
box_x2 = gui_w - box_margin;

box_y2 = gui_h - box_margin;
box_y1 = box_y2 - box_h;

padding = 14;
portrait_size = 80;


// ============================================
// COLORS
// ============================================

col_bg     = make_color_rgb(14, 14, 36);
col_border = c_white;
col_accent = make_color_rgb(90, 110, 200);
col_name   = make_color_rgb(255, 220, 90);


// ============================================
// TEXT WRAPPING
// ============================================

wrap_text = function(_text, _max_w)
{
    draw_set_font(fnt_pixel);

    var _result = "";
    var _line = "";
    var _rest = _text;

    while (_rest != "")
    {
        var _space = string_pos(" ", _rest);
        var _word;

        if (_space == 0)
        {
            _word = _rest;
            _rest = "";
        }
        else
        {
            _word = string_copy(_rest, 1, _space - 1);
            _rest = string_delete(_rest, 1, _space);
        }

        var _test = (_line == "") ? _word : _line + " " + _word;

        if (string_width(_test) > _max_w && _line != "")
        {
            _result += _line + "\n";
            _line = _word;
        }
        else
        {
            _line = _test;
        }
    }

    return _result + _line;
};


// ============================================
// LOAD A DIALOGUE LINE
// ============================================

load_line = function(_i)
{
    current_name = dialogue[_i].name;
    current_portrait = dialogue[_i].portrait;

    var _text_x = box_x1 + padding;

    if (current_portrait != -1)
    {
        _text_x += portrait_size + padding;
    }

    var _max_w = box_x2 - padding - _text_x;

    current_text = wrap_text(dialogue[_i].text, _max_w);

    text_position = 0;
};


// ============================================
// ADVANCE DIALOGUE
// ============================================

advance_dialogue = function()
{
    if (open_amount < 1)
    {
        return;
    }

    // Finish typing the current line first.
    if (text_position < string_length(current_text))
    {
        text_position = string_length(current_text);
        return;
    }

    dialogue_position++;

    // Load the next line.
    if (dialogue_position < array_length(dialogue))
    {
        load_line(dialogue_position);
    }
    else
    {
        global.dialogue_finished = true;
        instance_destroy();
    }
};


// ============================================
// INITIALIZE
// ============================================

if (array_length(dialogue) > 0)
{
    load_line(0);
}
else
{
    global.dialogue_finished = true;
    instance_destroy();
}
/// obj_room_transition - Draw GUI

if (transition_alpha > 0)
{
    draw_set_alpha(transition_alpha);
    draw_set_color(c_black);

    draw_rectangle(
        0,
        0,
        display_get_gui_width(),
        display_get_gui_height(),
        false
    );

    draw_set_alpha(1);
    draw_set_color(c_white);
}
// ==================================
// KEEP GUI FITTED TO WINDOW
// ==================================

var _window_w = max(1, window_get_width());
var _window_h = max(1, window_get_height());

var _gui_scale = min(
    _window_w / 960,
    _window_h / 540
);

_gui_scale = max(0.01, _gui_scale);

display_set_gui_maximise(_gui_scale, _gui_scale);

// ==================================
// DELTA TIME
// ==================================

var _dt = delta_time / 1000000;

// ==================================
// COVER THE CURRENT ROOM
// ==================================

if (transition_phase == 0)
{
    transition_amount += _dt * transition_speed;

    transition_amount = min(transition_amount, 1);

    // When the entire screen is covered,
    // switch to the next room.
    if (transition_amount >= 1)
    {
        transition_amount = 1;

        // Begin revealing the new room.
        transition_phase = 1;
        transition_amount = 0;

        // Keep the screen fully covered
        // for one frame after changing rooms.
        transition_hold = 1;

        room_goto_next();
    }
}

// ==================================
// REVEAL THE NEXT ROOM
// ==================================

else if (transition_phase == 1)
{
    if (transition_hold > 0)
    {
        transition_hold -= 1;
    }
    else
    {
        transition_amount += _dt * transition_speed;

        transition_amount = min(transition_amount, 1);

        // All pixels have disappeared.
        if (transition_amount >= 1)
        {
            instance_destroy();
        }
    }
}
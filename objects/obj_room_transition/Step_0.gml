/// obj_room_transition - Step

if (!transition_started) exit;

switch (transition_phase)
{
    // FADE OUT
    case 0:
    {
        transition_alpha += transition_speed;
        transition_alpha = min(transition_alpha, 1);

        if (transition_alpha >= 1)
        {
            show_debug_message("CHANGING TO: " + room_get_name(global.transition_target));
            transition_phase = 1;

            room_goto(global.transition_target);
        }
    }
    break;

    // FADE IN
    case 1:
    {
        transition_alpha -= transition_speed;
        transition_alpha = max(transition_alpha, 0);

        if (transition_alpha <= 0)
        {
            instance_destroy();
        }
    }
    break;
}
t++;


// ----------------------------------
// CHECK CONFIGURED MOVEMENT KEYS
// ----------------------------------

var _right =
    keyboard_check(global.control_primary[3]) ||
    keyboard_check(global.control_secondary[3]);

var _left =
    keyboard_check(global.control_primary[2]) ||
    keyboard_check(global.control_secondary[2]);

var _down =
    keyboard_check(global.control_primary[1]) ||
    keyboard_check(global.control_secondary[1]);

var _up =
    keyboard_check(global.control_primary[0]) ||
    keyboard_check(global.control_secondary[0]);

var _moved = _right || _left || _down || _up;


// LEAVE WHEN PLAYER MOVES
if (_moved && state != "leaving")
{
    state = "leaving";
}


// ----------------------------------
// HINT ANIMATION
// ----------------------------------

switch (state)
{
    case "fade_in":

        alpha += fade_speed;

        if (alpha >= max_alpha)
        {
            alpha = max_alpha;
            state = "show";
            timer = 0;
        }

    break;


    case "show":

        timer++;

        if (timer >= show_seconds * fps_)
        {
            state = "fade_out";
        }

    break;


    case "fade_out":

        alpha -= fade_speed;

        if (alpha <= 0)
        {
            alpha = 0;
            state = "wait";
            timer = 0;
        }

    break;


    case "wait":

        timer++;

        if (timer >= wait_seconds * fps_)
        {
            state = "fade_in";
        }

    break;


    case "leaving":

        alpha -= fade_speed;

        if (alpha <= 0)
        {
            alpha = 0;
            instance_destroy();
        }

    break;
}
// ==================================
// GUI DIMENSIONS
// ==================================

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

var _pixel = pixel_size;

var _columns = ceil(_gw / _pixel);
var _rows = ceil(_gh / _pixel);

// ==================================
// TRANSITION CENTER
// ==================================

var _center_x = _gw * 0.5;
var _center_y = _gh * 0.5;

var _max_distance = sqrt(
    _center_x * _center_x +
    _center_y * _center_y
);

draw_set_alpha(1);

// ==================================
// DRAW PIXEL GRID
// ==================================

for (var _cy = 0; _cy < _rows; _cy++)
{
    for (var _cx = 0; _cx < _columns; _cx++)
    {
        var _x = _cx * _pixel;
        var _y = _cy * _pixel;

        // Center of this pixel
        var _pixel_center_x = _x + _pixel * 0.5;
        var _pixel_center_y = _y + _pixel * 0.5;

        // Distance from screen center
        var _dx = _pixel_center_x - _center_x;
        var _dy = _pixel_center_y - _center_y;

        var _distance = sqrt(
            _dx * _dx +
            _dy * _dy
        );

        var _rank = clamp(
            _distance / max(1, _max_distance),
            0,
            1
        );

        var _draw_pixel = false;

        // ==================================
        // COVER
        // ==================================

        if (transition_phase == 0)
        {
            _draw_pixel = _rank <= transition_amount;
        }

        // ==================================
        // REVEAL
        // ==================================

        else
        {
            _draw_pixel =
                transition_amount < 1 &&
                _rank >= transition_amount;
        }

        if (_draw_pixel)
        {
            // Different shades of deep blue
            // create a subtle pixel mosaic.
            var _shade = (_cx * 7 + _cy * 11) mod 4;

            switch (_shade)
            {
                case 0:
                    draw_set_color(make_color_rgb(8, 15, 38));
                break;

                case 1:
                    draw_set_color(make_color_rgb(12, 24, 55));
                break;

                case 2:
                    draw_set_color(make_color_rgb(17, 34, 72));
                break;

                case 3:
                    draw_set_color(make_color_rgb(23, 45, 88));
                break;
            }

            draw_rectangle(
                _x,
                _y,
                min(_x + _pixel, _gw),
                min(_y + _pixel, _gh),
                false
            );
        }
    }
}

// ==================================
// RESET DRAW SETTINGS
// ==================================

draw_set_alpha(1);
draw_set_color(c_white);
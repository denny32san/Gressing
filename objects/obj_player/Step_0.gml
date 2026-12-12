// Freeze the player while the save menu is open.
if (
    variable_global_exists("save_menu_open")
    && global.save_menu_open
) {
    exit;
}

// STOP MOVEMENT DURING BATTLE
if (global.in_battle) {
    image_speed = 0;
    exit;
}


// DEFAULT CONTROLS
if (!variable_global_exists("control_primary")) {
    global.control_primary = [
        ord("W"), ord("S"), ord("A"), ord("D"), ord("X")
    ];
}

if (!variable_global_exists("control_secondary")) {
    global.control_secondary = [
        vk_up, vk_down, vk_left, vk_right, vk_shift
    ];
}


// INPUT
var _right = keyboard_check(global.control_primary[3]) || keyboard_check(global.control_secondary[3]);
var _left  = keyboard_check(global.control_primary[2]) || keyboard_check(global.control_secondary[2]);
var _down  = keyboard_check(global.control_primary[1]) || keyboard_check(global.control_secondary[1]);
var _up    = keyboard_check(global.control_primary[0]) || keyboard_check(global.control_secondary[0]);


// DIRECTION
var _hsp = _right - _left;
var _vsp = _down - _up;


// DIAGONAL NORMALIZATION
if (_hsp != 0 && _vsp != 0) {
    _hsp *= 0.7071;
    _vsp *= 0.7071;
}


// RUNNING
var _running =
    keyboard_check(global.control_primary[4]) ||
    keyboard_check(global.control_secondary[4]);

var _speed = _running
    ? move_speed * run_multiplier
    : move_speed;


// MOVEMENT AMOUNTS
var _move_x = _hsp * _speed;
var _move_y = _vsp * _speed;


// HORIZONTAL MOVEMENT
if (_move_x != 0) {
    var _remaining_x = abs(_move_x);
    var _direction_x = sign(_move_x);

    while (_remaining_x > 0) {
        var _amount = min(1, _remaining_x) * _direction_x;

        if (!place_meeting(x + _amount, y, obj_wall)) {
            x += _amount;
        }
        else {
            break;
        }

        _remaining_x -= abs(_amount);
    }
}


// VERTICAL MOVEMENT
if (_move_y != 0) {
    var _remaining_y = abs(_move_y);
    var _direction_y = sign(_move_y);

    while (_remaining_y > 0) {
        var _amount = min(1, _remaining_y) * _direction_y;

        if (!place_meeting(x, y + _amount, obj_wall)) {
            y += _amount;
        }
        else {
            break;
        }

        _remaining_y -= abs(_amount);
    }
}


// ACTUAL MOVEMENT
var _moving = (_hsp != 0 || _vsp != 0);


// PLAYER SPRITES
if (_hsp > 0) {
    sprite_index = spr_cherryr;
}
else if (_hsp < 0) {
    sprite_index = spr_cherryl;
}
else if (_vsp > 0) {
    sprite_index = spr_cherryd;
}
else if (_vsp < 0) {
    sprite_index = spr_cherryu;
}


// ANIMATION
image_speed = _moving
    ? (_running ? 0.25 : 0.15)
    : 0;

if (!_moving) {
    image_index = 0;
}


// PLAYER MOVEMENT FLAG
if (_moving && instance_exists(obj_dialogue)) {
    global.player_has_moved = true;
}


// ANIMATION
image_speed = _moving
    ? (_running ? 0.25 : 0.15)
    : 0;

if (!_moving) {
    image_index = 0;
}


// PLAYER MOVEMENT FLAG
if (_moving && instance_exists(obj_dialogue)) {
    global.player_has_moved = true;
}
// scr_input : centralized controls, using RAW key codes (no vk_* constants)
// Arrow keys: left=37, up=38, right=39, down=40
// Confirm: Z=90, Enter=13, Space=32
// Cancel: X=88, Escape=27
// Soultimate: Q=81

function input_left_pressed()    { return keyboard_check_pressed(37); }
function input_right_pressed()   { return keyboard_check_pressed(39); }
function input_up_pressed()      { return keyboard_check_pressed(38); }
function input_down_pressed()    { return keyboard_check_pressed(40); }

function input_confirm_pressed() {
    return keyboard_check_pressed(90)  || // Z
           keyboard_check_pressed(13)  || // Enter
           keyboard_check_pressed(32);    // Space
}

function input_cancel_pressed() {
    return keyboard_check_pressed(88)  || // X
           keyboard_check_pressed(27);    // Escape
}

function input_soultimate_pressed() {
    return keyboard_check_pressed(81);    // Q
}

function wrap(_i, _n) { return ((_i % _n) + _n) % _n; }
function pick(_arr) { return _arr[irandom(array_length(_arr) - 1)]; }
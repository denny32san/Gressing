
/// scr_save_game

function scr_save_game(_player) {

    if (_player == noone || !instance_exists(_player)) {
        return false;
    }

    if (!variable_global_exists("player_party")) return false;
    if (!variable_global_exists("inventory")) return false;

    // ===================== HEAL PARTY =====================

    for (var i = 0; i < array_length(global.player_party); i++) {

        var mon = global.player_party[i];

        mon.cur_hp = mon.max_hp;
    }

    // ===================== BUILD SAVE DATA =====================

    var _data = {
        version: 2,

        room_name: room_get_name(room),

        player_x: _player.x,
        player_y: _player.y,

        party: global.player_party,
        inventory: global.inventory,

        active_index: global.active_index
    };

    // Convert the entire save to JSON.
    var _json = json_stringify(_data);

    // ===================== WRITE FILE =====================

    var _file = file_text_open_write("savegame.json");

    if (_file == -1) {
        show_debug_message("SAVE ERROR: Could not open savegame.json.");
        return false;
    }

    file_text_write_string(_file, _json);

    file_text_close(_file);

    global.save_data_exists = true;

    show_debug_message("GAME SAVED SUCCESSFULLY!");

    return true;
}

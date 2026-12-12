
/// scr_load_game

function scr_load_game() {

    // ===================== CHECK FILE =====================

    if (!file_exists("savegame.json")) {
        global.save_data_exists = false;
        show_debug_message("No save file found.");
        return false;
    }

    var _file = file_text_open_read("savegame.json");

    if (_file == -1) {
        show_debug_message("LOAD ERROR: Could not open savegame.json.");
        return false;
    }

    // Read the whole JSON file.
    var _json = "";

    while (!file_text_eof(_file)) {
        _json += file_text_read_string(_file);
        if (!file_text_eof(_file)) {
            file_text_readln(_file);
        }
    }

    file_text_close(_file);

    if (string_length(_json) <= 0) {
        show_debug_message("LOAD ERROR: Save file is empty.");
        return false;
    }

    // ===================== PARSE JSON =====================

    var _data = undefined;
    var _valid_json = true;

    try {
        _data = json_parse(_json);
    }
    catch (_error) {
        _valid_json = false;
    }

    if (!_valid_json || !is_struct(_data)) {
        show_debug_message("LOAD ERROR: Invalid or corrupted save file.");
        global.save_data_exists = false;
        return false;
    }

    // ===================== VALIDATE DATA =====================

    if (!variable_struct_exists(_data, "version")
    || !variable_struct_exists(_data, "party")
    || !variable_struct_exists(_data, "inventory")
    || !variable_struct_exists(_data, "room_name")
    || !variable_struct_exists(_data, "player_x")
    || !variable_struct_exists(_data, "player_y")
    || !variable_struct_exists(_data, "active_index")) {

        show_debug_message("LOAD ERROR: Save data is incomplete.");
        return false;
    }

    if (_data.version != 2) {
        show_debug_message("LOAD ERROR: Unsupported save version.");
        return false;
    }

    if (!is_array(_data.party) || array_length(_data.party) <= 0) {
        show_debug_message("LOAD ERROR: Party data is invalid.");
        return false;
    }

    if (!is_array(_data.inventory)) {
        show_debug_message("LOAD ERROR: Inventory data is invalid.");
        return false;
    }

    // ===================== RESTORE PARTY =====================

    global.player_party = _data.party;
    global.inventory = _data.inventory;

    global.active_index = clamp(
        floor(_data.active_index),
        0,
        array_length(global.player_party) - 1
    );

    // ===================== RESTORE LOCATION =====================

    var _target_room = asset_get_index(_data.room_name);

    if (_target_room == -1) {
        show_debug_message("LOAD ERROR: Saved room does not exist.");
        return false;
    }

    global.save_room_id = _target_room;

    global.save_player_x = _data.player_x;
    global.save_player_y = _data.player_y;

    global.save_load_pending = true;

    // Change rooms only if necessary.
    if (room != _target_room) {
        room_goto(_target_room);
    }

    global.save_data_exists = true;

    show_debug_message("GAME LOADED SUCCESSFULLY!");

    return true;
}

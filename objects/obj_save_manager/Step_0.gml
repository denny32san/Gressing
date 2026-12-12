
/// obj_save_manager Step

if (!global.save_load_pending) exit;

if (room != global.save_room_id) exit;

var _player = instance_find(obj_player, 0);

if (_player == noone) exit;

// Restore saved position.
_player.x = global.save_player_x;
_player.y = global.save_player_y;

// Finished loading.
global.save_load_pending = false;

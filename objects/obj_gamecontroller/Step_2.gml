if (instance_exists(obj_player)) {
    var _cam = view_camera[0];
    var _vw = camera_get_view_width(_cam);
    var _vh = camera_get_view_height(_cam);

    var _x = obj_player.x - (_vw * 0.5);
    var _y = obj_player.y - (_vh * 0.5);

    _x = clamp(_x, 0, room_width - _vw);
    _y = clamp(_y, 0, room_height - _vh);

    camera_set_view_pos(_cam, _x, _y);
}

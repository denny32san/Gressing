/// obj_room_cutscene - End Step Event

if (player_id != noone && instance_exists(player_id))
{
    // Keep the player's original vertical position.
    player_id.y = player_hold_y;

    // Apply the controlled horizontal movement.
    player_id.x = player_hold_x;

    // Force the appropriate sprite.
    if (player_id.sprite_index != player_force_sprite)
    {
        player_id.sprite_index = player_force_sprite;
        player_id.image_index = 0;
    }
}
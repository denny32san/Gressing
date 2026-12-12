/// obj_room_cutscene - Step Event

switch (state)
{
    // ========================================
    // STATE 0: LOOK AT THE WINDOW
    // ========================================

    case 0:

        timer++;

        if (timer >= wait_frames)
        {
            global.dialogue_data =
            [
                {
                    name: "Soldier",
                    portrait: spr_character_soldier,
                    text: "Something's wrong... and it's getting worse. I can't ask anyone else to get involved. I'll have to deal with this on my own..."
                }
            ];

            global.dialogue_finished = false;

            instance_create_layer(0, 0, layer, obj_dialogue);

            state = 1;
        }

    break;


    // ========================================
    // STATE 1: WAIT FOR SOLDIER'S DIALOGUE
    // ========================================

    case 1:

        if (global.dialogue_finished)
        {
            sprite_index = spr_soldierd;
            image_index = 0;
            image_speed = 0.2;

            state = 2;
        }

    break;


    // ========================================
    // STATE 2: SOLDIER WALKS OUT
    // ========================================

    case 2:

        y += soldier_walk_speed;

        if (y >= room_height + sprite_get_height(sprite_index))
        {
            visible = false;

            if (player_id != noone && instance_exists(player_id))
            {
                player_force_sprite = spr_cherryl;
                state = 3;
            }
            else
            {
                global.dialogue_data =
                [
                    {
                        name: "Cherry",
                        portrait: spr_character_Cherry,
                        text: "Wait... what was that? Why is he dealing with all of this alone...? I don't understand..."
                    }
                ];

                global.dialogue_finished = false;

                instance_create_layer(0, 0, layer, obj_dialogue);

                state = 4;
            }
        }

    break;


    // ========================================
    // STATE 3: CHERRY MOVES 1 PIXEL RIGHT
    // ========================================

    case 3:

        if (player_id != noone && instance_exists(player_id))
        {
            player_hold_x = min(
                player_hold_x + player_move_speed,
                player_target_x
            );
        }

        if (player_hold_x >= player_target_x
        || player_id == noone
        || !instance_exists(player_id))
        {
            global.dialogue_data =
            [
                {
                    name: "Cherry",
                    portrait: spr_character_Cherry,
                    text: "Wait... what was that? Why is he dealing with all of this alone...? I don't understand..."
                }
            ];

            global.dialogue_finished = false;

            instance_create_layer(0, 0, layer, obj_dialogue);

            state = 4;
        }

    break;


    // ========================================
    // STATE 4: WAIT FOR CHERRY
    // ========================================

    case 4:

        if (global.dialogue_finished)
        {
            global.room_intro_cutscene_done = true;
            instance_destroy();
        }

    break;
}
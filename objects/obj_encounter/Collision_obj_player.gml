
/// obj_encounter Collision with obj_player

if (!can_trigger) exit;

can_trigger = false;

// ===================== PREPARE ENEMY GROUP =====================

global.battle_enemy_templates = [];
global.battle_enemy_levels = [];

if (array_length(enemy_party) > 0) {

    for (var i = 0; i < array_length(enemy_party); i++) {

        array_push(
            global.battle_enemy_templates,
            enemy_party[i]
        );

        var lv = enemy_level;

        if (i < array_length(enemy_levels)) {
            lv = enemy_levels[i];
        }

        array_push(
            global.battle_enemy_levels,
            clamp(floor(lv), 1, 99)
        );
    }

} else {

    array_push(
        global.battle_enemy_templates,
        enemy_to_fight
    );

    array_push(
        global.battle_enemy_levels,
        clamp(floor(enemy_level), 1, 99)
    );
}

// Start at the first enemy.
global.battle_enemy_index = 0;

// Remember this encounter.
global.current_encounter = id;

// Create a separate enemy instance at its selected level.
global.enemy_wild = make_enemy_for_level(
    global.battle_enemy_templates[0],
    global.battle_enemy_levels[0]
);

global.pending_battle_enemy = undefined;
global.in_battle = true;

// ===================== START BATTLE MUSIC =====================

if (variable_global_exists("battle_music_instance")) {

    if (global.battle_music_instance != -1) {
        audio_stop_sound(global.battle_music_instance);
    }
}

global.battle_music_instance = audio_play_sound(
    global.enemy_wild.battle_music,
    10,
    true
);

// ===================== HIDE OTHER INSTANCES =====================

global.hidden_instances = [];

with (all) {

    if (id != other.id
    && object_index != obj_battle
    && object_index != obj_gamecontroller) {

        global.hidden_instances[array_length(global.hidden_instances)] = {
            id: id,
            vis: visible
        };

        visible = false;
    }
}

// ===================== START TRANSITION =====================

instance_create_layer(
    0, 0,
    "Instances",
    obj_encounter_transition
);

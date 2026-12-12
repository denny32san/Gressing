
/// obj_battle Clean Up

if (variable_global_exists("battle_music_instance")) {

    if (global.battle_music_instance != -1) {
        audio_stop_sound(global.battle_music_instance);
        global.battle_music_instance = -1;
    }
}

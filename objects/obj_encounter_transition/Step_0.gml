/// obj_encounter_transition Step

transition_timer += 1;

// Wait until the screen is completely covered
if (!battle_created)
{
    if (transition_timer >= transition_duration)
    {
        // Start the actual battle
        instance_create_layer(0, 0, "Instances", obj_battle);

        // Start battle music
        if (!audio_is_playing(snd_regular_battle))
        {
            audio_play_sound(snd_regular_battle, 0, true);
        }

        battle_created = true;
    }
}
else
{
    // Keep the screen black briefly while the battle appears
    if (transition_timer >= transition_duration + black_hold_frames)
    {
        instance_destroy();
    }
}
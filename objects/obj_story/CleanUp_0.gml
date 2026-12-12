
// =====================================================
// STORY PRESENTATION - CLEAN UP EVENT
// =====================================================

// -------------------- AUDIO --------------------

// Stop the soundtrack when leaving this object.
if (story_snd != -1) {
    audio_stop_sound(story_snd);
}

// -------------------- PARTICLES --------------------

// Destroy the entire particle system.
// This also destroys its associated emitters.

if (leaf_sys != -1) {

    part_system_destroy(leaf_sys);
}

// Particle types must be destroyed separately.

for (var i = 0; i < 2; i++) {

    part_type_destroy(leaf[i]);
}

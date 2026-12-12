/// Collision with obj_player

if (transition_started) exit;

if (target_room == noone) exit;

transition_started = true;

// Save destination
global.transition_target = target_room;

// Start fading
transition_phase = 0;
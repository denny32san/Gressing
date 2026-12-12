/// obj_room_transition - Create

persistent = true;
visible = true;
image_alpha = 0;

// Destination
target_room = noone;

// Transition
transition_alpha = 0;
transition_speed = 0.05;
transition_phase = 0;
transition_started = false;

// Store destination globally
global.transition_target = noone;
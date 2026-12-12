
// =====================================================
// STORY PRESENTATION - CREATE EVENT
// =====================================================

gpu_set_texfilter(false);

story_spr = spr_storypanels;
panel_count = min(sprite_get_number(story_spr), 5);

// -------------------- SETTINGS --------------------

total_time = 189;
fade_time = 1;
type_cps = 40;

// -------------------- STORY --------------------

story_text = [
    "The cats fled up the old mountain, hoping its cliffs would protect them from the armies below.",

    "At the summit, the clans gathered for a council. They agreed to stand together, whatever the cost.",

    "At dawn, the cats and their allies faced the lions. The valley erupted into a brutal war.",

    "The lions broke through the alliance. By sunset, the cats' banners had fallen and the lions stood victorious.",

    "But victory brought no peace. Fires spread across the land until the entire world burned."
];

// -------------------- TIMELINE --------------------

weights = array_create(panel_count, 1);

var _sum = 0;

for (var i = 0; i < panel_count; i++) {
    weights[i] = max(0.001, weights[i]);
    _sum += weights[i];
}

panel_start = array_create(panel_count + 1, 0);

var _acc = 0;

for (var i = 0; i < panel_count; i++) {
    panel_start[i] = (_acc / _sum) * total_time;
    _acc += weights[i];
}

panel_start[panel_count] = total_time;

// -------------------- STORY STATE --------------------

finished = false;

panel = 0;
local_t = 0;
panel_alpha = 0;

typed = array_create(panel_count, 0);

manual_skip = 0;

start_time = current_time;
elapsed = 0;

// -------------------- FALLING LEAVES --------------------

leaf_sys = part_system_create();

part_system_depth(leaf_sys, depth + 1);

var _leaf_cols = [
    make_colour_rgb(110, 20, 20),
    make_colour_rgb(95, 55, 25)
];

leaf = array_create(2);
leaf_emitter = array_create(2);

for (var i = 0; i < 2; i++) {

    leaf[i] = part_type_create();

    part_type_shape(leaf[i], pt_shape_square);

    // Small particles.
    part_type_size(leaf[i], 0.08, 0.16, 0, 0);

    part_type_orientation(leaf[i], 0, 360, 2, 0, false);

    part_type_speed(leaf[i], 0.5, 1.2, 0, 0);

    part_type_direction(leaf[i], 240, 300, 0, 8);

    part_type_colour1(leaf[i], _leaf_cols[i]);

    part_type_alpha3(leaf[i], 0, 0.9, 0);

    part_type_life(leaf[i], 360, 600);

    leaf_emitter[i] = part_emitter_create(leaf_sys);

    part_emitter_region(
        leaf_sys,
        leaf_emitter[i],
        -40,
        room_width + 40,
        -20,
        -10,
        ps_shape_rectangle,
        ps_distr_linear
    );

    part_emitter_stream(
        leaf_sys,
        leaf_emitter[i],
        leaf[i],
        -12
    );
}

// -------------------- SOUND --------------------

story_snd = audio_play_sound(snd_story, 1, false);

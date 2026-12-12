
// =====================================================
// STORY PRESENTATION - STEP EVENT
// =====================================================

if (finished) exit;

// -------------------- REAL TIME --------------------

elapsed = (current_time - start_time) / 1000;

var _eff = elapsed + manual_skip;

// Automatically finish after 3:09.
if (_eff >= total_time) {

    finished = true;
    room_goto_next();

    exit;
}

// -------------------- FIND CURRENT SLIDE --------------------

panel = panel_count - 1;

for (var i = 0; i < panel_count; i++) {

    if (_eff < panel_start[i + 1]) {

        panel = i;
        break;
    }
}

// -------------------- SLIDE TIMING --------------------

local_t = _eff - panel_start[panel];

var _panel_len =
    panel_start[panel + 1] - panel_start[panel];

var _text_len = string_length(story_text[panel]);

// -------------------- TYPEWRITER --------------------

typed[panel] = max(
    typed[panel],
    min(_text_len, local_t * type_cps)
);

// -------------------- MANUAL ADVANCEMENT --------------------

var _advance_pressed =
    keyboard_check_pressed(ord("Z"))
    || keyboard_check_pressed(vk_enter);

if (_advance_pressed) {

    // Reveal all text first.

    if (floor(typed[panel]) < _text_len) {

        typed[panel] = _text_len;
    }

    // Move to the next slide.

    else if (panel < panel_count - 1) {

        var _next_start = panel_start[panel + 1];

        manual_skip += _next_start - _eff;

        _eff = elapsed + manual_skip;

        panel += 1;

        local_t = 0;

        _panel_len =
            panel_start[panel + 1] - panel_start[panel];

        _text_len = string_length(story_text[panel]);
    }

    // Finish after the last slide.

    else {

        finished = true;

        room_goto_next();

        exit;
    }
}

// -------------------- SLIDE FADE --------------------

var _actual_fade = min(
    max(0, fade_time),
    _panel_len * 0.5
);

if (_actual_fade > 0) {

    panel_alpha = clamp(
        min(local_t, _panel_len - local_t) / _actual_fade,
        0,
        1
    );

} else {

    panel_alpha = 1;
}

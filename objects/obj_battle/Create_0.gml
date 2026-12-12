
/// obj_battle Create

enum BS {
    INTRO, MENU, MOVE_SELECT, ITEM_SELECT, ACT_SELECT,
    MERCY, BAR, RESOLVE, SOULTIMATE, ENEMY_TURN,
    VICTORY, NEXT_ENEMY, END, DEFEAT
}

// ===================== HELPERS =====================

function hexc(_rgb) {
    return make_colour_rgb(
        (_rgb >> 16) & $FF,
        (_rgb >> 8) & $FF,
        _rgb & $FF
    );
}

function ease_to(_cur, _target, _rate) {
    var v = _cur + (_target - _cur) * _rate;
    if (abs(_target - v) < 0.002) return _target;
    return v;
}

function ghost_update(_ghost, _vis, _target) {
    if (_target >= _ghost) return _vis;
    return ease_to(_ghost, _target, 0.04);
}

function hp_colour(_p) {
    if (_p < 0.2) return PAL.red;
    if (_p < 0.5) return PAL.gold;
    return PAL.green;
}

function sprite_box(_spr, _max_w, _max_h) {
    if (_spr == -1) return { s: 1, w: 0, h: 0 };

    var s = min(
        _max_w / sprite_get_width(_spr),
        _max_h / sprite_get_height(_spr)
    );

    if (s >= 1) s = floor(s);

    return {
        s: s,
        w: sprite_get_width(_spr) * s,
        h: sprite_get_height(_spr) * s
    };
}

function draw_sprite_centered(_spr, _cx, _cy, _s, _col = c_white, _a = 1) {
    var dx = round(
        _cx + (sprite_get_xoffset(_spr) - sprite_get_width(_spr) * 0.5) * _s
    );

    var dy = round(
        _cy + (sprite_get_yoffset(_spr) - sprite_get_height(_spr) * 0.5) * _s
    );

    draw_sprite_ext(_spr, 0, dx, dy, _s, _s, 0, _col, _a);
}

function draw_shadow(_cx, _cy, _w, _h, _a = 0.3) {
    draw_set_alpha(_a);
    draw_set_colour(c_black);

    draw_ellipse(
        _cx - _w * 0.4,
        _cy + _h * 0.5 - 4,
        _cx + _w * 0.4,
        _cy + _h * 0.5 + 8,
        false
    );

    draw_set_alpha(1);
}

// ===================== SCREEN / FONT =====================

VW_MIN = 640;
VH_MIN = 480;

VW = VW_MIN;
VH = VH_MIN;

UI_S = 1;
UI_OX = 0;
UI_OY = 0;

win_w = -1;
win_h = -1;

ui_integer_scale = true;

ui_font = font_exists(fnt_pixel) ? fnt_pixel : -1;
draw_set_font(ui_font);

ui_text_scale = -1;

var _base_h = max(1, string_height("Mg"));

if (ui_text_scale > 0) TS = ui_text_scale;
else TS = max(1, floor(20 / _base_h + 0.5));

lh = _base_h * TS;

// ===================== PALETTE =====================

PAL = {
    bg_a: hexc($0E0E14),
    bg_b: hexc($1E1E2C),

    panel_a: hexc($232334),
    panel_b: hexc($181824),

    frame_a: hexc($EDE7DC),
    frame_b: hexc($D8D0C0),

    inner_a: hexc($14141E),
    inner_b: hexc($1E1E2A),

    edge: hexc($3A3A55),
    ink: hexc($0A0A10),

    gold: hexc($FFC93C),
    cyan: hexc($53E0E0),

    green: hexc($64E0A0),
    red: hexc($FF4D5E),

    text: hexc($EAE6DA),
    dim: hexc($9A96A8),

    btn: hexc($2A2A3E),
    btn_text: hexc($B7B2C4),

    dark_text: hexc($14141E),
    trail: hexc($F4F0E6)
};

// ===================== LAYOUT SIZES =====================

LIST_ROWS = 4;
ROW_H = lh + 8;

bottom_h = LIST_ROWS * ROW_H + 16;

// Increased HUD height to make room for the EXP bar.
hud_h = 78 + 2 * lh;

// Enemy header has separate lines for name, stats, HP and mercy.
en_head = 52 + 3 * lh;

// ===================== BATTLE DATA =====================

state = BS.INTRO;
return_state = -1;

active = global.player_party[global.active_index];
enemy = global.enemy_wild;

if (!variable_struct_exists(enemy, "spared")) {
    enemy.spared = false;
}

enemy_sprite = (
    sprite_exists(enemy.sprite)
    ? enemy.sprite
    : -1
);

partner_sprite = -1;

if (variable_struct_exists(active, "sprite")
&& sprite_exists(active.sprite)) {
    partner_sprite = active.sprite;
}

menu_cursor = 0;
list_cursor = 0;
list_scroll = 0;
soul_cursor = 0;

menu_states = [
    BS.MOVE_SELECT,
    BS.ACT_SELECT,
    BS.ITEM_SELECT,
    BS.MERCY
];

menu_options = [
    "FIGHT",
    "ACT",
    "ITEM",
    "MERCY"
];

bar_pos = 0;
bar_dir = 1;
bar_speed = 0.025;
bar_grade = 1;

pending_move = -1;
damage_this_atk = 0;

soul_gauge = 0;
soul_max = 100;
soul_ready = false;

battle_won = false;

function bar_grade_at(_p) {
    return 1.5 - abs(_p - 0.5);
}

// ===================== MENU HELPERS =====================

function list_items() {
    switch (state) {

        case BS.MOVE_SELECT:
            return active.moves;

        case BS.ACT_SELECT:
            return enemy.acts;

        default:
            return global.inventory;
    }
}

function list_follow(_cursor) {
    list_scroll = clamp(
        list_scroll,
        max(0, _cursor - (LIST_ROWS - 1)),
        _cursor
    );
}

function list_input(_n) {
    list_cursor = clamp(
        list_cursor + input_down_pressed() - input_up_pressed(),
        0,
        max(_n - 1, 0)
    );

    list_follow(list_cursor);

    if (input_cancel_pressed()) {
        state = BS.MENU;
        return false;
    }

    return input_confirm_pressed();
}

function mercy_ready() {
    return enemy.mercy_points >= enemy.mercy_threshold;
}

function mercy_txt() {
    return string(enemy.mercy_points)
    + "/"
    + string(enemy.mercy_threshold);
}

// ===================== MESSAGE SYSTEM =====================

msg_lines = [];
msg_index = 0;
msg_type_count = 0;
msg_type_speed = 1.5;

msg_waiting = false;
msg_stale = false;

function msg_queue(_lines) {
    if (msg_stale) {
        msg_lines = [];
        msg_index = 0;
        msg_type_count = 0;
        msg_stale = false;
    }

    for (var i = 0; i < array_length(_lines); i++) {
        array_push(msg_lines, _lines[i]);
    }
}

function msg_advance() {
    if (msg_index >= array_length(msg_lines) - 1) {
        return false;
    }

    msg_index++;
    msg_type_count = 0;

    return true;
}

function msg_line_done() {
    return array_length(msg_lines) == 0
    || msg_type_count >= string_length(msg_lines[msg_index]);
}

function say(_lines, _next = -1) {
    msg_queue(_lines);
    msg_waiting = true;

    if (_next != -1) return_state = _next;
}

function state_hint() {
    switch (state) {

        case BS.MENU:
            return "What will " + active.name + " do?";

        case BS.MOVE_SELECT:
            var m = active.moves[list_cursor];

            return m.name
            + "\nACC " + string(m.accuracy)
            + "   PP " + string(m.pp)
            + "/" + string(m.maxpp);

        case BS.ACT_SELECT:
            return "Choose an action for " + enemy.name + ".";

        case BS.ITEM_SELECT:
            return "Choose an item.";

        case BS.MERCY:
            return "Spare or flee?";

        case BS.SOULTIMATE:
            return "Choose the move to unleash!";

        case BS.BAR:
            return "Press Z in the gold zone!";
    }

    return "";
}

// ===================== VISUAL EFFECTS =====================

enemy_shake = 0;
enemy_flash = 0;
enemy_flash_max = 6;

player_shake = 0;
screen_shake = 0;

enemy_alpha = 1;

hp_bar_vis = enemy.cur_hp / enemy.max_hp;
hp_ghost = hp_bar_vis;

php_vis = active.cur_hp / active.max_hp;
php_ghost = php_vis;

soul_vis = 0;

floats = [];
motes = [];

function spawn_float(_x, _y, _text, _col, _scale = 1.5) {
    array_push(floats, {
        x: _x,
        y: _y,
        text: _text,
        col: _col,
        scale: _scale,
        life: 55
    });
}

function hit_enemy(_dmg, _big = false) {
    enemy.cur_hp = max(0, enemy.cur_hp - _dmg);

    if (_big) {
        enemy_shake = 12;
        enemy_flash_max = 10;
        screen_shake = 14;

        spawn_float(
            enemy_cx + irandom_range(-24, 24),
            enemy_cy - 20,
            string(_dmg),
            PAL.gold,
            2
        );

    } else {
        enemy_shake = 8;
        enemy_flash_max = 6;

        spawn_float(
            enemy_cx + irandom_range(-24, 24),
            enemy_cy - 20,
            string(_dmg),
            PAL.text,
            1.5
        );
    }

    enemy_flash = enemy_flash_max;
}

function hit_player(_dmg) {
    active.cur_hp = max(0, active.cur_hp - _dmg);

    player_shake = 8;

    spawn_float(
        player_cx,
        player_cy - 20,
        string(_dmg),
        PAL.red,
        1.5
    );
}

function heal_player(_amt) {
    active.cur_hp = min(active.max_hp, active.cur_hp + _amt);

    spawn_float(
        player_cx,
        player_cy - 20,
        "+" + string(_amt),
        PAL.green,
        1.5
    );
}

// ===================== DRAW HELPERS =====================

function ui_text(
    _x, _y, _str, _col,
    _scale = 1,
    _ha = fa_left,
    _va = fa_top,
    _shadow = true
) {
    var s = max(1, floor(_scale * TS + 0.5));

    var tx = floor(_x);
    var ty = floor(_y);

    draw_set_halign(_ha);
    draw_set_valign(_va);

    if (_shadow) {
        draw_set_colour(PAL.ink);

        draw_text_transformed(
            tx + TS,
            ty + TS,
            _str,
            s,
            s,
            0
        );
    }

    draw_set_colour(_col);

    draw_text_transformed(
        tx,
        ty,
        _str,
        s,
        s,
        0
    );
}

function ui_text_wrap(_x, _y, _str, _col, _w) {
    var tx = floor(_x);
    var ty = floor(_y);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

    draw_set_colour(PAL.ink);

    draw_text_ext_transformed(
        tx + TS,
        ty + TS,
        _str,
        -1,
        _w / TS,
        TS,
        TS,
        0
    );

    draw_set_colour(_col);

    draw_text_ext_transformed(
        tx,
        ty,
        _str,
        -1,
        _w / TS,
        TS,
        TS,
        0
    );
}

function ui_panel(_x, _y, _w, _h, _accent = -1, _accent_bottom = false) {

    draw_set_alpha(0.35);
    draw_set_colour(c_black);

    draw_rectangle(
        _x + 3,
        _y + 3,
        _x + _w + 3,
        _y + _h + 3,
        false
    );

    draw_set_alpha(1);

    draw_rectangle_colour(
        _x, _y,
        _x + _w, _y + _h,
        PAL.panel_a,
        PAL.panel_a,
        PAL.panel_b,
        PAL.panel_b,
        false
    );

    draw_set_colour(PAL.edge);
    draw_rectangle(_x, _y, _x + _w, _y + _h, true);

    if (_accent != -1) {

        draw_set_colour(_accent);

        if (_accent_bottom) {
            draw_rectangle(
                _x,
                _y + _h - 2,
                _x + _w,
                _y + _h,
                false
            );
        } else {
            draw_rectangle(
                _x,
                _y,
                _x + _w,
                _y + 2,
                false
            );
        }
    }
}

function ui_bar(
    _x, _y, _w, _h,
    _pct, _col,
    _ghost_pct = -1,
    _ghost_col = c_white
) {
    var iw = _w - 2;

    draw_set_colour(PAL.ink);
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);

    if (_ghost_pct > _pct) {
        draw_set_colour(_ghost_col);

        draw_rectangle(
            _x + 1,
            _y + 1,
            _x + 1 + iw * _ghost_pct,
            _y + _h - 1,
            false
        );
    }

    if (_pct > 0) {

        draw_set_colour(_col);

        draw_rectangle(
            _x + 1,
            _y + 1,
            _x + 1 + iw * _pct,
            _y + _h - 1,
            false
        );

        draw_set_alpha(0.25);
        draw_set_colour(c_white);

        draw_rectangle(
            _x + 1,
            _y + 1,
            _x + 1 + iw * _pct,
            _y + 1 + max(1, floor(_h / 3)),
            false
        );

        draw_set_alpha(1);
    }
}

function ui_button(_x, _y, _w, _h, _label, _selected) {

    var col = _selected ? PAL.dark_text : PAL.btn_text;

    if (_selected) {

        var pulse = round(sin(current_time / 150) * 0.8 + 0.8);

        draw_set_colour(PAL.gold);

        draw_rectangle(
            _x - pulse,
            _y - pulse,
            _x + _w + pulse,
            _y + _h + pulse,
            false
        );

    } else {

        draw_set_colour(PAL.btn);
        draw_rectangle(_x, _y, _x + _w, _y + _h, false);

        draw_set_colour(PAL.edge);
        draw_rectangle(_x, _y, _x + _w, _y + _h, true);
    }

    ui_text(
        _x + _w * 0.5,
        _y + _h * 0.5,
        _label,
        col,
        1,
        fa_center,
        fa_middle,
        !_selected
    );
}

// ===================== RESPONSIVE LAYOUT =====================

function layout_rebuild() {

    win_w = window_get_width();
    win_h = window_get_height();

    if (win_w > 0 && win_h > 0) {
        display_set_gui_size(win_w, win_h);
    }

    var gw = display_get_gui_width();
    var gh = display_get_gui_height();

    UI_S = min(gw / VW_MIN, gh / VH_MIN);

    if (ui_integer_scale && UI_S >= 1) {
        UI_S = floor(UI_S);
    } else {
        UI_S = max(UI_S, 0.01);
    }

    VW = max(VW_MIN, floor(gw / UI_S));
    VH = max(VH_MIN, floor(gh / UI_S));

    UI_OX = floor((gw - VW * UI_S) * 0.5);
    UI_OY = floor((gh - VH * UI_S) * 0.5);

    var m = 12;

    var lw = clamp(floor(VW * 0.39), 250, 360);
    var mw = clamp(floor(VW * 0.38), 244, 320);

    var by = VH - m - bottom_h;
    var ex = m + lw + m;

    L = {
        hud: {
            x: m,
            y: m,
            w: lw,
            h: hud_h
        },

        msg: {
            x: m,
            y: by,
            w: VW - m * 3 - mw,
            h: bottom_h
        },

        menu: {
            x: VW - m - mw,
            y: by,
            w: mw,
            h: bottom_h
        },

        enemy: {
            x: ex,
            y: m,
            w: VW - ex - m,
            h: by - 2 * m
        }
    };

    enemy_cx = L.enemy.x + L.enemy.w * 0.5;

    enemy_cy = L.enemy.y + en_head
    + (L.enemy.h - en_head - 12) * 0.5;

    var _top = L.hud.y + L.hud.h + 12;
    var _bot = L.enemy.y + L.enemy.h;

    player_cx = L.hud.x + L.hud.w * 0.5;
    player_cy = (_top + _bot) * 0.5 - 8;

    eb = sprite_box(
        enemy_sprite,
        L.enemy.w * 0.7,
        (L.enemy.h - en_head - 12) * 0.8
    );

    pb = sprite_box(
        partner_sprite,
        L.hud.w - 20,
        (_bot - _top) * 0.7
    );

    motes = [];

    repeat (ceil(VW * VH / 7680)) {
        array_push(motes, {
            x: random(VW),
            y: random(VH),
            spd: random_range(0.08, 0.35),
            r: choose(1, 1, 2),
            a: random_range(0.15, 0.45)
        });
    }
}

layout_rebuild();

// ===================== FIRST-BATTLE TUTORIAL =====================

if (!variable_global_exists("battle_tutorial_seen")) {

    ini_open("battle_tutorial.ini");

    global.battle_tutorial_seen =
        (ini_read_real("battle", "seen", 0) == 1);

    ini_close();
}

if (!global.battle_tutorial_seen) {

    global.battle_tutorial_seen = true;

    ini_open("battle_tutorial.ini");
    ini_write_real("battle", "seen", 1);
    ini_close();

    say([
        "A wild " + enemy.name + " appears!",
        "BATTLE GUIDE: Use the arrow keys to choose a command.",
        "Press Z, ENTER, or SPACE to confirm. Press X or ESC to go back.",
        "FIGHT: Choose a move, then press confirm in the timing bar. Aim for the centre!",
        "ACT: Interact with the enemy to build MERCY. When ready, choose MERCY and SPARE.",
        "ITEM: Use healing items to recover HP.",
        "SOULTIMATE: Press Q when your SOUL gauge is full to unleash a powerful move!",
        "That's everything! Choose your first action."
    ]);

} else {

    say([
        "A wild " + enemy.name + " appears!",
        "It looks dangerous."
    ]);
}

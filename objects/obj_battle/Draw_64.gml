
/// obj_battle Draw GUI

var gw = display_get_gui_width();
var gh = display_get_gui_height();

var old_filter = gpu_get_texfilter();
gpu_set_texfilter(false);

draw_set_alpha(1);
draw_set_colour(c_black);
draw_rectangle(0, 0, gw, gh, false);

// ===================== SCALE =====================

var shk = (screen_shake > 0) ? ceil(screen_shake / 5) : 0;

var old_world = matrix_get(matrix_world);

matrix_set(
    matrix_world,
    matrix_build(
        UI_OX + irandom_range(-shk, shk) * UI_S,
        UI_OY + irandom_range(-shk, shk) * UI_S,
        0, 0, 0, 0,
        UI_S, UI_S, 1
    )
);

draw_set_font(ui_font);

// ===================== BACKGROUND =====================

draw_rectangle_colour(
    -16, -16,
    VW + 16, VH + 16,
    PAL.bg_a,
    PAL.bg_a,
    PAL.bg_b,
    PAL.bg_b,
    false
);

draw_set_colour(PAL.dim);

for (var i = 0; i < array_length(motes); i++) {

    var mo = motes[i];

    var mx = floor(mo.x);
    var my = floor(mo.y);

    draw_set_alpha(mo.a);

    draw_rectangle(
        mx, my,
        mx + mo.r,
        my + mo.r,
        false
    );
}

draw_set_alpha(1);

// ===================== PLAYER HUD =====================

var hud = L.hud;

var hx = hud.x + (
    (player_shake > 0) ? irandom_range(-3, 3) : 0
);

var hy = hud.y;

ui_panel(hx, hy, hud.w, hud.h, PAL.gold);

ui_text(
    hx + 10,
    hy + 8,
    active.name,
    PAL.gold
);

ui_text(
    hx + hud.w - 10,
    hy + 8,
    "Lv " + string(active.level),
    PAL.text,
    1,
    fa_right
);

// ===================== PLAYER HP =====================

var hb_y = hy + 8 + lh + 6;

ui_bar(
    hx + 10,
    hb_y,
    hud.w - 20,
    12,
    php_vis,
    hp_colour(php_vis),
    php_ghost,
    PAL.trail
);

var ht_y = hb_y + 16;

ui_text(
    hx + 10,
    ht_y,
    "HP",
    PAL.dim
);

ui_text(
    hx + hud.w - 10,
    ht_y,
    string(active.cur_hp)
    + " / "
    + string(active.max_hp),
    PAL.text,
    1,
    fa_right
);

// ===================== SOULTIMATE =====================

var sb_y = ht_y + lh + 6;

var soul_lw = max(
    string_width("SOUL"),
    string_width("[Q]")
) * TS + 8;

if (soul_ready) {
    draw_set_alpha(0.65 + 0.35 * sin(current_time / 120));
}

ui_text(
    hx + 10,
    sb_y + 6,
    soul_ready ? "[Q]" : "SOUL",
    soul_ready ? PAL.gold : PAL.dim,
    1,
    fa_left,
    fa_middle
);

draw_set_alpha(1);

var soul_col = soul_ready
    ? merge_colour(PAL.cyan, PAL.gold, 0.5 + 0.5 * sin(current_time / 120))
    : PAL.cyan;

ui_bar(
    hx + 10 + soul_lw,
    sb_y,
    hud.w - 20 - soul_lw,
    12,
    soul_vis,
    soul_col
);

// ===================== PLAYER EXP =====================

var exp_y = sb_y + 14;

var exp_pct = 1;

if (active.level < global.MAX_LEVEL) {
    exp_pct = active.exp / max(1, active.exp_next);
}

ui_text(
    hx + 10,
    exp_y,
    "EXP",
    PAL.dim
);

var exp_label = (
    active.level >= global.MAX_LEVEL
    ? "MAX"
    : string(active.exp) + " / " + string(active.exp_next)
);

ui_text(
    hx + hud.w - 10,
    exp_y,
    exp_label,
    PAL.gold,
    1,
    fa_right
);

var exp_bar_y = exp_y + lh;

ui_bar(
    hx + 10,
    exp_bar_y,
    hud.w - 20,
    7,
    exp_pct,
    PAL.gold
);

// ===================== PARTNER =====================

if (partner_sprite != -1) {

    var psx = (player_shake > 0) ? irandom_range(-4, 4) : 0;

    draw_shadow(
        player_cx,
        player_cy,
        pb.w,
        pb.h
    );

    draw_sprite_centered(
        partner_sprite,
        player_cx + psx,
        player_cy + round(sin(current_time / 420 + 1) * 2),
        pb.s
    );
}

// ===================== ENEMY PANEL =====================

var en = L.enemy;

draw_set_alpha(0.35);
draw_set_colour(c_black);

draw_rectangle(
    en.x + 3,
    en.y + 3,
    en.x + en.w + 3,
    en.y + en.h + 3,
    false
);

draw_set_alpha(1);

draw_rectangle_colour(
    en.x,
    en.y,
    en.x + en.w,
    en.y + en.h,
    PAL.frame_a,
    PAL.frame_a,
    PAL.frame_b,
    PAL.frame_b,
    false
);

draw_rectangle_colour(
    en.x + 4,
    en.y + 4,
    en.x + en.w - 4,
    en.y + en.h - 4,
    PAL.inner_a,
    PAL.inner_a,
    PAL.inner_b,
    PAL.inner_b,
    false
);

// ===================== ENEMY NAME AND LEVEL =====================

ui_text(
    en.x + 16,
    en.y + 8,
    enemy.name + "  Lv " + string(enemy.level),
    PAL.gold
);

// ATK / DEF have their own row.

ui_text(
    en.x + en.w - 16,
    en.y + 8 + lh,
    "ATK " + string(enemy.atk)
    + "  DEF " + string(enemy.def),
    PAL.btn_text,
    1,
    fa_right
);

// ===================== ENEMY HP =====================

var eb_y = en.y + 16 + 2 * lh;

ui_bar(
    en.x + 16,
    eb_y,
    en.w - 32,
    12,
    hp_bar_vis,
    hp_colour(hp_bar_vis),
    hp_ghost,
    PAL.trail
);

// ===================== ENEMY MERCY =====================

var mr_y = eb_y + 18;

var mercy_pct = clamp(
    enemy.mercy_points / max(1, enemy.mercy_threshold),
    0,
    1
);

ui_bar(
    en.x + 16,
    mr_y,
    en.w - 32,
    6,
    mercy_pct,
    (mercy_pct >= 1) ? PAL.green : PAL.cyan
);

ui_text(
    en.x + 16,
    mr_y + 10,
    "MERCY " + mercy_txt(),
    PAL.dim
);

// ===================== ENEMY SPRITE =====================

if (enemy_sprite != -1) {

    var ey = enemy_cy + round(sin(current_time / 380) * 3);

    var ex = enemy_cx + (
        (enemy_shake > 0) ? irandom_range(-6, 6) : 0
    );

    draw_shadow(
        enemy_cx,
        enemy_cy,
        eb.w,
        eb.h,
        0.3 * enemy_alpha
    );

    var flashing = (
        enemy_flash > 0
        && enemy_flash mod 2 == 0
    );

    if (flashing) {
        gpu_set_fog(true, c_white, 0, 1);
    }

    draw_sprite_centered(
        enemy_sprite,
        ex,
        ey,
        eb.s,
        c_white,
        enemy_alpha
    );

    if (flashing) {
        gpu_set_fog(false, c_white, 0, 0);
    }

    if (enemy_flash > 0) {

        draw_set_alpha(
            0.6 * enemy_flash / enemy_flash_max
        );

        draw_set_colour(c_white);

        draw_circle(
            enemy_cx,
            enemy_cy,
            30 + (enemy_flash_max - enemy_flash) * 8,
            true
        );

        draw_set_alpha(1);
    }
}

// ===================== FLOATING NUMBERS =====================

for (var i = 0; i < array_length(floats); i++) {

    var f = floats[i];

    draw_set_alpha(
        clamp(f.life / 18, 0, 1)
    );

    ui_text(
        f.x,
        f.y,
        f.text,
        f.col,
        f.scale,
        fa_center,
        fa_middle
    );
}

draw_set_alpha(1);

// ===================== MESSAGE BOX =====================

var mb = L.msg;

ui_panel(
    mb.x,
    mb.y,
    mb.w,
    mb.h,
    PAL.cyan
);

var txt = "";

if (array_length(msg_lines) > 0) {

    txt = string_copy(
        msg_lines[msg_index],
        1,
        floor(msg_type_count)
    );
}

if (!msg_waiting) {

    var hint = state_hint();

    if (hint != "") {
        txt = hint;
    }
}

ui_text_wrap(
    mb.x + 14,
    mb.y + 14,
    txt,
    PAL.text,
    mb.w - 28
);

// ===================== MESSAGE ARROW =====================

if (
    state == BS.END
    || state == BS.DEFEAT
    || (msg_waiting && msg_line_done())
) {

    if ((current_time mod 800) < 480) {

        var ax = mb.x + mb.w - 26;
        var ay = mb.y + mb.h - 22;

        draw_set_colour(PAL.cyan);

        draw_triangle(
            ax, ay,
            ax + 12, ay,
            ax + 6, ay + 8,
            false
        );
    }
}

// ===================== MENU PANEL =====================

var mn = L.menu;

ui_panel(
    mn.x,
    mn.y,
    mn.w,
    mn.h,
    PAL.cyan,
    true
);

switch (state) {

    // ================= MAIN MENU =================

    case BS.MENU:

        var gbw = (mn.w - 24) / 2;
        var gbh = (mn.h - 24) / 2;

        for (var i = 0; i < 4; i++) {

            ui_button(
                mn.x + 8 + (i mod 2) * (gbw + 8),
                mn.y + 8 + (i div 2) * (gbh + 8),
                gbw,
                gbh,
                menu_options[i],
                i == menu_cursor
            );
        }

    break;

    // ================= MOVE / ACT / ITEM =================

    case BS.MOVE_SELECT:
    case BS.ACT_SELECT:
    case BS.ITEM_SELECT:

        var items = list_items();
        var total = array_length(items);

        if (total == 0) {

            ui_text(
                mn.x + mn.w * 0.5,
                mn.y + mn.h * 0.5,
                "(empty)",
                PAL.dim,
                1,
                fa_center,
                fa_middle
            );
        }

        for (
            var i = 0;
            i < LIST_ROWS && list_scroll + i < total;
            i++
        ) {

            var idx = list_scroll + i;
            var it = items[idx];

            var ry = mn.y + 8 + i * ROW_H;
            var ymid = ry + (ROW_H - 2) * 0.5;

            var is_sel = (idx == list_cursor);
            var tcol = is_sel ? PAL.dark_text : PAL.text;

            var lab;
            var right = "";
            var empty = false;

            if (state == BS.MOVE_SELECT) {

                lab = it.name;
                right = string(it.pp) + "/" + string(it.maxpp);
                empty = (it.pp <= 0);

            } else if (state == BS.ITEM_SELECT) {

                lab = it.name;
                right = "x" + string(it.qty);
                empty = (it.qty <= 0);

            } else {

                lab = string_upper(string(it));
            }

            if (is_sel) {

                draw_set_colour(PAL.gold);

                draw_rectangle(
                    mn.x + 6,
                    ry,
                    mn.x + mn.w - 20,
                    ry + ROW_H - 2,
                    false
                );
            }

            draw_set_alpha(empty ? 0.35 : 1);

            ui_text(
                mn.x + 14,
                ymid,
                lab,
                tcol,
                1,
                fa_left,
                fa_middle,
                !is_sel
            );

            if (right != "") {

                ui_text(
                    mn.x + mn.w - 28,
                    ymid,
                    right,
                    tcol,
                    1,
                    fa_right,
                    fa_middle,
                    !is_sel
                );
            }

            draw_set_alpha(1);
        }

        // Scroll arrows.

        draw_set_colour(PAL.cyan);

        var arx = mn.x + mn.w - 16;

        if (list_scroll > 0) {

            draw_triangle(
                arx, mn.y + 14,
                arx + 8, mn.y + 14,
                arx + 4, mn.y + 7,
                false
            );
        }

        if (list_scroll + LIST_ROWS < total) {

            draw_triangle(
                arx, mn.y + mn.h - 14,
                arx + 8, mn.y + mn.h - 14,
                arx + 4, mn.y + mn.h - 7,
                false
            );
        }

    break;

    // ================= MERCY =================

    case BS.MERCY:

        var mbh = (mn.h - 24) / 2;

        for (var i = 0; i < 2; i++) {

            ui_button(
                mn.x + 8,
                mn.y + 8 + i * (mbh + 8),
                mn.w - 16,
                mbh,
                (i == 0) ? "Spare" : "Flee",
                i == list_cursor
            );
        }

        if (mercy_ready()) {

            ui_text(
                mn.x + mn.w - 20,
                mn.y + 8 + mbh * 0.5,
                "READY",
                PAL.green,
                1,
                fa_right,
                fa_middle
            );
        }

    break;
}

// ===================== TIMING BAR =====================

if (state == BS.BAR) {

    var tb_w = min(560, VW - 64);
    var tb_h = 28;

    var tb_x = VW * 0.5 - tb_w * 0.5;
    var tb_y = VH * 0.5 - tb_h * 0.5;

    ui_panel(
        tb_x - 16,
        tb_y - lh - 22,
        tb_w + 32,
        tb_h + 2 * lh + 52,
        PAL.gold
    );

    ui_text(
        VW * 0.5,
        tb_y - 12 - lh * 0.5,
        "TIMING",
        PAL.gold,
        1,
        fa_center,
        fa_middle
    );

    draw_set_colour(PAL.ink);

    draw_rectangle(
        tb_x - 2,
        tb_y - 2,
        tb_x + tb_w + 2,
        tb_y + tb_h + 2,
        false
    );

    var slices = 48;

    for (var i = 0; i < slices; i++) {

        draw_set_colour(
            merge_colour(
                PAL.btn,
                PAL.gold,
                (bar_grade_at((i + 0.5) / slices) - 1) * 2
            )
        );

        draw_rectangle(
            tb_x + tb_w * i / slices,
            tb_y,
            tb_x + tb_w * (i + 1) / slices - 0.5,
            tb_y + tb_h,
            false
        );
    }

    // Centre mark.

    draw_set_colour(PAL.dark_text);

    draw_rectangle(
        tb_x + tb_w * 0.5 - 1,
        tb_y,
        tb_x + tb_w * 0.5 + 1,
        tb_y + tb_h,
        false
    );

    // Cursor.

    var cur_x = floor(tb_x + tb_w * bar_pos);

    draw_set_colour(PAL.ink);

    draw_rectangle(
        cur_x - 4,
        tb_y - 6,
        cur_x + 4,
        tb_y + tb_h + 6,
        false
    );

    draw_set_colour(c_white);

    draw_rectangle(
        cur_x - 3,
        tb_y - 5,
        cur_x + 3,
        tb_y + tb_h + 5,
        false
    );

    ui_text(
        VW * 0.5,
        tb_y + tb_h + 14 + lh * 0.5,
        "x" + string_format(bar_grade_at(bar_pos), 1, 2)
        + "   PRESS Z",
        PAL.text,
        1,
        fa_center,
        fa_middle
    );
}

// ===================== SOULTIMATE WHEEL =====================

if (state == BS.SOULTIMATE) {

    draw_set_alpha(0.6);
    draw_set_colour(c_black);

    draw_rectangle(
        -16, -16,
        VW + 16, VH + 16,
        false
    );

    draw_set_alpha(1);

    var wcx = VW * 0.5;
    var wcy = VH * 0.44;

    var wr = 104;
    var wn = array_length(active.moves);

    ui_text(
        wcx,
        wcy - wr - 44,
        "SOULTIMATE",
        PAL.gold,
        2,
        fa_center,
        fa_middle
    );

    draw_set_colour(PAL.text);
    draw_circle(wcx, wcy, wr + 4, false);

    draw_set_colour(PAL.ink);
    draw_circle(wcx, wcy, wr, false);

    draw_set_colour(PAL.edge);

    for (var i = 0; i < wn; i++) {

        var a = 90 - (360 / wn) * i;

        draw_line_width(
            wcx,
            wcy,
            wcx + lengthdir_x(wr, a),
            wcy + lengthdir_y(wr, a),
            2
        );
    }

    for (var i = 0; i < wn; i++) {

        var a = 90 - (360 / wn) * i;

        var nx = wcx + lengthdir_x(wr, a);
        var ny = wcy + lengthdir_y(wr, a);

        var chosen = (i == soul_cursor);

        draw_set_colour(chosen ? PAL.gold : PAL.red);

        draw_circle(
            nx,
            ny,
            chosen ? 22 + round(sin(current_time / 140)) : 18,
            false
        );

        ui_text(
            nx,
            ny,
            string(i + 1),
            chosen ? PAL.dark_text : c_white,
            1,
            fa_center,
            fa_middle,
            false
        );
    }

    draw_set_colour(PAL.gold);
    draw_circle(wcx, wcy, 10, false);

    var smv = active.moves[soul_cursor];

    ui_text(
        wcx,
        wcy + wr + 34,
        smv.name + "   PP "
        + string(smv.pp) + "/" + string(smv.maxpp),
        PAL.text,
        1,
        fa_center,
        fa_middle
    );

    ui_text(
        wcx,
        wcy + wr + 40 + lh,
        "< >  choose    Z  unleash    X  back",
        PAL.dim,
        1,
        fa_center,
        fa_middle
    );
}

// ===================== RESET DRAW STATE =====================

matrix_set(matrix_world, old_world);

gpu_set_texfilter(old_filter);

draw_set_halign(fa_left);
draw_set_valign(fa_top);

draw_set_alpha(1);
draw_set_colour(c_white);

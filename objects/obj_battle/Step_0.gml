
/// obj_battle Step

// ===================== WINDOW RESIZE =====================

var _ww = window_get_width();
var _wh = window_get_height();

if (_ww > 0 && _wh > 0 && (_ww != win_w || _wh != win_h)) {
    layout_rebuild();
}

// ===================== TIMERS =====================

enemy_shake = max(0, enemy_shake - 1);
enemy_flash = max(0, enemy_flash - 1);
player_shake = max(0, player_shake - 1);
screen_shake = max(0, screen_shake - 1);

var e_target = enemy.cur_hp / max(1, enemy.max_hp);
var p_target = active.cur_hp / max(1, active.max_hp);

hp_bar_vis = ease_to(hp_bar_vis, e_target, 0.25);
hp_ghost = ghost_update(hp_ghost, hp_bar_vis, e_target);

php_vis = ease_to(php_vis, p_target, 0.25);
php_ghost = ghost_update(php_ghost, php_vis, p_target);

soul_vis = ease_to(soul_vis, soul_gauge / soul_max, 0.15);

enemy_alpha = ease_to(
    enemy_alpha,
    battle_won ? 0 : 1,
    0.06
);

// ===================== FLOATING NUMBERS =====================

for (var i = array_length(floats) - 1; i >= 0; i--) {

    floats[i].y -= 0.5;

    if (--floats[i].life <= 0) {
        array_delete(floats, i, 1);
    }
}

// ===================== BACKGROUND PARTICLES =====================

for (var i = 0; i < array_length(motes); i++) {

    var mo = motes[i];

    mo.y -= mo.spd;

    if (mo.y < -4) {
        mo.y = VH + 4;
        mo.x = random(VW);
    }
}

// ===================== MESSAGE BLOCKING =====================

if (msg_waiting) {

    if (array_length(msg_lines) > 0) {

        var full_len = string_length(msg_lines[msg_index]);

        var typing = (msg_type_count < full_len);

        if (typing) {
            msg_type_count += msg_type_speed;
        }

        if (input_confirm_pressed()) {

            if (typing) {

                msg_type_count = full_len;

            } else if (!msg_advance()) {

                msg_waiting = false;
                msg_stale = true;

                if (return_state != -1) {
                    state = return_state;
                    return_state = -1;
                }
            }
        }

        exit;
    }

    msg_waiting = false;
}

// ===================== MAIN STATE MACHINE =====================

switch (state) {

    // ================= INTRO =================

    case BS.INTRO:

        state = BS.MENU;

    break;

    // ================= MAIN MENU =================

    case BS.MENU:

        if (soul_ready && input_soultimate_pressed()) {
            state = BS.SOULTIMATE;
            soul_cursor = 0;
            break;
        }

        menu_cursor = wrap(
            menu_cursor
            + input_right_pressed()
            - input_left_pressed(),
            4
        );

        if (input_up_pressed() || input_down_pressed()) {
            menu_cursor = (menu_cursor + 2) mod 4;
        }

        if (input_confirm_pressed()) {

            state = menu_states[menu_cursor];

            list_cursor = 0;
            list_scroll = 0;
        }

    break;

    // ================= FIGHT =================

    case BS.MOVE_SELECT:

        if (list_input(array_length(active.moves))) {

            var mv = active.moves[list_cursor];

            if (mv.pp <= 0) {

                say([
                    active.name + " has no PP left for " + mv.name + "!"
                ]);

                break;
            }

            pending_move = mv;

            if (irandom(99) >= mv.accuracy) {

                mv.pp--;

                spawn_float(
                    enemy_cx,
                    enemy_cy - 20,
                    "MISS",
                    PAL.dim,
                    1.4
                );

                say([
                    active.name + " used " + mv.name + "!",
                    "But it missed!"
                ], BS.ENEMY_TURN);

                break;
            }

            bar_pos = 0;
            bar_dir = 1;
            bar_grade = 1;

            state = BS.BAR;
        }

    break;

    // ================= TIMING BAR =================

    case BS.BAR:

        bar_pos += bar_speed * bar_dir;

        if (bar_pos >= 1 || bar_pos <= 0) {

            bar_pos = clamp(bar_pos, 0, 1);

            bar_dir = -bar_dir;
        }

        if (input_confirm_pressed()) {

            pending_move.pp--;

            bar_grade = bar_grade_at(bar_pos);

            damage_this_atk = round(
                calc_damage(active, pending_move, enemy)
                * bar_grade
            );

            var lbl = "WEAK";
            var lcol = PAL.dim;

            if (bar_grade >= 1.45) {
                lbl = "PERFECT!";
                lcol = PAL.gold;

            } else if (bar_grade >= 1.30) {
                lbl = "GREAT!";
                lcol = PAL.green;

            } else if (bar_grade >= 1.15) {
                lbl = "GOOD";
                lcol = PAL.text;
            }

            spawn_float(
                enemy_cx,
                enemy_cy - 64,
                lbl,
                lcol,
                1.3
            );

            state = BS.RESOLVE;
        }

    break;

    // ================= RESOLVE PLAYER ATTACK =================

    case BS.RESOLVE:

        hit_enemy(damage_this_atk);

        soul_gauge = min(soul_max, soul_gauge + 18);

        say([
            active.name + " used " + pending_move.name + "!",
            "It dealt " + string(damage_this_atk) + " damage!"
        ], (enemy.cur_hp <= 0) ? BS.VICTORY : BS.ENEMY_TURN);

    break;

    // ================= ACT =================

    case BS.ACT_SELECT:

        if (list_input(array_length(enemy.acts))) {

            var act_id = enemy.acts[list_cursor];

            if (act_id == "check") {

                say([
                    enemy.name + " — Lv " + string(enemy.level)
                    + " ATK " + string(enemy.atk)
                    + " DEF " + string(enemy.def),

                    "It looks "
                    + (mercy_ready() ? "ready to spare." : "aggressive.")
                ], BS.ENEMY_TURN);

            } else {

                enemy.mercy_points++;

                spawn_float(
                    enemy_cx,
                    enemy_cy - 30,
                    "MERCY +1",
                    PAL.cyan,
                    1.3
                );

                say([
                    "You " + act_id + " " + enemy.name + "...!",

                    enemy.name + " looks pacified ("
                    + mercy_txt() + ")."
                ], BS.ENEMY_TURN);
            }
        }

    break;

    // ================= ITEM =================

    case BS.ITEM_SELECT:

        if (list_input(array_length(global.inventory))) {

            if (array_length(global.inventory) == 0) {

                say(["Your bag is empty!"]);

                break;
            }

            var it = global.inventory[list_cursor];

            if (it.qty <= 0) {

                say(["No " + it.name + " left!"]);

            } else if (
                it.effect == "heal"
                && active.cur_hp >= active.max_hp
            ) {

                say([active.name + "'s HP is already full!"]);

            } else {

                it.qty--;

                var lines = [
                    active.name + " used " + it.name + "!"
                ];

                if (it.effect == "heal") {

                    var heal = min(
                        it.power,
                        active.max_hp - active.cur_hp
                    );

                    heal_player(heal);

                    array_push(
                        lines,
                        "Recovered " + string(heal) + " HP."
                    );

                } else {

                    array_push(lines, "But nothing happened.");
                }

                say(lines, BS.ENEMY_TURN);
            }
        }

    break;

    // ================= MERCY =================

    case BS.MERCY:

        if (input_up_pressed() || input_down_pressed()) {
            list_cursor = 1 - list_cursor;
        }

        if (input_cancel_pressed()) {
            state = BS.MENU;
            break;
        }

        if (!input_confirm_pressed()) break;

        if (list_cursor == 0) {

            if (mercy_ready()) {

                enemy.spared = true;

                state = BS.VICTORY;

            } else {

                say([
                    "You can't spare " + enemy.name + " yet!",
                    "Try ACTing first (" + mercy_txt() + ")."
                ], BS.ENEMY_TURN);
            }

        } else if (
            random(1) < 0.6 + 0.25 * (active.spd >= enemy.spd)
        ) {

            say(["You fled successfully!"], BS.END);

        } else {

            say(["You couldn't get away!"], BS.ENEMY_TURN);
        }

    break;

    // ================= SOULTIMATE =================

    case BS.SOULTIMATE:

        soul_cursor = wrap(
            soul_cursor
            + input_right_pressed()
            - input_left_pressed(),
            array_length(active.moves)
        );

        if (input_cancel_pressed()) {
            state = BS.MENU;
            break;
        }

        if (input_confirm_pressed()) {

            var mv = active.moves[soul_cursor];

            if (mv.pp <= 0) {

                say(["No energy left for " + mv.name + "!"]);

                break;
            }

            mv.pp--;

            var dmg = round(
                calc_damage(active, mv, enemy) * 2.5
            );

            hit_enemy(dmg, true);

            soul_gauge = 0;
            soul_ready = false;

            say([
                active.name + " unleashes SOULTIMATE: " + mv.name + "!",
                "MASSIVE damage — " + string(dmg) + "!"
            ], (enemy.cur_hp <= 0) ? BS.VICTORY : BS.ENEMY_TURN);
        }

    break;

    // ================= ENEMY TURN =================

    case BS.ENEMY_TURN:

        var enemy_move = pick(enemy.moves);

        var lines = [
            enemy.name + " used " + enemy_move.name + "!"
        ];

        // Partner auto-attack.
        var pdmg = 3 + irandom(5);

        hit_enemy(pdmg);

        if (enemy.cur_hp <= 0) {

            array_push(
                lines,
                active.name + "'s partner takes down " + enemy.name + "!"
            );

            say(lines, BS.VICTORY);

            break;
        }

        array_push(
            lines,
            "Your partner chips for " + string(pdmg) + " damage!"
        );

        // Enemy damage scales through its level-adjusted ATK.
        var edmg = max(
            1,
            round(
                (enemy.atk * 1.6 - active.def * 0.6)
                * random_range(0.85, 1.15)
            )
        );

        hit_player(edmg);

        array_push(
            lines,
            enemy.name + " hits you for " + string(edmg) + " damage!"
        );

        if (active.cur_hp <= 0) {

            array_push(
                lines,
                active.name + " can't fight anymore..."
            );

            say(lines, BS.DEFEAT);

            break;
        }

        soul_gauge = min(soul_max, soul_gauge + 22);

        soul_ready = (soul_gauge >= soul_max);

        if (soul_ready) {
            array_push(lines, "SOULTIMATE is READY! (press Q)");
        }

        say(lines, BS.MENU);

    break;

    // ================= VICTORY / EXP / LEVEL UP =================

    case BS.VICTORY:

        // Fade the defeated enemy.
        battle_won = true;

        var lines = [];

        if (enemy.spared) {
            array_push(lines, "You spared " + enemy.name + "!");
        } else {
            array_push(lines, enemy.name + " was defeated!");
        }

        // Calculate EXP from enemy level and current player level.
        var earned_exp = exp_reward_for_enemy(
            enemy.level,
            active.level
        );

        active.exp += earned_exp;

        array_push(
            lines,
            "You earned " + string(earned_exp) + " EXP!"
        );

        // ===================== LEVEL UP LOOP =====================

        while (
            active.level < global.MAX_LEVEL
            && active.exp >= active.exp_next
        ) {

            active.exp -= active.exp_next;

            active.level++;

            // Stat growth.
            active.max_hp += 8;
            active.cur_hp += 8;

            active.atk += 2;
            active.def += 2;
            active.spd += 1;

            // Calculate the next EXP requirement.
            active.exp_next = exp_required_for_level(active.level);

            spawn_float(
                player_cx,
                player_cy - 40,
                "LEVEL UP!",
                PAL.gold,
                1.6
            );

            array_push(
                lines,
                active.name + " grew to Lv " + string(active.level) + "!"
            );

            array_push(
                lines,
                "HP +8   ATK +2   DEF +2   SPD +1!"
            );
        }

        // Maximum level reached.
        if (active.level >= global.MAX_LEVEL) {

            active.level = global.MAX_LEVEL;
            active.exp = 0;
            active.exp_next = 0;

            array_push(lines, "You reached the maximum level!");
        }

        // ===================== NEXT ENEMY? =====================

        var last_enemy = (
            global.battle_enemy_index
            >= array_length(global.battle_enemy_templates) - 1
        );

        if (!last_enemy) {

            // Prepare the next enemy, but don't display it yet.
            global.battle_enemy_index++;

            global.pending_battle_enemy = make_enemy_for_level(
                global.battle_enemy_templates[global.battle_enemy_index],
                global.battle_enemy_levels[global.battle_enemy_index]
            );

            say(lines, BS.NEXT_ENEMY);

        } else {

            // All enemies have been defeated or spared.
            battle_won = true;

            array_push(lines, "You won the battle!");

            say(lines, BS.END);
        }

    break;

    // ================= LOAD NEXT ENEMY =================

    case BS.NEXT_ENEMY:

        // Replace the previous enemy with the next one.
        enemy = global.pending_battle_enemy;

        global.enemy_wild = enemy;

        global.pending_battle_enemy = undefined;

        enemy_sprite = (
            sprite_exists(enemy.sprite)
            ? enemy.sprite
            : -1
        );

        // Reset enemy-specific visuals.
        enemy_shake = 0;
        enemy_flash = 0;
        enemy_flash_max = 6;

        enemy_alpha = 1;

        hp_bar_vis = enemy.cur_hp / max(1, enemy.max_hp);
        hp_ghost = hp_bar_vis;

        floats = [];

        // A new enemy is not defeated.
        battle_won = false;

        // Recalculate the positions and sprite size.
        layout_rebuild();

        // Keep the current music playing.
        say([
            "Another enemy approaches!",
            "A wild " + enemy.name + " appears! (Lv " + string(enemy.level) + ")"
        ], BS.MENU);

    break;

    // ================= END =================

    case BS.END:

        if (input_confirm_pressed()) {

            global.in_battle = false;

            // Restore hidden instances.
            for (var i = 0; i < array_length(global.hidden_instances); i++) {

                var h = global.hidden_instances[i];

                if (instance_exists(h.id)) {
                    h.id.visible = h.vis;
                }
            }

            global.hidden_instances = [];

            if (instance_exists(global.current_encounter)) {

                if (battle_won) {

                    instance_destroy(global.current_encounter);

                } else {

                    // Allow the encounter to be retriggered after fleeing.
                    global.current_encounter.can_trigger = true;
                }
            }

            instance_destroy();
        }

    break;

    // ================= DEFEAT =================

    case BS.DEFEAT:

        if (input_confirm_pressed()) {

            for (var i = 0; i < array_length(global.player_party); i++) {
                global.player_party[i].cur_hp =
                    global.player_party[i].max_hp;
            }

            global.in_battle = false;

            global.hidden_instances = [];

            room_restart();
        }

    break;
}

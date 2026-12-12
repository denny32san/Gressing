/// obj_gamecontroller Create
// ============================================================
//  PERSISTENT GAME CONTROLLER
//  - builds all battle data ONCE
//  - defines global.in_battle before anything can read it
//  - place exactly ONE instance in your FIRST room only
// ============================================================

// 1) Build party, moves, enemies, inventory, type chart (once)
scr_battle_data();

// 2) The battle flag — MUST exist before obj_player's Step reads it
global.in_battle = false;

// 3) Extra globals you'll want later (safe defaults)
global.prev_room = room;        // where to return after battle (if using battle room)
global.battles_won = 0;         // win counter, if you want one
global.spared_count = 0;        // spare counter, for a genocide/pacifist stat later
global.hidden_instances = [];

// Automatically load the save only once per game session
if (!variable_global_exists("initial_load_checked"))
{
    global.initial_load_checked = true;

    scr_load_game();
}
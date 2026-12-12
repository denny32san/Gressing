
/// scr_battle_data
/// Run ONCE at game start.

// ===================== TYPES =====================

enum TYPE {
    NORMAL,
    FIRE,
    WATER,
    GRASS,
    ELECTRIC,
    DARK,
    LIGHT,
    GLITCH
}

// ===================== EXPERIENCE SYSTEM =====================

global.MAX_LEVEL = 99;

/// EXP needed to advance from the supplied level.
function exp_required_for_level(_level) {
    _level = clamp(floor(_level), 1, 99);

    if (_level >= 99) return 0;

    return 30 + 18 * _level + 3 * _level * _level;
}

/// Total EXP still needed to reach a target level.
/// Useful for calculating progression and planning encounters.
function exp_to_reach_level(_current_level, _target_level, _current_exp = 0) {
    _current_level = clamp(floor(_current_level), 1, 99);
    _target_level = clamp(floor(_target_level), 1, 99);

    if (_target_level <= _current_level) return 0;

    var total = -_current_exp;

    for (var i = _current_level; i < _target_level; i++) {
        total += exp_required_for_level(i);
    }

    return max(0, total);
}

/// Same-level enemies give exactly one third of the next-level requirement.
function exp_reward_for_enemy(_enemy_level, _player_level) {
    _enemy_level = clamp(floor(_enemy_level), 1, 99);
    _player_level = clamp(floor(_player_level), 1, 99);

    var base_exp = exp_required_for_level(_enemy_level) / 3;

    // Higher enemies reward more.
    // Lower enemies reward less.
    var difference = _enemy_level - _player_level;

    var multiplier = clamp(
        1 + difference * 0.10,
        0.25,
        2.0
    );

    return max(1, round(base_exp * multiplier));
}

// ===================== TYPE EFFECTIVENESS =====================

global.type_chart = [
    [1,   1,   1,   1,   1,   1,   1],
    [1,   0.5, 0.5, 2,   1,   1,   1],
    [1,   2,   0.5, 0.5, 1,   1,   1],
    [1,   0.5, 2,   0.5, 0.5, 1,   1],
    [1,   1,   2,   0.5, 0.5, 1,   1],
    [1,   1,   1,   1,   1,   0.5, 2],
    [1,   1,   1,   1,   1,   2,   0.5],
    [2,   2,   2,   2,   2,   2,   2]
];

// ===================== CONSTRUCTORS =====================

function make_move(_name, _type, _power, _accuracy, _pp, _category) {
    return {
        name: _name,
        type: _type,
        power: _power,
        accuracy: _accuracy,
        pp: _pp,
        maxpp: _pp,
        category: _category
    };
}

function make_monster(_name, _level, _hp, _atk, _def, _spd, _type, _moves) {
    _level = clamp(floor(_level), 1, 99);

    return {
        name: _name,

        level: _level,

        cur_hp: _hp,
        max_hp: _hp,

        atk: _atk,
        def: _def,
        spd: _spd,

        type: _type,
        moves: _moves,

        exp: 0,
        exp_next: exp_required_for_level(_level),

        status: 0
    };
}

function make_enemy(
    _name,
    _sprite,
    _hp,
    _atk,
    _def,
    _spd,
    _type,
    _moves,
    _exp,
    _acts,
    _mercy,
    _battle_music = snd_regular_battle
) {
    return {
        name: _name,
        sprite: _sprite,

        level: 1,

        type: _type,

        // Original level-1 stats.
        base_hp: _hp,
        base_atk: _atk,
        base_def: _def,
        base_spd: _spd,

        // Current stats.
        cur_hp: _hp,
        max_hp: _hp,

        atk: _atk,
        def: _def,
        spd: _spd,

        moves: _moves,

        exp_reward: _exp,

        acts: _acts,

        mercy_points: 0,
        mercy_threshold: _mercy,

        spared: false,

        battle_music: _battle_music
    };
}

// ===================== ENEMY LEVEL SCALING =====================

/// Creates an individual enemy at the requested level.
/// Does not modify the original enemy template.
function make_enemy_for_level(_template, _level) {
    var lv = clamp(floor(_level), 1, 99);

    var e = make_enemy(
        _template.name,
        _template.sprite,

        _template.base_hp,
        _template.base_atk,
        _template.base_def,
        _template.base_spd,

        _template.type,
        _template.moves,

        _template.exp_reward,

        _template.acts,
        _template.mercy_threshold,

        _template.battle_music
    );

    var steps = lv - 1;

    e.level = lv;

    // HP increases by 12% of its base value per level.
    e.max_hp = max(
        1,
        round(e.base_hp * (1 + 0.12 * steps))
    );

    e.cur_hp = e.max_hp;

    // Offensive and defensive growth.
    e.atk = e.base_atk + steps * 2;
    e.def = e.base_def + steps;
    e.spd = e.base_spd + floor(steps * 0.5);

    e.mercy_points = 0;
    e.spared = false;

    e.exp_reward = exp_reward_for_enemy(lv, lv);

    return e;
}

// ===================== MOVES =====================

global.mv_tackle = make_move("Tackle", TYPE.NORMAL, 40, 95, 35, "physical");
global.mv_ember  = make_move("Ember", TYPE.FIRE, 40, 100, 25, "special");
global.mv_bubble = make_move("Bubble", TYPE.WATER, 40, 100, 30, "special");
global.mv_vine   = make_move("Vine Whip", TYPE.GRASS, 45, 100, 25, "physical");
global.mv_spark  = make_move("Spark", TYPE.ELECTRIC, 65, 100, 20, "special");
global.mv_shadow = make_move("Shadow Claw", TYPE.DARK, 70, 100, 15, "physical");
global.mv_flash  = make_move("Flash Ray", TYPE.LIGHT, 55, 95, 20, "special");
global.mv_glitch = make_move("???", TYPE.GLITCH, 1000, 1000, 1000, "special");

// ===================== PLAYER PARTY =====================

// Both monsters now START at level 1.

global.player_party = [
    make_monster(
        "Chomper",
        1,
        60, 12, 10, 9,
        TYPE.NORMAL,
        [global.mv_tackle, global.mv_ember]
    ),

    make_monster(
        "Splashy",
        1,
        50, 10, 11, 12,
        TYPE.WATER,
        [global.mv_bubble]
    ),
    make_monster(
        "???",
        1,
        60, 12, 10, 9,
        TYPE.NORMAL, 
        [global.mv_tackle, global.mv_ember]
    )
    
];

global.active_index = 0;

// ===================== INVENTORY =====================

global.inventory = [
    { name: "Burger", qty: 3, effect: "heal", power: 40 },
    { name: "Soda", qty: 2, effect: "heal", power: 25 }
];

// ===================== ENEMY ROSTER =====================

// NORMAL

global.enemy_fangaroo = make_enemy(
    "Fangaroo", spr_fangaroo,
    80, 14, 9, 10,
    TYPE.NORMAL,
    [global.mv_tackle],
    45, ["check", "taunt"], 2
);

global.enemy_pebblit = make_enemy(
    "Pebblit", spr_stone,
    95, 13, 16, 6,
    TYPE.NORMAL,
    [global.mv_tackle],
    66, ["check", "pet"], 2
);

// FIRE

global.enemy_cinderbug = make_enemy(
    "Cinderbug", spr_enemy1,
    78, 14, 9, 12,
    TYPE.FIRE,
    [global.mv_ember],
    55, ["check", "pet"], 2
);

global.enemy_emberowl = make_enemy(
    "Emberowl", spr_stone,
    84, 17, 10, 11,
    TYPE.FIRE,
    [global.mv_ember, global.mv_tackle],
    75, ["check", "taunt"], 3
);

// WATER

global.enemy_bubblit = make_enemy(
    "Bubblit", spr_enemy1,
    64, 11, 11, 14,
    TYPE.WATER,
    [global.mv_bubble],
    48, ["check", "pet"], 2
);

global.enemy_tidepup = make_enemy(
    "Tidepup", spr_stone,
    88, 12, 12, 9,
    TYPE.WATER,
    [global.mv_bubble, global.mv_tackle],
    70, ["check", "taunt"], 3
);

// GRASS

global.enemy_stoned = make_enemy(
    "Rockling", spr_stone,
    110, 12, 16, 6,
    TYPE.GRASS,
    [global.mv_vine],
    60, ["check", "pet"], 2
);

global.enemy_thornox = make_enemy(
    "Thornox", spr_stone,
    90, 13, 14, 7,
    TYPE.GRASS,
    [global.mv_vine],
    58, ["check", "pet"], 2
);

global.enemy_mossback = make_enemy(
    "Mossback", spr_stone,
    105, 11, 15, 5,
    TYPE.GRASS,
    [global.mv_vine, global.mv_tackle],
    70, ["check", "pet"], 3
);

// ELECTRIC

global.enemy_voltkit = make_enemy(
    "Voltkit", spr_enemy1,
    72, 15, 8, 16,
    TYPE.ELECTRIC,
    [global.mv_spark],
    62, ["check", "taunt"], 2
);

global.enemy_stormlet = make_enemy(
    "Stormlet", spr_enemy1,
    82, 17, 9, 18,
    TYPE.ELECTRIC,
    [global.mv_spark, global.mv_tackle],
    85, ["check", "pet"], 3
);

// DARK

global.enemy_shadepaw = make_enemy(
    "Shadepaw", spr_enemy1,
    70, 16, 8, 13,
    TYPE.DARK,
    [global.mv_shadow],
    65, ["check", "taunt"], 2
);

global.enemy_gloomfang = make_enemy(
    "Gloomfang", spr_stone,
    100, 18, 12, 10,
    TYPE.DARK,
    [global.mv_shadow, global.mv_tackle],
    95, ["check", "pet"], 3
);

// LIGHT

global.enemy_lumibee = make_enemy(
    "Lumibee", spr_enemy1,
    76, 13, 10, 14,
    TYPE.LIGHT,
    [global.mv_flash],
    62, ["check", "pet"], 2
);

global.enemy_prismoth = make_enemy(
    "Prismoth", spr_stone,
    92, 16, 11, 15,
    TYPE.LIGHT,
    [global.mv_flash, global.mv_shadow],
    90, ["check", "taunt"], 3
);

// ===================== DEFAULTS =====================

global.enemy_wild = global.enemy_fangaroo;

global.battle_music_instance = -1;

global.battle_enemy_templates = [];
global.battle_enemy_levels = [];
global.battle_enemy_index = 0;

global.pending_battle_enemy = undefined;

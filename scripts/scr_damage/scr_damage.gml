function calc_damage(_attacker, _move, _defender) {
    var level     = _attacker.level;
    var mv_power  = _move.power;   // renamed: "power" is a built-in GML function
    var attack    = _attacker.atk;
    var defense   = _defender.def;

    // Pokemon formula
    var dmg = ((2 * level / 5 + 2) * mv_power * attack / defense) / 50 + 2;

    // Type effectiveness
    dmg *= global.type_chart[_move.type][_defender.type];

    // STAB
    if (_move.type == _attacker.type) dmg *= 1.5;

    // Critical (1/16)
    if (irandom(15) == 0) dmg *= 1.5;

    // Random roll 85%-100%
    dmg *= random_range(0.85, 1.0);

    return max(1, floor(dmg));
}
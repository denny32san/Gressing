
/// obj_savepoint Create

// ===================== SPRITE / ANIMATION =====================

sprite_index = spr_save;
mask_index = spr_save;

image_index = 0;
image_speed = 1;

// Use the sprite's collision mask as a physical wall.
solid = true;

// ===================== INTERACTION =====================

interaction_range = 24;

player_near = false;

// ===================== MENU =====================

menu_open = false;
menu_cursor = 0;

// ===================== SAVE NOTIFICATION =====================

save_notice = "";
save_notice_timer = 0;

// ===================== GLOBAL MENU STATE =====================

if (!variable_global_exists("save_menu_open")) {
    global.save_menu_open = false;
}

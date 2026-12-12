
/// obj_save_manager Create

// Only one manager should exist.
if (instance_number(obj_save_manager) > 1) {
    instance_destroy();
    exit;
}

persistent = true;

if (!variable_global_exists("save_load_pending")) {
    global.save_load_pending = false;
}

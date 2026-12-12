// obj_player, Collision event with obj_dialogue_trigger
show_debug_message("collided with trigger");

if (!instance_exists(obj_dialogue))
{
    instance_create_layer(other.x, other.y, "Instances", obj_dialogue);
    show_debug_message("destroy_after exists: " + string(variable_instance_exists(other, "destroy_after")));
    instance_destroy(other);
}
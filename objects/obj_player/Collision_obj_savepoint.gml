
/// obj_player Collision with obj_savepoint

// The savepoint is a solid wall.
// Stop the player from moving through it.

if (other.solid) {
    x = xprevious;
    y = yprevious;
}

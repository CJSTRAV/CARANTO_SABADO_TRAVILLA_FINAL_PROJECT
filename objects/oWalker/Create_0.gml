/// @desc A silhouette on its way somewhere. It walks between two points, fades at the ends, and waits for Nolan to move.
/// Creation Code can set x_from, x_to and kind (0-2).
actor_init([sShadowWalk_Right, sShadowWalk_Left, sShadowWalk_Right, sShadowWalk_Right]);
kind = 0;
x_from = x;
x_to = x + 200;
dir = 1;
spd = 0.55;
pause = random_range(0, 4);
anim = 0;
breathe = false;
shown = true;
image_speed = 0;
image_alpha = 0;



xspd = 0;
yspd = 0;

move_spd = 1;
run_spd = 2;

// The small versions of sNolan_Down/Left/Right/Up, already at the size you used in rClassroom
actor_init([sNolan_Down_ow, sNolan_Left_ow, sNolan_Right_ow, sNolan_Up_ow]);
shown = true;
step_t = 0;
from_door = false;

is_blocked = function(_x, _y) {
	return place_meeting(_x, _y, oCollision_Wall) || place_meeting(_x, _y, oNPC);
};

// Placed by the door he came through
if (global.spawn != undefined) {
	x = global.spawn.x;
	y = global.spawn.y;
	face = global.spawn.face;
	from_door = global.spawn.door;
	sprite_index = spr_set[face];
	global.spawn = undefined;
}

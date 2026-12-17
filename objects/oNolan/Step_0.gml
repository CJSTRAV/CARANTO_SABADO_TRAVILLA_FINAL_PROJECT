if (emote_t > 0) emote_t -= 1 / game_get_speed(gamespeed_fps);

//Scripted walks (cutscenes)
if (walking) {
	actor_walk_step();
	exit;
}

//Safety net: if he ever ends up inside something, put him on the nearest free floor
if (!world_busy() && is_blocked(x, y)) {
	var _found = false;
	for (var r = 1; r <= 48 && !_found; r++) {
		for (var a = 0; a < 360 && !_found; a += 45) {
			var _fx = round(x + lengthdir_x(r, a));
			var _fy = round(y + lengthdir_y(r, a));
			if (!is_blocked(_fx, _fy)) {
				x = _fx;
				y = _fy;
				_found = true;
			}
		}
	}
}

//Controls

right_key = global.inp.hr;
left_key = global.inp.hl;
up_key = global.inp.hu;
down_key = global.inp.hd;

if (world_busy()) {
	right_key = false;
	left_key = false;
	up_key = false;
	down_key = false;
}

//Movement
var _spd = global.inp.run ? run_spd : move_spd;
xspd = (right_key - left_key) * _spd;
yspd = (down_key - up_key) * _spd;

//Collision

//(running into something: try the last single pixel before stopping)
if (xspd != 0 && is_blocked(x + xspd, y)) xspd = sign(xspd);
if (yspd != 0 && is_blocked(x, y + yspd)) yspd = sign(yspd);

var _px = xspd;
var _py = yspd;
if (is_blocked(x + xspd, y)) xspd = 0;
if (is_blocked(x, y + yspd)) yspd = 0;
if (is_blocked(x + xspd, y + yspd)) yspd = 0;

//Slide around corners, so doorways and desks don't snag him
if (_px != 0 && xspd == 0 && _py == 0) {
	for (var i = 1; i <= 6; i++) {
		if (!is_blocked(x + _px, y - i) && !is_blocked(x, y - 1)) { yspd = -1; break; }
		if (!is_blocked(x + _px, y + i) && !is_blocked(x, y + 1)) { yspd = 1; break; }
	}
}
if (_py != 0 && yspd == 0 && _px == 0) {
	for (var i = 1; i <= 6; i++) {
		if (!is_blocked(x - i, y + _py) && !is_blocked(x - 1, y)) { xspd = -1; break; }
		if (!is_blocked(x + i, y + _py) && !is_blocked(x + 1, y)) { xspd = 1; break; }
	}
}


//Animate (he turns even when something is in the way)

if (right_key && !left_key) {
	face = 2;
} else if (left_key && !right_key) {
	face = 1;
}

if (down_key && !up_key) {
	face = 0;
} else if (up_key && !down_key) {
	face = 3;
}

sprite_index = spr_set[face];

if (xspd != 0 or yspd != 0) {
	if (image_speed == 0) image_index = 1;      // start on a step, not on the standing frame
	image_speed = (_spd > move_spd) ? 1.6 : 1;
	step_t += _spd;
	if (step_t >= 20) {
		step_t = 0;
		play_sfx(snd_step, 0.22, random_range(0.9, 1.15));
		if (_spd > move_spd && instance_exists(oWorld)) array_push(oWorld.dust, { x: x - sign(xspd) * 4, y: y + 15, t: 0 });
	}
} else {
	image_speed = 0;
	image_index = 0;
	step_t = 14;
}

//Movement Checks

x += xspd;
y += yspd;

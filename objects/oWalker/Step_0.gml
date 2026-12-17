var _dt = 1 / game_get_speed(gamespeed_fps);
image_index = kind * 4;
if (pause > 0) {
    pause -= _dt;
    image_alpha = max(0, image_alpha - _dt * 1.5);
    if (pause <= 0) {                          // set off again from one end or the other
        dir = choose(-1, 1);
        kind = irandom(2);
        x = (dir > 0) ? x_from : x_to;
        sprite_index = (dir > 0) ? sShadowWalk_Right : sShadowWalk_Left;
    }
    exit;
}

// nobody walks through anybody: stop while Nolan is in the way
var _blocked = false;
if (instance_exists(oNolan)) {
    var _gap = (oNolan.x - x) * dir;
    _blocked = (_gap > -8 && _gap < 22 && abs(oNolan.y - y) < 13);
}
if (!_blocked) {
    x += dir * spd;
    anim += _dt * 6;
}
image_index = kind * 4 + (_blocked ? 0 : (floor(anim) mod 4));
var _edge = min(abs(x - x_from), abs(x - x_to));
image_alpha = clamp(_edge / 26, 0, 1) * 0.85;
if ((dir > 0 && x >= x_to) || (dir < 0 && x <= x_from)) pause = random_range(3, 8);

/// @desc Walking around: actors, the camera, what Nolan is facing, and drawing the room.
/// The room editor stays in charge of the layout. Each room has a Background layer (the picture), a Collisions layer
/// (oCollision_Wall blocks), an Interact layer (oInteract, oDoor and oFragment) and a Player layer (Nolan and everyone else).
/// The room is drawn at 2x, so 320x180 room pixels fill the 640x360 screen.

#macro VIEW_W 320
#macro VIEW_H 180

/// @desc True while the player should not be able to walk.
function world_busy() {
    if (global.tr.phase == 1 || dlg_busy()) return true;
    if (instance_exists(oBattle) || instance_exists(oCard)) return true;
    return instance_exists(oWorld) && oWorld.menu_on;
}

/// @desc Variables every actor needs (Nolan and NPCs). _set: the down, left, right and up sprites.
function actor_init(_set) {
    spr_set = _set;
    face = 0;
    walking = false;       // true while a scripted walk is running
    walk_x = x;
    walk_y = y;
    walk_face = 0;
    walk_spd = 1.25;
    home_face = 0;         // where an NPC looks when nobody is talking to them
    breathe = true;        // a small idle movement while standing
    base_off = 16;         // from y down to the feet: decides who is drawn in front
    seated = false;        // true: only the top half shows (behind a bench)
    emote = 0;
    emote_t = 0;
}

/// @desc Show a bubble over an actor's head. _f: 0 !, 1 ?, 2 ..., 3 heart, 4 sweat, 5 music, 6 anger
function actor_emote(_inst, _f) {
    with (_inst) {
        emote = _f;
        emote_t = 1.3;
    }
}

/// @desc Send an actor to a spot (sideways first, then up or down) and turn it when it gets there.
function actor_walk(_inst, _x, _y, _face) {
    with (_inst) {
        walking = true;
        walk_x = _x;
        walk_y = _y;
        walk_face = _face;
    }
}

/// @desc Advance a scripted walk. Runs in the actor's own Step event.
function actor_walk_step() {
    var _dx = walk_x - x;
    var _dy = walk_y - y;
    if (abs(_dx) > 0.01) {
        x += clamp(_dx, -walk_spd, walk_spd);
        face = (_dx < 0) ? 1 : 2;
    } else if (abs(_dy) > 0.01) {
        y += clamp(_dy, -walk_spd, walk_spd);
        face = (_dy < 0) ? 3 : 0;
    } else {
        walking = false;
        face = walk_face;
    }
    if (walking && image_speed == 0) image_index = 1;
    sprite_index = spr_set[face];
    image_speed = walking ? 1 : 0;
    if (!walking) image_index = 0;
}

/// @desc Turn an actor toward a point.
function actor_look(_inst, _x, _y) {
    with (_inst) {
        var _dx = _x - x;
        var _dy = _y - y;
        if (abs(_dx) > abs(_dy)) face = (_dx < 0) ? 1 : 2;
        else face = (_dy < 0) ? 3 : 0;
        sprite_index = spr_set[face];
        image_index = 0;
    }
}

/// @desc The NPC or hotspot Nolan is facing, or noone.
function world_probe() {
    if (!instance_exists(oNolan)) return noone;
    var _n = oNolan.id;
    var _ox = [0, -13, 13, 0];
    var _oy = [12, 0, 0, -10];
    var _px = _n.x + _ox[_n.face];
    var _py = _n.y + 12 + _oy[_n.face];
    var _hit = noone;
    with (oNPC) {
        if (talks && abs(x - _px) <= 11 && abs(y + 12 - _py) <= 11) _hit = id;
    }
    if (_hit != noone) return _hit;
    with (oInteract) {
        if (point_in_rectangle(_px, _py, bbox_left - 1, bbox_top - 1, bbox_right + 1, bbox_bottom + 1)) _hit = id;
    }
    return _hit;
}

// ----------------------------------------------------------------------------------------------
// Drawing. Room coordinates in, screen coordinates out.

function wx(_x) { return round((_x - global.cam_x) * 2); }
function wy(_y) { return round((_y - global.cam_y) * 2); }

function draw_w(_spr, _img, _x, _y, _alpha = 1, _col = c_white) {
    draw_sprite_ext(_spr, _img, wx(_x), wy(_y), 2, 2, 0, _col, _alpha);
}

/// @desc Soft pulsing light made of stacked ellipses (no shader needed).
function draw_glow(_x, _y, _r, _col, _alpha) {
    gpu_set_blendmode(bm_add);
    draw_set_colour(_col);
    draw_set_alpha(_alpha * 0.1);
    for (var i = 0; i < 10; i++) {
        var _k = _r * (1 - i * 0.1);
        draw_ellipse(_x - _k, _y - _k * 0.6, _x + _k, _y + _k * 0.6, false);
    }
    gpu_set_blendmode(bm_normal);
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

/// @desc Small squares of light drifting upward through part of the room.
function draw_motes(_time, _n, _x0, _x1, _y0, _y1, _col, _alpha, _rise = 6) {
    draw_set_colour(_col);
    var _h = _y1 - _y0;
    for (var i = 0; i < _n; i++) {
        var _mx = _x0 + ((i * 73.7) mod (_x1 - _x0)) + sin(_time * 0.7 + i * 1.9) * 5;
        var _my = _y1 - ((_time * (_rise + (i mod 5)) + i * 41.3) mod _h);
        var _a = sin(clamp((_my - _y0) / _h, 0, 1) * pi) * _alpha * (0.6 + 0.4 * sin(_time * 2 + i));
        draw_set_alpha(clamp(_a, 0, 1));
        var _s = ((i mod 3) == 0) ? 3 : 1;
        draw_rectangle(wx(_mx), wy(_my), wx(_mx) + _s, wy(_my) + _s, false);
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

/// @desc Draw a prop. A treetop thins out a little while it covers Nolan, so the player doesn't lose him.
function draw_prop(_o) {
    var _x0 = _o.x - sprite_get_xoffset(_o.sprite_index);
    var _y0 = _o.y - sprite_get_yoffset(_o.sprite_index);
    var _hid = false;
    if (_o.see_through && instance_exists(oNolan) && oNolan.shown && oNolan.y + 16 < _o.y) {
        _hid = point_in_rectangle(oNolan.x, oNolan.y - 6, _x0 - 4, _y0, _x0 + sprite_get_width(_o.sprite_index) + 4, _o.y);
    }
    _o.fade += ((_hid ? 0.72 : 1) - _o.fade) * 0.15;
    draw_w(_o.sprite_index, 0, _o.x, _o.y, _o.fade);
}

/// @desc Draw every actor and prop, nearest the camera last.
function world_draw_actors() {
    var _list = [];
    with (oFragment) array_push(_list, id);
    with (oProp) array_push(_list, id);
    with (oNPC) { if (shown) array_push(_list, id); }
    with (oWalker) { if (shown && image_alpha > 0.02) array_push(_list, id); }
    with (oNolan) { if (shown) array_push(_list, id); }
    array_sort(_list, function(_a, _b) { return sign((_a.y + _a.base_off) - (_b.y + _b.base_off)); });
    for (var i = 0; i < array_length(_list); i++) {
        var _o = _list[i];
        if (object_is_ancestor(_o.object_index, oProp)) {
            draw_prop(_o);
            continue;
        }
        var _f = floor(_o.image_index);
        if (_o.object_index != oFragment && _o.seated) {
            draw_sprite_part_ext(_o.sprite_index, _f, 0, 0, 28, 21, wx(_o.x) - 28, wy(_o.y) - 34, 2, 2, c_white, _o.image_alpha);
            continue;
        }
        draw_w(sShadowOval, 0, _o.x - 10, _o.y + 13, _o.image_alpha);
        if (_o.object_index != oFragment && _o.breathe && !_o.walking && _o.image_speed == 0 && (floor(global.scene_t * 1.4 + _o.x * 0.13) mod 2) == 1) {
            // breathing: the top two thirds of the sprite sinks by one pixel
            var _bx = wx(_o.x) - 28;
            var _by = wy(_o.y) - 34;
            draw_sprite_part_ext(_o.sprite_index, _f, 0, 22, 28, 12, _bx, _by + 44, 2, 2, c_white, _o.image_alpha);
            draw_sprite_part_ext(_o.sprite_index, _f, 0, 0, 28, 22, _bx, _by + 2, 2, 2, c_white, _o.image_alpha);
        } else {
            draw_w(_o.sprite_index, _f, _o.x, _o.y, _o.image_alpha);
        }
    }
    for (var i = 0; i < array_length(_list); i++) {
        var _a = _list[i];
        if (_a.object_index == oFragment || object_is_ancestor(_a.object_index, oProp)) continue;
        if (_a.emote_t <= 0) continue;
        var _pop = min(1, (1.3 - _a.emote_t) * 9);
        draw_sprite_ext(sEmote, _a.emote, wx(_a.x), wy(_a.y - 20) - _pop * 4, 2, 2 * _pop, 0, c_white, clamp(_a.emote_t * 4, 0, 1));
    }
}

/// @desc A small arrow bobbing over something the player needs.
function draw_marker(_x, _y, _time) {
    var _my = max(14, wy(_y) + round(sin(_time * 4) * 3));
    var _mx = wx(_x);
    draw_set_colour(COL_SHADOW);
    draw_triangle(_mx - 9, _my - 11, _mx + 9, _my - 11, _mx, _my + 3, false);
    draw_set_colour(COL_ACCENT);
    draw_triangle(_mx - 6, _my - 9, _mx + 6, _my - 9, _mx, _my, false);
    draw_set_colour(c_white);
}

/// @desc Battery-shaped HP gauge: Nolan has always run on low battery.
function draw_hp(_x, _y, _hp, _max, _time, _small = false) {
    var _low = _hp <= _max * 0.3;
    var _col = _low ? make_colour_rgb(255, 84, 104) : ((_hp <= _max * 0.6) ? make_colour_rgb(255, 206, 96) : make_colour_rgb(120, 230, 150));
    draw_set_colour(COL_SHADOW);
    draw_rectangle(_x, _y, _x + 107, _y + 17, false);
    draw_rectangle(_x + 108, _y + 5, _x + 111, _y + 12, false);
    draw_set_colour(COL_TEXT);
    draw_rectangle(_x, _y, _x + 107, _y + 17, true);
    draw_rectangle(_x + 1, _y + 1, _x + 106, _y + 16, true);
    draw_rectangle(_x + 108, _y + 5, _x + 110, _y + 12, false);
    var _cells = ceil(_hp / _max * 10);
    if (_low && (floor(_time * 4) mod 2) == 0) _col = merge_colour(_col, c_white, 0.4);
    draw_set_colour(_col);
    for (var i = 0; i < _cells; i++) draw_rectangle(_x + 4 + i * 10, _y + 4, _x + 11 + i * 10, _y + 13, false);
    draw_set_colour(c_white);
    if (_small) draw_txt(_x + 116, _y + 5, string(_hp) + "/" + string(_max), global.f1, _low ? _col : c_white, 1, fa_left, 1);
    else draw_txt(_x + 118, _y, string(_hp) + "/" + string(_max), global.f2, _low ? _col : c_white);
}

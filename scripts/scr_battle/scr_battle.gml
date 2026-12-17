/// @desc Turn-based battles with a dodging phase. This file is the shared part: starting a battle, projectiles and
/// damage. The enemies (lines, ACT options, attacks) are in scr_battle_enemies. The turn order is in oBattle.

// Where the two sides stand (their feet, in screen pixels). They face each other across the arena.
#macro BT_NX 118
#macro BT_EX 522
#macro BT_GY 216

// The swing, in seconds after the button: he cuts from where he stands, the slash opens on the enemy, then it hurts
#macro SW_CUT 0.12
#macro SW_SLASH 0.22
#macro SW_HIT 0.50
#macro SW_END 1.20

// The boss track: it plays from the top, then these two moments (exactly one repeat apart) make a seamless loop
#macro BOSS_LOOP_A 40.0
#macro BOSS_LOOP_B 106.08535
#macro BOSS_MAIN 16.0      // where the drums come in (used on a retry)
#macro BOSS_BREAK 66.1     // the quiet build-up before the second drop (used when the hat wakes up)

/// @desc Start Professor Randy's theme. _pos is where to begin, in seconds.
function boss_music(_pos) {
    bgm_play(mus_randy_boss, 300, 1);
    if (_pos > 0) bgm_jump(_pos, 200);
    bgm_loop_points(BOSS_LOOP_A, BOSS_LOOP_B);
}

/// @desc Start a battle on top of the current room. _who is the character in the room who steps up (or noone).
/// _fn(result) is called afterwards with "spared" or "defeated".
function battle_start(_enemy, _who, _fn) {
    global.battle_req = { enemy: _enemy, who: _who, fn: _fn };
    play_sfx(snd_battle, 0.9);
    fx_flash(0.35);
    fx_glitch(0.5);
    instance_create_depth(0, 0, 0, oBattle);
}

/// @desc Add a projectile. Positions are screen pixels, speeds are pixels per second, _r is the hit radius.
/// kind: line, sway (falls and swings), home (chases for a while), bomb (lands, then bursts), laser, ruler, word, orbit, brace
function bul_add(_kind, _spr, _x, _y, _vx, _vy, _r) {
    var _b = {
        kind: _kind, spr: _spr, x: _x, y: _y, vx: _vx, vy: _vy, r: _r,
        t: 0, life: 12, rot: 0, vrot: 0, img: 0, a: 1, dead: false,
        warn: 0, on: 0, horiz: false, w: 0, h: 0, txt: "", x0: _x, y0: _y, seed: random(6.28),
        tx: 0, ty: 0, rad: 0, ang: 0, cued: false
    };
    array_push(global.bt.buls, _b);
    return _b;
}

/// @desc A red pen draws a line across the arena. When it reaches the end, the line burns.
function bul_laser(_horiz, _pos, _warn) {
    var _b = bul_add("laser", -1, _pos, _pos, 0, 0, 0);
    _b.horiz = _horiz;
    _b.warn = _warn;
    _b.on = 0.26;
    _b.vrot = choose(-1, 1);                // which end the pen starts from
    play_sfx(snd_scratch, 0.45, random_range(0.9, 1.15));
    return _b;
}

/// @desc Move one projectile. Returns false when it is finished.
function bul_step(_b, _dt) {
    var _bt = global.bt;
    _b.t += _dt;
    _b.rot += _b.vrot * _dt;
    switch (_b.kind) {
        case "line":
        case "word":
            _b.x += _b.vx * _dt;
            _b.y += _b.vy * _dt;
            if (_b.kind == "word") _b.y = _b.y0 + sin(_b.t * 2.6 + _b.seed) * 16;
            break;
        case "sway":
            _b.y += _b.vy * _dt;
            _b.x = _b.x0 + sin(_b.t * 2.4 + _b.seed) * _b.rad;
            _b.rot = sin(_b.t * 2.4 + _b.seed + 1.2) * 24;
            break;
        case "home":
            if (_b.t < _b.on) {
                var _sp = point_distance(0, 0, _b.vx, _b.vy);
                var _dir = point_direction(0, 0, _b.vx, _b.vy);
                var _want = point_direction(_b.x, _b.y, _bt.sx, _bt.sy);
                _dir += clamp(angle_difference(_want, _dir), -130 * _dt, 130 * _dt);
                _b.vx = lengthdir_x(_sp, _dir);
                _b.vy = lengthdir_y(_sp, _dir);
            }
            _b.x += _b.vx * _dt;
            _b.y += _b.vy * _dt;
            _b.img = floor(_b.t * 10) mod 4;
            break;
        case "orbit":
            _b.ang += _b.vrot * _dt;
            _b.rad += _b.vx * _dt;
            _b.x = _b.x0 + lengthdir_x(_b.rad, _b.ang);
            _b.y = _b.y0 + lengthdir_y(_b.rad, _b.ang) * 0.85;
            _b.rot = _b.ang + 90;
            if (_b.rad < 6) return false;
            break;
        case "bomb":
            var _k = clamp(_b.t / 0.55, 0, 1);
            _b.x = lerp(_b.x0, _b.tx, _k);
            _b.y = lerp(_b.y0, _b.ty, _k) - sin(_k * pi) * 46;
            _b.rot = _k * 360;
            if (_b.t >= 0.55 + _b.warn) {
                play_sfx(snd_boom, 0.5, random_range(0.95, 1.1));
                fx_shake(2, 0.2);
                for (var i = 0; i < 8; i++) {
                    var _d = i * 45 + _b.seed * 20;
                    var _p = bul_add("line", sBul_Dust, _b.tx, _b.ty, lengthdir_x(120, _d), lengthdir_y(120, _d), 4);
                    _p.life = 1.6;
                    _p.vrot = 200;
                }
                return false;
            }
            break;
        case "laser":
            _b.rot = 0;
            if (!_b.cued && _b.t >= _b.warn) {
                _b.cued = true;
                play_sfx(snd_laser, 0.45, random_range(0.9, 1.1));
                fx_shake(3, 0.2);
                var _red = make_colour_rgb(255, 92, 110);
                for (var i = 0; i < 7; i++) {           // ink and sparks all along the line
                    var _k = (i + 0.5) / 7;
                    if (_b.horiz) _bt.spark_burst(lerp(_bt.ax0, _bt.ax1, _k), _b.y, 3, (i mod 2 == 0) ? _red : c_white);
                    else _bt.spark_burst(_b.x, lerp(_bt.ay0, _bt.ay1, _k), 3, (i mod 2 == 0) ? _red : c_white);
                }
            }
            if (_b.t >= _b.warn + _b.on + 0.24) return false;      // the last part is only the ink fading
            break;
        case "brace":
            if (_b.t < _b.warn) {
                _b.a = 0.55 + 0.45 * sin(_b.t * 40);
            } else {
                _b.a = 1;
                _b.x += _b.vx * _dt;
                _b.y += _b.vy * _dt;
                var _gone = (_b.horiz) ? ((_b.vx > 0) ? (_b.x >= _bt.acx - 8) : (_b.x <= _bt.acx + 8)) : ((_b.vy > 0) ? (_b.y >= _bt.acy - 8) : (_b.y <= _bt.acy + 8));
                if (_gone) {
                    if (_b.vx > 0 || _b.vy > 0) {
                        _bt.spark_burst(_b.horiz ? _bt.acx : _b.x, _b.horiz ? _b.y : _bt.acy, 10, COL_CYAN);
                        play_sfx(snd_click, 0.6, 1.2);
                    }
                    return false;
                }
            }
            break;
        case "ruler":
            _b.x += _b.vx * _dt;
            break;
    }
    if (_b.t > _b.life) return false;
    return (_b.x > -80 && _b.x < GW + 80 && _b.y > -80 && _b.y < 300);
}

/// @desc True if this projectile is touching the heart.
function bul_hits(_b) {
    var _bt = global.bt;
    var _sx = _bt.sx;
    var _sy = _bt.sy;
    switch (_b.kind) {
        case "laser":
            if (_b.t < _b.warn || _b.t > _b.warn + _b.on) return false;
            return _b.horiz ? (abs(_sy - _b.y) < 9) : (abs(_sx - _b.x) < 9);
        case "ruler":
            return (abs(_sx - _b.x) < 10 && _sy > _b.y0 - 4 && _sy < _b.y0 + _b.h + 4);
        case "word":
            return (abs(_sx - _b.x) < _b.w * 0.5 + 2 && abs(_sy - _b.y) < 11);
        case "bomb":
            return false;
        case "brace":
            if (_b.t < _b.warn) return false;
            return _b.horiz ? (abs(_sx - _b.x) < 9 && abs(_sy - _b.y) < 15) : (abs(_sx - _b.x) < 15 && abs(_sy - _b.y) < 9);
    }
    return (point_distance(_sx, _sy, _b.x, _b.y) < _b.r + 5);
}

function bul_draw(_b) {
    var _bt = global.bt;
    switch (_b.kind) {
        case "laser":
            laser_draw(_b);
            return;
        case "ruler":
            if (_b.x < _bt.ax0 - 4 || _b.x > _bt.ax1 + 4) return;
            draw_set_colour(make_colour_rgb(20, 12, 22));
            draw_rectangle(_b.x - 8, _b.y0, _b.x + 7, _b.y0 + _b.h, false);
            draw_set_colour(make_colour_rgb(246, 206, 112));
            draw_rectangle(_b.x - 6, _b.y0 + 2, _b.x + 5, _b.y0 + _b.h - 2, false);
            draw_set_colour(make_colour_rgb(150, 100, 56));
            for (var i = 6; i < _b.h - 4; i += 8) draw_rectangle(_b.x - 6, _b.y0 + i, _b.x - 6 + (((i div 8) mod 2 == 0) ? 7 : 4), _b.y0 + i + 1, false);
            draw_set_colour(c_white);
            return;
        case "word":
            draw_txt(_b.x, _b.y - 9, _b.txt, global.f2, make_colour_rgb(255, 226, 236), 1, fa_center);
            return;
        case "bomb":
            if (_b.t > 0.55) {
                var _p = clamp((_b.t - 0.55) / max(_b.warn, 0.01), 0, 1);
                draw_set_colour(make_colour_rgb(255, 120, 140));
                draw_set_alpha(0.8);
                draw_circle(_b.tx, _b.ty, 26 - _p * 14, true);
                draw_set_alpha(1);
                draw_set_colour(c_white);
            }
            break;
    }
    draw_sprite_ext(_b.spr, _b.img, _b.x, _b.y, 2, 2, _b.rot, c_white, _b.a);
}

/// @desc A point on a laser's line. _k runs 0..1 along it, _off is sideways.
function laser_pt(_b, _k, _off) {
    var _bt = global.bt;
    if (_b.vrot < 0) _k = 1 - _k;
    if (_b.horiz) return { x: lerp(_bt.ax0, _bt.ax1, _k), y: _b.y + _off };
    return { x: _b.x + _off, y: lerp(_bt.ay0, _bt.ay1, _k) };
}

/// @desc A jagged line along a laser, redrawn differently every few frames so it looks alive.
function laser_jag(_b, _upto, _amp, _w, _col, _alpha, _seed) {
    draw_set_colour(_col);
    draw_set_alpha(_alpha);
    var _n = 16;
    var _p = laser_pt(_b, 0, 0);
    for (var i = 1; i <= _n; i++) {
        var _k = min(i / _n, _upto);
        var _q = laser_pt(_b, _k, (i == _n) ? 0 : (sin(i * 2.3 + _seed * 7.3) * 0.6 + sin(i * 5.1 + _seed * 3.1) * 0.4) * _amp);
        draw_line_width(_p.x, _p.y, _q.x, _q.y, _w);
        _p = _q;
        if (_k >= _upto) break;
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

/// @desc A band of light of a given half-width across the whole arena.
function laser_band(_b, _hw, _col, _alpha) {
    var _bt = global.bt;
    if (_hw < 0.5) return;
    draw_set_colour(_col);
    draw_set_alpha(_alpha);
    if (_b.horiz) draw_rectangle(_bt.ax0, max(_bt.ay0, _b.y - _hw), _bt.ax1, min(_bt.ay1, _b.y + _hw), false);
    else draw_rectangle(max(_bt.ax0, _b.x - _hw), _bt.ay0, min(_bt.ax1, _b.x + _hw), _bt.ay1, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

/// @desc The red pen: it scribbles the line, the line trembles, burns, and drips away.
function laser_draw(_b) {
    var _red = make_colour_rgb(255, 66, 92);
    var _hot = make_colour_rgb(255, 190, 200);
    var _tick = floor(_b.t * 24);
    if (_b.t < _b.warn) {
        var _k = clamp(_b.t / (_b.warn * 0.7), 0, 1);
        var _rest = clamp((_b.t - _b.warn * 0.7) / (_b.warn * 0.3), 0, 1);      // pen lifted, about to burn
        laser_band(_b, 9, _red, 0.08 + 0.16 * _rest);
        laser_jag(_b, _k, 1.6 + _rest * 2.4, 2, _red, 0.9, floor(_b.t * 10));
        if (_rest > 0) laser_jag(_b, 1, 1, 1, c_white, _rest * (((_tick mod 2) == 0) ? 1 : 0.4), _tick);
        var _p = laser_pt(_b, _k, 0);
        var _lift = _rest * 26;
        draw_sprite_ext(sPen, 0, _p.x, _p.y - _lift, 2, 2, (_b.horiz ? -24 : -62) + sin(_b.t * 60) * 7 * (1 - _rest), c_white, 1 - _rest);
        return;
    }
    if (_b.t < _b.warn + _b.on) {
        var _f = (_b.t - _b.warn) / _b.on;
        var _w = 10 * (1 + 0.5 * sin(min(_f * 3, 1) * pi)) * (1 - 0.35 * _f);     // snaps open, then settles
        gpu_set_blendmode(bm_add);
        laser_band(_b, _w + 12, _red, 0.14);
        laser_band(_b, _w + 6, _red, 0.22);
        gpu_set_blendmode(bm_normal);
        laser_band(_b, _w, _red, 1);
        laser_band(_b, _w * 0.62, _hot, 1);
        laser_band(_b, _w * 0.3 + (_tick mod 2), c_white, 1);
        laser_jag(_b, 1, 11, 2, _hot, 0.9, _tick);
        laser_jag(_b, 1, 14, 1, _red, 0.9, _tick + 5);
        for (var i = 0; i < 2; i++) {                 // splashes where it meets the walls
            var _e = laser_pt(_b, i, 0);
            draw_set_colour(_hot);
            draw_circle(_e.x, _e.y, 8 + (_tick mod 3) * 3, false);
            draw_set_colour(c_white);
            draw_circle(_e.x, _e.y, 5, false);
        }
        return;
    }
    var _g = clamp((_b.t - _b.warn - _b.on) / 0.24, 0, 1);
    laser_jag(_b, 1, 3 + _g * 5, 2, _red, 1 - _g, 3);
    draw_set_colour(_red);
    draw_set_alpha(1 - _g);
    for (var i = 0; i < 9; i++) {                     // the ink runs
        var _d = laser_pt(_b, (i + 0.5) / 9, 0);
        draw_rectangle(_d.x - 1, _d.y, _d.x + 1, _d.y + 3 + _g * (8 + (i * 5) mod 11), false);
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

/// @desc Hurt Nolan, unless he was hit a moment ago.
function battle_hurt(_n) {
    var _bt = global.bt;
    if (_bt.inv > 0 || _bt.st != "dodge") return;
    if (_bt.guard) _n = ceil(_n * 0.5);
    _n = max(1, _n - min(_bt.losses, 2));             // every retry is a little kinder
    _bt.inv = 1.3;
    _bt.nolan_hurt = 0.4;
    _bt.hits++;
    play_sfx(snd_hurt, 0.7);
    fx_shake(4, 0.25);
    array_push(_bt.pops, { txt: "-" + string(_n), x: _bt.sx, y: _bt.sy - 20, t: 0, col: make_colour_rgb(255, 110, 130) });
    global.g.hp -= _n;
    if (global.g.hp <= 0) {
        // Lucas promised to remember this "when you're at, like, four HP"
        if (_bt.en.key == "randy" && fl("lucas") == "coffee" && !_bt.used_lucas) {
            _bt.used_lucas = true;
            _bt.lucas_line = true;
            global.g.hp = 4;
            play_sfx(snd_heal, 0.8);
            return;
        }
        global.g.hp = 0;
        _bt.sub = 0;
        _bt.go("death");
    }
}

/// @desc Lower the enemy's certainty (or nerves). At zero it can be spared.
function cert_down(_n) {
    var _e = global.bt.en;
    var _floor = 0;
    if (_e.key == "randy") _floor = (_e.phase == 3) ? max(0, (3 - _e.reach) * 11) : ((_e.phase == 2) ? 33 : 66);
    _e.cert = max(min(_e.cert, _floor), _e.cert - _n);
    array_push(global.bt.pops, { txt: _e.cert_name + " DOWN", x: BT_EX - 20, y: BT_GY - 168, t: 0, col: COL_ACCENT });
}

// ----------------------------------------------------------------------------------------------
// Stage dressing

/// @desc The moving backdrop: sheets of graph paper sliding past each other behind the room.
function battle_backdrop(_spr_frame, _t, _hot, _alpha) {
    draw_sprite_ext(sBattleBG, _spr_frame, 0, 0, 2, 2, 0, _hot ? make_colour_rgb(255, 170, 200) : c_white, _alpha);
    for (var k = 0; k < 2; k++) {
        var _gap = (k == 0) ? 40 : 64;
        var _ox = (_t * ((k == 0) ? 14 : -22)) mod _gap;
        var _oy = (_t * ((k == 0) ? 9 : 16)) mod _gap;
        draw_set_colour(_hot ? make_colour_rgb(255, 90, 140) : ((k == 0) ? make_colour_rgb(110, 90, 220) : COL_CYAN));
        draw_set_alpha(((k == 0) ? 0.14 : 0.06) * _alpha);
        for (var i = -1; i * _gap < GW + _gap; i++) {
            var _lx = i * _gap + _ox;
            if (_lx >= 0 && _lx < GW) draw_rectangle(_lx, 0, _lx + 1, 235, false);
        }
        for (var i = -1; i * _gap < 240; i++) {
            var _ly = i * _gap + _oy;
            if (_ly >= 0 && _ly < 235) draw_rectangle(0, _ly, GW, _ly + 1, false);
        }
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

/// @desc A soft shadow under somebody's feet.
function battle_shadow(_x, _y, _w, _alpha) {
    draw_set_colour(c_black);
    draw_set_alpha(0.45 * _alpha);
    draw_ellipse(_x - _w, _y - 5, _x + _w, _y + 6, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

/// @desc Draw a fighter with fading copies behind it. _dx, _dy is the distance between copies.
function battle_trail(_spr, _f, _x, _y, _dx, _dy, _n, _col) {
    for (var i = _n; i >= 1; i--) draw_sprite_ext(_spr, _f, _x - _dx * i, _y - _dy * i, 2, 2, 0, _col, 0.42 * (1 - i / (_n + 1)));
}

/// @desc A speech bubble whose tail points right, at (_tx, _ty).
function battle_bubble(_ty_text, _tx, _ty, _col) {
    var _rows = array_length(_ty_text.rows);
    var _w = 0;
    for (var i = 0; i < _rows; i++) _w = max(_w, string_length(_ty_text.rows[i]));
    _w = _w * 12 + 26;
    var _h = _rows * 19 + 18;
    var _x = _tx - 20 - _w;
    var _y = clamp(_ty - _h * 0.5, 62, 238 - _h);
    draw_set_colour(_col);
    draw_rectangle(_x - 2, _y, _x + _w + 1, _y + _h - 1, false);
    draw_rectangle(_x, _y - 2, _x + _w - 1, _y + _h + 1, false);
    draw_triangle(_x + _w, _ty - 10, _x + _w, _ty + 10, _tx + 4, _ty, false);
    draw_set_colour(make_colour_rgb(250, 246, 255));
    draw_rectangle(_x, _y, _x + _w - 1, _y + _h - 1, false);
    draw_triangle(_x + _w - 2, _ty - 7, _x + _w - 2, _ty + 7, _tx - 2, _ty, false);
    draw_set_colour(c_white);
    typer_draw(_ty_text, _x + 13, _y + 10, make_colour_rgb(34, 22, 58), 19, 0);
}

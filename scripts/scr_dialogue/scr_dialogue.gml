/// @desc Conversations. A conversation is an array of steps that run in order:
///   t_say(who, mood, text)                    a line with a portrait
///   t_nar(text)                               narration, no portrait
///   t_ask(who, mood, text, options, fn)       a choice; fn(index) may return more steps
///   t_act(fn)                                 run code; fn() may return more steps
///   t_wait(seconds)                           a pause
///   t_walk(object, x, y, face)                walk somebody to a spot, then turn (0 down, 1 left, 2 right, 3 up)
///   t_emote(object, frame)                    a small bubble over somebody's head (see sEmote)
///   t_cam(x, y)                               move the camera to a spot; t_cam(-1, -1) goes back to Nolan
///   t_code(text, digits, fn)                  a number lock; fn(string) may return more steps
/// Start one with dlg_start([...]). Functions written inside a conversation cannot see local variables
/// from outside it, so keep anything they need in flags or globals.

function t_say(_who, _mood, _text) { return { k: "say", who: _who, mood: _mood, text: _text }; }
function t_nar(_text) { return { k: "say", who: "", mood: "", text: _text }; }
function t_ask(_who, _mood, _text, _opts, _fn) { return { k: "ask", who: _who, mood: _mood, text: _text, opts: _opts, fn: _fn }; }
function t_act(_fn) { return { k: "act", fn: _fn }; }
function t_wait(_sec) { return { k: "wait", sec: _sec }; }
function t_walk(_obj, _x, _y, _face) { return { k: "walk", obj: _obj, tx: _x, ty: _y, face: _face }; }
function t_emote(_obj, _f) { return { k: "emote", obj: _obj, f: _f }; }
function t_cam(_x, _y) { return { k: "cam", tx: _x, ty: _y }; }
function t_code(_text, _digits, _fn) { return { k: "code", who: "", mood: "", text: _text, digits: _digits, fn: _fn }; }

/// @desc Name, portrait and voice of a speaker.
function who_info(_who) {
    switch (_who) {
        case "NOLAN": return { name: "NOLAN", spr: sPortrait_Nolan, base: 0, pitch: 1.0, col: make_colour_rgb(160, 190, 255) };
        case "MAYA": return { name: "MAYA", spr: sPortrait_Maya, base: 0, pitch: 1.35, col: make_colour_rgb(255, 206, 140) };
        case "ADRIAN": return { name: "ADRIAN", spr: sPortrait_Adrian, base: 0, pitch: 0.95, col: make_colour_rgb(214, 160, 255) };
        case "LUCAS": return { name: "LUCAS", spr: sPortrait_Lucas, base: 0, pitch: 0.85, col: make_colour_rgb(120, 230, 180) };
        case "ELENA": return { name: "ELENA", spr: sPortrait_Elena, base: 0, pitch: 1.2, col: make_colour_rgb(140, 190, 255) };
        case "RANDY": return { name: "PROF. RANDY", spr: sPortrait_Randy, base: 0, pitch: 0.62, col: make_colour_rgb(232, 190, 130) };
        case "RANDY_BARE": return { name: "PROF. RANDY", spr: sPortrait_Randy, base: 12, pitch: 0.7, col: make_colour_rgb(232, 190, 130) };
        case "SPEAKER": return { name: "SPEAKER", spr: -1, base: 0, pitch: 0.5, col: make_colour_rgb(255, 214, 110) };
        case "SHADOW": return { name: "STUDENT?", spr: -1, base: 0, pitch: 0.75, col: make_colour_rgb(130, 160, 240) };
        case "HAT": return { name: "THE HAT", spr: -1, base: 0, pitch: 0.4, col: make_colour_rgb(255, 110, 140) };
        case "SELF": return { name: "???", spr: -1, base: 0, pitch: 0.55, col: make_colour_rgb(255, 80, 110) };
    }
    return { name: "", spr: -1, base: 0, pitch: 1.1, col: COL_TEXT };
}

function mood_frame(_mood) {
    switch (_mood) {
        case "happy": return 2;
        case "worried": return 4;
        case "sad": return 6;
        case "shock": return 8;
        case "angry": return 10;
    }
    return 0;
}

/// @desc Break text into lines of at most _max characters (words stay whole).
function txt_wrap(_s, _max) {
    var _out = [];
    var _paras = str_lines(_s);
    for (var p = 0; p < array_length(_paras); p++) {
        var _rest = _paras[p];
        while (string_length(_rest) > _max) {
            var _cut = _max + 1;
            while (_cut > 1 && string_char_at(_rest, _cut) != " ") _cut--;
            if (_cut <= 1) _cut = _max + 1;
            array_push(_out, string_copy(_rest, 1, _cut - 1));
            _rest = string_delete(_rest, 1, _cut - 1);
            if (string_char_at(_rest, 1) == " ") _rest = string_delete(_rest, 1, 1);
        }
        array_push(_out, _rest);
    }
    return _out;
}

// ----------------------------------------------------------------------------------------------
// A typed block of text, shared by conversations and battles.

function typer_new(_text, _max, _pitch = 1) {
    var _l = txt_wrap(_text, _max);
    var _n = 0;
    for (var i = 0; i < array_length(_l); i++) _n += string_length(_l[i]);
    return { rows: _l, total: _n, shown: 0, hold: 0, pitch: _pitch };
}

function typer_done(_t) { return _t.shown >= _t.total; }

function typer_finish(_t) { _t.shown = _t.total; }

/// @desc The n-th character of the block, counting across lines (1 = first).
function typer_char(_t, _n) {
    for (var i = 0; i < array_length(_t.rows); i++) {
        var _len = string_length(_t.rows[i]);
        if (_n <= _len) return string_char_at(_t.rows[i], _n);
        _n -= _len;
    }
    return "";
}

function typer_step(_t, _dt) {
    if (typer_done(_t)) return;
    if (_t.hold > 0) {
        _t.hold -= _dt;
        return;
    }
    var _prev = floor(_t.shown);
    _t.shown = min(_t.total, _t.shown + _dt * text_cps());
    var _now = floor(_t.shown);
    if (_now > _prev) {
        var _c = typer_char(_t, _now);
        if ((_now mod 2) == 1 && _c != " ") play_sfx(snd_text, 0.35, _t.pitch * random_range(0.96, 1.04));
        if (global.cfg.textspeed < 3 && _now < _t.total) {
            if (_c == "." || _c == "?" || _c == "!") _t.hold = 0.16;
            else if (_c == ",") _t.hold = 0.07;
        }
    }
}

function typer_draw(_t, _x, _y, _col, _sep = 20, _shadow = 2) {
    var _left = floor(_t.shown);
    for (var i = 0; i < array_length(_t.rows); i++) {
        if (_left <= 0) return;
        var _len = string_length(_t.rows[i]);
        draw_txt(_x, _y + i * _sep, string_copy(_t.rows[i], 1, min(_left, _len)), global.f2, _col, 1, fa_left, _shadow);
        _left -= _len;
    }
}

// ----------------------------------------------------------------------------------------------
// The conversation runner.

function dlg_init() {
    global.dlg = { on: false, q: [], cur: undefined, ty: undefined, sel: 0, t: 0, box: 0, picking: false, digits: [], open: 0 };
}

function dlg_busy() { return global.dlg.on; }

function dlg_start(_steps) {
    var _d = global.dlg;
    _d.q = [];
    array_copy(_d.q, 0, _steps, 0, array_length(_steps));
    _d.on = true;
    _d.open = 0;
    dlg_next();
}

/// @desc Put steps at the front of the queue (used by choices that branch).
function dlg_insert(_steps) {
    if (!is_array(_steps)) return;
    for (var i = array_length(_steps) - 1; i >= 0; i--) array_insert(global.dlg.q, 0, _steps[i]);
}

function dlg_next() {
    var _d = global.dlg;
    if (array_length(_d.q) == 0) {
        _d.on = false;
        _d.cur = undefined;
        return;
    }
    var _s = _d.q[0];
    array_delete(_d.q, 0, 1);
    _d.cur = _s;
    _d.t = 0;
    _d.sel = 0;
    _d.picking = false;
    switch (_s.k) {
        case "say":
        case "ask":
        case "code":
            var _w = who_info(_s.who);
            var _max = (_w.spr != -1) ? 38 : 47;
            // text longer than four lines continues in the next box
            var _l = txt_wrap(_s.text, _max);
            if (array_length(_l) > 4 && _s.k == "say") {
                var _a = "";
                var _b = "";
                for (var i = 0; i < array_length(_l); i++) {
                    if (i < 4) _a += ((i > 0) ? "\n" : "") + _l[i];
                    else _b += ((i > 4) ? " " : "") + _l[i];
                }
                array_insert(_d.q, 0, t_say(_s.who, _s.mood, _b));
                _d.ty = typer_new(_a, _max, _w.pitch);
            } else {
                _d.ty = typer_new(_s.text, _max, _w.pitch);
            }
            if (_s.k == "code") {
                _d.digits = [];
                for (var j = 0; j < _s.digits; j++) array_push(_d.digits, 0);
            }
            break;
        case "act":
            var _fn = _s.fn;
            dlg_insert(_fn());
            dlg_next();
            break;
        case "emote":
            if (instance_exists(_s.obj)) actor_emote(_s.obj.id, _s.f);
            dlg_next();
            break;
        case "cam":
            oWorld.cam_free = (_s.tx >= 0);
            oWorld.cam_tx = _s.tx;
            oWorld.cam_ty = _s.ty;
            dlg_next();
            break;
        case "walk":
            if (instance_exists(_s.obj)) actor_walk(_s.obj.id, _s.tx, _s.ty, _s.face);
            break;
    }
}

function dlg_step(_dt) {
    var _d = global.dlg;
    if (!_d.on) return;
    var _s = _d.cur;
    var _inp = global.inp;
    _d.t += _dt;
    _d.open = min(1, _d.open + _dt * 8);
    switch (_s.k) {
        case "wait":
            if (_d.t >= _s.sec) dlg_next();
            return;
        case "walk":
            if (!instance_exists(_s.obj) || !_s.obj.walking || _d.t > 8) dlg_next();
            return;
        case "say":
            typer_step(_d.ty, _dt);
            if (_inp.skip && _d.t > 0.06) {               // hold C: fast-forward (choices still wait for you)
                dlg_next();
                return;
            }
            if (_inp.confirm || (_inp.cancel && !typer_done(_d.ty))) {
                if (!typer_done(_d.ty)) typer_finish(_d.ty);
                else dlg_next();
            }
            return;
        case "ask":
            typer_step(_d.ty, _dt);
            if (!typer_done(_d.ty)) {
                if (_inp.confirm || _inp.cancel) typer_finish(_d.ty);
                return;
            }
            _d.picking = true;
            var _n = array_length(_s.opts);
            if (_inp.up) { _d.sel = (_d.sel + _n - 1) mod _n; play_sfx(snd_menu_move, 0.6); }
            if (_inp.down) { _d.sel = (_d.sel + 1) mod _n; play_sfx(snd_menu_move, 0.6); }
            if (_inp.confirm) {
                play_sfx(snd_menu_select, 0.6);
                var _pick = _s.fn;
                dlg_insert(_pick(_d.sel));
                dlg_next();
            }
            return;
        case "code":
            typer_step(_d.ty, _dt);
            if (!typer_done(_d.ty)) {
                if (_inp.confirm || _inp.cancel) typer_finish(_d.ty);
                return;
            }
            _d.picking = true;
            var _m = array_length(_d.digits);
            if (_inp.left) { _d.sel = (_d.sel + _m - 1) mod _m; play_sfx(snd_menu_move, 0.6); }
            if (_inp.right) { _d.sel = (_d.sel + 1) mod _m; play_sfx(snd_menu_move, 0.6); }
            if (_inp.up) { _d.digits[_d.sel] = (_d.digits[_d.sel] + 1) mod 10; play_sfx(snd_slider, 0.8); }
            if (_inp.down) { _d.digits[_d.sel] = (_d.digits[_d.sel] + 9) mod 10; play_sfx(snd_slider, 0.8); }
            if (_inp.cancel) { play_sfx(snd_menu_back, 0.6); dlg_next(); return; }
            if (_inp.confirm) {
                var _str = "";
                for (var i = 0; i < _m; i++) _str += string(_d.digits[i]);
                var _try = _s.fn;
                dlg_insert(_try(_str));
                dlg_next();
            }
            return;
    }
}

function dlg_draw(_time) {
    var _d = global.dlg;
    if (!_d.on || _d.cur == undefined) return;
    var _s = _d.cur;
    if (_s.k != "say" && _s.k != "ask" && _s.k != "code") return;
    var _w = who_info(_s.who);
    var _y = 244 + (1 - ease_out(_d.open)) * 24;
    draw_box(24, _y, 592, 104, _d.open);
    var _tx = 44;
    if (_w.spr != -1) {
        _tx = 146;
        draw_set_colour(make_colour_rgb(58, 46, 98));
        draw_rectangle(32, _y + 4, 127, _y + 99, false);
        draw_set_colour(c_white);
        var _open = !typer_done(_d.ty) && _d.ty.hold <= 0 && (floor(_time * 9) mod 2) == 0;
        draw_sprite_ext(_w.spr, _w.base + mood_frame(_s.mood) + (_open ? 1 : 0), 32, _y + 4, 2, 2, 0, c_white, 1);
        draw_set_colour(_w.col);
        draw_rectangle(129, _y + 4, 130, _y + 99, false);
        draw_set_colour(c_white);
    }
    if (_w.name != "") {
        var _nw = string_length(_w.name) * 12 + 20;
        draw_box(32, _y - 24, _nw, 25, _d.open);
        draw_txt(43, _y - 20, _w.name, global.f2, _w.col);
    }
    typer_draw(_d.ty, _tx, _y + 14, (_s.who == "") ? COL_TEXT : c_white);
    if (_s.k == "say" && typer_done(_d.ty)) {
        draw_sprite_ext(spr_shard, floor(_time * 8) mod 6, 594, _y + 82 + round(sin(_time * 5) * 2), 1, 1, 0, c_white, 1);
    }
    if (_s.k == "ask" && _d.picking) {
        var _n = array_length(_s.opts);
        var _wid = 0;
        for (var i = 0; i < _n; i++) _wid = max(_wid, string_length(_s.opts[i]));
        _wid = _wid * 12 + 60;
        var _h = _n * 24 + 16;
        var _bx = 616 - _wid;
        var _by = _y - _h - 6;
        draw_box(_bx, _by, _wid, _h);
        for (var i = 0; i < _n; i++) {
            var _on = (i == _d.sel);
            if (_on) draw_sprite_ext(spr_shard, floor(_time * 8) mod 6, _bx + 14, _by + 12 + i * 24, 1, 1, 0, c_white, 1);
            draw_txt(_bx + 40, _by + 11 + i * 24, _s.opts[i], global.f2, _on ? c_white : COL_TEXT, _on ? 1 : 0.7);
        }
    }
    if (_s.k == "code" && _d.picking) {
        var _m = array_length(_d.digits);
        draw_box(320 - _m * 26 - 12, _y - 92, _m * 52 + 24, 80);
        for (var i = 0; i < _m; i++) {
            var _cx = 320 - _m * 26 + i * 52 + 26;
            var _on = (i == _d.sel);
            draw_txt(_cx, _y - 72, string(_d.digits[i]), global.f4, _on ? c_white : COL_DIM, 1, fa_center);
            if (_on) {
                draw_txt(_cx, _y - 86, "^", global.f1, COL_ACCENT, 1, fa_center, 1);
                draw_txt(_cx, _y - 26, "v", global.f1, COL_ACCENT, 1, fa_center, 1);
            }
        }
        draw_txt(320, _y + 84, "UP/DOWN CHANGE   LEFT/RIGHT MOVE   Z TRY   X LEAVE", global.f1, COL_DIM, 1, fa_center, 1);
    }
}

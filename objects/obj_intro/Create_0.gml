/// @desc The opening cinematic: nine illustrated panels with typed narration, music and sound cues.
/// All content comes from intro_script() (generated from intro_script.json).
global.scene = id;

panels = intro_script();
n_panels = array_length(panels);
cps = text_cps();
hint_t = 0;
skip_hold = 0;
ending = false;

// per-panel state
pidx = -1;
pan = undefined;
t = 0;              // seconds since the panel started
ph = 0;             // 0 fading in, 1 playing, 2 fading out
ph_t = 0;
ph_in_len = 1;
in_style = "fade";
cue_i = 0;
ln_i = 0;           // current narration line
ln_state = 0;       // 0 waiting for its start time, 1 typing, 2 holding
ln_t = 0;
chars = 0;
cur_lines = [];
cur_len = 0;
old_lines = [];
old_alpha = 0;

// panel placement on the 640x360 screen (272x122 art drawn at 2x)
PX = 48;
PY = 16;

start_panel = function(_i) {
    pidx = _i;
    pan = panels[_i];
    t = 0;
    ph = 0;
    ph_t = 0;
    ph_in_len = (_i == 0) ? 1.0 : 0.6;
    in_style = (_i > 0) ? panels[_i - 1].out_style : "fade";
    cue_i = 0;
    ln_i = 0;
    ln_state = 0;
    ln_t = 0;
    chars = 0;
    cur_lines = [];
    cur_len = 0;
    bgm_play(pan.music, pan.music_fade, pan.music_gain, pan.music_loop);
};

finish_intro = function() {
    if (ending) return;
    ending = true;
    global.cfg.intro_seen = true;
    cfg_save();
    bgm_stop(900);
    stop_sfx_loop(700);
    global.title_from_intro = true;
    transition_to(rm_title, "fade", 0.7);
};

run_cue = function(_c) {
    if (_c.sfx != -1) play_sfx(_c.sfx, _c.gain, _c.pitch);
    if (_c.shake > 0) fx_shake(_c.shake, _c.shake_dur);
    if (_c.flash > 0) fx_flash(_c.flash);
    if (_c.loop != -1) play_sfx_loop(_c.loop, _c.loop_gain, _c.loop_fade);
    if (_c.loop_stop) stop_sfx_loop(_c.loop_fade);
};

/// Typed narration: Z finishes the line, Z again moves on; otherwise lines advance by themselves.
text_step = function(_dt) {
    var _inp = global.inp;
    if (ln_i >= array_length(pan.lines)) {
        if (t >= pan.min_dur) {
            ph = 2;
            ph_t = 0;
        }
        return;
    }
    var _L = pan.lines[ln_i];
    if (ln_state == 0) {
        if (t < _L.at) return;
        cur_lines = str_lines(_L.text);
        cur_len = 0;
        for (var i = 0; i < array_length(cur_lines); i++) cur_len += string_length(cur_lines[i]);
        chars = 0;
        ln_state = 1;
        ln_t = 0;
    }
    if (ln_state == 1) {
        var _prev = floor(chars);
        chars = min(cur_len, chars + _dt * cps);
        if (_inp.confirm) chars = cur_len;
        if (floor(chars) > _prev && (floor(chars) mod 2) == 0) play_sfx(snd_text, 0.25, random_range(0.92, 1.08));
        if (chars >= cur_len) {
            ln_state = 2;
            ln_t = 0;
        }
    } else if (ln_state == 2) {
        ln_t += _dt;
        if (ln_t >= _L.hold || (_inp.confirm && ln_t > 0.1)) {
            old_lines = cur_lines;
            old_alpha = 1;
            cur_lines = [];
            ln_state = 0;
            ln_i++;
        }
    }
};

/// Which animation frame the current panel shows (play-once, looping, or loop-from-a-frame).
anim_frame = function() {
    var _n = sprite_get_number(pan.spr);
    var _f = floor(t * pan.fps);
    if (pan.once) return min(_f, _n - 1);
    if (pan.loop_from >= 0 && _f >= _n) return pan.loop_from + ((_f - _n) mod (_n - pan.loop_from));
    return _f mod _n;
};

/// Draw part of a panel sprite at 2x. _srcy may be fractional (smooth pan); slices when glitching.
draw_panel = function(_spr, _frame, _srcy, _a, _gl) {
    var _sh = sprite_get_height(_spr);
    var _fy = floor(_srcy);
    var _off = -round((_srcy - _fy) * 2);
    var _rows = min(123, _sh - _fy);
    if (_gl < 0.03) {
        draw_sprite_part_ext(_spr, _frame, 0, _fy, 272, _rows, PX, PY + _off, 2, 2, c_white, _a);
        return;
    }
    var _sy = 0;
    while (_sy < _rows) {
        var _h = min(irandom_range(3, 12), _rows - _sy);
        var _dx = (random(1) < _gl * 0.7) ? round(random_range(-1, 1) * _gl * 12) * 2 : 0;
        draw_sprite_part_ext(_spr, _frame, 0, _fy + _sy, 272, _h, PX + _dx, PY + _off + _sy * 2, 2, 2, c_white, _a);
        _sy += _h;
    }
};

/// The long fall: the tall panorama scrolls while Nolan tumbles, and the eyes open at the bottom.
draw_fall = function(_a, _gl) {
    var _p = clamp(t / 21.0, 0, 1);
    var _src = 437 * ease_inout(_p);
    draw_panel(pan.spr, 0, _src, _a, _gl);

    var _fy = floor(_src);
    var _off = -round((_src - _fy) * 2);
    // the eyes (frame 0 is shut/empty)
    var _ef = clamp(floor((t - 20.6) * 6), 0, 5);
    if (t >= 20.6 && _ef > 0) {
        draw_sprite_ext(spr_fall_eyes, _ef, PX + 2 * 91, PY + _off + 2 * (498 - _fy), 2, 2, 0, c_white, _a);
    }
    // Nolan, kept in view while the world scrolls past
    var _vx = 116 + sin(t * 0.9) * 5;
    var _vy = 36 - 12 * ease_inout((t - 15) / 6) + sin(t * 1.3) * 2;
    draw_sprite_ext(spr_fall_nolan, floor(t * 6) mod 4, PX + round(_vx) * 2, PY + round(_vy) * 2, 2, 2, 0, c_white, _a);
};

draw_text_block = function(_lines, _alpha, _chars) {
    var _n = array_length(_lines);
    var _y = 278 + (3 - _n) * 11;
    var _left = _chars;
    for (var i = 0; i < _n; i++) {
        var _full = _lines[i];
        var _len = string_length(_full);
        var _show = clamp(_left, 0, _len);
        _left -= _len;
        var _x = floor((GW - _len * FONT2_W) / 2);
        if (_show > 0) draw_txt(_x, _y + i * 22, string_copy(_full, 1, _show), global.f2, COL_TEXT, _alpha);
    }
};

draw_scene = function() {
    if (pan == undefined) return;
    var _a = 1;
    var _gl = 0;
    if (ph == 0) {
        _a = ph_t / ph_in_len;
        if (in_style == "glitch") _gl = 1 - _a;
    } else if (ph == 2) {
        _a = 1 - ph_t / pan.out_time;
        if (pan.out_style == "glitch") _gl = 1 - _a;
    }
    _a = clamp(_a, 0, 1);

    if (pan.kind == "fall") draw_fall(_a, _gl);
    else draw_panel(pan.spr, anim_frame(), 0, _a, _gl);

    // mask anything that slid outside the picture, then frame it
    draw_set_colour(COL_BG);
    draw_rectangle(0, 0, GW, PY - 4, false);
    draw_rectangle(0, PY - 4, PX - 4, GH, false);
    draw_rectangle(PX + 544 + 3, PY - 4, GW, GH, false);
    draw_rectangle(PX - 3, PY + 244 + 3, PX + 544 + 2, GH, false);
    draw_set_colour(COL_BORDER);
    draw_set_alpha(_a);
    draw_rectangle(PX - 3, PY - 3, PX + 544 + 2, PY + 244 + 2, true);
    draw_rectangle(PX - 2, PY - 2, PX + 544 + 1, PY + 244 + 1, true);
    draw_set_alpha(1);
    draw_set_colour(c_white);

    // narration
    if (old_alpha > 0 && array_length(old_lines) > 0) draw_text_block(old_lines, old_alpha * _a, 9999);
    if (array_length(cur_lines) > 0) draw_text_block(cur_lines, _a, floor(chars));

    // skip hint
    if (skip_hold > 0 || (hint_t > 1.0 && hint_t < 6.0)) {
        var _ha = (skip_hold > 0) ? 1 : 0.65 * clamp(min(hint_t - 1.0, 6.0 - hint_t), 0, 1);
        draw_txt(GW - 12, 344, "HOLD X TO SKIP", global.f1, COL_DIM, _ha, fa_right, 1);
        if (skip_hold > 0) {
            draw_set_colour(COL_DIM);
            draw_rectangle(GW - 112, 356, GW - 12, 358, true);
            draw_set_colour(COL_CYAN);
            draw_rectangle(GW - 112, 356, GW - 112 + 100 * clamp(skip_hold, 0, 1), 358, false);
            draw_set_colour(c_white);
        }
    }
};

start_panel(0);

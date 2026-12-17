/// @desc Presenting the 640x360 game surface in any window: scaling, black bars, glitch blit, fades.

function screen_layout() {
    var _ww = max(1, window_get_width());
    var _wh = max(1, window_get_height());
    var _raw = min(_ww / GW, _wh / GH);
    var _s = _raw;
    if (global.cfg.scale_mode == 0 && _raw >= 1) _s = floor(_raw);
    return { ww: _ww, wh: _wh, s: _s, x: floor((_ww - GW * _s) * 0.5), y: floor((_wh - GH * _s) * 0.5) };
}

/// @desc Draw the game surface into the window. _g (0..1) adds sliced, colour-split glitch.
function screen_blit(_surf, _lay, _g) {
    var _s = _lay.s;
    gpu_set_texfilter(global.cfg.scale_mode == 1 && frac(_s) > 0.001);
    if (_g <= 0.02) {
        draw_surface_ext(_surf, _lay.x, _lay.y, _s, _s, 0, c_white, 1);
    } else {
        var _split = _g * 5 * _s;
        var _y0 = 0;
        while (_y0 < GH) {
            var _h = min(irandom_range(6, 26), GH - _y0);
            var _dx = (random(1) < 0.2 + _g * 0.5) ? random_range(-1, 1) * _g * 24 * _s : 0;
            var _dy = _lay.y + _y0 * _s;
            gpu_set_colorwriteenable(true, false, false, false);
            draw_surface_part_ext(_surf, 0, _y0, GW, _h, _lay.x + _dx - _split, _dy, _s, _s, c_white, 1);
            gpu_set_colorwriteenable(false, true, false, false);
            draw_surface_part_ext(_surf, 0, _y0, GW, _h, _lay.x + _dx, _dy, _s, _s, c_white, 1);
            gpu_set_colorwriteenable(false, false, true, false);
            draw_surface_part_ext(_surf, 0, _y0, GW, _h, _lay.x + _dx + _split, _dy, _s, _s, c_white, 1);
            gpu_set_colorwriteenable(true, true, true, true);
            _y0 += _h;
        }
    }
    gpu_set_texfilter(false);
}

/// @desc Full-screen flash and transition fade, drawn on top of the scene inside the game surface.
function screen_overlays() {
    var _f = global.fx.flash;
    if (_f > 0.01) {
        draw_set_alpha(min(_f, 1));
        draw_set_colour(c_white);
        draw_rectangle(0, 0, GW, GH, false);
    }
    var _tr = global.tr;
    var _a = 0;
    if (_tr.phase == 1) _a = clamp(_tr.t / _tr.dur, 0, 1);
    else if (_tr.phase == 2) _a = 1 - clamp(_tr.t / _tr.dur, 0, 1);
    if (_a > 0.001) {
        draw_set_alpha(_a);
        draw_set_colour(c_black);
        draw_rectangle(0, 0, GW, GH, false);
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

/// @desc Extra glitch strength contributed by a "glitch" room transition.
function transition_glitch() {
    var _tr = global.tr;
    if (_tr.style != "glitch" || _tr.phase == 0) return 0;
    var _p = clamp(_tr.t / _tr.dur, 0, 1);
    return (_tr.phase == 1) ? _p : (1 - _p);
}

/// @desc Fade (or glitch) out, change room, fade in. Input is locked while the screen leaves.
function transition_to(_room, _style = "fade", _dur = 0.5) {
    var _tr = global.tr;
    if (_tr.phase != 0) return;
    _tr.phase = 1;
    _tr.t = 0;
    _tr.dur = max(_dur, 0.05);
    _tr.room = _room;
    _tr.style = _style;
}

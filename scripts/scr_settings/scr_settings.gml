/// @desc Player settings, stored in e404_settings.ini in the game's save area.

function cfg_defaults() {
    return {
        master: 0.8, music: 0.8, sfx: 0.9,
        textspeed: 1,          // 0 slow, 1 normal, 2 fast, 3 instant
        fullscreen: false,
        scale_mode: 0,         // 0 pixel-perfect (whole-number scale), 1 fit window (smooth)
        win_scale: 2,          // windowed size = 640x360 times this
        shake: true,
        intro_seen: false
    };
}

function cfg_load() {
    var _c = cfg_defaults();
    ini_open("e404_settings.ini");
    _c.master = clamp(ini_read_real("audio", "master", _c.master), 0, 1);
    _c.music = clamp(ini_read_real("audio", "music", _c.music), 0, 1);
    _c.sfx = clamp(ini_read_real("audio", "sfx", _c.sfx), 0, 1);
    _c.textspeed = clamp(round(ini_read_real("game", "textspeed", _c.textspeed)), 0, 3);
    _c.shake = ini_read_real("game", "shake", _c.shake) > 0.5;
    _c.intro_seen = ini_read_real("game", "intro_seen", _c.intro_seen) > 0.5;
    _c.fullscreen = ini_read_real("video", "fullscreen", _c.fullscreen) > 0.5;
    _c.scale_mode = clamp(round(ini_read_real("video", "scale_mode", _c.scale_mode)), 0, 1);
    _c.win_scale = clamp(round(ini_read_real("video", "win_scale", _c.win_scale)), 1, 4);
    ini_close();
    global.cfg = _c;
}

function cfg_save() {
    var _c = global.cfg;
    ini_open("e404_settings.ini");
    ini_write_real("audio", "master", _c.master);
    ini_write_real("audio", "music", _c.music);
    ini_write_real("audio", "sfx", _c.sfx);
    ini_write_real("game", "textspeed", _c.textspeed);
    ini_write_real("game", "shake", _c.shake ? 1 : 0);
    ini_write_real("game", "intro_seen", _c.intro_seen ? 1 : 0);
    ini_write_real("video", "fullscreen", _c.fullscreen ? 1 : 0);
    ini_write_real("video", "scale_mode", _c.scale_mode);
    ini_write_real("video", "win_scale", _c.win_scale);
    ini_close();
}

function cfg_apply_audio() {
    audio_master_gain(global.cfg.master);
    bgm_refresh();
}

/// @desc Apply fullscreen and window size. The size is applied a few frames later, after the mode switch settles.
function cfg_apply_video() {
    var _c = global.cfg;
    if (window_get_fullscreen() != _c.fullscreen) window_set_fullscreen(_c.fullscreen);
    global.win_apply = 4;
}

function cfg_window_tick() {
    if (global.win_apply <= 0) return;
    global.win_apply--;
    if (global.win_apply == 0 && !window_get_fullscreen()) {
        window_set_size(GW * global.cfg.win_scale, GH * global.cfg.win_scale);
        window_center();
    }
}

/// @desc Characters per second for typed text.
function text_cps() {
    var _t = [22, 36, 60, 9999];
    return _t[clamp(global.cfg.textspeed, 0, 3)];
}

function text_speed_name(_i) {
    var _n = ["SLOW", "NORMAL", "FAST", "INSTANT"];
    return _n[clamp(_i, 0, 3)];
}

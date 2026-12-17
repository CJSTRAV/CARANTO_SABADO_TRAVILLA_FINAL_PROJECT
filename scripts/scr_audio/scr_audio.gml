/// @desc Audio manager: one crossfading music channel, one looping ambience channel, one-shot SFX.
/// Gains are multiplied by the player's music / SFX settings; the master volume is applied with audio_master_gain.

function mix_init() {
    global.bgm = { snd: -1, inst: -1, gain: 1, fading: [] };
    global.amb = { snd: -1, inst: -1, gain: 0, old: -1, kill: 0 };
    audio_master_gain(global.cfg.master);
}

function bgm_target(_g) { return _g * global.cfg.music; }

/// @desc Start (or keep) a music track, crossfading from whatever is playing.
function bgm_play(_snd, _fade_ms = 1000, _gain = 1, _loop = true) {
    var _b = global.bgm;
    if (_b.snd == _snd && _b.inst != -1 && audio_is_playing(_b.inst)) {
        _b.gain = _gain;
        audio_sound_gain(_b.inst, bgm_target(_gain), _fade_ms);
        return;
    }
    bgm_stop(_fade_ms);
    _b.snd = _snd;
    _b.gain = _gain;
    _b.inst = audio_play_sound(_snd, 100, _loop, (_fade_ms > 0) ? 0 : bgm_target(_gain));
    if (_fade_ms > 0) audio_sound_gain(_b.inst, bgm_target(_gain), _fade_ms);
}

function bgm_stop(_fade_ms = 800) {
    var _b = global.bgm;
    if (_b.inst != -1 && audio_is_playing(_b.inst)) {
        audio_sound_gain(_b.inst, 0, _fade_ms);
        array_push(_b.fading, { inst: _b.inst, kill: current_time + _fade_ms + 80 });
    }
    _b.inst = -1;
    _b.snd = -1;
}

/// @desc Give the playing track loop points, in seconds. It plays from the top, then repeats _a to _b forever.
function bgm_loop_points(_a, _b) {
    var _m = global.bgm;
    if (_m.inst == -1) return;
    audio_sound_loop_start(_m.inst, _a);
    audio_sound_loop_end(_m.inst, _b);
}

/// @desc Crossfade the playing track to another moment in itself.
function bgm_jump(_pos, _fade_ms) {
    var _m = global.bgm;
    if (_m.inst == -1) return;
    audio_sound_gain(_m.inst, 0, _fade_ms);
    array_push(_m.fading, { inst: _m.inst, kill: current_time + _fade_ms + 80 });
    _m.inst = audio_play_sound(_m.snd, 100, true, 0);
    audio_sound_set_track_position(_m.inst, _pos);
    audio_sound_gain(_m.inst, bgm_target(_m.gain), _fade_ms);
}

/// @desc Re-apply the music volume setting to the playing track (used by the settings sliders).
function bgm_refresh() {
    var _b = global.bgm;
    if (_b.inst != -1 && audio_is_playing(_b.inst)) audio_sound_gain(_b.inst, bgm_target(_b.gain), 60);
    var _a = global.amb;
    if (_a.inst != -1 && audio_is_playing(_a.inst)) audio_sound_gain(_a.inst, _a.gain * global.cfg.sfx, 60);
}

/// @desc One-shot sound effect.
function play_sfx(_snd, _gain = 1, _pitch = 1) {
    var _inst = audio_play_sound(_snd, 10, false, _gain * global.cfg.sfx);
    if (_pitch != 1) audio_sound_pitch(_inst, _pitch);
    return _inst;
}

/// @desc Looping ambience (wind, hum) with a fade-in. Only one at a time.
function play_sfx_loop(_snd, _gain = 1, _fade_ms = 1000) {
    var _a = global.amb;
    stop_sfx_loop(300);
    _a.snd = _snd;
    _a.gain = _gain;
    _a.inst = audio_play_sound(_snd, 8, true, 0);
    audio_sound_gain(_a.inst, _gain * global.cfg.sfx, _fade_ms);
}

function stop_sfx_loop(_fade_ms = 800) {
    var _a = global.amb;
    if (_a.inst == -1) return;
    audio_sound_gain(_a.inst, 0, _fade_ms);
    if (_a.old != -1) audio_stop_sound(_a.old);
    _a.old = _a.inst;
    _a.kill = current_time + _fade_ms + 80;
    _a.inst = -1;
    _a.snd = -1;
}

/// @desc Called once per frame: stops faded-out sounds.
function mix_tick() {
    var _b = global.bgm;
    for (var i = array_length(_b.fading) - 1; i >= 0; i--) {
        if (current_time >= _b.fading[i].kill) {
            audio_stop_sound(_b.fading[i].inst);
            array_delete(_b.fading, i, 1);
        }
    }
    var _a = global.amb;
    if (_a.old != -1 && current_time >= _a.kill) {
        audio_stop_sound(_a.old);
        _a.old = -1;
    }
}

var _dt = 1 / game_get_speed(gamespeed_fps);

if (boot > 0) {
    boot--;
    if (boot == 0) {
        global.tr.phase = 2;            // fade in from black
        global.tr.t = 0;
        global.tr.dur = 0.8;
        global.tr.style = "fade";
        room_goto(global.cfg.intro_seen ? rm_title : rm_intro);
    }
}

var _tr = global.tr;
if (_tr.phase == 1) {
    _tr.t += _dt;
    if (_tr.t >= _tr.dur) {
        _tr.phase = 2;
        _tr.t = 0;
        room_goto(_tr.room);
    }
} else if (_tr.phase == 2) {
    _tr.t += _dt;
    if (_tr.t >= _tr.dur) _tr.phase = 0;
}

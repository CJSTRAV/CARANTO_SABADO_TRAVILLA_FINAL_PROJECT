var _dt = 1 / game_get_speed(gamespeed_fps);
var _inp = global.inp;
hint_t += _dt;
old_alpha = max(0, old_alpha - _dt * 4);

if (ending) exit;

// hold X / Esc to skip the whole intro
if (_inp.cancel_h) skip_hold += _dt;
else skip_hold = max(0, skip_hold - _dt * 2.5);
if (skip_hold >= 1) {
    finish_intro();
    exit;
}

t += _dt;
ph_t += _dt;

while (cue_i < array_length(pan.cues) && pan.cues[cue_i].t <= t) {
    run_cue(pan.cues[cue_i]);
    cue_i++;
}

if (ph == 0) {
    if (ph_t >= ph_in_len) {
        ph = 1;
        ph_t = 0;
    }
} else if (ph == 1) {
    text_step(_dt);
} else if (ph == 2) {
    if (ph_t >= pan.out_time) {
        if (pidx + 1 < n_panels) start_panel(pidx + 1);
        else finish_intro();
    }
}

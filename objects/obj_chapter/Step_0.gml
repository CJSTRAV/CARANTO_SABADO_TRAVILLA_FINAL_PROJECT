var _dt = 1 / game_get_speed(gamespeed_fps);
var _inp = global.inp;
t += _dt;
glow = max(0, glow - _dt * 1.4);
if (leaving) exit;

// Z skips the lead-in, then finishes the typing, then moves on (ignored for the first moments so a
// confirm press carried over from the menu cannot skip the card)
var _skip = (t > 0.6) && _inp.confirm;
if (_skip && t < T_name) {
    t = T_name;
    _skip = false;
}

if (!label_cued && t >= T_label) {
    label_cued = true;
    play_sfx(snd_menu_move, 0.45, 0.6);
}

if (t >= T_name && name_chars < name_len) {
    var _prev = floor(name_chars);
    name_chars = min(name_len, name_chars + _dt * name_cps);
    if (_skip) {
        name_chars = name_len;
        _skip = false;
    }
    if (floor(name_chars) > _prev) play_sfx(snd_text, 0.4, random_range(0.8, 0.95));
}

if (!revealed && name_chars >= name_len) {
    revealed = true;
    glow = 1;
    fx_glitch(0.7);
    fx_flash(0.25);
    fx_shake(3, 0.4);
    play_sfx(snd_arrive, 0.9);
    play_sfx(snd_glitch_small, 0.4, 0.85);
    _skip = false;
}

if (revealed) {
    hold_t += _dt;
    if (hold_t > 2.6 || (_skip && hold_t > 0.6)) leave();
}

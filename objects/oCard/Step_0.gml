t += 1 / game_get_speed(gamespeed_fps);
if (leaving) exit;
for (var i = 0; i < array_length(rows); i++) {
    var _at = 1.8 + i * 0.45;
    if (t >= _at && t - 1 / game_get_speed(gamespeed_fps) < _at) play_sfx(snd_text, 0.5, 0.7 + i * 0.06);
}
if (global.inp.confirm) {
    if (t < 5) {
        t = 5;
    } else {
        leaving = true;
        play_sfx(snd_menu_select, 0.7);
        bgm_stop(900);
        global.title_from_intro = false;
        transition_to(rm_title, "fade", 1);
    }
}

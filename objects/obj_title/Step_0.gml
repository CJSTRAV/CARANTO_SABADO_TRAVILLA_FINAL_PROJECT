var _dt = 1 / game_get_speed(gamespeed_fps);
var _inp = global.inp;
var _n = array_length(menu);
t += _dt;

// reveal timeline
if (!hit_done && t >= T_hit) {
    hit_done = true;
    play_sfx(snd_title_start, quick ? 0.55 : 1);
    fx_flash(quick ? 0.35 : 0.9);
    fx_glitch(quick ? 0.4 : 0.9);
    fx_shake(quick ? 2 : 5, 0.5);
    lg_dur = 0.9;
    lg_t = 0.9;
}
if (!music_on && t >= T_music) {
    music_on = true;
    bgm_play(mus_title, quick ? 1200 : 2600, 1, true);
}

// logo glitch bursts
if (lg_t > 0) lg_t -= _dt;
if (hit_done && ph <= 2) {
    lg_timer -= _dt;
    if (lg_timer <= 0) {
        lg_timer = random_range(3, 7);
        lg_dur = 0.3;
        lg_t = 0.3;
        play_sfx(snd_glitch_small, 0.3, random_range(0.9, 1.2));
    }
}

// the reflection wakes up now and then, always starting on an idle-loop boundary so it is seamless
if (t > T_nolan + 1.5 && !awk && !awk_pending) {
    awk_timer -= _dt;
    if (awk_timer <= 0) awk_pending = true;
}
if (awk_pending && (floor(t * 6) mod 12) == 0) {
    awk_pending = false;
    awk = true;
    awk_snd = false;
    awk_t0 = t;
}
if (awk) {
    if (!awk_snd && (t - awk_t0) * 6 >= 1) {
        awk_snd = true;
        play_sfx(snd_glitch_small, 0.3, 0.8);
    }
    if ((t - awk_t0) * 6 >= 12) {
        awk = false;
        awk_timer = random_range(8, 14);
    }
}

switch (ph) {
    case 0:
        if (_inp.confirm || _inp.cancel) t = max(t, T_ready);
        if (t >= T_ready) ph = 1;
        break;
    case 1:
        if (_inp.confirm) {
            play_sfx(snd_menu_select, 0.8);
            ph = 2;
            menu_t = 0;
        }
        break;
    case 2:
        menu_t = min(1, menu_t + _dt * 3);
        if (_inp.up) {
            sel = (sel + _n - 1) mod _n;
            play_sfx(snd_menu_move, 0.7);
        }
        if (_inp.down) {
            sel = (sel + 1) mod _n;
            play_sfx(snd_menu_move, 0.7);
        }
        if (_inp.confirm && menu_t > 0.3) menu_act(menu[sel].id);
        break;
    case 3:
        settings_step();
        break;
    case 4:
        if (_inp.left || _inp.right) {
            cf_sel = 1 - cf_sel;
            play_sfx(snd_menu_move, 0.7);
        }
        if (_inp.confirm) {
            if (cf_sel == 0) begin_new_game();
            else {
                ph = 2;
                play_sfx(snd_menu_back, 0.8);
            }
        }
        if (_inp.cancel) {
            ph = 2;
            play_sfx(snd_menu_back, 0.8);
        }
        break;
}

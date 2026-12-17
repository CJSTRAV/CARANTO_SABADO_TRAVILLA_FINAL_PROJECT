/// @desc Title screen: glitching logo, Nolan and his reflection, main menu and settings.
global.scene = id;

quick = !global.title_from_intro;       // coming straight from boot / menus: shorter reveal
global.title_from_intro = false;
t = 0;
ph = 0;            // 0 reveal, 1 "press Z", 2 menu, 3 settings, 4 confirm new game, 5 leaving
T_hit = quick ? 0.25 : 0.8;
T_nolan = T_hit + (quick ? 0.35 : 1.0);
T_music = T_hit + (quick ? 0.15 : 0.9);
T_ready = T_hit + (quick ? 0.9 : 2.7);
hit_done = false;
music_on = false;

// logo glitch bursts
lg_t = 0;
lg_dur = 0.9;
lg_timer = random_range(3, 6);

// Nolan: idle loop is frames 0-11 at 6 fps; every so often the reflection wakes up (frames 12-23)
awk = false;
awk_pending = false;
awk_snd = false;
awk_t0 = 0;
awk_timer = random_range(7, 11);

// menu
var _latest = save_latest();
has_save = (_latest != -1);
save_info = has_save ? save_summary(_latest, save_read(_latest)) : "";
menu = [
    { id: "new", label: "NEW GAME" },
    { id: "continue", label: "CONTINUE" },
    { id: "settings", label: "SETTINGS" },
    { id: "intro", label: "REPLAY INTRO" },
    { id: "exit", label: "EXIT" }
];
sel = has_save ? 1 : 0;
menu_t = 0;
st_rows = ["master", "music", "sfx", "textspeed", "fullscreen", "scale_mode", "win_scale", "shake", "back"];
st_sel = 0;
cf_sel = 1;        // 0 = yes, 1 = no

nolan_frame = function() {
    if (awk) return 12 + clamp(floor((t - awk_t0) * 6), 0, 11);
    return floor(t * 6) mod 12;
};

// ---------------------------------------------------------------- actions
begin_new_game = function() {
    ph = 5;
    play_sfx(snd_menu_select, 1);
    play_sfx(snd_shard, 0.8);
    save_write(1, save_new_data());
    chapter_prepare(1, 1, "NOLAN");
    bgm_stop(1200);
    fx_flash(0.5);
    fx_glitch(0.6);
    transition_to(rm_chapter, "glitch", 1.0);
};

begin_continue = function() {
    var _slot = save_latest();
    var _d = save_read(_slot);
    if (!is_struct(_d)) {
        play_sfx(snd_menu_invalid, 0.8);
        has_save = false;
        return;
    }
    ph = 5;
    play_sfx(snd_menu_select, 1);
    play_sfx(snd_shard, 0.8);
    chapter_prepare(save_chapter(_d), _slot, save_field(_d, "name", "NOLAN"));
    bgm_stop(1200);
    fx_flash(0.4);
    fx_glitch(0.5);
    transition_to(rm_chapter, "glitch", 1.0);
};

menu_act = function(_id) {
    switch (_id) {
        case "new":
            if (has_save) {
                ph = 4;
                cf_sel = 1;
                play_sfx(snd_menu_select, 0.8);
            } else {
                begin_new_game();
            }
            break;
        case "continue":
            if (!has_save) play_sfx(snd_menu_invalid, 0.8);
            else begin_continue();
            break;
        case "settings":
            ph = 3;
            st_sel = 0;
            play_sfx(snd_menu_select, 0.8);
            break;
        case "intro":
            ph = 5;
            play_sfx(snd_menu_select, 0.8);
            bgm_stop(700);
            transition_to(rm_intro, "fade", 0.7);
            break;
        case "exit":
            cfg_save();
            game_end();
            break;
    }
};

// ---------------------------------------------------------------- settings
st_label = function(_id) {
    switch (_id) {
        case "master": return "MASTER VOLUME";
        case "music": return "MUSIC VOLUME";
        case "sfx": return "SFX VOLUME";
        case "textspeed": return "TEXT SPEED";
        case "fullscreen": return "FULLSCREEN";
        case "scale_mode": return "SCALING";
        case "win_scale": return "WINDOW SIZE";
        case "shake": return "SCREEN SHAKE";
    }
    return "BACK";
};

st_value = function(_id) {
    var _c = global.cfg;
    switch (_id) {
        case "textspeed": return text_speed_name(_c.textspeed);
        case "fullscreen": return _c.fullscreen ? "ON" : "OFF";
        case "scale_mode": return (_c.scale_mode == 0) ? "PIXEL-PERFECT" : "FIT WINDOW";
        case "win_scale": return string(_c.win_scale) + "X  (" + string(GW * _c.win_scale) + "x" + string(GH * _c.win_scale) + ")";
        case "shake": return _c.shake ? "ON" : "OFF";
    }
    return "";
};

st_change = function(_dir, _wrap) {
    var _c = global.cfg;
    switch (st_rows[st_sel]) {
        case "master":
            _c.master = clamp(round((_c.master + _dir * 0.1) * 10) / 10, 0, 1);
            cfg_apply_audio();
            play_sfx(snd_slider, 1, 0.8 + _c.master * 0.6);
            break;
        case "music":
            _c.music = clamp(round((_c.music + _dir * 0.1) * 10) / 10, 0, 1);
            cfg_apply_audio();
            play_sfx(snd_slider, 1, 0.8 + _c.music * 0.6);
            break;
        case "sfx":
            _c.sfx = clamp(round((_c.sfx + _dir * 0.1) * 10) / 10, 0, 1);
            cfg_apply_audio();
            play_sfx(snd_slider, 1, 0.8 + _c.sfx * 0.6);
            break;
        case "textspeed":
            _c.textspeed += _dir;
            if (_wrap) _c.textspeed = (_c.textspeed + 4) mod 4;
            _c.textspeed = clamp(_c.textspeed, 0, 3);
            play_sfx(snd_menu_move, 0.7);
            break;
        case "fullscreen":
            _c.fullscreen = !_c.fullscreen;
            cfg_apply_video();
            play_sfx(snd_menu_move, 0.7);
            break;
        case "scale_mode":
            _c.scale_mode = 1 - _c.scale_mode;
            play_sfx(snd_menu_move, 0.7);
            break;
        case "win_scale":
            _c.win_scale += _dir;
            if (_wrap && _c.win_scale > 4) _c.win_scale = 1;
            _c.win_scale = clamp(_c.win_scale, 1, 4);
            cfg_apply_video();
            play_sfx(snd_menu_move, 0.7);
            break;
        case "shake":
            _c.shake = !_c.shake;
            play_sfx(snd_menu_move, 0.7);
            break;
    }
};

settings_close = function() {
    cfg_save();
    ph = 2;
    play_sfx(snd_menu_back, 0.8);
};

settings_step = function() {
    var _inp = global.inp;
    var _n = array_length(st_rows);
    if (_inp.up) {
        st_sel = (st_sel + _n - 1) mod _n;
        play_sfx(snd_menu_move, 0.7);
    }
    if (_inp.down) {
        st_sel = (st_sel + 1) mod _n;
        play_sfx(snd_menu_move, 0.7);
    }
    if (st_rows[st_sel] != "back") {
        if (_inp.left) st_change(-1, false);
        if (_inp.right) st_change(1, false);
    }
    if (_inp.confirm) {
        if (st_rows[st_sel] == "back") settings_close();
        else st_change(1, true);
    }
    if (_inp.cancel) settings_close();
};

// ---------------------------------------------------------------- drawing
draw_logo = function(_a, _g) {
    if (_g > 0.05) {
        var _o = max(1, round(_g * 6));
        gpu_set_blendmode(bm_add);
        draw_sprite_ext(spr_logo_top_sil, 0, 70 - _o, 0, 2, 2, 0, make_colour_rgb(0, 255, 255), 0.5 * _a);
        draw_sprite_ext(spr_logo_top_sil, 0, 70 + _o, 0, 2, 2, 0, make_colour_rgb(255, 0, 90), 0.5 * _a);
        draw_sprite_ext(spr_logo_sub_sil, 0, 113 - _o, 72, 2, 2, 0, make_colour_rgb(0, 255, 255), 0.5 * _a);
        draw_sprite_ext(spr_logo_sub_sil, 0, 113 + _o, 72, 2, 2, 0, make_colour_rgb(255, 0, 90), 0.5 * _a);
        gpu_set_blendmode(bm_normal);
    }
    draw_sprite_glitched(spr_logo_top, 0, 70, 0, 2, _a, _g, 2, 6);
    draw_sprite_glitched(spr_logo_sub, 0, 113, 72, 2, _a, _g, 2, 6);
};

draw_menu = function() {
    var _e = ease_out(menu_t);
    var _x = 424 + (1 - _e) * 70;
    var _y = 152;
    for (var i = 0; i < array_length(menu); i++) {
        var _on = (i == sel) && (ph == 2);
        var _dis = (menu[i].id == "continue") && !has_save;
        var _col = _dis ? COL_DIM : (_on ? c_white : COL_TEXT);
        var _al = _e * (_dis ? 0.65 : (_on ? 1 : 0.8));
        if (_on) draw_sprite_ext(spr_shard, floor(t * 8) mod 6, _x - 40, _y + i * 36 - 2, 2, 2, 0, c_white, _e);
        draw_txt(_x + (_on ? 4 : 0), _y + i * 36 + 4, menu[i].label, global.f2, _col, _al);
    }
    if (has_save && ph == 2 && menu[sel].id == "continue") {
        draw_txt(GW - 24, _y + (array_length(menu) - 1) * 36 + 26, save_info, global.f1, COL_DIM, _e, fa_right, 1);
    }
};

draw_settings = function() {
    var _c = global.cfg;
    draw_box(104, 40, 432, 282);
    draw_txt(320, 52, "SETTINGS", global.f2, COL_ACCENT, 1, fa_center);
    for (var i = 0; i < array_length(st_rows); i++) {
        var _id = st_rows[i];
        var _ry = 88 + i * 22;
        var _on = (i == st_sel);
        var _col = _on ? c_white : COL_TEXT;
        if (_on) draw_sprite_ext(spr_shard, floor(t * 8) mod 6, 110, _ry + 1, 1, 1, 0, c_white, 1);
        draw_txt(130, _ry, st_label(_id), global.f2, _col, _on ? 1 : 0.85);
        if (_id == "master" || _id == "music" || _id == "sfx") {
            var _v = _c[$ _id];
            for (var b = 0; b < 10; b++) {
                draw_set_colour((b < round(_v * 10)) ? (_on ? COL_CYAN : COL_TEXT) : COL_BORDER);
                draw_rectangle(330 + b * 12, _ry + 3, 330 + b * 12 + 8, _ry + 14, false);
            }
            draw_set_colour(c_white);
            draw_txt(516, _ry, string(round(_v * 100)), global.f2, _col, _on ? 1 : 0.85, fa_right);
        } else if (_id != "back") {
            var _s = st_value(_id);
            if (_on) _s = "< " + _s + " >";
            draw_txt(516, _ry, _s, global.f2, _on ? COL_CYAN : COL_TEXT, _on ? 1 : 0.85, fa_right);
        }
    }
    draw_txt(320, 304, "LEFT/RIGHT CHANGE   Z SELECT   X BACK", global.f1, COL_DIM, 1, fa_center, 1);
};

draw_confirm = function() {
    draw_box(160, 130, 320, 100);
    draw_txt(320, 146, "START A NEW GAME?", global.f2, c_white, 1, fa_center);
    draw_txt(320, 172, "THIS REPLACES YOUR SAVE FILE.", global.f1, COL_DIM, 1, fa_center, 1);
    draw_txt(260, 198, "YES", global.f2, (cf_sel == 0) ? COL_CYAN : COL_TEXT, 1, fa_center);
    draw_txt(380, 198, "NO", global.f2, (cf_sel == 1) ? COL_CYAN : COL_TEXT, 1, fa_center);
    draw_sprite_ext(spr_shard, floor(t * 8) mod 6, (cf_sel == 0) ? 210 : 340, 196, 1, 1, 0, c_white, 1);
};

draw_scene = function() {
    var _ba = clamp((t - T_hit + 0.1) / 0.6, 0, 1);
    var _na = clamp((t - T_nolan) / 1.2, 0, 1);
    if (_ba > 0) {
        draw_sprite_ext(spr_title_bg, floor(t * 6) mod 8, 0, 0, 2, 2, 0, c_white, _ba);
        if (_na > 0) draw_sprite_ext(spr_title_nolan, nolan_frame(), 240, 120, 2, 2, 0, c_white, _na);
        draw_sprite_ext(spr_battery, floor(t * 1.4) mod 4, GW - 70, 10, 2, 2, 0, c_white, _ba * 0.9);
    }
    if (hit_done) {
        var _g = clamp(lg_t / lg_dur, 0, 1);
        var _la = ((t - T_hit) < 0.5 && irandom(3) == 0) ? 0.35 : 1;
        draw_logo(_la, _g);
    }
    if (ph == 3 || ph == 4) {
        draw_set_alpha(0.55);
        draw_set_colour(c_black);
        draw_rectangle(0, 0, GW, GH, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
    }
    if (ph == 1) {
        draw_txt(GW / 2, 334, "[ PRESS Z OR ENTER ]", global.f2, COL_TEXT, 0.55 + 0.45 * sin(t * 4), fa_center);
    }
    if (ph == 2 || ph == 4 || ph == 5) draw_menu();
    if (ph == 3) draw_settings();
    if (ph == 4) draw_confirm();
    if (ph >= 2) {
        draw_txt(8, GH - 14, "Z SELECT   X BACK   F4 FULLSCREEN", global.f1, COL_DIM, 0.8, fa_left, 1);
        draw_txt(GW - 8, GH - 14, E4_VERSION, global.f1, COL_DIM, 0.8, fa_right, 1);
    }
};

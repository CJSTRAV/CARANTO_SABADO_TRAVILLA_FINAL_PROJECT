/// @desc Chapter title card: "CHAPTER N" over the chapter's name, revealed with a short glitch, then on into the chapter.
global.scene = id;

t = 0;
ch_n = global.chapter.n;
ch_label = "CHAPTER " + string(ch_n);
ch_name = global.chapter.name;
ch_file = global.chapter.file;
name_len = string_length(ch_name);
name_w = name_len * 24;            // the 4x font is 24 px per character

T_label = 0.9;                     // "CHAPTER N" fades in
T_line = 1.5;                      // the divider draws out from the centre
T_name = 2.1;                      // the name is typed out
name_cps = clamp(text_cps() * 0.25, 6, 9999);   // follows the text speed setting
name_chars = 0;
label_cued = false;
revealed = false;
glow = 0;                          // colour-split strength: peaks at the reveal, then fades
hold_t = 0;
leaving = false;

bgm_play(mus_intro_night, 2500, 0.4, true);
play_sfx_loop(snd_wind, 0.3, 2000);

leave = function() {
    if (leaving) return;
    leaving = true;
    bgm_stop(900);
    stop_sfx_loop(800);
    chapter_enter(ch_n);
};

draw_scene = function() {
    var _cx = GW / 2;

    // faint interference lines drifting down the screen
    draw_set_colour(COL_BORDER);
    draw_set_alpha(0.10);
    for (var i = 0; i < 3; i++) {
        var _ly = (floor(t * 30) * 37 + i * 119) mod GH;
        draw_rectangle(0, _ly, GW, _ly + 1, false);
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);

    // chapter label
    var _la = clamp((t - T_label) / 0.7, 0, 1);
    if (_la > 0) draw_txt(_cx, 120, ch_label, global.f2, COL_ACCENT, _la, fa_center);

    // divider
    var _hw = floor(ease_out((t - T_line) / 0.8) * 150);
    if (_hw > 0) {
        draw_set_colour(COL_BORDER);
        draw_rectangle(_cx - _hw, 152, _cx + _hw - 1, 153, false);
        draw_set_colour(c_white);
    }

    // chapter name: typed left to right from a fixed start, so it never drifts sideways
    var _x0 = _cx - name_w / 2;
    var _shown = floor(name_chars);
    if (_shown > 0) {
        var _s = string_copy(ch_name, 1, _shown);
        if (glow > 0.05) {
            var _o = max(1, round(glow * 6));
            gpu_set_blendmode(bm_add);
            draw_txt(_x0 - _o, 168, _s, global.f4, make_colour_rgb(0, 255, 255), 0.5 * glow, fa_left, 0);
            draw_txt(_x0 + _o, 168, _s, global.f4, make_colour_rgb(255, 0, 90), 0.5 * glow, fa_left, 0);
            gpu_set_blendmode(bm_normal);
        }
        draw_txt(_x0, 168, _s, global.f4, c_white, 1, fa_left, 4);
    }

    // blinking cursor at the end of the text
    if (t >= T_name && !leaving && (floor(t * 2.5) mod 2) == 0) {
        draw_txt(_x0 + _shown * 24, 168, "_", global.f4, COL_ACCENT, 1, fa_left, 4);
    }

    // which save file this is
    if (revealed && ch_file != "") {
        draw_txt(_cx, 222, ch_file, global.f1, COL_DIM, clamp(hold_t / 0.8, 0, 1), fa_center, 1);
    }
};

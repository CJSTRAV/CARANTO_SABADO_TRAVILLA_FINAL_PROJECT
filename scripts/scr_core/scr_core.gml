/// @desc Constants and small helpers shared by every scene. ERROR 404: SELF NOT FOUND.

#macro GW 640
#macro GH 360
#macro E4_VERSION "VERSION 1.0"
#macro FONT2_W 12
#macro COL_BG make_colour_rgb(6, 4, 12)
#macro COL_TEXT make_colour_rgb(224, 216, 250)
#macro COL_DIM make_colour_rgb(104, 92, 146)
#macro COL_ACCENT make_colour_rgb(255, 128, 196)
#macro COL_CYAN make_colour_rgb(116, 214, 255)
#macro COL_SHADOW make_colour_rgb(10, 5, 24)
#macro COL_BORDER make_colour_rgb(78, 62, 124)

function ease_out(_t) {
    _t = clamp(_t, 0, 1);
    return 1 - power(1 - _t, 3);
}

function ease_inout(_t) {
    _t = clamp(_t, 0, 1);
    return _t * _t * (3 - 2 * _t);
}

/// @desc Split a string on newline characters into an array of lines.
function str_lines(_s) {
    var _out = [];
    var _p = string_pos("\n", _s);
    while (_p > 0) {
        array_push(_out, string_copy(_s, 1, _p - 1));
        _s = string_delete(_s, 1, _p);
        _p = string_pos("\n", _s);
    }
    array_push(_out, _s);
    return _out;
}

/// @desc Build the three bitmap fonts (original 5x7 pixel font at 1x, 2x and 4x).
function fonts_init() {
    var _map = "";
    for (var i = 32; i <= 126; i++) _map += chr(i);
    global.f1 = font_add_sprite_ext(spr_font_1, _map, false, 0);
    global.f2 = font_add_sprite_ext(spr_font_2, _map, false, 0);
    global.f4 = font_add_sprite_ext(spr_font_4, _map, false, 0);
}

/// @desc Draw text with a hard drop shadow. All draw state is restored afterwards.
function draw_txt(_x, _y, _s, _font, _col = c_white, _alpha = 1, _ha = fa_left, _shadow = 2) {
    draw_set_font(_font);
    draw_set_halign(_ha);
    draw_set_valign(fa_top);
    if (_shadow > 0) {
        draw_set_colour(COL_SHADOW);
        draw_set_alpha(_alpha);
        draw_text(_x + _shadow, _y + _shadow, _s);
    }
    draw_set_colour(_col);
    draw_set_alpha(_alpha);
    draw_text(_x, _y, _s);
    draw_set_alpha(1);
    draw_set_colour(c_white);
    draw_set_halign(fa_left);
}

/// @desc Dark translucent panel with a two-pixel border.
function draw_box(_x, _y, _w, _h, _alpha = 1) {
    draw_set_alpha(0.9 * _alpha);
    draw_set_colour(make_colour_rgb(10, 6, 24));
    draw_rectangle(_x, _y, _x + _w - 1, _y + _h - 1, false);
    draw_set_alpha(_alpha);
    draw_set_colour(COL_BORDER);
    draw_rectangle(_x, _y, _x + _w - 1, _y + _h - 1, true);
    draw_rectangle(_x + 1, _y + 1, _x + _w - 2, _y + _h - 2, true);
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

/// @desc Draw a sprite in horizontal slices with random sideways jitter (glitch). _g is 0..1.
function draw_sprite_glitched(_spr, _frame, _x, _y, _scale, _alpha, _g, _min_h = 2, _max_h = 6) {
    var _w = sprite_get_width(_spr);
    var _h = sprite_get_height(_spr);
    if (_g < 0.03) {
        draw_sprite_ext(_spr, _frame, _x, _y, _scale, _scale, 0, c_white, _alpha);
        return;
    }
    var _sy = 0;
    while (_sy < _h) {
        var _sh = min(irandom_range(_min_h, _max_h), _h - _sy);
        var _dx = (random(1) < _g * 0.65) ? round(random_range(-1, 1) * _g * 8) * _scale : 0;
        draw_sprite_part_ext(_spr, _frame, 0, _sy, _w, _sh, _x + _dx, _y + _sy * _scale, _scale, _scale, c_white, _alpha);
        _sy += _sh;
    }
}

// ----------------------------------------------------------------------------------------------
// Screen effects: shake, white flash and glitch strength. Decayed once per frame by obj_game.

function fx_init() {
    global.fx = { shake: 0, shake_t: 0, shake_d: 0.01, flash: 0, glitch: 0, sx: 0, sy: 0 };
}

function fx_shake(_amp, _dur) {
    if (!global.cfg.shake) return;
    global.fx.shake = max(global.fx.shake, _amp);
    global.fx.shake_t = _dur;
    global.fx.shake_d = max(_dur, 0.01);
}

function fx_flash(_a) { global.fx.flash = max(global.fx.flash, _a); }

function fx_glitch(_g) { global.fx.glitch = max(global.fx.glitch, _g); }

function fx_step(_dt) {
    var _f = global.fx;
    if (_f.shake_t > 0) {
        _f.shake_t -= _dt;
        var _k = max(0, _f.shake_t / _f.shake_d);
        _f.sx = round(random_range(-1, 1) * _f.shake * _k);
        _f.sy = round(random_range(-1, 1) * _f.shake * _k);
    } else {
        _f.sx = 0;
        _f.sy = 0;
        _f.shake = 0;
    }
    _f.flash = max(0, _f.flash - _dt * 1.6);
    _f.glitch = max(0, _f.glitch - _dt * 2.5);
}

// ----------------------------------------------------------------------------------------------
// Chapters: title card data, and the single place that decides what follows a chapter's title card.

/// @desc The display name of a chapter (shown on its title card).
function chapter_name(_n) {
    var _names = ["THE HAT"];
    return _names[clamp(_n, 1, array_length(_names)) - 1];
}

/// @desc Set up the chapter title card for the next room. _slot and _who describe the save file shown on the card.
function chapter_prepare(_n, _slot, _who) {
    var _c = max(1, floor(_n));
    global.chapter = { n: _c, name: chapter_name(_c), file: "FILE " + string(_slot) + " - " + string(_who), slot: _slot };
}

/// @desc Called when a chapter's title card is done. Add each chapter's first scene here, for example
/// transition_to(rm_ch1_start, "fade", 0.9); return; A chapter with no scene yet fades back to the title menu.
function chapter_enter(_n) {
    global.title_from_intro = false;
    if (_n == 1) {
        ch1_enter(global.chapter.slot);      // scr_ch1_state: loads the file and goes to its room
        return;
    }
    transition_to(rm_title, "fade", 0.9);
}

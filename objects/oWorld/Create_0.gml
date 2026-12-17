/// @desc Runs a Chapter 1 room: camera, talking, the pause menu and drawing. One in every walkable room.
global.scene = id;
global.cam_x = 0;
global.cam_y = 0;
global.scene_t = 0;
dlg_init();

t = 0;
bg_spr = layer_background_get_sprite(layer_background_get_id(layer_get_id("Background")));
bg_fps = (sprite_get_number(bg_spr) > 1) ? 5 : 0;

target = noone;            // what Nolan is facing
up_free = false;           // doors wait until the player lets go of UP after arriving
title_t = 0;               // room name banner
title = "";
glitch_t = random_range(5, 9);
dark = 0;                  // 0..1, black over the room (used by the story)
dark_to = 0;
stinger = 0;               // the window at the end of the chapter

cam_set = false;           // becomes true once the camera has been placed
cam_fx = 0;                // smooth camera position
cam_fy = 0;
cam_free = false;          // true while a scene points the camera somewhere (t_cam)
cam_tx = 0;
cam_ty = 0;

goal = "";                 // the TO DO note in the corner
goal_t = 0;
stamp = undefined;         // a signature sliding in
got = undefined;           // an item just picked up
saved_t = 0;               // "saved" mark
want_save = false;         // save as soon as nobody is talking
dust = [];                 // puffs behind a running Nolan

menu_on = false;
menu_page = 0;             // 0 main, 1 items, 2 clearance form, 3 settings
menu_sel = 0;
menu_msg = "";
menu_rows = ["ITEMS", "CLEARANCE", "SETTINGS", "RESUME", "QUIT TO TITLE"];
set_rows = ["MASTER", "MUSIC", "SFX", "TEXT SPEED", "BACK"];

started = false;

/// @desc Keep Nolan in the middle of the screen without showing past the edges of the room.
cam_step = function() {
    if (!instance_exists(oNolan)) return;
    var _x = cam_free ? cam_tx : oNolan.x;
    var _y = cam_free ? cam_ty : oNolan.y;
    // a room smaller than the screen sits in the middle of it
    _x = (room_width < VIEW_W) ? (room_width - VIEW_W) / 2 : clamp(_x - VIEW_W / 2, 0, room_width - VIEW_W);
    _y = (room_height < VIEW_H) ? (room_height - VIEW_H) / 2 : clamp(_y - VIEW_H / 2, 0, room_height - VIEW_H);
    if (!cam_set) {
        cam_set = true;
        cam_fx = _x;
        cam_fy = _y;
    }
    var _k = cam_free ? 0.045 : 0.14;
    cam_fx += (_x - cam_fx) * _k;
    cam_fy += (_y - cam_fy) * _k;
    if (abs(_x - cam_fx) < 0.25) cam_fx = _x;
    if (abs(_y - cam_fy) < 0.25) cam_fy = _y;
    global.cam_x = round(cam_fx * 2) / 2;      // whole screen pixels, so nothing shimmers
    global.cam_y = round(cam_fy * 2) / 2;
};

// ---------------------------------------------------------------- pause menu
menu_open = function() {
    menu_on = true;
    menu_page = 0;
    menu_sel = 0;
    menu_msg = "";
    play_sfx(snd_menu_select, 0.6);
};

menu_close = function() {
    menu_on = false;
    play_sfx(snd_menu_back, 0.6);
};

menu_step = function() {
    var _inp = global.inp;
    var _back = _inp.cancel || _inp.menu;
    var _n = array_length(menu_rows);
    if (menu_page == 1) _n = array_length(global.g.items);
    if (menu_page == 2) _n = 0;
    if (menu_page == 3) _n = array_length(set_rows);

    if (_n > 0) {
        if (_inp.up) { menu_sel = (menu_sel + _n - 1) mod _n; menu_msg = ""; play_sfx(snd_menu_move, 0.6); }
        if (_inp.down) { menu_sel = (menu_sel + 1) mod _n; menu_msg = ""; play_sfx(snd_menu_move, 0.6); }
    }
    if (menu_page == 3) {
        if (_inp.left) menu_set(-1);
        if (_inp.right) menu_set(1);
    }
    if (_back) {
        if (menu_page == 0) {
            menu_close();
        } else {
            if (menu_page == 3) cfg_save();
            menu_sel = menu_page - 1;
            menu_page = 0;
            play_sfx(snd_menu_back, 0.6);
        }
        return;
    }
    if (!_inp.confirm) return;
    switch (menu_page) {
        case 0:
            if (menu_sel <= 2) {
                menu_page = menu_sel + 1;
                menu_sel = 0;
                play_sfx(snd_menu_select, 0.6);
            } else if (menu_sel == 3) {
                menu_close();
            } else {
                play_sfx(snd_menu_select, 0.6);
                bgm_stop(700);
                stop_sfx_loop(500);
                transition_to(rm_title, "fade", 0.6);
            }
            break;
        case 1:
            if (_n > 0) {
                menu_msg = item_use(menu_sel);
                menu_sel = clamp(menu_sel, 0, max(0, array_length(global.g.items) - 1));
            }
            break;
        case 3:
            if (menu_sel == 4) {
                cfg_save();
                menu_sel = 2;
                menu_page = 0;
                play_sfx(snd_menu_back, 0.6);
            } else {
                menu_set(1);
            }
            break;
    }
};

menu_set = function(_dir) {
    var _c = global.cfg;
    switch (menu_sel) {
        case 0: _c.master = clamp(round((_c.master + _dir * 0.1) * 10) / 10, 0, 1); break;
        case 1: _c.music = clamp(round((_c.music + _dir * 0.1) * 10) / 10, 0, 1); break;
        case 2: _c.sfx = clamp(round((_c.sfx + _dir * 0.1) * 10) / 10, 0, 1); break;
        case 3: _c.textspeed = clamp(_c.textspeed + _dir, 0, 3); break;
    }
    cfg_apply_audio();
    play_sfx(snd_slider, 1);
};

/// @desc The TO DO note, signatures, pickups and the save mark.
draw_notes = function() {
    if (goal_t > 0 && goal != "" && !dlg_busy() && !menu_on && !instance_exists(oBattle)) {
        var _l = txt_wrap(goal, 27);
        var _a = clamp(min(goal_t, 5 - goal_t) * 4, 0, 1);
        var _h = array_length(_l) * 19 + 30;
        var _x = GW - 352 + round((1 - _a) * 30);
        var _y = (instance_exists(oNolan) && wy(oNolan.y) > 220) ? 14 : (GH - 14 - _h);      // never on top of Nolan
        draw_box(_x, _y, 340, _h, _a);
        draw_txt(_x + 12, _y + 8, "TO DO", global.f1, COL_ACCENT, _a, fa_left, 1);
        for (var i = 0; i < array_length(_l); i++) draw_txt(_x + 12, _y + 21 + i * 19, _l[i], global.f2, c_white, _a);
    }
    if (stamp != undefined) {
        var _k = ease_out(min(stamp.t * 4, (2.6 - stamp.t) * 4));
        var _sx = GW - 236 * _k;
        draw_set_colour(make_colour_rgb(246, 240, 226));
        draw_rectangle(_sx, 34, _sx + 219, 97, false);
        draw_set_colour(make_colour_rgb(150, 42, 54));
        draw_rectangle(_sx, 34, _sx + 219, 97, true);
        draw_rectangle(_sx + 10, 76, _sx + 208, 76, false);
        draw_txt(_sx + 10, 42, "CLEARANCE " + string(stamp.n) + "/3", global.f1, make_colour_rgb(120, 96, 110), 1, fa_left, 0);
        var _shown = floor(clamp((stamp.t - 0.35) / 0.5, 0, 1) * string_length(stamp.name));      // written letter by letter
        draw_txt(_sx + 12, 56, string_copy(stamp.name, 1, min(_shown, 16)), global.f2, make_colour_rgb(40, 60, 130), 1, fa_left, 0);
        if (stamp.t > 0.95) draw_txt(_sx + 208, 82, "SIGNED", global.f1, make_colour_rgb(200, 50, 64), 1, fa_right, 0);
    }
    if (got != undefined) {
        var _gk = ease_out(min(got.t * 4, (2.4 - got.t) * 4));
        var _gw = string_length(got.name) * 12 + 46;
        var _gx = -_gw + (_gw + 16) * _gk;
        draw_box(_gx, 34, _gw, 30);
        draw_sprite_ext(sItems, got.img, _gx + 8, 41, 1, 1, 0, c_white, 1);
        draw_txt(_gx + 32, 40, got.name, global.f2, c_white);
    }
    if (saved_t > 0) draw_txt(GW - 14, 10, "SAVED", global.f1, COL_CYAN, clamp(saved_t * 2, 0, 1), fa_right, 1);
};

menu_draw = function() {
    draw_set_alpha(0.6);
    draw_set_colour(c_black);
    draw_rectangle(0, 0, GW, GH, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
    draw_box(40, 40, 212, 280);
    draw_txt(60, 56, "NOLAN", global.f2, c_white);
    draw_hp(60, 80, global.g.hp, HP_MAX, t);
    for (var i = 0; i < array_length(menu_rows); i++) {
        var _on = (menu_page == 0) ? (i == menu_sel) : (i == menu_page - 1);
        if (_on) draw_sprite_ext(spr_shard, floor(t * 8) mod 6, 54, 129 + i * 32, 1, 1, 0, c_white, 1);
        draw_txt(76, 128 + i * 32, menu_rows[i], global.f2, _on ? c_white : COL_TEXT, _on ? 1 : 0.75);
    }
    draw_txt(60, 298, "Z SELECT   X BACK", global.f1, COL_DIM, 1, fa_left, 1);
    if (menu_page == 0) {
        var _g = txt_wrap(ch1_goal(), 25);
        draw_box(264, 40, 336, array_length(_g) * 20 + 50);
        draw_txt(284, 54, "TO DO", global.f2, COL_ACCENT);
        for (var i = 0; i < array_length(_g); i++) draw_txt(284, 78 + i * 20, _g[i], global.f2, c_white);
        var _m = floor(global.g.playtime / 60);
        draw_txt(284, 298, "TIME " + string(_m) + " MIN", global.f1, COL_DIM, 1, fa_left, 1);
    }
    if (menu_page == 1) {
        draw_box(264, 40, 336, 280);
        var _it = global.g.items;
        if (array_length(_it) == 0) draw_txt(284, 60, "Nothing. Pockets full\nof receipts.", global.f2, COL_DIM);
        for (var i = 0; i < array_length(_it); i++) {
            var _in = item_info(_it[i]);
            var _on = (i == menu_sel);
            draw_sprite_ext(sItems, _in.img, 278, 50 + i * 26, 1, 1, 0, c_white, 1);
            draw_txt(304, 50 + i * 26, _in.name, global.f2, _on ? c_white : COL_TEXT, _on ? 1 : 0.7);
            if (_on) draw_txt(586, 50 + i * 26, "<", global.f2, COL_ACCENT, 1, fa_right);
        }
        var _d = menu_msg;
        if (_d == "" && array_length(_it) > 0) _d = item_info(_it[clamp(menu_sel, 0, array_length(_it) - 1)]).desc;
        var _l = txt_wrap(_d, 25);
        for (var i = 0; i < array_length(_l); i++) draw_txt(280, 310 - (array_length(_l) - i) * 19, _l[i], global.f2, (menu_msg != "") ? COL_CYAN : COL_DIM);
    }
    if (menu_page == 2) {
        draw_box(264, 40, 336, 280);
        draw_txt(432, 54, "CLEARANCE FORM", global.f2, COL_ACCENT, 1, fa_center);
        if (fl("form") == "") {
            draw_txt(284, 92, "You don't have one yet.\nThere's a blank on the\nteacher's desk.", global.f2, COL_TEXT);
        } else {
            var _k = ["sig_maya", "sig_adrian", "sig_lucas", "sig_elena"];
            var _w = ["CS 101", "LAB", "ORG ROOM", "ORG ROOM"];
            for (var i = 0; i < 4; i++) {
                var _s = fl(_k[i]);
                draw_txt(284, 90 + i * 42, (_s != "") ? _s : "______________", global.f2, (_s != "") ? COL_CYAN : COL_DIM);
                draw_txt(284, 110 + i * 42, _w[i], global.f1, COL_DIM, 1, fa_left, 1);
            }
            draw_txt(432, 280, string(sig_count()) + " SIGNED, 3 NEEDED", global.f2, (sig_count() >= 3) ? COL_CYAN : COL_TEXT, 1, fa_center);
        }
    }
    if (menu_page == 3) {
        var _c = global.cfg;
        var _v = [string(round(_c.master * 100)), string(round(_c.music * 100)), string(round(_c.sfx * 100)), text_speed_name(_c.textspeed), ""];
        draw_box(264, 40, 336, 280);
        draw_txt(432, 54, "SETTINGS", global.f2, COL_ACCENT, 1, fa_center);
        for (var i = 0; i < array_length(set_rows); i++) {
            var _on = (i == menu_sel);
            draw_txt(284, 96 + i * 34, set_rows[i], global.f2, _on ? c_white : COL_TEXT, _on ? 1 : 0.7);
            draw_txt(584, 96 + i * 34, (_on && i < 4) ? ("< " + _v[i] + " >") : _v[i], global.f2, _on ? COL_CYAN : COL_TEXT, 1, fa_right);
        }
    }
};

// ---------------------------------------------------------------- drawing
draw_scene = function() {
    draw_sprite_ext(bg_spr, (bg_fps > 0) ? (floor(t * bg_fps) mod sprite_get_number(bg_spr)) : 0, wx(0), wy(0), 2, 2, 0, c_white, 1);
    ch1_draw_back(t);
    with (oFragment) draw_glow(wx(x), wy(y), 46 + sin(other.t * 2.4) * 6, COL_CYAN, 0.3);
    world_draw_actors();
    ch1_draw_front(t);

    // running dust
    for (var i = 0; i < array_length(dust); i++) {
        var _d = dust[i];
        draw_set_alpha(0.5 * (1 - _d.t / 0.4));
        draw_rectangle(wx(_d.x) - 4 - _d.t * 14, wy(_d.y - _d.t * 8), wx(_d.x) - 1 - _d.t * 14, wy(_d.y - _d.t * 8) + 3, false);
        draw_rectangle(wx(_d.x) + 2 + _d.t * 14, wy(_d.y - _d.t * 6), wx(_d.x) + 5 + _d.t * 14, wy(_d.y - _d.t * 6) + 3, false);
    }
    draw_set_alpha(1);

    if (!world_busy()) {
        ch1_draw_markers(t);
        // what Z will do here
        if (target != noone && instance_exists(target)) {
            var _verb = "LOOK";
            if (target.object_index == oDoor) _verb = (target.dface == 0) ? "LEAVE" : "ENTER";
            else if (target.object_index == oFragment) _verb = "REST";
            else if (target.object_index != oInteract) _verb = "TALK";
            var _pw = string_length(_verb) * 6 + 27;
            var _px = clamp(wx(oNolan.x) - _pw / 2, 6, GW - _pw - 6);
            var _py = max(6, wy(oNolan.y) - 58 + round(sin(t * 5) * 2));
            draw_box(_px, _py, _pw, 17);
            draw_set_colour(COL_ACCENT);
            draw_rectangle(_px + 4, _py + 4, _px + 12, _py + 12, false);
            draw_set_colour(c_white);
            draw_txt(_px + 6, _py + 5, "Z", global.f1, c_white, 1, fa_left, 0);
            draw_txt(_px + 18, _py + 5, _verb, global.f1, c_white, 1, fa_left, 0);
        }
    }
    draw_notes();
    if (title_t > 0 && title != "" && !dlg_busy() && !instance_exists(oBattle)) {
        var _a = clamp(min(title_t, 2.6 - title_t) * 2.5, 0, 1);
        var _tw = string_length(title) * 12 + 24;
        draw_box(20, 308, _tw, 34, _a);
        draw_txt(32, 315, title, global.f2, c_white, _a);
        draw_set_alpha(_a);
        draw_set_colour(COL_ACCENT);
        draw_rectangle(32, 335, 32 + (_tw - 25) * ease_out((2.6 - title_t) * 1.6), 336, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
    }
    if (dark > 0.01) {
        draw_set_alpha(dark);
        draw_set_colour(c_black);
        draw_rectangle(0, 0, GW, GH, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
    }
    if (stinger > 0) ch1_draw_stinger(stinger, t);
    dlg_draw(t);
    if (menu_on) menu_draw();
};

cam_step();
ch1_room_setup();

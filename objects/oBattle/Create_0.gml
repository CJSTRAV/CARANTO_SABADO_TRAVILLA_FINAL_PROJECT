/// @desc One battle. Nolan stands on the left, the enemy on the right, and they face each other.
/// Order: intro -> msg / menu (player) -> fight, act, item or mercy -> resolve -> pre (enemy talks) -> open -> dodge -> post.
global.bt = id;
world_scene = instance_exists(oWorld) ? oWorld.id : noone;
foe = global.battle_req.who;                  // who steps up from the room
on_end = global.battle_req.fn;
enemy_key = global.battle_req.enemy;
start_items = [];                             // given back on TRY AGAIN
array_copy(start_items, 0, global.g.items, 0, array_length(global.g.items));
losses = 0;
t = 0;
cmd = ["FIGHT", "ACT", "ITEM", "MERCY"];

// both fighters leap out of the room into their places, so hide them there and remember where they stood
from_nx = wx(oNolan.x);
from_ny = wy(oNolan.y + 16);
from_ex = GW + 60;
from_ey = BT_GY;
oNolan.shown = false;
foe_spr = -1;
foe_img = 0;
if (instance_exists(foe)) {
    from_ex = wx(foe.x);
    from_ey = wy(foe.y + 16);
    foe_spr = foe.sprite_index;
    foe_img = foe.image_index;
    foe.shown = false;
}
global.scene = id;

/// @desc Set everything up for a fresh start (also used by TRY AGAIN).
reset = function() {
    en = enemy_new(enemy_key);
    st = "intro";
    st_t = 0;
    ending = "";
    end_t = 0;
    landed = (losses > 0);                    // no leap on a retry
    cover = landed ? 1 : 0;                   // how much of the room the battle backdrop hides
    // the heart and its arena
    acx = 320; acy = 136;
    aw = 0; ah = 0;
    ax0 = 320; ax1 = 320; ay0 = 136; ay1 = 136;
    sx = 320; sy = 136;
    inv = 0;
    hits = 0;
    guard = false;
    nolan_hurt = 0;
    nolan_act = 0;                            // counts down while he talks or uses an item
    nolan_item = false;
    stop_t = 0;                               // hit-stop: everything holds for a moment on impact
    buls = [];
    pops = [];
    sparks = [];
    atk = undefined;
    todo_t = 1;
    // menus
    sel = 0;
    sub = 0;
    opts = [];
    // text
    ty = typer_new("", 47);
    who = "";
    bubble = false;
    queue = [];
    after = "";
    tip = (losses == 0);
    // FIGHT
    bar = 0;
    bar_on = false;
    bar_hit = -1;
    bar_dmg = 0;
    bar_done = true;
    slashed = true;
    shards = [];                              // what's left of the heart
    slash_t = 0;
    slash_x = BT_EX;
    slash_y = 130;
    show_hp = en.hp;
    show_cert = en.cert;
    // friends
    used_lucas = false;
    lucas_line = false;
    react = "";
    if (enemy_key == "randy") {
        if (losses > 0) bgm_stop(100);
        boss_music((losses > 0) ? BOSS_MAIN : 0);
    } else {
        bgm_play(mus_backrow, 300, 0.85);
    }
};

go = function(_st) {
    st = _st;
    st_t = 0;
};

/// @desc Show lines one at a time, then go to a state. A line is text, or [speaker, text].
talk = function(_lines, _next) {
    queue = [];
    array_copy(queue, 0, _lines, 0, array_length(_lines));
    after = _next;
    go("msg");
    talk_next();
};

talk_next = function() {
    if (array_length(queue) == 0) {
        bubble = false;
        go(after);
        return;
    }
    var _l = queue[0];
    array_delete(queue, 0, 1);
    if (is_array(_l)) set_text(_l[0], _l[1]);
    else set_text("", _l);
};

/// @desc The enemy speaks in a bubble beside them. Everything else goes in the box at the bottom.
set_text = function(_who, _text) {
    who = _who;
    var _w = who_info(_who);
    bubble = (_who == "RANDY" || _who == "RANDY_BARE" || _who == "HAT" || _who == "SHADOW");
    if (bubble) ty = typer_new(_text, (_who == "HAT") ? 20 : 22, _w.pitch);
    else ty = typer_new(((_who != "") ? (_w.name + ": ") : "") + _text, 47, _w.pitch);
};

/// @desc A burst of little squares of light.
spark_burst = function(_x, _y, _n, _col) {
    for (var i = 0; i < _n; i++) {
        var _d = random(360);
        var _s = random_range(60, 230);
        array_push(sparks, { x: _x, y: _y, vx: lengthdir_x(_s, _d), vy: lengthdir_y(_s, _d) - 40, t: 0, life: random_range(0.35, 0.75), col: _col, s: choose(1, 2, 3) });
    }
};

// ---------------------------------------------------------------- the player's turn
turn_begin = function() {
    guard = false;
    sel = clamp(sel, 0, 3);
    set_text("", enemy_flavor());
    go("menu");
};

menu_step = function() {
    var _inp = global.inp;
    if (_inp.left) { sel = (sel + 3) mod 4; play_sfx(snd_menu_move, 0.6); }
    if (_inp.right) { sel = (sel + 1) mod 4; play_sfx(snd_menu_move, 0.6); }
    if (!_inp.confirm) return;
    play_sfx(snd_menu_select, 0.6);
    sub = 0;
    switch (sel) {
        case 0:
            bar = 0;
            bar_on = true;
            bar_hit = -1;
            go("fight");
            break;
        case 1:
            opts = enemy_acts();
            go("act");
            break;
        case 2:
            if (array_length(global.g.items) == 0) {
                play_sfx(snd_menu_invalid, 0.6);
                set_text("", "Your bag is empty, except for receipts.");
            } else {
                go("item");
            }
            break;
        case 3:
            nolan_act = 0.8;
            nolan_item = false;
            if (en.cert <= 0) win("spared");
            else talk(enemy_mercy_early(), "resolve");
            break;
    }
};

/// @desc Move through a two-column list. Returns true when something was picked.
list_step = function(_n) {
    var _inp = global.inp;
    var _old = sub;
    if (_inp.left && (sub mod 2) == 1) sub--;
    if (_inp.right && (sub mod 2) == 0 && sub + 1 < _n) sub++;
    if (_inp.up && sub >= 2) sub -= 2;
    if (_inp.down && sub + 2 < _n) sub += 2;
    if (_old != sub) play_sfx(snd_menu_move, 0.6);
    if (_inp.cancel) {
        play_sfx(snd_menu_back, 0.6);
        set_text("", enemy_flavor());
        go("menu");
        return false;
    }
    return _inp.confirm;
};

act_step = function() {
    if (!list_step(array_length(opts))) return;
    play_sfx(snd_menu_select, 0.6);
    nolan_act = 1.2;
    nolan_item = false;
    talk(enemy_act(opts[sub]), "resolve");
};

item_step = function() {
    if (!list_step(array_length(global.g.items))) return;
    var _id = global.g.items[sub];
    var _lines = [item_use(sub)];
    var _more = enemy_item(_id);
    for (var i = 0; i < array_length(_more); i++) array_push(_lines, _more[i]);
    nolan_act = 1.2;
    nolan_item = true;
    spark_burst(BT_NX, BT_GY - 70, 16, make_colour_rgb(150, 255, 190));
    talk(_lines, "resolve");
};

fight_step = function(_dt) {
    if (bar_on) {
        bar += _dt / 1.15;
        if (global.inp.confirm && st_t > 0.12) {
            bar_on = false;
            bar_hit = bar;
        } else if (bar >= 1) {
            bar_on = false;
            bar_hit = -1;
        }
        if (!bar_on) {
            st_t = 0;
            if (bar_hit < 0) {
                play_sfx(snd_miss, 0.7);
                array_push(pops, { txt: "MISS", x: BT_EX, y: 70, t: 0, col: COL_DIM });
                bar_done = true;
            } else {
                var _acc = 1 - abs(bar_hit - 0.5) * 2;
                bar_dmg = (_acc > 0.95) ? 19 : round(4 + 12 * _acc * _acc);
                bar_done = false;
                slashed = false;
                play_sfx(snd_swing, 0.5, 0.8);
            }
        }
        return;
    }
    if (bar_hit < 0) {
        if (st_t > 0.7) go("resolve");
        return;
    }
    // the slash opens on the enemy
    if (!slashed && st_t >= SW_SLASH) {
        slashed = true;
        var _s = enemy_hit_point();
        slash_t = 0.42;
        slash_x = _s.x;
        slash_y = _s.y;
        play_sfx(snd_swing, 0.9, 1.1);
    }
    // and then it hurts
    if (!bar_done && st_t >= SW_HIT) {
        bar_done = true;
        var _p = enemy_hit_point();
        en.hp = max(0, en.hp - bar_dmg);
        en.hurt_t = 0.55;
        en.knock = 10 + bar_dmg * 0.7;
        stop_t = (bar_dmg >= 19) ? 0.12 : 0.06;
        play_sfx(snd_hit, 0.9);
        fx_shake(5, 0.3);
        if (bar_dmg >= 19) fx_flash(0.35);
        spark_burst(_p.x, _p.y, (bar_dmg >= 19) ? 26 : 14, COL_CYAN);
        array_push(pops, { txt: string(bar_dmg) + ((bar_dmg >= 19) ? "!" : ""), x: _p.x, y: max(40, _p.y - 62), t: 0, col: (bar_dmg >= 19) ? make_colour_rgb(255, 214, 110) : c_white });
    }
    if (st_t > SW_END) {
        if (enemy_key == "randy" && en.hp > 0) {
            en.hitline++;
            if (en.hitline == 1) { talk(["You aim for the hat. It takes the hit personally.", ["RANDY", "I see. You'd rather not be asked."]], "resolve"); return; }
            if (en.phase == 3 && en.hitline < 100) { en.hitline = 100; talk([["HAT", "SWING ALL YOU LIKE. YOU'RE STILL IN HERE."]], "resolve"); return; }
        }
        go("resolve");
    }
};

/// @desc Where Nolan is and which frame he's in.
nolan_pose = function() {
    var _o = { f: floor(t * 4) mod 4, x: BT_NX, y: BT_GY };
    if (st == "fight" && !bar_on && bar_hit >= 0 && st_t < 0.72) {        // he swings from where he stands
        if (st_t < SW_CUT) _o.f = 4;
        else if (st_t < SW_CUT + 0.06) _o.f = 6;
        else if (st_t < SW_CUT + 0.2) _o.f = 7;
        else _o.f = 8;
        _o.x += (st_t < SW_CUT) ? -4 : 8 * clamp((0.72 - st_t) * 4, 0, 1);
        return _o;
    }
    if (ending != "") _o.f = 14 + (floor(t * 3) mod 2);
    else if (nolan_hurt > 0) {
        _o.f = 13;
        _o.x -= nolan_hurt * 24;
    }
    else if (nolan_act > 0) _o.f = nolan_item ? 11 : (9 + (floor(t * 5) mod 2));
    else if (guard && (st == "pre" || st == "open" || st == "dodge" || st == "post" || st == "msg")) _o.f = 12;
    return _o;
};

/// @desc After the player's action: is it over, or does something change?
resolve = function() {
    if (en.hp <= 0) {
        win("defeated");
        return;
    }
    var _l = enemy_transition();
    if (array_length(_l) > 0) talk(_l, "pre");
    else go("pre");
};

// ---------------------------------------------------------------- the enemy's turn
pre_begin = function() {
    atk = enemy_pick_attack();
    acx = atk.cx;
    acy = atk.cy;
    set_text(atk.who, atk.line);
};

arena_step = function(_dt, _open) {
    var _w = _open ? atk.w : 0;
    var _h = _open ? atk.h : 0;
    aw += (_w - aw) * min(1, _dt * 13);
    ah += (_h - ah) * min(1, _dt * 13);
    if (_open && abs(_w - aw) < 1) { aw = _w; ah = _h; }
    ax0 = acx - aw * 0.5;
    ax1 = acx + aw * 0.5;
    ay0 = acy - ah * 0.5;
    ay1 = acy + ah * 0.5;
};

soul_step = function(_dt) {
    var _inp = global.inp;
    var _spd = _inp.run ? 74 : 148;             // hold X to move carefully
    var _mx = _inp.hr - _inp.hl;
    var _my = _inp.hd - _inp.hu;
    if (_mx != 0 && _my != 0) _spd *= 0.75;
    sx = clamp(sx + _mx * _spd * _dt, ax0 + 10, max(ax0 + 10, ax1 - 10));
    sy = clamp(sy + _my * _spd * _dt, ay0 + 10, max(ay0 + 10, ay1 - 10));
};

dodge_step = function(_dt) {
    atk.t += _dt;
    arena_step(_dt, true);
    if (atk.id != "tree") soul_step(_dt);       // in the tree, the heart jumps from node to node instead
    enemy_attack_step(atk, _dt);
    if (st != "dodge") return;
    for (var i = array_length(buls) - 1; i >= 0; i--) {
        var _b = buls[i];
        if (!bul_step(_b, _dt)) {
            array_delete(buls, i, 1);
            continue;
        }
        if (st == "dodge" && inv <= 0 && bul_hits(_b)) battle_hurt(atk.dmg);
        if (st != "dodge") return;
    }
    if (atk.t >= atk.dur) {
        buls = [];
        en.hat_tx = HAT_HX;
        en.hat_ty = HAT_HY;
        tip = false;
        go("post");
    }
};

// ---------------------------------------------------------------- endings
win = function(_how) {
    ending = _how;
    end_t = 0;
    buls = [];
    bgm_stop(1200);
    if (_how == "spared") {
        play_sfx(snd_mercy, 0.9);
        fx_flash(0.4);
        spark_burst(BT_EX, BT_GY - 80, 30, COL_ACCENT);
        if (enemy_key == "randy") talk(["You hold out the slip. The hat falls.", "It was only ever as heavy as a hat."], "end");
        else talk(["You let it go. It lets go, too."], "end");
    } else {
        play_sfx(snd_boom, 0.8);
        fx_glitch(0.6);
        fx_shake(6, 0.7);
        if (enemy_key == "randy") talk(["The hat drops out of the air. It doesn't get up.", "Nobody claps."], "end");
        else talk(["It comes apart into chalk dust.", "You win. Nothing plays."], "end");
    }
};

finish = function() {
    var _fn = on_end;
    var _how = ending;
    global.scene = world_scene;
    global.g.hp = max(1, global.g.hp);
    with (oNolan) shown = true;
    if (instance_exists(foe)) foe.shown = true;
    if (enemy_key != "randy") bgm_play(mus_campus, 900, 0.75);
    instance_destroy();
    _fn(_how);
};

retry = function() {
    losses++;
    global.g.hp = HP_MAX;
    global.g.items = [];
    array_copy(global.g.items, 0, start_items, 0, array_length(start_items));
    fx_glitch(0.8);
    play_sfx(snd_battle, 0.8);
    reset();
};

// ---------------------------------------------------------------- drawing
draw_panel = function() {
    // while the enemy has the floor the box goes away (except for a recitation question)
    var _turn = (st == "pre" || st == "open" || st == "dodge");
    var _quiz = (_turn && st != "pre" && atk != undefined && atk.id == "quiz");
    if (st == "dodge" && atk.id == "tree") {
        var _hint = "Remember the path.";
        if (atk.data.st == "go") _hint = "LEFT or RIGHT to jump.";
        if (atk.data.st == "cross") _hint = atk.data.ok ? "Found it." : "Not that one.";
        draw_txt(320, 284, _hint, global.f2, c_white, 0.9, fa_center);
        return;
    }
    if (!_quiz && (_turn || st == "post" || (bubble && st == "msg"))) {
        if (_turn && tip) draw_txt(320, 292, "Arrows move the heart.  Hold X to move carefully.", global.f1, COL_TEXT, 0.8, fa_center, 1);
        if (st == "msg" && typer_done(ty)) draw_sprite_ext(spr_shard, floor(t * 8) mod 6, 313, 284 + round(sin(t * 5) * 2), 1, 1, 0, c_white, 1);
        return;
    }
    if (st == "fight" && !bar_on && st_t >= 0.5) return;
    draw_box(16, 252, 608, 70);
    if (st == "fight") {
        // the timing bar: hit the middle
        for (var i = 0; i < 40; i++) {
            var _k = 1 - abs(i - 19.5) / 20;
            draw_set_colour(merge_colour(make_colour_rgb(40, 28, 78), (_k > 0.93) ? c_white : COL_ACCENT, _k * _k));
            draw_rectangle(60 + i * 13, 264, 60 + i * 13 + 10, 310, false);
        }
        var _bx = 60 + clamp((bar_hit >= 0) ? bar_hit : bar, 0, 1) * 517;
        draw_set_colour((!bar_on && (floor(t * 16) mod 2) == 0) ? COL_CYAN : c_white);
        draw_rectangle(_bx - 3, 258, _bx + 3, 316, false);
        draw_set_colour(c_white);
        return;
    }
    if (st == "intro") return;
    if (st == "act" || st == "item") {
        var _n = (st == "act") ? array_length(opts) : array_length(global.g.items);
        var _page = sub div 6;
        for (var i = _page * 6; i < min(_n, _page * 6 + 6); i++) {
            var _x = 56 + (i mod 2) * 290;
            var _y = 259 + ((i mod 6) div 2) * 20;
            var _on = (i == sub);
            var _s = (st == "act") ? opts[i] : item_info(global.g.items[i]).name;
            if (_on) draw_sprite_ext(sSoul, 0, _x - 16, _y + 9, 1, 1, 0, c_white, 1);
            draw_txt(_x, _y, _s, global.f2, _on ? c_white : COL_TEXT, _on ? 1 : 0.7);
            if (st == "item" && _on) draw_txt(_x + 270, _y, "+" + string(item_info(global.g.items[i]).heal), global.f2, COL_CYAN, 1, fa_right);
        }
        return;
    }
    if (_quiz) {                                  // keep the question in view
        draw_txt(320, 268, atk.data.q, global.f2, c_white, 1, fa_center);
        draw_txt(320, 296, "Stand where your answer is.", global.f1, COL_DIM, 1, fa_center, 1);
        return;
    }
    typer_draw(ty, 34, 260, (who == "") ? COL_TEXT : who_info(who).col, 19);
    if (st == "msg" && typer_done(ty)) draw_sprite_ext(spr_shard, floor(t * 8) mod 6, 604, 303, 1, 1, 0, c_white, 1);
};

draw_commands = function() {
    draw_sprite_ext(sHead_Nolan, 0, 16, 328, 1, 1, 0, (nolan_hurt > 0) ? make_colour_rgb(255, 130, 150) : c_white, 1);
    draw_txt(44, 332, "NOLAN", global.f2, c_white);
    draw_hp(110, 331, global.g.hp, HP_MAX, t, true);
    var _live = (st == "menu");
    for (var i = 0; i < 4; i++) {
        var _on = (i == sel) && (st == "menu" || st == "act" || st == "item" || st == "fight");
        var _x = 278 + i * 88;
        var _y = (_on && st == "menu") ? 324 : 327;
        var _ready = (i == 3 && en.cert <= 0);
        var _col = _on ? COL_ACCENT : (_ready ? make_colour_rgb(255, 214, 110) : COL_BORDER);
        draw_set_colour(_on ? make_colour_rgb(58, 22, 62) : make_colour_rgb(16, 9, 34));
        draw_rectangle(_x, _y, _x + 82, _y + 27, false);
        draw_set_colour(_col);
        draw_rectangle(_x, _y, _x + 82, _y + 27, true);
        draw_rectangle(_x + 1, _y + 1, _x + 81, _y + 26, true);
        draw_set_colour(c_white);
        var _a = (_live || _on) ? 1 : 0.45;
        draw_sprite_ext(sCmd, i, _x + 5, _y + 8, 1, 1, 0, c_white, _a);
        draw_txt(_x + 19, _y + 5, cmd[i], global.f2, _on ? c_white : (_ready ? make_colour_rgb(255, 214, 110) : COL_TEXT), _a);
    }
};

/// @desc Enemy name and bars, over the enemy's side of the stage.
draw_enemy_info = function() {
    draw_txt(16, 10, en.name, global.f2, c_white);
    draw_set_colour(COL_SHADOW);
    draw_rectangle(16, 32, 176, 39, false);
    draw_rectangle(16, 44, 176, 51, false);
    draw_set_colour(make_colour_rgb(120, 230, 150));
    if (show_hp > 0) draw_rectangle(17, 33, 17 + 158 * (show_hp / en.hpmax), 38, false);
    draw_set_colour(COL_ACCENT);
    if (show_cert > 0.5) draw_rectangle(17, 45, 17 + 158 * (show_cert / 100), 50, false);
    draw_set_colour(c_white);
    draw_txt(182, 31, "HP " + string(ceil(show_hp)), global.f1, COL_TEXT, 1, fa_left, 1);
    draw_txt(182, 43, en.cert_name + " " + string(ceil(show_cert)) + "%", global.f1, COL_ACCENT, 1, fa_left, 1);
};

draw_arena = function() {
    if (aw < 6 || (st != "open" && st != "dodge" && st != "post")) return;
    draw_set_colour(make_colour_rgb(8, 4, 18));
    draw_set_alpha(0.94);
    draw_rectangle(ax0, ay0, ax1, ay1, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
    if (atk != undefined && st == "dodge") {
        if (atk.id == "quiz") quiz_draw(atk);
        if (atk.id == "tree") tree_draw(atk);
        if (atk.id == "sort") sort_draw(atk);
    }
    // the hat marks where it will land
    if (st == "dodge" && atk.id == "slam" && atk.t < atk.dur - 1.5 && (atk.t mod 1.95) >= 0.6 && (atk.t mod 1.95) < 1.25) {
        draw_set_alpha(0.25 + 0.2 * sin(t * 40));
        draw_set_colour(make_colour_rgb(255, 70, 90));
        draw_rectangle(max(ax0, en.hat_x - 38), ay0, min(ax1, en.hat_x + 38), ay1, false);
        draw_set_alpha(1);
    }
    draw_set_colour((inv > 0.9) ? make_colour_rgb(255, 110, 130) : c_white);
    for (var i = 0; i < 3; i++) draw_rectangle(ax0 - i, ay0 - i, ax1 + i, ay1 + i, true);
    // echoes of the frame while it opens and closes
    if (atk != undefined && aw < atk.w - 2) {
        for (var i = 1; i <= 3; i++) {
            draw_set_alpha(0.4 - i * 0.1);
            draw_rectangle(ax0 - i * 9, ay0 - i * 7, ax1 + i * 9, ay1 + i * 7, true);
        }
        draw_set_alpha(1);
    }
    draw_set_colour(c_white);
};

/// @desc The heart alone in the dark: it stops, it breaks in two, it comes apart.
draw_death = function() {
    draw_set_colour(c_black);
    draw_rectangle(0, 0, GW, GH, false);
    draw_set_colour(c_white);
    if (st_t < 0.75) {
        draw_sprite_ext(sSoul, (st_t < 0.12) ? 1 : 0, sx, sy, 2, 2, 0, c_white, 1);
    } else if (st_t < 1.75) {
        var _k = st_t - 0.75;
        var _j = (_k < 0.25) ? round(sin(_k * 90) * 2) : 0;
        draw_sprite_ext(sSoul_Break, (_k < 0.12) ? 0 : 1, sx + _j, sy, 2, 2, 0, c_white, 1);
    } else {
        for (var i = 0; i < array_length(shards); i++) {
            var _s = shards[i];
            draw_sprite_ext(sSoul_Shard, _s.img, _s.x, _s.y, 2, 2, _s.rot, c_white, 1);
        }
    }
};

draw_lose = function() {
    draw_set_colour(c_black);
    draw_rectangle(0, 0, GW, GH, false);
    draw_set_colour(c_white);
    if (st_t > 0.7) {
        draw_box(130, 146, 380, 126);
        draw_set_colour(COL_BORDER);
        draw_rectangle(132, 148, 507, 168, false);
        draw_set_colour(c_white);
        draw_txt(142, 154, "NOLAN.exe", global.f1, c_white, 1, fa_left, 1);
        draw_txt(320, 178, "NOLAN.exe stopped\nresponding.", global.f2, c_white, 1, fa_center);
        draw_txt(230, 240, "TRY AGAIN", global.f2, (sub == 0) ? COL_CYAN : COL_TEXT, (sub == 0) ? 1 : 0.6, fa_center);
        draw_txt(410, 240, "QUIT", global.f2, (sub == 1) ? COL_CYAN : COL_TEXT, (sub == 1) ? 1 : 0.6, fa_center);
        draw_sprite_ext(spr_shard, floor(t * 8) mod 6, (sub == 0) ? 158 : 368, 240, 1, 1, 0, c_white, 1);
    }
    if (st_t > 1.6) draw_txt(320, 292, (enemy_key == "randy") ? "Nobody is grading this. Take your time." : "It's okay. It was scared too.", global.f2, COL_DIM, clamp(st_t - 1.6, 0, 1), fa_center);
};

/// @desc Nolan and the enemy leaping between the room and their battle places. _k runs 0 (in the room) to 1 (in place).
draw_leap = function(_k, _foe_too) {
    var _e = ease_inout(_k);
    var _hop = sin(_k * pi) * 64;
    var _nx = lerp(from_nx, BT_NX, _e);
    var _ny = lerp(from_ny, BT_GY, _e) - _hop;
    var _dx = (BT_NX - from_nx) * 0.05;
    battle_trail(sNolan_Right_ow, 1, _nx, _ny - 32, _dx, 0, 4, COL_CYAN);
    draw_sprite_ext(sNolan_Right_ow, 1, _nx, _ny - 32, 2, 2, 0, c_white, 1);
    if (_foe_too && foe_spr != -1) {
        var _fs = (ending != "" && enemy_key == "randy") ? sRandyBare_Down : foe_spr;      // he comes back without the hat
        var _ex = lerp(from_ex, BT_EX, _e);
        var _ey = lerp(from_ey, BT_GY, _e) - _hop;
        battle_trail(_fs, foe_img, _ex, _ey - 32, (BT_EX - from_ex) * 0.05, 0, 4, COL_ACCENT);
        draw_sprite_ext(_fs, foe_img, _ex, _ey - 32, 2, 2, 0, c_white, 1);
    }
};

draw_scene = function() {
    if (st == "death") {
        draw_death();
        return;
    }
    if (st == "lose") {
        draw_lose();
        return;
    }
    if (cover < 1 && instance_exists(world_scene)) {
        with (world_scene) draw_scene();
    }
    if (cover > 0) battle_backdrop(en.bg, t, en.phase == 3, cover);

    if (st == "intro" && !landed) {
        draw_leap(clamp((st_t - 0.15) / 0.5, 0, 1), true);
        return;
    }
    if (st == "end") {
        draw_leap(1 - clamp((st_t - 0.1) / 0.5, 0, 1), ending == "spared" || enemy_key == "randy");
        return;
    }

    // names drifting through the dark
    if (en.key == "randy") {
        for (var i = 0; i < 9; i++) {
            var _nx = (i * 83 + t * (10 + i * 3) * ((en.phase == 3) ? 2.4 : 1)) mod (GW + 80) - 40;
            draw_sprite_ext(sBul_Slip, 0, _nx, 24 + (i * 47) mod 190 + sin(t + i) * 10, 1, 1, sin(t * 0.8 + i) * 30, c_white, 0.22);
        }
    }
    var _np = nolan_pose();
    enemy_draw(t);
    battle_shadow(_np.x, BT_GY, 24, 1);
    draw_sprite_ext(sBattle_Nolan, _np.f, _np.x, _np.y, 2, 2, 0, c_white, 1);
    if (guard && (st == "pre" || st == "open" || st == "dodge")) draw_glow(BT_NX + 20, BT_GY - 60, 56, COL_CYAN, 0.35);
    if (slash_t > 0) {
        var _sf = clamp(floor((0.42 - slash_t) / 0.07), 0, 5);
        draw_sprite_ext(sSlash, _sf, slash_x, slash_y, 2, 2, 0, c_white, 1);
    }
    draw_arena();
    if (st == "open" || st == "post") {           // the heart leaves his chest, and goes back
        var _hk = (st == "open") ? ease_inout(st_t / 0.4) : (1 - ease_inout(st_t / 0.3));
        var _hx = lerp(BT_NX + 4, sx, _hk);
        var _hy = lerp(BT_GY - 56, sy, _hk);
        for (var i = 3; i >= 0; i--) draw_sprite_ext(sSoul, 0, _hx - (sx - BT_NX) * 0.03 * i, _hy, 2, 2, 0, c_white, 1 - i * 0.28);
    }
    if (st == "dodge") {
        for (var i = 0; i < array_length(buls); i++) bul_draw(buls[i]);
        if (inv <= 0 || (floor(t * 14) mod 2) == 0) draw_sprite_ext(sSoul, (inv > 1.1) ? 1 : 0, sx, sy, 2, 2, 0, c_white, 1);
    }
    for (var i = 0; i < array_length(sparks); i++) {
        var _s = sparks[i];
        draw_set_alpha(clamp(1 - _s.t / _s.life, 0, 1));
        draw_set_colour(_s.col);
        draw_rectangle(_s.x, _s.y, _s.x + _s.s, _s.y + _s.s, false);
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
    draw_enemy_info();
    if (bubble && (st == "msg" || st == "pre")) {
        var _m = enemy_mouth(who);
        battle_bubble(ty, _m.x, _m.y, who_info(who).col);
    }
    draw_panel();
    draw_commands();
    for (var i = 0; i < array_length(pops); i++) {
        var _p = pops[i];
        var _hop = (_p.t < 0.3) ? sin(_p.t / 0.3 * pi) * 18 : 0;      // numbers bounce once
        draw_txt(_p.x, _p.y - _hop, _p.txt, global.f2, _p.col, clamp(2.4 - _p.t * 2, 0, 1), fa_center);
    }
};

reset();

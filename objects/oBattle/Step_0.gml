var _dt = 1 / game_get_speed(gamespeed_fps);
var _inp = global.inp;
t += _dt;
if (stop_t > 0) {                        // hit-stop
    stop_t -= _dt;
    exit;
}
st_t += _dt;
if (ending != "") end_t += _dt;
if (inv > 0) inv -= _dt;
if (nolan_hurt > 0) nolan_hurt -= _dt;
if (nolan_act > 0) nolan_act -= _dt;
if (slash_t > 0) slash_t -= _dt;
show_hp += (en.hp - show_hp) * min(1, _dt * 8);
show_cert += (en.cert - show_cert) * min(1, _dt * 8);
if (en.cert <= 0 && show_cert < 1) show_cert = 0;
for (var i = array_length(pops) - 1; i >= 0; i--) {
    pops[i].t += _dt;
    if (pops[i].t > 1.2) array_delete(pops, i, 1);
}
for (var i = array_length(sparks) - 1; i >= 0; i--) {
    var _s = sparks[i];
    _s.t += _dt;
    _s.x += _s.vx * _dt;
    _s.y += _s.vy * _dt;
    _s.vy += 260 * _dt;
    if (_s.t >= _s.life) array_delete(sparks, i, 1);
}
enemy_step(_dt);

switch (st) {
    case "intro":                        // both sides leap into place while the room fades behind them
        cover = min(1, cover + _dt * 1.9);
        if (!landed && st_t >= 0.65) {
            landed = true;
            play_sfx(snd_step, 0.9, 0.7);
            play_sfx(snd_swing, 0.4, 1.3);
            fx_shake(3, 0.2);
            spark_burst(BT_NX, BT_GY, 10, COL_CYAN);
            spark_burst(BT_EX, BT_GY, 10, COL_ACCENT);
        }
        if (st_t > 1) {
            cover = 1;
            talk(enemy_intro(), "begin");
        }
        break;

    case "msg":
        typer_step(ty, _dt);
        if (_inp.skip && st_t > 0.06) {                // hold C: fast-forward
            typer_finish(ty);
            talk_next();
            if (st == "msg") st_t = 0;
        } else if (_inp.confirm || (_inp.cancel && !typer_done(ty))) {
            if (!typer_done(ty)) typer_finish(ty);
            else talk_next();
        }
        break;

    case "begin":                        // start of the player's turn: friends first
        var _l = enemy_turn_start();
        if (array_length(_l) > 0) talk(_l, "begin");
        else turn_begin();
        break;

    case "menu":
        typer_step(ty, _dt);
        menu_step();
        break;

    case "fight": fight_step(_dt); break;
    case "act": act_step(); break;
    case "item": item_step(); break;
    case "resolve": resolve(); break;

    case "pre":                          // the enemy says something
        if (st_t <= _dt * 1.5) pre_begin();
        typer_step(ty, _dt);
        if (_inp.confirm && !typer_done(ty)) typer_finish(ty);
        else if (typer_done(ty) && (st_t > 1.7 || (_inp.confirm && st_t > 0.3))) {
            bubble = false;
            sx = acx;
            sy = acy;
            play_sfx(snd_shard, 0.5);
            go("open");
        }
        break;

    case "open":                         // the arena opens between them
        arena_step(_dt, true);
        sx = acx;
        sy = acy;
        if (st_t > 0.45) {
            aw = atk.w;
            ah = atk.h;
            arena_step(_dt, true);
            atk.t = 0.001;
            inv = 0.3;
            go("dodge");
        }
        break;

    case "dodge": dodge_step(_dt); break;

    case "post":
        arena_step(_dt, false);
        if (st_t > 0.35) {
            aw = 0;
            ah = 0;
            en.turn++;
            go("begin");
        }
        break;

    case "end":                          // back into the room
        cover = max(0, 1 - st_t * 1.7);
        if (st_t > 0.7) finish();
        break;

    case "death":                        // everything stops but the heart
        if (st_t <= _dt * 1.5) {
            bgm_stop(60);
            stop_sfx_loop(60);
            buls = [];
            shards = [];
        }
        if (st_t >= 0.75 && st_t - _dt < 0.75) play_sfx(snd_crack, 1);
        if (st_t >= 1.75 && st_t - _dt < 1.75) {
            play_sfx(snd_shatter, 1);
            for (var i = 0; i < 7; i++) {
                var _dir = 25 + i * 21 + random_range(-8, 8);
                var _sp = random_range(110, 230);
                array_push(shards, { x: sx + random_range(-6, 6), y: sy + random_range(-4, 4), vx: lengthdir_x(_sp, _dir), vy: lengthdir_y(_sp, _dir), rot: random(360), vr: random_range(-500, 500), img: i mod 4 });
            }
        }
        for (var i = 0; i < array_length(shards); i++) {
            var _sh = shards[i];
            _sh.x += _sh.vx * _dt;
            _sh.y += _sh.vy * _dt;
            _sh.vy += 430 * _dt;
            _sh.rot += _sh.vr * _dt;
        }
        if (st_t > 3.2) go("lose");
        break;

    case "lose":
        if (st_t <= _dt * 1.5) play_sfx(snd_error, 0.7);
        if (st_t > 0.9) {
            if (_inp.left || _inp.right) { sub = 1 - sub; play_sfx(snd_menu_move, 0.6); }
            if (_inp.confirm) {
                if (sub == 0) {
                    retry();
                } else if (global.tr.phase == 0) {
                    play_sfx(snd_menu_back, 0.7);
                    transition_to(rm_title, "fade", 0.8);
                }
            }
        }
        break;
}

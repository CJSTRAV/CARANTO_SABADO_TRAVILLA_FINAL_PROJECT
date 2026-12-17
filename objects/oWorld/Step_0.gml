var _dt = 1 / game_get_speed(gamespeed_fps);
t += _dt;
global.g.playtime += _dt;
dark = (dark < dark_to) ? min(dark_to, dark + _dt * 1.2) : max(dark_to, dark - _dt * 1.2);
if (title_t > 0) title_t -= _dt;
if (stinger > 0) stinger += _dt;
global.scene_t = t;
if (saved_t > 0) saved_t -= _dt;
if (goal_t > 0 && !dlg_busy()) goal_t -= _dt;
if (stamp != undefined) {
    stamp.t += _dt;
    if (stamp.t > 2.6) stamp = undefined;
}
if (got != undefined) {
    got.t += _dt;
    if (got.t > 2.4) got = undefined;
}
for (var i = array_length(dust) - 1; i >= 0; i--) {
    dust[i].t += _dt;
    if (dust[i].t > 0.4) array_delete(dust, i, 1);
}
cam_step();

// battles and the results card take over the screen
if (instance_exists(oBattle) || instance_exists(oCard)) exit;

// first frame: everyone has been created, so the story can arrange them
if (!started) {
    started = true;
    if (instance_exists(oNolan)) {
        with (oNolan) {
            if (is_blocked(x, y)) {                         // an older save may point at what is now a desk
                x = xstart;
                y = ystart;
            }
        }
        if (oNolan.from_door) {                             // step out of the doorway
            play_sfx(snd_door, 0.35, 1.15);
            var _way = (oNolan.face == 3) ? -1 : 1;
            var _steps = 0;                                 // only as far as there is floor
            with (oNolan) {
                while (_steps < 8 && !is_blocked(x, y + _way * (_steps + 1))) _steps++;
            }
            actor_walk(oNolan.id, oNolan.x, oNolan.y + _way * _steps, oNolan.face);
        }
    }
    ch1_room_start();
}

if (menu_on) {
    menu_step();
    exit;
}
if (dlg_busy()) {
    dlg_step(_dt);
    exit;
}
if (global.tr.phase == 1) exit;
cam_free = false;                        // scenes may leave the camera anywhere; walking always gets it back
if (oNolan.walking) exit;
if (want_save) {
    want_save = false;
    autosave();
}

// a new thing to do: show the note
var _goal = ch1_goal();
if (_goal != goal) {
    if (goal != "" || fl("form") == "") play_sfx(snd_notify, 0.35);
    goal = _goal;
    goal_t = 5;
}

// this place does not hold together very well
glitch_t -= _dt;
if (glitch_t <= 0) {
    glitch_t = random_range(7, 14);
    fx_glitch(0.22);
    play_sfx(snd_glitch_small, 0.12, random_range(0.8, 1.2));
}

if (global.inp.menu) {
    menu_open();
    exit;
}

target = world_probe();
if (!global.inp.hu && !global.inp.hd) up_free = true;

if (target != noone) {
    var _is_door = (target.object_index == oDoor);
    if (global.inp.confirm || (_is_door && up_free && oNolan.face == target.dface && ((target.dface == 3) ? global.inp.hu : global.inp.hd))) {
        up_free = false;
        if (target.object_index == oInteract || target.object_index == oFragment) ch1_interact(target.key);
        else if (_is_door) ch1_door(target);
        else ch1_talk(target);
        exit;
    }
}

ch1_step(_dt);

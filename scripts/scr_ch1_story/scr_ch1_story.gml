/// @desc Chapter 1, THE HAT: every room, conversation and choice. Change the words here.
/// How to write a conversation: see the top of scr_dialogue. Flags used by this chapter:
///   maya    tired / honest            what Nolan said when she asked if he was okay
///   adrian  friend / kept / mocked    how Nolan treated him once he knew Adrian was stuck too
///   lucas   coffee / kicked / busy / knock
///   elena   all / one / no            how much Nolan promised her
///   shadow  spared / beaten           the student outside Room 404
///   locker, lab, randy (heard / defeated), done

// ================================================================================================
// ROOMS

/// @desc Runs when a room's oWorld is created: its name and its music.
function ch1_room_setup() {
    switch (room) {
        case rClassroom: title = "CS 101"; break;
        case rHallway: title = "THIRD FLOOR"; break;
        case rLab: title = "COMPUTER LAB"; break;
        case rOrgRoom: title = "ORG ROOM"; break;
        case rQuad: title = "THE QUAD"; break;
        case rRoom404: title = "ROOM 404"; break;
    }
    title_t = 2.6;
    if (room == rOrgRoom) bgm_play(mus_org, 900, 0.75);
    else if (room == rRoom404) bgm_stop(900);
    else bgm_play(mus_campus, 900, 0.75);
    if (room == rRoom404) play_sfx_loop(snd_wind, 0.35, 1500);
    else if (room == rQuad) play_sfx_loop(snd_wind, 0.2, 1500);
    else stop_sfx_loop(600);
    if (room == rClassroom && fl("intro") == "") {
        dark = 1;
        dark_to = 1;
        title_t = 0;
    }
}

/// @desc Runs on a room's first frame, when everybody in it exists. Opening scenes start here.
function ch1_room_start() {
    if (room == rClassroom) {
        if (instance_exists(oMaya)) actor_look(oMaya.id, oMaya.x, oMaya.y + 10);
        if (fl("intro") == "") ch1_scene_wake();
    }
    // the silhouettes remember how you treated one of them
    if (room == rHallway || room == rQuad) {
        if (fl("shadow") == "beaten") {
            with (oShadow) { shown = false; talks = false; x = -200; }
            with (oWalker) instance_destroy();
        } else if (fl("shadow") == "spared" && fl("randy") == "") {
            with (oShadow) { if (key == "gate") { x = 308; y = 114; } }
        } else if (fl("randy") != "") {
            with (oShadow) { if (key == "gate") { shown = false; talks = false; x = -200; } }
        }
    }
    if (room == rQuad) {
        if (fl("epilogue") == "1") ch1_scene_epilogue();
        else if (fl("seen_quad") == "") {
            fl_set("seen_quad", 1);
            dlg_start([
                t_wait(0.4),
                t_nar("The quad. There used to be a campus around it."),
                t_cam(240, 60),
                t_wait(2),
                t_say("NOLAN", "worried", "That's a door. That's just a door."),
                t_cam(-1, -1),
                t_wait(0.6)
            ]);
        }
    }
    if (room == rHallway) {
        if (fl("seen_hall") == "") {
            fl_set("seen_hall", 1);
            dlg_start([
                t_nar("The hallway is longer than it should be."),
                t_say("NOLAN", "worried", "It's the third floor. It's definitely the third floor."),
                t_cam(720, 90),
                t_wait(2.4),
                t_say("NOLAN", "shock", "The third floor doesn't usually end like that."),
                t_cam(-1, -1),
                t_wait(0.6)
            ]);
        }
    }
    if (room == rRoom404) {
        if (fl("randy") == "") {
            if (fl("shadow") == "spared") ch1_fill_seats();
            ch1_scene_404();
        } else if (fl("randy") == "heard") {
            ch1_fill_seats();
            ch1_randy_bare();
        } else {
            instance_destroy(oRandy);
        }
    }
}

/// @desc The back row takes its seats in Room 404.
function ch1_fill_seats() {
    // how far from the aisle, and which row (see s_Room404: five curved rows on each side)
    var _off = [-46, 46, -78, 74, -46, 46, -100, 82, -52, 50];
    var _row = [0, 0, 0, 0, 1, 1, 1, 1, 2, 2];
    for (var i = 0; i < array_length(_off); i++) {
        var _k = (abs(_off[i]) - 30) / 118;
        var _s = instance_create_depth(180 + _off[i], 178 + _row[i] * 42 - _k * _k * 16 - 5, 0, oShadow);
        _s.kind = i mod 4;
        _s.seated = true;
        _s.key = "seat";
        _s.talks = (fl("randy") != "");
    }
}

/// @desc Professor Randy without the hat.
function ch1_randy_bare() {
    with (oRandy) {
        actor_init([sRandyBare_Down, sRandyBare_Down, sRandyBare_Down, sRandyBare_Down]);
        sprite_index = sRandyBare_Down;
        image_speed = 0;
        talks = true;
    }
}

/// @desc Runs every frame while the player is free to walk.
function ch1_step(_dt) {
    // the third signature opens Room 404
    if (sig_count() >= 3 && fl("announced") == "" && fl("randy") == "") {
        fl_set("announced", 1);
        dlg_start([
            t_act(function() { play_sfx(snd_bell, 0.5); fx_shake(2, 0.4); }),
            t_wait(0.7),
            t_say("SPEAKER", "", "CLEARANCE RECEIVED. ROOM 404 IS NOW OPEN TO ONE STUDENT."),
            t_emote(oNolan, 4),
            t_say("NOLAN", "worried", "It could have just said my name.")
        ]);
        return;
    }
    // little signs of life
    if (room == rOrgRoom && instance_exists(oLucas) && oLucas.emote_t <= 0 && (global.scene_t mod 5) < _dt) actor_emote(oLucas.id, 5);
    if (room == rQuad && fl("shadow") == "" && oNolan.y < 176) ch1_scene_gate();
}

function ch1_draw_back(_t) {
    if (room == rHallway) {
        draw_glow(wx(743), wy(80), 96 + sin(_t * 1.7) * 12, make_colour_rgb(170, 120, 255), 0.22);
    }
    if (room == rQuad) {
        draw_glow(wx(240), wy(84), 120 + sin(_t * 1.7) * 14, COL_ACCENT, 0.24);
        var _lx = [197, 283, 197, 283];
        var _ly = [108, 108, 242, 242];
        for (var i = 0; i < 4; i++) draw_glow(wx(_lx[i]), wy(_ly[i]), 54 + sin(_t * 3 + i * 1.7) * 3, make_colour_rgb(255, 214, 150), 0.26);
    }
    if (room == rRoom404) {
        draw_glow(wx(180), wy(112), 150 + sin(_t * 1.1) * 10, make_colour_rgb(255, 226, 180), 0.14);
    }
}

/// @desc Petals from the pink trees, drifting off the edge of the world.
function ch1_draw_petals(_t) {
    for (var i = 0; i < 30; i++) {
        var _px = ((i * 67 + _t * (9 + i mod 5)) mod 480);
        var _py = ((i * 41 + _t * (13 + (i * 3) mod 7)) mod 400);
        _px += sin(_t * 1.6 + i) * 6;
        draw_set_alpha(0.45 + 0.35 * sin(_t * 2 + i * 1.3));
        draw_set_colour(((i mod 3) == 0) ? make_colour_rgb(255, 206, 230) : make_colour_rgb(240, 140, 196));
        draw_rectangle(wx(_px), wy(_py), wx(_px) + 3, wy(_py) + ((sin(_t * 4 + i) > 0) ? 3 : 1), false);
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

function ch1_draw_front(_t) {
    switch (room) {
        case rClassroom: draw_motes(_t, 16, 30, 300, 80, 236, make_colour_rgb(255, 226, 170), 0.5); break;
        case rQuad: ch1_draw_petals(_t); break;
        case rOrgRoom: draw_motes(_t, 12, 60, 200, 70, 210, make_colour_rgb(255, 226, 170), 0.4); break;
        case rLab: draw_motes(_t, 14, 240, 392, 70, 160, COL_CYAN, 0.35); break;
        case rHallway:
            draw_motes(_t, 14, 20, 600, 80, 236, make_colour_rgb(255, 226, 170), 0.4);
            draw_motes(_t, 22, 620, 796, 10, 236, COL_ACCENT, 0.8, 14);
            break;
        case rRoom404: draw_motes(_t, 40, 6, 354, 10, 396, make_colour_rgb(190, 130, 255), 0.8, 12); break;
    }
}

// ================================================================================================
// GUIDANCE

/// @desc What to do next, for the TO DO note and the pause menu.
function ch1_goal() {
    if (fl("done") != "") return "Chapter 1 is over. Look around as long as you like.";
    if (fl("randy") != "") return "Leave Room 404.";
    if (fl("form") == "") return "Get a clearance form from the teacher's desk.";
    if (fl("sig_maya") == "" && sig_count() == 0) return "Ask Maya to sign the form.";
    if (sig_count() < 3) {
        var _need = 3 - sig_count();
        var _lab = (fl("sig_adrian") == "");
        var _org = (fl("sig_lucas") == "" || fl("sig_elena") == "");
        var _where = (_lab && _org) ? "the lab or the org room" : (_lab ? "the lab" : "the org room");
        return "Get " + string(_need) + " more signature" + ((_need > 1) ? "s" : "") + ". Try " + _where + ".";
    }
    if (fl("shadow") == "") return "Go to Room 404. It's across the quad, at the end of the hall.";
    return "Room 404 is open. Go in when you're ready.";
}

/// @desc Arrows over the doors that lead somewhere useful, and a bubble over people you still need to talk to.
function ch1_draw_markers(_t) {
    if (fl("randy") != "") return;
    var _ready = (sig_count() >= 3);
    if (room == rClassroom && fl("form") == "") draw_marker(146, 64, _t);
    with (oDoor) {
        var _on = false;
        if (_ready) _on = (key == "404") || (target == rQuad && room == rHallway) || (target == rHallway && room != rQuad);
        else if (fl("form") != "") {
            if (target == rLab) _on = (fl("sig_adrian") == "");
            if (target == rOrgRoom) _on = (fl("sig_lucas") == "" || fl("sig_elena") == "");
            if (target == rClassroom) _on = (fl("sig_maya") == "");
            if (target == rHallway) {
                if (room == rQuad) _on = true;
                if (room == rClassroom) _on = (fl("sig_maya") != "");
                if (room == rLab) _on = (fl("sig_adrian") != "");
                if (room == rOrgRoom) _on = (fl("sig_lucas") != "" && fl("sig_elena") != "");
            }
        }
        if (_on) draw_marker((bbox_left + bbox_right) * 0.5, (dface == 0) ? bbox_bottom - 12 : 24, _t);
    }
    if (fl("form") == "" || _ready) return;
    with (oNPC) {
        var _want = false;
        if (who == "MAYA") _want = (fl("sig_maya") == "");
        if (who == "ADRIAN") _want = (fl("sig_adrian") == "");
        if (who == "LUCAS") _want = (fl("sig_lucas") == "");
        if (who == "ELENA") _want = (fl("sig_elena") == "");
        if (_want && emote_t <= 0) draw_sprite_ext(sEmote, 2, wx(x), wy(y - 20) - 4 + round(sin(_t * 3 + x) * 2), 2, 2, 0, c_white, 0.95);
    }
}

// ================================================================================================
// DOORS

function ch1_door(_door) {
    if (_door.key == "404") {
        ch1_door_404(_door);
        return;
    }
    if (_door.key == "leave_class" && fl("form") == "") {
        dlg_start([
            t_nar("The handle turns. The door doesn't."),
            t_say("MAYA", "neutral", "It wants a clearance form. Everything here wants a clearance form. Check the teacher's desk.")
        ]);
        return;
    }
    if (_door.key == "leave_404" && fl("randy") == "") return;
    play_sfx(snd_door, 0.7);
    actor_walk(oNolan.id, round((_door.bbox_left + _door.bbox_right) * 0.5), oNolan.y + ((_door.dface == 3) ? -6 : 8), _door.dface);      // he walks through it
    goto_room(_door.target, _door.tx, _door.ty, _door.tface);
}

function ch1_door_404(_door) {
    if (fl("randy") != "") {
        play_sfx(snd_door, 0.7);
        goto_room(rRoom404, 180, 372, 3);
        return;
    }
    var _n = sig_count();
    if (_n < 3) {
        play_sfx(snd_menu_invalid, 0.7);
        dlg_start([
            t_nar("A paper sign: CLEARANCE REQUIRED.\nSIGNATURES: " + string(_n) + " OF 3."),
            t_nar("The door looks sorry. It doesn't make the rules.")
        ]);
        return;
    }
    var _steps = [t_nar("The form slides under the door by itself.\nSomething on the other side stamps it.")];
    if (_n == 3) array_push(_steps, t_say("NOLAN", "neutral", "Three signatures. There's still one blank line."));
    array_push(_steps, t_ask("NOLAN", "worried", "Once I go in, I don't think I come back out the same way.", ["Go in.", "Not yet."], function(_i) {
        if (_i == 1) return [];
        return [t_act(function() {
            autosave();
            play_sfx(snd_door, 0.8);
            play_sfx(snd_arrive, 0.7);
            goto_room(rRoom404, 180, 372, 3, "glitch");
        })];
    }));
    dlg_start(_steps);
}

// ================================================================================================
// CS 101: WAKING UP

function ch1_scene_wake() {
    fl_set("intro", 1);
    dlg_start([
        t_wait(0.8),
        t_nar("There was no ground."),
        t_nar("Then there was, and it smelled like floor wax."),
        t_act(function() { oWorld.dark_to = 0; }),
        t_wait(1.2),
        t_say("MAYA", "worried", "Nolan. Hey. Nolan."),
        t_emote(oNolan, 0),
        t_say("MAYA", "neutral", "You were sleeping standing up. I didn't know people could do that."),
        t_act(function() { actor_look(oNolan.id, oMaya.x, oMaya.y); }),
        t_say("NOLAN", "shock", "Maya? Where are we?"),
        t_say("MAYA", "happy", "CS 101. Same as every day."),
        t_say("MAYA", "neutral", "Well. Same as this day, every day. It's been three o'clock for a while now."),
        t_ask("MAYA", "worried", "You look like a laptop at four percent. Are you okay?", ["Just tired.", "Not really, no."], function(_i) {
            if (_i == 0) {
                fl_set("maya", "tired");
                return [
                    t_say("NOLAN", "neutral", "Just tired."),
                    t_say("MAYA", "neutral", "..."),
                    t_say("MAYA", "sad", "Just tired. Right."),
                    t_say("MAYA", "neutral", "That's what you texted me, too. Word for word.")
                ];
            }
            fl_set("maya", "honest");
            return [
                t_say("NOLAN", "sad", "Not really, no."),
                t_say("NOLAN", "worried", "I opened something I shouldn't have, and I fell. And I think I was already falling before that."),
                t_say("MAYA", "shock", "..."),
                t_emote(oMaya, 3),
                t_say("MAYA", "happy", "Okay. That's the longest answer you've given me since September."),
                t_say("MAYA", "neutral", "I don't know how to fix it. I'm just glad you said it out loud.")
            ];
        }),
        t_act(function() { play_sfx(snd_bell, 0.6); fx_shake(3, 0.6); fx_glitch(0.35); }),
        t_wait(0.9),
        t_say("SPEAKER", "", "ATTENTION. RECITATION IS NOW IN SESSION.\nROOM 404."),
        t_say("SPEAKER", "", "PROFESSOR RANDY WILL DRAW FROM THE HAT."),
        t_emote(oNolan, 4),
        t_say("NOLAN", "shock", "The hat."),
        t_say("MAYA", "neutral", "You remember. Everybody's name goes in. He pulls one out, and whoever it is stands up in front of the whole class and answers."),
        t_say("NOLAN", "sad", "He only ever pulled mine once. First week."),
        t_say("MAYA", "neutral", "And?"),
        t_say("NOLAN", "sad", "I knew the answer. I just stood there. Forty seconds. I counted."),
        t_say("MAYA", "worried", "You never told me that."),
        t_say("MAYA", "neutral", "I think the way out of here goes through him. But 404 won't open without a clearance form. Three signatures."),
        t_say("MAYA", "happy", "There's a blank one on the teacher's desk. I'll be your first."),
        t_act(function() { oWorld.title_t = 2.6; })
    ]);
}

// ================================================================================================
// THINGS TO LOOK AT

function ch1_interact(_key) {
    switch (_key) {
        // ---------------------------------------------------------------- CS 101
        case "board":
            dlg_start([
                t_nar("The board has been wiped, but not well. Under the green you can still read a question."),
                t_nar("It's the one from the first week."),
                t_say("NOLAN", "sad", "...I know this one. I knew it then, too.")
            ]);
            break;
        case "poster":
            dlg_start([t_nar("The university seal. Two branches of laurel and a crown."), t_say("NOLAN", "neutral", "It looked smaller on the acceptance letter.")]);
            break;
        case "clips":
            dlg_start([t_nar("The class list. Forty names."), t_nar("Somebody has written NOLAN over every one of them, very neatly.")]);
            break;
        case "clock":
            dlg_start([t_nar("Three o'clock. The second hand is moving. It just isn't getting anywhere."), t_say("NOLAN", "neutral", "I feel you.")]);
            break;
        case "desk":
            if (fl("form") == "") {
                dlg_start([
                    t_nar("A plant, two books, a mug, and a stack of forms.\nCLEARANCE, says the top one. THREE SIGNATURES."),
                    t_act(function() { fl_set("form", 1); play_sfx(snd_item, 0.7); }),
                    t_nar("You got the CLEARANCE FORM.\n(Press C to open your bag and check it.)"),
                    t_say("MAYA", "happy", "Bring it here. I've got a pen. I've always got a pen.")
                ]);
            } else if (fl("mug") == "") {
                dlg_start([
                    t_nar("The plant is real. The books are real. The mug says UM on it."),
                    t_nar("There's a sticky note under the mug: 'Why something doesn't work is more interesting than that it doesn't. - E.M.'"),
                    t_act(function() { fl_set("mug", 1); })
                ]);
            } else {
                dlg_start([t_nar("You could water the plant. You water the plant with your eyes.")]);
            }
            break;
        case "seat":
            dlg_start([t_nar("Your seat. Third column, second row. Close enough to look like you're trying, far enough to look like you're not.")]);
            break;
        case "chairs":
            dlg_start([t_nar("Somebody carved a small heart in the desk, and under it: 'segmentation fault'.")]);
            break;
        // ---------------------------------------------------------------- HALLWAY
        case "ranking":
            dlg_start([
                t_nar("RANKINGS. ADRIAN, 99. BEA, 97. CARLO, 96.\nThen a long gap. Then 38. NOLAN, 61."),
                t_nar("The numbers above yours keep climbing. Yours holds perfectly still. It's very good at it.")
            ]);
            break;
        case "hallclips":
            dlg_start([t_nar("Attendance sheets. You're marked PRESENT on all of them."), t_nar("The handwriting gets less sure every week.")]);
            break;
        case "lockers":
            dlg_start([t_nar("Lockers. One of them is humming. It isn't a fridge. You checked.")]);
            break;
        case "locker38":
            ch1_locker();
            break;
        case "fountain":
            dlg_start([t_nar("You press the button. It prints a receipt."), t_nar("'OUT OF WATER. PLEASE ENROLL AGAIN NEXT SEMESTER.'")]);
            break;
        case "bench":
            dlg_start([t_nar("You sit for a second. The bench is warm, like somebody just got up.")]);
            break;
        case "fountain2":
            dlg_start([t_nar("The fountain runs on ones and zeros. Mostly zeros."), t_nar("There are coins at the bottom. Every wish says the same thing: 'pass'.")]);
            break;
        case "edge":
            dlg_start([t_nar("The grass stops. After that there's nothing, and it goes on for a while.")]);
            break;
        case "bin":
            dlg_start([t_nar("It's full of crumpled first drafts. You recognise a few.")]);
            break;
        case "wet":
            dlg_start([t_nar("CAUTION: WET FLOOR. Under it, in pen: 'same'.")]);
            break;
        case "window":
            if (fl("randy") != "") dlg_start([t_nar("Only your reflection. It moves when you do. You check a few more times than you need to.")]);
            else dlg_start([t_nar("Where the quad should be there's a very large amount of nothing. It's raining in it."), t_nar("Your reflection looks tired. It blinks a little after you do.")]);
            break;
        case "cork":
            dlg_start([
                t_nar("LOST: MOTIVATION. Last seen first year. Reward."),
                t_nar("TUTOR AVAILABLE - A. CRUZ. Somebody crossed out 'available'. It looks like the same pen."),
                t_nar("ORG FAIR! WE NEED YOU! (we really do) - E. Santos")
            ]);
            break;
        // ---------------------------------------------------------------- LAB
        case "screen":
            if (fl("lab") == "") dlg_start([t_nar("hat.exe. For each chair, draw a name. The last line is the output.\nNOLAN NOLAN NOLAN.")]);
            else dlg_start([t_nar("hat.exe. The output says BEA, CARLO, DANA, LUCAS. Then it says NOLAN, once, like anyone else.")]);
            break;
        case "servers":
            dlg_start([t_nar("Warm, loud, and covered in blinking lights. Somebody taped up a sign:\nDO NOT TURN OFF. WE DON'T KNOW WHAT IT DOES.")]);
            break;
        case "pcs":
            dlg_start([t_nar("Every screen is open to somebody's finished project. Every one of them has a comment at the top: '// idk why this works'.")]);
            break;
        case "duck":
            dlg_start([t_nar("A rubber duck sits by the red screen. You're supposed to explain your code to it."), t_nar("It has heard things.")]);
            break;
        // ---------------------------------------------------------------- ORG ROOM
        case "vending":
            if (fl("lucas") == "kicked") dlg_start([t_nar("There's a dent the shape of two shoes. The machine hums respectfully.")]);
            else dlg_start([t_nar("INSERT COIN. INSERT COIN. INSERT COIN.\nUnderneath, in marker: 'it will not give you anything'.")]);
            break;
        case "sofa":
            if (global.g.hp < HP_MAX) {
                global.g.hp = HP_MAX;
                play_sfx(snd_heal, 0.7);
                dlg_start([t_nar("You sit down for one minute. Nobody tells you to get up."), t_nar("HP fully restored.")]);
            } else {
                dlg_start([t_nar("You sit down for one minute. Nobody tells you to get up.")]);
            }
            break;
        case "trophies":
            dlg_start([t_nar("Best Booth. Second Best Booth. 'Participation (Enthusiastic)'.")]);
            break;
        case "table":
            dlg_start([t_nar("Sign-up sheets for twelve committees. The same three names are on all of them.")]);
            break;
        case "boxes":
            dlg_start([t_nar("Boxes of flyers for an event that was supposed to start an hour ago. It has been an hour ago for a while.")]);
            break;
        case "box404":
            dlg_start([t_nar("A box marked 404. It's full of paper slips. They're all blank. That's almost worse.")]);
            break;
        // ---------------------------------------------------------------- ROOM 404, AFTERWARDS
        case "desk404":
            if (fl("randy") == "heard") dlg_start([t_nar("The clearance form is still here. Under the other signatures there's one more: 'Randy. Take your time.'")]);
            else dlg_start([t_nar("The desk is clean. Nineteen years of class records, and the desk is clean.")]);
            break;
        // ---------------------------------------------------------------- MEMORY FRAGMENTS
        case "fragment":
            ch1_fragment();
            break;
    }
}

/// @desc Memory Fragments heal, save, and say something.
function ch1_fragment() {
    var _line = "You don't have to understand everything to deserve a place here.";
    if (room == rClassroom) _line = "Somewhere between deadlines and unfinished dreams, he forgot what made him start.";
    global.g.hp = HP_MAX;
    play_sfx(snd_save, 0.8);
    fx_flash(0.18);
    dlg_start([
        t_nar("\"" + _line + "\""),
        t_act(function() {
            if (g_save()) return [t_nar("HP restored. Memory saved to FILE " + string(global.slot) + ".")];
            return [t_nar("HP restored, but the file could not be written.")];
        })
    ]);
}

// ---------------------------------------------------------------- the locked locker
function ch1_locker() {
    if (fl("locker") != "") {
        dlg_start([t_nar("Locker 38. The note on it has changed. It says: 'WRONG. (but it opened.)'")]);
        return;
    }
    dlg_start([
        t_nar("Locker 38. Yours. There's a note stuck to it in your handwriting."),
        t_nar("'COMBINATION: what you think you're worth.'"),
        t_code("Three digits.", 3, function(_s) {
            if (_s == "061") {
                return [
                    t_act(function() { play_sfx(snd_door, 0.7); }),
                    t_nar("Click."),
                    t_say("NOLAN", "sad", "...I really typed that in."),
                    t_nar("Inside there's one sheet of printer paper, soft from being folded. A program. Eleven lines. It moves a square when you press a key."),
                    t_nar("On the back, in crayon: IT WORKS!!!"),
                    t_act(function() { fl_set("locker", 1); item_add("firstprog"); }),
                    t_nar("You got the FIRST PROGRAM.")
                ];
            }
            if (_s == "404") return [t_nar("The locker laughs. Lockers shouldn't do that.")];
            if (_s == "100") return [t_nar("It doesn't open. Nice try, though. It sounds like it means it.")];
            return [t_act(function() { play_sfx(snd_menu_invalid, 0.6); }), t_nar("It doesn't open. Somehow that's a relief.")];
        })
    ]);
}

// ================================================================================================
// TALKING

function ch1_talk(_npc) {
    actor_look(_npc, oNolan.x, oNolan.y);
    switch (_npc.who) {
        case "MAYA": ch1_talk_maya(); break;
        case "ADRIAN": ch1_talk_adrian(); break;
        case "LUCAS": ch1_talk_lucas(); break;
        case "ELENA": ch1_talk_elena(); break;
        case "RANDY": ch1_talk_randy(); break;
        case "SHADOW": ch1_talk_shadow(_npc.key); break;
    }
}

// ---------------------------------------------------------------- MAYA
function ch1_talk_maya() {
    if (fl("randy") != "") {
        dlg_start([t_say("MAYA", "happy", "You know you can leave, right? The bell rang."), t_say("MAYA", "neutral", "...It's okay if you're not ready. I've got snacks.")]);
        return;
    }
    if (fl("form") == "") {
        dlg_start([t_say("MAYA", "neutral", "Clearance form. Teacher's desk. Big stack of paper, looks disappointed in you.")]);
        return;
    }
    if (fl("sig_maya") == "") {
        if (fl("maya") == "honest") {
            dlg_start([
                t_say("MAYA", "happy", "Give it here."),
                t_nar("She signs with a small drawing of a battery. It's charging."),
                t_act(function() { sig_add("sig_maya", "Maya :)"); }),
                t_say("MAYA", "neutral", "Adrian's in the lab. Lucas and Elena are in the org room."),
                t_say("MAYA", "worried", "And if it gets bad in there, call me. I mean it. I'll hear you."),
                t_say("MAYA", "happy", "Take my notes, too. Page twelve."),
                t_act(function() { item_add("notes"); }),
                t_nar("You got MAYA'S NOTES.")
            ]);
        } else {
            dlg_start([
                t_say("MAYA", "neutral", "Sure."),
                t_nar("She signs it. 'M. Reyes'. Very neat."),
                t_act(function() { sig_add("sig_maya", "M. Reyes"); }),
                t_say("MAYA", "neutral", "Adrian's in the lab. Lucas and Elena are in the org room."),
                t_say("MAYA", "sad", "Good luck with... being tired.")
            ]);
        }
        return;
    }
    if (fl("maya") == "tired") {
        dlg_start([
            t_ask("MAYA", "neutral", "Did you forget something?", ["I'm not just tired.", "No. Never mind."], function(_i) {
                if (_i == 1) return [t_say("MAYA", "neutral", "Okay. I'm here, though. I'm kind of stuck at three o'clock.")];
                fl_set("maya", "honest");
                fl_set("sig_maya", "Maya :)");
                return [
                    t_say("NOLAN", "sad", "I'm not just tired. I said that because it's shorter."),
                    t_say("MAYA", "shock", "..."),
                    t_emote(oMaya, 3),
                    t_say("MAYA", "happy", "There he is."),
                    t_say("MAYA", "neutral", "I would've listened to the long version, you know. I was asking for the long version."),
                    t_nar("She takes the form back, crosses out 'M. Reyes' and draws a battery. It's charging."),
                    t_say("MAYA", "worried", "If it gets bad in there, call me. And take my notes."),
                    t_act(function() { item_add("notes"); }),
                    t_nar("You got MAYA'S NOTES.")
                ];
            })
        ]);
        return;
    }
    dlg_start([t_say("MAYA", "happy", "Still here. Still three o'clock."), t_say("MAYA", "neutral", "You don't have to have the answer. You just have to stay standing long enough to say so.")]);
}

// ---------------------------------------------------------------- ADRIAN
function ch1_talk_adrian() {
    if (fl("randy") != "") {
        dlg_start([t_say("ADRIAN", "neutral", "I turned the rankings off. Nobody asked me to."), t_say("ADRIAN", "happy", "It's very quiet. I might sleep.")]);
        return;
    }
    if (fl("lab") == "") {
        if (fl("met_adrian") == "") {
            fl_set("met_adrian", 1);
            dlg_start([
                t_say("ADRIAN", "neutral", "Don't touch that one. It's compiling."),
                t_say("ADRIAN", "neutral", "Oh. It's you. Thirty-eight."),
                t_say("NOLAN", "neutral", "Nolan."),
                t_say("ADRIAN", "worried", "Right. Nolan. That's what I meant."),
                t_say("ADRIAN", "neutral", "This is the program that runs the hat. It's supposed to draw a random name. It only ever draws yours."),
                t_say("ADRIAN", "worried", "Seven lines. I've been on it for six hours."),
                t_ask("ADRIAN", "worried", "Go ahead. Say something.", ["Want a second pair of eyes?", "You? Six hours?", "Figure it out, number one."], function(_i) {
                    if (_i == 0) return [t_say("ADRIAN", "shock", "I don't usually..."), t_say("ADRIAN", "neutral", "Fine. Yes. Look at it with me.")];
                    if (_i == 1) return [t_say("ADRIAN", "angry", "Yes. Me. Six hours. Say it louder, the servers didn't hear you."), t_say("ADRIAN", "neutral", "...Just look at it.")];
                    return [t_say("ADRIAN", "neutral", "Right. Obviously. I will."), t_nar("He doesn't move. Neither does the cursor."), t_say("ADRIAN", "sad", "...Could you look at it anyway.")];
                }),
                t_act(ch1_lab_puzzle)
            ]);
        } else {
            dlg_start([t_say("ADRIAN", "neutral", "Back for another look?"), t_act(ch1_lab_puzzle)]);
        }
        return;
    }
    if (fl("sig_adrian") == "" && fl("form") != "") {
        dlg_start([t_say("ADRIAN", "neutral", "You need a signature? Here."), t_act(ch1_adrian_signs)]);
        return;
    }
    if (fl("adrian") == "friend") dlg_start([t_say("ADRIAN", "happy", "I told somebody today. That I got stuck. She said 'same'. That was the whole conversation."), t_say("ADRIAN", "neutral", "Remember: the wrong answer is the one he's looking away from.")]);
    else if (fl("adrian") == "kept") dlg_start([t_say("ADRIAN", "neutral", "We never had this conversation."), t_say("ADRIAN", "worried", "...Thanks, though.")]);
    else dlg_start([t_say("ADRIAN", "neutral", "I'm busy.")]);
}

/// @desc Find the line that doesn't belong. Returns steps, so it can be used inside a conversation.
function ch1_lab_puzzle() {
    return [
        t_ask("", "", "hat.exe. One of these lines doesn't belong.\nWhich one do you delete?", [
            "hat = []",
            "for s in students:",
            "    hat.add(s.name)",
            "def draw():",
            "    hat.add('NOLAN')",
            "    shuffle(hat)",
            "    return hat.pop()"
        ], function(_i) {
            if (_i == 4) return ch1_lab_solved();
            fl_set("lab_tries", real("0" + fl("lab_tries")) + 1);
            play_sfx(snd_error, 0.5);
            fx_glitch(0.3);
            var _why = "The compiler makes a sound like a drawer of forks.";
            if (_i == 0) _why = "Without line one there's no hat at all. Tempting.";
            if (_i == 2) _why = "That's the line that lets everybody else in.";
            if (_i == 5) _why = "Now it draws the same name every time on purpose.";
            return [
                t_nar(_why),
                t_ask("ADRIAN", "neutral", "That line's doing its job. Again?", ["Ask him for a hint.", "Try again.", "Later."], function(_j) {
                    if (_j == 0) {
                        return [
                            t_say("ADRIAN", "neutral", "Read it out loud. Not to me. To the duck."),
                            t_nar("You read it to the duck. Make a hat. Put in every student. To draw: add one more name, shuffle, pull."),
                            t_nar("The duck says nothing. It says it very pointedly."),
                            t_act(ch1_lab_puzzle)
                        ];
                    }
                    if (_j == 1) return ch1_lab_puzzle();
                    return [t_say("ADRIAN", "neutral", "It'll be here. So will I, apparently.")];
                })
            ];
        })
    ];
}

function ch1_lab_solved() {
    fl_set("lab", 1);
    play_sfx(snd_win, 0.6);
    return [
        t_nar("You delete line five. Every draw was putting one more NOLAN in the hat.\nIt compiles."),
        t_emote(oAdrian, 0),
        t_say("ADRIAN", "shock", "That's... yes. That's it."),
        t_nar("The screen prints who wrote the line.\n> line 5. author: nolan. 4:04 a.m."),
        t_say("NOLAN", "shock", "I didn't write that."),
        t_say("ADRIAN", "worried", "It's your login. I saw it an hour ago. I didn't know how to bring it up."),
        t_nar("The cursor blinks at you, like it's waiting for you to remember."),
        t_say("ADRIAN", "sad", "Can I ask you something? Don't tell people I got stuck on this."),
        t_say("ADRIAN", "sad", "They won't say 'Adrian got stuck'. They'll say 'so he was never that good'. I haven't slept since the first ranking went up."),
        t_ask("ADRIAN", "worried", "So. Yeah.", ["Everyone gets stuck. Me, constantly.", "Your secret's safe.", "Wow. So you're human."], function(_i) {
            if (_i == 0) {
                fl_set("adrian", "friend");
                return [
                    t_emote(oAdrian, 1),
                    t_say("ADRIAN", "shock", "Constantly?"),
                    t_say("NOLAN", "happy", "I once lost four hours to a semicolon. It was in a comment."),
                    t_say("ADRIAN", "happy", "That's the worst thing I've ever heard. Thank you."),
                    t_say("ADRIAN", "neutral", "Listen. When he asks you something in there, he already knows which answer is wrong. He looks away from it. I'll show you how to spot it."),
                    t_act(ch1_adrian_signs)
                ];
            }
            if (_i == 1) {
                fl_set("adrian", "kept");
                return [
                    t_say("ADRIAN", "neutral", "Okay. Good. Thank you."),
                    t_nar("He slides something across the desk without looking at you."),
                    t_act(function() { item_add("energy"); }),
                    t_nar("You got an ENERGY DRINK."),
                    t_act(ch1_adrian_signs)
                ];
            }
            fl_set("adrian", "mocked");
            return [
                t_emote(oAdrian, 6),
                t_say("ADRIAN", "shock", "..."),
                t_say("ADRIAN", "neutral", "Yeah. Funny."),
                t_act(ch1_adrian_signs)
            ];
        })
    ];
}

function ch1_adrian_signs() {
    if (fl("form") == "" || fl("sig_adrian") != "") return [];
    if (fl("adrian") == "friend") {
        sig_add("sig_adrian", "Adrian C. :|");
        return [t_nar("He signs your form. He tries to draw a smiley face. It comes out like a straight line, but you can tell.")];
    }
    if (fl("adrian") == "kept") {
        sig_add("sig_adrian", "A. Cruz");
        return [t_nar("He signs your form in very small letters.")];
    }
    sig_add("sig_adrian", "CRUZ");
    return [t_nar("He signs your form without looking at it. Or at you.")];
}

// ---------------------------------------------------------------- LUCAS
function ch1_talk_lucas() {
    if (fl("randy") != "") {
        dlg_start([t_say("LUCAS", "happy", "Roomie. Dinner. Not from a machine."), t_say("LUCAS", "neutral", "I'm not asking if you're hungry. I'm asking what time.")]);
        return;
    }
    if (fl("lucas") == "") {
        var _opts = ["Let's kick it together.", "I was busy."];
        if (item_has("coffee")) _opts = ["Let's kick it together.", "I was busy.", "Here. Take my coffee."];
        dlg_start([
            t_emote(oLucas, 0),
            t_say("LUCAS", "happy", "Nolan! My guy. Finally, a witness."),
            t_say("LUCAS", "sad", "This machine took my twenty pesos and my will to live."),
            t_say("LUCAS", "neutral", "You left your light on again, by the way. Four a.m. Typing."),
            t_say("LUCAS", "worried", "I was gonna knock. I had noodles and everything. I just stood there like a guy in a play."),
            t_ask("LUCAS", "neutral", "Anyway. I'm starving. You good?", _opts, function(_i) {
                if (_i == 0) {
                    fl_set("lucas", "kicked");
                    return [
                        t_say("LUCAS", "happy", "On three. One. Two."),
                        t_act(function() { play_sfx(snd_kick, 0.9); fx_shake(5, 0.4); }),
                        t_wait(0.7),
                        t_act(function() { play_sfx(snd_kick, 1, 0.9); fx_shake(7, 0.5); }),
                        t_wait(0.8),
                        t_nar("The machine thinks about it, then gives you everything."),
                        t_act(function() { item_add("energy"); item_add("pandesal"); }),
                        t_nar("You got an ENERGY DRINK and a PANDESAL."),
                        t_say("LUCAS", "happy", "Education is the key, but violence also worked."),
                        t_act(ch1_lucas_signs)
                    ];
                }
                if (_i == 1) {
                    fl_set("lucas", "busy");
                    return [
                        t_say("NOLAN", "neutral", "I was busy."),
                        t_say("LUCAS", "neutral", "Yeah. No. Totally."),
                        t_say("LUCAS", "sad", "Next time I'll just leave them outside the door."),
                        t_act(ch1_lucas_signs)
                    ];
                }
                fl_set("lucas", "coffee");
                item_take("coffee");
                return [
                    t_emote(oLucas, 3),
                    t_say("LUCAS", "shock", "Dude. This is your last one."),
                    t_say("NOLAN", "neutral", "I know."),
                    t_say("LUCAS", "happy", "It's so cold. It's so bad. This is the nicest thing anybody's done for me all semester."),
                    t_say("LUCAS", "neutral", "I'm going to remember this when you're at, like, four HP."),
                    t_act(ch1_lucas_signs)
                ];
            })
        ]);
        return;
    }
    if (fl("sig_lucas") == "" && fl("form") != "") {
        dlg_start([t_say("LUCAS", "happy", "Ooh, paperwork."), t_act(ch1_lucas_signs)]);
        return;
    }
    if (fl("lucas") == "busy") {
        dlg_start([
            t_ask("LUCAS", "neutral", "What's up?", ["Next time, knock.", "Nothing."], function(_i) {
                if (_i == 1) return [t_say("LUCAS", "neutral", "Cool. Cool cool.")];
                fl_set("lucas", "knock");
                return [
                    t_say("NOLAN", "sad", "About the noodles. Next time, knock. Even if I don't answer right away."),
                    t_say("LUCAS", "shock", "..."),
                    t_say("LUCAS", "happy", "I'm gonna knock so loud, man."),
                    t_say("LUCAS", "neutral", "And hey. Whatever's in that room, I've got your back. I'm a thrower. I throw things.")
                ];
            })
        ]);
        return;
    }
    if (fl("lucas") == "coffee" || fl("lucas") == "knock") dlg_start([t_say("LUCAS", "happy", "I've got your back in there. Specifically, I've got snacks, and a good arm.")]);
    else dlg_start([t_say("LUCAS", "happy", "The machine respects us now.")]);
}

function ch1_lucas_signs() {
    if (fl("form") == "" || fl("sig_lucas") != "") return [];
    sig_add("sig_lucas", "LUCAS B!!");
    if (fl("lucas") == "busy") return [t_say("LUCAS", "neutral", "Where do I sign? I'm not mad, I'm hungry. There's a difference. I think.")];
    return [t_nar("He signs your form in letters that don't fit on the line.")];
}

// ---------------------------------------------------------------- ELENA
function ch1_talk_elena() {
    if (fl("randy") != "") {
        dlg_start([t_say("ELENA", "happy", "The fair started. Nobody cried in the storage room. I checked twice."), t_say("ELENA", "neutral", "Go home, Nolan. That's not an assignment.")]);
        return;
    }
    if (fl("elena") == "") {
        dlg_start([
            t_say("ELENA", "neutral", "Nolan. Good. You have arms."),
            t_say("ELENA", "neutral", "Org Fair is in an hour. It's been in an hour for a while."),
            t_say("ELENA", "worried", "I need a poster, an emcee, somebody to carry chairs, and somebody to cry in the storage room. I've got the last one covered."),
            t_ask("ELENA", "neutral", "What can I put you down for?", ["I'll do all of it.", "The poster. Just the poster.", "I can't. Not right now."], function(_i) {
                if (_i == 0) {
                    fl_set("elena", "all");
                    return [
                        t_emote(oElena, 1),
                        t_say("ELENA", "shock", "All of it?"),
                        t_say("ELENA", "worried", "People keep telling me that. I keep believing them."),
                        t_nar("She writes your name four times. You can feel each one land on your shoulders."),
                        t_act(ch1_elena_signs)
                    ];
                }
                if (_i == 1) {
                    fl_set("elena", "one");
                    return [
                        t_emote(oElena, 3),
                        t_say("ELENA", "shock", "Just the poster."),
                        t_say("ELENA", "happy", "Do you know you're the first person today who told me something I can actually plan around?"),
                        t_nar("She writes your name once. There's a little more room around you than before."),
                        t_act(ch1_elena_signs)
                    ];
                }
                fl_set("elena", "no");
                return [
                    t_say("NOLAN", "worried", "I can't. Not right now. I'm sorry."),
                    t_say("ELENA", "neutral", "Okay."),
                    t_say("ELENA", "happy", "That's it. Okay. Thank you for telling me now and not on Friday."),
                    t_say("ELENA", "neutral", "Here. You're not working for it. It's just bread."),
                    t_act(function() { item_add("pandesal"); }),
                    t_nar("You got a PANDESAL."),
                    t_act(ch1_elena_signs)
                ];
            })
        ]);
        return;
    }
    if (fl("sig_elena") == "" && fl("form") != "") {
        dlg_start([t_say("ELENA", "neutral", "Is that a form? I love a form."), t_act(ch1_elena_signs)]);
        return;
    }
    if (fl("elena") == "all") {
        dlg_start([
            t_ask("ELENA", "worried", "You're carrying four things. Are you sure about four things?", ["I can't do all four.", "It's fine."], function(_i) {
                if (_i == 1) return [t_say("ELENA", "neutral", "That's what I say, too. In that exact voice.")];
                fl_set("elena", "one");
                fl_set("sig_elena", "Elena S. (1 poster)");
                return [
                    t_say("NOLAN", "sad", "I can't do all four. I can do the poster."),
                    t_say("ELENA", "happy", "Then do the poster."),
                    t_nar("She crosses your name out three times. It's the best thing anyone has done to your name all day.")
                ];
            })
        ]);
        return;
    }
    if (fl("elena") == "one") dlg_start([t_say("ELENA", "happy", "One poster. I've told everyone. They're very impressed by the number one.")]);
    else dlg_start([t_say("ELENA", "neutral", "Still no? Good. I'm practicing too. Watch: no. No. ...It's hard.")]);
}

function ch1_elena_signs() {
    if (fl("form") == "" || fl("sig_elena") != "") return [];
    if (fl("elena") == "all") sig_add("sig_elena", "Elena S. (x4)");
    else if (fl("elena") == "one") sig_add("sig_elena", "Elena S. (1 poster)");
    else sig_add("sig_elena", "Elena Santos");
    return [t_nar("She signs your form, dates it, and initials the date.")];
}

// ---------------------------------------------------------------- THE SILHOUETTES
function ch1_talk_shadow(_key) {
    var _kind = fl("shadow") == "spared";
    switch (_key) {
        case "a":
            if (_kind) dlg_start([t_say("SHADOW", "", "You sat with one of us."), t_say("SHADOW", "", "Nobody sits with the back row. We talked about it. Quietly.")]);
            else dlg_start([t_say("SHADOW", "", "Is this going to be on the exam?"), t_say("SHADOW", "", "...Is any of it?")]);
            break;
        case "b":
            if (_kind) dlg_start([t_say("SHADOW", "", "I raised my hand today. Only to here."), t_nar("It shows you. It's a start.")]);
            else dlg_start([t_say("SHADOW", "", "I've been nodding since week two."), t_say("SHADOW", "", "I don't know how to stop nodding.")]);
            break;
        case "gate":
            dlg_start([t_say("SHADOW", "", "I'll save you a seat. It's what we're good at.")]);
            break;
        case "seat":
            dlg_start([t_say("SHADOW", "", "We didn't know it either."), t_say("SHADOW", "", "We all thought it was just us.")]);
            break;
    }
}

function ch1_talk_randy() {
    dlg_start([
        t_say("RANDY_BARE", "happy", "Office hours. Ask me something I don't know."),
        t_say("NOLAN", "neutral", "What's for dinner?"),
        t_say("RANDY_BARE", "neutral", "...Excellent. I'll get back to you.")
    ]);
}

// ================================================================================================
// THE STUDENT OUTSIDE ROOM 404 (the first battle)

function ch1_scene_gate() {
    dlg_start([
        t_cam(240, 110),
        t_wait(0.5),
        t_nar("Somebody made of outline is sitting on the steps. They stand up in front of the door when they see you."),
        t_walk(oNolan, 240, 152, 3),
        t_say("SHADOW", "", "You can't go in."),
        t_say("SHADOW", "", "If you go in he'll start. If he starts he'll call someone."),
        t_say("SHADOW", "", "What if it's me?"),
        t_act(function() { battle_start("backrow", ch1_shadow_id("gate"), ch1_after_gate); })
    ]);
}

/// @desc One silhouette in the room, found by its key.
function ch1_shadow_id(_key) {
    var _found = noone;
    with (oShadow) { if (key == _key) _found = id; }
    return _found;
}

function ch1_after_gate(_result) {
    oWorld.want_save = true;
    if (_result == "spared") {
        fl_set("shadow", "spared");
        with (oShadow) { if (key == "gate") { x = 308; y = 114; } }
        dlg_start([
            t_say("SHADOW", "", "You could've just walked past me. People do."),
            t_say("SHADOW", "", "I'm going to sit in there with you. In the back. But I'll be there."),
            t_nar("Across the quad, somebody on a bench looks up.")
        ]);
    } else {
        fl_set("shadow", "beaten");
        with (oShadow) { shown = false; talks = false; x = -200; }
        dlg_start([
            t_nar("It comes apart like chalk. There's nothing left to sign for."),
            t_nar("The bench across the quad is empty now. So is the hall. They saw."),
            t_say("NOLAN", "sad", "...It was in the way."),
            t_nar("Nobody asked.")
        ]);
    }
}

// ================================================================================================
// ROOM 404

function ch1_scene_404() {
    var _s = [
        t_wait(0.9),
        t_nar("It's a lecture hall. It's every lecture hall. All the seats face you."),
        t_cam(180, 130),
        t_walk(oNolan, 180, 168, 3),
        t_wait(0.4),
        t_say("RANDY", "neutral", "Seats.")
    ];
    if (fl("shadow") == "spared") array_push(_s, t_nar("On both sides of you, the rows fill up all at once."), t_say("RANDY", "neutral", "Hm. Full house."));
    else array_push(_s, t_nar("The seats are empty. Every one of them."), t_say("RANDY", "neutral", "Attendance. One."));
    array_push(_s, t_say("RANDY", "neutral", "Form."), t_nar("You hand it over. He reads the signatures out loud."));

    if (fl("sig_maya") != "") {
        if (fl("maya") == "honest") array_push(_s, t_say("RANDY", "neutral", "Reyes. She pressed hard. She meant it."));
        else array_push(_s, t_say("RANDY", "neutral", "Reyes. She signs like someone who wanted to ask you something."));
    }
    if (fl("sig_adrian") != "") {
        if (fl("adrian") == "friend") array_push(_s, t_say("RANDY", "neutral", "Cruz drew a... face. I did not know he could."));
        else if (fl("adrian") == "kept") array_push(_s, t_say("RANDY", "neutral", "Cruz. Neat. Worried."));
        else array_push(_s, t_say("RANDY", "neutral", "Cruz. He tells me you find other people's mistakes very funny. We'll go quickly, then."));
    }
    if (fl("sig_lucas") != "") {
        if (fl("lucas") == "coffee") array_push(_s, t_say("RANDY", "neutral", "Bennett. There is coffee on this."));
        else if (fl("lucas") == "kicked") array_push(_s, t_say("RANDY", "neutral", "Bennett. This smells like a crime against a vending machine."));
        else if (fl("lucas") == "knock") array_push(_s, t_say("RANDY", "neutral", "Bennett. He has written 'KNOCK KNOCK' in the margin. I do not get it."));
        else array_push(_s, t_say("RANDY", "neutral", "Bennett. 'For Nolan, if he's not busy.'"));
    }
    if (fl("sig_elena") != "") {
        if (fl("elena") == "one") array_push(_s, t_say("RANDY", "neutral", "Santos. 'One poster.' Underlined. Good."));
        else if (fl("elena") == "all") array_push(_s, t_say("RANDY", "neutral", "Santos. 'Times four.' You promised everything to everyone. Let's see you move with all that."));
        else array_push(_s, t_say("RANDY", "neutral", "Santos. 'Said no, politely.' Hm."));
    }
    array_push(_s,
        t_say("RANDY", "neutral", "Then we begin. Every name goes in the hat. I draw one. That person stands."),
        t_act(function() { play_sfx(snd_paper, 0.9); }),
        t_say("RANDY", "neutral", "Nolan."),
        t_act(function() { play_sfx(snd_paper, 0.9); }),
        t_say("RANDY", "neutral", "Nolan."),
        t_act(function() { play_sfx(snd_paper, 0.9); fx_glitch(0.4); }),
        t_say("RANDY", "angry", "Nolan. It is always Nolan.")
    );
    if (fl("lab") != "") {
        array_push(_s,
            t_say("NOLAN", "worried", "I fixed that. I took the line out."),
            t_say("RANDY", "neutral", "Out of the program? Or out of the hat?")
        );
    }
    array_push(_s,
        t_say("RANDY", "angry", "Stand up."),
        t_act(function() { battle_start("randy", oRandy.id, ch1_after_randy); })
    );
    dlg_start(_s);
}

function ch1_after_randy(_result) {
    bgm_play(mus_resolve, 2500, 0.8);
    stop_sfx_loop(1500);
    ch1_randy_bare();
    if (_result == "spared") {
        fl_set("randy", "heard");
        dlg_start([
            t_wait(0.6),
            t_say("RANDY_BARE", "sad", "Where did you find that?"),
            t_nar("The slip says RANDY. The paper is nineteen years old."),
            t_say("RANDY_BARE", "neutral", "My first semester, I put my own name in. Fair's fair. If it came up, I'd stand and answer something I didn't know."),
            t_say("RANDY_BARE", "sad", "It never came up. After a while I stopped checking. After a while I started hoping it wouldn't."),
            t_say("RANDY_BARE", "worried", "Nineteen years, waiting for somebody in this room to notice I don't belong in it."),
            t_say("NOLAN", "shock", "...You too?"),
            t_say("RANDY_BARE", "happy", "Every first day. My hands shake. Why do you think I'm always holding the class record?"),
            t_ask("NOLAN", "neutral", "(You're holding the slip. It's his turn to stand.)", ["What bug did you never fix?", "Do you ever know what you're doing?"], function(_i) {
                if (_i == 0) return [t_say("RANDY_BARE", "neutral", "My first job. A payroll system. Every February it paid one man twice."), t_say("RANDY_BARE", "happy", "I don't know why. I still don't know why.")];
                return [t_say("RANDY_BARE", "neutral", "..."), t_say("RANDY_BARE", "happy", "I don't know.")];
            }),
            t_nar("Nobody laughs."),
            t_act(function() {
                if (fl("shadow") == "spared") return [t_say("SHADOW", "", "Me neither."), t_nar("Somebody in the back row said it. Then somebody else does. Then it's most of them.")];
                return [];
            }),
            t_say("RANDY_BARE", "neutral", "Your forty seconds. First week. I remember them."),
            t_say("RANDY_BARE", "sad", "You knew it. I could see it on your face. I should have said 'take your time'. I said 'next'."),
            t_say("RANDY_BARE", "neutral", "So. Take your time, Nolan."),
            t_wait(0.8),
            t_nar("He signs the last line of your form. Then he puts the hat in your hands."),
            t_act(function() { item_add("hat"); }),
            t_nar("You got THE HAT."),
            t_say("RANDY_BARE", "happy", "Put any name you like in it. Or use it for rain."),
            t_act(ch1_leave_404)
        ]);
    } else {
        fl_set("randy", "defeated");
        dlg_start([
            t_wait(0.6),
            t_nar("The hat comes off. It's lighter than it looked."),
            t_say("RANDY_BARE", "worried", "You had the answer, that first week. I should have waited for it."),
            t_say("RANDY_BARE", "sad", "You don't have to say anything. Class dismissed."),
            t_walk(oRandy, 320, 112, 2),
            t_act(function() { with (oRandy) { shown = false; talks = false; x = -200; } play_sfx(snd_door, 0.7); }),
            t_wait(0.8),
            t_nar("You were about to ask him something. The curtain is already still."),
            t_nar("There's one slip left on the floor. You don't pick it up. You can read it from here."),
            t_nar("RANDY."),
            t_nar("The room is very quiet. You won. It feels like being marked present."),
            t_act(ch1_leave_404)
        ]);
    }
}

function ch1_leave_404() {
    fl_set("epilogue", 1);
    goto_room(rQuad, 240, 100, 0);
}

// ================================================================================================
// THE HALLWAY, AFTERWARDS

function ch1_scene_epilogue() {
    fl_set("epilogue", 2);
    bgm_play(mus_resolve, 1200, 0.8);
    var _m = fl("maya") == "honest";
    var _a = fl("adrian") == "friend";
    var _l = fl("lucas") == "coffee" || fl("lucas") == "knock";
    var _e = fl("elena") == "one" || fl("elena") == "no";
    if (_m) ch1_place(222, 150, oMaya);
    if (_l) ch1_place(258, 152, oLucas);
    if (_a) ch1_place(198, 168, oAdrian);
    if (_e) ch1_place(284, 170, oElena);
    var _won = fl("randy") == "defeated";
    var _s = [t_wait(0.8), t_walk(oNolan, 240, 124, 0)];

    if (!_m && !_a && !_l && !_e) {
        array_push(_s, t_nar("The quad is empty. You had a feeling someone might be waiting."), t_say("NOLAN", "sad", "...No. Why would they be."));
    } else if (!_won) {
        if (_m) array_push(_s, t_say("MAYA", "worried", "So? How was it?"), t_say("NOLAN", "neutral", "I said 'I don't know' in front of everybody."), t_say("MAYA", "neutral", "And?"), t_say("NOLAN", "happy", "And then it was just quiet. The good kind."));
        if (_a && fl("asked_why") != "") array_push(_s, t_say("ADRIAN", "neutral", "What did he ask you?"), t_say("NOLAN", "neutral", "Why I was still here."), t_say("ADRIAN", "shock", "Huh. I would've gotten that one wrong."));
        else if (_a) array_push(_s, t_say("ADRIAN", "neutral", "I timed you. It was longer than forty seconds."), t_say("ADRIAN", "happy", "That's a compliment. I'm told I need to say so."));
        if (_l && fl("lucas_threw") != "") array_push(_s, t_say("LUCAS", "happy", "I threw food into a nightmare. I want that on my resume."));
        else if (_l) array_push(_s, t_say("LUCAS", "happy", "I had a whole snack ready to throw and you didn't even need it. Proud. Hungry. Both."));
        if (_e) array_push(_s, t_say("ELENA", "happy", "You look lighter. Did you put something down?"), t_say("NOLAN", "neutral", "I think so. I'm holding a hat, though."));
    } else {
        if (_m) array_push(_s, t_say("MAYA", "worried", "We heard shouting."), t_say("NOLAN", "neutral", "I won."), t_say("MAYA", "sad", "Okay."), t_say("MAYA", "worried", "...Is that what you wanted?"));
        if (_l) array_push(_s, t_say("LUCAS", "worried", "I brought snacks. I kind of thought we'd all be eating them."));
        if (_a) array_push(_s, t_say("ADRIAN", "sad", "He gave me my first A. He looked more relieved than I did."));
        if (_e) array_push(_s, t_say("ELENA", "neutral", "He left his class record on the desk. I'll bring it to him. ...No. I'll ask somebody to come with me."));
    }
    array_push(_s,
        t_wait(0.4),
        t_nar("On your way back through the hall, you pass the window."),
        t_act(function() { oWorld.dark_to = 1; bgm_stop(1800); }),
        t_wait(0.6),
        t_act(function() { oWorld.stinger = 0.01; play_sfx_loop(snd_wind, 0.4, 1200); play_sfx(snd_heartbeat, 0.8); }),
        t_wait(2.4)
    );
    if (_won) {
        array_push(_s,
            t_nar("In the glass, somebody bends down and picks up the hat you left on the floor."),
            t_nar("They put it on. It fits. They have your face."),
            t_say("SELF", "", "THANK YOU FOR GETTING HIM OUT OF THE WAY.")
        );
    } else {
        array_push(_s,
            t_nar("You're holding the hat."),
            t_nar("In the glass, you're wearing it."),
            t_say("SELF", "", "YOU DIDN'T REALLY THINK IT WAS HIS, DID YOU?")
        );
    }
    array_push(_s,
        t_say("SELF", "", "I'VE BEEN PUTTING YOUR NAME IN SINCE THE FIRST WEEK."),
        t_act(function() { play_sfx(snd_eyes, 1); fx_flash(0.5); fx_glitch(1); fx_shake(6, 0.6); oWorld.stinger = 50; }),
        t_wait(1.4),
        t_act(function() {
            fl_set("done", 1);
            stop_sfx_loop(400);
            g_save();
            instance_create_depth(0, 0, 0, oCard);
        })
    );
    dlg_start(_s);
}

function ch1_place(_x, _y, _obj) {
    var _i = instance_create_depth(_x, _y, 0, _obj);
    _i.talks = false;
    actor_look(_i, _x, _y - 20);
}

/// @desc The window: your reflection, a moment before and a moment after it opens its eyes. _k is seconds (50+ = eyes open).
function ch1_draw_stinger(_k, _t) {
    draw_set_colour(make_colour_rgb(8, 5, 20));
    draw_rectangle(0, 0, GW, GH, false);
    draw_set_colour(c_white);
    var _a = (_k >= 50) ? 1 : clamp((_k - 0.4) / 2, 0, 1);
    for (var i = 0; i < 46; i++) {
        var _rx = (i * 97 + floor(_t * 60) * 2) mod GW;
        var _ry = (i * 61 + floor(_t * 420)) mod GH;
        draw_set_alpha(0.16);
        draw_set_colour(COL_CYAN);
        draw_line_width(_rx, _ry, _rx - 2, _ry + 12, 1);
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
    var _open = (_k >= 50);
    var _g = _open ? 0.7 : 0.08;
    draw_sprite_glitched(sStinger, _open ? 1 : 0, 190, 2, 4, _a, _g, 2, 6);
    draw_set_alpha(0.9);
    draw_set_colour(make_colour_rgb(58, 34, 44));
    draw_rectangle(316, 0, 324, GH, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

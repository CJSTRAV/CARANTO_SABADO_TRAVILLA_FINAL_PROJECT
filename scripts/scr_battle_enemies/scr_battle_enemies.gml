/// @desc The enemies of Chapter 1: the student in the back row, and Professor Randy and his hat.

// Where the hat floats when it isn't attacking: in front of him, facing Nolan
#macro HAT_HX 456
#macro HAT_HY 112

function enemy_new(_key) {
    if (_key == "backrow") {
        return {
            key: "backrow", name: "BACK ROW STUDENT", hp: 34, hpmax: 34, cert: 100, cert_name: "NERVES", dmg: 2, bg: 0,
            phase: 1, turn: 0, img: 0, hurt_t: 0, knock: 0, sat: false, waved: false, notes: false, pose: 0, pose_t: 0
        };
    }
    return {
        key: "randy", name: "PROFESSOR RANDY", hp: 130, hpmax: 130, cert: 100, cert_name: "CERTAINTY", dmg: 2, bg: 1,
        phase: 1, turn: 0, img: 0, hurt_t: 0, raised: 0, asked: 0, reach: 0, stood: 0, quiz_n: 0, idk: 0, right: 0, p_turn: 0,
        pose: 0, pose_t: 0, hat_x: BT_EX, hat_y: 92, hat_tx: HAT_HX, hat_ty: HAT_HY, knock: 0, hat_img: 0, hat_t: 0, called: false, rowed: false, hitline: 0, mercy_t: 0
    };
}

/// @desc Lines shown when the battle opens.
function enemy_intro() {
    var _e = global.bt.en;
    if (_e.key == "backrow") {
        return ["BACK ROW STUDENT can't make eye contact.", "FIGHT hurts. ACT talks. MERCY lets go, once someone is ready for it."];
    }
    var _l = ["PROFESSOR RANDY draws your name."];
    if (fl("elena") == "one") array_push(_l, "You only promised one thing today. There's room to move.");
    if (fl("elena") == "all") array_push(_l, "You promised everybody everything. There isn't much room left.");
    return _l;
}

/// @desc The line above the commands at the start of the player's turn.
function enemy_flavor() {
    var _e = global.bt.en;
    if (_e.key == "backrow") {
        if (_e.cert <= 0) return "It's looking at you. Actually at you.";
        if (_e.hp < _e.hpmax * 0.5) return "Its outline is getting thin.";
        return choose("It's pretending to take notes.", "It nods. Nobody asked it anything.", "Smells like dry-erase marker.");
    }
    if (_e.phase == 1) return choose("The hat casts more shadow than it should.", "Chalk dust. It smells like first week.", "He checks his watch. It says three.");
    if (_e.phase == 2) return choose("The board is full of your name.", "Forty seconds feel closer than they were.", "He's waiting. He's good at waiting.");
    if (_e.reach == 0) return "The hat is open. It's deeper than a hat.";
    if (_e.reach < 3) return choose("There are more slips down there. A lot more.", "The hat is trying very hard to look like a hat.");
    if (_e.cert <= 0) return "It's just a hat now. He's just a man.";
    return "One more.";
}

// ================================================================================================
// ACT

function enemy_acts() {
    var _e = global.bt.en;
    if (_e.key == "backrow") return ["CHECK", "SIT WITH THEM", "WAVE", "COMPARE NOTES"];
    var _a = [];
    if (_e.phase < 3) _a = ["CHECK", "RAISE HAND", "ASK", "STAND STRAIGHT"];
    else _a = ["CHECK", "REACH IN", "CALL TO HIM", "STAND STRAIGHT"];
    if (fl("maya") == "honest" && !_e.called) array_push(_a, "CALL MAYA");
    if (fl("shadow") == "spared" && !_e.rowed && _e.phase >= 2) array_push(_a, "BACK ROW");
    return _a;
}

/// @desc Do an ACT. Returns the lines to show. A line is text, or [speaker, text].
function enemy_act(_name) {
    var _e = global.bt.en;
    if (_e.key == "backrow") {
        switch (_name) {
            case "CHECK": return ["BACK ROW STUDENT. 34 HP. Came to every class. Remembers being there for about half of them."];
            case "SIT WITH THEM":
                if (_e.sat) return ["You're already sitting. It's a good floor."];
                _e.sat = true;
                cert_down(55);
                return ["You put the blade away and sit down on the floor, right there across from them. Neither of you says anything.", "It's the most comfortable silence of the semester."];
            case "WAVE":
                if (_e.waved) return ["You wave again. It's less good the second time."];
                _e.waved = true;
                cert_down(25);
                return ["You wave. It checks behind itself to see who you mean."];
            case "COMPARE NOTES":
                if (_e.notes) return ["You look at the cats some more."];
                _e.notes = true;
                cert_down(50);
                return ["You show it your notes. From page three on they're a drawing of a cat.", ["SHADOW", "...Mine too."]];
        }
        return ["Nothing happens."];
    }

    switch (_name) {
        case "CHECK":
            if (_e.phase == 3) return ["THE HAT. It isn't in the faculty directory. It throws back whatever you put in it."];
            return ["PROFESSOR RANDY. CS 101, nineteen years. Nobody has ever seen him take the hat off.", "The more certain he is about you, the harder this gets. Change his mind."];
        case "RAISE HAND":
            _e.raised++;
            cert_down((_e.raised == 1) ? 10 : 7);
            if (_e.raised == 1) return ["You raise your hand. He looks at it like it's a typo.", ["RANDY", "...Yes?"], "You hadn't planned past this part."];
            if (_e.raised == 2) return ["You raise your hand higher.", ["RANDY", "You have a question, or an arm?"]];
            return ["You keep your hand up. It shakes. You keep it up."];
        case "ASK":
            _e.asked++;
            cert_down((_e.asked <= 3) ? 10 : 6);
            if (_e.asked == 1) return ["You ask what happens if you get it wrong.", ["RANDY", "Then you get it wrong. In front of people. That is what happens."], ["RANDY", "...It is not usually fatal."]];
            if (_e.asked == 2) return ["You ask if he's ever gotten one wrong.", ["RANDY", "We are not discussing me."], "The hat twitches."];
            if (_e.asked == 3) return ["You ask whose name he put in first.", ["RANDY", "..."], "For a second he isn't looking at you. He's looking up, at the brim."];
            return ["You ask to go to the restroom.", ["RANDY", "That one, you can have."], "Neither of you moves."];
        case "STAND STRAIGHT":
            _e.stood++;
            global.bt.guard = true;
            cert_down(5);
            return ["You stand up straight. Your knees have opinions. You overrule them.", "Hits hurt half as much this turn."];
        case "CALL MAYA":
            _e.called = true;
            cert_down(6);
            global.g.hp = min(HP_MAX, global.g.hp + 12);
            play_sfx(snd_heal, 0.8);
            return ["You say her name out loud. The door rattles.", ["MAYA", "Page twelve, dummy!"], "You breathe. You get 12 HP back."];
        case "BACK ROW":
            _e.rowed = true;
            cert_down(10);
            play_sfx(snd_step, 0.8, 0.7);
            return ["You look behind you. Every silhouette has its hand up.", ["SHADOW", "We have a question too."], "The professor loses his place."];
        case "CALL TO HIM":
            cert_down(6);
            if (_e.reach >= 2) return ["You say his name. Not 'Professor'. Just 'Randy'.", ["RANDY_BARE", "...Nobody's called on me in a while."]];
            return ["You call to him. The hat answers instead.", ["HAT", "HE'S BUSY."]];
        case "REACH IN":
            if (_e.reach >= 3) return ["There's nothing else in there. You check the lining. It's just lining."];
            _e.reach++;
            play_sfx(snd_paper, 0.9);
            cert_down(40);
            if (_e.reach == 1) {
                var _l = ["You put your arm in up to the elbow. It's all paper. You pull out a slip.", "NOLAN."];
                if (fl("lab") != "") array_push(_l, "You know this handwriting. You saw it at 4:04 in the morning.");
                return _l;
            }
            if (_e.reach == 2) return ["Up to the shoulder. You pull out a handful.", "NOLAN. NOLAN. NOLAN. NOLAN. The ink on the last one is still wet.", ["HAT", "THAT'S ALL THERE IS. THAT'S ALL THERE EVER WAS."]];
            fx_flash(0.6);
            fx_glitch(0.6);
            play_sfx(snd_mercy, 0.9);
            return ["You stop pulling out your own name. You reach past it. All the way down.", "There's one slip at the bottom that isn't yours. The paper is soft and yellow.", "RANDY.", ["HAT", "PUT THAT BACK."], "It sounds smaller."];
    }
    return ["Nothing happens."];
}

/// @desc MERCY before the enemy is ready.
function enemy_mercy_early() {
    var _e = global.bt.en;
    if (_e.key == "backrow") return ["You try to let it go. It isn't sure you mean it yet. Try an ACT first."];
    _e.mercy_t++;
    if (_e.mercy_t <= 2) cert_down(6);
    if (_e.phase == 3) return ["You tell him it's okay. The hat laughs with all of its teeth.", "He can't hear you under there. Not yet."];
    return [["RANDY", "Mercy is turned in at the end of the term. This is early."], "He writes it down anyway."];
}

/// @desc Extra effect of using an item in front of an enemy.
function enemy_item(_id) {
    var _e = global.bt.en;
    if (_e.key == "randy" && _id == "firstprog") {
        cert_down(12);
        return [["RANDY", "...You wrote that? At eight?"], "The hat doesn't have a slip for this."];
    }
    return [];
}

// ================================================================================================
// WHAT CHANGES BETWEEN TURNS

/// @desc Runs after the player's action. Returns lines when the enemy moves to its next phase.
function enemy_transition() {
    var _e = global.bt.en;
    if (_e.key != "randy") return [];
    var _hp = _e.hp / _e.hpmax;
    if (_e.phase == 1 && (_e.cert <= 66 || _hp <= 0.66)) {
        _e.phase = 2;
        _e.p_turn = 0;
        _e.dmg = 3;
        _e.cert = min(_e.cert, 66);
        fx_shake(4, 0.5);
        play_sfx(snd_bell, 0.5);
        return [["RANDY", "Enough. We are past attendance."], ["RANDY", "Recitation. I ask. You stand where your answer is."], (fl("adrian") == "friend") ? "Adrian's trick: the wrong answer is the one he won't look at." : "Every question has a corner that says I DON'T KNOW. Nobody ever stands there."];
    }
    if (_e.phase == 2 && (_e.cert <= 33 || _hp <= 0.33)) {
        _e.phase = 3;
        _e.p_turn = 0;
        _e.dmg = 3;
        _e.cert = min(_e.cert, 33);
        _e.name = "THE HAT";
        _e.hat_x = BT_EX;
        _e.hat_y = 92;
        bgm_jump(BOSS_BREAK, 500);             // the track falls quiet, then comes back with the hat
        bgm_loop_points(BOSS_LOOP_A, BOSS_LOOP_B);
        play_sfx(snd_hatlaugh, 0.9);
        fx_flash(0.6);
        fx_glitch(1);
        fx_shake(7, 0.9);
        var _l = [["RANDY", "That's... that is enough for today. I think that's..."], "The hat does not think that's enough for today.", "It lifts itself off his head. He blinks, like somebody turned the lights on.", ["HAT", "FORTY STUDENTS. FORTY SLIPS. ALL OF THEM YOU."]];
        array_push(_l, "It floats between the two of you. Behind it, he's holding his head.");
        return _l;
    }
    return [];
}

/// @desc Help from friends at the start of the player's turn. Returns lines (or none).
function enemy_turn_start() {
    var _bt = global.bt;
    var _e = _bt.en;
    if (_e.key != "randy") return [];
    var _l = [];
    if (_bt.lucas_line) {
        _bt.lucas_line = false;
        fl_set("lucas_threw", 1);
        global.g.hp = min(HP_MAX, global.g.hp + 10);
        play_sfx(snd_heal, 0.8);
        return ["You should have gone down. Something hits you in the back of the head. It's bread.", ["LUCAS", "FOUR HP! I CALLED IT! EAT THAT!"], "You eat it. +10 HP."];
    }
    if (fl("lucas") == "knock" && !_bt.used_lucas && global.g.hp <= 8) {
        _bt.used_lucas = true;
        fl_set("lucas_threw", 1);
        global.g.hp = min(HP_MAX, global.g.hp + 8);
        play_sfx(snd_heal, 0.8);
        return ["KNOCK KNOCK KNOCK.", ["LUCAS", "I'm not coming in! I'm just throwing this!"], "A cup of noodles slides across the floor. +8 HP."];
    }
    if (_bt.react != "") {
        var _r = _bt.react;
        _bt.react = "";
        if (_r == "right") {
            _e.right++;
            cert_down(6);
            if (_e.right == 1) return [["RANDY", "Correct. ...You knew that."], "You did know that."];
            return [["RANDY", "Correct."]];
        }
        if (_r == "idk") {
            _e.idk++;
            cert_down((_e.idk == 1) ? 12 : 7);
            if (_e.idk == 1) {
                _l = ["'I don't know,' you say. Out loud. In a room.", ["RANDY", "..."], ["RANDY", "That is... a complete sentence."]];
                if (fl("shadow") == "spared") array_push(_l, ["SHADOW", "(He said it. He just SAID it.)"]);
                return _l;
            }
            return ["'I don't know.' It's easier the second time.", ["RANDY", "Noted. In pen."]];
        }
        if (_r == "wrong") return [["RANDY", "No."], "You're still standing, though. Huh."];
    }
    return _l;
}

// ================================================================================================
// ATTACKS

/// @desc Choose the enemy's next attack: what it says, how long it lasts and how big the arena is.
function enemy_pick_attack() {
    var _e = global.bt.en;
    var _a = { id: "", t: 0, dur: 6, n: 0, next: 0.3, w: 160, h: 124, cx: 320, cy: (_e.key == "randy" && _e.phase == 3) ? 146 : 136, who: "", line: "", data: undefined, dmg: _e.dmg };
    if (_e.key == "backrow") {
        _a.id = ((_e.turn mod 2) == 0) ? "eyes" : "marks";
        _a.who = "SHADOW";
        _a.dur = 5;
        _a.line = choose("Don't look. If I don't look, he can't see me.", "What page are we on? What page has it been?", "Please don't call on me.");
        if (_e.cert <= 0) { _a.line = "...Are you leaving now?"; _a.dur = 2.5; }
        return _a;
    }

    _a.who = (_e.phase == 3) ? "HAT" : "RANDY";
    var _order;
    if (_e.phase == 1) _order = ["chalk", "slips", "tree", "rulers", "erasers"];
    else if (_e.phase == 2) _order = ["quiz", "sort", "pen", "tree", "braces", "quiz", "erasers"];
    else _order = ["slam", "tree", "sweep", "braces", "quiz", "balls", "pen", "orbit"];
    if (fl("maya") == "tired" && _e.phase >= 2) array_insert(_order, 1, "tired");
    _a.id = _order[_e.p_turn mod array_length(_order)];
    if (_e.phase == 3 && _e.reach >= 3) {
        _a.id = "last";
        _a.dur = 4.5;
        _a.line = "PUT IT BACK. PUT IT BACK. PUT IT BACK.";
    }
    switch (_a.id) {
        case "chalk": _a.line = "Eyes on the board."; break;
        case "slips": _a.line = "Attendance is not optional. Nolan. Nolan. Nolan. Nolan."; _a.dur = 6.5; break;
        case "rulers": _a.line = "Stay within the margins."; _a.dur = 7; break;
        case "erasers": _a.line = "We will simply start over."; _a.dur = 6.4; break;
        case "pen": _a.line = "Let us see what needs correcting."; _a.dur = 6.6; break;
        case "tired": _a.line = (_e.phase == 3) ? "WHAT WAS IT YOU TOLD HER?" : "Ms. Reyes asked how you were. What was it you said?"; _a.dur = 6.4; break;
        case "slam": _a.line = "PUT YOUR HAND DOWN."; _a.dur = 7.4; break;
        case "sweep": _a.line = "PICK A NAME. ANY NAME."; _a.dur = 6.5; break;
        case "balls": _a.line = "FIRST DRAFT. SECOND DRAFT. THIRD DRAFT."; _a.dur = 7; break;
        case "orbit": _a.line = "THIRTY-EIGHTH. THIRTY-EIGHTH. THIRTY-EIGHTH."; _a.dur = 7; break;
        case "sort":
            _a.line = "Smallest to largest. Do keep up.";
            _a.dur = 8;
            _a.w = 208;
            _a.h = 128;
            break;
        case "braces":
            _a.line = (_e.phase == 3) ? "EVERYTHING YOU OPEN, I CLOSE." : "Every brace you open must be closed.";
            _a.dur = 6.6;
            break;
        case "tree":
            _a.line = (_e.phase == 3) ? "LEFT. RIGHT. WRONG." : ((_e.phase == 1) ? "Traverse this. I will only show you once." : "Traversal. Same rules, deeper tree.");
            _a.dur = 999;                         // it ends itself
            _a.w = 304;
            _a.h = 146;
            _a.dmg = _e.dmg + 1;
            _a.data = tree_new(_e.phase);
            break;
        case "quiz":
            _a.data = quiz_new(_e.quiz_n, _e.phase);
            _e.quiz_n++;
            _a.line = _a.data.q;
            _a.dur = _a.data.limit + 1.1;
            _a.w = 288;
            _a.h = 104;
            _a.cx = 320;
            _a.dmg = 4;
            break;
    }
    // how much you promised Elena is how much room you have
    if (_a.id != "quiz" && _a.id != "tree" && _a.id != "sort") {
        if (fl("elena") == "one") { _a.w = round(_a.w * 1.2); _a.h = round(_a.h * 1.1); }
        if (fl("elena") == "all") { _a.w = round(_a.w * 0.82); _a.h = round(_a.h * 0.85); }
    }
    _e.p_turn++;
    return _a;
}

/// @desc A recitation question. Three columns: the right answer, a wrong one, and I DON'T KNOW (always safe).
function quiz_new(_n, _phase) {
    var _q;
    if (_phase == 3) {
        _q = (fl("lab") != "") ? { q: "WHO KEEPS PUTTING YOUR NAME IN HERE?", good: "ME", bad: "RANDY" } : { q: "WHO KEEPS PUTTING YOUR NAME IN HERE?", good: "", bad: "RANDY" };
    } else {
        switch (_n) {
            case 0: _q = { q: "Array of ten. What is the first index?", good: "0", bad: "1" }; break;
            case 1: _q = { q: "while (true). When does it stop?", good: "NEVER", bad: "SOON" }; break;
            case 2:
                _q = { q: "Why are you still here?", good: "", bad: "???" };
                fl_set("asked_why", 1);
                break;
            case 3: _q = { q: "One equals sign. What does it do?", good: "ASSIGN", bad: "COMPARE" }; break;
            default: _q = { q: "You fix one bug. How many are left?", good: "MORE", bad: "NONE" }; break;
        }
    }
    var _cols = ["idk", "good", "bad"];
    if (_q.good == "") _cols = ["idk", "bad", "bad"];
    // shuffle the three columns
    for (var i = 2; i > 0; i--) {
        var _j = irandom(i);
        var _tmp = _cols[i];
        _cols[i] = _cols[_j];
        _cols[_j] = _tmp;
    }
    var _limit = 4.6;
    if (fl("adrian") == "mocked") _limit = 3.3;
    return { q: _q.q, good: _q.good, bad: _q.bad, cols: _cols, limit: _limit, done: false, hint: (fl("adrian") == "friend") };
}

/// @desc Put the enemy in a pose for a moment.
function enemy_pose(_img, _sec) {
    var _e = global.bt.en;
    _e.pose = _img;
    _e.pose_t = _sec;
}

/// @desc Spawn the current attack's projectiles.
function enemy_attack_step(_a, _dt) {
    var _bt = global.bt;
    var _e = _bt.en;
    var _cx = _bt.acx;
    var _cy = _bt.acy;
    var _last = (_a.t > _a.dur - 1.3);      // stop spawning near the end
    var _b;

    // everything you promised Elena comes along
    if (_e.key == "randy" && fl("elena") == "all" && _a.id != "quiz" && _a.id != "tree" && !_last) {
        _bt.todo_t -= _dt;
        if (_bt.todo_t <= 0) {
            _bt.todo_t = 1.3;
            _b = bul_add("line", sBul_Todo, random_range(_bt.ax0 + 8, _bt.ax1 - 8), _bt.ay0 - 24, 0, 84, 8);
            _b.vrot = random_range(-60, 60);
        }
    }

    _a.next -= _dt;
    switch (_a.id) {
        // ------------------------------------------------------------ the back row
        case "eyes":
            if (_a.next <= 0 && !_last) {
                _a.next = 0.5;
                _b = bul_add("word", sBul_Eye, 492, 0, -125, 0, 8);
                _b.kind = "line";
                _b.y = random_range(_bt.ay0 + 8, _bt.ay1 - 8);
                enemy_pose(((_a.n mod 2) == 0) ? 2 : 3, 0.35);
                _b.vy = (_bt.sy - _b.y) * 0.12;
                _a.n++;
                play_sfx(snd_throw, 0.2, 1.3);
            }
            for (var i = 0; i < array_length(_bt.buls); i++) _bt.buls[i].img = ((floor(_bt.buls[i].t * 3 + _bt.buls[i].seed) mod 4) == 0) ? 1 : 0;
            break;
        case "marks":
            if (_a.next <= 0 && !_last) {
                _a.next = 0.42;
                _b = bul_add("sway", sBul_Q, random_range(_bt.ax0 + 10, _bt.ax1 - 10), _bt.ay0 - 26, 0, 88, 8);
                _b.rad = 14;
            }
            break;

        // ------------------------------------------------------------ Professor Randy
        case "chalk":
            if (_a.next <= 0 && !_last) {
                _a.n++;
                _a.next = 0.66;
                enemy_pose(((_a.n mod 2) == 0) ? 5 : 4, 0.5);
                var _dir = point_direction(500, 166, _bt.sx, _bt.sy);
                var _fan = ((_a.n mod 3) == 0) ? 1 : 0;
                for (var i = -_fan; i <= _fan; i++) {
                    _b = bul_add("line", sBul_Chalk, 500, 166, lengthdir_x(205, _dir + i * 17), lengthdir_y(205, _dir + i * 17), 6);
                    _b.rot = _dir + i * 17;
                }
                play_sfx(snd_throw, 0.4, random_range(0.9, 1.1));
            }
            break;
        case "slips":
            if (_a.next <= 0 && !_last) {
                _a.next = 0.27;
                _a.n++;
                if ((_a.n mod 8) == 1) { enemy_pose(6, 0.6); play_sfx(snd_paper, 0.3); }
                _b = bul_add("sway", sBul_Slip, random_range(_bt.ax0 + 6, _bt.ax1 - 6), _bt.ay0 - 24, 0, random_range(84, 112), 10);
                _b.rad = random_range(8, 22);
            }
            break;
        case "rulers":
            if (_a.next <= 0 && _a.t < _a.dur - 2.4) {
                _a.next = 1.2;
                enemy_pose(((_a.n mod 2) == 0) ? 8 : 9, 0.6);
                play_sfx(snd_swing, 0.5);
                var _h = _bt.ay1 - _bt.ay0;
                var _gap = 46;
                var _gy = random_range(10, _h - _gap - 10);
                if (_a.n > 0 && abs(_gy - _a.data) < 24) _gy = (_gy + _h * 0.45) mod (_h - _gap - 10);
                _a.data = _gy;
                _b = bul_add("ruler", -1, _bt.ax1 + 20, _bt.ay0, -112, 0, 0);
                _b.y0 = _bt.ay0;
                _b.h = _gy;
                _b = bul_add("ruler", -1, _bt.ax1 + 20, _bt.ay0, -112, 0, 0);
                _b.y0 = _bt.ay0 + _gy + _gap;
                _b.h = _h - _gy - _gap;
                _a.n++;
            }
            break;
        case "erasers":
            if (_a.next <= 0 && !_last) {
                _a.next = (_e.phase == 1) ? 1.15 : 0.95;
                _a.n++;
                enemy_pose(((_a.n mod 2) == 0) ? 5 : 4, 0.5);
                _b = bul_add("bomb", sBul_Eraser, 500, 160, 0, 0, 0);
                _b.tx = clamp(_bt.sx + random_range(-34, 34), _bt.ax0 + 14, _bt.ax1 - 14);
                _b.ty = clamp(_bt.sy + random_range(-28, 28), _bt.ay0 + 14, _bt.ay1 - 14);
                _b.warn = 0.45;
                play_sfx(snd_throw, 0.4, 0.8);
            }
            break;
        case "pen":
            if (_a.next <= 0 && !_last) {
                _a.next = 0.82;
                enemy_pose(9, 0.4);
                var _hz = ((_a.n mod 2) == 0);
                bul_laser(_hz, _hz ? _bt.sy : _bt.sx, 0.62);
                if ((_a.n mod 3) == 2) bul_laser(!_hz, _hz ? random_range(_bt.ax0 + 12, _bt.ax1 - 12) : random_range(_bt.ay0 + 12, _bt.ay1 - 12), 0.62);
                _a.n++;
            }
            break;
        case "tired":
            if (_a.next <= 0 && !_last) {
                _a.next = 0.95;
                _b = bul_add("word", -1, _bt.ax1 + 70, _cy, -112, 0, 0);
                _b.txt = choose("JUST TIRED", "I'M FINE", "IT'S NOTHING", "JUST TIRED");
                _b.w = string_length(_b.txt) * 12;
                _b.y0 = _bt.ay0 + 18 + ((_a.n * 41) mod max(1, (_bt.ay1 - _bt.ay0 - 36)));
                _b.y = _b.y0;
                _a.n++;
                play_sfx(snd_text, 0.5, 0.5);
            }
            break;
        case "quiz":
            quiz_step(_a, _dt);
            break;
        case "tree":
            tree_step(_a, _dt);
            break;
        case "sort":
            sort_step(_a, _dt);
            if (_a.next <= 0 && !_last && _a.t > 1.2) {      // semicolons chase you down into the gaps
                _a.next = 0.62;
                _b = bul_add("line", sBul_Semi, clamp(_bt.sx + random_range(-14, 14), _bt.ax0 + 8, _bt.ax1 - 8), _bt.ay0 - 24, 0, 128, 6);
            }
            break;
        case "braces":
            if (_a.next <= 0 && !_last) {
                _a.next = 0.74;
                _a.n++;
                enemy_pose(((_a.n mod 2) == 0) ? 4 : 5, 0.4);
                var _side_on = ((_a.n mod 3) != 0);
                braces_add(_side_on, _side_on ? _bt.sy : _bt.sx);
                if ((_a.n mod 4) == 0) braces_add(_side_on, _side_on ? random_range(_bt.ay0 + 16, _bt.ay1 - 16) : random_range(_bt.ax0 + 16, _bt.ax1 - 16));
                play_sfx(snd_warn, 0.35);
            }
            break;

        // ------------------------------------------------------------ the hat
        case "slam":
            // it hovers over you, locks on, drops, and throws slips sideways
            var _cyc = _a.t mod 1.95;
            if (_a.t < _a.dur - 1.5) {
                if (_cyc < 0.7) {
                    _e.hat_tx = clamp(_bt.sx, _bt.ax0 + 30, _bt.ax1 - 30);
                    _e.hat_ty = _bt.ay0 - 30;
                    _a.data = 0;
                } else if (_cyc < 1.2) {
                    _e.hat_img = 4;
                    if (_a.data == 0) { _a.data = 1; play_sfx(snd_warn, 0.5); }
                } else if (_cyc < 1.6) {
                    _e.hat_ty = _bt.ay1 - 16;
                    _e.hat_y = min(_bt.ay1 - 16, _e.hat_y + 900 * _dt);
                    _e.hat_img = 7;
                    if (_a.data == 1 && _e.hat_y >= _bt.ay1 - 18) {
                        _a.data = 2;
                        play_sfx(snd_boom, 0.7);
                        fx_shake(5, 0.3);
                        for (var i = 0; i < 4; i++) {
                            var _d1 = 14 + i * 21;
                            _b = bul_add("line", sBul_Slip, _e.hat_x, _bt.ay1 - 12, lengthdir_x(132, _d1), lengthdir_y(132, _d1), 9);
                            _b.vrot = 160;
                            _b = bul_add("line", sBul_Slip, _e.hat_x, _bt.ay1 - 12, lengthdir_x(132, 180 - _d1), lengthdir_y(132, 180 - _d1), 9);
                            _b.vrot = -160;
                        }
                    }
                    if (abs(_bt.sx - _e.hat_x) < 40 && abs(_bt.sy - _e.hat_y) < 22) battle_hurt(_a.dmg);
                }
            } else {
                _e.hat_tx = HAT_HX;
                _e.hat_ty = HAT_HY;
            }
            break;
        case "sweep":
            _e.hat_tx = _cx;
            _e.hat_ty = _bt.ay0 - 26;
            _e.hat_img = 5;
            if (_a.next <= 0 && !_last && _a.t > 0.5) {
                _a.next = 0.15;
                _a.n++;
                var _ang = 270 + sin(_a.t * 2.3) * 64;
                if ((_a.n mod 2) == 0) _ang = 270 - sin(_a.t * 2.3 + 0.8) * 64;
                _b = bul_add("line", sBul_Slip, _e.hat_x, _bt.ay0 - 14, lengthdir_x(142, _ang), lengthdir_y(142, _ang), 8);
                _b.rot = _ang + 90;
                if ((_a.n mod 4) == 0) play_sfx(snd_paper, 0.2, 1.3);
            }
            break;
        case "balls":
            _e.hat_tx = 470;
            _e.hat_ty = 116;
            if (_a.next <= 0 && !_last) {
                _a.next = 0.78;
                _a.n++;
                _e.hat_img = 4;
                var _side = ((_a.n mod 2) == 0);
                _b = bul_add("home", sBul_Ball, _side ? 448 : _cx + random_range(-60, 60), _side ? 118 : _bt.ay0 - 24, _side ? -116 : 0, _side ? 20 : 104, 7);
                _b.on = 1.7;
                _b.life = 4.2;
                play_sfx(snd_throw, 0.4, 0.8);
            }
            break;
        case "orbit":
            _e.hat_tx = _cx;
            _e.hat_ty = _bt.ay0 - 28;
            if (_a.next <= 0 && _a.t < _a.dur - 2.3) {
                _a.next = 1.35;
                _a.n++;
                _e.hat_img = 5;
                play_sfx(snd_paper, 0.4);
                var _gapa = point_direction(_cx, _cy, _bt.sx, _bt.sy) + random_range(70, 200);
                for (var i = 0; i < 15; i++) {
                    var _oa = i * 24;
                    if (abs(angle_difference(_oa, _gapa)) < 37) continue;
                    _b = bul_add("orbit", sBul_Slip, _cx, _cy, -66, 0, 8);
                    _b.ang = _oa;
                    _b.rad = 128;
                    _b.vrot = ((_a.n mod 2) == 0) ? 34 : -34;
                    _b.life = 4;
                }
            }
            break;
        case "last":
            // it has nothing left to throw but one slip, and that one isn't aimed at anybody
            _e.hat_tx = _cx;
            _e.hat_ty = _bt.ay0 - 26;
            _e.hat_img = 7;
            if (_a.n == 0 && _a.t > 0.8) {
                _a.n = 1;
                _b = bul_add("sway", sBul_SlipGold, _cx, _bt.ay0 - 10, 0, 42, 0);
                _b.rad = 26;
                _b.r = -100;
                play_sfx(snd_paper, 0.6);
            }
            // catch it
            for (var i = array_length(_bt.buls) - 1; i >= 0; i--) {
                if (point_distance(_bt.sx, _bt.sy, _bt.buls[i].x, _bt.buls[i].y) < 18) {
                    array_delete(_bt.buls, i, 1);
                    global.g.hp = min(HP_MAX, global.g.hp + 5);
                    play_sfx(snd_heal, 0.8);
                    array_push(_bt.pops, { txt: "+5", x: _bt.sx, y: _bt.sy - 20, t: 0, col: COL_CYAN });
                }
            }
            break;
    }
}

/// @desc A pair of braces that wait at the walls, then snap shut on a line. _horiz: closing from left and right.
function braces_add(_horiz, _pos) {
    var _bt = global.bt;
    for (var i = 0; i < 2; i++) {
        var _b = bul_add("brace", sBul_Brace, _pos, _pos, 0, 0, 9);
        _b.img = i;
        _b.horiz = _horiz;
        _b.warn = 0.5;
        if (_horiz) {
            _b.x = (i == 0) ? _bt.ax0 + 8 : _bt.ax1 - 8;
            _b.y = clamp(_pos, _bt.ay0 + 14, _bt.ay1 - 14);
            _b.vx = (i == 0) ? 330 : -330;
        } else {
            _b.x = clamp(_pos, _bt.ax0 + 14, _bt.ax1 - 14);
            _b.y = (i == 0) ? _bt.ay0 + 8 : _bt.ay1 - 8;
            _b.vy = (i == 0) ? 330 : -330;
            _b.rot = -90;
        }
    }
}

// ------------------------------------------------------------------------------------------------
// BUBBLE SORT: columns grow from the floor and swap with their neighbours until they're in order.

function sort_step(_a, _dt) {
    var _bt = global.bt;
    if (_a.data == undefined) {
        var _v = [1, 2, 3, 4, 5, 6, 7, 8];
        for (var i = 7; i > 0; i--) {
            var _j = irandom(i);
            var _tmp = _v[i];
            _v[i] = _v[_j];
            _v[_j] = _tmp;
        }
        _a.data = { v: _v, i: 0, stop: 7, swap: false, k: 0, grow: 0, done: false };
        play_sfx(snd_boom, 0.4, 1.3);
    }
    var _d = _a.data;
    _d.grow = min(1, _a.t / 0.9);
    if (_a.t > 1.1 && !_d.done) {
        _d.k += _dt / 0.27;                           // one comparison
        if (_d.k >= 1) {
            if (_d.swap) {
                var _s = _d.v[_d.i];
                _d.v[_d.i] = _d.v[_d.i + 1];
                _d.v[_d.i + 1] = _s;
            }
            _d.k = 0;
            _d.i++;
            if (_d.i >= _d.stop) {
                _d.i = 0;
                _d.stop--;
                if (_d.stop <= 0) _d.done = true;
            }
            if (!_d.done) {
                _d.swap = (_d.v[_d.i] > _d.v[_d.i + 1]);
                play_sfx(snd_slider, 0.5, 0.6 + _d.v[_d.i] * 0.12);
            }
        } else if (_d.k <= _dt / 0.27) {
            _d.swap = (_d.v[_d.i] > _d.v[_d.i + 1]);
        }
    }
    if (_d.grow < 1) return;                          // still rising: only a warning
    for (var i = 0; i < 8; i++) {
        var _r = sort_bar(_a, i);
        if (_bt.sx > _r.x - 3 && _bt.sx < _r.x + _r.w + 3 && _bt.sy > _r.y - 3) battle_hurt(_a.dmg);
    }
}

/// @desc Where column i is right now (two of them may be trading places).
function sort_bar(_a, _i) {
    var _bt = global.bt;
    var _d = _a.data;
    var _cw = (_bt.ax1 - _bt.ax0) / 8;
    var _x = _bt.ax0 + _i * _cw;
    if (_d.swap && !_d.done) {
        if (_i == _d.i) _x += _cw * ease_inout(_d.k);
        if (_i == _d.i + 1) _x -= _cw * ease_inout(_d.k);
    }
    var _h = (6 + _d.v[_i] * 9.5) * ease_out(_d.grow);
    return { x: _x + 2, y: _bt.ay1 - _h, w: _cw - 5, h: _h };
}

function sort_draw(_a) {
    var _bt = global.bt;
    var _d = _a.data;
    if (_d == undefined) return;
    for (var i = 0; i < 8; i++) {
        var _r = sort_bar(_a, i);
        var _hot = !_d.done && _d.grow >= 1 && (i == _d.i || i == _d.i + 1);
        var _col = merge_colour(COL_CYAN, COL_ACCENT, _d.v[i] / 8);
        if (_hot) _col = _d.swap ? c_white : make_colour_rgb(255, 214, 110);
        if (_d.done) _col = make_colour_rgb(130, 240, 170);
        draw_set_alpha((_d.grow < 1) ? (((floor(_a.t * 14) mod 2) == 0) ? 0.5 : 0.22) : 1);
        draw_set_colour(make_colour_rgb(20, 12, 34));
        draw_rectangle(_r.x - 1, _r.y - 1, _r.x + _r.w + 1, _bt.ay1 - 1, false);
        draw_set_colour(_col);
        draw_rectangle(_r.x, _r.y, _r.x + _r.w, _bt.ay1 - 1, false);
        draw_set_colour(merge_colour(_col, c_black, 0.35));
        draw_rectangle(_r.x + _r.w - 4, _r.y + 3, _r.x + _r.w, _bt.ay1 - 1, false);
        draw_set_alpha(1);
        draw_txt(_r.x + _r.w * 0.5 + 1, _bt.ay1 - 13, string(_d.v[i]), global.f1, make_colour_rgb(20, 12, 34), 1, fa_center, 0);
    }
    draw_set_colour(c_white);
}

// ------------------------------------------------------------------------------------------------
// BINARY TREE: the path to the safe leaf lights up once. Then the whole tree appears, and you jump down it
// with LEFT and RIGHT. When you land, every other leaf is crossed out.

/// @desc A fresh tree attack. Deeper and faster in later phases.
function tree_new(_phase) {
    var _d = {
        depth: (_phase == 1) ? 2 : 3, rounds: (_phase == 3) ? 3 : 2, round: 0,
        path: [], st: "show", t: 0, level: 0, idx: 0, hop: 1, from_x: 0, from_y: 0, held: true, ok: false, lit: -1,
        beat: (_phase == 1) ? 0.4 : ((_phase == 2) ? 0.34 : 0.28),          // seconds per lit step
        limit: (fl("adrian") == "mocked") ? 3.4 : 4.6
    };
    if (fl("adrian") == "friend") _d.beat *= 1.35;        // "I'll show you how to spot it"
    tree_path(_d);
    return _d;
}

function tree_path(_d) {
    _d.path = [];
    for (var i = 0; i < _d.depth; i++) array_push(_d.path, irandom(1));
    _d.st = "show";
    _d.t = 0;
    _d.level = 0;
    _d.idx = 0;
    _d.hop = 1;
    _d.lit = -1;
    _d.held = true;
}

/// @desc Screen position of a node. _l is its level (0 = root), _i counts from the left.
function tree_pos(_d, _l, _i) {
    var _bt = global.bt;
    return {
        x: _bt.ax0 + (_bt.ax1 - _bt.ax0) * (_i + 0.5) / power(2, _l),
        y: _bt.ay0 + 20 + _l * (_bt.ay1 - _bt.ay0 - 46) / _d.depth
    };
}

/// @desc Which node the safe path goes through at a level.
function tree_safe(_d, _l) {
    var _i = 0;
    for (var k = 0; k < _l; k++) _i = _i * 2 + _d.path[k];
    return _i;
}

function tree_step(_a, _dt) {
    var _bt = global.bt;
    var _d = _a.data;
    _d.t += _dt;
    var _p = tree_pos(_d, _d.level, _d.idx);
    switch (_d.st) {
        case "show":                                  // the heart waits at the root while the path lights up
            _bt.sx += (_p.x - _bt.sx) * min(1, _dt * 12);
            _bt.sy += (_p.y - _bt.sy) * min(1, _dt * 12);
            var _lit = floor((_d.t - 0.35) / _d.beat);
            if (_lit != _d.lit && _lit >= 0 && _lit <= _d.depth) {
                _d.lit = _lit;
                play_sfx((_lit == _d.depth) ? snd_shard : snd_slider, 0.8, 0.8 + _lit * 0.2);
            }
            if (_d.t > 0.35 + _d.beat * (_d.depth + 1) + 0.35) {
                _d.st = "go";
                _d.t = 0;
                _bt.sx = _p.x;
                _bt.sy = _p.y;
                play_sfx(snd_warn, 0.5);
                fx_flash(0.08);
            }
            break;
        case "go":
            var _l = global.inp.hl;
            var _r = global.inp.hr;
            if (_d.hop < 1) {
                _d.hop = min(1, _d.hop + _dt / 0.16);
                var _e = ease_inout(_d.hop);
                _bt.sx = lerp(_d.from_x, _p.x, _e);
                _bt.sy = lerp(_d.from_y, _p.y, _e) - sin(_d.hop * pi) * 14;
                if (_d.hop >= 1) {
                    play_sfx(snd_step, 0.6, 1.3);
                    _bt.spark_burst(_p.x, _p.y, 5, COL_ACCENT);
                }
            } else if (_d.level < _d.depth && (_l != _r) && !_d.held) {
                _d.from_x = _bt.sx;
                _d.from_y = _bt.sy;
                _d.level++;
                _d.idx = _d.idx * 2 + (_r ? 1 : 0);
                _d.hop = 0;
                play_sfx(snd_swing, 0.35, 1.4);
            }
            _d.held = (_l || _r);
            if ((_d.level == _d.depth && _d.hop >= 1 && _d.t > 0.2) || _d.t >= _d.limit) {
                _d.ok = (_d.level == _d.depth && _d.idx == tree_safe(_d, _d.depth));
                _d.st = "cross";
                _d.t = 0;
            }
            break;
        case "cross":                                 // cross out the unsafe leaves one by one, then they go off
            var _n = power(2, _d.depth);
            var _was = floor((_d.t - _dt - 0.2) / 0.07);
            var _now = floor((_d.t - 0.2) / 0.07);
            if (_now != _was && _now >= 0 && _now < _n && _now != tree_safe(_d, _d.depth)) play_sfx(snd_scratch, 0.5, 1 + _now * 0.06);
            if (_d.t >= 0.95 && _d.t - _dt < 0.95) {
                play_sfx(snd_boom, 0.7);
                fx_shake(4, 0.3);
                for (var i = 0; i < _n; i++) {
                    if (i == tree_safe(_d, _d.depth)) continue;
                    var _q = tree_pos(_d, _d.depth, i);
                    _bt.spark_burst(_q.x, _q.y, 8, make_colour_rgb(255, 92, 110));
                }
                if (_d.ok) {
                    play_sfx(snd_mercy, 0.5, 1.2);
                    cert_down(4);
                } else {
                    _bt.inv = 0;
                    battle_hurt(_a.dmg);
                }
            }
            if (_d.t > 1.75) {
                _d.round++;
                if (_d.round >= _d.rounds) {
                    _a.dur = _a.t;                    // done
                } else {
                    _d.beat *= 0.85;
                    tree_path(_d);
                }
            }
            break;
    }
}

function tree_draw(_a) {
    var _bt = global.bt;
    var _d = _a.data;
    var _n = power(2, _d.depth);
    var _safe = make_colour_rgb(130, 240, 170);
    var _bad = make_colour_rgb(255, 70, 100);
    var _show = (_d.st == "show");
    var _cross = (_d.st == "cross");
    // branches first, then nodes on top
    for (var _pass = 0; _pass < 2; _pass++) {
        for (var _l = 0; _l <= _d.depth; _l++) {
            var _c = power(2, _l);
            for (var i = 0; i < _c; i++) {
                var _p = tree_pos(_d, _l, i);
                var _on_path = (i == tree_safe(_d, _l));
                var _vis = 1;
                if (_show) _vis = (_on_path && _l <= _d.lit) ? 1 : 0;        // only the lit path, one step at a time
                else if (_d.st == "go") _vis = clamp(_d.t * 8 - _l * 0.5, 0, 1);
                if (_vis <= 0) continue;
                var _here = (_l == _d.level && i == _d.idx && !_show);
                var _col = COL_TEXT;
                if (_show) _col = (_l == _d.depth) ? _safe : COL_CYAN;
                if (_cross && _l == _d.depth) _col = _on_path ? _safe : _bad;
                if (_pass == 0) {
                    if (_l == 0) continue;
                    var _up = tree_pos(_d, _l - 1, i div 2);
                    draw_set_alpha(_vis * (_show ? 1 : 0.85));
                    draw_set_colour(_show ? COL_CYAN : make_colour_rgb(112, 94, 172));
                    draw_line_width(_up.x, _up.y, _p.x, _p.y, _show ? 4 : 2);
                    draw_set_alpha(1);
                    draw_txt(lerp(_up.x, _p.x, 0.5) + (((i mod 2) == 0) ? -9 : 4), lerp(_up.y, _p.y, 0.5) - 6, ((i mod 2) == 0) ? "0" : "1", global.f1, COL_DIM, _vis, fa_left, 0);
                    continue;
                }
                var _rr = (_l == _d.depth) ? ((_d.depth == 3) ? 12 : 14) : 9;
                if (_show && _l == _d.lit) _rr += 4 * (1 - clamp((_d.t - 0.35 - _d.lit * _d.beat) / 0.2, 0, 1));   // each one pops as it lights
                if (_cross && _l == _d.depth && !_on_path && _d.t > 0.95) _rr += (_d.t - 0.95) * 26;
                var _fade = (_cross && _l == _d.depth && !_on_path && _d.t > 0.95) ? clamp(1 - (_d.t - 0.95) * 2, 0, 1) : _vis;
                draw_set_alpha(_fade);
                draw_set_colour(make_colour_rgb(18, 10, 36));
                draw_circle(_p.x, _p.y, _rr, false);
                draw_set_colour(_col);
                draw_circle(_p.x, _p.y, _rr, true);
                draw_circle(_p.x, _p.y, _rr - 1, true);
                if (_show && _l == _d.depth) {                              // the safe one is ticked
                    draw_line_width(_p.x - 5, _p.y, _p.x - 1, _p.y + 4, 2);
                    draw_line_width(_p.x - 1, _p.y + 4, _p.x + 6, _p.y - 4, 2);
                }
                if (_cross && _l == _d.depth) {
                    if (_on_path) {
                        draw_set_alpha(0.3 + 0.2 * sin(_d.t * 18));
                        draw_circle(_p.x, _p.y, _rr + 5, false);
                        draw_set_alpha(1);
                    } else {                                                // a pen stroke each way
                        var _k = clamp((_d.t - 0.2 - i * 0.07) / 0.07, 0, 2);
                        if (_k > 0) draw_line_width(_p.x - 10, _p.y - 10, _p.x - 10 + 20 * min(_k, 1), _p.y - 10 + 20 * min(_k, 1), 3);
                        if (_k > 1) draw_line_width(_p.x + 10, _p.y - 10, _p.x + 10 - 20 * (_k - 1), _p.y - 10 + 20 * (_k - 1), 3);
                    }
                }
                draw_set_alpha(1);
                draw_set_colour(c_white);
                if (_here && _d.st == "go" && _l < _d.depth && _d.hop >= 1) {      // which way?
                    var _bob = round(sin(_a.t * 9) * 2);
                    draw_txt(_p.x - 26 - _bob, _p.y - 9, "<", global.f2, COL_ACCENT);
                    draw_txt(_p.x + 16 + _bob, _p.y - 9, ">", global.f2, COL_ACCENT);
                }
            }
        }
    }
    if (_d.st == "go") {
        var _tp = clamp(1 - _d.t / _d.limit, 0, 1);
        draw_set_colour((_tp < 0.4) ? _bad : COL_ACCENT);
        draw_rectangle(_bt.ax0, _bt.ay0 - 10, _bt.ax0 + (_bt.ax1 - _bt.ax0) * _tp, _bt.ay0 - 6, false);
        draw_set_colour(c_white);
    }
}

/// @desc The recitation: stand in a column before the time runs out.
function quiz_step(_a, _dt) {
    var _bt = global.bt;
    var _q = _a.data;
    if (_a.t < _q.limit) {
        var _left = _q.limit - _a.t;
        if (_left < 2 && floor(_left * 4) != floor((_left + _dt) * 4)) play_sfx(snd_warn, 0.25, 1 + (2 - _left) * 0.2);
        return;
    }
    if (_q.done) return;
    _q.done = true;
    var _cw = (_bt.ax1 - _bt.ax0) / 3;
    var _col = clamp(floor((_bt.sx - _bt.ax0) / _cw), 0, 2);
    play_sfx(snd_boom, 0.7);
    fx_shake(5, 0.4);
    _bt.react = (_q.cols[_col] == "good") ? "right" : ((_q.cols[_col] == "idk") ? "idk" : "wrong");
    if (_bt.react == "wrong") battle_hurt(_a.dmg);
    else play_sfx(snd_mercy, 0.6);
}

function quiz_draw(_a) {
    var _bt = global.bt;
    var _q = _a.data;
    var _cw = (_bt.ax1 - _bt.ax0) / 3;
    for (var i = 0; i < 3; i++) {
        var _x0 = _bt.ax0 + i * _cw;
        var _k = _q.cols[i];
        var _cross = _q.hint && _k == "bad" && _a.t > 0.9;
        if (_q.done) {
            var _f = clamp(1 - (_a.t - _q.limit) / 0.6, 0, 1);
            draw_set_alpha((_k == "bad") ? _f * 0.95 : _f * 0.25);
            draw_set_colour((_k == "bad") ? make_colour_rgb(255, 70, 100) : COL_CYAN);
            draw_rectangle(_x0 + 2, _bt.ay0 + 2, _x0 + _cw - 3, _bt.ay1 - 2, false);
        } else {
            draw_set_alpha(0.10 + 0.05 * sin(_a.t * 5 + i * 2));
            draw_set_colour(_cross ? make_colour_rgb(255, 70, 100) : COL_CYAN);
            draw_rectangle(_x0 + 2, _bt.ay0 + 2, _x0 + _cw - 3, _bt.ay1 - 2, false);
        }
        draw_set_alpha(1);
        draw_set_colour(COL_BORDER);
        if (i > 0) draw_rectangle(_x0 - 1, _bt.ay0, _x0, _bt.ay1, false);
        draw_set_colour(c_white);
        var _mx = _x0 + _cw * 0.5;
        if (_k == "idk") {
            draw_txt(_mx, _bt.ay0 + 14, "I DON'T", global.f2, COL_TEXT, 1, fa_center);
            draw_txt(_mx, _bt.ay0 + 32, "KNOW", global.f2, COL_TEXT, 1, fa_center);
        } else {
            draw_txt(_mx, _bt.ay0 + 22, (_k == "good") ? _q.good : _q.bad, global.f2, _cross ? COL_DIM : c_white, 1, fa_center);
            if (_cross) {
                draw_set_colour(make_colour_rgb(255, 70, 100));
                draw_line_width(_mx - 30, _bt.ay0 + 20, _mx + 30, _bt.ay0 + 42, 3);
                draw_set_colour(c_white);
            }
        }
    }
    // time left
    var _p = clamp(1 - _a.t / _q.limit, 0, 1);
    draw_set_colour((_p < 0.4) ? make_colour_rgb(255, 84, 104) : COL_ACCENT);
    draw_rectangle(_bt.ax0, _bt.ay0 - 10, _bt.ax0 + (_bt.ax1 - _bt.ax0) * _p, _bt.ay0 - 6, false);
    draw_set_colour(c_white);
}

// ================================================================================================
// DRAWING THE ENEMY

function enemy_step(_dt) {
    var _e = global.bt.en;
    if (_e.pose_t > 0) _e.pose_t -= _dt;
    if (_e.hurt_t > 0) _e.hurt_t -= _dt;
    _e.knock = max(0, _e.knock - _e.knock * _dt * 7);
    if (_e.key == "randy" && _e.phase == 3) {
        _e.hat_x += (_e.hat_tx - _e.hat_x) * min(1, _dt * 7);
        _e.hat_y += (_e.hat_ty - _e.hat_y) * min(1, _dt * 7);
    }
}

/// @desc Where Nolan's blade should land: the enemy's middle, or the hat.
function enemy_hit_point() {
    var _e = global.bt.en;
    if (_e.key == "backrow") return { x: BT_EX, y: BT_GY - 62 };
    if (_e.phase == 3) return { x: _e.hat_x, y: _e.hat_y };
    return { x: BT_EX, y: BT_GY - 104 };        // the hat is what you're fighting, even while he wears it
}

/// @desc Where the enemy's speech bubbles point.
function enemy_mouth(_who) {
    var _e = global.bt.en;
    if (_e.key == "backrow") return { x: BT_EX - 34, y: BT_GY - 84 };
    if (_who == "HAT") return { x: _e.hat_x - 44, y: _e.hat_y + 12 };
    return { x: BT_EX - 32, y: BT_GY - 72 };
}

function enemy_draw(_t) {
    var _bt = global.bt;
    var _e = _bt.en;
    var _jx = round(_e.knock) + ((_e.hurt_t > 0.3) ? round(sin(_t * 70) * 3) : 0);
    if (_e.key == "backrow") {
        var _f = floor(_t * 1.8) mod 2;
        if (_e.hurt_t > 0) _f = 4;
        else if (_e.pose_t > 0) _f = _e.pose;
        else if (_e.cert <= 0 || _bt.ending == "spared") _f = 7 + (floor(_t * 3) mod 2);
        else if (_e.sat) _f = 5 + _f;
        var _al = (_bt.ending == "defeated") ? clamp(1 - _bt.end_t * 0.9, 0, 1) : 1;
        battle_shadow(BT_EX, BT_GY, 26, _al);
        draw_sprite_ext(sBattle_BackRow, _f, BT_EX + _jx, BT_GY, 2, 2, 0, c_white, 0.95 * _al);
        if (_bt.ending == "defeated") {          // chalk dust
            for (var i = 0; i < 26; i++) {
                var _k = clamp(_bt.end_t * 0.8 - (i mod 5) * 0.06, 0, 1);
                draw_set_alpha((1 - _k) * ((_bt.end_t > 0.05) ? 0.9 : 0));
                draw_set_colour(make_colour_rgb(150, 176, 240));
                var _px = BT_EX - 30 + (i * 37) mod 60 + sin(i * 2.1) * 34 * _k;
                var _py = BT_GY - 4 - (i * 23) mod 118 - 46 * _k;
                draw_rectangle(_px, _py, _px + 3, _py + 3, false);
            }
            draw_set_alpha(1);
            draw_set_colour(c_white);
        }
        return;
    }
    battle_shadow(BT_EX, BT_GY, 26, 1);
    var _img = floor(_t * 4) mod 4;
    if (_e.phase < 3) {
        if (_e.hurt_t > 0) _img = 10;
        else if (_e.pose_t > 0) _img = _e.pose;
        else if (_bt.atk != undefined && _bt.atk.id == "quiz" && (_bt.st == "dodge" || _bt.st == "pre")) _img = 7;
    } else {
        _img = 11 + (floor(_t * 1.6) mod 2);
        if (_e.reach >= 3) _img = 16;
        if (_bt.ending == "spared") _img = 14;
        if (_bt.ending == "defeated") _img = 13;
    }
    draw_sprite_ext(sBattle_Randy, _img, BT_EX + ((_e.phase < 3) ? _jx : 0), BT_GY, 2, 2, 0, c_white, 1);
    if (_e.phase == 3) {
        var _hf = floor(_t * 5) mod 4;
        if (_e.hat_img != 0) _hf = _e.hat_img;
        if (_e.hurt_t > 0) _hf = 6;
        if (_bt.st == "msg" && _bt.who == "HAT" && !typer_done(_bt.ty)) _hf = 4 + (floor(_t * 8) mod 2);
        var _hy = _e.hat_y + ((_bt.st == "dodge") ? 0 : sin(_t * 2.2) * 5);
        var _rot = 0;
        if (_bt.ending != "") {                   // it drops, and it's just a hat
            _hf = 7;
            _hy = min(BT_GY - 10, _e.hat_y + _bt.end_t * _bt.end_t * 420);
            _rot = (_hy >= BT_GY - 10) ? 0 : sin(_bt.end_t * 9) * 14;
        } else {
            battle_shadow(_e.hat_x, BT_GY, 22, 0.5);
        }
        draw_sprite_ext(sBattle_Hat, _hf, _e.hat_x + _jx, _hy, 2, 2, _rot, c_white, (_e.reach >= 3 && _bt.ending == "") ? (0.72 + 0.2 * sin(_t * 30)) : 1);
        _e.hat_img = 0;
    }
}

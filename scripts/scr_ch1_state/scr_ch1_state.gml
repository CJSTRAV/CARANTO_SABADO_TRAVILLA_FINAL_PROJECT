/// @desc Chapter 1: the running game (flags, items, HP), loading, saving and changing rooms.
/// Every choice the player makes is a flag. Flags are always strings; a flag that was never set reads as "".

#macro HP_MAX 20

/// @desc Read a story flag.
function fl(_key) {
    var _f = global.g.flags;
    return variable_struct_exists(_f, _key) ? string(_f[$ _key]) : "";
}

/// @desc Set a story flag.
function fl_set(_key, _val) {
    global.g.flags[$ _key] = string(_val);
}

/// @desc Build the running game from save data (older saves may be missing fields).
function g_from_save(_d) {
    var _g = { room: "rClassroom", px: 207, py: 158, hp: HP_MAX, items: ["coffee"], flags: {}, playtime: 0 };
    if (is_struct(_d)) {
        _g.room = save_field(_d, "room", _g.room);
        _g.px = save_field(_d, "px", _g.px);
        _g.py = save_field(_d, "py", _g.py);
        _g.hp = clamp(save_field(_d, "hp", _g.hp), 1, HP_MAX);
        _g.items = save_field(_d, "items", _g.items);
        _g.flags = save_field(_d, "flags", _g.flags);
        _g.playtime = save_field(_d, "playtime", 0);
    }
    if (!is_array(_g.items)) _g.items = [];
    if (!is_struct(_g.flags)) _g.flags = {};
    return _g;
}

/// @desc Called by chapter_enter when the CHAPTER 1 card is done.
function ch1_enter(_slot) {
    global.slot = _slot;
    global.g = g_from_save(save_read(_slot));
    var _r = asset_get_index(global.g.room);
    if (!room_exists(_r)) {
        _r = rClassroom;
        global.g.px = 207;
        global.g.py = 158;
    }
    global.spawn = { x: global.g.px, y: global.g.py, face: 0, door: false };
    transition_to(_r, "fade", 0.9);
}

/// @desc Write the running game to its save slot.
function g_save() {
    var _g = global.g;
    if (instance_exists(oNolan)) {
        _g.px = round(oNolan.x);
        _g.py = round(oNolan.y);
    }
    _g.room = room_get_name(room);
    var _d = save_new_data();
    _d.checkpoint = (fl("done") != "") ? "chapter_1_done" : "chapter_1";
    _d.playtime = floor(_g.playtime);
    _d.room = _g.room;
    _d.px = _g.px;
    _d.py = _g.py;
    _d.hp = _g.hp;
    _d.items = _g.items;
    _d.flags = _g.flags;
    return save_write(global.slot, _d);
}

/// @desc Walk through a door. _face: 0 down, 1 left, 2 right, 3 up.
function goto_room(_room, _x, _y, _face = 0, _style = "fade") {
    global.spawn = { x: _x, y: _y, face: _face, door: true };
    transition_to(_room, _style, 0.35);
}

/// @desc How many people have signed the clearance form.
function sig_count() {
    var _n = 0;
    if (fl("sig_maya") != "") _n++;
    if (fl("sig_adrian") != "") _n++;
    if (fl("sig_lucas") != "") _n++;
    if (fl("sig_elena") != "") _n++;
    return _n;
}

/// @desc Somebody signs the form: the stamp slides in, and the game saves by itself.
function sig_add(_key, _name) {
    var _new = (fl(_key) == "");
    fl_set(_key, _name);
    if (!_new) return;
    play_sfx(snd_paper, 0.7);
    if (instance_exists(oWorld)) {
        oWorld.stamp = { name: _name, n: sig_count(), t: 0 };
        oWorld.want_save = true;             // saved when the conversation is over, so nothing given afterwards is lost
    }
}

/// @desc Save quietly, so a bad fight never costs more than a short walk.
function autosave() {
    if (g_save() && instance_exists(oWorld)) oWorld.saved_t = 1.6;
}

// ----------------------------------------------------------------------------------------------
// Items. img is the frame in sItems.

function item_info(_id) {
    switch (_id) {
        case "coffee": return { name: "COFFEE", img: 0, heal: 10, desc: "Cold since Tuesday. Still yours.", used: "It tastes like every deadline you ever met. You feel better anyway." };
        case "energy": return { name: "ENERGY DRINK", img: 1, heal: 7, desc: "Seven HP and a heartbeat you can hear.", used: "Your hands stop shaking. Then they start again, faster." };
        case "pandesal": return { name: "PANDESAL", img: 2, heal: 12, desc: "Warm bread. Nobody asked you to earn it.", used: "It's warm. You forgot food could be that." };
        case "notes": return { name: "MAYA'S NOTES", img: 3, heal: 15, desc: "She wrote your name in the margins. 'ask N?'", used: "Page 12 just says 'breathe, dummy'. So you do." };
        case "firstprog": return { name: "FIRST PROGRAM", img: 4, heal: 20, desc: "A square that moves. On the back: IT WORKS!!!", used: "A small square moves across the page. You remember being eight, and proud." };
        case "hat": return { name: "THE HAT", img: 6, heal: 0, desc: "It's only a hat. You checked twice.", used: "You look inside. It's empty. You check again." };
    }
    return { name: "???", img: 5, heal: 0, desc: "", used: "Nothing happens." };
}

function item_has(_id) {
    var _a = global.g.items;
    for (var i = 0; i < array_length(_a); i++) {
        if (_a[i] == _id) return true;
    }
    return false;
}

function item_add(_id) {
    array_push(global.g.items, _id);
    play_sfx(snd_item, 0.7);
    if (instance_exists(oWorld)) oWorld.got = { img: item_info(_id).img, name: item_info(_id).name, t: 0 };
}

function item_take(_id) {
    var _a = global.g.items;
    for (var i = 0; i < array_length(_a); i++) {
        if (_a[i] == _id) {
            array_delete(_a, i, 1);
            return true;
        }
    }
    return false;
}

/// @desc Use an item by its position in the bag. Returns the message to show.
function item_use(_index) {
    var _g = global.g;
    var _id = _g.items[_index];
    var _in = item_info(_id);
    if (_in.heal > 0) {
        var _before = _g.hp;
        _g.hp = min(HP_MAX, _g.hp + _in.heal);
        array_delete(_g.items, _index, 1);
        play_sfx(snd_heal, 0.8);
        return _in.used + " (+" + string(_g.hp - _before) + " HP)";
    }
    play_sfx(snd_paper, 0.6);
    return _in.used;
}

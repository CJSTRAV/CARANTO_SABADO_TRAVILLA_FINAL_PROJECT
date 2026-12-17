/// @desc Three save slots stored as JSON text files in the game's save area.

function save_path(_slot) { return "save_" + string(_slot) + ".json"; }

function save_exists(_slot) { return file_exists(save_path(_slot)); }

function save_new_data() {
    return { version: 1, name: "NOLAN", chapter: 1, checkpoint: "chapter_1_start", playtime: 0, flags: {},
        room: "rClassroom", px: 207, py: 158, hp: 20, items: ["coffee"] };
}

function save_write(_slot, _data) {
    _data.saved_at = floor(date_current_datetime() * 86400);
    var _f = file_text_open_write(save_path(_slot));
    if (_f == -1) return false;
    file_text_write_string(_f, json_stringify(_data));
    file_text_close(_f);
    return true;
}

function save_read(_slot) {
    if (!save_exists(_slot)) return undefined;
    var _f = file_text_open_read(save_path(_slot));
    if (_f == -1) return undefined;
    var _s = "";
    while (!file_text_eof(_f)) {
        _s += file_text_read_string(_f);
        file_text_readln(_f);
    }
    file_text_close(_f);
    try {
        var _d = json_parse(_s);
        if (is_struct(_d)) return _d;
    } catch (_e) {
    }
    return undefined;
}

/// @desc Slot (1-3) holding the most recent readable save, or -1.
function save_latest() {
    var _best = -1;
    var _bt = -1;
    for (var i = 1; i <= 3; i++) {
        var _d = save_read(i);
        if (is_struct(_d)) {
            var _t = variable_struct_exists(_d, "saved_at") ? _d.saved_at : 0;
            if (_t > _bt) {
                _bt = _t;
                _best = i;
            }
        }
    }
    return _best;
}

/// @desc A field from save data, or a fallback (older saves may not have it).
function save_field(_d, _key, _def) {
    return variable_struct_exists(_d, _key) ? _d[$ _key] : _def;
}

/// @desc The chapter a save is in (1 or higher).
function save_chapter(_d) {
    var _c = save_field(_d, "chapter", 1);
    return is_real(_c) ? max(1, floor(_c)) : 1;
}

/// @desc One-line description of a save for the menu, e.g. "FILE 1 - NOLAN - CHAPTER 1".
function save_summary(_slot, _d) {
    return "FILE " + string(_slot) + " - " + string(save_field(_d, "name", "NOLAN")) + " - CHAPTER " + string(save_chapter(_d));
}

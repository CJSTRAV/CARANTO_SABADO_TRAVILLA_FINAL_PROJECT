/// @desc The end of the chapter: what happened, and who remembers it.
global.scene = id;
t = 0;
leaving = false;
bgm_play(mus_intro_night, 2000, 0.5);

rows = [];
add = function(_who, _what, _col) { array_push(rows, { who: _who, what: _what, col: _col }); };

var _good = COL_CYAN;
var _bad = make_colour_rgb(255, 120, 140);
var _mid = COL_TEXT;
switch (fl("maya")) {
    case "honest": add("MAYA", "You told her the truth.", _good); break;
    default: add("MAYA", "You told her you were just tired.", _bad); break;
}
switch (fl("adrian")) {
    case "friend": add("ADRIAN", "You got stuck together.", _good); break;
    case "kept": add("ADRIAN", "You kept his secret.", _mid); break;
    case "mocked": add("ADRIAN", "You laughed at him.", _bad); break;
    default: add("ADRIAN", "He's still looking at line five.", _mid); break;
}
switch (fl("lucas")) {
    case "coffee": add("LUCAS", "You gave him your last coffee.", _good); break;
    case "knock": add("LUCAS", "You asked him to knock.", _good); break;
    case "kicked": add("LUCAS", "You beat up a vending machine.", _mid); break;
    case "busy": add("LUCAS", "You were busy.", _bad); break;
    default: add("LUCAS", "He's still hungry.", _mid); break;
}
switch (fl("elena")) {
    case "one": add("ELENA", "You promised one thing.", _good); break;
    case "no": add("ELENA", "You said no, and she said okay.", _good); break;
    case "all": add("ELENA", "You promised her everything.", _bad); break;
    default: add("ELENA", "Her sign-up sheet is still blank.", _mid); break;
}
if (fl("shadow") == "spared") add("BACK ROW", "You sat with them.", _good);
else add("BACK ROW", "The seats are empty.", _bad);
if (fl("randy") == "heard") add("RANDY", "You read the last name in the hat.", _good);
else add("RANDY", "Class dismissed.", _bad);

draw_scene = function() {
    draw_set_colour(c_black);
    draw_rectangle(0, 0, GW, GH, false);
    draw_set_colour(c_white);
    var _a = clamp((t - 0.5) / 0.8, 0, 1);
    draw_txt(GW / 2, 34, "CHAPTER 1 COMPLETE", global.f2, COL_ACCENT, _a, fa_center);
    draw_txt(GW / 2, 58, "THE HAT", global.f4, c_white, _a, fa_center, 4);
    var _hw = ease_out((t - 1) / 0.8) * 250;
    if (_hw > 1) {
        draw_set_colour(COL_BORDER);
        draw_rectangle(GW / 2 - _hw, 106, GW / 2 + _hw, 107, false);
        draw_set_colour(c_white);
    }
    for (var i = 0; i < array_length(rows); i++) {
        var _ra = clamp((t - 1.8 - i * 0.45) / 0.4, 0, 1);
        if (_ra > 0) {
            draw_txt(70, 122 + i * 26, rows[i].who, global.f2, COL_DIM, _ra);
            draw_txt(184, 122 + i * 26, rows[i].what, global.f2, rows[i].col, _ra);
        }
    }
    if (t > 5) {
        draw_txt(GW / 2, 296, "TO BE CONTINUED", global.f2, c_white, clamp((t - 5) / 0.8, 0, 1), fa_center);
        draw_txt(GW / 2, 330, "Z - BACK TO THE TITLE", global.f1, COL_DIM, 0.6 + 0.4 * sin(t * 4), fa_center, 1);
    }
};

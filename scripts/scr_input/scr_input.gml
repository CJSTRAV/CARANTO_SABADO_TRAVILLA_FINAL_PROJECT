/// @desc Keyboard + gamepad input collected once per frame into global.inp.
/// Directions repeat while held. Confirm: Z / Enter / Space / pad A. Cancel: X / Esc / Shift / Backspace / pad B.

function inp_init() {
    global.inp = {
        up: false, down: false, left: false, right: false,
        confirm: false, cancel: false, cancel_h: false, fullscreen: false,
        hu: false, hd: false, hl: false, hr: false, run: false, menu: false, skip: false,      // held directions, run and menu (Chapter 1)
        _rep: [0, 0, 0, 0], _prev: [false, false, false, false]
    };
    global.input_lock = false;
}

function inp_update(_dt) {
    var _i = global.inp;
    var _gp = gamepad_is_connected(0);
    var _alt = keyboard_check(vk_alt);

    var _held = [
        keyboard_check(vk_up) || keyboard_check(ord("W")),
        keyboard_check(vk_down) || keyboard_check(ord("S")),
        keyboard_check(vk_left) || keyboard_check(ord("A")),
        keyboard_check(vk_right) || keyboard_check(ord("D"))
    ];
    var _confirm = keyboard_check_pressed(ord("Z")) || keyboard_check_pressed(vk_space) || (!_alt && keyboard_check_pressed(vk_enter));
    var _cancel = keyboard_check_pressed(ord("X")) || keyboard_check_pressed(vk_escape) || keyboard_check_pressed(vk_backspace) || keyboard_check_pressed(vk_shift);
    var _cancel_h = keyboard_check(ord("X")) || keyboard_check(vk_escape) || keyboard_check(vk_backspace);
    var _fs = keyboard_check_pressed(vk_f4) || (_alt && keyboard_check_pressed(vk_enter));

    var _run = keyboard_check(ord("X")) || keyboard_check(vk_shift);
    var _menu = keyboard_check_pressed(ord("C")) || keyboard_check_pressed(vk_escape);

    if (_gp) {
        _held[0] = _held[0] || gamepad_button_check(0, gp_padu) || gamepad_axis_value(0, gp_axislv) < -0.55;
        _held[1] = _held[1] || gamepad_button_check(0, gp_padd) || gamepad_axis_value(0, gp_axislv) > 0.55;
        _held[2] = _held[2] || gamepad_button_check(0, gp_padl) || gamepad_axis_value(0, gp_axislh) < -0.55;
        _held[3] = _held[3] || gamepad_button_check(0, gp_padr) || gamepad_axis_value(0, gp_axislh) > 0.55;
        _confirm = _confirm || gamepad_button_check_pressed(0, gp_face1) || gamepad_button_check_pressed(0, gp_start);
        _cancel = _cancel || gamepad_button_check_pressed(0, gp_face2);
        _cancel_h = _cancel_h || gamepad_button_check(0, gp_face2);
        _run = _run || gamepad_button_check(0, gp_face2);
        _menu = _menu || gamepad_button_check_pressed(0, gp_face4);
    }

    var _out = [false, false, false, false];
    for (var k = 0; k < 4; k++) {
        if (_held[k]) {
            if (!_i._prev[k]) {
                _out[k] = true;
                _i._rep[k] = -0.32;                    // delay before auto-repeat
            } else {
                _i._rep[k] += _dt;
                if (_i._rep[k] >= 0.07) {
                    _i._rep[k] -= 0.07;
                    _out[k] = true;
                }
            }
        } else {
            _i._rep[k] = 0;
        }
        _i._prev[k] = _held[k];
    }

    var _lock = global.input_lock;
    _i.up = !_lock && _out[0];
    _i.down = !_lock && _out[1];
    _i.left = !_lock && _out[2];
    _i.right = !_lock && _out[3];
    _i.confirm = !_lock && _confirm;
    _i.cancel = !_lock && _cancel;
    _i.cancel_h = !_lock && _cancel_h;
    _i.fullscreen = _fs;
    _i.hu = !_lock && _held[0];
    _i.hd = !_lock && _held[1];
    _i.hl = !_lock && _held[2];
    _i.hr = !_lock && _held[3];
    _i.run = !_lock && _run;
    _i.menu = !_lock && _menu;
    _i.skip = !_lock && keyboard_check(ord("C"));      // held: fast-forward conversations
}

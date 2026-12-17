var _dt = 1 / game_get_speed(gamespeed_fps);

global.input_lock = (global.tr.phase == 1);
inp_update(_dt);
if (global.inp.fullscreen) {
    global.cfg.fullscreen = !global.cfg.fullscreen;
    cfg_apply_video();
    cfg_save();
}
fx_step(_dt);
mix_tick();
cfg_window_tick();

// The GUI layer is made exactly window-sized so that Draw GUI coordinates are window pixels.
display_set_gui_size(max(1, window_get_width()), max(1, window_get_height()));

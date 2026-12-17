/// @desc Persistent controller: settings, audio, input, fonts, screen scaling, transitions.
randomize();
application_surface_draw_enable(false);   // we present our own 640x360 surface (see DrawGUI)
gpu_set_texfilter(false);                 // nearest-neighbour: crisp pixels
game_set_speed(60, gamespeed_fps);
window_set_caption("ERROR 404: SELF NOT FOUND");

global.scene = noone;
global.title_from_intro = false;
global.win_apply = 0;
global.chapter = { n: 1, name: "", file: "", slot: 1 };
global.spawn = undefined;                 // where Nolan appears in the next room (Chapter 1)
global.g = undefined;                     // the running game: flags, items, HP (see scr_ch1_state)
global.tr = { phase: 0, t: 0, dur: 0.5, room: -1, style: "fade" };

cfg_load();
fx_init();
inp_init();
mix_init();
fonts_init();
cfg_apply_video();

surf = -1;
boot = 3;   // wait a few frames, then leave rm_boot

event_inherited();
sway += 1 / game_get_speed(gamespeed_fps);
image_speed = 0;
image_index = kind * 2 + (floor(sway * 1.6) mod 2);

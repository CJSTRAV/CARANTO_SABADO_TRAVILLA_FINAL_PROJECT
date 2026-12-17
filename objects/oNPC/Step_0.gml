if (emote_t > 0) emote_t -= 1 / game_get_speed(gamespeed_fps);
if (walking) {
    actor_walk_step();
    exit;
}

// go back to what they were doing once Nolan has wandered off
if (talks && face != home_face && !world_busy() && instance_exists(oNolan) && point_distance(x, y, oNolan.x, oNolan.y) > 44) {
    face = home_face;
    sprite_index = spr_set[face];
}

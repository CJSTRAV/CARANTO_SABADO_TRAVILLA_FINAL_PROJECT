/// Render the active scene into a 640x360 surface, then present it scaled into the window.
if (!surface_exists(surf)) surf = surface_create(GW, GH);

surface_set_target(surf);
draw_clear_alpha(COL_BG, 1);
matrix_set(matrix_world, matrix_build(global.fx.sx, global.fx.sy, 0, 0, 0, 0, 1, 1, 1));
if (instance_exists(global.scene)) {
    with (global.scene) draw_scene();
}
matrix_set(matrix_world, matrix_build_identity());
screen_overlays();
surface_reset_target();

draw_clear(c_black);                      // black bars for any aspect ratio
var _lay = screen_layout();
screen_blit(surf, _lay, global.fx.glitch + transition_glitch());

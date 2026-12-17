/// @desc Somebody to talk to. The children (oMaya, oAdrian, ...) set who they are and which sprites they use.
/// What they say lives in ch1_talk() in scr_ch1_story.
actor_init([sprite_index, sprite_index, sprite_index, sprite_index]);
who = "";
shown = true;
talks = true;
idle_anim = false;     // true: keep animating while standing still
image_speed = 0;

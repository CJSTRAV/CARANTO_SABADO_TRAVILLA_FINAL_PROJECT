/// @desc Something tall that stands in a room: a tree, a lamp, a bench. Its origin is where it touches the floor, and
/// everything in the room is drawn in order of that line, so characters pass behind it and in front of it correctly.
/// Each kind is a child object with its own sprite. Put an oCollision_Wall at its foot to make it solid.
base_off = 0;
fade = 1;
see_through = (string_pos("Tree", sprite_get_name(sprite_index)) > 0);   // only treetops thin out while Nolan is behind them
image_speed = 0;

extends TileMap

signal wall_marked_for_digging(tile_pos)
signal wall_unmarked_for_digging(tile_pos)

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var tile_pos = world_to_map(get_global_mouse_position())
			var tile_data = get_cell_tile_data(0, tile_pos)
			
			if (tile_data == null):
				return
			
			if (tile_data.get_custom_data('IS_DIGGABLE')): 
				set_cell(0, tile_pos, 0, Vector2(4, 0))
				emit_signal("wall_marked_for_digging", tile_pos)
				
			if (tile_data.get_custom_data('IS_MARKED')):
				set_cell(0, tile_pos, 0, Vector2(0, 0))
				emit_signal("wall_unmarked_for_digging", tile_pos)
				

func world_to_map(world_pos):
	return Vector2(
		int(world_pos.x / tile_set.tile_size.x),
		int(world_pos.y / tile_set.tile_size.y)
	)

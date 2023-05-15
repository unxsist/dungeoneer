extends TileMap

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var tile_pos = world_to_map(get_global_mouse_position())
			
			TileCoordinator.wall_clicked(tile_pos)
				

func world_to_map(world_pos):
	return Vector2(
		int(world_pos.x / tile_set.tile_size.x),
		int(world_pos.y / tile_set.tile_size.y)
	)

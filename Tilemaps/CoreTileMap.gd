extends TileMap

func _ready():
	$SelectionCoordinator.set_tilemap(self)
	$SelectionCoordinator.connect("selection_created", Callable(_on_selection_created))

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			var tile_pos = world_to_map(get_global_mouse_position())
			
			TileCoordinator.wall_clicked(tile_pos)
			
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				$SelectionCoordinator.start_dragging(world_to_map(get_global_mouse_position()))
			else:
				$SelectionCoordinator.stop_dragging()
		
	if event is InputEventMouseMotion:
		if $SelectionCoordinator.is_dragging:
			$SelectionCoordinator.update_dragging(world_to_map(get_global_mouse_position()))

func world_to_map(world_pos):
	return Vector2(
		int(world_pos.x / tile_set.tile_size.x),
		int(world_pos.y / tile_set.tile_size.y)
	)
	
func _on_selection_created(tiles: Array[Vector2]):
	pass
#	for tile in tiles:
#		TileCoordinator.wall_clicked(tile)

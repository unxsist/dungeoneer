extends Node

var torches = {}
var scene: Node2D
var tile_size = Vector2(32, 32)
const tileCustomDataName = "SUPPORTS_TORCH"

func reset():
	self.torches.clear()
	self.scene = null
	
func set_scene(currentScene: Node2D):
	self.scene = currentScene
	self.initialize_torches()
	
func initialize_torches():
	var claimed_tiles = TileCoordinator.tilemap.get_used_cells_by_id(0, 0, Vector2(1, 1))
	for tile in claimed_tiles:
		place_torch(tile)
	
func place_torch(tile_pos: Vector2, place_below = false):
	var should_place_torch = true
	for check_x in range(tile_pos.x - 2, tile_pos.x + 3):
#		for check_y in range(tile_pos.y - 1, tile_pos.y + 2):
		var tile_data = TileCoordinator.tilemap.get_cell_tile_data(0, Vector2(check_x, tile_pos.y))
		if torches.has(Vector2(check_x, tile_pos.y)) and tile_data.get_custom_data(self.tileCustomDataName):
			should_place_torch = false
				
	var tile_above = TileCoordinator.tilemap.get_cell_tile_data(0, Vector2(tile_pos.x, tile_pos.y - 1))
	var tile_below = TileCoordinator.tilemap.get_cell_tile_data(0, Vector2(tile_pos.x, tile_pos.y + 1))

	var global_pos = TileCoordinator.tilemap.map_to_local(tile_pos)

	if not place_below and should_place_torch and tile_above.get_custom_data(self.tileCustomDataName):
		torches[Vector2(tile_pos.x, tile_pos.y - 1)] = spawn_torch(Vector2(global_pos.x, global_pos.y - 26))
	
	if place_below and should_place_torch and tile_below.get_custom_data(self.tileCustomDataName):
		torches[Vector2(tile_pos.x, tile_pos.y + 1)] = spawn_torch(Vector2(global_pos.x, global_pos.y + 18), true)		
		
	if not place_below:
		self.place_torch(tile_pos, true)
	
func destroy_torch(tile_pos: Vector2):
	if torches.has(tile_pos):
		torches[tile_pos].queue_free()
		torches.erase(tile_pos)

func spawn_torch(position: Vector2, behind_wall = false) -> Node:
	var torch = preload("res://Objects/Torch.tscn").instantiate()
	torch.position = position
	
	if behind_wall:
		torch.hide_sprite()
		
	scene.get_node("Torches").add_child(torch)
	return torch

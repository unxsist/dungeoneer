extends Node

var tile_data = {}
var marked_tiles: Array[DigTileData] = []

var assignments = {}

var tilemap: TileMap = null
var imps: Array[Imp] = []

func _process(delta):
	update_tile_assignments()
	
func reset():
	self.tile_data.clear()
	self.marked_tiles.clear()
	self.tilemap = null
	self.imps.clear()

func set_tilemap(t: TileMap):
	self.tilemap = t
	self.tilemap.connect("wall_marked_for_digging", Callable(self, "_on_wall_marked_for_digging"))
	self.tilemap.connect("wall_unmarked_for_digging", Callable(self, "_on_wall_unmarked_for_digging"))
	
func set_imps(i: Array[Imp]):
	self.imps = i
	
func create_tile_data(tile_pos: Vector2) -> void:
	var data = DigTileData.new()
	data.tile_pos = tile_pos
	data.global_pos = tilemap.map_to_local(tile_pos)
	tile_data[tile_pos] = data

func update_tile_assignments():
	var unassigned_tiles = get_unassigned_tiles()	
	if unassigned_tiles.size() == 0:
		return
	
	var available_imps = get_available_imps()
	if available_imps.size() == 0:
		return
		
	for imp in available_imps:	
		unassigned_tiles.sort_custom(func(tileA: DigTileData, tileB: DigTileData):
			return imp.position.distance_to(tileA.global_pos) < imp.position.distance_to(tileB.global_pos)	
		)
		
		for tile in unassigned_tiles:
			if imp.get_closest_reachable_position(tile.global_pos).distance_to(tile.global_pos) < 35:			
				imp.start_digging(tile)
				assignments[tile] = imp
				return
		
func do_damage_by_imp(tile: DigTileData) -> void:
	if not can_do_damage_by_imp(tile):
		return
	
	tile.damage += 1
	
	if tile.damage < 3:
		tilemap.set_cell(0, tile.tile_pos, 0, Vector2(4 + tile.damage, 0))
	else:
		tilemap.set_cell(0, tile.tile_pos, 0, Vector2(0, 1))
		marked_tiles.erase(tile)
		assignments[tile].stop_digging()
		assignments.erase(tile)
		
func can_do_damage_by_imp(tile: DigTileData):
	var imp = assignments[tile] as Imp
	
	return imp.position.distance_to(tile.global_pos) < 35

func get_unassigned_tiles() -> Array[DigTileData]:
	return marked_tiles.filter(func(tile: DigTileData):
		return not assignments.has(tile)	
	)
	
func get_available_imps() -> Array[Imp]:
	return imps.filter(func(imp: Imp):
		return not imp.is_digging()
	)

func _on_wall_marked_for_digging(tile_pos: Vector2): 
	if not tile_data.has(tile_pos):
		create_tile_data(tile_pos)
		
	var tile = tile_data.get(tile_pos)
	marked_tiles.push_back(tile)	
	
func _on_wall_unmarked_for_digging(tile_pos: Vector2):
	var tile = tile_data.get(tile_pos)
	
	if assignments.has(tile):
		assignments[tile].stop_digging()
		assignments.erase(tile)
		
	marked_tiles.remove_at(marked_tiles.find(tile))


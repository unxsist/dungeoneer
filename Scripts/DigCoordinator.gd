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
	
func set_imps(i: Array[Imp]):
	self.imps = i
	
func create_tile_data(tile_pos: Vector2) -> void:
	var data = DigTileData.new()
	data.tile_pos = tile_pos
	data.global_pos = tilemap.map_to_local(tile_pos)
	data.max_damage = tilemap.get_cell_tile_data(0, tile_pos).get_custom_data("HEALTH")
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

	if tile.is_destroyed():
		marked_tiles.erase(tile)
		assignments[tile].stop_digging()
		assignments.erase(tile)
		
	update_cell_tile(tile)	
		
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
	
func wall_clicked(tile_pos: Vector2):
	var cell_tile_data = tilemap.get_cell_tile_data(0, tile_pos)
	
	if cell_tile_data == null:
		return
	
	if not cell_tile_data.get_custom_data('IS_DIGGABLE'):
		return
	
	if not tile_data.has(tile_pos):
		create_tile_data(tile_pos)
		
	var tile = tile_data.get(tile_pos)
	if not marked_tiles.has(tile):
		marked_tiles.push_back(tile)
	else:
		if assignments.has(tile):
			assignments[tile].stop_digging()
			assignments.erase(tile)
			
		marked_tiles.erase(tile)
		
	update_cell_tile(tile)
		
func update_cell_tile(tile_data: DigTileData):	
	if tile_data.is_destroyed():
		tilemap.set_cell(0, tile_data.tile_pos, 0, Vector2(0, 1))
	else:
		var tile_index = Vector2((4 if marked_tiles.has(tile_data) else 0) + tile_data.damage, 0)
		tilemap.set_cell(0, tile_data.tile_pos, 0, tile_index)
	

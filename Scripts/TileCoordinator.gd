extends Node

var tile_data = {}
var marked_tiles: Array[DigTileData] = []

var assignments = {}
var claim_assignments = {}

var tilemap: TileMap = null
var imps: Array[Imp] = []

func _process(_delta):
	update_digging_assignments()
	update_claiming_assignments()
	
func reset():
	self.tile_data.clear()
	self.marked_tiles.clear()
	self.tilemap = null
	self.imps.clear()

func set_tilemap(t: TileMap):
	self.tilemap = t
	self.collect_tile_data()
	
func set_imps(i: Array[Imp]):
	self.imps = i
	
func collect_tile_data():
	var unclaimed_cells = tilemap.get_used_cells_by_id(0, 0, Vector2(0, 1))
	
	for tile_pos in unclaimed_cells:
		var tile = create_tile_data(tile_pos)
		tile.claimable = true
		
	var claimed_cells = tilemap.get_used_cells_by_id(0, 0, Vector2(1, 1))
	
	for tile_pos in claimed_cells:
		var tile = create_tile_data(tile_pos)
		tile.is_claimed = true
		
	var gold_cells = tilemap.get_used_cells_by_id(0, 1, Vector2(7, 5))
	
	for tile_pos in gold_cells:
		create_tile_data(tile_pos)
	
func create_tile_data(tile_pos: Vector2) -> DigTileData:
	var data = DigTileData.new()
	data.tile_pos = tile_pos
	data.global_pos = tilemap.map_to_local(tile_pos)
	data.max_damage = tilemap.get_cell_tile_data(0, tile_pos).get_custom_data("HEALTH")
	
	if tilemap.get_cell_tile_data(0, tile_pos).get_custom_data("IS_GOLD"):
		data.current_gold = randi_range(16000, 32000)
		data.max_gold = data.current_gold
	
	tile_data[tile_pos] = data
	return data

func update_digging_assignments():
	var unassigned_tiles = get_unassigned_tiles()	
	if unassigned_tiles.size() == 0:
		return
	
	var available_imps = get_available_imps_for_digging()
	if available_imps.size() == 0:
		return
		
	for imp in available_imps:	
		unassigned_tiles.sort_custom(func(tileA: DigTileData, tileB: DigTileData):
			return imp.position.distance_to(tileA.global_pos) < imp.position.distance_to(tileB.global_pos)	
		)
		
		for tile in unassigned_tiles:
			if imp.get_closest_reachable_position(tile.global_pos).distance_to(tile.global_pos) < 25:			
				if imp.is_claiming():
					claim_assignments.erase(imp.claiming_tile)
					imp.stop_claiming()
				
				imp.start_digging(tile)
				assignments[tile] = imp
				return
				
func update_claiming_assignments():
	var unclaimed_tiles = get_unclaimed_tiles()	
	if unclaimed_tiles.size() == 0:
		return
	
	var available_imps = get_available_imps_for_claiming()
	if available_imps.size() == 0:
		return
		
	for imp in available_imps:	
		unclaimed_tiles.sort_custom(func(tileA: DigTileData, tileB: DigTileData):
			return imp.position.distance_to(tileA.global_pos) < imp.position.distance_to(tileB.global_pos)	
		)
		
		for tile in unclaimed_tiles:
			if imp.get_closest_reachable_position(tile.global_pos).distance_to(tile.global_pos) < 5:			
				imp.start_claiming(tile)
				claim_assignments[tile] = imp
				return

func drop_gold_for_imp(tile: DigTileData, requested_drop: int) -> int:
	if not imp_can_grab_gold(tile):
		return 0
		
	if tile.current_gold >= requested_drop:
		tile.current_gold -= requested_drop
		return requested_drop
	else:
		var gold_left = tile.current_gold
		tile.current_gold = 0
		return gold_left
		
func imp_can_grab_gold(tile: DigTileData):
	var imp = assignments[tile] as Imp
	
	return imp.position.distance_to(tile.global_pos) < 35
	
func do_damage_by_imp(tile: DigTileData) -> void:
	if not can_do_damage_by_imp(tile):
		return		
	
	if (tile.max_gold):
		tile.damage = absi((roundi(tile.current_gold / tile.max_gold * 100) / 25) - tile.max_damage)
	else: 
		tile.damage += 1

	if tile.is_destroyed():
		marked_tiles.erase(tile)
		assignments[tile].stop_digging()
		assignments.erase(tile)
		tile.claimable = true
		
	update_cell_tile(tile)	
		
func can_do_damage_by_imp(tile: DigTileData):
	var imp = assignments[tile] as Imp
	
	return imp.position.distance_to(tile.global_pos) < 35

func cancel_digging_assignment(tile: DigTileData) -> void:
	assignments[tile].stop_digging()
	assignments.erase(tile)
	
func cancel_claiming_assignment(tile: DigTileData) -> void:
	claim_assignments[tile].stop_claiming()
	claim_assignments.erase(tile)

func claim_tile(tile: DigTileData) -> void:
	if not can_claim_tile_by_imp(tile):
		return
	
	tile.claimable = false
	tile.is_claimed = true
	
	claim_assignments[tile].stop_claiming()
	claim_assignments.erase(tile)
		
	update_cell_tile(tile)	

func can_claim_tile_by_imp(tile: DigTileData):
	var imp = claim_assignments[tile] as Imp
	
	return imp.position.distance_to(tile.global_pos) < 35

func get_unassigned_tiles() -> Array[DigTileData]:
	return marked_tiles.filter(func(tile: DigTileData):
		return not assignments.has(tile)	
	)

func get_unclaimed_tiles() -> Array:
	return tile_data.values().filter(func(tile: DigTileData):
		return tile.claimable and not claim_assignments.has(tile)
	)
	
func get_available_imps_for_digging() -> Array[Imp]:
	return imps.filter(func(imp: Imp):
		return imp.can_dig() and not imp.is_digging() and not imp.is_picked_up()
	)
	
func get_available_imps_for_claiming() -> Array[Imp]:
	return imps.filter(func(imp: Imp):
		return not imp.is_digging() and not imp.is_claiming() and not imp.is_picked_up()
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
		
func update_cell_tile(dig_tile_data: DigTileData):	
	if dig_tile_data.is_claimed:
		tilemap.set_cell(0, dig_tile_data.tile_pos, 0, Vector2(1, 1))
		TorchPlacement.place_torch(dig_tile_data.tile_pos)		
		return
	
	if marked_tiles.has(dig_tile_data):
		tilemap.set_cell(2, dig_tile_data.tile_pos, 1, Vector2(7, 4), 1)
	else:
		tilemap.set_cell(2, dig_tile_data.tile_pos, 1, Vector2(-1, -1))
	
	if dig_tile_data.is_destroyed():
		tilemap.set_cell(0, dig_tile_data.tile_pos, 0, Vector2(0, 1))
		tilemap.set_cell(1, dig_tile_data.tile_pos, 1, Vector2(-1, -1))
		tilemap.set_cells_terrain_connect(0, [dig_tile_data.tile_pos], 0, 1)
		TorchPlacement.destroy_torch(dig_tile_data.tile_pos)
	elif dig_tile_data.damage > 0:
		var damage_tile_index = Vector2(4 + dig_tile_data.damage - 1, 5)
		tilemap.set_cell(1, dig_tile_data.tile_pos, 1, damage_tile_index)
	

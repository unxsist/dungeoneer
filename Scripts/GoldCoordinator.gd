extends Node

var tilemap: TileMap = null

var treasury_data = {}

func reset():
	self.tilemap = null

func set_tilemap(t: TileMap):
	self.tilemap = t
	setup_treasury()

func setup_treasury():
	var treasury_tiles = tilemap.get_used_cells_by_id(0, 0, Vector2(2, 1))
	
	for tile_pos in treasury_tiles:
		create_treasury_tile_data(tile_pos)

func create_treasury_tile_data(tile_pos: Vector2) -> TreasuryTileData:
	var treasuryTileData = TreasuryTileData.new()
	treasuryTileData.tile_pos = tile_pos
	treasuryTileData.global_pos = tilemap.map_to_local(tile_pos)
	treasuryTileData.gold = 0
	
	treasury_data[tile_pos] = treasuryTileData
	return treasuryTileData
	
func deposit_gold(tile: TreasuryTileData, gold: int):
	tile.gold += gold
	update_cell_tile(tile)	
	
func get_available_treasury_tile_for_deposit(gold_deposit: int):
	for tile_pos in treasury_data.keys():
		if treasury_data[tile_pos].gold + gold_deposit <= treasury_data[tile_pos].max_gold:
			return treasury_data[tile_pos]
			
	return null
	
func update_cell_tile(tile_data: TreasuryTileData):	
	tilemap.set_cell(0, tile_data.tile_pos, 0, Vector2(2, 1))
	
	if tile_data.percentage_filled() >= 1:
		tilemap.set_cell(0, tile_data.tile_pos, 0, Vector2(3, 1))	
	
	if tile_data.percentage_filled() >= 40:
		tilemap.set_cell(0, tile_data.tile_pos, 0, Vector2(4, 1))
	
	if tile_data.percentage_filled() >= 80:
		tilemap.set_cell(0, tile_data.tile_pos, 0, Vector2(5, 1))

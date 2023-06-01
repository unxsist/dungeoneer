extends Node

var scene = null
var tilemap: TileMap = null

var gold_nodes = {}

func _ready():
	var root = get_tree().root
	scene = root.get_child(root.get_child_count() - 1)

func reset():
	self.tilemap = null

func set_tilemap(t: TileMap):
	self.tilemap = t
	setup_treasury()

func setup_treasury():
	var treasury_tiles = tilemap.get_used_cells_by_id(0, 0, Vector2(2, 1))
	
	for tile_pos in treasury_tiles:
		create_treasury_tile_data(tile_pos)

func create_treasury_tile_data(tile_pos: Vector2):
	var gold = preload("res://Objects/Gold.tscn").instantiate()
	scene.add_child(gold)	
	
	gold.gold = 0
	gold.global_position = tilemap.map_to_local(tile_pos)
	
	gold_nodes[gold.get_instance_id()] = gold
	
func deposit_gold(goldNode: Gold, gold: int):
	gold_nodes[goldNode.get_instance_id()].gold += gold
	
func get_gold_node_for_deposit(gold_deposit: int):
	for gold in gold_nodes.values():
		if gold.gold + gold_deposit < gold.max_gold:
			return gold

	return null

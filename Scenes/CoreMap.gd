extends Node2D

func _ready():
	TileCoordinator.reset()
	TileCoordinator.set_tilemap($MainTilemap)
	TileCoordinator.set_imps(get_imps())
	GoldCoordinator.reset()
	GoldCoordinator.set_tilemap($MainTilemap)
	TorchPlacement.reset()
	TorchPlacement.set_scene(self)
	
func get_imps() -> Array[Imp]:
	var imps: Array[Imp] = []
	
	for node in get_tree().get_nodes_in_group("Imps"):
		imps.push_back(node as Imp)
	
	return imps

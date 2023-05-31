class_name TreasuryTileData 

extends Resource

var tile_pos: Vector2
var global_pos: Vector2
var max_gold : float = 16000
var gold : float = 0

func percentage_filled() -> int:
	return roundi((gold / max_gold) * 100)

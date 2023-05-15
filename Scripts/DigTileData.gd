class_name DigTileData 

extends Resource

var tile_pos: Vector2
var global_pos: Vector2
var damage: int = 0
var max_damage: int = 4

func is_destroyed() -> bool:
	return damage >= max_damage

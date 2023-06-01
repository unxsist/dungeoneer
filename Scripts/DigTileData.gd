class_name DigTileData 

extends Resource

var tile_pos: Vector2
var global_pos: Vector2
var damage: int = 0
var max_damage: int = 4
var max_gold: float = 0
var current_gold: float = 0

var claimable: bool = false
var is_claimed: bool = false

func is_destroyed() -> bool:
	return damage >= max_damage

class_name SelectionCoordinator
extends Node2D

var drag_start = Vector2.ZERO
var drag_start_tile_pos = Vector2.ZERO

var drag_end = Vector2.ZERO
var drag_end_tile_pos = Vector2.ZERO

var is_dragging = false
var tilemap: TileMap = null

signal selection_created(tiles: Array[Vector2])

func set_tilemap(map: TileMap):
	self.tilemap = map

func start_dragging(tile_pos: Vector2):
	drag_start_tile_pos = tile_pos
	drag_end_tile_pos = tile_pos
	print("start dragging at", drag_start_tile_pos, drag_end_tile_pos)
	
	var coords = tilemap.map_to_local(tile_pos)
	
	drag_start = Vector2(coords.x - 16, coords.y - 16)
	drag_end = Vector2(coords.x - 16, coords.y - 16)
	
	is_dragging = true
	
func update_dragging(tile_pos: Vector2):
	drag_end_tile_pos = tile_pos
	drag_end = tilemap.map_to_local(tile_pos)
	drag_end = Vector2(drag_end.x + 16, drag_end.y + 16)
#
	queue_redraw()
	
func stop_dragging():
	is_dragging = false
	
	if drag_start_tile_pos == drag_end_tile_pos:
		emit_signal("selection_created", [drag_start_tile_pos] as Array[Vector2])
		return
	
	if drag_end_tile_pos < drag_start_tile_pos:
		var orig_drag_end = drag_end_tile_pos
		drag_end_tile_pos = drag_start_tile_pos
		drag_start_tile_pos = orig_drag_end

	var tiles: Array[Vector2] = []
	for x in range(drag_start_tile_pos.x, drag_end_tile_pos.x + 1, 1):
		for y in range(drag_start_tile_pos.y, drag_end_tile_pos.y + 1, 1):
			tiles.push_back(Vector2(x, y))
			
	emit_signal("selection_created", tiles)
	
	queue_redraw()

func _draw():
	if is_dragging:
		if drag_start.x == drag_end.x or drag_start.y == drag_end.y:
			return	

		draw_rect(Rect2(drag_start, drag_end - drag_start), Color(255, 255, 255), false, 1)	
	

extends Node

var torches = {}
var scene: Node2D

func reset():
	self.torches.clear()
	self.scene = null
	
func set_scene(scene: Node2D):
	self.scene = scene
	
func place_torch(position: Vector2):
	spawn_torch(position)
#	pass
	
func spawn_torch(position: Vector2):
	var torch = preload("res://Objects/Torch.tscn").instantiate()
	torch.position = position
	scene.get_node("Torches").add_child(torch)
#	torch.add_to_group("Torches") # Add the torch to the "Torches" group

extends Node2D

var scene = null
var pickedUpCreatures = []

var tooltip: PickedUpCreaturesTooltip = null

func _ready():
	var root = get_tree().root
	scene = root.get_child(root.get_child_count() - 1)
	tooltip = preload("res://UI/PickedUpCreaturesTooltip.tscn").instantiate()
	tooltip.visible = false
	scene.add_child(tooltip)
	
func pickup_creature(node: Node2D):
	if node.has_method("pick_up"):
		node.pick_up()
	
	pickedUpCreatures.push_back(node)
	node.get_parent().remove_child(node)
	
	var button = preload("res://UI/Creatures/ImpButton.tscn").instantiate()
	tooltip.add_to_tooltip(button)
	tooltip.visible = true

func drop_creature():
	if pickedUpCreatures.size() > 0:
		var creature = pickedUpCreatures.pop_front()
		creature.global_position = self.get_global_mouse_position()
		
		if creature.has_method("drop"):
			creature.drop()
		
		scene.add_child(creature)
		tooltip.pop_from_tooltip()
		
	tooltip.visible = pickedUpCreatures.size() > 0

func _input(event):
	if event is InputEventMouseButton and event.is_pressed():
		if event.button_index == MOUSE_BUTTON_RIGHT:
			drop_creature()
	
	if event is InputEventMouseMotion:
		tooltip.global_position = get_global_mouse_position() + Vector2(10, 10)

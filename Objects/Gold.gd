class_name Gold

extends Node2D

@export var max_gold : float = 16000
var gold : float = 0 : set = setGold

func setGold(value: float):
	gold = value
	
	$AnimatedSprite2D.visible = false
	
	if percentage_filled() >= 75:
		$AnimatedSprite2D.visible = true
		$AnimatedSprite2D.frame = 2
	elif percentage_filled() >= 50:
		$AnimatedSprite2D.visible = true
		$AnimatedSprite2D.frame = 1
	elif percentage_filled() >= 25:
		$AnimatedSprite2D.visible = true
		$AnimatedSprite2D.frame = 0
		
	$Tooltip/Label.text = "Gold: " + str(gold)		

func percentage_filled() -> int:
	return roundi((gold / max_gold) * 100)

func _on_mouse_entered():
	print('entered')
	$Tooltip.visible = true	

func _on_mouse_exited():
	print('exited')
	$Tooltip.visible = false

func _on_input_event(viewport, event, shape_idx):
	if event is InputEventMouseMotion:
		$Tooltip.global_position = get_global_mouse_position() + Vector2(10, 10)

class_name PickedUpCreaturesTooltip
extends Control

func add_to_tooltip(control: Control):
	$GridContainer.add_child(control)
	
func pop_from_tooltip():
	if $GridContainer.get_child_count() > 0:
		$GridContainer.remove_child($GridContainer.get_child(0))

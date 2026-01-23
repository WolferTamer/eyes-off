extends Node


var REPAIR_HIDDEN = true
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if(Input.is_action_just_pressed("menu")):
		REPAIR_HIDDEN = !REPAIR_HIDDEN

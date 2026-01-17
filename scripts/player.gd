extends CharacterBody2D

const shot = preload("res://scenes/shot.tscn")
@onready var shot_container = get_node("../ShotContainer")
const SPEED = 300.0
const SPRINT_SPEED = 600.0


func _physics_process(delta: float) -> void:
	# Add the gravity.
	var direction = Input.get_vector("left", "right","up", "down")
	if Input.is_action_pressed("sprint"):
		velocity = direction * SPRINT_SPEED
	else:
		velocity = direction * SPEED
	
	if Input.is_action_just_pressed("shoot") and shot_container != null:
		var mousePos = get_global_mouse_position()
		var instance = shot.instantiate()
		instance.rotation = global_position.direction_to(mousePos).angle()
		instance.position = global_position
		instance.startShooting()
		shot_container.add_child(instance)
	move_and_slide()

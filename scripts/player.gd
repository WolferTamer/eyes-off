extends CharacterBody2D

const shot = preload("res://scenes/shot.tscn")
const step = preload("res://scenes/step.tscn")
@onready var shot_container = get_node("../ShotContainer")
const SPEED = 300.0
const SPRINT_SPEED = 600.0
var step_timer = 0.0


func _physics_process(delta: float) -> void:
	# Add the gravity.
	var direction = Input.get_vector("left", "right","up", "down")
	step_timer += delta
	if direction.length() == 0:
		velocity = Vector2.ZERO
	elif Input.is_action_pressed("sprint"):
		velocity = direction * SPRINT_SPEED
		if step_timer >= 0.5:
			var instance = step.instantiate()
			instance.max_radius = 800
			instance.grow_speed = 400
			instance.global_position = global_position
			%StepContainer.add_child(instance)
			step_timer = 0
	else:
		if step_timer >= 1:
			var instance = step.instantiate()
			instance.global_position = global_position
			%StepContainer.add_child(instance)
			step_timer = 0
		velocity = direction * SPEED
	
	if Input.is_action_just_pressed("shoot") and shot_container != null:
		var mousePos = get_global_mouse_position()
		var instance = shot.instantiate()
		instance.rotation = global_position.direction_to(mousePos).angle()
		instance.position = global_position
		instance.startShooting()
		shot_container.add_child(instance)
	move_and_slide()

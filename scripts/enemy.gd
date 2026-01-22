extends CharacterBody2D


const SPEED = 300.0
@onready var area2d = $Area2D
@onready var line = $Line2D
#Basic Pattern:
#Enemy is given a path with nodes at specific stopping points.
#At these sopping points the enemy looks behind them
#At the end of the path the enemy turns around and goes the other way

func _physics_process(delta: float) -> void:
	var bodies = area2d.get_overlapping_bodies()
	for body in bodies:
		var space_state = get_world_2d().direct_space_state
		# use global coordinates, not local to nodedsd
		var query = PhysicsRayQueryParameters2D.create(global_position, body.global_position)
		query.collision_mask = 0b1010
		line.points[0] = to_local(global_position)
		var result = space_state.intersect_ray(query)
		
		line.points[0] = to_local(result.position)
		if (result.collider != null && result.collider.name.contains("Player")):
			print("Time to hunt!")
	move_and_slide()

extends CharacterBody2D


const CHASE_SPEED = 200.0
const TRAVEL_SPEED = 100.0
@onready var area2d = $Area2D
@onready var line = $Line2D
@onready var light = $PointLight2D
@onready var direction = $Area2D.rotation
var location = "Entrance"
var prev_rotation = 0.0
var rotate_start = Time.get_unix_time_from_system()-0.5
@onready var NavPoints = %NavPoints
@onready var scream = $Scream
@onready var nav_agent = $NavigationAgent2D
var mode = "travel"
var target : Node2D = null
#Basic Pattern:
#Enemy is given a path with nodes at specific stopping points.
#At these sopping points the enemy looks behind them
#At the end of the path the enemy turns around and goes the other way

func _ready() -> void:
	nav_agent.velocity_computed.connect(_on_nav_velocity_computed)

func _on_nav_velocity_computed(safe_velocity):
	if mode == "follow":
		velocity = velocity.move_toward(safe_velocity, 100)
		move_and_slide()
	
func _physics_process(delta: float) -> void:
	_calc_travel(delta)
	_calc_turn()
	_calc_follow(delta)
	_calc_alert(delta)
	
	var bodies = area2d.get_overlapping_bodies()
	for body in bodies:
		var space_state = get_world_2d().direct_space_state
		# use global coordinates, not local to nodedsd
		var query = PhysicsRayQueryParameters2D.create(global_position, body.global_position)
		query.collision_mask = 0b1010
		line.points[0] = to_local(global_position)
		var result = space_state.intersect_ray(query)
		
		if(!result.has("collider")): continue
		line.points[0] = to_local(result.position)
		if (result.collider.name.contains("Player") && !scream.playing):
			print("Following!")
			$Timer.stop()
			target = result.collider
			scream.play(0.1) 
			mode = "follow"
			nav_agent.target_position = target.global_position
	move_and_slide()

func _calc_alert(delta: float):
	if mode == "alert":
		var next_path_pos = nav_agent.get_next_path_position()
		var dir = global_position.direction_to(next_path_pos)
		var new_velocity = dir * CHASE_SPEED
		velocity = new_velocity

func _calc_follow(delta: float):
	if mode == "follow":
		var next_path_pos = nav_agent.get_next_path_position()
		var dir = global_position.direction_to(next_path_pos)
		var new_velocity = dir * CHASE_SPEED
		velocity = new_velocity
		var space_state = get_world_2d().direct_space_state
		var query = PhysicsRayQueryParameters2D.create(global_position, target.global_position)
		query.collision_mask = 0b1010
		var result = space_state.intersect_ray(query)
		if result.has("collider") && result.collider.name.contains("Player") && area2d.get_overlapping_bodies().has(target):
			area2d.look_at(target.global_position)
			light.look_at(target.global_position)
			nav_agent.target_position = target.global_position

func _calc_travel(delta : float):
	if mode == "travel" && target:
		var frame_speed = TRAVEL_SPEED * delta
		var dist = global_position.distance_to(target.global_position)
		if dist <= frame_speed:
			global_position = target.global_position
			velocity = Vector2.ZERO
			mode = "wait"
			$Timer.start(1.5)
		else:
			var direct = global_position.direction_to(target.global_position)
			velocity = direct * TRAVEL_SPEED

func _calc_turn():
	if  mode == "turn":
		var difference = Time.get_unix_time_from_system() - rotate_start
		area2d.rotation = lerp_angle(prev_rotation, direction, difference*2)
		light.rotation = lerp_angle(prev_rotation, direction, difference*2)
		if(difference >= 0.5):
			mode = "travel"
	

func _on_timer_timeout() -> void:
	var final_val = 0
	var rand = randi_range(0,LevelNav.main[location].size()-1)
	var newLoc = LevelNav.main[location][rand]
	target = NavPoints.get_node(newLoc)
	if(target):
		var direction_vector: Vector2 = (global_position - target.global_position).normalized()
		if direction_vector.y  < -0.1:
			final_val = PI/2
		elif direction_vector.x  > 0.1:
			final_val = PI
		elif direction_vector.y  > 0.1:
			final_val = 3*PI/2
		rotate_start = Time.get_unix_time_from_system()
		prev_rotation = direction
		direction = final_val
		location = newLoc
		mode = "turn"
	else:
		$Timer.start(1)

func alert(pos: Vector2):
	if mode == "follow": return
	print("alerted!")
	mode = "alert"
	area2d.look_at(pos)
	light.look_at(pos)
	nav_agent.target_position = pos
	

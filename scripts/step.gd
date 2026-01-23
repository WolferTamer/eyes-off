extends Node2D

@export var grow_speed = 200.0
@export var max_radius = 300.0
@onready var shape = $CollisionShape2D
var radius = 50

func _ready() -> void:
	shape.shape = CircleShape2D.new()

# Called when the node enters the scene tree for the first time.
func _draw() -> void:
	draw_circle(Vector2(0,0),radius, Color(Color.AQUA,lerp(0.4,0.1,radius/max_radius)), false, 5.0)

func _process(delta: float) -> void:
	queue_redraw()
	radius += delta*grow_speed
	shape.shape.radius = radius
	if radius >= max_radius:
		queue_free()
	


func _on_body_entered(body: Node2D) -> void:
	print(body)
	body.alert(global_position)

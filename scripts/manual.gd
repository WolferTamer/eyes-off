extends HBoxContainer


const pages = ["[color=black]text 1", "[color=blue]text 2", "[color=red]text 3"]
var index = 0
var following = false
@onready var backbutton = $CenterContainer/Button
@onready var forwardbutton = $CenterContainer2/Button
@onready var label = $AspectRatioContainer/RichTextLabel
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	label.text = pages[index]
	backbutton.disabled = true

func _on_back_pressed() -> void:
	if(index < 1):
		index = 0
		backbutton.disabled = false
		return
	index-= 1
	label.text = pages[index]
	if(index == 0):
		backbutton.disabled = true
	if(forwardbutton.disabled):
		forwardbutton.disabled = false
	

func _on_forward_pressed() -> void:
	if(index >= pages.size()-1):
		index = pages.size()-1
		forwardbutton.disabled = false
		return
	index+= 1
	label.text = pages[index]
	if(index == pages.size()-1):
		forwardbutton.disabled = true
	if(backbutton.disabled):
		backbutton.disabled = false


func _on_rich_text_label_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			following = true
		elif event.button_index == MOUSE_BUTTON_LEFT and event.is_released():
			following = false
			var viewport_size = get_viewport_rect().size
			position.x = max(0,position.x)
			position.y = max(0,position.y)
			position.x = min(position.x, viewport_size.x-size.x)
			position.y = min(position.y, viewport_size.y-size.y)
			print(size)
	elif event is InputEventMouseMotion and following:
		position+= event.relative
		pass
	else:
		pass

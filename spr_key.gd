extends Area2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	input_pickable = true #tells area2d to react to the mouse on collision blocks
	input_event.connect(_on_input_event)

func _on_input_event(event: InputEvent, shapeidx : int) :
	if event is InputEventMouseButton  and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		queue_free()
	

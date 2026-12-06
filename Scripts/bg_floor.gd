extends Area2D

@export var duration := 0.0

@onready var cell_mark: Marker2D = %CellMark
@onready var cell_move_f: CollisionShape2D = $Cell_moveF


func _ready() -> void :
	input_pickable = true #tells area2d to react to the mouse on collision blocks
	input_event.connect(_on_input_event) 
# input_event says whenever the mouse does something run on_input_event

func _on_input_event(_viewport, event: InputEvent, shape_idx: int) -> void:
	# filters the input from any mouse activity to only the left click	
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
		
	var owner_id: int = shape_find_owner(shape_idx)
	var clicked: Node = shape_owner_get_owner(owner_id)
		
	if clicked == cell_move_f :
		_move_camera(cell_mark)

func _move_camera(mark: Marker2D) -> void :
	get_tree().call_group("camera", "go_to", mark.global_position, duration)
	#go to the tree go to camera in camera call go_to with the above paramaters
	

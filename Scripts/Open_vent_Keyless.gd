extends Area2D

@export var duration := 0.0

@onready var cell_mark: Marker2D = %CellMark

@onready var warning_marker: Marker2D = %warning_marker

@onready var cell_move_v: CollisionShape2D = $Cell_moveV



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
		
	if clicked == cell_move_v :
		print("clicked: ", clicked.name, " | scene_order: ", GameState.scene_order)
		if GameState.scene_order == 5 :
			var screen = get_tree().get_first_node_in_group("text_screen")
			if screen:
				await screen.show_text("He's Coming \n Hide it", 1.0)
			_move_camera(cell_mark)
			GameState.key_equipped = false
			GameState.scene_order += 1
			
			GameState.start_hide_timer()
		else : 
			_move_camera(cell_mark)
			
		

func _move_camera(mark: Marker2D) -> void :
	get_tree().call_group("camera", "go_to", mark.global_position, duration)
	#go to the tree go to camera in camera call go_to with the above paramaters
	
func _change_scene(mark : Marker2D) -> void :
	GameState.scene_order += 1
	get_tree().call_group("camera", "go_to", mark.global_position, duration)

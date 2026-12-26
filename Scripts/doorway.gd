extends Area2D

@export var duration := 0.25

@onready var cell_mark: Marker2D = %CellMark
@onready var cell_move_d: CollisionShape2D = $Cell_moveD
@onready var lock: CollisionShape2D = $Lock


func _ready() -> void:
	input_pickable = true
	input_event.connect(_on_input_event)


func _on_input_event(_viewport, event: InputEvent, shape_idx: int) -> void:
	if GameState.input_locked or GameState.mode != GameState.Mode.PLAYING or GameState.phone_prompt_open:
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return

	var owner_id: int = shape_find_owner(shape_idx)
	var clicked: Node = shape_owner_get_owner(owner_id)

	if clicked == cell_move_d:
		_move_camera(cell_mark)
	elif clicked == lock:
		if GameState.current_level == 3 and GameState.is_holding_lockpick():
			GameState.trigger_victory()
		else:
			GameState.show_subtitle("It's locked tight.", 2.2)


func _move_camera(mark: Marker2D) -> void:
	get_tree().call_group("camera", "go_to", mark.global_position, duration)

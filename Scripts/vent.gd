extends Area2D

@export var duration := 0.25

@onready var cell_mark: Marker2D = %CellMark
@onready var cell_move_v: CollisionShape2D = $Cell_moveV
@onready var open_vent_mark: Marker2D = %Open_vent_Mark
@onready var bolt_collision: CollisionShape2D = $Bolt_collision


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

	if clicked == cell_move_v:
		_move_camera(cell_mark)
	elif clicked == bolt_collision and not GameState.vent_opened:
		if GameState.current_level == 2 and GameState.is_holding_screwdriver():
			GameState.trigger_vent_open()
			_move_camera(open_vent_mark)
		else:
			GameState.show_subtitle("It's bolted shut. I need something to unscrew it.", 2.4)


func _move_camera(mark: Marker2D) -> void:
	get_tree().call_group("camera", "go_to", mark.global_position, duration)

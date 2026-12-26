extends Area2D

@export var duration := 0.25

@onready var cell_mark: Marker2D = %CellMark
@onready var cell_move_v: CollisionShape2D = $Cell_moveV
@onready var open_vent_keyless_mark: Marker2D = %OpenVentKeylessMark
@onready var getkey: CollisionShape2D = $getkey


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
		GameState.navigate_to_view("cell", cell_mark.global_position, duration)
	elif clicked == getkey and GameState.key_state == GameState.ItemState.UNFOUND:
		GameState.pickup_key()
		GameState.navigate_to_view("vent", open_vent_keyless_mark.global_position, duration)

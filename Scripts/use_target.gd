class_name UseTarget
extends Area2D

@export var required_item: String = ""        # item id that must be selected
@export var flag_name: String = ""            # flag set when done, e.g. "floorboard_placed"
@export var consume_item: bool = true         # false for tools like the screwdriver
@export var allow_pickup_back: bool = false   # true for the floorboard
@export var item_icon: Texture2D              # icon used when picking back up
@export var shown_when_done: Array[CanvasItem] = []   # e.g. the placed floorboard sprite
@export var hidden_when_done: Array[CanvasItem] = []  # e.g. the bolt sprite

signal state_changed(done: bool)

func _ready() -> void:
	if required_item == "" or flag_name == "":
		push_error("UseTarget '%s' needs required_item and flag_name" % name)
		return
	input_pickable = true
	input_event.connect(_on_input_event)
	_apply(GameState.get_flag(flag_name))

func _on_input_event(_viewport, event: InputEvent, _shape_idx: int) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return

	if GameState.get_flag(flag_name):
		if allow_pickup_back:
			GameState.set_flag(flag_name, false)
			GameState.add_item(required_item, _get_icon())
			_apply(false)
		return

	if GameState.selected_item != required_item:
		return

	if consume_item:
		GameState.remove_item(required_item)
	GameState.set_flag(flag_name, true)
	_apply(true)

func _apply(done: bool) -> void:
	for node in shown_when_done:
		node.visible = done
	for node in hidden_when_done:
		node.visible = not done
	state_changed.emit(done)

func _get_icon() -> Texture2D:
	if item_icon:
		return item_icon
	for node in shown_when_done:
		if node is Sprite2D:
			return node.texture
	return null

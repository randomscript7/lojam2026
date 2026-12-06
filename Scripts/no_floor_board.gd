extends Area2D

@export var item_id: String = "SprFloorBoardLoose"  
@export var flag_name: String = "floorboard_replaced"

@onready var placed_sprite: Sprite2D = $SprFloorboardLoose

func _ready() -> void:
	input_pickable = true
	input_event.connect(_on_input_event)
	placed_sprite.visible = GameState.get_flag(flag_name)

func _on_input_event(_viewport, event: InputEvent, _shape_idx: int) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return

	if GameState.get_flag(flag_name):
		# board is in the hole: pick it back up
		GameState.set_flag(flag_name, false)
		placed_sprite.visible = false
		GameState.add_item(item_id, placed_sprite.texture)
	elif GameState.selected_item == item_id:
		# hole is empty and the board is selected: place it
		GameState.remove_item(item_id)
		GameState.set_flag(flag_name, true)
		placed_sprite.visible = true

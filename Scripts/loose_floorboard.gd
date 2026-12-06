extends Area2D

@export var item_id: String = ""
@export var icon: Texture2D 
@onready var sprite: Sprite2D = $SprFloorboardLoose

func _ready() -> void:
	# if already collected (or used) in an earlier visit, don't respawn
	if GameState.has_item(item_id) or GameState.get_flag("used_" + item_id):
		queue_free()
		return
	input_pickable = true
	input_event.connect(_on_input_event)

func _on_input_event(_viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		print(name, " clicked | item_id: '", item_id, "' | selected: '", GameState.selected_item, "'")
		GameState.add_item(item_id, sprite.texture)
		queue_free()
		

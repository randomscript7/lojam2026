extends Area2D

@export var item_id: String = "Screwdriver"
@export var required_item: String = "SprFloorBoardLoose"  # board's Item Id

@onready var sprite: Sprite2D = $SprScrewdriver
@onready var shape: CollisionShape2D = $Screwdriver_collision

func _ready() -> void:
	if GameState.has_item(item_id) or GameState.get_flag("used_" + item_id):
		queue_free()
		return
	input_pickable = true
	input_event.connect(_on_input_event)
	GameState.inventory_changed.connect(_update_access)
	_update_access()

func _update_access() -> void : # only reachable when the floorboard is in the inventory
	var open: bool = GameState.has_item(required_item)
	print("screwdriver access: ", open, " | inventory: ", GameState.inventory.keys())
	shape.set_deferred("disabled", not open)
	sprite.visible = open

func _on_input_event(_viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		print(name, " clicked | item_id: '", item_id, "' | selected: '", GameState.selected_item, "'")
		GameState.add_item(item_id, sprite.texture)
		queue_free()

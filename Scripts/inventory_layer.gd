extends CanvasLayer

@onready var bar: HBoxContainer = $IconBar

func _ready() -> void:
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	# whenever inventory is changed run refresh
	GameState.inventory_changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	for child in bar.get_children():#wipe all icons
		child.queue_free()
# rebuild the tools that are still there as icons
	for id in GameState.inventory:
		# force all textures to be similair size to fit in the bar
		var button := TextureButton.new()
		button.texture_normal = GameState.inventory[id]
		button.ignore_texture_size = true
		button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		button.custom_minimum_size = Vector2(64, 64)
		button.pressed.connect(func(): GameState.selected_item = id)
		bar.add_child(button)

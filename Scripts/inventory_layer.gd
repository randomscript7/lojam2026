extends CanvasLayer

const PIXELTA_FONT: FontFile = preload("res://assets/fonts/Pixelta.ttf")

@onready var bar: HBoxContainer = $IconBar


func _ready() -> void:
	layer = 14
	GameState.inventory_changed.connect(_refresh)
	GameState.mode_changed.connect(func(_m: int) -> void: _refresh())
	_refresh()


func _refresh() -> void:
	for child in bar.get_children():
		child.queue_free()

	if GameState.mode != GameState.Mode.PLAYING:
		bar.visible = false
		return

	var items := GameState.get_carried_items()
	bar.visible = not items.is_empty()

	for item in items:
		var slot := PanelContainer.new()
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.05, 0.05, 0.05, 0.8)
		style.border_color = Color(0.8, 0.8, 0.8, 0.9)
		style.set_border_width_all(2)
		style.set_content_margin_all(8)
		slot.add_theme_stylebox_override("panel", style)

		var hbox := HBoxContainer.new()
		hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_theme_constant_override("separation", 10)
		slot.add_child(hbox)

		var tex_rect := TextureRect.new()
		tex_rect.texture = item["icon"]
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex_rect.custom_minimum_size = Vector2(44, 44)
		tex_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(tex_rect)

		var lbl := Label.new()
		lbl.text = item["label"]
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl.add_theme_font_override("font", PIXELTA_FONT)
		lbl.add_theme_font_size_override("font_size", 22)
		lbl.add_theme_color_override("font_color", Color.WHITE)
		hbox.add_child(lbl)

		bar.add_child(slot)

extends CanvasLayer

const PIXELTA_FONT: FontFile = preload("res://assets/fonts/Pixelta.ttf")
const PAUSE_ICON_PATH: String = "res://assets/human-final/pause-icon.png"

var _pause_button: TextureButton
var _pause_overlay: ColorRect


func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	GameState.mode_changed.connect(_on_mode_changed)
	_on_mode_changed(GameState.mode)


func _build_ui() -> void:
	var atlas := AtlasTexture.new()
	atlas.atlas = load(PAUSE_ICON_PATH)
	atlas.region = Rect2(54, 52, 20, 24)

	_pause_button = TextureButton.new()
	_pause_button.name = "PauseButton"
	_pause_button.texture_normal = atlas
	_pause_button.ignore_texture_size = true
	_pause_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	_pause_button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pause_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_pause_button.focus_mode = Control.FOCUS_NONE
	_pause_button.anchor_left = 1.0
	_pause_button.anchor_right = 1.0
	_pause_button.anchor_top = 0.0
	_pause_button.anchor_bottom = 0.0
	_pause_button.offset_left = -64.0
	_pause_button.offset_right = -20.0
	_pause_button.offset_top = 18.0
	_pause_button.offset_bottom = 66.0
	_pause_button.pressed.connect(_toggle_pause)
	add_child(_pause_button)

	_pause_overlay = ColorRect.new()
	_pause_overlay.name = "PauseOverlay"
	_pause_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_overlay.color = Color(0.0, 0.0, 0.0, 0.78)
	_pause_overlay.visible = false
	_pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_pause_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_overlay.add_child(center)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 20)
	center.add_child(vbox)

	var title := Label.new()
	title.text = "PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", PIXELTA_FONT)
	title.add_theme_font_size_override("font_size", 52)
	title.add_theme_color_override("font_color", Color.WHITE)
	vbox.add_child(title)

	var resume_btn := _make_button("Resume", 36)
	resume_btn.pressed.connect(func() -> void: _set_paused(false))
	vbox.add_child(resume_btn)

	var menu_btn := _make_button("Main Menu", 32)
	menu_btn.pressed.connect(func() -> void:
		_set_paused(false)
		GameState.return_to_main_menu()
	)
	vbox.add_child(menu_btn)


func _make_button(text: String, font_size: int) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font", PIXELTA_FONT)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_hover_color", Color(0.85, 0.25, 0.25, 1.0))
	btn.add_theme_color_override("font_pressed_color", Color(0.65, 0.15, 0.15, 1.0))
	var empty := StyleBoxEmpty.new()
	empty.set_content_margin_all(8)
	btn.add_theme_stylebox_override("normal", empty)
	btn.add_theme_stylebox_override("hover", empty)
	btn.add_theme_stylebox_override("pressed", empty)
	btn.add_theme_stylebox_override("focus", empty)
	return btn


func _unhandled_input(event: InputEvent) -> void:
	if GameState.mode != GameState.Mode.PLAYING:
		return
	if event.is_action_pressed("ui_cancel"):
		_toggle_pause()
		get_viewport().set_input_as_handled()


func _toggle_pause() -> void:
	if GameState.mode != GameState.Mode.PLAYING:
		return
	_set_paused(not get_tree().paused)


func _set_paused(paused: bool) -> void:
	get_tree().paused = paused
	_pause_overlay.visible = paused


func _on_mode_changed(new_mode: int) -> void:
	var playing: bool = (new_mode == GameState.Mode.PLAYING)
	_pause_button.visible = playing
	if not playing and get_tree().paused:
		_set_paused(false)

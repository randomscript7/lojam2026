extends CanvasLayer

const PIXELTA_FONT: FontFile = preload("res://assets/fonts/Pixelta.ttf")

var _countdown_panel: PanelContainer
var _countdown_label: Label
var _subtitle_panel: PanelContainer
var _subtitle_label: RichTextLabel
var _subtitle_tween: Tween
var _bottom_arrow: Control


class BottomNavArrow extends BaseButton:
	var _hovered: bool = false

	func _ready() -> void:
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(func() -> void:
			_hovered = true
			queue_redraw()
		)
		mouse_exited.connect(func() -> void:
			_hovered = false
			queue_redraw()
		)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var pad_x: float = 16.0
		var top_y: float = 8.0
		var tip_y: float = h - 6.0
		var mid_x: float = w * 0.5
		var thickness: float = 9.0

		var pts := PackedVector2Array([
			Vector2(pad_x, top_y),
			Vector2(mid_x, tip_y - thickness),
			Vector2(w - pad_x, top_y),
			Vector2(w - pad_x, top_y + thickness),
			Vector2(mid_x, tip_y),
			Vector2(pad_x, top_y + thickness),
		])

		var fill_alpha: float = 0.68 if _hovered else 0.34
		var outline_alpha: float = 0.55 if _hovered else 0.28

		draw_colored_polygon(pts, Color(1.0, 1.0, 1.0, fill_alpha))
		var closed := PackedVector2Array(pts)
		closed.append(pts[0])
		draw_polyline(closed, Color(0.0, 0.0, 0.0, outline_alpha), 2.0, true)


func _ready() -> void:
	add_to_group("text_screen")
	layer = 15
	visible = true
	_build_hud()

	GameState.subtitle_requested.connect(_on_subtitle_requested)
	GameState.hide_timer_started.connect(_on_hide_timer_started)
	GameState.hide_timer_stopped.connect(_on_hide_timer_stopped)
	GameState.mode_changed.connect(_on_mode_changed)
	GameState.nav_state_changed.connect(_refresh_nav_arrow)
	_on_mode_changed(GameState.mode)
	_refresh_nav_arrow()


func _build_hud() -> void:
	# Top-center urgent hide timer banner (non-blocking)
	_countdown_panel = PanelContainer.new()
	_countdown_panel.name = "HideTimerPanel"
	_countdown_panel.anchor_left = 0.5
	_countdown_panel.anchor_right = 0.5
	_countdown_panel.anchor_top = 0.0
	_countdown_panel.anchor_bottom = 0.0
	_countdown_panel.offset_left = -260.0
	_countdown_panel.offset_right = 260.0
	_countdown_panel.offset_top = 18.0
	_countdown_panel.offset_bottom = 86.0
	_countdown_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_countdown_panel.visible = false

	var timer_style := StyleBoxFlat.new()
	timer_style.bg_color = Color(0.05, 0.0, 0.0, 0.82)
	timer_style.border_color = Color(0.85, 0.15, 0.15, 1.0)
	timer_style.set_border_width_all(2)
	timer_style.set_content_margin_all(10)
	_countdown_panel.add_theme_stylebox_override("panel", timer_style)
	add_child(_countdown_panel)

	_countdown_label = Label.new()
	_countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_countdown_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_countdown_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_countdown_label.add_theme_font_override("font", PIXELTA_FONT)
	_countdown_label.add_theme_font_size_override("font_size", 28)
	_countdown_label.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35, 1.0))
	_countdown_panel.add_child(_countdown_label)

	# Bottom-center subtitle bar (BBCode-enabled for colored note text)
	_subtitle_panel = PanelContainer.new()
	_subtitle_panel.name = "SubtitlePanel"
	_subtitle_panel.anchor_left = 0.12
	_subtitle_panel.anchor_right = 0.88
	_subtitle_panel.anchor_top = 1.0
	_subtitle_panel.anchor_bottom = 1.0
	_subtitle_panel.offset_top = -132.0
	_subtitle_panel.offset_bottom = -64.0
	_subtitle_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_subtitle_panel.visible = false

	var sub_style := StyleBoxFlat.new()
	sub_style.bg_color = Color(0.0, 0.0, 0.0, 0.78)
	sub_style.set_content_margin_all(12)
	_subtitle_panel.add_theme_stylebox_override("panel", sub_style)
	add_child(_subtitle_panel)

	_subtitle_label = RichTextLabel.new()
	_subtitle_label.bbcode_enabled = true
	_subtitle_label.fit_content = true
	_subtitle_label.scroll_active = false
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_subtitle_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_subtitle_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_subtitle_label.add_theme_font_override("normal_font", PIXELTA_FONT)
	_subtitle_label.add_theme_font_size_override("normal_font_size", 26)
	_subtitle_label.add_theme_color_override("default_color", Color.WHITE)
	_subtitle_panel.add_child(_subtitle_label)

	# Translucent very wide bottom navigation arrow
	var arrow := BottomNavArrow.new()
	arrow.name = "BottomNavArrow"
	arrow.anchor_left = 0.5
	arrow.anchor_right = 0.5
	arrow.anchor_top = 1.0
	arrow.anchor_bottom = 1.0
	arrow.offset_left = -290.0
	arrow.offset_right = 290.0
	arrow.offset_top = -54.0
	arrow.offset_bottom = -6.0
	arrow.visible = false
	arrow.pressed.connect(func() -> void: GameState.on_bottom_arrow_pressed())
	add_child(arrow)
	_bottom_arrow = arrow


func _process(_delta: float) -> void:
	if _countdown_panel.visible and GameState.is_hide_timer_active():
		var left: float = GameState.get_hide_time_left()
		var secs: int = ceili(left)
		_countdown_label.text = "HE'S COMING - HIDE IT!   %ds" % secs
		if left <= 5.0:
			var pulse: float = 0.65 + 0.35 * sin(Time.get_ticks_msec() * 0.02)
			_countdown_label.modulate = Color(1.0, pulse * 0.4, pulse * 0.4, 1.0)
		else:
			_countdown_label.modulate = Color.WHITE


func _refresh_nav_arrow() -> void:
	if _bottom_arrow:
		_bottom_arrow.visible = GameState.can_show_nav_arrow()


func _on_hide_timer_started(_total_seconds: float) -> void:
	if GameState.mode == GameState.Mode.PLAYING:
		_countdown_panel.visible = true


func _on_hide_timer_stopped() -> void:
	_countdown_panel.visible = false


func _on_mode_changed(new_mode: int) -> void:
	if new_mode != GameState.Mode.PLAYING:
		_countdown_panel.visible = false
		_subtitle_panel.visible = false
		if _subtitle_tween and _subtitle_tween.is_running():
			_subtitle_tween.kill()
	_refresh_nav_arrow()


func _on_subtitle_requested(text: String, duration: float, is_bbcode: bool = false) -> void:
	if GameState.mode != GameState.Mode.PLAYING:
		return
	if _subtitle_tween and _subtitle_tween.is_running():
		_subtitle_tween.kill()
	if is_bbcode:
		_subtitle_label.text = "[center]%s[/center]" % text
	else:
		_subtitle_label.text = "[center]%s[/center]" % text.replace("[", "[lb]")
	_subtitle_panel.modulate.a = 0.0
	_subtitle_panel.visible = true

	_subtitle_tween = create_tween()
	_subtitle_tween.tween_property(_subtitle_panel, "modulate:a", 1.0, 0.2)
	_subtitle_tween.tween_interval(duration)
	_subtitle_tween.tween_property(_subtitle_panel, "modulate:a", 0.0, 0.3)
	_subtitle_tween.tween_callback(func() -> void: _subtitle_panel.visible = false)


func show_text(text: String, duration: float = 2.0) -> void:
	_on_subtitle_requested(text, duration, false)
	await get_tree().create_timer(duration + 0.5).timeout

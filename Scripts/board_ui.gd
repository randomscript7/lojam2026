extends CanvasLayer

const PIXELTA_FONT: FontFile = preload("res://assets/fonts/Pixelta.ttf")

var _frame_root: Control
var _content_box: VBoxContainer

var _phone_backdrop: ColorRect
var _phone_top_label: Label
var _phone_sub_label: Label
var _phone_btn_row: HBoxContainer
var _phone_agree_btn: Button
var _phone_refuse_btn: Button
var _web_end_overlay: Control


func _ready() -> void:
	add_to_group("board_ui")
	layer = 20
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_build_ui()
	GameState.phone_prompt_requested.connect(show_phone_prompt)


func _build_ui() -> void:
	# Exact pixel-counted inner black screen bounds of souls-lost.png on 1152x648:
	# x = [0.2013 .. 0.8438] (center 0.5225), y = [0.3400 .. 0.7867] (center 0.5633).
	_frame_root = Control.new()
	_frame_root.name = "BoardFrame"
	_frame_root.anchor_left = 0.2013
	_frame_root.anchor_top = 0.3400
	_frame_root.anchor_right = 0.8438
	_frame_root.anchor_bottom = 0.7867
	_frame_root.offset_left = 0.0
	_frame_root.offset_top = 0.0
	_frame_root.offset_right = 0.0
	_frame_root.offset_bottom = 0.0
	_frame_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_frame_root)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame_root.add_child(margin)

	_content_box = VBoxContainer.new()
	_content_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_content_box.add_theme_constant_override("separation", 14)
	_content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(_content_box)

	_build_phone_prompt()
	_build_web_end_overlay()


func _build_phone_prompt() -> void:
	# 40% opacity overlay so the cell remains clearly visible behind the call-in prompt.
	_phone_backdrop = ColorRect.new()
	_phone_backdrop.name = "PhonePromptOverlay"
	_phone_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_phone_backdrop.color = Color(0.0, 0.0, 0.0, 0.40)
	_phone_backdrop.visible = false
	_phone_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_phone_backdrop)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_phone_backdrop.add_child(center)

	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.04, 0.04, 0.40)
	style.border_color = Color(0.85, 0.85, 0.85, 0.85)
	style.set_border_width_all(3)
	style.set_content_margin_all(36)
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size = Vector2(760, 320)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 24)
	panel.add_child(vbox)

	# Top text box (configured in StoryConfig; switches to red CALL_REFUSE_TEXT on Refuse)
	_phone_top_label = _make_label(StoryConfig.CALL_OFFER_TEXT, 34, Color.WHITE)
	_phone_top_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(_phone_top_label)

	# Subtitle text box (fixed prompt text)
	_phone_sub_label = _make_label("What will you do?", 28, Color(0.9, 0.9, 0.9, 1.0))
	_phone_sub_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(_phone_sub_label)

	_phone_btn_row = HBoxContainer.new()
	_phone_btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_phone_btn_row.add_theme_constant_override("separation", 64)
	vbox.add_child(_phone_btn_row)

	_phone_agree_btn = _make_button("Agree", 34)
	_phone_agree_btn.pressed.connect(_on_phone_agree_pressed)
	_phone_btn_row.add_child(_phone_agree_btn)

	_phone_refuse_btn = _make_button("Refuse", 34)
	_phone_refuse_btn.pressed.connect(_on_phone_refuse_pressed)
	_phone_btn_row.add_child(_phone_refuse_btn)


func _reset_phone_prompt_ui() -> void:
	_phone_top_label.text = StoryConfig.CALL_OFFER_TEXT
	_phone_top_label.add_theme_color_override("font_color", Color.WHITE)
	_phone_top_label.add_theme_font_size_override("font_size", 34)
	_phone_sub_label.visible = true
	_phone_btn_row.visible = true
	_phone_agree_btn.disabled = false
	_phone_refuse_btn.disabled = false


func _on_phone_agree_pressed() -> void:
	_phone_agree_btn.disabled = true
	_phone_refuse_btn.disabled = true
	hide_phone_prompt()
	GameState.resolve_phone_prompt("call")


func _on_phone_refuse_pressed() -> void:
	_phone_agree_btn.disabled = true
	_phone_refuse_btn.disabled = true
	_phone_sub_label.visible = false
	_phone_btn_row.visible = false
	_phone_top_label.text = StoryConfig.CALL_REFUSE_TEXT
	_phone_top_label.add_theme_color_override("font_color", Color(1.0, 0.22, 0.22, 1.0))
	_phone_top_label.add_theme_font_size_override("font_size", 46)
	await get_tree().create_timer(1.5).timeout
	if _phone_backdrop.visible:
		hide_phone_prompt()
		GameState.resolve_phone_prompt("deny")


func _build_web_end_overlay() -> void:
	_web_end_overlay = Control.new()
	_web_end_overlay.name = "WebEndOverlay"
	_web_end_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_web_end_overlay.visible = false
	_web_end_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_web_end_overlay)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.0, 0.0, 0.0, 1.0)
	_web_end_overlay.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_web_end_overlay.add_child(center)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 24)
	center.add_child(vbox)

	vbox.add_child(_make_label("Thank you for playing.", 36, Color(0.75, 0.75, 0.75, 1.0)))
	var back_btn := _make_button("Return to Menu", 28)
	back_btn.pressed.connect(func() -> void:
		_web_end_overlay.visible = false
		var fade := get_tree().get_first_node_in_group("fade")
		if fade:
			await fade.fade_in(0.4)
		GameState.return_to_main_menu()
	)
	vbox.add_child(back_btn)


func _clear_content() -> void:
	for child in _content_box.get_children():
		child.queue_free()


func _make_label(text: String, font_size: int, color: Color = Color.WHITE) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_override("font", PIXELTA_FONT)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	return lbl


func _add_giant_toll(value: int, color: Color = Color.WHITE) -> Label:
	# CenterContainer keeps the Label's size tight to the glyph bounds; scaling
	# symmetrically around its center pivot keeps the wide number dead-center
	# without FontVariation's rightward advance offset.
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var lbl := Label.new()
	lbl.text = str(value)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", PIXELTA_FONT)
	lbl.add_theme_font_size_override("font_size", 211)
	lbl.add_theme_color_override("font_color", color)
	lbl.scale = Vector2(1.70, 1.0)
	lbl.resized.connect(func() -> void:
		lbl.pivot_offset = lbl.size * 0.5
	)

	center.add_child(lbl)
	_content_box.add_child(center)
	lbl.set_deferred("pivot_offset", lbl.get_combined_minimum_size() * 0.5)
	return lbl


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

	var normal_style := StyleBoxEmpty.new()
	normal_style.set_content_margin_all(8)
	btn.add_theme_stylebox_override("normal", normal_style)
	btn.add_theme_stylebox_override("hover", normal_style)
	btn.add_theme_stylebox_override("pressed", normal_style)
	btn.add_theme_stylebox_override("focus", normal_style)
	return btn


func hide_board() -> void:
	_frame_root.visible = false
	_clear_content()


func show_phone_prompt() -> void:
	_reset_phone_prompt_ui()
	_phone_backdrop.visible = true


func hide_phone_prompt() -> void:
	_phone_backdrop.visible = false


func show_web_end_screen() -> void:
	_frame_root.visible = false
	_web_end_overlay.visible = true


func show_main_menu() -> void:
	_web_end_overlay.visible = false
	_phone_backdrop.visible = false
	_clear_content()
	_frame_root.visible = true
	_content_box.modulate = Color(1.0, 1.0, 1.0, 1.0)

	var play_btn := _make_button("Play Game", 48)
	play_btn.pressed.connect(func() -> void:
		play_btn.disabled = true
		GameState.start_game_from_menu()
	)
	_content_box.add_child(play_btn)

	var quit_btn := _make_button("Quit", 40)
	quit_btn.pressed.connect(_on_quit_pressed)
	_content_box.add_child(quit_btn)


func _on_quit_pressed() -> void:
	if OS.has_feature("web"):
		show_web_end_screen()
	else:
		get_tree().quit()


func play_menu_to_toll_intro(start_toll: int) -> void:
	_frame_root.visible = true
	var fade_out_tween := create_tween()
	fade_out_tween.tween_property(_content_box, "modulate:a", 0.0, 0.45)
	await fade_out_tween.finished

	_clear_content()
	_add_giant_toll(start_toll, Color.WHITE)

	var fade_in_tween := create_tween()
	fade_in_tween.tween_property(_content_box, "modulate:a", 1.0, 0.5)
	await fade_in_tween.finished

	await get_tree().create_timer(1.25).timeout

	var out_tween := create_tween()
	out_tween.tween_property(_content_box, "modulate:a", 0.0, 0.35)
	await out_tween.finished


func play_victim_card(victim_name: String, victim_date: String) -> void:
	_clear_content()
	_frame_root.visible = true
	_content_box.modulate = Color(1.0, 1.0, 1.0, 0.0)

	var name_lbl := _make_label(victim_name, 52, Color.WHITE)
	var date_lbl := _make_label(victim_date, 32, Color(0.8, 0.8, 0.8, 1.0))
	_content_box.add_child(name_lbl)
	_content_box.add_child(date_lbl)

	var in_tween := create_tween()
	in_tween.tween_property(_content_box, "modulate:a", 1.0, 0.5)
	await in_tween.finished

	# Longer readable hold on the victim's name and date before switching to the cell.
	await get_tree().create_timer(3.0).timeout

	var out_tween := create_tween()
	out_tween.tween_property(_content_box, "modulate:a", 0.0, 0.4)
	await out_tween.finished


func play_death_outcome(message: String, old_toll: int, new_toll: int) -> void:
	# Step 1: Words appear centered on the Souls Lost board
	_clear_content()
	_frame_root.visible = true
	_content_box.modulate = Color(1.0, 1.0, 1.0, 0.0)

	var msg_lbl := _make_label(message, 48, Color.WHITE)
	_content_box.add_child(msg_lbl)

	var in_tween := create_tween()
	in_tween.tween_property(_content_box, "modulate:a", 1.0, 0.45)
	await in_tween.finished

	await get_tree().create_timer(1.3).timeout

	var words_out := create_tween()
	words_out.tween_property(_content_box, "modulate:a", 0.0, 0.3)
	await words_out.finished

	# Step 2: Words are REPLACED by the centered wide death toll number incrementing
	_clear_content()
	var toll_lbl := _add_giant_toll(old_toll, Color.WHITE)

	var toll_in := create_tween()
	toll_in.tween_property(_content_box, "modulate:a", 1.0, 0.35)
	await toll_in.finished

	await get_tree().create_timer(0.6).timeout

	toll_lbl.text = str(new_toll)
	toll_lbl.set_deferred("pivot_offset", toll_lbl.get_combined_minimum_size() * 0.5)
	var flash := create_tween()
	flash.tween_property(toll_lbl, "modulate", Color(1.0, 0.35, 0.35, 1.0), 0.12)
	flash.tween_property(toll_lbl, "modulate", Color.WHITE, 0.35)
	await flash.finished

	await get_tree().create_timer(1.2).timeout

	var out_tween := create_tween()
	out_tween.tween_property(_content_box, "modulate:a", 0.0, 0.35)
	await out_tween.finished


func play_call_outcome(headline: String, old_toll: int, new_toll: int) -> void:
	# Step 1: Newspaper headline appears centered on the Souls Lost board
	_clear_content()
	_frame_root.visible = true
	_content_box.modulate = Color(1.0, 1.0, 1.0, 0.0)

	var paper_header := _make_label("- DAILY CHRONICLE -", 24, Color(0.75, 0.75, 0.75, 1.0))
	paper_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var headline_lbl := _make_label(headline, 36, Color.WHITE)
	headline_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	headline_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	headline_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	headline_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	headline_lbl.clip_text = false
	_content_box.add_child(paper_header)
	_content_box.add_child(headline_lbl)

	var in_tween := create_tween()
	in_tween.tween_property(_content_box, "modulate:a", 1.0, 0.45)
	await in_tween.finished

	await get_tree().create_timer(2.3).timeout

	var mid_out := create_tween()
	mid_out.tween_property(_content_box, "modulate:a", 0.0, 0.3)
	await mid_out.finished

	# Step 2: Headline is REPLACED by the centered wide death toll counting up
	_clear_content()
	var toll_lbl := _add_giant_toll(old_toll, Color.WHITE)

	var mid_in := create_tween()
	mid_in.tween_property(_content_box, "modulate:a", 1.0, 0.35)
	await mid_in.finished

	await get_tree().create_timer(0.45).timeout

	var steps: int = maxi(1, new_toll - old_toll)
	var step_delay: float = clampf(1.2 / float(steps), 0.04, 0.18)
	for current in range(old_toll + 1, new_toll + 1):
		toll_lbl.text = str(current)
		toll_lbl.set_deferred("pivot_offset", toll_lbl.get_combined_minimum_size() * 0.5)
		toll_lbl.modulate = Color(1.0, 0.35, 0.35, 1.0)
		await get_tree().create_timer(step_delay).timeout

	var flash := create_tween()
	flash.tween_property(toll_lbl, "modulate", Color(1.0, 0.35, 0.35, 1.0), 0.12)
	flash.tween_property(toll_lbl, "modulate", Color.WHITE, 0.35)
	await flash.finished

	await get_tree().create_timer(1.2).timeout

	var out_tween := create_tween()
	out_tween.tween_property(_content_box, "modulate:a", 0.0, 0.35)
	await out_tween.finished


func play_victory_sequence(final_toll: int) -> void:
	# Step 1: "It's over" appears centered on the Souls Lost board
	_clear_content()
	_frame_root.visible = true
	_content_box.modulate = Color(1.0, 1.0, 1.0, 0.0)

	var msg_lbl := _make_label("It's over", 56, Color.WHITE)
	_content_box.add_child(msg_lbl)

	var in_tween := create_tween()
	in_tween.tween_property(_content_box, "modulate:a", 1.0, 0.65)
	await in_tween.finished

	await get_tree().create_timer(1.4).timeout

	var words_out := create_tween()
	words_out.tween_property(_content_box, "modulate:a", 0.0, 0.35)
	await words_out.finished

	# Step 2: REPLACED by the centered wide death toll, which flickers and grays out
	_clear_content()
	var toll_lbl := _add_giant_toll(final_toll, Color.WHITE)

	var toll_in := create_tween()
	toll_in.tween_property(_content_box, "modulate:a", 1.0, 0.45)
	await toll_in.finished

	await get_tree().create_timer(0.8).timeout

	var flicker_alphas: Array[float] = [0.15, 1.0, 0.05, 0.9, 0.2, 1.0, 0.1, 0.85, 0.25, 1.0]
	for alpha in flicker_alphas:
		toll_lbl.modulate.a = alpha
		await get_tree().create_timer(0.11).timeout

	var gray_tween := create_tween()
	gray_tween.tween_method(
		func(c: Color) -> void:
			toll_lbl.add_theme_color_override("font_color", c),
		Color.WHITE,
		Color(0.38, 0.38, 0.38, 1.0),
		1.25
	)
	await gray_tween.finished

	await get_tree().create_timer(1.4).timeout

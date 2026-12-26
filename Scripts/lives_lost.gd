extends Node

const PIXELTA_FONT: FontFile = preload("res://assets/fonts/Pixelta.ttf")

@onready var score_label: Label = $Score_label


func _ready() -> void:
	# Match BoardUI's giant wide death toll styling when inspecting the plaque during gameplay.
	var wide_font := FontVariation.new()
	wide_font.base_font = PIXELTA_FONT
	wide_font.variation_transform = Transform2D(Vector2(1.75, 0.0), Vector2(0.0, 1.0), Vector2.ZERO)
	score_label.add_theme_font_override("font", wide_font)
	score_label.add_theme_font_size_override("font_size", 160)
	score_label.add_theme_color_override("font_color", Color.WHITE)

	GameState.lives_lost_changed.connect(_on_lives_lost_changed)
	GameState.board_active_changed.connect(_on_board_active_changed)
	_on_lives_lost_changed(GameState.lives_lost)
	_on_board_active_changed(GameState.mode != GameState.Mode.PLAYING)


func _on_lives_lost_changed(new_count: int) -> void:
	score_label.text = str(new_count)


func _on_board_active_changed(active: bool) -> void:
	# Hide the world-space plaque label whenever BoardUI is controlling the frame.
	score_label.visible = not active

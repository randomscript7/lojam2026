extends Node

const PIXELTA_FONT: FontFile = preload("res://assets/fonts/Pixelta.ttf")

@onready var score_label: Label = $Score_label


func _ready() -> void:
	# Match BoardUI's centered, wide death toll styling without FontVariation advance offset.
	# Camera2D zoom is (1.8, 1.4), so X is already 1.8/1.4 = 1.2857x wider than Y.
	# Scaling score_label X by 1.32 gives the same 1.70x visual aspect ratio as BoardUI.
	score_label.add_theme_font_override("font", PIXELTA_FONT)
	score_label.add_theme_font_size_override("font_size", 151)
	score_label.add_theme_color_override("font_color", Color.WHITE)
	score_label.scale = Vector2(1.32, 1.0)
	score_label.pivot_offset = score_label.size * 0.5
	score_label.resized.connect(func() -> void:
		score_label.pivot_offset = score_label.size * 0.5
	)

	GameState.lives_lost_changed.connect(_on_lives_lost_changed)
	GameState.board_active_changed.connect(_on_board_active_changed)
	_on_lives_lost_changed(GameState.lives_lost)
	_on_board_active_changed(GameState.mode != GameState.Mode.PLAYING)


func _on_lives_lost_changed(new_count: int) -> void:
	score_label.text = str(new_count)
	score_label.pivot_offset = score_label.size * 0.5


func _on_board_active_changed(active: bool) -> void:
	# Hide the world-space plaque label whenever BoardUI is controlling the frame.
	score_label.visible = not active

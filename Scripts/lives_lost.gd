extends Node

@onready var score_label: Label = $Score_label


func _ready() -> void:
	GameState.lives_lost_changed.connect(_on_lives_lost_changed)
	GameState.board_active_changed.connect(_on_board_active_changed)
	_on_lives_lost_changed(GameState.lives_lost)
	_on_board_active_changed(GameState.mode != GameState.Mode.PLAYING)


func _on_lives_lost_changed(new_count: int) -> void:
	score_label.text = str(new_count)


func _on_board_active_changed(active: bool) -> void:
	# Hide the world-space plaque label whenever the BoardUI overlay is controlling the frame.
	score_label.visible = not active

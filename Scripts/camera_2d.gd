extends Camera2D

var moving: bool = false


func _ready() -> void:
	add_to_group("camera")


func snap_to(target: Vector2) -> void:
	global_position = target
	moving = false


func go_to(target: Vector2, fade_duration: float = 0.3, force: bool = false) -> void:
	if not force and (moving or GameState.input_locked or GameState.mode != GameState.Mode.PLAYING):
		return

	while moving:
		await get_tree().process_frame

	moving = true
	var dur: float = maxf(fade_duration, 0.05)
	var fade := get_tree().get_first_node_in_group("fade")
	if fade:
		await fade.fade_out(dur)
		global_position = target
		await fade.fade_in(dur)
	else:
		global_position = target

	moving = false

extends Camera2D

const BASE_ZOOM := Vector2(1.8, 1.4)

var moving: bool = false


func _ready() -> void:
	add_to_group("camera")
	zoom = BASE_ZOOM


func snap_to(target: Vector2) -> void:
	zoom = BASE_ZOOM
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
		zoom = BASE_ZOOM
		global_position = target
		await fade.fade_in(dur)
	else:
		zoom = BASE_ZOOM
		global_position = target

	moving = false


func zoom_out_to(target: Vector2, fade_duration: float = 0.45) -> void:
	while moving:
		await get_tree().process_frame

	moving = true
	var dur: float = maxf(fade_duration, 0.1)
	var fade := get_tree().get_first_node_in_group("fade")

	# Pull back smoothly from the Souls Lost plaque while fading out, then land cleanly in the cell.
	var zoom_tween := create_tween()
	zoom_tween.set_ease(Tween.EASE_IN)
	zoom_tween.set_trans(Tween.TRANS_SINE)
	zoom_tween.tween_property(self, "zoom", Vector2(1.45, 1.13), dur)

	if fade:
		await fade.fade_out(dur)
		zoom = BASE_ZOOM
		global_position = target
		await fade.fade_in(dur * 0.85)
	else:
		await zoom_tween.finished
		zoom = BASE_ZOOM
		global_position = target

	moving = false

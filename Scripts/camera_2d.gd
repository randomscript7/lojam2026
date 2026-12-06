extends Camera2D

var moving: bool = false

func _ready() -> void:
	add_to_group("camera")

func go_to(target: Vector2, duration: float = 0.6, force: bool = false) -> void:
	if moving or (GameState.input_locked and not force) : # Ignore additional clicks if already moving
		# or in forced stop 
		return
	moving = true

	var fade = get_tree().get_first_node_in_group("fade")
	await fade.fade_out(0.3)
	global_position = target 	
	await fade.fade_in(0.3)
	
	moving = false

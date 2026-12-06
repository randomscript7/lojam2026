extends Node

signal inventory_changed
signal flag_changed(flag_name: String)

var scene_order: int = 0
var screwdriver_equipped: bool = false
var key_equipped: bool = false
var input_locked: bool = false
var lives_lost : int = 4
var phone_calls : int = 2

var inventory: Dictionary = {}  # item_id -> icon texture
var flags: Dictionary = {}      # flag_name -> bool
var selected_item: String = ""

var hide_timer: Timer

func _ready() -> void:
	hide_timer = Timer.new()
	hide_timer.one_shot = true
	hide_timer.wait_time = 5.0
	hide_timer.timeout.connect(_on_hide_timeout)
	add_child(hide_timer)

func start_hide_timer() -> void:
	hide_timer.start()

func _on_hide_timeout() -> void:
	
	input_locked = true
	_camera_to("Silouette_mark", 0) # turn around and stare at the silhouette
	await get_tree().create_timer(3.0).timeout
	_camera_to("CellMark")
	input_locked = false
	
	var screen = get_tree().get_first_node_in_group("text_screen")
	
	print(screwdriver_equipped, key_equipped, phone_calls)
	
	if (screwdriver_equipped or key_equipped) or phone_calls <= 0:
		await screen.show_text("You died for nothing.", 1.0)
		reset_scenes()
	else:
		await screen.show_text("You've done enough", 1.0)
		if scene_order == 6:
			scene_order = 7
			
	_camera_to("CellMark")

func _camera_to(group_name: String, duration: float = 0.6) -> void:
	var mark = get_tree().get_first_node_in_group(group_name)
	var cam = get_tree().get_first_node_in_group("camera")
	if mark and cam:
		await cam.go_to(mark.global_position, duration, true)

func reset_scenes() -> void:
	scene_order = 0
	screwdriver_equipped = false
	key_equipped = false
	phone_calls = 2

func add_item(id: String, icon: Texture2D) -> void:
	inventory[id] = icon
	inventory_changed.emit()

func remove_item(id: String) -> void:
	inventory.erase(id)
	if selected_item == id:
		selected_item = ""
	inventory_changed.emit()

func has_item(id: String) -> bool:
	return inventory.has(id)

func set_flag(flag_name: String, value: bool = true) -> void:
	flags[flag_name] = value
	flag_changed.emit(flag_name)

func get_flag(flag_name: String) -> bool:
	return flags.get(flag_name, false)

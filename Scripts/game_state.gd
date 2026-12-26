extends Node

enum ItemState {
	UNFOUND,
	HELD,
	HIDDEN,
	USED,
}

enum Mode {
	MENU,
	BOARD,
	PLAYING,
	ENDING,
}

const HIDE_DURATION: float = 20.0
const MUSIC_LOOP_BREAK: float = 5.0

signal inventory_changed
signal lives_lost_changed(new_count: int)
signal subtitle_requested(text: String, duration: float, is_bbcode: bool)
signal hide_timer_started(total_seconds: float)
signal hide_timer_stopped
signal board_active_changed(active: bool)
signal phone_prompt_requested
signal mode_changed(new_mode: int)
signal nav_state_changed

var mode: Mode = Mode.MENU
var current_view: String = "plaque"
var current_level: int = 1
var lives_lost: int = StoryConfig.STARTING_DEATH_TOLL
var victim_index: int = 0
var headline_index: int = 0

var floor_opened: bool = false
var vent_opened: bool = false
var screwdriver_state: ItemState = ItemState.UNFOUND
var key_state: ItemState = ItemState.UNFOUND

var input_locked: bool = true
var is_sequence_running: bool = false
var phone_prompt_open: bool = false
var phone_ringing: bool = false
var call_refused: bool = false

var hide_timer: Timer
var music_loop_timer: Timer
var _music_player: AudioStreamPlayer
var _ringtone_player: AudioStreamPlayer
var _wood_rip_player: AudioStreamPlayer
var _metal_screech_player: AudioStreamPlayer
var _music_active: bool = false

var _screwdriver_icon: AtlasTexture
var _key_icon: AtlasTexture


func _ready() -> void:
	# Pixelta.ttf lacks some punctuation glyphs (such as apostrophes). On Desktop,
	# OS system fallback covers them, but HTML5/Web has no OS fonts. Attach Godot's
	# built-in fallback font so every character renders cleanly on Web/itch.io too.
	var pixelta := load("res://assets/fonts/Pixelta.ttf") as FontFile
	if pixelta and ThemeDB.fallback_font and not pixelta.fallbacks.has(ThemeDB.fallback_font):
		pixelta.allow_system_fallback = false
		pixelta.fallbacks = [ThemeDB.fallback_font]

	hide_timer = Timer.new()
	hide_timer.one_shot = true
	hide_timer.wait_time = HIDE_DURATION
	hide_timer.process_mode = Node.PROCESS_MODE_PAUSABLE
	hide_timer.timeout.connect(_on_hide_timeout)
	add_child(hide_timer)

	music_loop_timer = Timer.new()
	music_loop_timer.one_shot = true
	music_loop_timer.wait_time = MUSIC_LOOP_BREAK
	music_loop_timer.process_mode = Node.PROCESS_MODE_PAUSABLE
	music_loop_timer.timeout.connect(_on_music_loop_timer_timeout)
	add_child(music_loop_timer)

	_screwdriver_icon = _make_atlas("res://assets/human-final/screwdriver-only.png", Rect2(56, 40, 16, 48))
	_key_icon = _make_atlas("res://assets/human-final/key.png", Rect2(50, 58, 28, 12))


func _make_atlas(path: String, region: Rect2) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = load(path)
	atlas.region = region
	return atlas


# --- Audio Lifecycle ---

func register_music_player(player: AudioStreamPlayer) -> void:
	if _music_player and _music_player.finished.is_connected(_on_music_finished):
		_music_player.finished.disconnect(_on_music_finished)
	_music_player = player
	if _music_player:
		_music_player.finished.connect(_on_music_finished)


func register_ringtone_player(player: AudioStreamPlayer) -> void:
	if _ringtone_player and _ringtone_player.finished.is_connected(_on_ringtone_finished):
		_ringtone_player.finished.disconnect(_on_ringtone_finished)
	_ringtone_player = player
	if _ringtone_player:
		_ringtone_player.finished.connect(_on_ringtone_finished)


func register_sfx_players(wood_rip: AudioStreamPlayer, metal_screech: AudioStreamPlayer) -> void:
	_wood_rip_player = wood_rip
	_metal_screech_player = metal_screech


func play_wood_rip() -> void:
	if _wood_rip_player:
		_wood_rip_player.play()


func play_metal_screech() -> void:
	if _metal_screech_player:
		_metal_screech_player.play()


func stop_sfx() -> void:
	if _wood_rip_player and _wood_rip_player.playing:
		_wood_rip_player.stop()
	if _metal_screech_player and _metal_screech_player.playing:
		_metal_screech_player.stop()


func start_ringtone() -> void:
	phone_ringing = true
	if _ringtone_player:
		_ringtone_player.volume_db = 0.0
		if not _ringtone_player.playing:
			_ringtone_player.play()


func stop_ringtone() -> void:
	phone_ringing = false
	if _ringtone_player and _ringtone_player.playing:
		_ringtone_player.stop()


func _on_ringtone_finished() -> void:
	# Fallback repeat in case the MP3 stream is ever reimported without loop=true.
	if phone_ringing and _ringtone_player:
		_ringtone_player.play()


func start_music() -> void:
	if _music_active:
		return
	_music_active = true
	music_loop_timer.stop()
	if _music_player:
		_music_player.volume_db = 0.0
		if not _music_player.playing:
			_music_player.play()


func stop_music() -> void:
	_music_active = false
	if music_loop_timer:
		music_loop_timer.stop()
	if _music_player and _music_player.playing:
		_music_player.stop()


func _on_music_finished() -> void:
	if _music_active:
		music_loop_timer.start(MUSIC_LOOP_BREAK)


func _on_music_loop_timer_timeout() -> void:
	if _music_active and _music_player and not _music_player.playing:
		_music_player.volume_db = 0.0
		_music_player.play()


# --- Queries ---

func is_holding_screwdriver() -> bool:
	return screwdriver_state == ItemState.HELD


func is_holding_key() -> bool:
	return key_state == ItemState.HELD


func is_hide_timer_active() -> bool:
	return hide_timer != null and not hide_timer.is_stopped()


func get_hide_time_left() -> float:
	if is_hide_timer_active():
		return hide_timer.time_left
	return 0.0


func get_carried_items() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	if screwdriver_state == ItemState.HELD:
		items.append({"id": "screwdriver", "label": "Screwdriver", "icon": _screwdriver_icon})
	if key_state == ItemState.HELD:
		items.append({"id": "key", "label": "Key", "icon": _key_icon})
	return items


func show_subtitle(text: String, duration: float = 2.4, is_bbcode: bool = false) -> void:
	subtitle_requested.emit(text, duration, is_bbcode)


func read_floor_note() -> void:
	var note_bbcode := "It reads: [color=#ff3b3b]%s[/color]" % StoryConfig.FLOOR_NOTE_TEXT
	show_subtitle(note_bbcode, 3.6, true)


func set_current_view(view_name: String) -> void:
	current_view = view_name
	nav_state_changed.emit()


func _set_input_locked(locked: bool) -> void:
	input_locked = locked
	nav_state_changed.emit()


func _set_mode(new_mode: Mode) -> void:
	mode = new_mode
	mode_changed.emit(mode)
	board_active_changed.emit(mode != Mode.PLAYING)
	nav_state_changed.emit()


func can_show_nav_arrow() -> bool:
	return mode == Mode.PLAYING and not input_locked and not phone_prompt_open


func reset_full_run(reset_death_toll: bool = false) -> void:
	stop_hide_timer()
	stop_ringtone()
	stop_sfx()
	phone_prompt_open = false
	call_refused = false
	current_level = 1
	floor_opened = false
	vent_opened = false
	screwdriver_state = ItemState.UNFOUND
	key_state = ItemState.UNFOUND
	if reset_death_toll:
		lives_lost = StoryConfig.STARTING_DEATH_TOLL
		victim_index = 0
		headline_index = 0
		lives_lost_changed.emit(lives_lost)
	inventory_changed.emit()
	nav_state_changed.emit()


func prepare_level_state(level: int) -> void:
	stop_hide_timer()
	stop_ringtone()
	phone_prompt_open = false
	call_refused = false
	current_level = clampi(level, 1, 3)
	match current_level:
		1:
			floor_opened = false
			vent_opened = false
			screwdriver_state = ItemState.UNFOUND
			key_state = ItemState.UNFOUND
		2:
			floor_opened = true
			vent_opened = false
			screwdriver_state = ItemState.HIDDEN
			key_state = ItemState.UNFOUND
		3:
			floor_opened = true
			vent_opened = true
			screwdriver_state = ItemState.USED
			key_state = ItemState.HIDDEN
	inventory_changed.emit()
	nav_state_changed.emit()


func start_hide_timer() -> void:
	hide_timer.paused = false
	hide_timer.start(HIDE_DURATION)
	hide_timer_started.emit(HIDE_DURATION)


func stop_hide_timer() -> void:
	if hide_timer:
		hide_timer.stop()
		hide_timer.paused = false
	hide_timer_stopped.emit()


func set_hide_timer_paused(paused: bool) -> void:
	if hide_timer and not hide_timer.is_stopped():
		hide_timer.paused = paused


# --- Menu & Round Flow ---

func initialize_at_menu() -> void:
	stop_music()
	stop_ringtone()
	is_sequence_running = false
	_set_input_locked(true)
	reset_full_run(true)
	set_current_view("plaque")
	_set_mode(Mode.MENU)
	_camera_snap("PlaqueMark")
	var board := _get_board()
	if board:
		board.show_main_menu()


func start_game_from_menu() -> void:
	if is_sequence_running:
		return
	stop_music()
	stop_ringtone()
	is_sequence_running = true
	_set_input_locked(true)
	reset_full_run(true)
	_set_mode(Mode.BOARD)

	var board := _get_board()
	if board:
		await board.play_menu_to_toll_intro(lives_lost)

	is_sequence_running = false
	await _run_round_intro()


func return_to_main_menu() -> void:
	get_tree().paused = false
	stop_music()
	stop_ringtone()
	stop_hide_timer()
	is_sequence_running = true
	_set_input_locked(true)
	phone_prompt_open = false
	var board := _get_board()
	if board:
		board.hide_phone_prompt()
	_set_mode(Mode.MENU)
	reset_full_run(true)
	await _camera_to("PlaqueMark", 0.35, true)
	set_current_view("plaque")
	if board:
		board.show_main_menu()
	is_sequence_running = false


func _run_round_intro() -> void:
	if is_sequence_running:
		return
	is_sequence_running = true
	_set_input_locked(true)
	_set_mode(Mode.BOARD)
	prepare_level_state(current_level)

	var victim := StoryConfig.get_victim(victim_index)
	var board := _get_board()
	if board:
		await board.play_victim_card(
			victim.get("name", "Unknown"),
			victim.get("date", "Unknown Date")
		)
		board.hide_board()

	# Longer beat before zooming out from the Souls Lost plaque into the cell.
	await get_tree().create_timer(0.6).timeout
	await _camera_zoom_out_to("CellMark", 0.45)
	set_current_view("cell")
	_set_mode(Mode.PLAYING)
	_set_input_locked(false)
	is_sequence_running = false

	# Start ringing the cell phone until the player clicks it to answer.
	start_ringtone()
	show_subtitle("The phone is ringing...", 3.0)


# --- Navigation Helper ---

func navigate_to_view(view_name: String, target_pos: Vector2, duration: float = 0.25) -> void:
	if input_locked or mode != Mode.PLAYING or phone_prompt_open:
		return
	set_current_view(view_name)
	get_tree().call_group("camera", "go_to", target_pos, duration)


func on_bottom_arrow_pressed() -> void:
	if not can_show_nav_arrow():
		return
	if current_view == "cell":
		if phone_ringing:
			show_subtitle("The phone is ringing... I should answer it.", 2.2)
			return
		var door_mark := get_tree().get_first_node_in_group("DoorWayMark") as Node2D
		if door_mark:
			navigate_to_view("doorway", door_mark.global_position, 0.25)
	else:
		var cell_mark := get_tree().get_first_node_in_group("CellMark") as Node2D
		if cell_mark:
			navigate_to_view("cell", cell_mark.global_position, 0.25)


# --- Gameplay Actions ---

func trigger_floor_break() -> void:
	if floor_opened or current_level != 1:
		return
	floor_opened = true
	play_wood_rip()
	start_hide_timer()


func pickup_screwdriver() -> void:
	if screwdriver_state != ItemState.UNFOUND:
		return
	screwdriver_state = ItemState.HELD
	inventory_changed.emit()
	show_subtitle("Took the screwdriver. Hide it before he arrives!", 2.5)


func trigger_vent_open() -> void:
	if vent_opened or current_level != 2 or screwdriver_state != ItemState.HELD:
		return
	vent_opened = true
	screwdriver_state = ItemState.USED
	inventory_changed.emit()
	play_metal_screech()
	start_hide_timer()
	show_subtitle("... Today is tuesday.", 2.6)


func pickup_key() -> void:
	if key_state != ItemState.UNFOUND:
		return
	key_state = ItemState.HELD
	inventory_changed.emit()
	show_subtitle("Took the key. Hide it before he arrives!", 2.5)


func interact_with_bed() -> void:
	if input_locked or mode != Mode.PLAYING or is_sequence_running or phone_prompt_open:
		return
	if phone_ringing:
		show_subtitle("The phone is ringing... I should answer it.", 2.2)
		return

	match current_level:
		1:
			if screwdriver_state == ItemState.HELD:
				screwdriver_state = ItemState.HIDDEN
				inventory_changed.emit()
				trigger_step_succeeded("screwdriver")
			else:
				show_subtitle("An old mattress. I could hide something underneath.", 2.2)
		2:
			if screwdriver_state == ItemState.HIDDEN:
				screwdriver_state = ItemState.HELD
				inventory_changed.emit()
				show_subtitle("Found a screwdriver hidden in the mattress.", 2.5)
			elif key_state == ItemState.HELD:
				key_state = ItemState.HIDDEN
				inventory_changed.emit()
				trigger_step_succeeded("key")
			elif screwdriver_state == ItemState.HELD:
				show_subtitle("I should use this screwdriver on the vent.", 2.2)
			else:
				show_subtitle("Nothing hidden here right now.", 2.0)
		3:
			if key_state == ItemState.HIDDEN:
				key_state = ItemState.HELD
				inventory_changed.emit()
				show_subtitle("Found a key hidden in the mattress.", 2.5)
			elif key_state == ItemState.HELD:
				show_subtitle("I have the key. I can unlock the door.", 2.2)
			else:
				show_subtitle("Nothing left in the mattress.", 2.0)


func request_phone_prompt() -> void:
	if input_locked or mode != Mode.PLAYING or is_sequence_running or phone_prompt_open:
		return
	if call_refused:
		show_subtitle("The line's dead.", 2.2)
		return
	stop_ringtone()
	phone_prompt_open = true
	set_hide_timer_paused(true)
	nav_state_changed.emit()
	phone_prompt_requested.emit()


func resolve_phone_prompt(choice: String) -> void:
	phone_prompt_open = false
	nav_state_changed.emit()
	if choice == "call":
		trigger_call_in(true)
	else:
		call_refused = true
		set_hide_timer_paused(false)
		# Music starts once the player refuses the call and enters gameplay.
		start_music()


# --- Round Outcomes ---

func trigger_step_succeeded(hidden_item_name: String) -> void:
	if is_sequence_running:
		return
	is_sequence_running = true
	stop_hide_timer()
	stop_ringtone()
	phone_prompt_open = false
	_set_input_locked(true)

	var board := _get_board()
	if board:
		board.hide_phone_prompt()

	# Briefly show "I've hidden the {x}." before the silhouette appears.
	show_subtitle("I've hidden the %s." % hidden_item_name, 1.4)
	await get_tree().create_timer(1.7).timeout

	stop_music()
	_set_mode(Mode.BOARD)
	await _play_silhouette_flash()
	await _camera_to("PlaqueMark", 0.3, true)
	set_current_view("plaque")

	var old_toll: int = lives_lost
	lives_lost += 1
	lives_lost_changed.emit(lives_lost)

	if board:
		await board.play_death_outcome("You've done enough.", old_toll, lives_lost)

	current_level = mini(current_level + 1, 3)
	victim_index += 1
	is_sequence_running = false
	await _run_round_intro()


func _on_hide_timeout() -> void:
	if is_sequence_running or mode != Mode.PLAYING:
		return
	is_sequence_running = true
	stop_music()
	stop_ringtone()
	stop_hide_timer()
	phone_prompt_open = false
	_set_input_locked(true)
	_set_mode(Mode.BOARD)

	var board := _get_board()
	if board:
		board.hide_phone_prompt()

	await _play_silhouette_flash()
	await _camera_to("PlaqueMark", 0.3, true)
	set_current_view("plaque")

	var old_toll: int = lives_lost
	lives_lost += 1
	lives_lost_changed.emit(lives_lost)

	if board:
		await board.play_death_outcome("But it wasn't enough.", old_toll, lives_lost)

	# Failing to hide resets progress back to Level 1 while keeping the death toll.
	current_level = 1
	victim_index += 1
	is_sequence_running = false
	await _run_round_intro()


func trigger_call_in(from_cell: bool = true) -> void:
	if is_sequence_running:
		return
	is_sequence_running = true
	stop_music()
	stop_ringtone()
	stop_hide_timer()
	phone_prompt_open = false
	_set_input_locked(true)
	_set_mode(Mode.BOARD)

	var board := _get_board()
	if board:
		board.hide_phone_prompt()

	if from_cell:
		await _camera_to("PlaqueMark", 0.3, true)
		set_current_view("plaque")

	var entry := StoryConfig.get_headline(headline_index)
	headline_index += 1
	var headline_text: String = str(entry.get("headline", "TEN FOUND DEAD -- POLICE BAFFLED"))
	var deaths: int = int(entry.get("deaths", 10))

	var old_toll: int = lives_lost
	lives_lost += deaths
	lives_lost_changed.emit(lives_lost)

	if board:
		await board.play_call_outcome(headline_text, old_toll, lives_lost)

	# Calling in restarts the current level with a new victim while keeping the death toll.
	victim_index += 1
	is_sequence_running = false
	await _run_round_intro()


func trigger_victory() -> void:
	if is_sequence_running:
		return
	is_sequence_running = true
	stop_hide_timer()
	stop_ringtone()
	phone_prompt_open = false
	_set_input_locked(true)
	_set_mode(Mode.ENDING)

	var board := _get_board()
	if board:
		board.hide_phone_prompt()

	await _camera_to("PlaqueMark", 0.4, true)
	set_current_view("plaque")

	if board:
		await board.play_victory_sequence(lives_lost)

	# Fade music down gently alongside final fade to black.
	_music_active = false
	music_loop_timer.stop()
	if _music_player and _music_player.playing:
		var music_tween := create_tween()
		music_tween.tween_property(_music_player, "volume_db", -40.0, 1.5)

	var fade := get_tree().get_first_node_in_group("fade")
	if fade:
		await fade.fade_out(1.5)

	stop_music()
	if OS.has_feature("web"):
		if board:
			board.show_web_end_screen()
	else:
		get_tree().quit()


# --- Camera & Scene Helpers ---

func _play_silhouette_flash() -> void:
	await _camera_to("Silouette_mark", 0.15, true)
	set_current_view("silhouette")
	await get_tree().create_timer(2.0).timeout


func _camera_snap(group_name: String) -> void:
	var mark := get_tree().get_first_node_in_group(group_name) as Node2D
	var cam := get_tree().get_first_node_in_group("camera")
	if mark and cam:
		cam.snap_to(mark.global_position)


func _camera_to(group_name: String, fade_duration: float = 0.3, force: bool = false) -> void:
	var mark := get_tree().get_first_node_in_group(group_name) as Node2D
	var cam := get_tree().get_first_node_in_group("camera")
	if mark and cam:
		await cam.go_to(mark.global_position, fade_duration, force)


func _camera_zoom_out_to(group_name: String, fade_duration: float = 0.4) -> void:
	var mark := get_tree().get_first_node_in_group(group_name) as Node2D
	var cam := get_tree().get_first_node_in_group("camera")
	if mark and cam:
		await cam.zoom_out_to(mark.global_position, fade_duration)


func _get_board() -> Node:
	return get_tree().get_first_node_in_group("board_ui")

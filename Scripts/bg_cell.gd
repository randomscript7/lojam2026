extends Area2D

@export var duration := 0.25

@onready var bed_collision: CollisionShape2D = $Bed_collision
@onready var door_collision: CollisionShape2D = $Door_collision
@onready var vent_collision: CollisionShape2D = $Vent_collision
@onready var floor_collision: CollisionShape2D = $Floor_collision
@onready var plaque_collision: CollisionShape2D = $Plaque_collision
@onready var phone_collision: CollisionShape2D = $Phone_collision

@onready var floor_mark: Marker2D = %FloorMark
@onready var open_floor_marker: Marker2D = %OpenFloor_Marker
@onready var open_floor_screw_less_mark: Marker2D = %OpenFloorScrewLessMark

@onready var plaque_mark: Marker2D = %PlaqueMark

@onready var vent_mark: Marker2D = %VentMark
@onready var open_vent_mark: Marker2D = %Open_vent_Mark
@onready var open_vent_keyless_mark: Marker2D = %OpenVentKeylessMark

@onready var door_way_mark: Marker2D = %DoorWayMark


func _ready() -> void:
	input_pickable = true
	input_event.connect(_on_input_event)


func _on_input_event(_viewport, event: InputEvent, shape_idx: int) -> void:
	if GameState.input_locked or GameState.mode != GameState.Mode.PLAYING or GameState.phone_prompt_open:
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return

	var owner_id: int = shape_find_owner(shape_idx)
	var clicked: Node = shape_owner_get_owner(owner_id)

	match clicked:
		phone_collision:
			GameState.request_phone_prompt()

		plaque_collision:
			GameState.navigate_to_view("plaque", plaque_mark.global_position, duration)

		floor_collision:
			if GameState.phone_ringing:
				GameState.show_subtitle("The phone is ringing... I should answer it.", 2.2)
				return
			if GameState.current_level >= 2:
				GameState.show_subtitle("It's of no use to me.", 2.2)
				return
			if not GameState.floor_opened:
				GameState.navigate_to_view("floor", floor_mark.global_position, duration)
			elif GameState.screwdriver_state == GameState.ItemState.UNFOUND:
				GameState.navigate_to_view("floor", open_floor_marker.global_position, duration)
			else:
				GameState.navigate_to_view("floor", open_floor_screw_less_mark.global_position, duration)

		vent_collision:
			if GameState.phone_ringing:
				GameState.show_subtitle("The phone is ringing... I should answer it.", 2.2)
				return
			if GameState.current_level >= 3:
				GameState.show_subtitle("It's of no use to me.", 2.2)
				return
			if not GameState.vent_opened:
				GameState.navigate_to_view("vent", vent_mark.global_position, duration)
			elif GameState.key_state == GameState.ItemState.UNFOUND:
				GameState.navigate_to_view("vent", open_vent_mark.global_position, duration)
			else:
				GameState.navigate_to_view("vent", open_vent_keyless_mark.global_position, duration)

		door_collision:
			if GameState.phone_ringing:
				GameState.show_subtitle("The phone is ringing... I should answer it.", 2.2)
				return
			GameState.navigate_to_view("doorway", door_way_mark.global_position, duration)

		bed_collision:
			GameState.interact_with_bed()

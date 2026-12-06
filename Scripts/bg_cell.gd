extends Area2D

@export var duration := 0.0

@onready var cell_mark: Marker2D = $CellMark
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
	input_pickable = true #tells area2d to react to the mouse on collision blocks
	input_event.connect(_on_input_event) 
# input_event says whenever the mouse does something run on_input_event

func _on_input_event(_viewport, event: InputEvent, shape_idx: int) -> void:
	# filters the input from any mouse activity to only the left click	
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
		
	var owner_id: int = shape_find_owner(shape_idx)
	var clicked: Node = shape_owner_get_owner(owner_id)
	
	
	match clicked :
		vent_collision:
			if GameState.scene_order < 4 :
				_move_camera(vent_mark)
			elif GameState.scene_order == 5 :
				_move_camera(open_vent_mark)
			elif GameState.scene_order >= 6 :
				_move_camera(open_vent_keyless_mark)
				
		plaque_collision :
			_move_camera(plaque_mark)
			
		floor_collision :
			if GameState.scene_order == 0 :
				_move_camera(floor_mark)
			elif GameState.scene_order == 1 :
				_move_camera(open_floor_marker)
			elif GameState.scene_order >= 2 :
				_move_camera(open_floor_screw_less_mark)
				
		door_collision :
			_move_camera(door_way_mark)
		phone_collision : 
			GameState.phone_calls -= 1
			if GameState.phone_calls <= 0 :
				GameState._on_hide_timeout()
				return
			var screen = get_tree().get_first_node_in_group("text_scene")
			if screen :
				await screen.show_text("Are you sure.", 1.0)
			
			pass
			
			
		bed_collision :
			print("collided")
			print(GameState.scene_order)
			
			if GameState.scene_order == 3 and GameState.screwdriver_equipped == false :
				var screen = get_tree().get_first_node_in_group("text_scene")
				if screen:
					await screen.show_text("A Screwdriver?.", 1.0)
				GameState.screwdriver_equipped = true
				
			elif GameState.scene_order == 3 and GameState.screwdriver_equipped == true :
				GameState.screwdriver_equipped = false
				print("hid the screwdriver")
				
			if GameState.scene_order >= 6 and GameState.key_equipped == false :
				var screen = get_tree().get_first_node_in_group("text_scene")
				if screen:
					await screen.show_text("A key!.", 1.0)
				GameState.key_equipped = true
				
			elif GameState.key_equipped == true :
				GameState.key_equipped = false
				print("You hid the key")
			

func _move_camera(mark: Marker2D) -> void:
	get_tree().call_group("camera", "go_to", mark.global_position, duration)
	#go to the tree go to camera in camera call go_to with the above paramaters

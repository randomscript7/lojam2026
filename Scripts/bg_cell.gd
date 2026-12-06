extends Area2D

@export var duration := 0.0

@onready var cell_mark: Marker2D = $CellMark
#@onready var bed_collision: CollisionShape2D = $Bed_collision
@onready var door_collision: CollisionShape2D = $Door_collision
@onready var vent_collision: CollisionShape2D = $Vent_collision
@onready var floor_collision: CollisionShape2D = $Floor_collision
@onready var plaque_collision: CollisionShape2D = $Plaque_collision
@onready var phone_collision: CollisionShape2D = $Phone_collision


@onready var floor_mark: Marker2D = %FloorMark
@onready var plaque_mark: Marker2D = %PlaqueMark
@onready var vent_mark: Marker2D = %VentMark
#@onready var bed_mark: Marker2D = $BedMark
@onready var door_way_mark: Marker2D = %DoorWayMark
@onready var desk_mark: Marker2D = %Desk_Mark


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
	
	#if clicked == bed_collision :
	#	_move_camera(bed_mark)
	if clicked == vent_collision:
		_move_camera(vent_mark)
	elif clicked == phone_collision : 
		_move_camera(desk_mark)
	elif clicked == plaque_collision :
		_move_camera(plaque_mark)
	elif clicked == floor_collision :
		_move_camera(floor_mark)
	elif clicked == door_collision :
		_move_camera(door_way_mark)

func _move_camera(mark: Marker2D) -> void:
	get_tree().call_group("camera", "go_to", mark.global_position, duration)
	#go to the tree go to camera in camera call go_to with the above paramaters
	

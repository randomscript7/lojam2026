extends Node

signal inventory_changed
signal flag_changed(flag_name: String)

var inventory: Dictionary = {}  # item_id -> icon texture
var flags: Dictionary = {}      # flag_name -> bool
var selected_item: String = ""

func add_item(id: String, icon: Texture2D) -> void :
	print("add_item called: ", id, " icon: ", icon)
	print("add_item called with id: '", id, "'")
	print_stack()
	
	inventory[id] = icon
	inventory_changed.emit()

func remove_item(id: String) -> void :
	inventory.erase(id)
	if selected_item == id:
		selected_item = ""
	inventory_changed.emit()

func has_item(id: String) -> bool :
	return inventory.has(id)

func set_flag(flag_name: String, value: bool = true) -> void:
	flags[flag_name] = value
	flag_changed.emit(flag_name)

func get_flag(flag_name: String) -> bool :
	return flags.get(flag_name, false)
	

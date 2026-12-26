extends Node

@onready var music: AudioStreamPlayer = $Invisible_assets/Music


func _ready() -> void:
	if music:
		music.add_to_group("music")
		if not OS.has_feature("web") and not music.playing:
			music.play()
	GameState.initialize_at_menu.call_deferred()

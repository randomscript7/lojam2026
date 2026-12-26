extends Node

@onready var music: AudioStreamPlayer = $Invisible_assets/Music


func _ready() -> void:
	if music:
		music.add_to_group("music")
		music.stop()
		GameState.register_music_player(music)
	GameState.initialize_at_menu.call_deferred()

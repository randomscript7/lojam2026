extends Node

@onready var music: AudioStreamPlayer = $Invisible_assets/Music
@onready var ringtone: AudioStreamPlayer = $Invisible_assets/Ringtone


func _ready() -> void:
	if music:
		music.add_to_group("music")
		music.stop()
		GameState.register_music_player(music)
	if ringtone:
		ringtone.add_to_group("ringtone")
		ringtone.stop()
		GameState.register_ringtone_player(ringtone)
	GameState.initialize_at_menu.call_deferred()

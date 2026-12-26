extends Node

@onready var music: AudioStreamPlayer = $Invisible_assets/Music
@onready var ringtone: AudioStreamPlayer = $Invisible_assets/Ringtone
@onready var wood_rip_sfx: AudioStreamPlayer = $Invisible_assets/WoodRipSfx
@onready var metal_screech_sfx: AudioStreamPlayer = $Invisible_assets/MetalScreechSfx


func _ready() -> void:
	if music:
		music.add_to_group("music")
		music.stop()
		GameState.register_music_player(music)
	if ringtone:
		ringtone.add_to_group("ringtone")
		ringtone.stop()
		GameState.register_ringtone_player(ringtone)
	GameState.register_sfx_players(wood_rip_sfx, metal_screech_sfx)
	GameState.initialize_at_menu.call_deferred()

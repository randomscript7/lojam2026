extends CanvasLayer

@onready var fade_rect: ColorRect = $FadeRect
var _tween: Tween


func _ready() -> void:
	add_to_group("fade")
	layer = 100
	fade_rect.color = Color(0.0, 0.0, 0.0, 1.0)
	fade_rect.modulate = Color(1.0, 1.0, 1.0, 0.0)


func fade_out(duration: float = 0.5) -> void:
	if _tween and _tween.is_running():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(fade_rect, "modulate:a", 1.0, duration)
	await _tween.finished


func fade_in(duration: float = 0.5) -> void:
	if _tween and _tween.is_running():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(fade_rect, "modulate:a", 0.0, duration)
	await _tween.finished

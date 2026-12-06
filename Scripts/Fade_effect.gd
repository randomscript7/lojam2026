extends CanvasLayer

@onready var fade_rect: ColorRect = $FadeRect

func _ready() -> void:
	add_to_group("fade")
	fade_rect.modulate.a = 0.0

func fade_out(duration: float = 0.5) -> void:
	var tween: Tween = create_tween() # Tween is a temporary helper that changes its value over time
	tween.tween_property(fade_rect, "modulate:a", 1.0, duration)
	await tween.finished

func fade_in(duration: float = 0.5) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(fade_rect, "modulate:a", 0.0, duration)
	await tween.finished

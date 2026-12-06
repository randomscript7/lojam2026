extends CanvasLayer

@onready var warning_text: Label = $Warning_text

func _ready() -> void:
	add_to_group("text_screen")
	visible = false

func show_text(text: String, duration: float = 3.0) -> void:
	warning_text.text = text
	warning_text.modulate.a = 0.0
	visible = true
	var tween: Tween = create_tween()
	tween.tween_property(warning_text, "modulate:a", 1.0, 0.8)
	tween.tween_interval(duration)
	tween.tween_property(warning_text, "modulate:a", 0.0, 0.8)
	await tween.finished
	visible = false

class_name TutorialPrompt
extends CanvasLayer
## The line of text at the bottom of the screen during the tutorial.

const DONE_COLOR := Color(0.5, 1.0, 0.55)

var _tween: Tween

@onready var _panel: Control = %Panel
@onready var _label: RichTextLabel = %Label


func _ready() -> void:
	_panel.modulate.a = 0.0


func show_text(text: String) -> void:
	_label.text = text
	_panel.modulate = Color(Color.WHITE, _panel.modulate.a)
	_fade_to(1.0)


func hide_text() -> void:
	_fade_to(0.0)


## Flashes green, then fades out.
func complete() -> void:
	_panel.modulate = DONE_COLOR
	_fade_to(0.0, 0.8)


func _fade_to(alpha: float, delay: float = 0.0) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_panel, "modulate:a", alpha, 0.25).set_delay(delay)

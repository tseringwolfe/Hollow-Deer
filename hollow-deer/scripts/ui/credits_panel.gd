class_name CreditsPanel
extends Control
## Full-screen credits. Some assets' licenses require players to be able to see
## these, so a new asset that needs attribution must be added to the scene's text.

signal closed

@onready var _back_button: Button = %BackButton


func _ready() -> void:
	hide()
	_back_button.pressed.connect(close)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()


func open() -> void:
	show()
	_back_button.grab_focus()


func close() -> void:
	hide()
	closed.emit()

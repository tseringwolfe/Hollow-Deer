extends Control

## Start plays the opening cutscene, which loads Level 1 when it ends.
const OPENING_SCENE := "res://scenes/cutscenes/opening.tscn"

@onready var _start_button: Button = %StartButton
@onready var _quit_button: Button = %QuitButton


func _ready() -> void:
	_start_button.pressed.connect(_on_start_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)
	_start_button.grab_focus()


func _on_start_pressed() -> void:
	_start_button.disabled = true
	var result := await SceneManager.change_scene(OPENING_SCENE)
	if result != OK and get_tree().current_scene == self:
		_start_button.disabled = false
		_start_button.grab_focus()


func _on_quit_pressed() -> void:
	get_tree().quit()

extends Control

const FIRST_LEVEL := "res://scenes/levels/level_1.tscn"

@onready var _start_button: Button = %StartButton
@onready var _quit_button: Button = %QuitButton


func _ready() -> void:
	_start_button.pressed.connect(_on_start_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)
	_start_button.grab_focus()


func _on_start_pressed() -> void:
	_start_button.disabled = true
	SceneManager.change_scene(FIRST_LEVEL)


func _on_quit_pressed() -> void:
	get_tree().quit()

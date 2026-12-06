extends Control

const FIRST_LEVEL := "res://scenes/levels/level_1.tscn"

@onready var _start_button: Button = %StartButton
@onready var _credits_button: Button = %CreditsButton
@onready var _credits_panel: CreditsPanel = %CreditsPanel
@onready var _quit_button: Button = %QuitButton


func _ready() -> void:
	_start_button.pressed.connect(_on_start_pressed)
	_credits_button.pressed.connect(_credits_panel.open)
	_credits_panel.closed.connect(_credits_button.grab_focus)
	_quit_button.pressed.connect(_on_quit_pressed)
	_start_button.grab_focus()


func _on_start_pressed() -> void:
	_start_button.disabled = true
	Gun.forget()
	var result := await SceneManager.change_scene(FIRST_LEVEL)
	if result != OK and get_tree().current_scene == self:
		_start_button.disabled = false
		_start_button.grab_focus()


func _on_quit_pressed() -> void:
	get_tree().quit()

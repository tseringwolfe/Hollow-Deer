extends Control

const FIRST_LEVEL := "res://scenes/levels/level_1.tscn"
const PLAYER_SCRIPT := preload("res://scripts/player.gd") #reset the player's saved HP

@onready var _start_button: Button = %StartButton
@onready var _quit_button: Button = %QuitButton


func _ready() -> void:
	_start_button.pressed.connect(_on_start_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)
	_start_button.grab_focus()


func _on_start_pressed() -> void:
	_start_button.disabled = true
	PLAYER_SCRIPT.reset_carried_health() #new game so start with full hearts
	var result := await SceneManager.change_scene(FIRST_LEVEL)
	if result != OK and get_tree().current_scene == self:
		_start_button.disabled = false
		_start_button.grab_focus()


func _on_quit_pressed() -> void:
	get_tree().quit()

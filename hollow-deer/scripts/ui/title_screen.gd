extends Control

const OPENING_SCENE := "res://scenes/cutscenes/opening.tscn"
const PLAYER_SCRIPT := preload("res://scripts/player.gd") #reset the player's saved HP

@onready var _start_button: Button = %StartButton
@onready var _menu: Control = %CenterContainer
@onready var _credits_button: Button = %CreditsButton
@onready var _credits_panel: CreditsPanel = %CreditsPanel
@onready var _quit_button: Button = %QuitButton


func _ready() -> void:
	_start_button.pressed.connect(_on_start_pressed)
	_credits_button.pressed.connect(_on_credits_pressed)
	_credits_panel.closed.connect(_on_credits_closed)
	_quit_button.pressed.connect(_on_quit_pressed)
	_start_button.grab_focus()


func _on_start_pressed() -> void:
	_start_button.disabled = true
	Gun.forget()
	PLAYER_SCRIPT.reset_carried_health() #new game so start with full hearts
	CutsceneTrigger.reset_played() #new game so story beats play again
	var result := await SceneManager.change_scene(OPENING_SCENE)
	if result != OK and get_tree().current_scene == self:
		_start_button.disabled = false
		_start_button.grab_focus()


func _on_credits_pressed() -> void:
	# Hidden, so Tab can't reach the buttons behind the credits.
	_menu.hide()
	_credits_panel.open()


func _on_credits_closed() -> void:
	_menu.show()
	_credits_button.grab_focus()


func _on_quit_pressed() -> void:
	get_tree().quit()

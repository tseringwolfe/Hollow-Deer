#player HUD, drag the Player node into "player" in the inspector
extends CanvasLayer

const TITLE_SCREEN := "res://scenes/ui/title_screen.tscn" #where "Main Menu" sends you

@export var player: Node

@onready var _health_label: Label = %HealthLabel
@onready var _death_screen: Control = %DeathScreen #dark overlay, hidden until the player dies
@onready var _restart_button: Button = %RestartButton
@onready var _main_menu_button: Button = %MainMenuButton


func _ready() -> void:
	assert(player != null, "HUD: set the player in the Inspector")#makes sure we dragged player into HUD's player slot
	player.connect("health_changed", _on_health_changed) #adds HUD to player's health_changed signal
	player.connect("died", _on_player_died) #when the player hits 0 HP, show the death screen
	_restart_button.pressed.connect(_on_restart_pressed) #run _on_restart_pressed
	_main_menu_button.pressed.connect(_on_main_menu_pressed) #run _on_main_menu_pressed
	_death_screen.hide() #start hidden even if it was left visible in the editor
	_on_health_changed(player.health, player.max_health) #show starting HP right away


func _on_health_changed(current: int, maximum: int) -> void:
	_health_label.text = "HP: %d / %d" % [current, maximum] #"HP: 4/5"

#called on the player's died signal
func _on_player_died() -> void:
	_death_screen.show() #show "You Died" and the buttons
	_restart_button.grab_focus() #so Enter/Space presses Restart without the mouse

#reloads the current level from start with full HP
func _on_restart_pressed() -> void:
	SceneManager.reload_current_scene()

#back to the title screen
func _on_main_menu_pressed() -> void:
	SceneManager.change_scene(TITLE_SCREEN)

#player HUD, drag the Player node into "player" in the inspector
extends CanvasLayer

const TITLE_SCREEN := "res://scenes/ui/title_screen.tscn" #where "Main Menu" sends you

@export var player: Node
@export var full_heart: Texture2D #red heart picture
@export var empty_heart: Texture2D #gray heart picture
@export var heart_size: float = 32.0 #how big each heart is on screen

@onready var _hearts: HBoxContainer = %Hearts #row that holds the heart pictures
@onready var _death_screen: Control = %DeathScreen #dark overlay, hidden until the player dies
@onready var _respawn_button: Button = %RespawnButton
@onready var _restart_button: Button = %RestartButton
@onready var _main_menu_button: Button = %MainMenuButton


func _ready() -> void:
	assert(player != null, "HUD: set the player in the Inspector")#makes sure we dragged player into HUD's player slot
	player.connect("health_changed", _on_health_changed) #adds HUD to player's health_changed signal
	player.connect("died", _on_player_died) #when the player hits 0 HP, show the death screen
	_respawn_button.pressed.connect(_on_respawn_pressed) #run _on_respawn_pressed
	_restart_button.pressed.connect(_on_restart_pressed) #run _on_restart_pressed
	_main_menu_button.pressed.connect(_on_main_menu_pressed) #run _on_main_menu_pressed
	_death_screen.hide() #start hidden even if it was left visible in the editor
	_on_health_changed(player.health, player.max_health) #show starting HP right away

#redraws the hearts every time health goes up or down
func _on_health_changed(current: int, maximum: int) -> void:
	#make sure there is one heart picture per max HP (5 hearts for 5 HP)
	while _hearts.get_child_count() < maximum:
		var new_heart := TextureRect.new()
		new_heart.custom_minimum_size = Vector2(heart_size, heart_size)
		new_heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE #let us pick the size
		new_heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED #don't squish it
		_hearts.add_child(new_heart)

	#first "current" hearts are red, the rest are gray (4 HP = 4 red + 1 gray)
	for i in _hearts.get_child_count():
		var heart := _hearts.get_child(i) as TextureRect
		if i < current:
			heart.texture = full_heart
		else:
			heart.texture = empty_heart

#called on the player's died signal
func _on_player_died() -> void:
	_death_screen.show() #show "You Died" and the buttons
	# Default focus goes to Respawn when a checkpoint is saved so Enter/Space
	# takes the player straight back there; otherwise fall through to Restart.
	if CheckpointManager.has_checkpoint():
		_respawn_button.grab_focus()
	else:
		_restart_button.grab_focus()

#sends the player to their saved checkpoint, or reloads the level if none is set
func _on_respawn_pressed() -> void:
	if CheckpointManager.has_checkpoint():
		CheckpointManager.respawn()
	else:
		SceneManager.reload_current_scene()

#reloads the current level from start with full HP
func _on_restart_pressed() -> void:
	SceneManager.reload_current_scene()

#back to the title screen
func _on_main_menu_pressed() -> void:
	SceneManager.change_scene(TITLE_SCREEN)

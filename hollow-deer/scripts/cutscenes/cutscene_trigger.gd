@tool
class_name CutsceneTrigger
extends Area2D
## Plays a CutsceneDirector when the player walks in.
## With once_per_run on, it plays the first time only, even after the level
## reloads on death, so retrying a boss doesn't replay the same intro.

@export var director: CutsceneDirector
@export var once_per_run: bool = true
@export var size: Vector2 = Vector2(16.0, 64.0):
	set(value):
		size = value
		_update_shape()

## Triggers that already played this run, by scene and node path.
static var _played: Dictionary = {}

@onready var _shape: CollisionShape2D = %CollisionShape2D


## Lets a new run (title screen, tests) see every cutscene again.
static func reset_played() -> void:
	_played.clear()


func _ready() -> void:
	_update_shape()
	if Engine.is_editor_hint():
		return
	body_entered.connect(_on_body_entered)


func _on_body_entered(_body: Node2D) -> void:
	if director == null or director.is_playing:
		return
	var key := "%s:%s" % [owner.scene_file_path if owner != null else "", get_path()]
	if once_per_run and _played.has(key):
		return
	_played[key] = true
	if once_per_run:
		set_deferred("monitoring", false)
	director.play()


func _update_shape() -> void:
	if not is_node_ready():
		return
	(_shape.shape as RectangleShape2D).size = size

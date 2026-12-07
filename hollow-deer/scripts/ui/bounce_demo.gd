class_name BounceDemo
extends CanvasLayer
## Pauses the game to show how to bounce off things with a down slash.

signal closed

const SLASH := preload("res://scenes/components/vfx/small_slash.tscn")
const CLOSE_ACTIONS: Array[StringName] = [&"jump", &"attack", &"interact", &"ui_accept"]
## Ignores input this long, so whatever the player was pressing doesn't close it.
const MIN_TIME := 0.8

var _is_open: bool = false
var _time: float = 0.0

@onready var _stage: Node2D = %Stage
@onready var _deer: Sprite2D = %Deer


func _ready() -> void:
	hide()


func _process(delta: float) -> void:
	if _is_open:
		_time += delta


# _input, not _unhandled_input: the full-screen dim would eat mouse clicks first.
func _input(event: InputEvent) -> void:
	if not visible or _time < MIN_TIME:
		return
	for action in CLOSE_ACTIONS:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			_close()
			return


func _exit_tree() -> void:
	if _is_open:
		get_tree().paused = false


func open() -> void:
	if _is_open:
		return
	_is_open = true
	_time = 0.0
	get_tree().paused = true
	show()
	var bounce := create_tween().set_loops().set_trans(Tween.TRANS_QUAD)
	bounce.tween_property(_deer, "position:y", -22.0, 0.45).set_ease(Tween.EASE_OUT)
	bounce.tween_property(_deer, "position:y", 0.0, 0.45).set_ease(Tween.EASE_IN)
	bounce.tween_callback(_show_slash)
	closed.connect(bounce.kill, CONNECT_ONE_SHOT)


func _close() -> void:
	hide()
	closed.emit()
	# A moment later, so the button that closed this doesn't also jump or attack.
	await get_tree().create_timer(0.1).timeout
	_is_open = false
	get_tree().paused = false


func _show_slash() -> void:
	var slash: Node2D = SLASH.instantiate()
	slash.position = _deer.position + Vector2(0.0, 12.0)
	slash.rotation = PI / 2.0
	_stage.add_child(slash)

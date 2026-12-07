@tool
class_name TutorialZone
extends Area2D
## An area of the tutorial that shows a prompt while the player is inside.

## May use BBCode.
@export_multiline var text: String = ""
## The player signal that means they did the move, such as dash_started. Leave
## empty if the prompt should stay until they walk on.
@export var done_signal: StringName = &""
@export var size: Vector2 = Vector2(128.0, 96.0):
	set(value):
		size = value
		_update_size()

var is_done: bool = false

@onready var _shape: CollisionShape2D = %CollisionShape2D


func _ready() -> void:
	_update_size()


func _update_size() -> void:
	if is_node_ready():
		(_shape.shape as RectangleShape2D).size = size

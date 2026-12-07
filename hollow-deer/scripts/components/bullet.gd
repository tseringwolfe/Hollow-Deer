class_name Bullet
extends Area2D
## Flies straight until it hits an enemy or a wall, or runs out of range.

@export var speed: float = 320.0
@export var max_range: float = 260.0

var _direction: Vector2 = Vector2.RIGHT
var _damage: int = 1
var _travelled: float = 0.0
var _spent: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	global_position += _direction * speed * delta
	_travelled += speed * delta
	if _travelled >= max_range:
		queue_free()


func launch(from: Vector2, direction: Vector2, damage: int) -> void:
	global_position = from
	_direction = direction
	_damage = damage
	rotation = direction.angle()


func _on_body_entered(body: Node2D) -> void:
	# Touching two enemies on the same frame only hurts one.
	if _spent:
		return
	_spent = true
	if body.has_method("take_damage"):
		body.call("take_damage", _damage)
	queue_free()

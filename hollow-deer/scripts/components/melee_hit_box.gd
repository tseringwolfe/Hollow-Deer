extends Area2D

var _window_open := false
var _has_hit := false

@onready var _shape: CollisionShape2D = %HitShape


func configure(reach: float, height: float) -> void:
	# Each instance needs its own shape so tuning one player cannot affect another.
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(reach, height)
	_shape.shape = rectangle


func begin_attack_window() -> void:
	_window_open = true


func end_attack_window() -> void:
	_window_open = false


func reset_swing() -> void:
	_window_open = false
	_has_hit = false


# Returns true if it hit something.
func check_hit(damage: int) -> bool:
	if not _window_open or _has_hit:
		return false
	# Also catches enemies already inside the area when the window opens.
	for body: Node2D in get_overlapping_bodies():
		if body.has_method("take_damage"):
			_has_hit = true
			_window_open = false
			body.call("take_damage", damage)
			return true
	return false

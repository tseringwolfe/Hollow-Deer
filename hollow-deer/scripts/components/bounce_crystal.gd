class_name BounceCrystal
extends AnimatableBody2D
## A crystal that can be slashed like an enemy but never breaks. Down-slashing it
## bounces the player, and levels can listen to struck to open a door.

signal struck

@onready var _shape: Polygon2D = %Shape


## Called by the player's slash.
func take_damage(_amount: int) -> void:
	_shape.scale = Vector2(1.5, 0.7)
	_shape.modulate = Color(2.0, 2.0, 2.0)
	var settle := create_tween().set_parallel().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	settle.tween_property(_shape, "scale", Vector2.ONE, 0.5)
	settle.tween_property(_shape, "modulate", Color.WHITE, 0.3)
	struck.emit()

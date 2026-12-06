class_name FakePlayer
extends CharacterBody2D
## Stand-in for the player in enemy tests. It sits on the player layer (2) so
## enemies detect and attack it, never moves on its own, and records every hit.
## The real player has no take_damage() yet, so this also checks that enemies
## will call it once it exists.

var hits: Array[int] = []
var invincible: bool = false


func _init() -> void:
	collision_layer = 2
	collision_mask = 0
	var shape := CollisionShape2D.new()
	# Same name, size and offset as the real player's shape (scenes/player.tscn),
	# which the Wolf aims its bolts at.
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(7.0, 10.0)
	shape.shape = rect
	shape.position = Vector2(0.5, -5.0)
	add_child(shape)


func can_take_damage() -> bool:
	return not invincible


func take_damage(amount: int) -> void:
	if not can_take_damage():
		return
	hits.append(amount)


func total_damage() -> int:
	var total := 0
	for amount in hits:
		total += amount
	return total

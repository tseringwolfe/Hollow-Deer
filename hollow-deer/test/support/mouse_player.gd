extends "res://scripts/player.gd"
## Headless display servers do not provide a movable OS cursor. Supply its world
## position here; all aiming, attack, movement and collision code is inherited.

var test_mouse_position := Vector2(1000, -8)


func _attack_mouse_position() -> Vector2:
	return test_mouse_position

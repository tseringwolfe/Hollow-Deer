extends RefCounted
## Test-only input source; production player code remains unchanged.

const MOUSE_PLAYER := preload("res://test/support/mouse_player.gd")


static func prepare(scene: Node) -> Node:
	var player := scene if scene is CharacterBody2D else scene.get_node("Player")
	player.set_script(MOUSE_PLAYER)
	return scene


static func aim(player: Node2D, direction: Vector2, distance: float = 1000.0) -> void:
	player.set("test_mouse_position", player.to_global(player.ATTACK_ORIGIN + direction * distance))
	player.call("_update_attack_aim")

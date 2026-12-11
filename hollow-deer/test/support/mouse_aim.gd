extends RefCounted
## Test-only input source; production player code remains unchanged.

const MOUSE_PLAYER := preload("res://test/support/mouse_player.gd")


static func prepare(scene: Node) -> Node:
	var player := scene if scene is CharacterBody2D else scene.get_node("Player")
	# Script replacement resets exported values to their script defaults.
	# Preserve scene settings before installing the test-only cursor source.
	var serialized_properties: Dictionary = {}
	for property: Dictionary in player.get_property_list():
		if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.usage & PROPERTY_USAGE_STORAGE:
			serialized_properties[property.name] = player.get(property.name)
	player.set_script(MOUSE_PLAYER)
	for name: String in serialized_properties:
		player.set(name, serialized_properties[name])
	return scene


static func aim(player: Node2D, direction: Vector2, distance: float = 1000.0) -> void:
	player.set("test_mouse_position", player.to_global(player.ATTACK_ORIGIN + direction * distance))
	player.call("_update_attack_aim")

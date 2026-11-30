class_name TestArena
extends Node2D
## A bare level built in code for enemy and boss tests: floors, walls and a
## stand-in player. Tests build their own arena instead of loading a level
## scene, so moving things around in enemy_test or level_2 can't break them.
## The floor's top edge is at y = 0, so actors stand at y = 0.

const PHYSICS_FPS := 60.0


## Adds a solid floor from x = left to x = right with its top edge at y.
func add_floor(left: float, right: float, y: float = 0.0) -> StaticBody2D:
	return _add_block(Vector2((left + right) / 2.0, y + 10.0), Vector2(right - left, 20.0))


## Adds a wall standing on the floor, centered on x.
func add_wall(x: float, height: float = 100.0) -> StaticBody2D:
	return _add_block(Vector2(x, -height / 2.0), Vector2(10.0, height))


func add_player(position_: Vector2) -> FakePlayer:
	var player := FakePlayer.new()
	player.position = position_
	add_child(player)
	return player


## Instantiates a scene (an enemy or the Wolf) standing at position_.
func spawn(scene_path: String, position_: Vector2) -> Node2D:
	var actor := (load(scene_path) as PackedScene).instantiate() as Node2D
	actor.position = position_
	add_child(actor)
	return actor


## Waits roughly this many seconds of physics time.
func wait(seconds: float) -> void:
	for i in ceili(seconds * PHYSICS_FPS):
		await get_tree().physics_frame


## Waits until condition returns true, or gives up after timeout seconds.
## Returns whether the condition came true.
func wait_until(condition: Callable, timeout: float = 3.0) -> bool:
	for i in ceili(timeout * PHYSICS_FPS):
		if condition.call():
			return true
		await get_tree().physics_frame
	return condition.call()


func _add_block(center: Vector2, size: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = center
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.add_child(shape)
	add_child(body)
	return body

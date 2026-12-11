extends RefCounted
## Shared helpers for the Level 1 and Level 2 test suites.


## True if the cell has a tile that blocks movement. One-way planks don't block,
## since the player can jump up through them.
static func is_solid(tiles: TileMapLayer, cell: Vector2i) -> bool:
	var data := tiles.get_cell_tile_data(cell)
	if data == null:
		return false
	for i in data.get_collision_polygons_count(0):
		if not data.is_collision_polygon_one_way(0, i):
			return true
	return false


## Breadth-first search over open tiles (up, down, left, right). Ignores jump
## height, so it only proves a route isn't sealed off by solid tiles. The player
## is smaller than one tile, so a 1-tile gap counts as passable; a gap that only
## touches the next one at a corner does not.
static func has_open_path(tiles: TileMapLayer, from_pos: Vector2, to_pos: Vector2) -> bool:
	var start := tiles.local_to_map(tiles.to_local(from_pos))
	var goal := tiles.local_to_map(tiles.to_local(to_pos))
	var bounds := tiles.get_used_rect()
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		if cell == goal:
			return true
		for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next: Vector2i = cell + step
			if seen.has(next) or not bounds.has_point(next) or is_solid(tiles, next):
				continue
			seen[next] = true
			queue.append(next)
	return false


static func barrier_is_open(barrier: Node2D) -> bool:
	if barrier is DirtWall: # stays visible while it sinks
		if (barrier as DirtWall).raised:
			return false
	elif barrier.visible:
		return false
	for shape: CollisionShape2D in barrier.find_children("*", "CollisionShape2D", true, false):
		if not shape.disabled:
			return false
	return true


static func barrier_is_closed(barrier: Node2D) -> bool:
	if barrier is DirtWall:
		if not (barrier as DirtWall).raised:
			return false
	elif not barrier.visible:
		return false
	for shape: CollisionShape2D in barrier.find_children("*", "CollisionShape2D", true, false):
		if shape.disabled:
			return false
	return true


static func defeat(enemy: Node) -> void:
	if enemy.has_method("take_damage"):
		enemy.call("take_damage", 9999)
	elif enemy.has_signal("died"):
		enemy.emit_signal("died")
	else:
		enemy.queue_free()

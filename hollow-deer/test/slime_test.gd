extends GdUnitTestSuite
## Tests for the Slime's hopping movement and its ledge and wall checks.

const SLIME := "res://scenes/actors/enemies/slime.tscn"

var _arena: TestArena


func before_test() -> void:
	_arena = auto_free(TestArena.new())
	add_child(_arena)


func _spawn_slime(x: float, floor_left: float = -300.0, floor_right: float = 600.0) -> Slime:
	_arena.add_floor(floor_left, floor_right)
	var slime := _arena.spawn(SLIME, Vector2(x, 0.0)) as Slime
	await _arena.wait(0.1)
	return slime


## A slime that stands still until it sees the player, so its first hop is
## always toward the player from exactly x.
func _spawn_still_slime(x: float) -> Slime:
	var slime := (load(SLIME) as PackedScene).instantiate() as Slime
	slime.patrol_distance = 0.0
	slime.position = Vector2(x, 0.0)
	_arena.add_child(slime)
	return slime


func test_chases_by_hopping() -> void:
	var slime := await _spawn_slime(0.0)
	_arena.add_player(Vector2(-60.0, 0.0))

	# Hops are about 16px with a 0.6s rest between them.
	var lowest := 0.0
	for i in 150:
		await get_tree().physics_frame
		lowest = minf(lowest, slime.global_position.y)
	assert_float(lowest).is_less(-5.0)
	assert_float(slime.global_position.x).is_less(-10.0)


func test_does_not_hop_off_a_ledge_toward_the_player() -> void:
	# The floor ends at x = 30; the player waits past the edge.
	var slime := await _spawn_slime(0.0, -300.0, 30.0)
	_arena.add_player(Vector2(70.0, 0.0))
	await _arena.wait(3.0)

	assert_bool(slime.is_on_floor()).is_true()
	assert_float(slime.global_position.y).is_equal_approx(0.0, 1.0)


func test_does_not_hop_into_a_gap_it_cannot_clear() -> void:
	# A gap from x = 20 to 45 with floor beyond it. A hop covers about 15px,
	# so from the edge the slime would land in the gap. The old probe looked
	# 30px ahead (hop_interval used as flight time), saw the far side, and
	# jumped in.
	_arena.add_floor(-300.0, 20.0)
	_arena.add_floor(45.0, 300.0)
	_arena.add_player(Vector2(80.0, 0.0))
	var slime := _spawn_still_slime(23.0)
	await _arena.wait(3.0)

	assert_float(slime.global_position.y).is_equal_approx(0.0, 1.0)
	assert_float(slime.global_position.x).is_less(26.0)


func test_reports_a_wall_hit_mid_hop_as_blocked() -> void:
	# The wall's face is 9px ahead: far enough that the slime hops, close
	# enough that it hits the wall in the air. Reporting "blocked" there is
	# what lets a patrolling slime turn around mid-hop.
	_arena.add_floor(-300.0, 600.0)
	_arena.add_wall(40.0)
	_arena.add_player(Vector2(70.0, 0.0))
	var slime := _spawn_still_slime(20.0)

	var against_wall := await _arena.wait_until(
		func() -> bool: return slime.is_on_wall() and not slime.is_on_floor(), 2.0)
	assert_bool(against_wall).is_true()

	var moved := slime._move_in_direction(1.0, slime.move_speed, 1.0 / 60.0)
	assert_bool(moved).is_false()
	assert_float(slime.velocity.x).is_equal(0.0)


func test_knockback_mid_hop_stops_at_a_ledge() -> void:
	# No player, so a hit knocks the slime backwards. It spawns near the left
	# edge of the floor (x = -20) and patrols right, so mid-hop the hit sends
	# it back toward the edge. Unchecked, that knockback (about 15px) would
	# carry it off.
	var slime := await _spawn_slime(-16.0, -20.0, 300.0)
	var airborne := await _arena.wait_until(func() -> bool: return not slime.is_on_floor(), 2.0)
	assert_bool(airborne).is_true()

	slime.take_damage(1)
	assert_float(slime.velocity.x).is_less(0.0)
	var landed := await _arena.wait_until(func() -> bool: return slime.is_on_floor(), 1.0)

	assert_bool(landed).is_true()
	assert_float(slime.global_position.y).is_equal_approx(0.0, 1.0)
	# Its 12px-wide body still overlaps the floor.
	assert_float(slime.global_position.x).is_greater(-26.0)

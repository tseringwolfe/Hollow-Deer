extends GdUnitTestSuite
## Tests for the Rat's dash-bite: it starts from further away than a normal
## grunt attack, locks its facing on the windup, bites once, and never dashes
## off a ledge.

const RAT := "res://scenes/actors/enemies/rat.tscn"

var _arena: TestArena


func before_test() -> void:
	_arena = auto_free(TestArena.new())
	add_child(_arena)


## A rat that stands still until it sees the player, so it starts at exactly x.
func _spawn_still_rat(x: float) -> Rat:
	var rat := (load(RAT) as PackedScene).instantiate() as Rat
	rat.patrol_distance = 0.0
	rat.position = Vector2(x, 0.0)
	_arena.add_child(rat)
	return rat


func _is_attacking(rat: Rat) -> Callable:
	return func() -> bool: return rat._state == EnemyBase.State.ATTACK


func test_dashes_in_and_bites_from_lunge_range() -> void:
	# 35px away: out of reach of a standing hit (the attack box ends 17px out),
	# but inside lunge_range.
	_arena.add_floor(-300.0, 300.0)
	var player := _arena.add_player(Vector2(35.0, 0.0))
	var rat := _spawn_still_rat(0.0)

	assert_bool(await _arena.wait_until(_is_attacking(rat), 1.0)).is_true()
	assert_float(rat.global_position.x).is_less(5.0)
	assert_array(player.hits).is_empty()

	await _arena.wait(rat.attack_windup + rat.lunge_time + 0.05)
	assert_array(player.hits).is_equal([rat.attack_damage])
	assert_float(rat.global_position.x).is_greater(15.0)


func test_bites_only_once_per_dash() -> void:
	_arena.add_floor(-300.0, 300.0)
	var player := _arena.add_player(Vector2(20.0, 0.0))
	var rat := _spawn_still_rat(0.0)

	assert_bool(await _arena.wait_until(_is_attacking(rat), 1.0)).is_true()
	await _arena.wait(rat.attack_windup + rat.lunge_time + rat.attack_recovery - 0.05)
	assert_array(player.hits).is_equal([rat.attack_damage])


func test_dash_misses_a_player_who_moved_behind_it() -> void:
	_arena.add_floor(-300.0, 300.0)
	var player := _arena.add_player(Vector2(30.0, 0.0))
	var rat := _spawn_still_rat(0.0)

	assert_bool(await _arena.wait_until(_is_attacking(rat), 1.0)).is_true()
	# Facing locked on the windup: hop behind the rat before it dashes.
	player.global_position.x = -30.0
	await _arena.wait(rat.attack_windup + rat.lunge_time + 0.05)

	assert_array(player.hits).is_empty()
	assert_float(rat.global_position.x).is_greater(0.0)


func test_ignores_a_player_on_a_ledge_above() -> void:
	_arena.add_floor(-300.0, 300.0)
	_arena.add_player(Vector2(20.0, -40.0))
	var rat := _spawn_still_rat(0.0)
	await _arena.wait(1.0)

	assert_int(rat._state).is_not_equal(EnemyBase.State.ATTACK)


func test_dash_stops_at_a_ledge() -> void:
	# The floor ends 10px ahead; the player waits just past the edge.
	_arena.add_floor(-300.0, 10.0)
	var player := _arena.add_player(Vector2(35.0, 0.0))
	var rat := _spawn_still_rat(0.0)

	assert_bool(await _arena.wait_until(_is_attacking(rat), 1.0)).is_true()
	await _arena.wait(rat.attack_windup + rat.lunge_time + 0.3)

	assert_bool(rat.is_on_floor()).is_true()
	assert_float(rat.global_position.y).is_equal_approx(0.0, 1.0)
	assert_array(player.hits).is_empty()


func test_bites_a_player_reached_at_the_very_end_of_the_dash(
	player_x: float, test_parameters := [[53.0], [54.0], [55.0]]
) -> void:
	_arena.add_floor(-300.0, 300.0)
	var player := _arena.add_player(Vector2(35.0, 0.0))
	var rat := _spawn_still_rat(0.0)

	assert_bool(await _arena.wait_until(_is_attacking(rat), 1.0)).is_true()
	player.global_position.x = player_x
	await _arena.wait(rat.attack_windup + rat.lunge_time + 0.15)
	assert_array(player.hits).is_equal([rat.attack_damage])


func test_a_very_fast_dash_still_stops_at_a_ledge(
	floor_end: float, test_parameters := [[60.0], [66.0], [66.5], [67.0], [72.0], [78.0], [84.0]]
) -> void:
	_arena.add_floor(-300.0, floor_end)
	var player := _arena.add_player(Vector2(35.0, 0.0))
	var rat := _spawn_still_rat(0.0)
	rat.lunge_speed = 720.0
	rat.lunge_time = 0.1

	assert_bool(await _arena.wait_until(_is_attacking(rat), 1.0)).is_true()
	# Out of the way, so a bite doesn't cut the dash short.
	player.global_position.y = -100.0
	await _arena.wait(rat.attack_windup + rat.lunge_time + 0.2)
	assert_float(rat.global_position.x).is_greater(30.0)
	assert_bool(rat.is_on_floor()).is_true()
	assert_float(rat.global_position.y).is_equal_approx(0.0, 1.0)

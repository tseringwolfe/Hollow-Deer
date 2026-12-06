extends GdUnitTestSuite
## Tests for the shared grunt AI in EnemyBase: patrol, chase, the telegraphed
## attack, getting hit, knockback near ledges and walls, and dying.

const ENEMY := "res://scenes/actors/enemies/enemy_base.tscn"

var _arena: TestArena


func before_test() -> void:
	_arena = auto_free(TestArena.new())
	add_child(_arena)


func after_test() -> void:
	EnemyBase.max_attackers = 2


## Spawns the enemy on a floor that runs from x = -300 to floor_right.
func _spawn_enemy(x: float, floor_right: float = 600.0) -> EnemyBase:
	_arena.add_floor(-300.0, floor_right)
	var enemy := _arena.spawn(ENEMY, Vector2(x, 0.0)) as EnemyBase
	await _arena.wait(0.1)
	return enemy


func test_patrols_near_spawn_without_a_player() -> void:
	var enemy := await _spawn_enemy(0.0)
	var min_x := 0.0
	var max_x := 0.0
	for i in 180:
		await get_tree().physics_frame
		min_x = minf(min_x, enemy.global_position.x)
		max_x = maxf(max_x, enemy.global_position.x)

	assert_int(enemy._state).is_equal(EnemyBase.State.IDLE)
	assert_float(max_x - min_x).is_greater(enemy.patrol_distance)
	assert_float(absf(min_x)).is_less_equal(enemy.patrol_distance + 2.0)
	assert_float(absf(max_x)).is_less_equal(enemy.patrol_distance + 2.0)


func test_chases_a_player_in_range() -> void:
	var enemy := await _spawn_enemy(0.0)
	_arena.add_player(Vector2(-60.0, 0.0))
	await _arena.wait(0.3)

	assert_int(enemy._state).is_equal(EnemyBase.State.CHASE)
	assert_float(enemy.global_position.x).is_less(0.0)


func test_attack_is_telegraphed_then_lands() -> void:
	var enemy := await _spawn_enemy(0.0)
	var player := _arena.add_player(Vector2(10.0, 0.0))
	var landed: Array[int] = []
	enemy.attack_landed.connect(func(_t: Node2D, damage: int) -> void: landed.append(damage))

	var attacking := await _arena.wait_until(func() -> bool: return enemy._state == EnemyBase.State.ATTACK)
	assert_bool(attacking).is_true()
	# During the windup: tinted, and nothing has hit yet.
	assert_object(enemy._sprite.modulate).is_equal(enemy.windup_tint)
	assert_array(player.hits).is_empty()

	await _arena.wait(enemy.attack_windup + 0.05)
	assert_array(player.hits).is_equal([enemy.attack_damage])
	assert_array(landed).is_equal([enemy.attack_damage])
	assert_object(enemy._sprite.modulate).is_equal(Color.WHITE)


func test_getting_hit_cancels_the_windup() -> void:
	var enemy := await _spawn_enemy(0.0)
	var player := _arena.add_player(Vector2(10.0, 0.0))
	await _arena.wait_until(func() -> bool: return enemy._state == EnemyBase.State.ATTACK)

	enemy.take_damage(1)
	assert_int(enemy._state).is_equal(EnemyBase.State.HURT)
	await _arena.wait(enemy.attack_windup + 0.1)

	assert_array(player.hits).is_empty()


func test_knockback_pushes_away_from_the_player() -> void:
	var enemy := await _spawn_enemy(0.0)
	_arena.add_player(Vector2(-60.0, 0.0))
	await _arena.wait(0.1)
	var hit_x := enemy.global_position.x

	enemy.take_damage(1)
	await _arena.wait(enemy.hurt_time)

	assert_float(enemy.global_position.x).is_greater(hit_x + 5.0)


func test_knockback_stops_at_a_ledge() -> void:
	# A short floor that ends at x = 20, with the player on the left, so the
	# hit knocks the enemy toward the edge.
	var enemy := await _spawn_enemy(12.0, 20.0)
	_arena.add_player(Vector2(-40.0, 0.0))
	await get_tree().physics_frame

	enemy.take_damage(1)
	await _arena.wait(0.6)

	assert_bool(enemy.is_on_floor()).is_true()
	assert_float(enemy.global_position.y).is_equal_approx(0.0, 1.0)


func test_knockback_stops_at_a_wall() -> void:
	_arena.add_wall(25.0)
	var enemy := await _spawn_enemy(12.0)
	_arena.add_player(Vector2(-40.0, 0.0))
	await get_tree().physics_frame

	enemy.take_damage(1)
	await _arena.wait(enemy.hurt_time)

	# The wall's left face is at x = 20 and the enemy is 12 wide.
	assert_float(enemy.global_position.x).is_less_equal(14.5)


func test_dies_at_zero_health_and_is_removed() -> void:
	var enemy := await _spawn_enemy(0.0)
	var deaths: Array[int] = []
	enemy.died.connect(func() -> void: deaths.append(1))

	enemy.take_damage(enemy.max_health)
	assert_int(enemy._state).is_equal(EnemyBase.State.DEAD)
	assert_int(enemy.collision_layer).is_equal(0)

	# Extra hits on a dead enemy do nothing.
	enemy.take_damage(1)
	assert_array(deaths).has_size(1)

	await _arena.wait(0.7)
	assert_bool(is_instance_valid(enemy)).is_false()


func test_keeps_chasing_briefly_then_loses_interest() -> void:
	var enemy := await _spawn_enemy(0.0)
	var player := _arena.add_player(Vector2(50.0, 0.0))
	await _arena.wait(0.2)
	assert_int(enemy._state).is_equal(EnemyBase.State.CHASE)

	player.global_position.x = 550.0
	await _arena.wait(enemy.lose_interest_time * 0.5)
	assert_int(enemy._state).is_equal(EnemyBase.State.CHASE)

	await _arena.wait(enemy.lose_interest_time * 0.5 + 0.2)
	assert_int(enemy._state).is_equal(EnemyBase.State.IDLE)
	assert_object(enemy._target).is_null()


func test_forgets_a_freed_player() -> void:
	var enemy := await _spawn_enemy(0.0)
	var player := _arena.add_player(Vector2(50.0, 0.0))
	await _arena.wait(0.2)

	# What happens when the player dies and the level reloads them.
	player.queue_free()
	await _arena.wait(0.1)

	assert_object(enemy._target).is_null()
	assert_int(enemy._state).is_equal(EnemyBase.State.IDLE)


func test_keeps_patrolling_when_blocked_from_home() -> void:
	# Knocked past a wall, far from spawn: the way home is blocked. It used to
	# turn back toward home every frame and freeze against the wall.
	_arena.add_wall(70.0)
	var enemy := await _spawn_enemy(0.0)
	enemy.global_position.x = 120.0
	# Give it time to walk to the wall first.
	await _arena.wait(2.0)

	var min_x := enemy.global_position.x
	var max_x := min_x
	for i in 180:
		await get_tree().physics_frame
		min_x = minf(min_x, enemy.global_position.x)
		max_x = maxf(max_x, enemy.global_position.x)

	assert_float(max_x - min_x).is_greater(20.0)
	assert_float(min_x).is_greater(75.0)


## Spawns a still enemy at x, for tests that place several around the player.
func _spawn_still_enemy(x: float) -> EnemyBase:
	var enemy := (load(ENEMY) as PackedScene).instantiate() as EnemyBase
	enemy.patrol_distance = 0.0
	enemy.position = Vector2(x, 0.0)
	_arena.add_child(enemy)
	return enemy


func test_a_group_takes_turns_attacking() -> void:
	_arena.add_floor(-300.0, 300.0)
	_arena.add_player(Vector2(0.0, 0.0))
	var enemies: Array[EnemyBase] = [
		_spawn_still_enemy(-10.0), _spawn_still_enemy(10.0), _spawn_still_enemy(-8.0)]

	var most_at_once := 0
	var attacked: Array[EnemyBase] = []
	for i in 180:
		await get_tree().physics_frame
		var attacking := enemies.filter(
			func(e: EnemyBase) -> bool: return e._state == EnemyBase.State.ATTACK)
		most_at_once = maxi(most_at_once, attacking.size())
		for e: EnemyBase in attacking:
			if e not in attacked:
				attacked.append(e)

	assert_int(most_at_once).is_equal(EnemyBase.max_attackers)
	# The one left waiting still gets its turn.
	assert_int(attacked.size()).is_equal(3)


func test_waiting_enemy_holds_still() -> void:
	EnemyBase.max_attackers = 1
	_arena.add_floor(-300.0, 300.0)
	_arena.add_player(Vector2(0.0, 0.0))
	var first := _spawn_still_enemy(-10.0)
	await _arena.wait_until(func() -> bool: return first._state == EnemyBase.State.ATTACK)
	var waiting := _spawn_still_enemy(10.0)
	# A frame or two of chasing before its attack box registers the player.
	await _arena.wait(0.1)
	var held_x := waiting.global_position.x
	await _arena.wait(0.3)

	assert_int(waiting._state).is_equal(EnemyBase.State.CHASE)
	assert_float(waiting.global_position.x).is_equal_approx(held_x, 0.1)


func test_dying_mid_windup_frees_the_turn() -> void:
	EnemyBase.max_attackers = 1
	_arena.add_floor(-300.0, 300.0)
	_arena.add_player(Vector2(0.0, 0.0))
	var first := _spawn_still_enemy(-10.0)
	await _arena.wait_until(func() -> bool: return first._state == EnemyBase.State.ATTACK)
	var second := _spawn_still_enemy(10.0)
	await _arena.wait(0.1)
	assert_int(second._state).is_not_equal(EnemyBase.State.ATTACK)

	first.take_damage(first.max_health)
	# Well under the 0.5s death fade, so this can't pass just because the first
	# enemy was removed.
	var took_turn := await _arena.wait_until(
		func() -> bool: return second._state == EnemyBase.State.ATTACK, 0.2)
	assert_bool(took_turn).is_true()

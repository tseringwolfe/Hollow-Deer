extends GdUnitTestSuite
## Tests for the Wolf boss: when it can be hurt, phase changes, its attack pool
## and pacing, its hazards, and resetting the fight when the player dies.

const WOLF := "res://scenes/actors/bosses/wolf.tscn"
## Outside the Wolf's detection box (320 wide, centered on the Wolf).
const OUTSIDE_X := -250.0
## Inside detection, but out of melee range.
const INSIDE_X := -100.0

var _arena: TestArena
var _wolf: WolfBoss
var _player: FakePlayer


func before_test() -> void:
	_arena = auto_free(TestArena.new())
	add_child(_arena)
	_arena.add_floor(-300.0, 600.0)
	_wolf = _arena.spawn(WOLF, Vector2.ZERO) as WolfBoss
	_player = _arena.add_player(Vector2(OUTSIDE_X, 0.0))
	await _arena.wait(0.1)


## Walks the player into the arena and waits out the opening roar.
func _start_fight(player_x: float = INSIDE_X) -> void:
	_player.global_position.x = player_x
	await _arena.wait_until(func() -> bool: return _wolf._state != WolfBoss.State.DORMANT, 1.0)
	await _arena.wait(_wolf.roar_time + 0.05)


## Live bolts and spikes the Wolf has spawned.
func _hazard_count() -> int:
	var count := 0
	for child in _wolf.get_children():
		if (child is WolfMagicBolt or child is WolfAntlerSpike) and not child.is_queued_for_deletion():
			count += 1
	return count


## Forces a spike attack so the arena has live hazards in it.
func _summon_spikes() -> void:
	_wolf._attack = WolfBoss.Attack.ANTLER_SPIKES
	_wolf._change_state(WolfBoss.State.ACTIVE)


func test_cannot_be_hurt_before_the_fight() -> void:
	_wolf.take_damage(5)
	assert_int(_wolf.get_health()).is_equal(_wolf.max_health)


func test_player_entering_starts_the_fight_with_a_roar() -> void:
	var started: Array[int] = []
	_wolf.fight_started.connect(func() -> void: started.append(1))

	_player.global_position.x = INSIDE_X
	await _arena.wait(0.1)

	assert_array(started).has_size(1)
	assert_int(_wolf._state).is_equal(WolfBoss.State.ROAR)
	# Invulnerable while roaring.
	_wolf.take_damage(5)
	assert_int(_wolf.get_health()).is_equal(_wolf.max_health)


func test_phase_two_starts_at_the_threshold() -> void:
	await _start_fight()
	var phases: Array[int] = []
	_wolf.phase_changed.connect(func(phase: int) -> void: phases.append(phase))

	# 30 -> 20 is 67% health, still above phase_two_at (66%).
	_wolf.take_damage(10)
	assert_int(_wolf.get_phase()).is_equal(1)
	# 20 -> 19 is 63%.
	_wolf.take_damage(1)
	assert_int(_wolf.get_phase()).is_equal(2)
	assert_array(phases).is_equal([2])
	assert_int(_wolf._state).is_equal(WolfBoss.State.ROAR)


func test_cannot_be_hurt_while_roaring_between_phases() -> void:
	await _start_fight()
	_wolf.take_damage(11)
	assert_int(_wolf._state).is_equal(WolfBoss.State.ROAR)

	_wolf.take_damage(5)
	assert_int(_wolf.get_health()).is_equal(19)

	await _arena.wait(_wolf.roar_time + 0.05)
	_wolf.take_damage(5)
	assert_int(_wolf.get_health()).is_equal(14)


func test_a_big_hit_skips_straight_to_phase_three() -> void:
	await _start_fight()
	var phases: Array[int] = []
	_wolf.phase_changed.connect(func(phase: int) -> void: phases.append(phase))

	_wolf.take_damage(25)

	assert_int(_wolf.get_phase()).is_equal(3)
	# One roar for the jump, not one per phase skipped.
	assert_array(phases).is_equal([3])


func test_each_phase_adds_attacks_to_the_pool() -> void:
	await _start_fight(-20.0)
	_wolf.set_physics_process(false)
	var expected := {
		1: [WolfBoss.Attack.SWIPE, WolfBoss.Attack.THRUST],
		2: [WolfBoss.Attack.SWIPE, WolfBoss.Attack.THRUST, WolfBoss.Attack.MAGIC_BOLT],
		3: [WolfBoss.Attack.SWIPE, WolfBoss.Attack.THRUST, WolfBoss.Attack.MAGIC_BOLT,
				WolfBoss.Attack.ANTLER_SPIKES],
	}
	for phase: int in expected:
		_wolf._phase = phase
		var seen := {}
		for i in 300:
			_wolf._pick_attack()
			seen[_wolf._attack] = true
		assert_array(seen.keys()).contains_exactly_in_any_order(expected[phase])


func test_never_swipes_from_far_away() -> void:
	await _start_fight(-150.0)
	_wolf.set_physics_process(false)
	for i in 200:
		_wolf._pick_attack()
		assert_int(_wolf._attack).is_not_equal(WolfBoss.Attack.SWIPE)


func test_never_repeats_an_attack_more_than_twice() -> void:
	await _start_fight(-20.0)
	_wolf.set_physics_process(false)
	_wolf._phase = 3
	var run := 0
	var longest := 0
	var previous := -1
	for i in 500:
		_wolf._pick_attack()
		run = run + 1 if _wolf._attack == previous else 1
		previous = _wolf._attack
		longest = maxi(longest, run)
	assert_int(longest).is_less_equal(WolfBoss.MAX_REPEATS)


func test_later_phases_have_shorter_windups() -> void:
	await _start_fight()
	_wolf.set_physics_process(false)
	_wolf._attack = WolfBoss.Attack.SWIPE
	var windups: Array[float] = []
	for phase in [1, 2, 3]:
		_wolf._phase = phase
		_wolf._change_state(WolfBoss.State.WINDUP)
		windups.append(_wolf._windup_time)

	assert_float(windups[0]).is_equal_approx(_wolf.swipe_windup, 0.001)
	assert_float(windups[1]).is_equal_approx(_wolf.swipe_windup * _wolf.phase_speedup, 0.001)
	assert_float(windups[2]).is_equal_approx(_wolf.swipe_windup * pow(_wolf.phase_speedup, 2), 0.001)


func test_melee_attacks_hurt_a_nearby_player() -> void:
	await _start_fight(-25.0)
	var hit := await _arena.wait_until(func() -> bool: return not _player.hits.is_empty(), 4.0)
	assert_bool(hit).is_true()


func test_magic_bolt_aims_at_the_body_and_hits_a_grounded_player() -> void:
	# Bolts used to aim at the player's origin, which is at their feet, so a
	# bolt fired downward could hit the floor first.
	await _start_fight()
	_wolf.set_physics_process(false)
	_wolf._phase = 2
	_wolf._face(-1.0)
	_wolf._attack = WolfBoss.Attack.MAGIC_BOLT
	_wolf._change_state(WolfBoss.State.ACTIVE)
	assert_int(_hazard_count()).is_equal(1)

	var bolt: WolfMagicBolt
	for child in _wolf.get_children():
		if child is WolfMagicBolt:
			bolt = child
	var body_center := (_player.get_node("CollisionShape2D") as Node2D).global_position
	var expected := bolt.global_position.direction_to(body_center)
	assert_float(bolt._direction.angle_to(expected)).is_equal_approx(0.0, 0.001)

	var landed: Array[StringName] = []
	_wolf.attack_landed.connect(
		func(_t: Node2D, _d: int, attack: StringName) -> void: landed.append(attack))
	var hit := await _arena.wait_until(func() -> bool: return not _player.hits.is_empty(), 2.0)
	assert_bool(hit).is_true()
	assert_array(landed).is_equal([&"magic_bolt"])


func test_phase_three_fires_three_bolts() -> void:
	await _start_fight()
	_wolf.set_physics_process(false)
	_wolf._phase = 3
	_wolf._attack = WolfBoss.Attack.MAGIC_BOLT
	_wolf._change_state(WolfBoss.State.ACTIVE)
	assert_int(_hazard_count()).is_equal(3)


func test_dying_clears_bolts_and_spikes() -> void:
	await _start_fight()
	_wolf._phase = 3
	_summon_spikes()
	assert_int(_hazard_count()).is_equal(_wolf.spike_count)
	var deaths: Array[int] = []
	_wolf.died.connect(func() -> void: deaths.append(1))

	_wolf.take_damage(_wolf.max_health)
	await get_tree().process_frame

	assert_int(_wolf._state).is_equal(WolfBoss.State.DEAD)
	assert_array(deaths).has_size(1)
	assert_int(_hazard_count()).is_equal(0)
	# Spikes that would have risen after the death must not hurt the player.
	await _arena.wait(1.2)
	assert_array(_player.hits).is_empty()


func test_dead_wolf_ignores_more_hits() -> void:
	await _start_fight()
	var deaths: Array[int] = []
	_wolf.died.connect(func() -> void: deaths.append(1))
	_wolf.take_damage(_wolf.max_health)
	_wolf.take_damage(5)
	assert_array(deaths).has_size(1)
	assert_int(_wolf.get_health()).is_equal(0)


## The player dying in each phase, with spikes in the air, resets the fight.
@warning_ignore("unused_parameter")
func test_player_death_resets_the_fight(damage: int, phase: int, test_parameters := [
		[5, 1],
		[12, 2],
		[22, 3],
]) -> void:
	await _start_fight()
	_wolf.take_damage(damage)
	await _arena.wait(_wolf.roar_time + 0.05)
	assert_int(_wolf.get_phase()).is_equal(phase)
	_summon_spikes()
	var resets: Array[int] = []
	_wolf.fight_reset.connect(func() -> void: resets.append(1))

	# For now "dying" means the player node is freed, as when a level reloads.
	_player.queue_free()
	await _arena.wait(0.1)

	assert_array(resets).has_size(1)
	assert_int(_wolf._state).is_equal(WolfBoss.State.DORMANT)
	assert_int(_wolf.get_health()).is_equal(_wolf.max_health)
	assert_int(_wolf.get_phase()).is_equal(1)
	assert_int(_hazard_count()).is_equal(0)
	_wolf.take_damage(5)
	assert_int(_wolf.get_health()).is_equal(_wolf.max_health)

	# A respawned player can start a fresh fight.
	var started: Array[int] = []
	_wolf.fight_started.connect(func() -> void: started.append(1))
	_player = _arena.add_player(Vector2(INSIDE_X, 0.0))
	await _arena.wait(0.1)
	assert_array(started).has_size(1)
	assert_int(_wolf._state).is_equal(WolfBoss.State.ROAR)


func test_reset_fight_works_when_the_player_is_moved_not_freed() -> void:
	# A respawn that teleports the player keeps the node alive, so the Wolf's
	# own "is the player gone?" check never fires. The level calls reset_fight().
	await _start_fight()
	_wolf.take_damage(22)
	await _arena.wait(_wolf.roar_time + 0.05)
	_summon_spikes()
	var resets: Array[int] = []
	_wolf.fight_reset.connect(func() -> void: resets.append(1))

	_player.global_position.x = OUTSIDE_X
	await _arena.wait(0.2)
	assert_array(resets).is_empty()
	assert_int(_wolf._state).is_not_equal(WolfBoss.State.DORMANT)

	_wolf.reset_fight()
	await get_tree().process_frame
	assert_array(resets).has_size(1)
	assert_int(_wolf._state).is_equal(WolfBoss.State.DORMANT)
	assert_int(_wolf.get_health()).is_equal(_wolf.max_health)
	assert_int(_wolf.get_phase()).is_equal(1)
	assert_int(_hazard_count()).is_equal(0)

	# Walking back in starts a fresh fight.
	var started: Array[int] = []
	_wolf.fight_started.connect(func() -> void: started.append(1))
	_player.global_position.x = INSIDE_X
	await _arena.wait(0.1)
	assert_array(started).has_size(1)


func test_reset_fight_does_nothing_before_the_fight_or_after_death() -> void:
	var resets: Array[int] = []
	_wolf.fight_reset.connect(func() -> void: resets.append(1))
	_wolf.reset_fight()
	assert_array(resets).is_empty()

	await _start_fight()
	_wolf.take_damage(_wolf.max_health)
	_wolf.reset_fight()
	assert_array(resets).is_empty()
	assert_int(_wolf._state).is_equal(WolfBoss.State.DEAD)
	assert_int(_wolf.get_health()).is_equal(0)


func test_names_each_attack_when_it_starts_and_lands() -> void:
	var started: Array[StringName] = []
	var landed: Array[StringName] = []
	_wolf.attack_started.connect(func(attack: StringName) -> void: started.append(attack))
	_wolf.attack_landed.connect(
		func(_t: Node2D, _d: int, attack: StringName) -> void: landed.append(attack))
	await _start_fight(-25.0)
	await _arena.wait_until(func() -> bool: return not landed.is_empty(), 4.0)

	assert_array(started).is_not_empty()
	assert_array(landed).is_not_empty()
	for attack in started:
		assert_array([&"swipe", &"thrust"]).contains([attack])
	for attack in landed:
		assert_array(started).contains([attack])

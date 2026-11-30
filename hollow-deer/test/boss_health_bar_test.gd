extends GdUnitTestSuite
## Tests for the boss health bar wired to the Wolf through track(boss):
## showing and hiding with the fight, phase ticks and colours, and the trail.

const WOLF := "res://scenes/actors/bosses/wolf.tscn"
const BAR := "res://scenes/ui/boss_health_bar.tscn"

var _arena: TestArena
var _wolf: WolfBoss
var _bar: BossHealthBar
var _player: FakePlayer


func before_test() -> void:
	_arena = auto_free(TestArena.new())
	add_child(_arena)
	_arena.add_floor(-300.0, 600.0)
	_wolf = _arena.spawn(WOLF, Vector2.ZERO) as WolfBoss
	_bar = (load(BAR) as PackedScene).instantiate() as BossHealthBar
	_arena.add_child(_bar)
	_bar.track(_wolf)
	_player = _arena.add_player(Vector2(-250.0, 0.0))
	await _arena.wait(0.1)


func _start_fight() -> void:
	_player.global_position.x = -100.0
	await _arena.wait(_wolf.roar_time + 0.1)


func test_hidden_until_the_fight_starts() -> void:
	assert_bool(_bar._root.visible).is_false()

	await _start_fight()

	assert_bool(_bar._root.visible).is_true()
	assert_float(_bar._root.modulate.a).is_equal_approx(1.0, 0.01)


func test_draws_a_tick_for_each_phase_change() -> void:
	await _start_fight()
	var ticks := _bar._ticks.get_children()
	assert_array(ticks).has_size(2)
	assert_float((ticks[0] as Control).anchor_left).is_equal_approx(_wolf.phase_two_at, 0.001)
	assert_float((ticks[1] as Control).anchor_left).is_equal_approx(_wolf.phase_three_at, 0.001)


func test_changes_colour_with_each_phase() -> void:
	await _start_fight()
	assert_object(_bar._fill_style.bg_color).is_equal(_bar.phase_colors[0])

	_wolf.take_damage(11)
	assert_object(_bar._fill_style.bg_color).is_equal(_bar.phase_colors[1])

	await _arena.wait(_wolf.roar_time + 0.05)
	_wolf.take_damage(10)
	assert_object(_bar._fill_style.bg_color).is_equal(_bar.phase_colors[2])


func test_trail_shows_the_hit_then_drains() -> void:
	await _start_fight()
	_wolf.take_damage(4)

	assert_float(_bar._health_bar.value).is_equal(26.0)
	assert_float(_bar._trail_bar.value).is_equal(30.0)

	await _arena.wait(_bar.trail_delay + _bar.trail_drain_time + 0.1)
	assert_float(_bar._trail_bar.value).is_equal_approx(26.0, 0.01)


func test_hides_when_the_fight_resets_and_refills_for_the_retry() -> void:
	await _start_fight()
	_wolf.take_damage(12)
	await _arena.wait(_wolf.roar_time + 0.05)

	_player.queue_free()
	await _arena.wait(_bar.fade_time + 0.1)
	assert_bool(_bar._root.visible).is_false()

	# The retry starts with a full bar, no trail, and the phase 1 colour.
	_player = _arena.add_player(Vector2(-100.0, 0.0))
	await _arena.wait(0.1)
	assert_bool(_bar._root.visible).is_true()
	assert_float(_bar._health_bar.value).is_equal(30.0)
	assert_float(_bar._trail_bar.value).is_equal(30.0)
	assert_object(_bar._fill_style.bg_color).is_equal(_bar.phase_colors[0])


func test_lingers_after_the_boss_dies_then_hides() -> void:
	await _start_fight()
	_wolf.take_damage(_wolf.max_health)

	await _arena.wait(_bar.linger_time * 0.5)
	assert_bool(_bar._root.visible).is_true()

	await _arena.wait(_bar.linger_time * 0.5 + _bar.fade_time + 0.2)
	assert_bool(_bar._root.visible).is_false()

extends GdUnitTestSuite
## Tests for how the player moves: jump feel, up/down slashes and the bounce.

const MouseAim := preload("res://test/support/mouse_aim.gd")

const PLAYER := "res://scenes/player.tscn"
const ENEMY := "res://scenes/actors/enemies/enemy_base.tscn"

var _arena: TestArena
var _player: CharacterBody2D


func before_test() -> void:
	_arena = auto_free(TestArena.new())
	add_child(_arena)
	_arena.add_floor(-200.0, 200.0)
	_player = MouseAim.prepare(load(PLAYER).instantiate()) as CharacterBody2D
	_arena.add_child(_player)
	await _arena.wait(0.1)
	MouseAim.aim(_player, Vector2.RIGHT)


func after_test() -> void:
	for action: String in ["jump", "dash", "attack", "look_up", "look_down", "move_left", "move_right"]:
		Input.action_release(action)
	await _arena.wait_until(func() -> bool: return Engine.time_scale == 1.0)


## Jumps holding the button this long and returns the height reached.
func _jump_height(hold: float) -> float:
	var start := _player.position.y
	Input.action_press("jump")
	await _arena.wait(hold)
	Input.action_release("jump")
	await _arena.wait_until(func() -> bool: return _player.velocity.y >= 0.0)
	return start - _player.position.y


func _enemy(at: Vector2) -> EnemyBase:
	var enemy := _arena.spawn(ENEMY, at) as EnemyBase
	enemy.set_physics_process(false)
	return enemy


func test_holding_jump_goes_higher_than_tapping() -> void:
	var tap := await _jump_height(0.05)
	await _arena.wait_until(func() -> bool: return _player.is_on_floor())
	await _arena.wait(0.2)
	var hold := await _jump_height(0.25)
	assert_float(hold).is_greater(tap * 1.5)


func test_can_jump_just_after_leaving_a_ledge_but_not_later() -> void:
	for case: Array in [[0.05, true], [0.2, false]]:
		_player.position = Vector2(0.0, 0.0)
		_player.velocity = Vector2.ZERO
		await _arena.wait(0.1)
		_player.position = Vector2(300.0, -50.0)
		await _arena.wait(case[0])
		Input.action_press("jump")
		await _arena.wait(0.05)
		assert_bool(_player.velocity.y < 0.0).is_equal(case[1])
		Input.action_release("jump")


func test_jump_pressed_just_before_landing_still_jumps() -> void:
	_player.position.y = -8.0
	await _arena.wait(0.05)
	assert_bool(_player.is_on_floor()).is_false()
	_player._coyote_left = 0.0
	Input.action_press("jump")
	assert_bool(await _arena.wait_until(
			func() -> bool: return _player.velocity.y < 0.0, 0.2)).is_true()


func test_fall_speed_is_capped() -> void:
	_player.position = Vector2(300.0, -50.0)
	await _arena.wait(1.0)
	assert_float(_player.velocity.y).is_equal(_player.MAX_FALL_SPEED)


func test_down_slash_hits_below_bounces_and_restores_air_dash() -> void:
	var enemy := _enemy(Vector2.ZERO)
	_player.position.y = -36.0 # Leave room to fall during the attack windup.
	MouseAim.aim(_player, Vector2.DOWN)
	await _arena.wait(0.05)
	# After the wait: the frame after leaving the floor would give it straight back.
	_player._can_air_dash = false
	_player.call("attack")
	assert_bool(await _arena.wait_until(
			func() -> bool: return enemy._health < enemy.max_health, 0.3)).is_true()
	assert_int(enemy._health).is_equal(enemy.max_health - 1)
	assert_float(_player.velocity.y).is_less(0.0)
	assert_bool(_player._can_air_dash).is_true()


func test_down_slash_that_misses_does_not_bounce() -> void:
	_player.position = Vector2(300.0, -50.0)
	MouseAim.aim(_player, Vector2.DOWN)
	await _arena.wait(0.05)
	_player.call("attack")
	await _arena.wait(0.1)
	assert_float(_player.velocity.y).is_greater(0.0)


func test_up_slash_hits_above_and_not_in_front() -> void:
	var above := _enemy(Vector2(0.0, -20.0))
	var front := _enemy(Vector2(24.0, 0.0))
	MouseAim.aim(_player, Vector2.UP)
	await _arena.wait(0.05)
	_player.call("attack")
	await _arena.wait(0.15)
	assert_int(above._health).is_equal(above.max_health - 1)
	assert_int(front._health).is_equal(front.max_health)


func test_side_slash_pushes_the_player_back() -> void:
	_enemy(Vector2(16.0, 0.0))
	await _arena.wait(0.05)
	_player.call("attack")
	await _arena.wait(0.2)
	assert_float(_player.position.x).is_between(-10.0, -1.0)


func test_hit_stop_ends_even_if_the_player_is_freed() -> void:
	_player.call("take_damage", 1)
	assert_float(Engine.time_scale).is_less(1.0)
	_player.free()
	await get_tree().create_timer(0.3, true, false, true).timeout
	assert_float(Engine.time_scale).is_equal(1.0)


func test_a_longer_hit_stop_outlasts_a_shorter_one() -> void:
	VFXManager.hit_stop(0.05)
	VFXManager.hit_stop(0.3)
	await get_tree().create_timer(0.15, true, false, true).timeout
	assert_float(Engine.time_scale).is_less(1.0)
	await get_tree().create_timer(0.4, true, false, true).timeout
	assert_float(Engine.time_scale).is_equal(1.0)


func test_dash_leaves_afterimages_that_fade() -> void:
	Input.action_press("dash")
	await _arena.wait(0.1)
	assert_int(_player.find_children("*", "Sprite2D", false, false).size()).is_greater(1)
	await _arena.wait(0.6)
	assert_int(_player.find_children("*", "Sprite2D", false, false).size()).is_equal(0)

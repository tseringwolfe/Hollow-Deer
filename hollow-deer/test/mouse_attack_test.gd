extends GdUnitTestSuite
## Simulated world-space mouse position and real physics queries.

const MouseAim := preload("res://test/support/mouse_aim.gd")
const PLAYER := preload("res://scenes/player.tscn")

class DamageTarget extends StaticBody2D:
	var hits := 0

	func take_damage(_amount: int) -> void:
		hits += 1

var _arena: TestArena
var _player: CharacterBody2D


func before_test() -> void:
	_arena = auto_free(TestArena.new())
	add_child(_arena)
	_arena.add_floor(-500, 500)
	_player = MouseAim.prepare(PLAYER.instantiate()) as CharacterBody2D
	_arena.add_child(_player)
	await _frames(3)
	# Control the damage window manually without sprite frame callbacks.
	_player.attack_uses_animation = true
	_player.animated_sprite.speed_scale = 0.0


func after_test() -> void:
	Input.action_release("look_up")
	Input.action_release("look_down")
	Input.action_release("attack")
	await _arena.wait_until(func() -> bool: return Engine.time_scale == 1.0)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame
	await get_tree().process_frame


func _target(at: Vector2, layer: int = 4) -> DamageTarget:
	var target := DamageTarget.new()
	target.collision_layer = layer
	target.collision_mask = 0
	var collider := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 2.0
	collider.shape = circle
	target.add_child(collider)
	_arena.add_child(target)
	target.global_position = at
	return target


func test_hitbox_orbits_at_fixed_distance_at_arbitrary_angles() -> void:
	_player.attack_distance = 19.0
	for degrees: float in [0.0, 27.0, 45.0, 90.0, 143.0, 180.0, 232.0, 270.0, 319.0]:
		var direction := Vector2.RIGHT.rotated(deg_to_rad(degrees))
		for distance: float in [50.0, 500.0]:
			MouseAim.aim(_player, direction, distance)
			await _frames(2)
			var box: Area2D = _player.get_node("MeleeHitBox")
			assert_vector(_player._attack_direction).is_equal_approx(direction, Vector2(0.001, 0.001))
			assert_float(box.position.distance_to(_player.ATTACK_ORIGIN)).is_equal_approx(19.0, 0.001)
			assert_vector(Vector2.RIGHT.rotated(box.rotation)).is_equal_approx(direction, Vector2(0.001, 0.001))


func test_cursor_at_aim_origin_preserves_previous_direction() -> void:
	var diagonal := Vector2(-1, -2).normalized()
	MouseAim.aim(_player, diagonal)
	await _frames(2)
	MouseAim.aim(_player, Vector2.ZERO)
	await _frames(2)
	assert_vector(_player._attack_direction).is_equal_approx(diagonal, Vector2(0.001, 0.001))


func test_world_mouse_aim_accounts_for_player_transform() -> void:
	_player.position.x = 73.0
	_player.scale = Vector2(1.5, 1.5)
	var direction := Vector2(2, -3).normalized()
	MouseAim.aim(_player, direction)
	await _frames(2)
	assert_vector(_player._attack_direction).is_equal_approx(direction, Vector2(0.001, 0.001))


func test_active_swing_follows_mouse_and_only_hits_one_target() -> void:
	var origin: Vector2 = _player.to_global(_player.ATTACK_ORIGIN)
	var left := _target(origin + Vector2(-20, 0))
	var right := _target(origin + Vector2(20, 0))
	var far := _target(origin + Vector2(100, 0))
	var world_body := _target(origin + Vector2(-20, 0), 1)
	await _frames(2)
	MouseAim.aim(_player, Vector2.RIGHT)
	_player.fire1.execute(_player)
	await _frames(2)
	assert_int(left.hits + right.hits).is_equal(0) # Windup.
	MouseAim.aim(_player, Vector2.LEFT)
	_player.begin_attack_window()
	await _frames(2)
	assert_int(left.hits).is_equal(1)
	assert_int(right.hits).is_equal(0)
	MouseAim.aim(_player, Vector2.RIGHT)
	await _frames(3)
	assert_int(right.hits).is_equal(0) # Aiming at another body cannot grant another hit.
	assert_int(far.hits + world_body.hits).is_equal(0)
	var box := _player.get_node("MeleeHitBox")
	var slash := box.get_child(1) as Node2D
	assert_object(slash).is_not_null()
	assert_vector(slash.global_position).is_equal_approx(box.global_position, Vector2(0.001, 0.001))
	assert_float(slash.global_rotation).is_equal_approx(box.global_rotation, 0.001)


func test_short_swing_hits_after_immediate_mouse_direction_change() -> void:
	var origin: Vector2 = _player.to_global(_player.ATTACK_ORIGIN)
	var left := _target(origin + Vector2(-20, 0))
	var right := _target(origin + Vector2(20, 0))
	await _frames(2)
	MouseAim.aim(_player, Vector2.RIGHT)
	await _frames(2)
	_player.attack_uses_animation = false
	_player.attack_active_duration = 0.01
	MouseAim.aim(_player, Vector2.LEFT)
	_player.fire1.execute(_player)
	await _frames(2)
	assert_int(left.hits).is_equal(1)
	assert_int(right.hits).is_equal(0)
	assert_bool(_player._attacking).is_false()


func test_keyboard_look_actions_do_not_override_mouse_aim() -> void:
	MouseAim.aim(_player, Vector2(2, -1).normalized())
	Input.action_press("look_up")
	Input.action_press("look_down")
	_player.fire1.execute(_player)
	await _frames(2)
	assert_vector(_player._attack_direction).is_equal_approx(Vector2(2, -1).normalized(), Vector2(0.001, 0.001))


func test_diagonal_hits_bounce_only_inside_the_downward_cone() -> void:
	for direction: Vector2 in [Vector2(0.6, 0.8), Vector2(0.8, 0.6), Vector2(-0.6, 0.8), Vector2(0.6, -0.8)]:
		_player.finish_attack()
		_player._attack_cooldown_left = 0.0
		_player._recoil_left = 0.0
		_player.position = Vector2(800, -100)
		_player.velocity = Vector2.ZERO
		await _frames(2)
		_player._can_air_dash = false
		var origin: Vector2 = _player.to_global(_player.ATTACK_ORIGIN)
		var target := _target(origin + direction * 20.0)
		var outside := _target(origin + direction.orthogonal() * 35.0)
		await _frames(1)
		MouseAim.aim(_player, direction)
		_player.fire1.execute(_player)
		_player.begin_attack_window()
		await _frames(2)
		assert_int(target.hits).is_equal(1)
		assert_int(outside.hits).is_equal(0)
		assert_bool(_player._can_air_dash).is_equal(direction.y > 0.7)
		if direction.y > 0.7:
			assert_float(_player.velocity.y).is_less(0.0)
		elif absf(direction.x) > 0.7:
			assert_float(_player._recoil_direction).is_equal(-signf(direction.x))
		target.queue_free()
		outside.queue_free()
		await _arena.wait_until(func() -> bool: return Engine.time_scale == 1.0)


func test_grounded_downward_hit_does_not_bounce() -> void:
	var bounces := [0]
	_player.bounced.connect(func() -> void: bounces[0] += 1)
	var origin: Vector2 = _player.to_global(_player.ATTACK_ORIGIN)
	var target := _target(origin + Vector2(0, 20))
	await _frames(2)
	assert_bool(_player.is_on_floor()).is_true()
	MouseAim.aim(_player, Vector2.DOWN)
	_player.fire1.execute(_player)
	_player.begin_attack_window()
	await _frames(2)
	assert_int(target.hits).is_equal(1)
	assert_int(bounces[0]).is_equal(0)


func test_prepare_preserves_serialized_player_properties() -> void:
	var player := auto_free(PLAYER.instantiate()) as CharacterBody2D
	assert_bool(player.attack_uses_animation).is_true() # The shipped scene setting.
	player.attack_damage = 7
	player.attack_distance = 21.0
	player.dash_speed = 375.0
	player.max_health = 9
	MouseAim.prepare(player)
	assert_bool(player.attack_uses_animation).is_true()
	assert_int(player.attack_damage).is_equal(7)
	assert_float(player.attack_distance).is_equal(21.0)
	assert_float(player.dash_speed).is_equal(375.0)
	assert_int(player.max_health).is_equal(9)
	# An intentional override belongs after prepare(), not before replacement.
	player.attack_uses_animation = false
	assert_bool(player.attack_uses_animation).is_false()

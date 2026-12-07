extends GdUnitTestSuite

const MouseAim := preload("res://test/support/mouse_aim.gd")

func test_player_scene_loads() -> void:
	var runner := scene_runner("res://scenes/player.tscn")
	assert_object(runner.scene()).is_not_null()

# Wait for completed physics updates before checking movement.
func _wait_physics_frames(count: int) -> void:
	for frame in range(count):
		await get_tree().physics_frame
	await get_tree().process_frame


func test_move_right() -> void:
	var runner := scene_runner(auto_free(MouseAim.prepare(load("res://scenes/test_level.tscn").instantiate())))
	var player := runner.scene().get_node("Player") as CharacterBody2D
	await _wait_physics_frames(3)

	var starting_x := player.position.x

	runner.simulate_action_press("move_right")
	await _wait_physics_frames(10)
	runner.simulate_action_release("move_right")

	assert_float(player.position.x).is_greater(starting_x)


func test_move_left() -> void:
	var runner := scene_runner(auto_free(MouseAim.prepare(load("res://scenes/test_level.tscn").instantiate())))
	var player := runner.scene().get_node("Player") as CharacterBody2D
	await _wait_physics_frames(3)

	var starting_x := player.position.x

	runner.simulate_action_press("move_left")
	await _wait_physics_frames(10)
	runner.simulate_action_release("move_left")

	assert_float(player.position.x).is_less(starting_x)


func test_releasing_movement_stops_player() -> void:
	var runner := scene_runner(auto_free(MouseAim.prepare(load("res://scenes/test_level.tscn").instantiate())))
	var player := runner.scene().get_node("Player") as CharacterBody2D
	await _wait_physics_frames(3)

	runner.simulate_action_press("move_right")
	await _wait_physics_frames(10)
	runner.simulate_action_release("move_right")
	await _wait_physics_frames(3)

	var stopped_x := player.position.x
	await _wait_physics_frames(5)

	assert_float(player.velocity.x).is_equal_approx(0.0, 0.001)
	assert_float(player.position.x).is_equal_approx(stopped_x, 0.01)


func test_jump_from_floor() -> void:
	var runner := scene_runner(auto_free(MouseAim.prepare(load("res://scenes/test_level.tscn").instantiate())))
	var player := runner.scene().get_node("Player") as CharacterBody2D
	await _wait_physics_frames(3)

	assert_bool(player.is_on_floor()).is_true()
	var starting_y := player.position.y

	runner.simulate_action_press("jump")
	await _wait_physics_frames(3)
	runner.simulate_action_release("jump")

	assert_float(player.velocity.y).is_less(0.0)
	assert_float(player.position.y).is_less(starting_y)
	assert_bool(player.is_on_floor()).is_false()


func test_cannot_jump_again_in_midair() -> void:
	var runner := scene_runner(auto_free(MouseAim.prepare(load("res://scenes/test_level.tscn").instantiate())))
	var player := runner.scene().get_node("Player") as CharacterBody2D
	await _wait_physics_frames(3)

	runner.simulate_action_press("jump")
	await _wait_physics_frames(3)
	runner.simulate_action_release("jump")
	await _wait_physics_frames(3)

	assert_bool(player.is_on_floor()).is_false()
	assert_bool(player.is_on_wall()).is_false()
	var velocity_before_second_press := player.velocity.y

	runner.simulate_action_press("jump")
	await _wait_physics_frames(2)
	runner.simulate_action_release("jump")

	# Gravity should keep increasing Y velocity instead of resetting the jump.
	assert_float(player.velocity.y).is_greater(
		velocity_before_second_press
	)


func test_player_lands_after_jumping() -> void:
	var runner := scene_runner(auto_free(MouseAim.prepare(load("res://scenes/test_level.tscn").instantiate())))
	var player := runner.scene().get_node("Player") as CharacterBody2D
	await _wait_physics_frames(3)

	var starting_y := player.position.y

	runner.simulate_action_press("jump")
	await _wait_physics_frames(3)
	runner.simulate_action_release("jump")
	await _wait_physics_frames(90)

	assert_bool(player.is_on_floor()).is_true()
	assert_float(player.position.y).is_equal_approx(starting_y, 0.1)
	
func _place_player_against_wall(runner: GdUnitSceneRunner) -> CharacterBody2D:
	var player := runner.scene().get_node("Player") as CharacterBody2D

	var wall := runner.scene().get_node("Wall") as StaticBody2D
	player.global_position = wall.global_position + Vector2(-15, -50)
	player.velocity = Vector2.ZERO

	runner.simulate_action_press("move_right")
	await _wait_physics_frames(6)

	return player


func test_wall_cling_briefly_stops_falling() -> void:
	var runner := scene_runner(auto_free(MouseAim.prepare(load("res://scenes/test_level.tscn").instantiate())))
	var player := await _place_player_against_wall(runner)

	assert_bool(player.is_on_wall_only()).is_true()

	await _wait_physics_frames(2)
	var vertical_velocity := player.velocity.y
	runner.simulate_action_release("move_right")

	assert_float(vertical_velocity).is_equal_approx(0.0, 0.001)


func test_wall_cling_transitions_to_slide() -> void:
	var runner := scene_runner(auto_free(MouseAim.prepare(load("res://scenes/test_level.tscn").instantiate())))
	var player := await _place_player_against_wall(runner)

	assert_bool(player.is_on_wall_only()).is_true()

	var slide_frames := int(ceil(
		0.5 * Engine.physics_ticks_per_second
	))
	await _wait_physics_frames(slide_frames)

	var still_on_wall := player.is_on_wall_only()
	var first_slide_velocity := player.velocity.y

	var observation_frames := 6
	await _wait_physics_frames(observation_frames)

	var second_slide_velocity := player.velocity.y
	var remained_on_wall := player.is_on_wall_only()
	runner.simulate_action_release("move_right")

	var elapsed_time := (
		float(observation_frames) / Engine.physics_ticks_per_second
	)
	var expected_velocity: float = (
		first_slide_velocity + player.WALL_SLIDE_ACCELERATION * elapsed_time
	)
	var tolerance: float = (
		2.0 * player.WALL_SLIDE_ACCELERATION / Engine.physics_ticks_per_second
	)

	assert_bool(still_on_wall).is_true()
	assert_bool(remained_on_wall).is_true()
	assert_float(first_slide_velocity).is_greater(0.0)
	assert_float(second_slide_velocity).is_equal_approx(
		expected_velocity, tolerance
	)


func test_wall_jump_pushes_up_and_away() -> void:
	var runner := scene_runner(auto_free(MouseAim.prepare(load("res://scenes/test_level.tscn").instantiate())))
	var player := await _place_player_against_wall(runner)

	assert_bool(player.is_on_wall_only()).is_true()
	var starting_position := player.position

	# Continue holding toward the wall while jumping.
	runner.simulate_action_press("jump")
	await _wait_physics_frames(2)

	runner.simulate_action_release("jump")
	runner.simulate_action_release("move_right")

	# The wall is on the right, so jumping away means moving left.
	assert_float(player.velocity.x).is_less(0.0)
	assert_float(player.velocity.y).is_less(0.0)
	assert_float(player.position.x).is_less(starting_position.x)
	assert_float(player.position.y).is_less(starting_position.y)


# Use actual enemy collision shapes and damage interfaces, with AI frozen so
# knockback/attacks do not change the geometry under test.
func _melee_target(parent: Node, origin: Vector2, wolf: bool = false) -> CharacterBody2D:
	var path := "res://scenes/actors/bosses/wolf.tscn" if wolf else "res://scenes/actors/enemies/enemy_base.tscn"
	var target: CharacterBody2D = load(path).instantiate()
	parent.add_child(target)
	target.global_position = origin
	target.set_physics_process(false)
	return target


func test_melee_geometry_single_target_and_cooldown() -> void:
	var runner := scene_runner(auto_free(MouseAim.prepare(load("res://scenes/test_level.tscn").instantiate())))
	var player = runner.scene().get_node("Player")
	await _wait_physics_frames(3)
	MouseAim.aim(player, Vector2.RIGHT)
	var front := _melee_target(runner.scene(), player.global_position + Vector2(16, 0))
	var second := _melee_target(runner.scene(), player.global_position + Vector2(22, 0))
	var behind := _melee_target(runner.scene(), player.global_position + Vector2(-16, 0))
	var far := _melee_target(runner.scene(), player.global_position + Vector2(45, 0))
	var above := _melee_target(runner.scene(), player.global_position + Vector2(16, -40))
	await _wait_physics_frames(2)
	runner.simulate_action_press("attack")
	await _wait_physics_frames(2)
	runner.simulate_action_release("attack")
	player.attack() # Cannot restart an active swing.
	await _wait_physics_frames(10)
	assert_int(front._health + second._health).is_equal(5)
	assert_int(behind._health).is_equal(3)
	assert_int(far._health).is_equal(3)
	assert_int(above._health).is_equal(3)
	player.attack() # Active window has ended, cooldown has not.
	await _wait_physics_frames(2)
	assert_int(front._health + second._health).is_equal(5)
	await _wait_physics_frames(20)
	MouseAim.aim(player, Vector2.LEFT)
	player.attack()
	await _wait_physics_frames(10)
	assert_int(behind._health).is_equal(2)
	assert_int(front._health + second._health).is_equal(5)
	await _wait_physics_frames(20)
	MouseAim.aim(player, Vector2.RIGHT)
	player.attack()
	await _wait_physics_frames(10)
	assert_int(front._health + second._health).is_equal(4)


func test_melee_wolf_and_death_cancel() -> void:
	var runner := scene_runner(auto_free(MouseAim.prepare(load("res://scenes/test_level.tscn").instantiate())))
	var player = runner.scene().get_node("Player")
	await _wait_physics_frames(3)
	MouseAim.aim(player, Vector2.RIGHT)
	var wolf := _melee_target(runner.scene(), player.global_position + Vector2(24, 0), true) as WolfBoss
	wolf._target = player
	wolf._state = WolfBoss.State.RECOVER
	await _wait_physics_frames(2)
	player.attack()
	await _wait_physics_frames(10)
	assert_int(wolf.get_health()).is_equal(29)
	await _wait_physics_frames(25)
	player.attack()
	player.take_damage(player.max_health)
	await _wait_physics_frames(3)
	player.attack()
	await _wait_physics_frames(3)
	assert_int(wolf.get_health()).is_equal(29)


func test_melee_tracks_turning_and_targets_entering_active_window() -> void:
	var runner := scene_runner(auto_free(MouseAim.prepare(load("res://scenes/test_level.tscn").instantiate())))
	var player = runner.scene().get_node("Player")
	await _wait_physics_frames(3)
	var target := _melee_target(runner.scene(), player.global_position + Vector2(-50, 0))
	await _wait_physics_frames(2)
	MouseAim.aim(player, Vector2.RIGHT)
	player.attack()
	await _wait_physics_frames(2)
	target.global_position = player.global_position + Vector2(-16, 0)
	MouseAim.aim(player, Vector2.LEFT)
	runner.simulate_action_press("move_left")
	await _wait_physics_frames(8) # Allow the shipped attack animation windup.
	runner.simulate_action_release("move_left")
	assert_int(target._health).is_equal(2)
	assert_bool(player.get_node("AnimatedSprite2D").flip_h).is_false()


func test_melee_preserves_jump_and_dash() -> void:
	var runner := scene_runner(auto_free(MouseAim.prepare(load("res://scenes/test_level.tscn").instantiate())))
	var previous_scene := get_tree().current_scene
	get_tree().current_scene = runner.scene() # Dash VFX attach to the current scene.
	var player = runner.scene().get_node("Player")
	await _wait_physics_frames(3)
	player.attack()
	runner.simulate_action_press("jump")
	await _wait_physics_frames(2)
	runner.simulate_action_release("jump")
	assert_float(player.velocity.y).is_less(0.0)
	runner.simulate_action_press("move_left")
	runner.simulate_action_press("dash")
	await _wait_physics_frames(2)
	runner.simulate_action_release("dash")
	runner.simulate_action_release("move_left")
	assert_float(player.velocity.x).is_less(0.0)
	assert_float(player.velocity.y).is_equal_approx(0.0, 0.001)
	assert_bool(player.get_node("AnimatedSprite2D").flip_h).is_false()
	get_tree().current_scene = previous_scene


func test_animation_controls_window_and_recovery() -> void:
	var runner := scene_runner(auto_free(MouseAim.prepare(load("res://scenes/test_level.tscn").instantiate())))
	var player = runner.scene().get_node("Player")
	await _wait_physics_frames(3)
	MouseAim.aim(player, Vector2.RIGHT)
	player.attack_uses_animation = true
	# Freeze the sprite so only the manual window calls drive the swing.
	player.get_node("AnimatedSprite2D").speed_scale = 0.0
	var target := _melee_target(runner.scene(), player.global_position + Vector2(16, 0))
	await _wait_physics_frames(3)
	player.fire1.execute(player)
	await _wait_physics_frames(10)
	assert_int(target._health).is_equal(3) # Windup has no damage.
	player.begin_attack_window()
	await _wait_physics_frames(3)
	assert_int(target._health).is_equal(2)
	player.end_attack_window()
	player.begin_attack_window() # Reopening must not grant a second hit this swing.
	await _wait_physics_frames(25)
	assert_int(target._health).is_equal(2)
	player.fire1.execute(player) # Recovery still blocks another command.
	player.begin_attack_window()
	await _wait_physics_frames(3)
	assert_int(target._health).is_equal(2)
	player.finish_attack()
	player.fire1.execute(player)
	player.begin_attack_window()
	await _wait_physics_frames(3)
	assert_int(target._health).is_equal(1)
	player.finish_attack()

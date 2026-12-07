extends GdUnitTestSuite
## Level 1 (L03): layout, transitions, encounters and pits.

const Utils := preload("res://test/level_test_utils.gd")
const LEVEL_1 := "res://scenes/levels/level_1.tscn"
const LEVEL_2 := "res://scenes/levels/level_2.tscn"


func _wait_physics_frames(count: int) -> void:
	for frame in range(count):
		await get_tree().physics_frame
	await get_tree().process_frame


func _tiles(level: Node) -> TileMapLayer:
	return level.find_children("*", "TileMapLayer", true, false)[0] as TileMapLayer


func test_level_1_loads_with_required_nodes() -> void:
	var runner := scene_runner(LEVEL_1)
	var level := runner.scene()
	assert_object(level).is_not_null()
	for path: String in ["Player", "Enemies", "Hazards", "Checkpoints", "SpawnFromTutorial", "ExitToLevel2"]:
		assert_object(level.get_node_or_null(path)).override_failure_message(
			"Level 1 is missing %s" % path).is_not_null()


func test_exit_leads_to_level_2_spawn() -> void:
	var runner := scene_runner(LEVEL_1)
	var exit := runner.scene().get_node("ExitToLevel2") as LevelTransition
	assert_str(exit.target_scene).is_equal(LEVEL_2)
	assert_bool(ResourceLoader.exists(exit.target_scene)).is_true()

	var level_2: Node = load(LEVEL_2).instantiate()
	assert_object(level_2.find_child(String(exit.target_spawn), true, false)) \
			.override_failure_message("Level 2 has no spawn named %s" % exit.target_spawn) \
			.is_not_null()
	level_2.free()


func test_every_transition_targets_an_existing_scene() -> void:
	var runner := scene_runner(LEVEL_1)
	for node: Node in runner.scene().find_children("*", "LevelTransition", true, false):
		var transition := node as LevelTransition
		assert_bool(ResourceLoader.exists(transition.target_scene)) \
				.override_failure_message("%s targets missing scene %s" % [transition.name, transition.target_scene]) \
				.is_true()


func test_route_from_spawn_to_exit_is_not_sealed() -> void:
	var runner := scene_runner(LEVEL_1)
	var level := runner.scene()
	var spawn := level.get_node("SpawnFromTutorial") as Node2D
	var exit := level.get_node("ExitToLevel2") as Node2D
	assert_bool(Utils.has_open_path(_tiles(level), spawn.global_position, exit.global_position)) \
			.override_failure_message("No open tile route from SpawnFromTutorial to ExitToLevel2 (check the wall-jump shaft)") \
			.is_true()


func test_encounters_have_enemies_and_start_open() -> void:
	var runner := scene_runner(LEVEL_1)
	# EncounterTrigger disables barrier collision with set_deferred, so let it apply.
	await _wait_physics_frames(2)
	var encounters := runner.scene().find_children("*", "EncounterTrigger", true, false)
	assert_int(encounters.size()).is_greater(0)
	for node: Node in encounters:
		var encounter := node as EncounterTrigger
		assert_int(encounter.enemies.size()).override_failure_message(
			"%s has no enemies" % encounter.name).is_greater(0)
		assert_int(encounter.barriers.size()).override_failure_message(
			"%s has no barriers" % encounter.name).is_greater(0)
		for barrier: Node2D in encounter.barriers:
			assert_bool(Utils.barrier_is_open(barrier)).override_failure_message(
				"%s barrier %s should start open" % [encounter.name, barrier.name]).is_true()


func test_encounter_closes_then_opens_when_enemies_defeated() -> void:
	var runner := scene_runner(LEVEL_1)
	var encounter := runner.scene().find_children("*", "EncounterTrigger", true, false)[0] as EncounterTrigger
	await _wait_physics_frames(2)

	encounter.start()
	await _wait_physics_frames(2)
	assert_bool(encounter.is_active).is_true()
	for barrier: Node2D in encounter.barriers:
		assert_bool(Utils.barrier_is_closed(barrier)).is_true()

	for enemy: Node in encounter.enemies:
		if is_instance_valid(enemy):
			Utils.defeat(enemy)
	await _wait_physics_frames(2)

	assert_bool(encounter.is_completed).is_true()
	for barrier: Node2D in encounter.barriers:
		assert_bool(Utils.barrier_is_open(barrier)).is_true()


func test_falling_in_pit_respawns_player() -> void:
	var runner := scene_runner(LEVEL_1)
	var level := runner.scene()
	var player := level.get_node("Player") as CharacterBody2D
	var pits := level.get_node("Hazards").get_children().filter(func(n: Node) -> bool: return n is Area2D)
	assert_int(pits.size()).is_greater(0)
	var pit := pits[0] as Area2D
	var respawn := pit.get_node("Respawn") as Node2D
	await _wait_physics_frames(2)

	player.global_position = pit.global_position
	await _wait_physics_frames(4)

	assert_float(player.global_position.distance_to(respawn.global_position)).is_less(16.0)


## Runs right from before the dash gap and jumps at the edge. Returns whether it got across.
func _cross_dash_gap(player: CharacterBody2D, dashes: bool) -> bool:
	var crossed := false
	player.global_position = Vector2(170.0, 560.0)
	player.velocity = Vector2.ZERO
	await _wait_physics_frames(3)
	Input.action_press("move_right")
	for i in 90:
		await get_tree().physics_frame
		if player.position.x > 188.0:
			Input.action_press("jump")
		if dashes and player.velocity.y > -20.0 and not player.is_on_floor():
			Input.action_press("dash")
		if player.position.x > 290.0:
			crossed = true
			break
	for action: String in ["move_right", "jump", "dash"]:
		Input.action_release(action)
	await _wait_physics_frames(3)
	return crossed


func test_dash_gap_needs_the_dash_and_missing_it_costs_one_health() -> void:
	var runner := scene_runner(LEVEL_1)
	var player := runner.scene().get_node("Player") as CharacterBody2D
	var health: int = player.get("max_health")
	player.set("health", health) # It carries over from the last test.
	assert_bool(await _cross_dash_gap(player, false)).is_false()
	assert_int(player.get("health")).is_equal(health - 1)
	assert_bool(await _cross_dash_gap(player, true)).is_true()

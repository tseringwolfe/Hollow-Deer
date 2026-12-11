extends GdUnitTestSuite
## Debug menu (tools): warp list, god mode, and Wolf phase skipping.

const LEVEL_2 := "res://scenes/levels/level_2.tscn"


func _wait_physics_frames(count: int) -> void:
	for frame in range(count):
		await get_tree().physics_frame
	await get_tree().process_frame


func test_warp_list_starts_with_the_play_order() -> void:
	var scenes := DebugMenu.find_warp_scenes()
	assert_array(scenes.slice(0, 6)).contains_exactly([
		"res://scenes/ui/title_screen.tscn",
		"res://scenes/cutscenes/opening.tscn",
		"res://scenes/levels/tutorial.tscn",
		"res://scenes/levels/level_1.tscn",
		"res://scenes/levels/level_2.tscn",
		"res://scenes/cutscenes/ending.tscn",
	])


func test_warp_list_has_no_duplicates_or_helper_scenes() -> void:
	var scenes := DebugMenu.find_warp_scenes()
	for path: String in scenes:
		assert_int(scenes.count(path)).override_failure_message("%s listed twice" % path).is_equal(1)
		assert_bool(ResourceLoader.exists(path)).is_true()
	for skipped: String in DebugMenu.WARP_SKIP:
		assert_array(scenes).not_contains([skipped])


func test_god_mode_blocks_damage() -> void:
	var runner := scene_runner(LEVEL_2)
	var player := runner.scene().get_node("Player") as CharacterBody2D
	await _wait_physics_frames(2)
	var start: int = player.get("health")

	player.set("god_mode", true)
	player.call("take_damage", 1)
	assert_int(player.get("health")).is_equal(start)

	player.set("god_mode", false)
	player.call("take_damage", 1)
	assert_int(player.get("health")).is_equal(start - 1)


func test_skip_wolf_phase_walks_through_every_phase() -> void:
	var runner := scene_runner(LEVEL_2)
	var level := runner.scene()
	var wolf := level.get_node("Wolf") as WolfBoss
	var player := level.get_node("Player") as Node2D
	wolf.roar_time = 0.05
	await _wait_physics_frames(2)

	# Asleep before the fight: the skip does nothing.
	DebugMenu.skip_wolf_phase(wolf)
	assert_int(wolf.get_health()).is_equal(wolf.max_health)

	# Wake it up the same way the player walking into the arena does.
	wolf.get_node("%DetectionArea").body_entered.emit(player)
	await await_millis(200)

	DebugMenu.skip_wolf_phase(wolf)
	assert_int(wolf.get_phase()).is_equal(2)
	await await_millis(200)

	DebugMenu.skip_wolf_phase(wolf)
	assert_int(wolf.get_phase()).is_equal(3)
	await await_millis(200)

	DebugMenu.skip_wolf_phase(wolf)
	assert_int(wolf.get_health()).is_equal(0)

extends GdUnitTestSuite
## N02 in-level cutscenes: CutsceneDirector, its steps, and CutsceneTrigger.

const LEVEL_2 := "res://scenes/levels/level_2.tscn"


func before_test() -> void:
	CutsceneTrigger.reset_played()


func _wait_physics_frames(count: int) -> void:
	for frame in range(count):
		await get_tree().physics_frame
	await get_tree().process_frame


func _director(level: Node, steps: Array[CutsceneStep]) -> CutsceneDirector:
	var director := CutsceneDirector.new()
	director.time_scale = 20.0
	director.steps = steps
	level.add_child(director)
	return director


func test_steps_run_in_order() -> void:
	var runner := scene_runner(LEVEL_2)
	var level := runner.scene()
	await _wait_physics_frames(2)
	var first := WaitStep.new()
	var second := WaitStep.new()
	var director := _director(level, [first, second] as Array[CutsceneStep])
	var order: Array[CutsceneStep] = []
	director.step_started.connect(func(_i: int, step: CutsceneStep) -> void: order.append(step))
	await director.play()
	assert_array(order).contains_exactly([first, second])
	assert_bool(director.is_playing).is_false()


func test_freeze_holds_the_player_until_unfreeze() -> void:
	var runner := scene_runner(LEVEL_2)
	var level := runner.scene()
	await _wait_physics_frames(2)
	var player := level.get_node("Player") as CharacterBody2D
	var hold := WaitStep.new()
	hold.seconds = 2.0
	var director := _director(level, [FreezeActorsStep.new(), hold] as Array[CutsceneStep])
	director.play()
	await _wait_physics_frames(2)
	assert_bool(player.is_physics_processing()).is_false()
	await director.finished
	assert_bool(player.is_physics_processing()).is_true()


## The director cleans up even if the steps forget to, so a cutscene can't
## leave the player frozen or the camera stuck somewhere else.
func test_finish_restores_player_and_camera_without_cleanup_steps() -> void:
	var runner := scene_runner(LEVEL_2)
	var level := runner.scene()
	await _wait_physics_frames(2)
	var player := level.get_node("Player") as CharacterBody2D
	var player_cam := player.get_node("Camera2D") as Camera2D
	var shot := CameraShotStep.new()
	shot.target = ^"Wolf"
	var director := _director(level, [FreezeActorsStep.new(), shot] as Array[CutsceneStep])
	await director.play()
	await _wait_physics_frames(1)
	assert_bool(player.is_physics_processing()).is_true()
	assert_object(level.get_viewport().get_camera_2d()).is_same(player_cam)


func test_spawned_node_can_be_targeted_by_key() -> void:
	var runner := scene_runner(LEVEL_2)
	var level := runner.scene()
	await _wait_physics_frames(2)
	var spawn := SpawnSceneStep.new()
	spawn.scene = preload("res://scenes/components/antler_pickup.tscn")
	spawn.at = ^"AntlerDropSpot"
	spawn.properties = {"drop_time": 0.05}
	spawn.spawn_key = &"antlers"
	var land := WaitForSignalStep.new()
	land.source = ^"antlers"
	land.signal_name = &"landed"
	var director := _director(level, [spawn, land] as Array[CutsceneStep])
	await director.play()
	var antlers := director.resolve(^"antlers") as AntlerPickup
	assert_object(antlers).is_not_null()
	assert_float(antlers.drop_time).is_equal(0.05)


func test_wolf_intro_plays_once_and_does_not_wake_the_wolf() -> void:
	var runner := scene_runner(LEVEL_2)
	var level := runner.scene()
	var director := level.get_node("%WolfIntroCutscene") as CutsceneDirector
	director.time_scale = 20.0
	var wolf := level.get_node("Wolf") as WolfBoss
	var woke := [false]
	wolf.fight_started.connect(func() -> void: woke[0] = true)
	var plays := [0]
	director.started.connect(func() -> void: plays[0] += 1)
	await _wait_physics_frames(2)

	var player := level.get_node("Player") as CharacterBody2D
	var trigger := level.get_node("WolfIntroTrigger") as Node2D
	player.global_position = trigger.global_position
	await _wait_physics_frames(3)
	assert_int(plays[0]).is_equal(1)
	await director.finished
	assert_bool(woke[0]).override_failure_message("The intro woke the Wolf").is_false()

	# Walking back through (or a reload after dying) doesn't replay it this run.
	player.global_position = trigger.global_position + Vector2(-40, 0)
	await _wait_physics_frames(3)
	player.global_position = trigger.global_position
	await _wait_physics_frames(3)
	assert_int(plays[0]).is_equal(1)

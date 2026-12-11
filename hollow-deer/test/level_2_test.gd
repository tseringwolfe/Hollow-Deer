extends GdUnitTestSuite
## Level 2 (L04) and the Wolf defeat antler drop (W05).

const Utils := preload("res://test/level_test_utils.gd")
const LEVEL_2 := "res://scenes/levels/level_2.tscn"


func _wait_physics_frames(count: int) -> void:
	for frame in range(count):
		await get_tree().physics_frame
	await get_tree().process_frame


func _tiles(level: Node) -> TileMapLayer:
	return level.find_children("*", "TileMapLayer", true, false)[0] as TileMapLayer


## Shortens the drop cutscene so the tests run quickly.
## The drop is now a CutsceneDirector built from steps, so this speeds up the
## director and gives this level its own copy of the spawn step with a quick fall.
func _speed_up_cutscene(level: Node) -> void:
	level.set("antler_drop_delay", 0.05)
	var director := level.get_node("%AntlerDropCutscene") as CutsceneDirector
	director.time_scale = 20.0
	var steps := director.steps.duplicate()
	for i: int in steps.size():
		if steps[i] is SpawnSceneStep:
			var spawn := (steps[i] as SpawnSceneStep).duplicate() as SpawnSceneStep
			spawn.properties = spawn.properties.merged({"drop_time": 0.1}, true)
			steps[i] = spawn
	director.steps = steps


func _wait_for_antlers(level: Node, timeout_ms: int = 3000) -> AntlerPickup:
	var waited := 0
	while waited < timeout_ms:
		var found := level.find_children("*", "AntlerPickup", true, false)
		if not found.is_empty():
			return found[0] as AntlerPickup
		await await_millis(20)
		waited += 20
	return null


func test_level_2_loads_with_required_nodes() -> void:
	var runner := scene_runner(LEVEL_2)
	var level := runner.scene()
	assert_object(level).is_not_null()
	for path: String in ["Player", "Wolf", "SpawnFromLevel1", "AntlerDropSpot", "ArenaEncounter", "Barriers/ArenaGate", "BossHealthBar"]:
		assert_object(level.get_node_or_null(path)).override_failure_message(
			"Level 2 is missing %s" % path).is_not_null()


func test_route_from_spawn_to_arena_is_not_sealed() -> void:
	var runner := scene_runner(LEVEL_2)
	var level := runner.scene()
	var spawn := level.get_node("SpawnFromLevel1") as Node2D
	var drop := level.get_node("AntlerDropSpot") as Node2D
	assert_bool(Utils.has_open_path(_tiles(level), spawn.global_position, drop.global_position)) \
			.override_failure_message("No open tile route from SpawnFromLevel1 to the arena") \
			.is_true()


func test_arena_encounter_includes_wolf_and_gate() -> void:
	var runner := scene_runner(LEVEL_2)
	var level := runner.scene()
	# EncounterTrigger disables barrier collision with set_deferred, so let it apply.
	await _wait_physics_frames(2)
	var encounter := level.get_node("ArenaEncounter") as EncounterTrigger
	assert_array(encounter.enemies).contains([level.get_node("Wolf")])
	assert_array(encounter.barriers).contains([level.get_node("Barriers/ArenaGate")])
	assert_bool(Utils.barrier_is_open(level.get_node("Barriers/ArenaGate"))).is_true()


func test_arena_gate_opens_after_wolf_and_grunts_defeated() -> void:
	var runner := scene_runner(LEVEL_2)
	var level := runner.scene()
	_speed_up_cutscene(level)
	var encounter := level.get_node("ArenaEncounter") as EncounterTrigger
	var gate := level.get_node("Barriers/ArenaGate") as Node2D
	await _wait_physics_frames(2)

	encounter.start()
	await _wait_physics_frames(2)
	assert_bool(Utils.barrier_is_closed(gate)).is_true()

	for enemy: Node in encounter.enemies:
		if is_instance_valid(enemy) and enemy != level.get_node("Wolf"):
			Utils.defeat(enemy)
	await _wait_physics_frames(2)
	assert_bool(Utils.barrier_is_closed(gate)).override_failure_message(
		"Gate opened before the Wolf was defeated").is_true()

	(level.get_node("Wolf") as WolfBoss).died.emit()
	await _wait_physics_frames(2)
	assert_bool(Utils.barrier_is_open(gate)).is_true()


func test_wolf_defeat_drops_antlers_at_drop_spot() -> void:
	var runner := scene_runner(LEVEL_2)
	var level := runner.scene()
	_speed_up_cutscene(level)
	var defeated := [false]
	level.connect("wolf_defeated", func() -> void: defeated[0] = true)
	await _wait_physics_frames(2)

	(level.get_node("Wolf") as WolfBoss).died.emit()
	assert_bool(defeated[0]).is_true()

	var antlers := await _wait_for_antlers(level)
	assert_object(antlers).override_failure_message("No antlers spawned after the Wolf died").is_not_null()
	var drop := level.get_node("AntlerDropSpot") as Node2D
	assert_vector(antlers.global_position).is_equal_approx(drop.global_position, Vector2(0.5, 0.5))


func test_antlers_cannot_be_collected_during_cutscene() -> void:
	var runner := scene_runner(LEVEL_2)
	var level := runner.scene()
	_speed_up_cutscene(level)
	# Real-time camera moves and hold, so the cutscene is still running after the landing.
	(level.get_node("%AntlerDropCutscene") as CutsceneDirector).time_scale = 1.0
	var player := level.get_node("Player") as CharacterBody2D
	var recovered := [false]
	level.connect("antlers_recovered", func() -> void: recovered[0] = true)
	await _wait_physics_frames(2)

	# Stand on the drop spot for the whole cutscene.
	player.global_position = (level.get_node("AntlerDropSpot") as Node2D).global_position + Vector2(0, -6)
	(level.get_node("Wolf") as WolfBoss).died.emit()
	var antlers := await _wait_for_antlers(level)
	await antlers.landed
	await _wait_physics_frames(3)

	assert_bool(player.is_physics_processing()).override_failure_message(
		"Player should be frozen during the drop cutscene").is_false()
	assert_bool(recovered[0]).override_failure_message(
		"Antlers were collected before the cutscene ended").is_false()


func test_antlers_collected_after_cutscene_emits_recovered() -> void:
	var runner := scene_runner(LEVEL_2)
	var level := runner.scene()
	_speed_up_cutscene(level)
	var player := level.get_node("Player") as CharacterBody2D
	var recovered := [false]
	level.connect("antlers_recovered", func() -> void: recovered[0] = true)
	await _wait_physics_frames(2)

	(level.get_node("Wolf") as WolfBoss).died.emit()
	var antlers := await _wait_for_antlers(level)
	# Wait for control to come back to the player.
	var waited := 0
	while not player.is_physics_processing() and waited < 3000:
		await await_millis(20)
		waited += 20
	assert_bool(player.is_physics_processing()).is_true()

	player.global_position = antlers.global_position + Vector2(0, -6)
	await _wait_physics_frames(4)
	assert_bool(recovered[0]).is_true()


func test_player_death_mid_fight_resets_wolf() -> void:
	var runner := scene_runner(LEVEL_2)
	var level := runner.scene()
	var wolf := level.get_node("Wolf") as WolfBoss
	var player := level.get_node("Player")
	# Keep this fake fight out of the real playtest log.
	(level.get_node("PlaytestLogger") as PlaytestLogger).enabled = false
	var resets := [0]
	wolf.fight_reset.connect(func() -> void: resets[0] += 1)
	await _wait_physics_frames(2)

	wolf._on_detection_area_body_entered(player)
	player.emit_signal("died")
	assert_int(resets[0]).is_equal(1)
	assert_int(wolf.get_health()).is_equal(wolf.max_health)
	assert_int(wolf.get_phase()).is_equal(1)

	# The Wolf is asleep again, so a second death signal changes nothing.
	player.emit_signal("died")
	assert_int(resets[0]).is_equal(1)


func test_player_death_before_fight_leaves_wolf_alone() -> void:
	var runner := scene_runner(LEVEL_2)
	var level := runner.scene()
	var wolf := level.get_node("Wolf") as WolfBoss
	var resets := [0]
	wolf.fight_reset.connect(func() -> void: resets[0] += 1)
	await _wait_physics_frames(2)

	level.get_node("Player").emit_signal("died")

	assert_int(resets[0]).is_equal(0)

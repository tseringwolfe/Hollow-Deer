extends GdUnitTestSuite
## Plays the tutorial's rooms with real input, to check that each move gets you
## through and that you can't get through without it.

const MouseAim := preload("res://test/support/mouse_aim.gd")

const TUTORIAL := "res://scenes/levels/tutorial.tscn"
const LevelUtils := preload("res://test/level_test_utils.gd")
const ACTIONS: Array[String] = ["jump", "dash", "attack", "interact", "look_up", "look_down", "move_left", "move_right"]
const DASH_LEDGE := Vector2(440.0, 288.0)
const BOUNCE_LEDGE := Vector2(1300.0, 192.0)

var _level: Node2D
var _player: CharacterBody2D


func before_test() -> void:
	_level = scene_runner(auto_free(MouseAim.prepare(load(TUTORIAL).instantiate()))).scene() as Node2D
	_player = _level.get_node("Player") as CharacterBody2D
	await _frames(3)


func after_test() -> void:
	for action in ACTIONS:
		Input.action_release(action)
	get_tree().paused = false
	Engine.time_scale = 1.0


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _place(at: Vector2) -> void:
	_player.global_position = at
	_player.velocity = Vector2.ZERO
	await _frames(3)


## Runs right from the dash room and jumps at the edge. Returns whether it got across.
func _cross_dash_pit(dashes: bool) -> bool:
	await _place(DASH_LEDGE)
	Input.action_press("move_right")
	for i in 120:
		await get_tree().physics_frame
		if _player.position.x > 476.0:
			Input.action_press("jump")
		if dashes and _player.velocity.y > -20.0 and not _player.is_on_floor():
			Input.action_press("dash")
		if _player.position.x > 580.0 and _player.is_on_floor():
			return true
	return false


func _cross_bounce_pit(slashes: bool, dashes: bool) -> bool:
	_level.get_node("BounceDemo").set_process(false)
	(_level.get_node("Zones/BounceZone") as Area2D).set_deferred("monitoring", false)
	await _place(BOUNCE_LEDGE)
	Input.action_press("move_right")
	for i in 240:
		await get_tree().physics_frame
		if _player.position.x > 1340.0:
			Input.action_press("jump")
		if dashes and _player.velocity.y > -20.0 and not _player.is_on_floor():
			Input.action_press("dash")
		if slashes and not _player.is_on_floor() and _player.velocity.y >= 0.0:
			for crystal: Node2D in _level.get_node("BounceCrystals").get_children():
				if absf(crystal.position.x - _player.position.x) < 12.0:
					MouseAim.aim(_player, Vector2.DOWN)
					_player.call("attack")
		if _player.position.x > 1540.0 and _player.is_on_floor():
			return true
	return false


func test_start_and_opening_lead_here_and_exit_leads_to_level_1() -> void:
	var title := load("res://scripts/ui/title_screen.gd") as GDScript
	assert_str(title.get_script_constant_map()["OPENING_SCENE"]).is_equal("res://scenes/cutscenes/opening.tscn")
	var opening := (load("res://scenes/cutscenes/opening.tscn") as PackedScene).instantiate() as CutscenePlayer
	assert_str(opening.next_scene).is_equal(TUTORIAL)
	assert_object(_level.find_child(String(opening.next_spawn))).is_not_null()
	opening.free()
	var exit := _level.get_node("ExitToLevel1") as LevelTransition
	var level_1 := (load(exit.target_scene) as PackedScene).instantiate()
	assert_object(level_1.find_child(String(exit.target_spawn))).is_not_null()
	level_1.free()


func test_route_is_not_sealed() -> void:
	assert_bool(LevelUtils.has_open_path(_level.get_node("Tiles"),
			_player.global_position + Vector2(0.0, -8.0),
			(_level.get_node("ExitToLevel1") as Node2D).global_position)).is_true()


func test_dash_pit_needs_the_dash() -> void:
	assert_bool(await _cross_dash_pit(false)).is_false()
	for action in ACTIONS:
		Input.action_release(action)
	assert_bool(await _cross_dash_pit(true)).is_true()


func test_bounce_pit_is_crossed_by_bouncing() -> void:
	assert_bool(await _cross_bounce_pit(true, false)).is_true()


func test_bounce_pit_cannot_be_jumped_and_dashed() -> void:
	assert_bool(await _cross_bounce_pit(false, true)).is_false()


func test_wall_shaft_can_be_climbed() -> void:
	await _place(Vector2(780.0, 288.0))
	Input.action_press("move_right")
	for i in 600:
		await get_tree().physics_frame
		# Press jump again every third of a second.
		if i % 20 == 0:
			Input.action_press("jump")
		elif i % 20 == 18:
			Input.action_release("jump")
		if _player.position.x > 805.0 and _player.is_on_floor():
			break
	assert_float(_player.position.y).is_equal_approx(192.0, 2.0)


func test_spikes_send_the_player_back_unhurt() -> void:
	var health: int = _player.get("health")
	await _place(Vector2(528.0, 300.0))
	await _frames(20)
	assert_float(_player.position.x).is_less(480.0)
	assert_int(_player.get("health")).is_equal(health)


func test_slime_gate_opens_when_the_slime_dies() -> void:
	var gate := _level.get_node("SlimeGate") as Node2D
	(_level.get_node("Slime") as EnemyBase).set_physics_process(false)
	await _place(Vector2(880.0, 192.0))
	await _frames(3)
	assert_bool(LevelUtils.barrier_is_closed(gate)).is_true()
	LevelUtils.defeat(_level.get_node("Slime"))
	await _frames(3)
	assert_bool(LevelUtils.barrier_is_open(gate)).is_true()


func test_up_slash_opens_the_door_but_a_side_slash_cannot_reach() -> void:
	for up: bool in [false, true]:
		await _place(Vector2(1146.0, 192.0))
		Input.action_press("jump")
		for i in 40:
			await get_tree().physics_frame
			if _player.velocity.y > -60.0:
				MouseAim.aim(_player, Vector2.UP if up else Vector2.RIGHT)
				_player.call("attack")
		Input.action_release("jump")
		await _frames(60)
		assert_bool(_level.has_node("Door")).is_equal(not up)


func test_prompt_shows_then_finishes_when_the_move_is_done() -> void:
	var zone := _level.get_node("Zones/DashZone") as TutorialZone
	await _place(DASH_LEDGE)
	await _frames(3)
	assert_object(_level.get("_zone")).is_same(zone)
	Input.action_press("dash")
	await _frames(3)
	assert_bool(zone.is_done).is_true()


func test_move_jump_and_climb_prompts_finish_only_once_done() -> void:
	# Each: zone, where it's still showing, where it's done.
	for case: Array in [
		["JumpZone", Vector2(230.0, 320.0), Vector2(300.0, 288.0)],
		["WallZone", Vector2(720.0, 288.0), Vector2(815.0, 192.0)],
	]:
		var zone := _level.get_node("Zones/" + str(case[0])) as TutorialZone
		await _place(case[1])
		await _frames(5)
		assert_object(_level.get("_zone")).is_same(zone)
		assert_bool(zone.is_done).is_false()
		await _place(case[2])
		await _frames(5)
		assert_bool(zone.is_done).is_true()
	var move := _level.get_node("Zones/MoveZone") as TutorialZone
	await _place(Vector2(40.0, 336.0))
	await _frames(5)
	assert_bool(move.is_done).is_false()
	Input.action_press("move_right")
	await _frames(5)
	assert_bool(move.is_done).is_true()


func test_bounce_prompt_needs_a_down_slash() -> void:
	var zone := _level.get_node("Zones/BounceZone") as TutorialZone
	var crystal := _level.get_node("BounceCrystals/Crystal2") as BounceCrystal
	for down: bool in [false, true]:
		# Beside the middle crystal, then above it.
		await _place(crystal.global_position + (Vector2(0.0, -22.0) if down else Vector2(-18.0, 0.0)))
		get_tree().paused = false # The demo opens on the way in.
		_level.set("_zone", zone)
		var hits := [0]
		crystal.struck.connect(func() -> void: hits[0] += 1)
		MouseAim.aim(_player, Vector2.DOWN if down else Vector2.RIGHT)
		_player.call("attack")
		await _frames(9) # Wait past the animation windup and a damage physics tick.
		assert_int(hits[0]).is_equal(1)
		assert_bool(zone.is_done).is_equal(down)
		await _frames(40)


func test_bounce_demo_pauses_once_and_closing_it_does_not_jump() -> void:
	await _place(Vector2(1270.0, 192.0))
	await _frames(3)
	var demo := _level.get_node("BounceDemo") as BounceDemo
	assert_bool(get_tree().paused).is_true()
	await get_tree().create_timer(1.0).timeout
	var press := InputEventAction.new()
	press.action = &"jump"
	press.pressed = true
	Input.parse_input_event(press)
	await get_tree().create_timer(0.3).timeout
	assert_bool(get_tree().paused).is_false()
	assert_bool(demo.visible).is_false()
	assert_bool(_player.is_on_floor()).is_true()
	Input.action_release("jump")
	await _place(Vector2(1150.0, 192.0))
	await _place(Vector2(1270.0, 192.0))
	await _frames(3)
	assert_bool(get_tree().paused).is_false()

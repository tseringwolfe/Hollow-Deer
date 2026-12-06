extends GdUnitTestSuite
## Tests for PlaytestLogger wired to the Wolf: one CSV row per attempt,
## with how it ended, phase times, and attacks used and landed.

const WOLF := "res://scenes/actors/bosses/wolf.tscn"
const LOGGER := "res://scenes/debug/playtest_logger.tscn"

var _arena: TestArena
var _wolf: WolfBoss
var _player: FakePlayer
var _logger: PlaytestLogger
var _path: String


func before_test() -> void:
	_path = "user://test_playtests/log_%d.csv" % Time.get_ticks_usec()
	_arena = auto_free(TestArena.new())
	add_child(_arena)
	_arena.add_floor(-300.0, 600.0)
	_wolf = _arena.spawn(WOLF, Vector2.ZERO) as WolfBoss
	_logger = (load(LOGGER) as PackedScene).instantiate() as PlaytestLogger
	_logger.log_path = _path
	_logger.tester = "test"
	_arena.add_child(_logger)
	_logger.track(_wolf)
	_player = _arena.add_player(Vector2(-250.0, 0.0))
	await _arena.wait(0.1)


func after_test() -> void:
	# Freeing the arena mid-fight would log a "quit" after this cleanup.
	if is_instance_valid(_logger):
		_logger.enabled = false
	if FileAccess.file_exists(_path):
		DirAccess.remove_absolute(_path)


func _start_fight(player_x: float = -100.0) -> void:
	_player.global_position.x = player_x
	await _arena.wait(_wolf.roar_time + 0.1)


## The CSV as one Dictionary per row, keyed by column name.
func _rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var file := FileAccess.open(_path, FileAccess.READ)
	if file == null:
		return rows
	var header := file.get_csv_line()
	while not file.eof_reached():
		var line := file.get_csv_line()
		if line.size() < header.size():
			continue
		var row := {}
		for i in header.size():
			row[header[i]] = line[i]
		rows.append(row)
	return rows


func test_writes_nothing_until_an_attempt_ends() -> void:
	await _start_fight()
	assert_bool(FileAccess.file_exists(_path)).is_false()


func test_logs_a_won_fight_with_the_hits_taken() -> void:
	await _start_fight(-25.0)
	await _arena.wait_until(func() -> bool: return not _player.hits.is_empty(), 4.0)
	_wolf.take_damage(_wolf.max_health)

	var rows := _rows()
	assert_array(rows).has_size(1)
	var row := rows[0]
	assert_str(row["result"]).is_equal("won")
	assert_str(row["tester"]).is_equal("test")
	assert_str(row["attempt"]).is_equal("1")
	assert_str(row["boss_health_left"]).is_equal("0")
	assert_str(row["phase_reached"]).is_equal("1")
	assert_int(int(row["hits_taken"])).is_equal(_player.hits.size())
	assert_int(int(row["phase1_hits"])).is_equal(_player.hits.size())
	var melee_hits := int(row["swipe_hits"]) + int(row["thrust_hits"])
	assert_int(melee_hits).is_equal(_player.hits.size())
	var melee_used := int(row["swipe_used"]) + int(row["thrust_used"])
	assert_int(melee_used).is_greater_equal(melee_hits)


func test_hits_rejected_by_invincibility_are_not_counted() -> void:
	await _start_fight()
	_player.invincible = true
	_wolf._deal_damage(_player, 1, WolfBoss.Attack.SWIPE)
	_player.invincible = false
	_wolf._deal_damage(_player, 1, WolfBoss.Attack.SWIPE)
	_wolf.take_damage(_wolf.max_health)

	var row := _rows()[0]
	assert_str(row["hits_taken"]).is_equal("1")
	assert_str(row["swipe_hits"]).is_equal("1")


func test_logs_a_killing_blow_from_the_real_player() -> void:
	var player: Node2D = (load("res://scenes/player.tscn") as PackedScene).instantiate()
	player.position = Vector2(-250.0, 0.0)
	_arena.add_child(player)
	player.connect("died", _wolf.reset_fight)
	await _start_fight()
	player.set("health", 1)
	_wolf._deal_damage(player, 1, WolfBoss.Attack.SWIPE)
	# Already dead, and the attempt is over.
	_wolf._deal_damage(player, 1, WolfBoss.Attack.SWIPE)

	var rows := _rows()
	assert_array(rows).has_size(1)
	assert_str(rows[0]["result"]).is_equal("reset")
	assert_str(rows[0]["swipe_hits"]).is_equal("1")


func test_logs_time_spent_in_each_phase() -> void:
	await _start_fight()
	await _arena.wait(0.5)
	_wolf.take_damage(11)
	await _arena.wait(_wolf.roar_time + 0.5)
	_wolf.take_damage(_wolf.max_health)

	var row := _rows()[0]
	assert_str(row["phase_reached"]).is_equal("2")
	# Phase 1 includes the opening roar.
	assert_float(float(row["phase1_seconds"])).is_greater(_wolf.roar_time + 0.3)
	assert_float(float(row["phase2_seconds"])).is_greater(_wolf.roar_time + 0.3)
	assert_float(float(row["phase3_seconds"])).is_equal(0.0)
	var total := float(row["phase1_seconds"]) + float(row["phase2_seconds"])
	assert_float(float(row["seconds"])).is_equal_approx(total, 0.15)


func test_a_reset_ends_the_attempt_and_the_retry_is_counted_separately() -> void:
	await _start_fight()
	_wolf.take_damage(12)
	_player.global_position.x = -250.0
	_wolf.reset_fight()
	# Let the detection area see the player leave before they walk back in.
	await _arena.wait(0.1)

	await _start_fight()
	_wolf.take_damage(_wolf.max_health)

	var rows := _rows()
	assert_array(rows).has_size(2)
	assert_str(rows[0]["result"]).is_equal("reset")
	assert_str(rows[0]["boss_health_left"]).is_equal("18")
	assert_str(rows[1]["result"]).is_equal("won")
	assert_str(rows[1]["attempt"]).is_equal("2")
	assert_str(rows[1]["session"]).is_equal(rows[0]["session"])


func test_closing_the_scene_mid_fight_logs_a_quit() -> void:
	await _start_fight()
	_logger.queue_free()
	await get_tree().process_frame

	var rows := _rows()
	assert_array(rows).has_size(1)
	assert_str(rows[0]["result"]).is_equal("quit")


func test_disabled_logger_writes_nothing() -> void:
	_logger.enabled = false
	await _start_fight()
	_wolf.take_damage(_wolf.max_health)
	assert_bool(FileAccess.file_exists(_path)).is_false()

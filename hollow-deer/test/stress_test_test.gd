extends GdUnitTestSuite
## Tests for StressTest: a short run of every stage writes a CSV with a header
## and one row per stage, in order, with numeric stats, and the Wolf reaches
## phase 3 without the player dying.

const SCENE := "res://scenes/debug/stress_test.tscn"
const STAGE_NAMES: Array[String] = ["baseline", "enemies", "wolf_p3", "vfx", "combined"]
const NUMERIC_COLUMNS: Array[String] = [
	"frames", "avg_fps", "avg_frame_ms", "p95_frame_ms", "p99_frame_ms",
	"worst_frame_ms", "avg_draw_calls", "max_nodes", "max_objects",
]

var _stress: StressTest
var _path: String


func before_test() -> void:
	_path = "user://test_perf/stress_%d.csv" % Time.get_ticks_usec()
	_stress = auto_free((load(SCENE) as PackedScene).instantiate()) as StressTest
	_stress.stage_seconds = 0.5
	_stress.warmup_seconds = 0.1
	_stress.enemy_count = 2
	_stress.vfx_per_second = 10
	_stress.log_path = _path


func after_test() -> void:
	# The run shows the real overlay; put it back the way the game starts.
	PerfOverlay.visible = false
	if FileAccess.file_exists(_path):
		DirAccess.remove_absolute(_path)


## The CSV's header, then one Dictionary per row keyed by column name.
func _read_csv() -> Array:
	var file := FileAccess.open(_path, FileAccess.READ)
	var header := file.get_csv_line()
	var rows: Array[Dictionary] = []
	while not file.eof_reached():
		var line := file.get_csv_line()
		if line.size() < header.size():
			continue
		var row := {}
		for i in header.size():
			row[header[i]] = line[i]
		rows.append(row)
	return [header, rows]


func test_a_full_run_writes_one_row_per_stage() -> void:
	add_child(_stress)
	await assert_signal(_stress).wait_until(60000).is_emitted("finished")

	assert_bool(FileAccess.file_exists(_path)).is_true()
	var csv := _read_csv()
	var header: PackedStringArray = csv[0]
	var rows: Array[Dictionary] = csv[1]
	assert_str(",".join(header)).is_equal(",".join(PackedStringArray(StressTest.COLUMNS)))
	assert_array(rows).has_size(STAGE_NAMES.size())
	for i in rows.size():
		var row := rows[i]
		assert_str(row["stage"]).is_equal(STAGE_NAMES[i])
		for column in NUMERIC_COLUMNS:
			assert_bool(row[column].is_valid_float()) \
				.override_failure_message("%s %s is not a number: '%s'" % [row["stage"], column, row[column]]) \
				.is_true()
		assert_int(int(row["frames"])).is_greater(0)
		assert_str(row["enemy_count"]).is_equal("2")
		assert_bool(row["vsync"] == "none" or row["vsync"] in StressTest.VSYNC_NAMES) \
			.override_failure_message("unknown vsync value '%s'" % row["vsync"]).is_true()
	# The Wolf rows were measured in phase 3; the others had no Wolf.
	assert_str(rows[2]["wolf_phase"]).is_equal("3")
	assert_str(rows[4]["wolf_phase"]).is_equal("3")
	assert_str(rows[0]["wolf_phase"]).is_equal("0")
	# Enemies add nodes on top of the baseline.
	assert_int(int(rows[1]["max_nodes"])).is_greater(int(rows[0]["max_nodes"]))
	# Topping up health kept the player alive through every stage.
	assert_int(_stress.get_node("Player").get("health")).is_greater(0)
	assert_bool(PerfOverlay.visible).is_true()


func test_f4_is_bound_to_run_stress_test() -> void:
	var f4 := InputEventKey.new()
	f4.physical_keycode = KEY_F4
	f4.pressed = true
	assert_bool(InputMap.event_is_action(f4, "run_stress_test")).is_true()

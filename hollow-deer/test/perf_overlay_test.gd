extends GdUnitTestSuite
## Tests for the PerfOverlay autoload: it starts hidden, F3 shows and hides it,
## and get_stats() has every number the stress test needs, even while hidden.
## Each test uses its own copy of the scene, so the real autoload is left alone.

const OVERLAY := "res://scenes/debug/perf_overlay.tscn"
const ACTION := "toggle_perf_overlay"
const STAT_KEYS: Array[String] = [
	"fps", "frame_ms", "frame_avg_ms", "frame_worst_ms", "physics_ms", "draw_calls", "nodes", "objects",
]
# No class_name on the overlay (it would clash with the autoload), so type it by script.
const PerfOverlayScript := preload("res://scripts/debug/perf_overlay.gd")

var _overlay: PerfOverlayScript


func before_test() -> void:
	_overlay = auto_free((load(OVERLAY) as PackedScene).instantiate()) as PerfOverlayScript
	add_child(_overlay)


## An F3 key event, the same as pressing or releasing the real key.
func _f3(pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = KEY_F3
	event.pressed = pressed
	return event


func _label_text() -> String:
	return (_overlay.get_node("%Stats") as RichTextLabel).text


func test_scene_loads_with_its_label() -> void:
	assert_object(_overlay).is_not_null()
	assert_object(_overlay.get_node_or_null("%Stats")).is_instanceof(RichTextLabel)
	# Above the HUD (5) and boss bar (10), and still updating while paused.
	assert_int(_overlay.layer).is_equal(100)
	assert_int(_overlay.process_mode).is_equal(Node.PROCESS_MODE_ALWAYS)


func test_is_an_autoload_so_every_scene_has_it() -> void:
	var autoload := get_tree().root.get_node_or_null("PerfOverlay")
	assert_object(autoload).is_not_null()
	assert_str(autoload.scene_file_path).is_equal(OVERLAY)


func test_starts_hidden_and_f3_toggles_it() -> void:
	assert_bool(InputMap.event_is_action(_f3(true), ACTION)).is_true()
	assert_bool(_overlay.visible).is_false()

	_overlay._unhandled_input(_f3(true))
	assert_bool(_overlay.visible).is_true()
	# Shown text is filled in at once, not on the next refresh.
	assert_str(_label_text()).contains("FPS")
	# Letting go of the key does nothing.
	_overlay._unhandled_input(_f3(false))
	assert_bool(_overlay.visible).is_true()

	_overlay._unhandled_input(_f3(true))
	assert_bool(_overlay.visible).is_false()


func test_get_stats_has_every_number_while_hidden() -> void:
	for _i in 5:
		await get_tree().process_frame

	assert_bool(_overlay.visible).is_false()
	var stats := _overlay.get_stats()
	assert_dict(stats).has_size(STAT_KEYS.size())
	for key in STAT_KEYS:
		assert_int(typeof(stats.get(key))) \
			.override_failure_message("%s should be a number, got %s" % [key, stats.get(key)]) \
			.is_in([TYPE_INT, TYPE_FLOAT])
	assert_float(stats["frame_avg_ms"]).is_greater(0.0)
	assert_float(stats["frame_worst_ms"]).is_greater_equal(stats["frame_avg_ms"])
	assert_int(stats["nodes"]).is_greater(0)
	assert_int(stats["objects"]).is_greater_equal(stats["nodes"])


func test_a_slow_frame_turns_the_worst_line_red() -> void:
	await get_tree().process_frame
	OS.delay_msec(50) # One real 50 ms frame, over the 33.3 ms limit.
	await get_tree().process_frame
	await get_tree().process_frame

	assert_float(_overlay.get_stats()["frame_worst_ms"]).is_greater(_overlay.bad_ms)
	_overlay.toggle()
	assert_str(_label_text()).contains("[color=red]Worst")

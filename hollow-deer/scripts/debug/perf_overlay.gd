extends CanvasLayer
## Performance stats in the top-right corner. It is the PerfOverlay autoload, so
## it runs in every scene and in exports. Hidden at start; F3 (toggle_perf_overlay)
## shows and hides it. It keeps measuring while hidden, so get_stats() always works.
## F4 (run_stress_test) loads the stress test, even from an exported build.
## No class_name: Godot rejects a class_name that matches an autoload's name.

## Frame times are kept for this long, in seconds.
const WINDOW_SECONDS := 1.0
const STRESS_TEST_SCENE := "res://scenes/debug/stress_test.tscn"

## Seconds between label updates. The text is only rebuilt this often.
@export var refresh_interval: float = 0.25
## The worst frame turns yellow above this, in ms (one frame at 60 FPS).
@export var warn_ms: float = 16.7
## The worst frame turns red above this, in ms (one frame at 30 FPS).
@export var bad_ms: float = 33.3

var _frame_times: Array[float] = [] # Seconds, oldest first.
var _window_total: float = 0.0
var _last_frame_usec: int = 0
var _since_refresh: float = 0.0

@onready var _label: RichTextLabel = %Stats


func _ready() -> void:
	assert(refresh_interval > 0.0, "refresh_interval must be greater than 0")
	_last_frame_usec = Time.get_ticks_usec()


func _process(_delta: float) -> void:
	# Real time since the last frame. delta is scaled by Engine.time_scale, and
	# hit stop sets that to 0.05, which would hide the slow frames we look for.
	var now := Time.get_ticks_usec()
	var frame := (now - _last_frame_usec) / 1_000_000.0
	_last_frame_usec = now
	_frame_times.append(frame)
	_window_total += frame
	# Drop the oldest frames while the rest still cover a full window.
	while _window_total - _frame_times[0] >= WINDOW_SECONDS:
		_window_total -= _frame_times.pop_front()

	if visible:
		_since_refresh += frame
		if _since_refresh >= refresh_interval:
			_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_perf_overlay"):
		toggle()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("run_stress_test"):
		SceneManager.change_scene(STRESS_TEST_SCENE)
		get_viewport().set_input_as_handled()


## Shows or hides the overlay. Measuring goes on either way.
func toggle() -> void:
	visible = not visible
	if visible:
		_refresh() # Don't show stale text until the next refresh.


## The overlay's numbers, readable even while it is hidden. Times are in ms.
## frame_ms is the latest frame; frame_avg_ms and frame_worst_ms cover the last
## second. The rest come from Performance.
func get_stats() -> Dictionary:
	var worst: float = _frame_times.max() if not _frame_times.is_empty() else 0.0
	return {
		"fps": Performance.get_monitor(Performance.TIME_FPS),
		"frame_ms": _frame_times.back() * 1000.0 if not _frame_times.is_empty() else 0.0,
		"frame_avg_ms": _window_total / maxi(_frame_times.size(), 1) * 1000.0,
		"frame_worst_ms": worst * 1000.0,
		"physics_ms": Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
		"draw_calls": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
	}


func _refresh() -> void:
	_since_refresh = 0.0
	var stats := get_stats()
	var worst: float = stats.frame_worst_ms
	var worst_line := "Worst %.1f ms" % worst
	if worst > warn_ms:
		worst_line = "[color=%s]%s[/color]" % ["red" if worst > bad_ms else "yellow", worst_line]
	_label.text = "FPS %d\nFrame %.1f ms\n%s\nPhysics %.2f ms\nDraw calls %d\nNodes %d\nObjects %d" % [
		stats.fps, stats.frame_avg_ms, worst_line, stats.physics_ms, stats.draw_calls, stats.nodes, stats.objects]

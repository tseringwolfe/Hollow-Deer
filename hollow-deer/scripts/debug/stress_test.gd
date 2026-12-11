class_name StressTest
extends Node2D
## A repeatable performance test. It builds a closed arena around the player and
## runs five stages for stage_seconds each, recording every frame after the
## first warmup_seconds. Results go to a CSV, the Output panel, and the screen.
## Run it with F6 in the editor, or press F4 in any scene, web builds included.

## Emitted once the CSV is written and the results are on screen.
signal finished

## What each stage adds to the arena, in run order.
const STAGES := {
	&"baseline": [],
	&"enemies": [&"enemies"],
	&"wolf_p3": [&"wolf"],
	&"vfx": [&"vfx"],
	&"combined": [&"enemies", &"wolf", &"vfx"],
}
const COLUMNS: Array[String] = [
	"platform", "build", "vsync", "stage", "frames", "avg_fps", "avg_frame_ms", "p95_frame_ms",
	"p99_frame_ms", "worst_frame_ms", "avg_draw_calls", "max_nodes", "max_objects",
	"wolf_phase", "enemy_count", "vfx_per_second", "stage_seconds",
]
## Columns shown in the on-screen table.
const TABLE_COLUMNS: Array[String] = [
	"stage", "avg_fps", "avg_frame_ms", "p95_frame_ms", "p99_frame_ms", "worst_frame_ms",
	"avg_draw_calls", "max_nodes", "max_objects",
]
## DisplayServer.VSyncMode names, in enum order. With vsync on, frame times
## mostly show the wait for the screen, not the game's own cost.
const VSYNC_NAMES: Array[String] = ["off", "on", "adaptive", "mailbox"]
const PLAYER_SCENE := preload("res://scenes/player.tscn")
const PlayerScript := preload("res://scripts/player.gd")
const ENEMY_SCENES: Array[PackedScene] = [
	preload("res://scenes/actors/enemies/slime.tscn"), preload("res://scenes/actors/enemies/rat.tscn"),
]
const WOLF_SCENE := preload("res://scenes/actors/bosses/wolf.tscn")
const HALF_WIDTH := 240.0
const WALL_HEIGHT := 200.0
const PLAYER_SPAWN := Vector2(-40.0, 0.0)
## Close enough to the player to be inside the Wolf's detection box.
const WOLF_SPAWN := Vector2(80.0, 0.0)
## Stop waiting for the Wolf to reach phase 3 after this many seconds.
const SETUP_TIMEOUT := 20.0

## Seconds each stage runs, warmup included.
@export var stage_seconds: float = 10.0
## Seconds at the start of each stage that are not recorded.
@export var warmup_seconds: float = 2.0
## Slimes, and the same number of rats, in the enemies and combined stages.
@export var enemy_count: int = 8
## Bursts per second in the vfx and combined stages (a death explosion and a slash).
@export var vfx_per_second: int = 20
## Spawn positions come from this seed, so every run is the same.
@export var rng_seed: int = 1
## Leave empty for user://perf/stress_<platform>_<date>.csv.
@export var log_path: String = ""

var _rng := RandomNumberGenerator.new()
var _player: PlayerScript
var _wolf: WolfBoss
var _keep: Array[Node] = [] # The arena, camera, player and UI. Never cleared.
var _blocks: Array[Rect2] = []
var _samples: Array[Dictionary] = [] # get_stats() from each recorded frame.
var _rows: Array[PackedStringArray] = []
var _stage_index: int = 0
var _stage_time: float = 0.0
var _setup_time: float = 0.0
var _vfx_due: float = 0.0

@onready var _status: Label = %Status
@onready var _results: RichTextLabel = %Results


func _ready() -> void:
	assert(warmup_seconds < stage_seconds, "warmup_seconds must be shorter than stage_seconds")
	if log_path.is_empty():
		var time := Time.get_datetime_string_from_system().replace(":", "-")
		log_path = "user://perf/stress_%s_%s.csv" % [OS.get_name().to_lower(), time]
	print("[Stress] Writing results to %s" % ProjectSettings.globalize_path(log_path))
	if OS.has_feature("web"):
		print("[Stress] On the web, user:// is browser storage. Copy the CSV from this console.")
	_build_arena()
	if not PerfOverlay.visible:
		PerfOverlay.toggle()
	_start_stage(0)


## The stage clock. It counts real frame time from the overlay, not delta:
## delta shrinks to 5% during hit stop, and every hit on the player causes one.
## A stage with a Wolf starts its clock only once the Wolf is in phase 3.
func _process(_delta: float) -> void:
	if _stage_index >= STAGES.size():
		return
	var stats := PerfOverlay.get_stats()
	var frame: float = stats.frame_ms / 1000.0
	if &"vfx" in _parts():
		_spawn_vfx(frame)
	if is_instance_valid(_wolf) and _wolf.get_phase() < 3 and _setup_time < SETUP_TIMEOUT:
		_setup_time += frame
		return
	_stage_time += frame
	if _stage_time > warmup_seconds:
		_samples.append(stats)
	if _stage_time >= stage_seconds:
		_rows.append(_summarize())
		if _stage_index + 1 < STAGES.size():
			_start_stage(_stage_index + 1)
		else:
			_finish()


## Keeps the player alive and drives the Wolf to phase 3.
func _physics_process(_delta: float) -> void:
	# Every hit does 1 damage and is followed by 0.5 s of invincibility, so
	# topping the player's 5 HP up every physics frame keeps it from reaching 0.
	if _player.health < _player.max_health:
		_player.heal(_player.max_health)
	# The Wolf ignores take_damage before fight_started and while it roars, so
	# hitting it every frame waits until it accepts damage. Stopping at phase 3
	# leaves it 9 of 30 HP, so it never dies.
	if is_instance_valid(_wolf) and _wolf.get_phase() < 3:
		_wolf.take_damage(1)


func _draw() -> void:
	for block in _blocks:
		draw_rect(block, Color(0.3, 0.27, 0.33))


## The arena: floor, two walls, a camera that frames it all, and the player.
## Everything made here stays for the whole run.
func _build_arena() -> void:
	_add_block(Rect2(-HALF_WIDTH - 10.0, 0.0, HALF_WIDTH * 2.0 + 20.0, 20.0))
	_add_block(Rect2(-HALF_WIDTH - 5.0, -WALL_HEIGHT, 10.0, WALL_HEIGHT))
	_add_block(Rect2(HALF_WIDTH - 5.0, -WALL_HEIGHT, 10.0, WALL_HEIGHT))
	var camera := Camera2D.new()
	camera.position = Vector2(0.0, -WALL_HEIGHT / 2.0 + 10.0)
	camera.zoom = Vector2(2.0, 2.0)
	add_child(camera)
	camera.make_current()
	_player = PLAYER_SCENE.instantiate() as PlayerScript
	_player.name = "Player"
	add_child(_player)
	_player.died.connect(func() -> void: push_error("[Stress] The player died; results are not valid."))
	_keep.assign(get_children())


func _add_block(rect: Rect2) -> void:
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	body.add_child(collision)
	add_child(body)
	_blocks.append(rect)


## Starts a stage: clears the last one, puts the player back at the start,
## reseeds the RNG so spawns match every run, and spawns this stage's actors.
func _start_stage(index: int) -> void:
	_stage_index = index
	_clear_stage()
	_player.global_position = PLAYER_SPAWN
	_player.velocity = Vector2.ZERO
	_rng.seed = rng_seed
	if &"enemies" in _parts():
		for _i in enemy_count:
			for scene in ENEMY_SCENES:
				_spawn(scene, Vector2(_rng.randf_range(30.0 - HALF_WIDTH, HALF_WIDTH - 30.0), 0.0))
	if &"wolf" in _parts():
		_wolf = _spawn(WOLF_SCENE, WOLF_SPAWN) as WolfBoss
	_samples.clear()
	_stage_time = 0.0
	_setup_time = 0.0
	_vfx_due = 0.0
	# Set once per stage, not every frame, so the test doesn't measure its own UI.
	_status.text = "Stage %d/%d: %s" % [index + 1, STAGES.size(), STAGES.keys()[index]]


## Frees everything a stage added, VFX too, since VFXManager puts effects in the
## current scene. The Wolf's fight music outlives the Wolf, so it is stopped
## here, or it would play through the next stage and skew its numbers.
func _clear_stage() -> void:
	for child in get_children():
		if child not in _keep:
			child.queue_free()
	_wolf = null
	AudioManager.play_music(null)


func _spawn(scene: PackedScene, at: Vector2) -> Node2D:
	var actor := scene.instantiate() as Node2D
	actor.position = at
	add_child(actor)
	return actor


## Plays vfx_per_second bursts at random spots. Leftover fractions carry over
## to the next frame, so the rate holds at any frame rate.
func _spawn_vfx(frame: float) -> void:
	_vfx_due += frame * vfx_per_second
	while _vfx_due >= 1.0:
		_vfx_due -= 1.0
		var spot := Vector2(_rng.randf_range(-HALF_WIDTH, HALF_WIDTH), _rng.randf_range(-WALL_HEIGHT, 0.0))
		VFXManager.play_particle("death_explosion", spot)
		VFXManager.play_animation("small_slash", spot, _rng.randf() < 0.5)


## One CSV row for the stage that just ended. Percentiles use the nearest-rank
## method: p95 is the frame time that 95% of recorded frames are at or below.
func _summarize() -> PackedStringArray:
	var frames: Array[float] = []
	var total_ms := 0.0
	var draw_calls := 0.0
	var max_nodes := 0
	var max_objects := 0
	for sample in _samples:
		frames.append(sample.frame_ms)
		total_ms += sample.frame_ms
		draw_calls += sample.draw_calls
		max_nodes = maxi(max_nodes, sample.nodes)
		max_objects = maxi(max_objects, sample.objects)
	frames.sort()
	var count := maxi(frames.size(), 1)
	var avg_ms := total_ms / count
	var wolf_phase := _wolf.get_phase() if is_instance_valid(_wolf) else 0
	if &"wolf" in _parts() and wolf_phase < 3:
		push_warning("[Stress] The Wolf never reached phase 3, so the %s row is not valid." % _stage_name())
	return PackedStringArray([
		OS.get_name(), "debug" if OS.is_debug_build() else "release", _vsync_name(),
		_stage_name(), str(frames.size()),
		"%.1f" % (1000.0 / avg_ms if avg_ms > 0.0 else 0.0), "%.2f" % avg_ms,
		"%.2f" % _percentile(frames, 0.95), "%.2f" % _percentile(frames, 0.99),
		"%.2f" % _percentile(frames, 1.0), "%.1f" % (draw_calls / count),
		str(max_nodes), str(max_objects), str(wolf_phase),
		str(enemy_count), str(vfx_per_second), str(stage_seconds),
	])


func _percentile(sorted: Array[float], fraction: float) -> float:
	if sorted.is_empty():
		return 0.0
	return sorted[clampi(ceili(fraction * sorted.size()) - 1, 0, sorted.size() - 1)]


## Writes the CSV, prints it between markers (on the web this console print is
## the only way to get the data out), and shows a results table, overlay still up.
func _finish() -> void:
	_stage_index = STAGES.size()
	_clear_stage()
	var lines := PackedStringArray([",".join(PackedStringArray(COLUMNS))])
	for row in _rows:
		lines.append(",".join(row))
	var csv := "\n".join(lines) + "\n"
	DirAccess.make_dir_recursive_absolute(log_path.get_base_dir())
	var file := FileAccess.open(log_path, FileAccess.WRITE)
	if file == null:
		push_error("[Stress] Could not write %s: %s" % [log_path, error_string(FileAccess.get_open_error())])
	else:
		file.store_string(csv)
		file.close()
	print("=== STRESS CSV BEGIN ===\n%s=== STRESS CSV END ===" % csv)

	var table := "[table=%d]" % TABLE_COLUMNS.size()
	for line in lines:
		for column in TABLE_COLUMNS:
			table += "[cell padding=0,0,14,2]%s[/cell]" % line.split(",")[COLUMNS.find(column)]
	_results.text = table + "[/table]"
	_results.show()
	_status.text = "Done (vsync %s). CSV: %s" % [_vsync_name(), ProjectSettings.globalize_path(log_path)]
	if not PerfOverlay.visible:
		PerfOverlay.toggle()
	finished.emit()


func _parts() -> Array:
	return STAGES.values()[_stage_index]


func _stage_name() -> StringName:
	return STAGES.keys()[_stage_index]


## Headless runs (the tests) report vsync on, but there is no screen to wait for.
func _vsync_name() -> String:
	if DisplayServer.get_name() == "headless":
		return "none"
	return VSYNC_NAMES[DisplayServer.window_get_vsync_mode()]

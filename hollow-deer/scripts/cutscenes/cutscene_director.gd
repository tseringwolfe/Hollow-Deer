class_name CutsceneDirector
extends Node
## Plays an in-level cutscene: a list of CutsceneStep resources, one after another.
## This is the Command pattern: each step carries itself out, and the director
## only runs them in order and keeps what they share (the level, the player, the
## frozen actors, the cutscene camera and any spawned nodes). A new cutscene is
## a new list of steps in the Inspector, with no new code.
##
## CutscenePlayer is the other half of N02: full-screen story panels between
## scenes. CutsceneDirector is for beats that happen inside a level.
##
## Start one with play() (from code or a CutsceneTrigger). When it ends, anything
## still frozen is unfrozen and the player camera is current again, even if a
## step forgot to clean up, so a cutscene can't leave the player stuck.

signal started
signal step_started(index: int, step: CutsceneStep)
signal finished
## A SpawnSceneStep added a node. Levels connect to its signals here.
signal node_spawned(key: StringName, node: Node)

@export var steps: Array[CutsceneStep] = []
## Node the steps' paths are relative to. Empty means this director's parent (the level).
@export var level: Node
## The player, relative to the level.
@export var player_path: NodePath = ^"%Player"
## Speeds up every wait and camera move. Tests set this high to run cutscenes fast.
@export var time_scale: float = 1.0

var is_playing: bool = false

var _frozen: Array[Node] = []
var _camera: Camera2D
## Bumped by every camera move, so an older move (like a non-waiting return)
## can tell a newer shot has taken the camera and must not release it.
var _camera_op: int = 0
var _camera_tween: Tween
var _spawned: Dictionary = {}


## Runs every step in order. Await it to wait for the cutscene to finish.
func play() -> void:
	if is_playing:
		push_warning("%s is already playing" % name)
		return
	is_playing = true
	started.emit()
	for i: int in steps.size():
		var step := steps[i]
		if step == null:
			continue
		step_started.emit(i, step)
		if step.wait_for_finish:
			# Most steps await inside run(); the base one doesn't, hence the ignore.
			@warning_ignore("redundant_await")
			await step.run(self)
		else:
			step.run(self) # plays alongside the next steps
	_clean_up()
	is_playing = false
	finished.emit()


func get_level() -> Node:
	return level if level != null else get_parent()


func get_player() -> Node2D:
	return get_level().get_node_or_null(player_path) as Node2D


## A path relative to the level, or the spawn_key of a node a step spawned.
func resolve(path: NodePath) -> Node:
	if path.is_empty():
		return null
	var key := StringName(str(path))
	if _spawned.has(key) and is_instance_valid(_spawned[key]):
		return _spawned[key]
	return get_level().get_node_or_null(path)


func register_spawn(key: StringName, node: Node) -> void:
	if key != &"":
		_spawned[key] = node
	node_spawned.emit(key, node)


## Real seconds for a step's duration once time_scale is applied.
func scaled(seconds: float) -> float:
	return seconds / maxf(time_scale, 0.001)


func wait(seconds: float) -> void:
	if seconds > 0.0:
		await get_tree().create_timer(scaled(seconds)).timeout


func freeze(nodes: Array[Node]) -> void:
	for node: Node in nodes:
		if not is_instance_valid(node) or node in _frozen:
			continue
		# End any dash first, or it resumes on its own once physics turns back on.
		if node.has_method("cancel_dash"):
			node.cancel_dash()
		node.set_physics_process(false)
		if node is CharacterBody2D:
			(node as CharacterBody2D).velocity = Vector2.ZERO
		_frozen.append(node)


## Restarts only these actors; anything else stays frozen.
func unfreeze(nodes: Array[Node]) -> void:
	for node: Node in nodes:
		if node in _frozen:
			if is_instance_valid(node):
				node.set_physics_process(true)
			_frozen.erase(node)


func unfreeze_all() -> void:
	for node: Node in _frozen:
		if is_instance_valid(node):
			node.set_physics_process(true)
	_frozen.clear()


func get_player_camera() -> Camera2D:
	var player := get_player()
	if player == null:
		return null
	var cams := player.find_children("*", "Camera2D", true, false)
	return cams[0] as Camera2D if not cams.is_empty() else null


## The cutscene camera, created where the player camera is looking (same limits
## and zoom) the first time a step needs it, so the cut is invisible.
func take_camera() -> Camera2D:
	if _camera != null:
		return _camera
	var player_cam := get_player_camera()
	_camera = Camera2D.new()
	_camera.name = "CutsceneCamera"
	if player_cam != null:
		_camera.limit_left = player_cam.limit_left
		_camera.limit_top = player_cam.limit_top
		_camera.limit_right = player_cam.limit_right
		_camera.limit_bottom = player_cam.limit_bottom
		_camera.zoom = player_cam.zoom
	get_level().add_child(_camera)
	_camera.global_position = player_cam.get_screen_center_position() if player_cam != null \
			else get_viewport().get_camera_2d().get_screen_center_position()
	_camera.make_current()
	return _camera


func move_camera(cam: Camera2D, target: Vector2, zoom: Vector2, duration: float) -> void:
	# A new move takes over the camera: stop the old tween so the two don't fight.
	_camera_op += 1
	if _camera_tween != null and _camera_tween.is_valid():
		_camera_tween.kill()
	var tween := create_tween().set_parallel() \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(cam, "global_position", target, scaled(duration))
	tween.tween_property(cam, "zoom", zoom, scaled(duration))
	_camera_tween = tween
	await tween.finished


## Eases back to the player's view and makes the player camera current again.
func return_camera(duration: float) -> void:
	if _camera == null:
		return
	var player_cam := get_player_camera()
	if player_cam != null:
		var op := _camera_op + 1 # the id move_camera gives this return
		await move_camera(_camera, player_cam.get_screen_center_position(), player_cam.zoom, duration)
		if op != _camera_op:
			return # a later shot owns the camera now; leave it alone
	_release_camera()


func _release_camera() -> void:
	if _camera == null:
		return
	var player_cam := get_player_camera()
	if player_cam != null:
		player_cam.make_current()
		player_cam.reset_smoothing()
	_camera.queue_free()
	_camera = null


func _clean_up() -> void:
	_release_camera()
	unfreeze_all()

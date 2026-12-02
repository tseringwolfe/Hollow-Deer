extends CanvasLayer
## Autoload that swaps levels behind a fade and moves the player to a named spawn point.
## Call SceneManager.change_scene(path, spawn_name). A spawn point is any Node2D
## (usually a Marker2D) in the new level whose name matches spawn_name.
## The game is paused during the fade so nothing can hit the player mid-transition.
## Pass arrival = &"drop" to have the player fall in from above the spawn point,
## with the camera zoomed in on them (used after a TrapDoorExit).

signal transition_started(target_path: String)
signal scene_changed(new_scene: Node)

const PLAYER_NODE_NAME := "Player"

@export var fade_time: float = 0.25

@export_group("Drop Arrival")
## How far above the spawn point the player starts falling.
@export var drop_in_height: float = 120.0
@export var drop_in_time: float = 1.6
## Player camera zoom during the fall (the normal zoom is 2x).
@export var drop_in_zoom: Vector2 = Vector2(3.5, 3.5)
@export var drop_in_zoom_out_time: float = 1.0

var is_transitioning: bool = false

var _fade_rect: ColorRect


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fade_rect)


func change_scene(path: String, spawn_name: StringName = &"", arrival: StringName = &"") -> Error:
	if is_transitioning:
		return ERR_BUSY
	if not ResourceLoader.exists(path):
		push_error("SceneManager: scene not found: %s" % path)
		return ERR_FILE_NOT_FOUND
	is_transitioning = true
	transition_started.emit(path)
	get_tree().paused = true
	await _fade_to(1.0)
	var err := get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("SceneManager: failed to load %s (error %d)" % [path, err])
		get_tree().paused = false
		await _fade_to(0.0)
		is_transitioning = false
		return err
	await get_tree().scene_changed
	var new_scene := get_tree().current_scene
	if spawn_name != &"":
		var player := _place_player(new_scene, spawn_name)
		if player != null and arrival == &"drop":
			_play_drop_in(player)
	scene_changed.emit(new_scene)
	get_tree().paused = false
	await _fade_to(0.0)
	is_transitioning = false
	return OK


## Reloads the current level from its start. Useful for death and restart flows.
func reload_current_scene() -> void:
	var scene := get_tree().current_scene
	if scene != null:
		change_scene(scene.scene_file_path)


## Moves the player to the spawn point. Returns the player, or null if either is missing.
func _place_player(scene: Node, spawn_name: StringName) -> Node2D:
	var spawn := scene.find_child(String(spawn_name), true, false) as Node2D
	if spawn == null:
		push_warning("SceneManager: no spawn point named '%s' in %s" % [spawn_name, scene.name])
		return null
	var player := scene.find_child(PLAYER_NODE_NAME, true, false) as Node2D
	if player == null:
		push_warning("SceneManager: no node named '%s' in %s" % [PLAYER_NODE_NAME, scene.name])
		return null
	player.global_position = spawn.global_position
	for camera: Camera2D in player.find_children("*", "Camera2D", true, false):
		camera.reset_smoothing()
	return player


## The player falls from drop_in_height above the spawn point onto it while the
## camera, zoomed in, follows; then the camera eases back out and control returns.
## Runs alongside the fade-in, so it is not awaited.
func _play_drop_in(player: Node2D) -> void:
	var land := player.global_position
	player.set_physics_process(false)
	player.global_position = land - Vector2(0.0, drop_in_height)
	var cam: Camera2D = null
	var cams := player.find_children("*", "Camera2D", true, false)
	if not cams.is_empty():
		cam = cams[0] as Camera2D
	var normal_zoom := Vector2.ONE
	if cam != null:
		normal_zoom = cam.zoom
		cam.zoom = drop_in_zoom
		cam.reset_smoothing()

	var fall := create_tween()
	fall.tween_property(player, "global_position:y", land.y, drop_in_time) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await fall.finished
	if not is_instance_valid(player):
		return
	player.set_physics_process(true)
	if cam != null and is_instance_valid(cam):
		create_tween().tween_property(cam, "zoom", normal_zoom, drop_in_zoom_out_time) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _fade_to(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(_fade_rect, "color:a", alpha, fade_time)
	await tween.finished

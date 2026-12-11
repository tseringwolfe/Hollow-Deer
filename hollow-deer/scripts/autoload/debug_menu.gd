extends CanvasLayer
## Debug menu for testing. Only runs in debug builds (the editor, or a debug
## export). Release exports ignore it, so playtesters never see it.
##
## Hotkeys:
##   F1  open / close the menu (pauses the game while open)
##   F2  toggle god mode
##   F3  toggle collision shapes
##   F4  toggle the FPS counter
##
## The menu also warps to any level or cutscene, teleports the player to any
## checkpoint or spawn point in the current level, and skips Wolf phases.
## It finds things by convention instead of hard-coded paths:
##   - the player is the node named SceneManager.PLAYER_NODE_NAME ("Player")
##   - checkpoints are children of a node named "Checkpoints"
##   - spawn points are Marker2D nodes whose names start with "Spawn"
##   - the Wolf is any WolfBoss node in the current scene
## So new levels show up in the menu without editing this script.

## Folders scanned for scenes to warp to.
const WARP_FOLDERS: Array[String] = ["res://scenes/ui", "res://scenes/cutscenes", "res://scenes/levels"]
## Listed first, in play order. Other scenes found in WARP_FOLDERS follow.
const WARP_ORDER: Array[String] = [
	"res://scenes/ui/title_screen.tscn",
	"res://scenes/cutscenes/opening.tscn",
	"res://scenes/levels/tutorial.tscn",
	"res://scenes/levels/level_1.tscn",
	"res://scenes/levels/level_2.tscn",
	"res://scenes/cutscenes/ending.tscn",
]
## Scenes in those folders that can't run on their own.
const WARP_SKIP: Array[String] = [
	"res://scenes/levels/checkpoint_marker.tscn",
	"res://scenes/cutscenes/cutscene_player.tscn",
	"res://scenes/ui/hud.tscn",
	"res://scenes/ui/boss_health_bar.tscn",
	"res://scenes/ui/credits_panel.tscn",
	"res://scenes/ui/low_health_glow.tscn",
	"res://scenes/ui/tutorial_prompt.tscn",
	"res://scenes/ui/bounce_demo.tscn",
]

var god_mode: bool = false
var show_collisions: bool = false
var show_fps: bool = false

var _panel: PanelContainer
var _list: VBoxContainer
var _status: Label
var _fps_label: Label
var _was_paused: bool = false


func _ready() -> void:
	if not OS.is_debug_build():
		set_process(false)
		set_process_unhandled_input(false)
		return
	layer = 99  # Under SceneManager's fade (100), over everything else.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	# The tree's own signal also covers scene changes that skip SceneManager.
	get_tree().scene_changed.connect(_on_scene_changed)


func _process(_delta: float) -> void:
	if _fps_label.visible:
		_fps_label.text = "FPS %d" % Engine.get_frames_per_second()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_F1:
			set_menu_open(not _panel.visible)
		KEY_F2:
			set_god_mode(not god_mode)
		KEY_F3:
			set_show_collisions(not show_collisions)
		KEY_F4:
			set_show_fps(not show_fps)
		_:
			return
	get_viewport().set_input_as_handled()


func set_menu_open(open: bool) -> void:
	if open == _panel.visible:
		return
	# SceneManager pauses during a fade and unpauses when it ends. Opening now
	# would save that temporary pause and restore it on close, freezing the game.
	if open and SceneManager.is_transitioning:
		return
	if open:
		_was_paused = get_tree().paused
		get_tree().paused = true
		_rebuild_list()
	else:
		get_tree().paused = _was_paused
	_panel.visible = open


## Sets god_mode on the player. It is re-applied after every scene change,
## so it stays on across levels and respawns.
func set_god_mode(enabled: bool) -> void:
	god_mode = enabled
	_apply_god_mode()
	_set_status("God mode %s" % ("ON" if enabled else "OFF"))
	_refresh_if_open()


func set_show_collisions(enabled: bool) -> void:
	show_collisions = enabled
	get_tree().debug_collisions_hint = enabled
	_apply_collision_overlay(get_tree().root)
	_set_status("Collision shapes %s" % ("ON" if enabled else "OFF"))
	_refresh_if_open()


func set_show_fps(enabled: bool) -> void:
	show_fps = enabled
	_fps_label.visible = enabled
	_refresh_if_open()


func warp_to_scene(path: String) -> void:
	set_menu_open(false)
	get_tree().paused = false
	SceneManager.change_scene(path)


func teleport_player(target: Node2D) -> void:
	var player := _find_player()
	if player == null:
		_set_status("No player in this scene")
		return
	player.global_position = target.global_position
	if player is CharacterBody2D:
		(player as CharacterBody2D).velocity = Vector2.ZERO
	for camera: Camera2D in player.find_children("*", "Camera2D", true, false):
		camera.reset_smoothing()
	set_menu_open(false)


## Damages the Wolf just enough to start its next phase, or to kill it in phase 3.
## Uses only the Wolf's public API, so it follows the boss's own rules: nothing
## happens while it is asleep (before the fight) or roaring between phases.
## Pass a Wolf to target it directly (used by tests). Otherwise the menu finds
## the Wolf in the current scene.
func skip_wolf_phase(wolf: WolfBoss = null) -> void:
	if wolf == null:
		wolf = _find_wolf()
	if wolf == null:
		_set_status("No Wolf in this scene")
		return
	var health := wolf.get_health()
	if health <= 0:
		_set_status("Wolf is already dead")
		return
	var damage := health
	var thresholds := wolf.get_phase_thresholds()
	var phase := wolf.get_phase()
	if phase <= thresholds.size():
		var target := int(floor(wolf.max_health * thresholds[phase - 1]))
		damage = maxi(health - target, 1)
	wolf.take_damage(damage)
	if wolf.get_health() == health:
		_set_status("Wolf ignored the hit (asleep or roaring). Walk into the arena first.")
	else:
		_set_status("Wolf: phase %d, HP %d" % [wolf.get_phase(), wolf.get_health()])
	_refresh_if_open()


# --- UI -----------------------------------------------------------------------

func _build_ui() -> void:
	_fps_label = Label.new()
	_fps_label.position = Vector2(8, 8)
	_fps_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_fps_label.add_theme_constant_override("outline_size", 4)
	_fps_label.visible = false
	add_child(_fps_label)

	_panel = PanelContainer.new()
	_panel.visible = false
	_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_panel.position = Vector2(-8, 8)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.08, 0.92)
	style.set_content_margin_all(8)
	style.set_corner_radius_all(4)
	_panel.add_theme_stylebox_override("panel", style)
	add_child(_panel)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(260, get_viewport().get_visible_rect().size.y - 32)
	_panel.add_child(scroll)

	var outer := VBoxContainer.new()
	outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(outer)

	var title := Label.new()
	title.text = "DEBUG  (F1 to close)"
	outer.add_child(title)

	_list = VBoxContainer.new()
	outer.add_child(_list)

	# Status goes below the buttons so a long message never shifts them.
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.modulate = Color(1, 0.85, 0.4)
	outer.add_child(_status)


func _rebuild_list() -> void:
	for child: Node in _list.get_children():
		child.queue_free()

	_add_header("Toggles")
	_add_toggle("God mode (F2)", god_mode, set_god_mode)
	_add_toggle("Collision shapes (F3)", show_collisions, set_show_collisions)
	_add_toggle("FPS counter (F4)", show_fps, set_show_fps)

	var scene := get_tree().current_scene
	if scene != null:
		var points := _find_teleport_points(scene)
		if not points.is_empty():
			_add_header("Teleport (this level)")
			for point: Node2D in points:
				_add_button(point.name, teleport_player.bind(point))

	var wolf := _find_wolf()
	if wolf != null:
		_add_header("Wolf  (phase %d, HP %d/%d)" % [wolf.get_phase(), wolf.get_health(), wolf.max_health])
		_add_button("Skip to next phase / kill", skip_wolf_phase.bind(null))

	_add_header("Warp to scene")
	for path: String in find_warp_scenes():
		_add_button(path.get_file().get_basename(), warp_to_scene.bind(path))


func _add_header(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.modulate = Color(0.6, 0.8, 1.0)
	_list.add_child(label)


func _add_toggle(text: String, pressed: bool, callback: Callable) -> void:
	var toggle := CheckButton.new()
	toggle.text = text
	toggle.button_pressed = pressed
	toggle.toggled.connect(callback)
	_list.add_child(toggle)


func _add_button(text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.pressed.connect(callback)
	_list.add_child(button)


func _refresh_if_open() -> void:
	if _panel.visible:
		_rebuild_list.call_deferred()


func _set_status(text: String) -> void:
	_status.text = text
	print("[Debug] ", text)


# --- Lookups ------------------------------------------------------------------

func _find_player() -> Node2D:
	var scene := get_tree().current_scene
	if scene == null:
		return null
	# Running player.tscn on its own makes the player the scene root.
	if scene.name == SceneManager.PLAYER_NODE_NAME:
		return scene as Node2D
	return scene.find_child(SceneManager.PLAYER_NODE_NAME, true, false) as Node2D


func _find_wolf() -> WolfBoss:
	var scene := get_tree().current_scene
	if scene == null:
		return null
	for node: Node in scene.find_children("*", "WolfBoss", true, false):
		if is_instance_valid(node):
			return node as WolfBoss
	return null


func _find_teleport_points(scene: Node) -> Array[Node2D]:
	var points: Array[Node2D] = []
	var checkpoints := scene.find_child("Checkpoints", true, false)
	if checkpoints != null:
		for child: Node in checkpoints.get_children():
			if child is Node2D:
				points.append(child as Node2D)
	for marker: Node in scene.find_children("Spawn*", "Marker2D", true, false):
		points.append(marker as Node2D)
	return points


## Scenes the menu can warp to. Public so tests can check the list.
func find_warp_scenes() -> Array[String]:
	var paths: Array[String] = []
	for path: String in WARP_ORDER:
		if ResourceLoader.exists(path):
			paths.append(path)
	for folder: String in WARP_FOLDERS:
		for file: String in ResourceLoader.list_directory(folder):
			# Exported builds list "x.tscn.remap", so strip that suffix.
			var name := file.trim_suffix(".remap")
			if not name.ends_with(".tscn"):
				continue
			var path := folder.path_join(name)
			if path not in WARP_SKIP and path not in paths:
				paths.append(path)
	return paths


# --- Collision overlay ----------------------------------------------------------

## Shapes only check debug_collisions_hint when they draw, so redraw them all.
## TileMapLayers have their own setting for drawing their collision.
func _apply_collision_overlay(root: Node) -> void:
	for node: Node in root.find_children("*", "CollisionShape2D", true, false):
		(node as CanvasItem).queue_redraw()
	for node: Node in root.find_children("*", "CollisionPolygon2D", true, false):
		(node as CanvasItem).queue_redraw()
	var mode := TileMapLayer.DEBUG_VISIBILITY_MODE_FORCE_SHOW if show_collisions \
			else TileMapLayer.DEBUG_VISIBILITY_MODE_DEFAULT
	for node: Node in root.find_children("*", "TileMapLayer", true, false):
		(node as TileMapLayer).collision_visibility_mode = mode


func _apply_god_mode() -> void:
	var player := _find_player()
	if player != null and "god_mode" in player:
		player.set("god_mode", god_mode)


func _on_scene_changed() -> void:
	# Wait a frame so levels finish _ready() and SceneManager places the player.
	await get_tree().process_frame
	_apply_god_mode()
	if show_collisions:
		_apply_collision_overlay(get_tree().root)

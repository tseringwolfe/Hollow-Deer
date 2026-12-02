extends Node2D
## Level 2: a short approach, a checkpoint, then the Wolf arena.
## Approach: wall-jump up the shaft beside the tall block, drop into the dip,
## walk under its left wall and wall-jump up the second shaft to the arena
## checkpoint. Walking into the arena closes the gate behind the player;
## it opens again once the Wolf and the arena grunts are defeated.
## If the player dies mid-fight the Wolf resets at once (asleep, full health, no
## bolts or spikes left), so it stops attacking behind the death screen. The HUD
## death screen owns what happens next (Restart reloads the level).
## Each Wolf attempt is logged by PlaytestLogger (the file path prints at startup).
## The arena floor is flat because the Wolf's antler spikes assume it. The three
## platforms are one-way wooden planks 1 tile up: jump straight up through them
## from the floor, and walk underneath them.
##
## Placeholders until other tasks land:
## - Checkpoints/* are markers where L02 checkpoints go.
## - Walkers named Rat* stand in for rats until E03.
## - When the Wolf dies, a short camera cutscene zooms in on AntlerDropSpot while
##   the antlers fall from the air, then returns to the player (W05). Picking them
##   up emits antlers_recovered and loads ending_scene, the ending cutscene (N02),
##   once that is set.
## - Left-click hits nearby enemies until the scythe (P04) exists.
##   E (interact) hits the Wolf for 5 from anywhere, to skip through phases.

signal wolf_defeated
signal antlers_recovered

const ANTLER_SCENE := preload("res://scenes/components/antler_pickup.tscn")

const DEBUG_ATTACK_RANGE := 24.0
const DEBUG_WOLF_RANGE := 40.0
const DEBUG_SKIP_DAMAGE := 5

## Ending cutscene loaded after the antler pickup. Left empty until N02 lands.
@export_file("*.tscn") var ending_scene: String = ""
## Wait after the Wolf dies so the antlers drop as its body fades out.
@export var antler_drop_delay: float = 1.2

@export_group("Antler Drop Cutscene")
## How far the camera zooms in on the drop (the player camera is 2x).
@export var drop_cam_zoom: Vector2 = Vector2(4.0, 4.0)
@export var drop_cam_pan_time: float = 0.8
## The shot centres this far above the drop spot so the fall stays in frame.
@export var drop_cam_offset: Vector2 = Vector2(0.0, -24.0)
## The antlers fall from higher during the cutscene so the drop reads on screen.
@export var drop_height_in_cutscene: float = 80.0
@export var drop_time_in_cutscene: float = 2.0
## How long the camera lingers on the landed antlers before returning.
@export var drop_cam_hold_time: float = 0.8

@onready var _player: CharacterBody2D = %Player
@onready var _enemies: Node2D = %Enemies
@onready var _wolf: WolfBoss = %Wolf
@onready var _health_bar: BossHealthBar = %BossHealthBar
@onready var _antler_drop_spot: Marker2D = %AntlerDropSpot
@onready var _logger: PlaytestLogger = %PlaytestLogger


func _ready() -> void:
	_health_bar.track(_wolf)
	_logger.track(_wolf)
	_wolf.died.connect(_on_wolf_died)
	_player.connect("died", _on_player_died)


func _unhandled_input(event: InputEvent) -> void:
	if _player.has_method("attack") or not _player.is_physics_processing():
		return
	if event.is_action_pressed("attack"):
		for node: Node in _enemies.find_children("*", "EnemyBase", true, false):
			var enemy := node as EnemyBase
			if enemy.global_position.distance_to(_player.global_position) <= DEBUG_ATTACK_RANGE:
				enemy.take_damage(1)
		if is_instance_valid(_wolf) and _wolf.global_position.distance_to(_player.global_position) <= DEBUG_WOLF_RANGE:
			_wolf.take_damage(1)
	elif event.is_action_pressed("interact") and is_instance_valid(_wolf):
		_wolf.take_damage(DEBUG_SKIP_DAMAGE)


## The level, not the Wolf, decides that a player death ends the fight: the
## Wolf's own fallback only fires once the player node is freed by a reload.
## reset_fight() does nothing if the fight hasn't started or the Wolf is dead.
func _on_player_died() -> void:
	if is_instance_valid(_wolf):
		_wolf.reset_fight()


func _on_wolf_died() -> void:
	wolf_defeated.emit()
	await get_tree().create_timer(antler_drop_delay).timeout
	await _play_antler_drop_cutscene()


## Freezes the player and enemies, pans a cutscene camera from the player's view
## to the drop spot while zooming in, drops the antlers, holds, then eases back
## and hands control back to the player. The antlers can't be picked up until then.
func _play_antler_drop_cutscene() -> void:
	var frozen := _set_actors_frozen(true)
	var player_cam := _player.find_children("*", "Camera2D", true, false)[0] as Camera2D

	var cam := Camera2D.new()
	cam.limit_left = player_cam.limit_left
	cam.limit_top = player_cam.limit_top
	cam.limit_right = player_cam.limit_right
	cam.limit_bottom = player_cam.limit_bottom
	cam.zoom = player_cam.zoom
	add_child(cam)
	cam.global_position = player_cam.get_screen_center_position()
	cam.make_current()

	var shot := _antler_drop_spot.global_position + drop_cam_offset
	var pan_in := _pan_camera(cam, shot, drop_cam_zoom)
	await pan_in.finished

	var antlers: AntlerPickup = ANTLER_SCENE.instantiate()
	antlers.position = _antler_drop_spot.position
	antlers.drop_height = drop_height_in_cutscene
	antlers.drop_time = drop_time_in_cutscene
	antlers.collectible_on_land = false
	antlers.float_down = true
	antlers.picked_up.connect(_on_antlers_picked_up)
	add_child(antlers)
	await antlers.landed
	await get_tree().create_timer(drop_cam_hold_time).timeout

	var pan_out := _pan_camera(cam, player_cam.get_screen_center_position(), player_cam.zoom)
	await pan_out.finished
	player_cam.make_current()
	player_cam.reset_smoothing()
	cam.queue_free()
	for node: Node in frozen:
		if is_instance_valid(node):
			node.set_physics_process(true)
	# Only collectible once the player is back in control.
	antlers.set_collectible(true)


func _pan_camera(cam: Camera2D, target: Vector2, zoom: Vector2) -> Tween:
	var tween := create_tween().set_parallel() \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(cam, "global_position", target, drop_cam_pan_time)
	tween.tween_property(cam, "zoom", zoom, drop_cam_pan_time)
	return tween


## Stops the player and any remaining enemies from moving or attacking during a
## cutscene. Returns the nodes it froze so they can be unfrozen afterwards.
func _set_actors_frozen(frozen: bool) -> Array[Node]:
	var nodes: Array[Node] = [_player]
	nodes.append_array(_enemies.find_children("*", "EnemyBase", true, false))
	for node: Node in nodes:
		node.set_physics_process(not frozen)
	_player.velocity = Vector2.ZERO
	return nodes


func _on_antlers_picked_up() -> void:
	antlers_recovered.emit()
	if ending_scene == "":
		print("[L2] Antlers recovered; no ending_scene set yet (N02)")
		return
	SceneManager.change_scene(ending_scene)

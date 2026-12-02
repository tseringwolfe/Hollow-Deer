@tool
class_name TrapDoorExit
extends LevelTransition
## A LevelTransition that plays a drop cutscene instead of a plain fade.
## When the player steps on it, control is taken away, the camera zooms in, a trap
## door in the floor swings open onto a glowing portal, and the deer falls through
## the floor. The next scene is then loaded with the "drop" arrival, so the deer
## falls in from above its spawn point (see SceneManager).

@export_group("Drop Cutscene")
## Player camera zoom while the trap door opens (the normal zoom is 2x).
@export var cutscene_zoom: Vector2 = Vector2(3.5, 3.5)
@export var zoom_time: float = 0.9
## Time to slide the deer over the middle of the trap door.
@export var center_time: float = 0.35
@export var door_open_time: float = 0.7
## Pause with the door open before the deer falls.
@export var open_hold_time: float = 0.7
## How far the deer falls, through the floor, before the next level loads.
@export var fall_distance: float = 96.0
@export var fall_time: float = 1.5

@onready var _door: Node2D = %Door
@onready var _left_flap: Node2D = %LeftFlap
@onready var _right_flap: Node2D = %RightFlap
@onready var _portal: CanvasItem = %Portal


func _ready() -> void:
	super._ready()
	_place_door()
	if Engine.is_editor_hint():
		return
	_portal.modulate.a = 0.0


func _trigger() -> void:
	if _used or not enabled:
		return
	var manager := get_node("/root/SceneManager")
	if manager.get(&"is_transitioning"):
		return
	if not ResourceLoader.exists(target_scene):
		push_warning("%s: target scene not found: %s" % [name, target_scene])
		return
	var player := _find_player()
	if player == null:
		return
	_used = true
	triggered.emit()
	await _play_drop(player)
	manager.change_scene(target_scene, target_spawn, &"drop")


func _play_drop(player: CharacterBody2D) -> void:
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	var cam := _player_camera(player)
	var door_center := _door.global_position

	var setup := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	setup.tween_property(player, "global_position:x", door_center.x, center_time)
	if cam != null:
		setup.tween_property(cam, "zoom", cutscene_zoom, zoom_time)
	await setup.finished

	# Flaps hinge at the outer edges and swing down into the hole.
	var open := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	open.tween_property(_left_flap, "rotation", PI / 2.0, door_open_time)
	open.tween_property(_right_flap, "rotation", -PI / 2.0, door_open_time)
	open.tween_property(_portal, "modulate:a", 1.0, door_open_time)
	await open.finished
	_pulse_portal()
	await get_tree().create_timer(open_hold_time).timeout

	# Fall straight through the floor, speeding up like gravity, and fade out.
	player.collision_layer = 0
	player.collision_mask = 0
	player.z_index = _door.z_index - 1
	var fall := create_tween().set_parallel()
	fall.tween_property(player, "global_position:y", player.global_position.y + fall_distance, fall_time) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	fall.tween_property(player, "modulate:a", 0.0, fall_time * 0.5).set_delay(fall_time * 0.5)
	await fall.finished


func _pulse_portal() -> void:
	var pulse := create_tween().set_loops()
	pulse.tween_property(_portal, "modulate:a", 0.55, 0.6)
	pulse.tween_property(_portal, "modulate:a", 1.0, 0.6)


## The trap door sits on the floor under the exit zone, centred, as wide as the zone.
func _place_door() -> void:
	if not is_node_ready():
		return
	_door.position = Vector2(0.0, size.y / 2.0)
	var half := size.x / 2.0
	_left_flap.position = Vector2(-half, 0.0)
	_right_flap.position = Vector2(half, 0.0)
	for flap: Node2D in [_left_flap, _right_flap]:
		var panel := flap.get_child(0) as ColorRect
		panel.size = Vector2(half, 4.0)
	(_left_flap.get_child(0) as ColorRect).position = Vector2(0.0, -2.0)
	(_right_flap.get_child(0) as ColorRect).position = Vector2(-half, -2.0)
	var portal := _portal as ColorRect
	portal.position = Vector2(-half, -2.0)
	portal.size = Vector2(size.x, 6.0)


func _find_player() -> CharacterBody2D:
	for body in get_overlapping_bodies():
		if body is CharacterBody2D:
			return body
	return null


func _player_camera(player: Node) -> Camera2D:
	var cams := player.find_children("*", "Camera2D", true, false)
	return cams[0] as Camera2D if not cams.is_empty() else null

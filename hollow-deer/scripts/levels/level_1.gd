extends Node2D
## Level 1: the dungeon under the forest, built top to bottom.
## Tier 1 runs right (dip slime, encounter 1) and drops down the right side.
## Tier 2: the drop lands on a plank over a spike trench (StairsPit). Jump to the
##   middle plank, then climb the stairs to the left (encounter 2) and drop
##   through the hole.
## Tier 3: hop two small planks over a spike trench (SpikeBed), then dash from
##   the higher plank across the dash gap (encounter 3), past the Plague Rat
##   room, then the player wall-jumps up the shaft to the exit ledge.
## Every spike pit costs 1 health and puts the player back on the last plank
## (or the landing spot for SpikeBed).
##
## Placeholders until other tasks land:
## - Checkpoints/* are markers where L02 checkpoints go.
## - PlagueRatSpawn (R03, only if R01 is GO) marks where the mini boss goes;
##   the room works empty if it is cut.
## - HealthPotions: one by Checkpoint2 after encounter 2, one after encounter 3.
##
## Secret burrow (optional maze, no enemies):
## - Entrance: a fake wall at the bottom-left of Tier 3 (col 0, rows 35-36,
##   marked by a hairline crack). Walking into it drops the deer under the level.
## - The maze runs right under the level, climbs a shaft on the right side, and
##   reaches a lore room with a shrine holding a health potion (ShrinePotion).
## - Exit: a tunnel that comes out of the wall above the trap door ledge, so the
##   deer lands on the tile right before the Level 2 trap door.
## - BurrowCover holds fake (non-solid) tiles over both openings. It fades out
##   the first time the player enters the burrow.
## - CameraZones swap the camera limits while inside, so the burrow stays
##   off-screen from the main level and the main level stays off-screen from
##   the burrow until the exit tunnel.
## - EntranceSeal closes the drop shaft once the deer is in, so the only way
##   out is through the maze.

const PIT_DAMAGE := 1
## Where the deer lands after falling through the secret entrance.
const BURROW_LANDING := Vector2(8, 752)
## Entrance transition, styled after the Level 1 to 2 trap door.
const BURROW_ZOOM := Vector2(3.5, 3.5)
const BURROW_DROP_IN_HEIGHT := 96.0
const BURROW_THOUGHT := "A secret tunnel...?"
## Where the deer comes back out: the tile right before the Level 2 trap door.
const BURROW_EXIT_LANDING := Vector2(536, 384)

@onready var _player: CharacterBody2D = %Player
@onready var _hazards: Node2D = %Hazards
@onready var _camera: Camera2D = %Player.get_node("Camera2D")
@onready var _burrow_cover: CanvasItem = %BurrowCover
@onready var _camera_zones: Node2D = %BurrowCameraZones
@onready var _entrance_seal: CollisionShape2D = %EntranceSeal.get_node("CollisionShape2D")
@onready var _burrow_entrance: Area2D = %BurrowEntrance
@onready var _burrow_exit: Area2D = %BurrowExit
@onready var _under_level_zone: CameraZone = %BurrowCameraZones.get_node("UnderLevel")

var _main_limits: Rect2i
var _active_zones: Array[CameraZone] = []
## True from the burrow entrance until the exit transition. While set, the
## camera keeps the last burrow limits even in gaps no zone covers (like the
## shaft under the entrance seal), so the main level never shows from inside.
var _in_burrow := false
var _burrow_limits: Rect2i
var _burrow_revealed: bool = false
var _fade: ColorRect
var _burrow_exited: bool = false


func _ready() -> void:
	for pit: Node in _hazards.get_children():
		var area := pit as Area2D
		# Spike pits do their own damage and respawning.
		if area != null and not area is SpikePit:
			area.body_entered.connect(_on_pit_entered.bind(area))
	_main_limits = Rect2i(_camera.limit_left, _camera.limit_top,
			_camera.limit_right - _camera.limit_left, _camera.limit_bottom - _camera.limit_top)
	for node: Node in _camera_zones.get_children():
		var zone := node as CameraZone
		if zone != null:
			zone.body_entered.connect(_on_zone_entered.bind(zone))
			zone.body_exited.connect(_on_zone_exited.bind(zone))
	_burrow_entrance.body_entered.connect(_on_burrow_entrance_entered)
	_burrow_exit.body_entered.connect(_on_burrow_exit_entered)
	_fade = _make_fade_overlay()


func _on_pit_entered(body: Node2D, pit: Area2D) -> void:
	if body != _player:
		return
	var respawn := pit.get_node("Respawn") as Node2D
	_player.set_deferred("global_position", respawn.global_position)
	_player.set_deferred("velocity", Vector2.ZERO)
	if _player.has_method("take_damage"):
		_player.call_deferred("take_damage", PIT_DAMAGE)
	for camera: Camera2D in _player.find_children("*", "Camera2D", true, false):
		camera.call_deferred("reset_smoothing")


## Walking into the fake wall plays a short drop transition, like the trap door
## into Level 2: control is taken away, the camera zooms in, the deer drops
## through the floor and fades to black, then falls into the maze while the
## camera eases back out. Ends with a thought bubble. No input needed.
func _on_burrow_entrance_entered(body: Node2D) -> void:
	if body != _player or _burrow_revealed:
		return
	_reveal_burrow()
	if _player.has_method("cancel_dash"):
		_player.call("cancel_dash")
	# Ends a swing in progress, or the idle/walk animations below would cut
	# it off and leave the deer stuck mid-attack.
	if _player.has_method("finish_attack"):
		_player.call("finish_attack")
	_player.set_physics_process(false)
	_player.velocity = Vector2.ZERO
	var normal_zoom := _camera.zoom
	var sprite := _player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite != null:
		sprite.play("idle")

	# 1. Settle over the gap and zoom in.
	var setup := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	setup.tween_property(_player, "global_position:x", BURROW_LANDING.x, 0.35)
	setup.tween_property(_camera, "zoom", BURROW_ZOOM, 0.7)
	await setup.finished
	await get_tree().create_timer(0.25).timeout

	# 2. Drop through the floor, speeding up like gravity, and fade to black.
	if sprite != null:
		sprite.play("jump")
	var fall := create_tween().set_parallel()
	fall.tween_property(_player, "global_position:y", _player.global_position.y + 48.0, 0.8) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	fall.tween_property(_player, "modulate:a", 0.0, 0.4).set_delay(0.4)
	fall.tween_property(_fade, "color:a", 1.0, 0.5).set_delay(0.35)
	await fall.finished

	# 3. Behind the black: move into the maze and switch the camera over.
	_player.global_position = BURROW_LANDING - Vector2(0, BURROW_DROP_IN_HEIGHT)
	_player.modulate.a = 1.0
	_in_burrow = true
	_active_zones.erase(_under_level_zone)
	_active_zones.append(_under_level_zone)
	_apply_camera_limits()
	_camera.reset_smoothing()
	await get_tree().create_timer(0.15).timeout

	# 4. Fade back in while the deer falls the last stretch onto the tunnel floor.
	var arrive := create_tween().set_parallel()
	arrive.tween_property(_fade, "color:a", 0.0, 0.5)
	arrive.tween_property(_player, "global_position:y", BURROW_LANDING.y, 1.3) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await arrive.finished
	_player.set_physics_process(true)
	create_tween().tween_property(_camera, "zoom", normal_zoom, 1.0) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	ThoughtBubble.show_on(_player, BURROW_THOUGHT, 2.5, Vector2(2, -22), true)


## Leaving the maze plays the same blackout transition in reverse: the camera
## zooms in, the deer fades to black in the exit tunnel, then drops back into
## Level 1 onto the tile right before the trap door while the camera eases out.
func _on_burrow_exit_entered(body: Node2D) -> void:
	# Only a real burrow visit can exit; the area also touches the trap-door floor.
	if body != _player or _burrow_exited or not _in_burrow:
		return
	_burrow_exited = true
	if _player.has_method("cancel_dash"):
		_player.call("cancel_dash")
	# Ends a swing in progress, or the idle/walk animations below would cut
	# it off and leave the deer stuck mid-attack.
	if _player.has_method("finish_attack"):
		_player.call("finish_attack")
	_player.set_physics_process(false)
	_player.velocity = Vector2.ZERO
	var normal_zoom := _camera.zoom
	var sprite := _player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite != null:
		sprite.play("idle")

	# 1. Zoom in, then the deer walks on into the dark and fades to black.
	var setup := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	setup.tween_property(_camera, "zoom", BURROW_ZOOM, 0.7)
	await setup.finished
	if sprite != null:
		sprite.play("walk")
	var leave := create_tween().set_parallel()
	leave.tween_property(_player, "global_position:x", _player.global_position.x - 24.0, 0.8)
	leave.tween_property(_player, "modulate:a", 0.0, 0.4).set_delay(0.4)
	leave.tween_property(_fade, "color:a", 1.0, 0.5).set_delay(0.35)
	await leave.finished

	# 2. Behind the black: back to Level 1, above the tile before the trap door.
	if sprite != null:
		sprite.play("jump")
	_player.global_position = BURROW_EXIT_LANDING - Vector2(0, BURROW_DROP_IN_HEIGHT)
	_player.modulate.a = 1.0
	_in_burrow = false
	_active_zones.clear()
	_apply_camera_limits()
	_camera.reset_smoothing()
	await get_tree().create_timer(0.15).timeout

	# 3. Fade back in while the deer drops onto the ledge.
	var arrive := create_tween().set_parallel()
	arrive.tween_property(_fade, "color:a", 0.0, 0.5)
	arrive.tween_property(_player, "global_position:y", BURROW_EXIT_LANDING.y, 1.3) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await arrive.finished
	_player.set_physics_process(true)
	create_tween().tween_property(_camera, "zoom", normal_zoom, 1.0) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Full-screen black used by the burrow entrance and exit transitions.
func _make_fade_overlay() -> ColorRect:
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	var rect := ColorRect.new()
	rect.color = Color(0, 0, 0, 0)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(rect)
	return rect


func _on_zone_entered(body: Node2D, zone: CameraZone) -> void:
	if body != _player:
		return
	_active_zones.erase(zone)
	_active_zones.append(zone)
	_apply_camera_limits()


func _on_zone_exited(body: Node2D, zone: CameraZone) -> void:
	if body != _player:
		return
	_active_zones.erase(zone)
	_apply_camera_limits()


func _apply_camera_limits() -> void:
	var rect: Rect2i = _main_limits
	if not _active_zones.is_empty():
		rect = _active_zones.back().limits
		_burrow_limits = rect
	elif _in_burrow:
		rect = _burrow_limits
	_camera.limit_left = rect.position.x
	_camera.limit_top = rect.position.y
	_camera.limit_right = rect.end.x
	_camera.limit_bottom = rect.end.y


func _reveal_burrow() -> void:
	if _burrow_revealed:
		return
	_burrow_revealed = true
	# Close the drop behind the deer so it can't climb back to Level 1.
	_entrance_seal.set_deferred("disabled", false)
	create_tween().tween_property(_burrow_cover, "modulate:a", 0.0, 0.6)

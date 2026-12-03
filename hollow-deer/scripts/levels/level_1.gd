extends Node2D
## Level 1: the dungeon under the forest, built top to bottom.
## Tier 1 runs right (dip slime, encounter 1) and drops down the right side.
## Tier 2 climbs stairs to the left (encounter 2) and drops through the hole.
## Tier 3 runs right over a dash gap (encounter 3), past the Plague Rat room,
## then the player wall-jumps up the shaft to the exit ledge.
##
## Placeholders until other tasks land:
## - Checkpoints/* are markers where L02 checkpoints go.
## - Walkers named Rat* stand in for rats until E03.
## - PlagueRatSpawn (R03, only if R01 is GO) and HealthPotionSpot (L08) mark
##   where those go; the room works empty if the mini boss is cut.
## - Falling into the dash-gap pit sends the player to the last checkpoint.
##   Once P06 lands, pits also deal 1 damage through the player's take_damage().
## - Left-click hits nearby enemies until the scythe (P04) exists.
##
## Secret burrow (optional maze, no enemies):
## - Entrance: a fake wall at the bottom-left of Tier 3 (col 0, rows 35-36,
##   marked by a hairline crack). Walking into it drops the deer under the level.
## - The maze runs right under the level, climbs a shaft on the right side, and
##   reaches a lore room with a health potion and ammo on a shrine.
## - Exit: a tunnel that comes out of the wall above the trap door ledge, so the
##   deer lands on the tile right before the Level 2 trap door.
## - BurrowCover holds fake (non-solid) tiles over both openings. It fades out
##   the first time the player enters the burrow.
## - CameraZones swap the camera limits while inside, so the burrow stays
##   off-screen from the main level and the main level stays off-screen from
##   the burrow until the exit tunnel.
## - EntranceSeal closes the drop shaft once the deer is in, so the only way
##   out is through the maze.

const DEBUG_ATTACK_RANGE := 24.0
const PIT_DAMAGE := 1
## Where the deer lands after falling through the secret entrance.
const BURROW_LANDING := Vector2(8, 752)
const BURROW_FALL_TIME := 0.6

@onready var _player: CharacterBody2D = %Player
@onready var _enemies: Node2D = %Enemies
@onready var _hazards: Node2D = %Hazards
@onready var _camera: Camera2D = %Player.get_node("Camera2D")
@onready var _burrow_cover: CanvasItem = %BurrowCover
@onready var _camera_zones: Node2D = %BurrowCameraZones
@onready var _entrance_seal: CollisionShape2D = %EntranceSeal.get_node("CollisionShape2D")
@onready var _burrow_entrance: Area2D = %BurrowEntrance
@onready var _under_level_zone: CameraZone = %BurrowCameraZones.get_node("UnderLevel")

var _main_limits: Rect2i
var _active_zones: Array[CameraZone] = []
var _burrow_revealed: bool = false


func _ready() -> void:
	for pit: Node in _hazards.get_children():
		var area := pit as Area2D
		if area != null:
			area.body_entered.connect(_on_pit_entered.bind(area))
	_main_limits = Rect2i(_camera.limit_left, _camera.limit_top,
			_camera.limit_right - _camera.limit_left, _camera.limit_bottom - _camera.limit_top)
	for node: Node in _camera_zones.get_children():
		var zone := node as CameraZone
		if zone != null:
			zone.body_entered.connect(_on_zone_entered.bind(zone))
			zone.body_exited.connect(_on_zone_exited.bind(zone))
	_burrow_entrance.body_entered.connect(_on_burrow_entrance_entered)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("attack") or _player.has_method("attack"):
		return
	for node: Node in _enemies.find_children("*", "EnemyBase", true, false):
		var enemy := node as EnemyBase
		if enemy.global_position.distance_to(_player.global_position) <= DEBUG_ATTACK_RANGE:
			enemy.take_damage(1)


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


## Walking into the fake wall drops the deer into the burrow on its own:
## control is taken away, the camera switches to the maze, and the deer falls
## to the start of the maze. No input needed, and no wall cling on the way down.
func _on_burrow_entrance_entered(body: Node2D) -> void:
	if body != _player or _burrow_revealed:
		return
	_reveal_burrow()
	_player.set_physics_process(false)
	_player.velocity = Vector2.ZERO
	_active_zones.erase(_under_level_zone)
	_active_zones.append(_under_level_zone)
	_apply_camera_limits()
	var sprite := _player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite != null:
		sprite.play("jump")
	var fall := create_tween()
	fall.tween_property(_player, "global_position", BURROW_LANDING, BURROW_FALL_TIME) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await fall.finished
	_player.set_physics_process(true)


func _on_zone_entered(body: Node2D, zone: CameraZone) -> void:
	if body != _player:
		return
	_active_zones.erase(zone)
	_active_zones.append(zone)
	_apply_camera_limits()
	_reveal_burrow()


func _on_zone_exited(body: Node2D, zone: CameraZone) -> void:
	if body != _player:
		return
	_active_zones.erase(zone)
	_apply_camera_limits()


func _apply_camera_limits() -> void:
	var rect: Rect2i = _main_limits if _active_zones.is_empty() else _active_zones.back().limits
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

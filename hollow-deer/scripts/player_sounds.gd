class_name PlayerSounds
extends Node
## Plays the player's sounds by listening to their signals, like EnemySounds,
## so the movement and combat code doesn't know about audio.
## A heartbeat repeats while the player is nearly dead. Unlike the one-shots it
## plays from this node, so it stops when the player is freed (e.g. a restart).

## One beat of the low health heartbeat.
signal heart_beat
## The heartbeat stopped, from healing or dying.
signal heart_calmed

@export var attack_sound: AudioStream
@export var dash_sound: AudioStream
@export var jump_sound: AudioStream
@export var wall_jump_sound: AudioStream
@export var land_sound: AudioStream
@export var gun_sound: AudioStream
@export var gun_empty_sound: AudioStream
## Jumps and landings happen constantly, so they sit under the combat sounds.
@export var movement_volume_db: float = -10.0
## Landing slower than this is silent, so stepping down a tiny ledge or
## appearing at the start of a level doesn't thud.
@export var min_land_speed: float = 100.0
## The heartbeat plays at this much health or less.
@export var low_health: int = 1

@onready var _heartbeat: AudioStreamPlayer = %Heartbeat
@onready var _heartbeat_timer: Timer = %HeartbeatTimer


func _ready() -> void:
	_heartbeat_timer.timeout.connect(_beat)


## The player needs attack_started, dash_started, jumped, wall_jumped,
## landed(fall_speed) and health_changed(current, maximum).
func track(player: Node2D) -> void:
	player.connect("attack_started", _play.bind(player, &"attack_sound"))
	player.connect("dash_started", _play.bind(player, &"dash_sound"))
	player.connect("jumped", _play.bind(player, &"jump_sound", movement_volume_db))
	player.connect("wall_jumped", _play.bind(player, &"wall_jump_sound", movement_volume_db))
	player.connect("landed", _on_landed.bind(player))
	player.connect("health_changed", _on_health_changed)


## The gun needs fired and clicked_empty.
func track_gun(gun: Node2D) -> void:
	gun.connect("fired", _play.bind(gun, &"gun_sound"))
	gun.connect("clicked_empty", _play.bind(gun, &"gun_empty_sound"))


func is_heart_beating() -> bool:
	return not _heartbeat_timer.is_stopped()


func _play(player: Node2D, sound: StringName, volume_db: float = 0.0) -> void:
	AudioManager.play_sfx(get(sound) as AudioStream, player.global_position, 400.0, volume_db)


func _on_landed(fall_speed: float, player: Node2D) -> void:
	if fall_speed >= min_land_speed:
		_play(player, &"land_sound", movement_volume_db)


func _on_health_changed(current: int, _maximum: int) -> void:
	# At 0 the player is dead, so it stops.
	var is_low := current > 0 and current <= low_health
	if is_low and not is_heart_beating():
		_beat()
		_heartbeat_timer.start()
	elif not is_low and is_heart_beating():
		_heartbeat_timer.stop()
		_heartbeat.stop()
		heart_calmed.emit()


func _beat() -> void:
	_heartbeat.play()
	heart_beat.emit()

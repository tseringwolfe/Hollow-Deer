class_name WolfSounds
extends Node
## Plays the Wolf's sounds and fight music by listening to its signals, the way
## BossHealthBar does, so the fight code doesn't know about audio.
## Each attack has its own windup sound, so players can tell what is coming.

## The whole arena should hear the Wolf.
const HEARING_DISTANCE := 1000.0

@export var fight_music: AudioStream
## Opens the fight.
@export var howl_sound: AudioStream
## Plays when phases 2 and 3 begin.
@export var roar_sound: AudioStream
@export var hurt_sound: AudioStream
@export var death_sound: AudioStream
## Played when an attack's windup begins. Keys are the Wolf's attack names.
@export var windup_sounds: Dictionary[StringName, AudioStream] = {}
## Played when the windup ends and the attack comes out.
@export var attack_sounds: Dictionary[StringName, AudioStream] = {}

var _boss: Node2D
var _last_health: int = 0


func track(boss: WolfBoss) -> void:
	_boss = boss
	boss.fight_started.connect(_on_fight_started)
	boss.fight_reset.connect(AudioManager.play_scene_music)
	boss.died.connect(_on_died)
	boss.phase_changed.connect(_on_phase_changed)
	boss.health_changed.connect(_on_health_changed)
	boss.attack_started.connect(
		func(attack: StringName) -> void: _play(windup_sounds.get(attack)))
	boss.attack_released.connect(
		func(attack: StringName) -> void: _play(attack_sounds.get(attack)))


func _play(stream: AudioStream) -> void:
	AudioManager.play_sfx(stream, _boss.global_position, HEARING_DISTANCE)


func _on_fight_started() -> void:
	AudioManager.play_music(fight_music)
	_play(howl_sound)


func _on_phase_changed(phase: int) -> void:
	# Also emitted for phase 1, when the howl plays instead.
	if phase > 1:
		_play(roar_sound)


func _on_health_changed(current: int, _maximum: int) -> void:
	# Going up means a new fight; zero means the death sound plays instead.
	if current < _last_health and current > 0:
		_play(hurt_sound)
	_last_health = current


func _on_died() -> void:
	_play(death_sound)
	AudioManager.play_scene_music()

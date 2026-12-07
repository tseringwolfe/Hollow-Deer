class_name EnemySounds
extends Node
## Plays an enemy's sounds by listening to its signals, so the AI code doesn't
## know about audio. The enemy wires itself up with track(self).
## Slime and Rat swap in their own sounds in the Inspector.

@export var attack_sound: AudioStream
@export var hurt_sound: AudioStream
@export var death_sound: AudioStream


## The enemy needs attack_started, hurt and died.
func track(enemy: Node2D) -> void:
	enemy.connect("attack_started", _play.bind(enemy, &"attack_sound"))
	enemy.connect("hurt", _play.bind(enemy, &"hurt_sound"))
	enemy.connect("died", _play.bind(enemy, &"death_sound"))


func _play(enemy: Node2D, sound: StringName) -> void:
	AudioManager.play_sfx(get(sound) as AudioStream, enemy.global_position)

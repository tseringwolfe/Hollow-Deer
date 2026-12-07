class_name LowHealthGlow
extends CanvasLayer
## Red glow around the edges of the screen while the player's heart is pounding.
## Pulses on each beat, and never fully fades in between.

const BEAT_TIME := 0.1
const FADE_TIME := 0.7

## How visible it is on a beat, and between beats.
@export_range(0.0, 1.0) var beat_alpha: float = 0.6
@export_range(0.0, 1.0) var rest_alpha: float = 0.2

var _tween: Tween

@onready var _glow: TextureRect = %Glow


func _ready() -> void:
	_glow.modulate.a = 0.0


func track(sounds: PlayerSounds) -> void:
	sounds.heart_beat.connect(_on_heart_beat)
	sounds.heart_calmed.connect(_fade_to.bind(0.0))


func get_alpha() -> float:
	return _glow.modulate.a


func _on_heart_beat() -> void:
	_fade_to(beat_alpha, BEAT_TIME)
	_tween.tween_property(_glow, "modulate:a", rest_alpha, FADE_TIME)


func _fade_to(alpha: float, time: float = FADE_TIME) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_glow, "modulate:a", alpha, time)

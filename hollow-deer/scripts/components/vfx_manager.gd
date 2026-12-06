extends Node

const VFX_SCENES = {
	"dash": preload("res://scenes/components/vfx/dash_smoke.tscn"),
	"air_dash": preload("res://scenes/components/vfx/air_dash_smoke.tscn"),
	"small_slash": preload("res://scenes/components/vfx/small_slash.tscn"),
	"landing_dust": preload("res://scenes/components/vfx/landing_dust.tscn"),
	"wall_dust": preload("res://scenes/components/vfx/wall_dust.tscn"),
	"death_explosion": preload("res://scenes/components/vfx/death_explosion.tscn"),
}

var _is_hit_stopped := false
var _hit_stop_end := 0.0

# TODO: create dictionary for clean function declaration

func play_animation(effect_name: String, position: Vector2, flip_h: bool, offset: Vector2 = Vector2.ZERO, angle: float = 0.0) -> void:
	if not VFX_SCENES.has(effect_name):
		push_warning("Unknown VFX: " + effect_name)
		return

	var parent := _get_effect_parent()
	if parent == null:
		return

	var effect:Node2D = VFX_SCENES[effect_name].instantiate()
	parent.add_child(effect)
	effect.global_position = position
	
	var sprite := effect.get_node("AnimatedSprite2D")
	sprite.global_position += offset
	sprite.flip_h = flip_h
	sprite.rotation = angle

func play_particle(effect_name: String, position: Vector2, offset: Vector2 = Vector2.ZERO, color: Color = Color.WHITE) -> void:
	if not VFX_SCENES.has(effect_name):
		push_warning("Unknown VFX: " + effect_name)
		return
		
	var parent := _get_effect_parent()
	if parent == null:
		return

	var effect: GPUParticles2D = VFX_SCENES[effect_name].instantiate()
	parent.add_child(effect)
	
	effect.global_position = position + offset
	effect.modulate = color
	effect.restart()
	effect.finished.connect(effect.queue_free, CONNECT_ONE_SHOT)

# Nearly freezes the game for a moment so hits feel heavy. Lives here rather than
# on whoever was hit, so it always ends even if they are freed meanwhile.
# If one is already running, whichever ends later wins.
func hit_stop(duration: float) -> void:
	_hit_stop_end = maxf(_hit_stop_end, _now() + duration)
	if _is_hit_stopped:
		return # The first call below is still waiting, and will wait for this one too.
	_is_hit_stopped = true
	Engine.time_scale = 0.05
	while _now() < _hit_stop_end:
		await get_tree().create_timer(_hit_stop_end - _now(), true, false, true).timeout
	Engine.time_scale = 1.0
	_is_hit_stopped = false

# Real seconds, unaffected by time_scale.
func _now() -> float:
	return Time.get_ticks_msec() / 1000.0

func _get_effect_parent() -> Node:
	var tree := get_tree()
	if tree.current_scene != null:
		return tree.current_scene
	return tree.root

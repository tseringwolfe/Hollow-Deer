extends Node

const VFX_SCENES = {
	"dash": preload("res://scenes/components/vfx/dash_smoke.tscn"),
	"air_dash": preload("res://scenes/components/vfx/air_dash_smoke.tscn"),
	"small_slash": preload("res://scenes/components/vfx/small_slash.tscn"),
	"landing_dust": preload("res://scenes/components/vfx/landing_dust.tscn"),
	"wall_dust": preload("res://scenes/components/vfx/wall_dust.tscn"),
	"death_explosion": preload("res://scenes/components/vfx/death_explosion.tscn"),
}

# TODO: create dictionary for clean function declaration

func play_animation(effect_name: String, position: Vector2, flip_h: bool, offset: Vector2 = Vector2.ZERO) -> void:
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
	effect.emitting = true
	effect.finished.connect(effect.queue_free, CONNECT_ONE_SHOT)

func _get_effect_parent() -> Node:
	var tree := get_tree()
	if tree.current_scene != null:
		return tree.current_scene
	return tree.root

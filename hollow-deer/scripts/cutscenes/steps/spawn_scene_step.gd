class_name SpawnSceneStep
extends CutsceneStep
## Instances a scene at a marker, sets some of its properties, and remembers it
## under spawn_key so later steps (WaitForSignalStep, CallMethodStep) can target
## it by that name. The director emits node_spawned so the level can connect to it.

@export var scene: PackedScene
## Where it appears, relative to the level.
@export var at: NodePath
## Property name -> value, set before it enters the tree (e.g. drop_time).
@export var properties: Dictionary = {}
## Later steps use this name in place of a node path.
@export var spawn_key: StringName = &""


func run(director: CutsceneDirector) -> void:
	if scene == null:
		push_warning("SpawnSceneStep: no scene set")
		return
	var node := scene.instantiate()
	for property: Variant in properties:
		node.set(StringName(property), properties[property])
	var marker := director.resolve(at) as Node2D
	var parent := director.get_level()
	parent.add_child(node)
	if node is Node2D and marker != null:
		(node as Node2D).global_position = marker.global_position
	director.register_spawn(spawn_key, node)

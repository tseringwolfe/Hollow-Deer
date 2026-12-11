class_name CallMethodStep
extends CutsceneStep
## Calls a method on a node, e.g. set_collectible(true) on the antlers once the
## player is back in control. Use sparingly: most beats should be their own step.

## A node path relative to the level, or the spawn_key of a SpawnSceneStep.
@export var target: NodePath
@export var method: StringName = &""
@export var args: Array = []


func run(director: CutsceneDirector) -> void:
	var node := director.resolve(target)
	if node == null or not node.has_method(method):
		push_warning("CallMethodStep: %s has no method %s" % [target, method])
		return
	node.callv(method, args)

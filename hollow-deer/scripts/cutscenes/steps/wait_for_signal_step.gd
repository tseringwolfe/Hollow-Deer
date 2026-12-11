class_name WaitForSignalStep
extends CutsceneStep
## Holds until a node emits a signal, e.g. the antlers' landed.

## A node path relative to the level, or the spawn_key of a SpawnSceneStep.
@export var source: NodePath
@export var signal_name: StringName = &""
## Gives up after this many seconds so a missed signal can't hang the cutscene. 0 waits forever.
@export var timeout: float = 10.0


func run(director: CutsceneDirector) -> void:
	var node := director.resolve(source)
	if node == null or not node.has_signal(signal_name):
		push_warning("WaitForSignalStep: %s has no signal %s" % [source, signal_name])
		return
	var state := {"fired": false}
	var arg_count := 0
	for info: Dictionary in node.get_signal_list():
		if info.name == signal_name:
			arg_count = (info.args as Array).size()
	var on_fire := func() -> void: state.fired = true
	var callback := on_fire.unbind(arg_count) if arg_count > 0 else on_fire
	node.connect(signal_name, callback, CONNECT_ONE_SHOT)
	var elapsed := 0.0
	while not state.fired and is_instance_valid(node):
		if timeout > 0.0 and elapsed >= director.scaled(timeout):
			push_warning("WaitForSignalStep: timed out waiting for %s.%s" % [source, signal_name])
			break
		await director.get_tree().process_frame
		elapsed += director.get_process_delta_time()

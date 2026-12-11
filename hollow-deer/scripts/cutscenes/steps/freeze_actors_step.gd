class_name FreezeActorsStep
extends CutsceneStep
## Stops (or restarts) the player and other actors so nothing moves or attacks
## during a cutscene. Each path can be an actor or a container: every
## CharacterBody2D under it is frozen too. The director unfreezes anything
## still frozen when the cutscene ends, so a cutscene can't leave the player stuck.

@export var frozen: bool = true
@export var include_player: bool = true
## Other actors or containers of actors, relative to the level (e.g. Enemies, Wolf).
@export var actors: Array[NodePath] = []


func run(director: CutsceneDirector) -> void:
	var nodes := _selected(director)
	if frozen:
		director.freeze(nodes)
	else:
		director.unfreeze(nodes)


func _selected(director: CutsceneDirector) -> Array[Node]:
	var nodes: Array[Node] = []
	if include_player and director.get_player() != null:
		nodes.append(director.get_player())
	for path: NodePath in actors:
		var node := director.resolve(path)
		if node == null:
			push_warning("FreezeActorsStep: no node at %s" % path)
			continue
		if node is CharacterBody2D:
			nodes.append(node)
		nodes.append_array(node.find_children("*", "CharacterBody2D", true, false))
	return nodes

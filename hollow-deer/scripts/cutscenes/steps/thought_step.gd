class_name ThoughtStep
extends CutsceneStep
## A thought bubble over a character (the deer by default).

@export_multiline var text: String = ""
## Who is thinking, relative to the level. Empty means the player.
@export var speaker: NodePath
@export var duration: float = 2.5
@export var offset: Vector2 = Vector2(0, -22)


func run(director: CutsceneDirector) -> void:
	var who := director.resolve(speaker) as Node2D if not speaker.is_empty() else director.get_player()
	if who == null:
		push_warning("ThoughtStep: no speaker at %s" % speaker)
		return
	var bubble := ThoughtBubble.show_on(who, text, director.scaled(duration), offset,
			false, director.scaled(1.0))
	# Done when the bubble has faded out and freed itself.
	if is_instance_valid(bubble) and bubble.is_inside_tree():
		await bubble.tree_exited

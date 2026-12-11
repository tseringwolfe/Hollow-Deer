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
	ThoughtBubble.show_on(who, text, director.scaled(duration), offset)
	# The bubble fades in for 0.25 s and out for 0.4 s around its duration.
	await director.wait(duration + 0.65)

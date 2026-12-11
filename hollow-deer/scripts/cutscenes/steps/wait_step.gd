class_name WaitStep
extends CutsceneStep
## Holds for a number of seconds.

@export var seconds: float = 1.0


func run(director: CutsceneDirector) -> void:
	await director.wait(seconds)

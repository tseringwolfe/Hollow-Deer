class_name CutsceneStep
extends Resource
## One instruction in an in-level cutscene (Command pattern). CutsceneDirector
## runs a list of these in order. Each step knows how to carry itself out, so a
## new cutscene is a new list of steps in the Inspector, not new code.
## Subclasses override run(). It may await (camera moves, waits); the director
## awaits it before the next step unless wait_for_finish is off.

## If off, the director starts this step and moves straight on, so it plays
## alongside the next steps (for example a thought bubble during a camera pan).
@export var wait_for_finish: bool = true


func run(_director: CutsceneDirector) -> void:
	pass


## Short label for logs and the step_started signal.
func describe() -> String:
	return get_script().get_global_name()

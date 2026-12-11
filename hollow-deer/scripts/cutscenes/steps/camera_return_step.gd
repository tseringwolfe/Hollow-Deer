class_name CameraReturnStep
extends CutsceneStep
## Eases the cutscene camera back to the player's view, then hands the view back
## to the player camera.

@export var duration: float = 0.8


func run(director: CutsceneDirector) -> void:
	await director.return_camera(duration)

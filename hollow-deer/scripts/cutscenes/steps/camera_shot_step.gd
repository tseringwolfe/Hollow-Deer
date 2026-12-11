class_name CameraShotStep
extends CutsceneStep
## Takes the camera away from the player and eases it to a point in the level,
## zooming as it goes. The player camera's limits still apply.

## Node to frame (usually a Marker2D), relative to the level.
@export var target: NodePath
## Moves the shot off the target, e.g. up so a falling object stays in frame.
@export var offset: Vector2 = Vector2.ZERO
## Zoom at the end of the move. The player camera is 2x.
@export var zoom: Vector2 = Vector2(4.0, 4.0)
@export var duration: float = 0.8


func run(director: CutsceneDirector) -> void:
	var node := director.resolve(target) as Node2D
	if node == null:
		push_warning("CameraShotStep: no Node2D at %s" % target)
		return
	var cam := director.take_camera()
	await director.move_camera(cam, node.global_position + offset, zoom, duration)

class_name CameraShakeStep
extends CutsceneStep
## Shakes whichever camera is showing (the cutscene camera or the player's).

@export var strength: float = 4.0
@export var duration: float = 0.4


func run(director: CutsceneDirector) -> void:
	var cam := director.get_viewport().get_camera_2d()
	if cam == null:
		return
	var base := cam.offset
	var tween := director.create_tween()
	var shakes := maxi(int(duration / 0.05), 1)
	for i: int in shakes:
		var fade := 1.0 - float(i) / shakes
		var jolt := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength * fade
		tween.tween_property(cam, "offset", base + jolt, director.scaled(0.05))
	tween.tween_property(cam, "offset", base, director.scaled(0.05))
	await tween.finished

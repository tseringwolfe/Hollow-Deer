class_name PlaySoundStep
extends CutsceneStep
## Plays a one-shot sound at a point in the level (the camera's view by default).

@export var sound: AudioStream
## Where the sound comes from, relative to the level. Empty means screen centre.
@export var at: NodePath
@export var volume_db: float = 0.0


func run(director: CutsceneDirector) -> void:
	if sound == null:
		return
	var node := director.resolve(at) as Node2D if not at.is_empty() else null
	if not at.is_empty() and node == null:
		push_warning("PlaySoundStep: no Node2D at %s, using screen centre" % at)
	var pos: Vector2
	if node != null:
		pos = node.global_position
	else:
		var cam := director.get_viewport().get_camera_2d()
		if cam == null:
			push_warning("PlaySoundStep: no camera to place the sound")
			return
		pos = cam.get_screen_center_position()
	AudioManager.play_sfx(sound, pos, 400.0, volume_db)

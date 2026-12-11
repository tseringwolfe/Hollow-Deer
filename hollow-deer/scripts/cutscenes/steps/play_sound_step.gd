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
	var pos := node.global_position if node != null \
			else director.get_viewport().get_camera_2d().get_screen_center_position()
	AudioManager.play_sfx(sound, pos, 400.0, volume_db)

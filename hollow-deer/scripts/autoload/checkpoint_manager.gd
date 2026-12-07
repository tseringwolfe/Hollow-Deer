extends Node
## Stores the last checkpoint the player touched, so the HUD's death menu can
## send them back to it. Autoload singleton. Respawn is triggered by the player
## pressing the button, not by this script.

signal checkpoint_set(scene_path: String, checkpoint_name: StringName)

var active_scene_path: String = ""
var active_checkpoint: StringName = &""


func _ready() -> void:
	SceneManager.scene_changed.connect(_on_scene_changed)


## Saved checkpoints don't carry across levels: each level starts fresh so the
## Respawn button on the death menu falls back to a plain level restart until
## the player touches a checkpoint in the new level.
func _on_scene_changed(new_scene: Node) -> void:
	if new_scene == null:
		return
	if active_scene_path != "" and new_scene.scene_file_path != active_scene_path:
		clear()


func has_checkpoint() -> bool:
	return active_scene_path != "" and active_checkpoint != &""


func set_checkpoint(scene_path: String, checkpoint_name: StringName) -> void:
	if scene_path == active_scene_path and checkpoint_name == active_checkpoint:
		return
	active_scene_path = scene_path
	active_checkpoint = checkpoint_name
	checkpoint_set.emit(scene_path, checkpoint_name)


func clear() -> void:
	active_scene_path = ""
	active_checkpoint = &""


## Reloads the saved checkpoint's scene and spawns the player there.
## Without a saved checkpoint, reloads the current scene at its default spawn.
func respawn() -> void:
	if has_checkpoint():
		SceneManager.change_scene(active_scene_path, active_checkpoint)
	else:
		SceneManager.reload_current_scene()

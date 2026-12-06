extends Node
## Stores the last checkpoint the player touched, and respawns there on death.
## Autoload singleton. Listens for SceneManager.scene_changed and hooks the
## player's died signal in the new scene so death triggers a respawn.

signal checkpoint_set(scene_path: String, checkpoint_name: StringName)

## How long to wait after death before the screen fades and the player respawns.
## Gives a death animation time to play.
@export var respawn_delay: float = 0.6

var active_scene_path: String = ""
var active_checkpoint: StringName = &""


func _ready() -> void:
	SceneManager.scene_changed.connect(_on_scene_changed)
	# The first scene is loaded before this autoload connects, so hook its player manually.
	call_deferred("_hook_current_player")


func _on_scene_changed(new_scene: Node) -> void:
	_hook_player_in(new_scene)


func _hook_current_player() -> void:
	var scene := get_tree().current_scene
	if scene != null:
		_hook_player_in(scene)


func _hook_player_in(scene: Node) -> void:
	var player := scene.find_child(SceneManager.PLAYER_NODE_NAME, true, false)
	if player == null or not player.has_signal("died"):
		return
	if not player.died.is_connected(_on_player_died):
		player.died.connect(_on_player_died)


func _on_player_died() -> void:
	await get_tree().create_timer(respawn_delay).timeout
	respawn()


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

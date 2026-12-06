class_name Checkpoint
extends Area2D
## A respawn point. When the player enters the area, the next death sends them
## back here. The node's name doubles as the spawn-point name SceneManager uses,
## so name each Checkpoint uniquely within its level (e.g. "CheckpointA").

signal activated

@export_node_path("Node2D") var visual_path: NodePath
@export var active_color: Color = Color(0.5, 1.0, 0.45, 1.0)

var _activated: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_maybe_restore_active_visual()


func _on_body_entered(body: Node) -> void:
	if _activated:
		return
	if body.name != SceneManager.PLAYER_NODE_NAME and not body.is_in_group("player"):
		return
	var scene := get_tree().current_scene
	if scene == null:
		return
	_activated = true
	CheckpointManager.set_checkpoint(scene.scene_file_path, name)
	_apply_active_visual()
	activated.emit()


## When the player respawns, this scene is fresh. Re-paint the one checkpoint
## that matches the saved name so the player can see which is active.
func _maybe_restore_active_visual() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	if CheckpointManager.active_scene_path != scene.scene_file_path:
		return
	if CheckpointManager.active_checkpoint != name:
		return
	_activated = true
	_apply_active_visual()


func _apply_active_visual() -> void:
	var node := get_node_or_null(visual_path) if not visual_path.is_empty() else null
	if node == null:
		return
	for poly: Polygon2D in node.find_children("*", "Polygon2D", true, false):
		poly.color = active_color

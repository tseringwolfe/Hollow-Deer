class_name Checkpoint
extends Area2D
## A respawn point. When the player enters the area, the next death sends them
## back here. The node's name doubles as the spawn-point name SceneManager uses,
## so name each Checkpoint uniquely within its level (e.g. "CheckpointA").
##
## Only one checkpoint in a scene is visually active at a time: whichever matches
## CheckpointManager's saved name. A player revisiting an earlier checkpoint
## moves the save back to it.

signal activated

@export_node_path("Node2D") var visual_path: NodePath
@export var active_color: Color = Color(0.5, 1.0, 0.45, 1.0)

var _is_active: bool = false
## Original per-Polygon2D colors so we can restore when this checkpoint stops
## being the active one.
var _default_colors: Dictionary = {}


func _ready() -> void:
	_cache_default_colors()
	body_entered.connect(_on_body_entered)
	CheckpointManager.checkpoint_set.connect(_on_checkpoint_set)
	_sync_visual_to_manager()


func _on_body_entered(body: Node) -> void:
	if body.name != SceneManager.PLAYER_NODE_NAME and not body.is_in_group("player"):
		return
	var scene := get_tree().current_scene
	if scene == null:
		return
	# Always register on entry so a return visit can move the save back here.
	# CheckpointManager.set_checkpoint() short-circuits if the save is unchanged.
	CheckpointManager.set_checkpoint(scene.scene_file_path, name)


func _on_checkpoint_set(scene_path: String, checkpoint_name: StringName) -> void:
	var scene := get_tree().current_scene
	if scene == null or scene.scene_file_path != scene_path:
		return
	var should_be_active := checkpoint_name == name
	if should_be_active == _is_active:
		return
	_is_active = should_be_active
	if should_be_active:
		_apply_active_visual()
		activated.emit()
	else:
		_restore_default_visual()


## On scene load, paint only the checkpoint that matches CheckpointManager's
## current save so the player can see which one they will respawn at.
func _sync_visual_to_manager() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	if CheckpointManager.active_scene_path != scene.scene_file_path:
		return
	if CheckpointManager.active_checkpoint != name:
		return
	_is_active = true
	_apply_active_visual()


func _cache_default_colors() -> void:
	var node := _get_visual()
	if node == null:
		return
	for poly: Polygon2D in node.find_children("*", "Polygon2D", true, false):
		_default_colors[poly] = poly.color


func _get_visual() -> Node:
	if visual_path.is_empty():
		return null
	return get_node_or_null(visual_path)


func _apply_active_visual() -> void:
	var node := _get_visual()
	if node == null:
		return
	for poly: Polygon2D in node.find_children("*", "Polygon2D", true, false):
		poly.color = active_color


func _restore_default_visual() -> void:
	var node := _get_visual()
	if node == null:
		return
	for poly: Polygon2D in node.find_children("*", "Polygon2D", true, false):
		if _default_colors.has(poly):
			poly.color = _default_colors[poly]

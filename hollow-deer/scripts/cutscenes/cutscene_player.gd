class_name CutscenePlayer
extends Control
## Plays a list of CutscenePanels, then loads next_scene through SceneManager.
## Each panel fades in, its caption types out, and it moves on after its duration.
## Jump, attack, interact or Enter skips the typing, then advances to the next panel.
## Pause (Esc) skips the whole cutscene.

signal finished

@export var panels: Array[CutscenePanel] = []
## Scene loaded when the cutscene ends. Leave empty to stay on the last panel.
@export_file("*.tscn") var next_scene: String = ""
## Spawn point in next_scene where the player is placed.
@export var next_spawn: StringName = &""
@export var fade_time: float = 0.4
## Seconds per character while a caption types out.
@export var type_speed: float = 0.03
## go to title screen after last panel
@export var wait_on_last_panel: bool = false

const ADVANCE_ACTIONS: Array[StringName] = [&"jump", &"attack", &"interact", &"ui_accept"]

var _index: int = -1
var _panel_time: float = 0.0
var _typing: Tween
var _done: bool = false
var _finishing: bool = false
var _switching: bool = false

@onready var _image: TextureRect = %Image
@onready var _placeholder: ColorRect = %Placeholder
@onready var _shot_label: Label = %ShotLabel
@onready var _caption_box: Control = %CaptionBox
@onready var _caption: Label = %Caption
@onready var _flash: ColorRect = %Flash
@onready var _fade: ColorRect = %Fade
@onready var _audio: AudioStreamPlayer = %Audio


func _ready() -> void:
	_flash.modulate.a = 0.0
	_fade.modulate.a = 1.0
	if panels.is_empty():
		push_warning("%s has no panels" % name)
		_finish()
		return
	_show_panel(0)


func _process(delta: float) -> void:
	if _done or _finishing or _switching or _index < 0:
		return
	if wait_on_last_panel and _index == panels.size() - 1:
		return
	
	_panel_time += delta
	if _panel_time >= panels[_index].duration:
		_advance()


# _input, not _unhandled_input: the full-screen panels are Controls that would
# consume mouse clicks first, so clicking (attack) could never advance.
func _input(event: InputEvent) -> void:
	if _done or _finishing or _switching:
		return
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		_finish()
		return
	for action: StringName in ADVANCE_ACTIONS:
		if InputMap.has_action(action) and event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			if _typing != null and _typing.is_running():
				_typing.kill()
				_caption.visible_ratio = 1.0
			else:
				_advance()
			return


func _advance() -> void:
	if _index + 1 >= panels.size():
		_finish()
		return
	# Fade to black, swap the panel, then _show_panel fades back in.
	_switching = true
	var tween := create_tween()
	tween.tween_property(_fade, "modulate:a", 1.0, fade_time * 0.5)
	await tween.finished
	_switching = false
	_show_panel(_index + 1)


func _show_panel(index: int) -> void:
	_index = index
	_panel_time = 0.0
	var panel := panels[index]
	
	var ending_title := get_node_or_null("Placeholder/EndingTitle") as Control
	if ending_title != null:
		ending_title.visible = index == panels.size() - 1

	_image.texture = panel.image
	_image.visible = panel.image != null
	_placeholder.visible = panel.image == null
	_placeholder.color = panel.placeholder_color
	_shot_label.text = panel.shot_description

	_caption.text = panel.caption
	_caption_box.visible = panel.caption != ""
	_caption.visible_ratio = 0.0
	if _typing != null:
		_typing.kill()

	if panel.sound != null:
		_audio.stream = panel.sound
		_audio.play()

	var tween := create_tween()
	tween.tween_property(_fade, "modulate:a", 0.0, fade_time)
	if panel.flash:
		_flash.modulate.a = 1.0
		create_tween().tween_property(_flash, "modulate:a", 0.0, 0.6)
	if panel.caption != "":
		_typing = create_tween()
		_typing.tween_interval(fade_time)
		_typing.tween_property(_caption, "visible_ratio", 1.0, panel.caption.length() * type_speed)


func _finish() -> void:
	if _done or _finishing:
		return
	_finishing = true
	# Esc can arrive while SceneManager is still fading into this cutscene.
	# Wait before requesting the next scene so the request cannot return ERR_BUSY.
	if next_scene != "":
		while SceneManager.is_transitioning:
			await get_tree().process_frame
	_done = true
	if next_scene == "":
		_show_last_panel()
		finished.emit()
		return
	finished.emit()
	SceneManager.change_scene(next_scene, next_spawn)


## With nowhere to go next (the ending, until credits exist), skipping jumps to
## the final panel and shows it fully, so the cutscene holds on its last shot.
func _show_last_panel() -> void:
	if panels.is_empty():
		return
	if _index != panels.size() - 1:
		_show_panel(panels.size() - 1)
	if _typing != null:
		_typing.kill()
	_caption.visible_ratio = 1.0
	_fade.modulate.a = 0.0

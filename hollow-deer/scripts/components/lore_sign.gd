@tool
class_name LoreSign
extends Area2D
## A carved stone tablet. Its text fades in at the bottom of the screen while the player stands near.

@export_multiline var text: String = ""
## No longer used (the text box sizes itself); kept so scenes that set it still load.
@export var text_width: float = 150.0

## Same bottom-of-screen box the tutorial uses, so the text is drawn in screen
## space and stays sharp under the 2x camera zoom.
const PROMPT_SCENE := preload("res://scenes/ui/tutorial_prompt.tscn")
## Lines longer than this wrap inside a box this wide (screen pixels).
const WRAP_CHARS := 60
const WRAP_WIDTH := 900.0

var _prompt: TutorialPrompt


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_prompt = PROMPT_SCENE.instantiate()
	add_child(_prompt)
	# Sit at the top of the screen instead of the bottom like the tutorial.
	var panel := _prompt.get_node("%Panel") as Control
	panel.anchor_top = 0.0
	panel.anchor_bottom = 0.0
	panel.offset_top = 50.0
	panel.offset_bottom = 110.0
	panel.grow_vertical = Control.GROW_DIRECTION_END
	if text.length() > WRAP_CHARS:
		var label := _prompt.get_node("%Label") as RichTextLabel
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = WRAP_WIDTH
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(_body: Node2D) -> void:
	_prompt.show_text("[center]%s[/center]" % text)


func _on_body_exited(_body: Node2D) -> void:
	_prompt.hide_text()


func _draw() -> void:
	var stone := Color(0.42, 0.4, 0.45)
	draw_rect(Rect2(-6, -13, 12, 13), stone)
	draw_rect(Rect2(-6, -13, 12, 13), Color(0.25, 0.23, 0.28), false, 1.0)
	for i: int in 3:
		draw_line(Vector2(-4, -10 + i * 3), Vector2(3, -10 + i * 3), Color(0.75, 0.7, 0.6, 0.8), 1.0)

@tool
class_name LoreSign
extends Area2D
## A carved stone tablet. Its text fades in above it while the player stands near.

@export_multiline var text: String = ""
@export var text_width: float = 150.0

var _label: Label
var _fade: Tween


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_label = Label.new()
	_label.text = text
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.custom_minimum_size = Vector2(text_width, 0)
	_label.add_theme_font_size_override("font_size", 8)
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.05, 0.04, 0.08, 0.88)
	box.border_color = Color(0.6, 0.5, 0.35)
	box.set_border_width_all(1)
	box.set_content_margin_all(4)
	_label.add_theme_stylebox_override("normal", box)
	_label.z_index = 20
	_label.modulate.a = 0.0
	_label.visible = false
	add_child(_label)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(_body: Node2D) -> void:
	_label.visible = true
	_label.reset_size()
	_label.position = Vector2(-_label.size.x * 0.5, -20.0 - _label.size.y)
	_fade_to(1.0)


func _on_body_exited(_body: Node2D) -> void:
	_fade_to(0.0)


func _fade_to(alpha: float) -> void:
	if _fade != null:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_property(_label, "modulate:a", alpha, 0.25)
	if alpha == 0.0:
		_fade.tween_callback(func() -> void: _label.visible = false)


func _draw() -> void:
	var stone := Color(0.42, 0.4, 0.45)
	draw_rect(Rect2(-6, -13, 12, 13), stone)
	draw_rect(Rect2(-6, -13, 12, 13), Color(0.25, 0.23, 0.28), false, 1.0)
	for i: int in 3:
		draw_line(Vector2(-4, -10 + i * 3), Vector2(3, -10 + i * 3), Color(0.75, 0.7, 0.6, 0.8), 1.0)

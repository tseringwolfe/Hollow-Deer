class_name ThoughtBubble
extends Node2D
## A small thought box that floats above a character, then fades away.
## Reusable for narrative beats: ThoughtBubble.show_on(player, "Hmm...", 2.5)

const TEXT_COLOR := Color(0.12, 0.1, 0.14)
const BOX_COLOR := Color(0.95, 0.93, 0.88)

var _label: Label
var _grow_right: bool = false


## Adds a bubble above `target` (it follows the target) and returns it.
## Set grow_right when the target is near the left edge of the screen, so the
## box opens to the right of the character instead of centred over it.
static func show_on(target: Node2D, text: String, duration: float = 2.5,
		offset: Vector2 = Vector2(0, -22), grow_right: bool = false,
		fade_scale: float = 1.0) -> ThoughtBubble:
	var bubble := ThoughtBubble.new()
	bubble.position = offset
	bubble.z_index = 30
	target.add_child(bubble)
	bubble._grow_right = grow_right
	bubble._open(text, duration, fade_scale)
	return bubble


## fade_scale stretches or shrinks the fades (cutscenes pass their time scale).
func _open(text: String, duration: float, fade_scale: float = 1.0) -> void:
	_label = Label.new()
	_label.text = text
	_label.add_theme_font_size_override("font_size", 8)
	_label.add_theme_color_override("font_color", TEXT_COLOR)
	var box := StyleBoxFlat.new()
	box.bg_color = BOX_COLOR
	box.set_corner_radius_all(4)
	box.content_margin_left = 5
	box.content_margin_right = 5
	box.content_margin_top = 2
	box.content_margin_bottom = 2
	_label.add_theme_stylebox_override("normal", box)
	add_child(_label)
	_label.reset_size()
	var left := -6.0 if _grow_right else -_label.size.x * 0.5
	_label.position = Vector2(left, -_label.size.y)
	modulate.a = 0.0
	scale = Vector2(0.85, 0.85)
	var life := create_tween()
	life.set_parallel()
	life.tween_property(self, "modulate:a", 1.0, 0.25 * fade_scale)
	life.tween_property(self, "scale", Vector2.ONE, 0.25 * fade_scale).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	life.chain().tween_interval(duration)
	life.chain().tween_property(self, "modulate:a", 0.0, 0.4 * fade_scale)
	life.chain().tween_callback(queue_free)


func _draw() -> void:
	# Two little "thinking" dots trailing down toward the character.
	draw_circle(Vector2(-1, 4), 1.6, BOX_COLOR)
	draw_circle(Vector2(-3, 8), 1.0, BOX_COLOR)

class_name ThoughtBubble
extends Node2D
## A small thought box that floats above a character, then fades away.
## Reusable for narrative beats: ThoughtBubble.show_on(player, "Hmm...", 2.5)

const TEXT_COLOR := Color(0.12, 0.1, 0.14)
const BOX_COLOR := Color(0.95, 0.93, 0.88)

## The camera is zoomed 2x, so world-space text gets upscaled and blurs. The box
## lives on a CanvasLayer instead (screen pixels) at twice the size, and follows
## this node's on-screen position every frame.
const SCREEN_SCALE := 2.0

var _label: Label
var _grow_right: bool = false
var _layer: CanvasLayer
var _root: Control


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
	var s := SCREEN_SCALE
	_layer = CanvasLayer.new()
	_layer.layer = 3
	add_child(_layer)
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.draw.connect(_draw_dots)
	_layer.add_child(_root)
	_label = Label.new()
	_label.text = text
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_font_size_override("font_size", int(8 * s))
	_label.add_theme_color_override("font_color", TEXT_COLOR)
	var box := StyleBoxFlat.new()
	box.bg_color = BOX_COLOR
	box.set_corner_radius_all(int(4 * s))
	box.content_margin_left = 5 * s
	box.content_margin_right = 5 * s
	box.content_margin_top = 2 * s
	box.content_margin_bottom = 2 * s
	_label.add_theme_stylebox_override("normal", box)
	_root.add_child(_label)
	_label.reset_size()
	var left := -6.0 * s if _grow_right else -_label.size.x * 0.5
	_label.position = Vector2(left, -_label.size.y)
	_follow()
	_root.modulate.a = 0.0
	_root.scale = Vector2(0.85, 0.85)
	var life := create_tween()
	life.set_parallel()
	life.tween_property(_root, "modulate:a", 1.0, 0.25 * fade_scale)
	life.tween_property(_root, "scale", Vector2.ONE, 0.25 * fade_scale).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	life.chain().tween_interval(duration)
	life.chain().tween_property(_root, "modulate:a", 0.0, 0.4 * fade_scale)
	life.chain().tween_callback(queue_free)


func _process(_delta: float) -> void:
	_follow()


## Pins the screen-space box to where this node is on screen.
func _follow() -> void:
	if _root != null:
		_root.position = get_global_transform_with_canvas().origin


func _draw_dots() -> void:
	# Two little "thinking" dots trailing down toward the character.
	var s := SCREEN_SCALE
	_root.draw_circle(Vector2(-1, 4) * s, 1.6 * s, BOX_COLOR)
	_root.draw_circle(Vector2(-3, 8) * s, 1.0 * s, BOX_COLOR)

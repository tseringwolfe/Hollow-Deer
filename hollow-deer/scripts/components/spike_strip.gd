@tool
class_name SpikeStrip
extends Node2D
## Draws a row of upward spikes, `width` wide, with the base at y = 0.
## Visual only: the damage comes from the hazard Area2D it sits in.

@export var width: float = 16.0:
	set(value):
		width = value
		queue_redraw()
@export var spike_width: float = 8.0
@export var spike_height: float = 7.0
@export var color: Color = Color(0.78, 0.78, 0.84)


func _draw() -> void:
	var count := maxi(1, int(round(width / spike_width)))
	var w := width / count
	for i: int in count:
		var x0 := -width * 0.5 + i * w
		var points := PackedVector2Array([
			Vector2(x0, 0), Vector2(x0 + w * 0.5, -spike_height), Vector2(x0 + w, 0)])
		draw_colored_polygon(points, color)
		draw_line(Vector2(x0 + w * 0.5, -spike_height), Vector2(x0 + w, 0), color.darkened(0.4), 1.0)

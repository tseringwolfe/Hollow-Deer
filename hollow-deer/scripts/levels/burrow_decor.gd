@tool
class_name BurrowDecor
extends Node2D
## Simple placeholder props for Level 1's secret burrow, drawn in code so they
## work before real art exists. Swap for sprites when A04 art lands.

enum Kind { BONES, ANTLER, SKULL, SHRINE, CRACK, SPARKLE }

@export var kind: Kind = Kind.BONES:
	set(value):
		kind = value
		queue_redraw()

## SPARKLE: seconds for one twinkle cycle.
@export var twinkle_time: float = 1.6

const BONE := Color(0.86, 0.81, 0.68)
## Offsets of the little stars in a SPARKLE, with a phase so they twinkle in turn.
const SPARKS := [Vector2(0, -6), Vector2(-3, 4), Vector2(3, 9)]

var _t: float = 0.0


func _process(delta: float) -> void:
	if kind != Kind.SPARKLE:
		return
	_t += delta
	queue_redraw()
const ANTLER := Color(0.76, 0.66, 0.5)


func _draw() -> void:
	match kind:
		Kind.BONES:
			_bone(Vector2(-7, -2), Vector2(3, -1))
			_bone(Vector2(-3, -4), Vector2(6, -3))
			_bone(Vector2(-1, -1), Vector2(8, -1))
		Kind.ANTLER:
			draw_line(Vector2(-6, 0), Vector2(2, -5), ANTLER, 1.5)
			draw_line(Vector2(-2, -2), Vector2(-3, -6), ANTLER, 1.0)
			draw_line(Vector2(1, -4), Vector2(1, -8), ANTLER, 1.0)
			draw_line(Vector2(2, -5), Vector2(6, -6), ANTLER, 1.0)
		Kind.SKULL:
			draw_circle(Vector2(0, -4), 3.5, BONE)
			draw_rect(Rect2(-2, -2, 4, 2), BONE)
			draw_circle(Vector2(-1.2, -4.2), 0.8, Color(0.1, 0.08, 0.1))
			draw_circle(Vector2(1.2, -4.2), 0.8, Color(0.1, 0.08, 0.1))
			draw_line(Vector2(-3, -6), Vector2(-6, -11), ANTLER, 1.0)
			draw_line(Vector2(3, -6), Vector2(6, -11), ANTLER, 1.0)
		Kind.SHRINE:
			draw_circle(Vector2(0, -12), 14.0, Color(1.0, 0.9, 0.6, 0.08))
			draw_rect(Rect2(-20, -5, 40, 5), Color(0.4, 0.38, 0.44))
			draw_rect(Rect2(-20, -5, 40, 5), Color(0.24, 0.22, 0.27), false, 1.0)
			draw_rect(Rect2(-18, -16, 3, 11), Color(0.36, 0.34, 0.4))
			draw_rect(Rect2(15, -16, 3, 11), Color(0.36, 0.34, 0.4))
		Kind.CRACK:
			# Hairline crack and a faint light leak on a fake wall.
			var crack := PackedVector2Array([
				Vector2(3, -14), Vector2(1, -9), Vector2(4, -5), Vector2(2, 0),
				Vector2(4, 5), Vector2(2, 10), Vector2(3, 14)])
			draw_polyline(crack, Color(0.08, 0.06, 0.1, 0.9), 1.0)
			draw_rect(Rect2(3, -12, 1, 24), Color(1.0, 0.85, 0.55, 0.18))
		Kind.SPARKLE:
			for i: int in SPARKS.size():
				var phase := fmod(_t / twinkle_time + i / float(SPARKS.size()), 1.0)
				var glow := maxf(0.0, sin(phase * TAU))
				if glow > 0.0:
					_star(SPARKS[i], 1.0 + glow * 2.0, Color(1.0, 0.92, 0.6, glow))


func _star(center: Vector2, arm: float, color: Color) -> void:
	draw_line(center + Vector2(-arm, 0), center + Vector2(arm, 0), color, 1.0)
	draw_line(center + Vector2(0, -arm), center + Vector2(0, arm), color, 1.0)
	draw_circle(center, 0.8, color)


func _bone(a: Vector2, b: Vector2) -> void:
	draw_line(a, b, BONE, 1.5)
	draw_circle(a, 1.2, BONE)
	draw_circle(b, 1.2, BONE)

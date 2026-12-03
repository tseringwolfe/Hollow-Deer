@tool
class_name SecretPickup
extends Area2D
## A one-time reward hidden in Level 1's secret burrow.
## HEALTH heals the player up to max_health. Until L08 adds a real potion and a
## heal() on the player, it falls back to setting health and emitting
## health_changed so the HUD updates.
## AMMO calls add_ammo() on the player. There is no ammo count yet, so for now it
## only logs a warning. Hook it up once the gun code lands.

signal picked_up(kind: Kind, amount: int)

enum Kind { HEALTH, AMMO }

@export var kind: Kind = Kind.HEALTH:
	set(value):
		kind = value
		queue_redraw()
@export var amount: int = 1
@export var bob_height: float = 2.0
@export var bob_time: float = 0.9

var _collected: bool = false


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	body_entered.connect(_on_body_entered)
	var start_y := position.y
	var bob := create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.tween_property(self, "position:y", start_y - bob_height, bob_time)
	bob.tween_property(self, "position:y", start_y, bob_time)


func _on_body_entered(body: Node2D) -> void:
	if _collected:
		return
	_collected = true
	_apply(body)
	picked_up.emit(kind, amount)
	set_deferred("monitoring", false)
	var pop := create_tween().set_parallel()
	pop.tween_property(self, "scale", Vector2(1.6, 1.6), 0.25)
	pop.tween_property(self, "modulate:a", 0.0, 0.25)
	pop.chain().tween_callback(queue_free)


func _apply(body: Node) -> void:
	match kind:
		Kind.HEALTH:
			if body.has_method("heal"):
				body.call("heal", amount)
			elif "health" in body and "max_health" in body:
				var max_hp: int = body.get("max_health")
				var hp: int = mini(int(body.get("health")) + amount, max_hp)
				body.set("health", hp)
				if body.has_signal("health_changed"):
					body.emit_signal("health_changed", hp, max_hp)
		Kind.AMMO:
			if body.has_method("add_ammo"):
				body.call("add_ammo", amount)
			else:
				push_warning("SecretPickup: player has no add_ammo() yet, %d ammo not added." % amount)


func _draw() -> void:
	match kind:
		Kind.HEALTH:
			# Small red flask.
			draw_circle(Vector2(0, 0), 7.0, Color(1.0, 0.35, 0.35, 0.18))
			draw_rect(Rect2(-1.5, -6, 3, 3), Color(0.8, 0.75, 0.65))
			draw_circle(Vector2(0, 0), 3.5, Color(0.85, 0.12, 0.2))
			draw_circle(Vector2(-1, -1), 1.0, Color(1, 0.7, 0.7))
		Kind.AMMO:
			# Three brass rounds.
			draw_circle(Vector2(0, 0), 7.0, Color(1.0, 0.85, 0.3, 0.18))
			for i: int in 3:
				var x := -4.0 + i * 3.0
				draw_rect(Rect2(x - 1, -2, 2, 5), Color(0.85, 0.65, 0.2))
				draw_rect(Rect2(x - 1, -4, 2, 2), Color(0.7, 0.7, 0.72))

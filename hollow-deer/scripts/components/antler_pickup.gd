class_name AntlerPickup
extends Area2D
## The deer's stolen antlers, dropped by the defeated Wolf (W05).
## Falls from above onto its spawn point, then floats and glows until the
## player touches it. Pickup emits picked_up once; the level decides what
## happens next (the ending cutscene, N02).

signal picked_up
## Fires when the drop animation ends and the antlers can be collected.
signal landed

@export var drop_height: float = 48.0
@export var drop_time: float = 0.5
## If true, the antlers drift down slowly and sway instead of dropping with a
## bounce. Used for the cutscene drop.
@export var float_down: bool = false
@export var sway_angle_degrees: float = 8.0
@export var bob_height: float = 3.0
@export var bob_time: float = 0.8
## If false, the antlers stay uncollectible after landing until something calls
## set_collectible(true), for example when a cutscene hands control back.
@export var collectible_on_land: bool = true

var _collected: bool = false

@onready var _visual: Node2D = %Visual
@onready var _glow: CanvasItem = %Glow
@onready var _shape: CollisionShape2D = %CollisionShape2D


func _ready() -> void:
	# Not collectible until it lands, so it can't be grabbed mid-air.
	_shape.set_deferred("disabled", true)
	body_entered.connect(_on_body_entered)
	_visual.position.y = -drop_height
	_visual.modulate.a = 0.0
	var drop := create_tween().set_parallel()
	if float_down:
		# Slows as it nears the ground, swaying side to side like a falling leaf.
		drop.tween_property(_visual, "position:y", 0.0, drop_time) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		drop.tween_property(_visual, "modulate:a", 1.0, drop_time * 0.3)
		var sway := deg_to_rad(sway_angle_degrees)
		var swing := drop_time / 4.0
		var rock := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		rock.tween_property(_visual, "rotation", sway, swing)
		rock.tween_property(_visual, "rotation", -sway * 0.6, swing)
		rock.tween_property(_visual, "rotation", sway * 0.3, swing)
		rock.tween_property(_visual, "rotation", 0.0, swing)
	else:
		drop.tween_property(_visual, "position:y", 0.0, drop_time) \
				.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		drop.tween_property(_visual, "modulate:a", 1.0, drop_time * 0.5)
	drop.chain().tween_callback(_on_landed)


func _on_landed() -> void:
	if collectible_on_land:
		set_collectible(true)
	landed.emit()
	var bob := create_tween().set_loops()
	bob.tween_property(_visual, "position:y", -bob_height, bob_time) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.tween_property(_visual, "position:y", 0.0, bob_time) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var pulse := create_tween().set_loops()
	pulse.tween_property(_glow, "modulate:a", 0.35, bob_time)
	pulse.tween_property(_glow, "modulate:a", 0.9, bob_time)


## Turns pickup on or off. A player already standing on the antlers collects
## them as soon as pickup is turned on.
func set_collectible(value: bool) -> void:
	if _collected:
		return
	_shape.set_deferred("disabled", not value)


func _on_body_entered(_body: Node2D) -> void:
	if _collected:
		return
	_collected = true
	_shape.set_deferred("disabled", true)
	picked_up.emit()
	var tween := create_tween().set_parallel()
	tween.tween_property(_visual, "scale", Vector2(1.6, 1.6), 0.3)
	tween.tween_property(_visual, "modulate:a", 0.0, 0.3)
	tween.chain().tween_callback(queue_free)

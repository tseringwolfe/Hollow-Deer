@tool
class_name SpikePit
extends Area2D
## Spikes that send the player back to respawn. Safe for teaching, unless damage is set.

@export var size: Vector2 = Vector2(96.0, 26.0):
	set(value):
		size = value
		_update_size()
@export var respawn: Marker2D
@export var damage: int = 0

const SPIKE_WIDTH := 10.0
## Physics layer 3 is "enemies" (project settings).
const ENEMY_LAYER := 3
const ENEMY_DAMAGE := 999
## Body meta used to pick one pit when a fall touches several.
const CLAIM_META := &"spike_pit_claim"

@onready var _shape: CollisionShape2D = %CollisionShape2D


func _ready() -> void:
	_update_size()
	if Engine.is_editor_hint():
		return
	assert(respawn != null, "%s has no respawn" % name)
	body_entered.connect(_on_body_entered)


func _draw() -> void:
	var count := maxi(roundi(size.x / SPIKE_WIDTH), 1)
	var bottom := size.y / 2.0
	for i in count:
		var left := -size.x / 2.0 + i * size.x / count
		var right := left + size.x / count
		# The tips reach the top of the area, so what hurts is what you can see.
		var tip := Vector2((left + right) / 2.0, -bottom)
		draw_colored_polygon(PackedVector2Array([Vector2(left, bottom), tip, Vector2(right, bottom)]),
				Color(0.72, 0.72, 0.8))


func _on_body_entered(body: Node2D) -> void:
	# Enemies knocked into the spikes die there, so they can't get stranded
	# where the player can't reach them and lock an encounter.
	if body is CollisionObject2D and (body as CollisionObject2D).get_collision_layer_value(ENEMY_LAYER):
		if body.has_method("take_damage"):
			body.call("take_damage", ENEMY_DAMAGE)
		return
	# Pits can sit side by side (SpikeBed next to DashGapPit in Level 1), so one
	# fall can touch two of them in the same physics step. Every pit it touches
	# offers itself; the one nearest the body's centre wins, and only that one
	# sends it back, so a fall always has exactly one respawn.
	var frame := Engine.get_physics_frames()
	var claim: Dictionary = body.get_meta(CLAIM_META, {})
	var distance := _distance_to(body.global_position.x)
	if claim.get("frame", -1) == frame and distance >= claim.get("distance", INF):
		return
	body.set_meta(CLAIM_META, {"frame": frame, "distance": distance, "pit": self})
	# Deferred: bodies can't be moved inside a physics callback. By the time it
	# runs, every pit touched this step has made its claim.
	_send_back.call_deferred(body)


## Horizontal distance from x to this pit's span, 0 when inside it.
func _distance_to(x: float) -> float:
	var half := size.x / 2.0
	return maxf(absf(x - global_position.x) - half, 0.0)


func _send_back(body: Node2D) -> void:
	if not is_instance_valid(body) or body.get_meta(CLAIM_META, {}).get("pit") != self:
		return
	body.global_position = respawn.global_position
	body.set("velocity", Vector2.ZERO)
	for camera: Camera2D in body.find_children("*", "Camera2D", true, false):
		camera.reset_smoothing()
	if damage > 0 and body.has_method("take_damage"):
		body.call("take_damage", damage)


func _update_size() -> void:
	queue_redraw()
	if is_node_ready():
		(_shape.shape as RectangleShape2D).size = size

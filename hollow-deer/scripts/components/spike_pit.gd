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
	# Deferred: bodies can't be moved inside a physics callback.
	_send_back.call_deferred(body)


func _send_back(body: Node2D) -> void:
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

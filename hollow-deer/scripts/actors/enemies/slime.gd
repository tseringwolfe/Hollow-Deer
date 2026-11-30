class_name Slime
extends EnemyBase
## Moves in hops instead of walking, both on patrol and when chasing.

@export var hop_velocity: float = -140.0
@export var hop_interval: float = 0.6

var _hop_wait: float = 0.0


func _move_in_direction(dir: float, speed: float, delta: float) -> bool:
	if not is_on_floor():
		# Hit a wall mid-hop: stop pushing into it, and report it as blocked
		# so a patrolling slime turns around.
		if is_on_wall():
			velocity.x = 0.0
			return false
		return true
	velocity.x = 0.0
	_hop_wait -= delta
	if _hop_wait > 0.0:
		return true
	_face(dir)
	# Probe where the hop will land: time in the air is 2 * v / g.
	# (hop_interval is the pause on the ground, not the flight time.)
	# Physics runs in fixed steps and skips gravity on the take-off frame, so
	# the real hop lasts about one step longer than the formula says.
	var air_time := 2.0 * absf(hop_velocity) / maxf(get_gravity().y, 1.0) \
			+ get_physics_process_delta_time()
	if _is_path_blocked(dir, speed * air_time):
		return false
	velocity = Vector2(dir * speed, hop_velocity)
	_hop_wait = hop_interval
	return true

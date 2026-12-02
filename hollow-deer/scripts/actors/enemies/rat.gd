class_name Rat
extends EnemyBase
## Fast, fragile biter. It doesn't wait for the player to be in front of it:
## once the player is close, it crouches (the windup), then dashes forward and
## bites the first time it touches them. Its facing locks when it crouches, so
## the player can jump over or step behind the dash.

## Starts a bite when the player is at most this far away horizontally.
@export var lunge_range: float = 40.0
## Ignores a player more than this far above or below (e.g. on a ledge).
@export var lunge_max_height: float = 16.0
@export var lunge_speed: float = 180.0
@export var lunge_time: float = 0.2


func _change_state(new_state: State) -> void:
	super(new_state)
	if new_state == State.ATTACK and _target:
		_face(_direction_to_target())


func _can_attack() -> bool:
	if _cooldown_left > 0.0:
		return false
	var offset := _target.global_position - global_position
	return absf(offset.x) <= lunge_range and absf(offset.y) <= lunge_max_height


func _update_attack() -> void:
	var lunge_end := attack_windup + lunge_time
	if _state_time < attack_windup:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
	elif _state_time < lunge_end and not _has_struck:
		_sprite.modulate = Color.WHITE
		var dir := _facing()
		# Same ledge and wall check as walking, so a dash never leaves the floor.
		velocity.x = 0.0 if _is_path_blocked(dir, ledge_check_distance) else dir * lunge_speed
		if _target and _attack_area.overlaps_body(_target):
			_has_struck = true
			_strike()
	else:
		# Stop after the bite, or at the end of a dash that missed.
		_sprite.modulate = Color.WHITE
		velocity.x = move_toward(velocity.x, 0.0, lunge_speed / 4.0)
		if _state_time >= lunge_end + attack_recovery:
			_cooldown_left = attack_cooldown
			_change_state(State.CHASE if _target else State.IDLE)

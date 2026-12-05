#adds a Hollow Knight style camera, hold W to look up and S to look down
extends Camera2D

@export var look_distance: float = 80.0 #pixels the camera peeks up/down
@export var look_delay: float = 0.4 #seconds to hold W/S before it peeks
@export var start_zoom: float = 3.0 #made it 3x zoom so there's more to look up/down at
@export var smooth_speed: float = 4.0 #made the camera feel smooth/floaty

var _hold_time: float = 0.0 #how long W/S has been held
var _last_dir: float = 0.0 #direction from the last frame


func _ready() -> void:
	zoom = Vector2(start_zoom, start_zoom)
	position_smoothing_enabled = true #position smooth makes sure camera glides after the deer
	position_smoothing_speed = smooth_speed


func _process(delta: float) -> void:
	var dir := 0.0
	if _can_look():
		dir = Input.get_axis("look_up", "look_down")

	if dir != _last_dir: #track the previous direction and reset _hold_time when the direction changes
		_hold_time = 0.0
	_last_dir = dir
	if dir != 0.0: #Keep accumulating time for an uninterrupted hold
		_hold_time += delta
	
	if _hold_time >= look_delay:
		position.y = dir*look_distance #moving position keeps the camera inside the level
	else:
		position.y = 0.0 #centers back to deer


#can only look while on ground 
func _can_look() -> bool:
	var player := get_parent() as CharacterBody2D
	if player == null:
		return false
	return player.is_on_floor() and player.velocity.x == 0.0

class_name CameraZone
extends Area2D
## While the player is inside, the level switches the player camera to these
## limits (in pixels). Level 1 uses these so the secret burrow stays off-screen
## from the main level, and the main level stays off-screen from the burrow.

## Top-left corner of the camera limits.
@export var limit_position: Vector2 = Vector2.ZERO
## Width and height of the camera limits.
@export var limit_size: Vector2 = Vector2(640, 640)

var limits: Rect2i:
	get:
		return Rect2i(Vector2i(limit_position), Vector2i(limit_size))

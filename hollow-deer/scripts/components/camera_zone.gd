class_name CameraZone
extends Area2D
## While the player is inside, the level switches the player camera to `limits`
## (left, top, width, height in pixels). Level 1 uses these so the secret burrow
## stays off-screen while the player is in the main level.

@export var limits: Rect2i = Rect2i(0, 0, 640, 640)

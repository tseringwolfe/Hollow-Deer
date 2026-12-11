class_name AmmoPickup
extends Area2D
## Bullets lying in the level. Stays put while the player's gun is full.

@export var amount: int = 4

@onready var _sprite: Sprite2D = %Sprite2D


func _ready() -> void:
	var bob := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	bob.tween_property(_sprite, "position:y", -4.0, 0.5).as_relative()
	bob.tween_property(_sprite, "position:y", 4.0, 0.5).as_relative()
	body_entered.connect(_on_body_entered)
	


func _physics_process(_delta: float) -> void:
	# Checked every frame, not just on entry, so a player who is standing on it
	# picks it up as soon as they have room.
	for body in get_overlapping_bodies():
		if body.has_method("give_ammo") and body.call("give_ammo", amount):
			queue_free()
			return

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("is_ammo_full") and body.is_ammo_full():
		body.show_pickup_message("Ammo is full")

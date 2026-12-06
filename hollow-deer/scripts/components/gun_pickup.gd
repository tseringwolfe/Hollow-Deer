class_name GunPickup
extends Area2D
## The revolver lying in the level. Gives the player the gun when touched.

@onready var _sprite: Sprite2D = %Sprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var bob := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	bob.tween_property(_sprite, "position:y", -3.0, 0.6).as_relative()
	bob.tween_property(_sprite, "position:y", 3.0, 0.6).as_relative()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("give_gun"):
		body.call("give_gun")
		queue_free()

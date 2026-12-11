extends Area2D

const PICKUP_SOUND := preload("res://assets/audio/sfx/potion_pickup.wav") #plays when the potion is used

@export_range(1, 5) var heal_amount: int = 1 #HP the potion gives back, can only be 1 to 5

func _ready() -> void:
	body_entered.connect(_on_body_entered) #something walks into the potion

func _on_body_entered(body: Node2D) -> void:
	if not body.has_method("heal"): #only the player has heal()
		return
	if heal_amount <= 0: #require heal_amount > 0 before healing or consuming the potion
		return
	if body.health >= body.max_health: #leave the potion for later
		body.show_pickup_message("Health is full")
		return
	body.heal(heal_amount)
	AudioManager.play_sfx(PICKUP_SOUND, global_position) #play the sound (keeps playing after the potion is gone)
	queue_free() #remove the potion so it can only be used once

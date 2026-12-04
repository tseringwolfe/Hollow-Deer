extends Area2D

@export var heal_amount: int = 1 #HP the potion gives back

func _ready() -> void:
	body_entered.connect(_on_body_entered) #something walks into the potion

func _on_body_entered(body: Node2D) -> void:
	if not body.has_method("heal"): #only the player has heal()
		return
	if body.health >= body.max_health: #leave the potion for later
		return
	body.heal(heal_amount)
	queue_free() #remove the potion so it can only be used once

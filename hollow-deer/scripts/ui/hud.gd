#player HUD, drag the Player node into "player" in the inspector
extends CanvasLayer

@export var player: Node

@onready var _health_label: Label = %HealthLabel


func _ready() -> void:
	assert(player != null, "HUD: set the player in the Inspector")#makes sure we dragged player into HUD's player slot
	player.connect("health_changed", _on_health_changed) #adds HUD to player's health_changed signal
	_on_health_changed(player.health, player.max_health) #show starting HP right away


func _on_health_changed(current: int, maximum: int) -> void:
	_health_label.text = "HP: %d / %d" % [current, maximum] #"HP: 4/5"

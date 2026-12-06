class_name AmmoDrop
extends Node
## Gives each enemy in a level a chance to drop ammo when it dies, once the
## player has the gun.

const PICKUP_SCENE := preload("res://scenes/components/ammo_pickup.tscn")

## Every EnemyBase under this node can drop ammo.
@export var enemies: Node
@export_range(0.0, 1.0) var drop_chance: float = 0.4


func _ready() -> void:
	assert(enemies != null, "AmmoDrop: set enemies in the Inspector")
	for enemy: EnemyBase in enemies.find_children("*", "EnemyBase", true, false):
		enemy.died.connect(_on_enemy_died.bind(enemy))


func _on_enemy_died(enemy: EnemyBase) -> void:
	if not Gun.is_owned or randf() >= drop_chance:
		return
	var pickup: AmmoPickup = PICKUP_SCENE.instantiate()
	pickup.position = enemy.global_position
	# Deferred: enemies usually die inside a physics callback.
	add_child.call_deferred(pickup)

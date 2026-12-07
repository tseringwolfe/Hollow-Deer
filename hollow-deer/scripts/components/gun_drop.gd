class_name GunDrop
extends Node
## Gives each enemy in a level a chance to drop the gun when it dies.
## Drops it at most once, and never if the player already has it. The last
## enemy always drops it, so clearing the level can't leave the player without.

const PICKUP_SCENE := preload("res://scenes/components/gun_pickup.tscn")

## Every EnemyBase under this node can drop the gun.
@export var enemies: Node
@export_range(0.0, 1.0) var drop_chance: float = 0.25

var _enemies_left: int = 0
var _has_dropped: bool = false


func _ready() -> void:
	assert(enemies != null, "GunDrop: set enemies in the Inspector")
	for enemy: EnemyBase in enemies.find_children("*", "EnemyBase", true, false):
		_enemies_left += 1
		enemy.died.connect(_on_enemy_died.bind(enemy))


func _on_enemy_died(enemy: EnemyBase) -> void:
	_enemies_left -= 1
	if _has_dropped or Gun.is_owned:
		return
	if _enemies_left > 0 and randf() >= drop_chance:
		return
	_has_dropped = true
	var pickup: GunPickup = PICKUP_SCENE.instantiate()
	pickup.position = enemy.global_position
	# Deferred: enemies usually die inside a physics callback.
	add_child.call_deferred(pickup)

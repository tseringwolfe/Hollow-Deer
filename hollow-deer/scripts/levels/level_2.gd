extends Node2D
## Level 2: a short approach, a checkpoint, then the Wolf arena.
## Approach: tall block (climb the wooden steps), dip, step up to the
## arena checkpoint. Walking into the arena closes the gate behind the player;
## it opens again once the Wolf and the arena grunts are defeated.
## The arena floor is flat because the Wolf's antler spikes assume it. The three
## platforms are one-way wooden planks 2 tiles up, above the spikes: jump straight
## up onto the step under either end, then up through the plank.
##
## Placeholders until other tasks land:
## - Checkpoints/* are markers where L02 checkpoints go.
## - Walkers named Rat* stand in for rats until E03.
## - AntlerDropSpot marks where W05 drops the antlers; wolf_defeated is the hook
##   for the antler pickup and ending cutscene (W05, N02).
## - Left-click hits nearby enemies until the scythe (P04) exists.
##   E (interact) hits the Wolf for 5 from anywhere, to skip through phases.

signal wolf_defeated

const DEBUG_ATTACK_RANGE := 24.0
const DEBUG_WOLF_RANGE := 40.0
const DEBUG_SKIP_DAMAGE := 5

@onready var _player: CharacterBody2D = %Player
@onready var _enemies: Node2D = %Enemies
@onready var _wolf: WolfBoss = %Wolf
@onready var _health_bar: BossHealthBar = %BossHealthBar


func _ready() -> void:
	_health_bar.track(_wolf)
	_wolf.died.connect(_on_wolf_died)


func _unhandled_input(event: InputEvent) -> void:
	if _player.has_method("attack"):
		return
	if event.is_action_pressed("attack"):
		for node: Node in _enemies.find_children("*", "EnemyBase", true, false):
			var enemy := node as EnemyBase
			if enemy.global_position.distance_to(_player.global_position) <= DEBUG_ATTACK_RANGE:
				enemy.take_damage(1)
		if is_instance_valid(_wolf) and _wolf.global_position.distance_to(_player.global_position) <= DEBUG_WOLF_RANGE:
			_wolf.take_damage(1)
	elif event.is_action_pressed("interact") and is_instance_valid(_wolf):
		_wolf.take_damage(DEBUG_SKIP_DAMAGE)


func _on_wolf_died() -> void:
	print("[L2] Wolf defeated, antlers drop at AntlerDropSpot")
	wolf_defeated.emit()

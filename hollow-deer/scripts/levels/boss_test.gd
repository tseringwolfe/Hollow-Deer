extends Node2D
## Sandbox arena for the Wolf boss. Until real combat exists:
##   Left-click: hit the Wolf for 1 if the player is close.
##   E (interact): hit the Wolf for 5 from anywhere, to jump through phases.
##   R: stand-in for the player dying. Sends them back to the start and
##   resets the fight, the way a level will once player death exists.
## Wolf hits, phase changes, and health print to the Output panel, and each
## attempt is logged by PlaytestLogger (the file path prints at startup).

const DEBUG_ATTACK_RANGE := 40.0
const DEBUG_SKIP_DAMAGE := 5

@onready var _player: CharacterBody2D = %Player
@onready var _wolf: WolfBoss = %Wolf
@onready var _health_bar: BossHealthBar = %BossHealthBar
@onready var _logger: PlaytestLogger = %PlaytestLogger
@onready var _respawn_position: Vector2 = _player.global_position


func _ready() -> void:
	_health_bar.track(_wolf)
	_logger.track(_wolf)
	_wolf.fight_started.connect(func() -> void: print("Wolf fight started"))
	_wolf.fight_reset.connect(func() -> void: print("Wolf fight reset"))
	_wolf.phase_changed.connect(func(phase: int) -> void: print("Wolf phase %d" % phase))
	_wolf.health_changed.connect(
		func(current: int, maximum: int) -> void: print("Wolf HP %d/%d" % [current, maximum])
	)
	_wolf.attack_landed.connect(
		func(_target: Node2D, damage: int, attack: StringName) -> void:
			print("Wolf %s hit the player for %d" % [attack, damage])
	)
	_wolf.died.connect(func() -> void: print("Wolf defeated, antlers recovered!"))


func _unhandled_input(event: InputEvent) -> void:
	if not is_instance_valid(_wolf):
		return
	if event.is_action_pressed("attack"):
		if _wolf.global_position.distance_to(_player.global_position) <= DEBUG_ATTACK_RANGE:
			_wolf.take_damage(1)
	elif event.is_action_pressed("interact"):
		_wolf.take_damage(DEBUG_SKIP_DAMAGE)
	elif _is_key_press(event, KEY_R):
		_player.global_position = _respawn_position
		_player.velocity = Vector2.ZERO
		_wolf.reset_fight()


func _is_key_press(event: InputEvent, key: Key) -> bool:
	var key_event := event as InputEventKey
	return key_event != null and key_event.pressed and not key_event.echo \
			and key_event.physical_keycode == key

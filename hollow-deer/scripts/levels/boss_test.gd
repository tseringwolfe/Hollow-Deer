extends Node2D
## Sandbox arena for the Wolf boss. Until real combat exists:
##   Left-click: hit the Wolf for 1 if the player is close.
##   E (interact): hit the Wolf for 5 from anywhere, to jump through phases.
##   R: end the attempt and reload the arena, including after dying or winning.
## Wolf hits, phase changes, and health print to the Output panel, and each
## attempt is logged by PlaytestLogger (the file path prints at startup).

const DEBUG_ATTACK_RANGE := 40.0
const DEBUG_SKIP_DAMAGE := 5

@onready var _player: CharacterBody2D = %Player
@onready var _wolf: WolfBoss = %Wolf
@onready var _health_bar: BossHealthBar = %BossHealthBar
@onready var _logger: PlaytestLogger = %PlaytestLogger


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
	if _is_key_press(event, KEY_R):
		# Log the attempt as a reset before the reload would log it as a quit.
		if is_instance_valid(_wolf):
			_wolf.reset_fight()
		SceneManager.reload_current_scene()
		return
	if not is_instance_valid(_wolf):
		return
	if event.is_action_pressed("attack"):
		if _wolf.global_position.distance_to(_player.global_position) <= DEBUG_ATTACK_RANGE:
			_wolf.take_damage(1)
	elif event.is_action_pressed("interact"):
		_wolf.take_damage(DEBUG_SKIP_DAMAGE)


func _is_key_press(event: InputEvent, key: Key) -> bool:
	var key_event := event as InputEventKey
	return key_event != null and key_event.pressed and not key_event.echo \
			and key_event.physical_keycode == key

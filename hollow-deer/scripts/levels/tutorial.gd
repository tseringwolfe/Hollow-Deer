extends Node2D
## The tutorial: one room per move, each with something you can't pass without it.
## Jump up two ledges, dash over a pit, wall jump up a shaft, fight a slime, up
## slash a crystal to open a door, then bounce across crystals with down slashes.
## The spikes do no damage here. Holding E skips to Level 1.
## HP is refilled on the way out, so a hit from the slime doesn't carry into Level 1.

const NEXT_LEVEL := "res://scenes/levels/level_1.tscn"
const NEXT_SPAWN := &"SpawnFromTutorial"
const SKIP_TIME := 1.0
## Heights of the second ledge and of the top of the shaft, plus a little leeway.
const JUMP_TOP := 290.0
const WALL_TOP := 194.0

var _zone: TutorialZone = null
var _skip_held: float = 0.0
var _has_skipped: bool = false

@onready var _player: CharacterBody2D = %Player
@onready var _prompt: TutorialPrompt = %TutorialPrompt
@onready var _bounce_demo: BounceDemo = %BounceDemo
@onready var _move_zone: TutorialZone = %MoveZone
@onready var _jump_zone: TutorialZone = %JumpZone
@onready var _wall_zone: TutorialZone = %WallZone
@onready var _bounce_zone: TutorialZone = %BounceZone
@onready var _up_slash_zone: TutorialZone = %UpSlashZone
@onready var _door_crystal: BounceCrystal = %DoorCrystal
@onready var _door: StaticBody2D = %Door
@onready var _skip_label: Label = %SkipLabel


func _ready() -> void:
	for zone: TutorialZone in %Zones.get_children():
		zone.body_entered.connect(_on_zone_entered.bind(zone))
		zone.body_exited.connect(_on_zone_exited.bind(zone))
		if zone.done_signal != &"":
			_player.connect(zone.done_signal, _finish_if_current.bind(zone))
	_bounce_zone.body_entered.connect(_on_bounce_zone_entered, CONNECT_ONE_SHOT)
	_door_crystal.struck.connect(_open_door, CONNECT_ONE_SHOT)
	SceneManager.transition_started.connect(_on_transition_started)


func _process(delta: float) -> void:
	if _has_skipped:
		return
	_skip_held = _skip_held + delta if Input.is_action_pressed("interact") else 0.0
	_skip_label.modulate.a = lerpf(0.5, 1.0, minf(_skip_held / SKIP_TIME, 1.0))
	if _skip_held >= SKIP_TIME and not SceneManager.is_transitioning:
		_has_skipped = true
		SceneManager.change_scene(NEXT_LEVEL, NEXT_SPAWN)


func _physics_process(_delta: float) -> void:
	if _player.velocity.x != 0.0:
		_finish_if_current(_move_zone)
	# Done once they reach the top, so the help stays up while they keep trying.
	if _player.is_on_floor():
		if _player.position.y <= JUMP_TOP:
			_finish_if_current(_jump_zone)
		if _player.position.y <= WALL_TOP:
			_finish_if_current(_wall_zone)


func _on_zone_entered(_body: Node2D, zone: TutorialZone) -> void:
	if zone.is_done:
		return
	_zone = zone
	_prompt.show_text(zone.text)


func _on_zone_exited(_body: Node2D, zone: TutorialZone) -> void:
	if _zone == zone:
		_zone = null
		_prompt.hide_text()


func _finish_if_current(zone: TutorialZone) -> void:
	if _zone != zone:
		return
	zone.is_done = true
	_zone = null
	_prompt.complete()


#the tutorial is practice, so leave it with full HP (player.gd carries HP into the next level)
func _on_transition_started(_target_path: String) -> void:
	if is_instance_valid(_player) and _player.health > 0:
		_player.health = _player.max_health
		_player.health_changed.emit(_player.health, _player.max_health)


func _on_bounce_zone_entered(_body: Node2D) -> void:
	_bounce_demo.open()


func _open_door() -> void:
	_finish_if_current(_up_slash_zone)
	var tween := create_tween()
	tween.tween_property(_door, "position:y", _door.position.y - 128.0, 0.6).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(_door.queue_free)

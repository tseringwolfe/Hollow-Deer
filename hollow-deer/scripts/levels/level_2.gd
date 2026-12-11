extends Node2D
## Level 2: a parkour run, a short approach, a checkpoint, then the Wolf arena.
## Parkour run (x < 0): small planks over spikes, a dash gap, then more planks.
## A fall costs 1 HP and restarts that section.
## Approach: wall-jump up the shaft beside the tall block, drop into the dip,
## walk under its left wall and wall-jump up the second shaft to the arena
## checkpoint. Walking into the arena closes the gate behind the player;
## it opens again once the Wolf and the arena grunts are defeated.
## If the player dies mid-fight the Wolf resets at once (asleep, full health, no
## bolts or spikes left), so it stops attacking behind the death screen. The HUD
## death screen owns what happens next (Restart reloads the level).
## Each Wolf attempt is logged by PlaytestLogger (the file path prints at startup).
## The arena floor is flat because the Wolf's antler spikes assume it. The three
## platforms are one-way wooden planks 1 tile up: jump straight up through them
## from the floor, and walk underneath them.
##
## Placeholders until other tasks land:
## - Checkpoints/* are markers where L02 checkpoints go.
## - When the Wolf dies, the AntlerDropCutscene director (N02 steps, built in the
##   Inspector) zooms in on AntlerDropSpot while the antlers fall, then returns to
##   the player (W05). Picking them up emits antlers_recovered and loads
##   ending_scene, the ending cutscene (N02).
## - Walking into the arena plays the WolfIntroCutscene once per run.
## - E (interact) hits the Wolf for 5 from anywhere, to skip through phases.

signal wolf_defeated
signal antlers_recovered

const DEBUG_SKIP_DAMAGE := 5

## Ending cutscene loaded after the antler pickup. Left empty until N02 lands.
@export_file("*.tscn") var ending_scene: String = ""
## Wait after the Wolf dies so the antlers drop as its body fades out.
@export var antler_drop_delay: float = 1.2

@onready var _player: CharacterBody2D = %Player
@onready var _wolf: WolfBoss = %Wolf
@onready var _health_bar: BossHealthBar = %BossHealthBar
@onready var _antler_cutscene: CutsceneDirector = %AntlerDropCutscene
@onready var _logger: PlaytestLogger = %PlaytestLogger


func _ready() -> void:
	_health_bar.track(_wolf)
	_logger.track(_wolf)
	_wolf.died.connect(_on_wolf_died)
	_player.connect("died", _on_player_died)
	_antler_cutscene.node_spawned.connect(_on_cutscene_spawned)


func _unhandled_input(event: InputEvent) -> void:
	if not _player.is_physics_processing():
		return
	if event.is_action_pressed("interact") and is_instance_valid(_wolf):
		_wolf.take_damage(DEBUG_SKIP_DAMAGE)


## The level, not the Wolf, decides that a player death ends the fight: the
## Wolf's own fallback only fires once the player node is freed by a reload.
## reset_fight() does nothing if the fight hasn't started or the Wolf is dead.
func _on_player_died() -> void:
	if is_instance_valid(_wolf):
		_wolf.reset_fight()


func _on_wolf_died() -> void:
	wolf_defeated.emit()
	await get_tree().create_timer(antler_drop_delay).timeout
	await _antler_cutscene.play()


func _on_cutscene_spawned(_key: StringName, node: Node) -> void:
	if node is AntlerPickup:
		(node as AntlerPickup).picked_up.connect(_on_antlers_picked_up)


func _on_antlers_picked_up() -> void:
	antlers_recovered.emit()
	if ending_scene == "":
		print("[L2] Antlers recovered; no ending_scene set yet (N02)")
		return
	SceneManager.change_scene(ending_scene)

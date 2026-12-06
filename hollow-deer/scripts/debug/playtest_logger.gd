class_name PlaytestLogger
extends Node
## Records each attempt at a boss fight for playtesting: how it ended, how long
## each phase took, which attacks the boss used, and which ones hit the player.
## A parent wires it to a boss with track(boss), like BossHealthBar.
## Each attempt adds one row to a CSV file (open it in any spreadsheet) and
## prints a short summary to the Output panel.
## Attempts end as "won" (boss died), "reset" (player died) or "quit"
## (the scene closed mid-fight).

const ATTACKS: Array[StringName] = [&"swipe", &"thrust", &"magic_bolt", &"antler_spikes"]
const PHASES := 3

## user:// is the game's own data folder; the full path prints when logging starts.
@export var log_path: String = "user://playtests/wolf_fights.csv"
## Set before a playtest so rows from different players can be told apart.
@export var tester: String = ""
## Turn off to keep the logger in a scene without writing anything.
@export var enabled: bool = true

var _session: String = ""
var _attempt: int = 0
var _in_fight: bool = false
var _fight_start_ms: int = 0
var _phase: int = 1
var _phase_start_ms: int = 0
var _phase_ms: Array[int] = []
var _used: Dictionary[StringName, int] = {}
var _hits: Dictionary[StringName, int] = {}
var _hits_by_phase: Array[int] = []
var _boss_health: int = 0
var _boss_max_health: int = 0


func _ready() -> void:
	_session = Time.get_datetime_string_from_system().replace(":", "-")
	if enabled:
		print("[Playtest] Logging boss fights to %s" % ProjectSettings.globalize_path(log_path))


func _exit_tree() -> void:
	if _in_fight:
		_end_attempt("quit")


## Connects to a boss's signals. The boss needs fight_started, fight_reset,
## died, phase_changed(phase), health_changed(current, maximum),
## attack_started(attack) and attack_landed(target, damage, attack).
func track(boss: Node) -> void:
	boss.connect("fight_started", _on_fight_started)
	boss.connect("fight_reset", _end_attempt.bind("reset"))
	boss.connect("died", _end_attempt.bind("won"))
	boss.connect("phase_changed", _on_phase_changed)
	boss.connect("health_changed", _on_health_changed)
	boss.connect("attack_started", _on_attack_started)
	boss.connect("attack_landed", _on_attack_landed)


## Column names, in the order rows are written.
static func header() -> PackedStringArray:
	var columns := PackedStringArray([
		"session", "tester", "attempt", "result", "seconds", "phase_reached",
		"boss_health_left", "hits_taken",
	])
	for phase in range(1, PHASES + 1):
		columns.append("phase%d_seconds" % phase)
	for phase in range(1, PHASES + 1):
		columns.append("phase%d_hits" % phase)
	for attack in ATTACKS:
		columns.append("%s_used" % attack)
		columns.append("%s_hits" % attack)
	return columns


func _on_fight_started() -> void:
	if _in_fight:
		# A new fight without the old one ending; keep the old one's data.
		_end_attempt("quit")
	_attempt += 1
	_in_fight = true
	_fight_start_ms = Time.get_ticks_msec()
	_phase = 1
	_phase_start_ms = _fight_start_ms
	_phase_ms.assign([0, 0, 0])
	_hits_by_phase.assign([0, 0, 0])
	_used.clear()
	_hits.clear()
	for attack in ATTACKS:
		_used[attack] = 0
		_hits[attack] = 0


func _on_phase_changed(phase: int) -> void:
	if not _in_fight or phase == _phase:
		return
	_close_phase()
	_phase = phase


func _on_health_changed(current: int, maximum: int) -> void:
	_boss_health = current
	_boss_max_health = maximum


func _on_attack_started(attack: StringName) -> void:
	if _in_fight:
		_used[attack] = _used.get(attack, 0) + 1


## The boss emits attack_landed just before dealing the damage, so this can ask
## the target whether the hit will count, and a killing blow is still logged.
func _on_attack_landed(target: Node2D, _damage: int, attack: StringName) -> void:
	if not _in_fight:
		return
	if target.has_method("can_take_damage") and not target.call("can_take_damage"):
		return
	_hits[attack] = _hits.get(attack, 0) + 1
	_hits_by_phase[_phase - 1] += 1


func _close_phase() -> void:
	var now := Time.get_ticks_msec()
	_phase_ms[_phase - 1] += now - _phase_start_ms
	_phase_start_ms = now


func _end_attempt(result: String) -> void:
	if not _in_fight:
		return
	_in_fight = false
	_close_phase()
	if result == "won":
		_boss_health = 0
	var seconds := (Time.get_ticks_msec() - _fight_start_ms) / 1000.0
	var hits_taken := 0
	for count: int in _hits.values():
		hits_taken += count

	var row := PackedStringArray([
		_session, tester, str(_attempt), result, "%.1f" % seconds, str(_phase),
		str(_boss_health), str(hits_taken),
	])
	for ms in _phase_ms:
		row.append("%.1f" % (ms / 1000.0))
	for hits in _hits_by_phase:
		row.append(str(hits))
	for attack in ATTACKS:
		row.append(str(_used.get(attack, 0)))
		row.append(str(_hits.get(attack, 0)))

	print("[Playtest] Attempt %d: %s after %.1fs in phase %d, %d hits taken, boss at %d/%d" % [
		_attempt, result, seconds, _phase, hits_taken, _boss_health, _boss_max_health,
	])
	if enabled:
		_write_row(row)


func _write_row(row: PackedStringArray) -> void:
	var dir := log_path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir):
		DirAccess.make_dir_recursive_absolute(dir)
	var is_new := not FileAccess.file_exists(log_path)
	var file := FileAccess.open(log_path, FileAccess.READ_WRITE if not is_new else FileAccess.WRITE)
	if file == null:
		push_error("[Playtest] Could not write %s: %s" % [log_path, error_string(FileAccess.get_open_error())])
		return
	file.seek_end()
	if is_new:
		file.store_csv_line(header())
	file.store_csv_line(row)
	file.close()

extends GdUnitTestSuite
## Tests that actors' signals play the right sounds, that sounds outlive the
## actor, and that the boss music follows the fight, including when it resets.

const WOLF := "res://scenes/actors/bosses/wolf.tscn"
const ENEMIES: Array[String] = [
	"res://scenes/actors/enemies/enemy_base.tscn",
	"res://scenes/actors/enemies/slime.tscn",
	"res://scenes/actors/enemies/rat.tscn",
]

var _arena: TestArena


func before_test() -> void:
	_arena = auto_free(TestArena.new())
	add_child(_arena)
	_arena.add_floor(-300.0, 600.0)
	_stop_all()


func after_test() -> void:
	_stop_all()


func _stop_all() -> void:
	AudioManager.play_music(null)
	for child in AudioManager.get_children():
		if child is AudioStreamPlayer2D:
			child.free()


## How many times a sound is playing right now.
func _playing(stream: AudioStream) -> int:
	var count := 0
	for child in AudioManager.get_children():
		if child is AudioStreamPlayer2D and (child as AudioStreamPlayer2D).stream == stream:
			count += 1
	return count


func _start_fight() -> WolfBoss:
	var wolf := _arena.spawn(WOLF, Vector2.ZERO) as WolfBoss
	wolf._on_detection_area_body_entered(_arena.add_player(Vector2(-100.0, 0.0)))
	return wolf


func test_buses_exist_for_volume_settings() -> void:
	assert_int(AudioServer.get_bus_index(AudioManager.MUSIC_BUS)).is_greater(0)
	assert_int(AudioServer.get_bus_index(AudioManager.SFX_BUS)).is_greater(0)


func test_every_enemy_has_all_its_own_sounds() -> void:
	var seen: Array[AudioStream] = []
	for path in ENEMIES:
		var sounds := (_arena.spawn(path, Vector2.ZERO) as EnemyBase)._sounds
		for stream: AudioStream in [sounds.attack_sound, sounds.hurt_sound, sounds.death_sound]:
			assert_object(stream).is_not_null()
			assert_bool(stream in seen).is_false()
			seen.append(stream)


func test_every_wolf_attack_has_its_own_windup_and_attack_sound() -> void:
	var sounds := (_arena.spawn(WOLF, Vector2.ZERO) as WolfBoss)._sounds
	var seen: Array[AudioStream] = []
	for key: String in WolfBoss.Attack.keys():
		for set_: Dictionary in [sounds.windup_sounds, sounds.attack_sounds]:
			var stream: AudioStream = set_.get(StringName(key.to_lower()))
			assert_object(stream).is_not_null()
			assert_bool(stream in seen).is_false()
			seen.append(stream)


func test_enemy_plays_attack_hurt_and_death_sounds() -> void:
	var enemy := _arena.spawn(ENEMIES[0], Vector2.ZERO) as EnemyBase
	enemy._change_state(EnemyBase.State.ATTACK)
	assert_int(_playing(enemy._sounds.attack_sound)).is_equal(1)
	enemy.take_damage(1)
	assert_int(_playing(enemy._sounds.hurt_sound)).is_equal(1)
	enemy.take_damage(enemy.max_health)
	assert_int(_playing(enemy._sounds.death_sound)).is_equal(1)
	assert_int(_playing(enemy._sounds.hurt_sound)).is_equal(1)


func test_death_sound_outlives_the_enemy() -> void:
	var enemy := _arena.spawn(ENEMIES[0], Vector2.ZERO) as EnemyBase
	var death := enemy._sounds.death_sound
	enemy.take_damage(enemy.max_health)
	enemy.free()
	assert_int(_playing(death)).is_equal(1)


func test_wolf_plays_windup_then_attack_sound() -> void:
	var wolf := _start_fight()
	wolf._attack = WolfBoss.Attack.THRUST
	wolf._change_state(WolfBoss.State.WINDUP)
	assert_int(_playing(wolf._sounds.windup_sounds[&"thrust"])).is_equal(1)
	assert_int(_playing(wolf._sounds.attack_sounds[&"thrust"])).is_equal(0)
	wolf._change_state(WolfBoss.State.ACTIVE)
	assert_int(_playing(wolf._sounds.attack_sounds[&"thrust"])).is_equal(1)


func test_wolf_howls_first_then_roars_and_is_silent_when_hit_mid_roar() -> void:
	var wolf := _start_fight()
	var sounds := wolf._sounds
	assert_int(_playing(sounds.howl_sound)).is_equal(1)
	assert_int(_playing(sounds.roar_sound)).is_equal(0)
	# Invulnerable while roaring, so there is no hurt sound.
	wolf.take_damage(1)
	assert_int(_playing(sounds.hurt_sound)).is_equal(0)
	wolf._change_state(WolfBoss.State.CHASE)
	wolf.take_damage(11)
	assert_int(_playing(sounds.hurt_sound)).is_equal(1)
	assert_int(_playing(sounds.roar_sound)).is_equal(1)
	assert_int(_playing(sounds.howl_sound)).is_equal(1)


func test_wolf_hurt_sound_varies() -> void:
	var hurt := (_arena.spawn(WOLF, Vector2.ZERO) as WolfBoss)._sounds.hurt_sound
	assert_int((hurt as AudioStreamRandomizer).streams_count).is_equal(2)


func test_fight_music_stops_on_reset_and_restarts_on_retry() -> void:
	var wolf := _start_fight()
	assert_object(AudioManager.get_music()).is_same(wolf._sounds.fight_music)
	wolf.reset_fight()
	assert_object(AudioManager.get_music()).is_not_same(wolf._sounds.fight_music)
	# The reset refills its health, which isn't a hit.
	assert_int(_playing(wolf._sounds.hurt_sound)).is_equal(0)
	wolf._on_detection_area_body_entered(_arena.add_player(Vector2(-100.0, 0.0)))
	assert_object(AudioManager.get_music()).is_same(wolf._sounds.fight_music)


func test_fight_music_stops_when_the_wolf_dies() -> void:
	var wolf := _start_fight()
	wolf._change_state(WolfBoss.State.CHASE)
	wolf.take_damage(wolf.max_health)
	assert_object(AudioManager.get_music()).is_not_same(wolf._sounds.fight_music)
	assert_int(_playing(wolf._sounds.death_sound)).is_equal(1)


func test_same_music_carries_on_without_restarting() -> void:
	var track := load(AudioManager.DUNGEON_MUSIC) as AudioStream
	AudioManager.play_music(track)
	var player := AudioManager._music_player
	AudioManager.play_music(track)
	assert_object(AudioManager._music_player).is_same(player)
	assert_str(player.bus).is_equal(AudioManager.MUSIC_BUS)


func test_player_slash_and_dash_sounds_respect_their_cooldowns() -> void:
	var runner := scene_runner("res://scenes/test_level.tscn")
	var player := runner.scene().get_node("Player")
	var sounds := player.get_node("PlayerSounds") as PlayerSounds
	await _arena.wait(0.1)

	# Pressing again during the cooldown does nothing, so it's silent too.
	player.call("attack")
	player.call("attack")
	assert_int(_playing(sounds.attack_sound)).is_equal(1)

	runner.simulate_action_press("dash")
	await _arena.wait(0.1)
	runner.simulate_action_release("dash")
	assert_int(_playing(sounds.dash_sound)).is_equal(1)


func test_heartbeat_plays_only_on_the_last_hit_point() -> void:
	var runner := scene_runner("res://scenes/test_level.tscn")
	var player := runner.scene().get_node("Player")
	var sounds := player.get_node("PlayerSounds") as PlayerSounds
	assert_bool(sounds.is_heart_beating()).is_false()

	player.call("take_damage", int(player.get("max_health")) - 2)
	assert_bool(sounds.is_heart_beating()).is_false()
	player.set("_invincible", false)
	player.call("take_damage", 1)
	assert_bool(sounds.is_heart_beating()).is_true()

	# Healing stops it, and so does dying.
	player.call("heal", 1)
	assert_bool(sounds.is_heart_beating()).is_false()
	player.set("_invincible", false)
	player.call("take_damage", 1)
	assert_bool(sounds.is_heart_beating()).is_true()
	player.set("_invincible", false)
	player.call("take_damage", 1)
	assert_bool(sounds.is_heart_beating()).is_false()
	assert_bool(sounds._heartbeat.playing).is_false()
	# Let the player's invincibility timers finish before the scene is freed.
	await _arena.wait(0.6)


func test_low_health_glow_pulses_with_the_heartbeat() -> void:
	var player := _arena.spawn("res://scenes/player.tscn", Vector2.ZERO)
	var glow := player.get_node("LowHealthGlow") as LowHealthGlow
	var sounds := player.get_node("PlayerSounds") as PlayerSounds
	player.emit_signal("health_changed", 2, 5)
	await _arena.wait(0.2)
	assert_float(glow.get_alpha()).is_equal(0.0)

	player.emit_signal("health_changed", 1, 5)
	await _arena.wait(0.15)
	var on_beat := glow.get_alpha()
	assert_float(on_beat).is_greater(glow.rest_alpha)
	await _arena.wait(0.8)
	assert_float(glow.get_alpha()).is_equal_approx(glow.rest_alpha, 0.01)
	# The next beat.
	await sounds.heart_beat
	await _arena.wait(0.15)
	assert_float(glow.get_alpha()).is_greater(glow.rest_alpha)

	# Healing and dying both clear it.
	for health: int in [2, 0]:
		player.emit_signal("health_changed", 1, 5)
		await _arena.wait(0.15)
		player.emit_signal("health_changed", health, 5)
		await _arena.wait(0.9)
		assert_float(glow.get_alpha()).is_equal_approx(0.0, 0.01)


func test_player_jump_and_landing_sounds_play_once_each() -> void:
	var runner := scene_runner("res://scenes/test_level.tscn")
	var player := runner.scene().get_node("Player") as CharacterBody2D
	var sounds := player.get_node("PlayerSounds") as PlayerSounds
	var landings := [0]
	await _arena.wait_until(player.is_on_floor)
	await _arena.wait(0.1)
	_stop_all()
	player.connect("landed", func(_speed: float) -> void: landings[0] += 1)

	runner.simulate_action_press("jump")
	await _arena.wait(0.05)
	runner.simulate_action_release("jump")
	assert_int(_playing(sounds.jump_sound)).is_equal(1)
	assert_int(_playing(sounds.land_sound)).is_equal(0)

	await _arena.wait_until(func() -> bool: return landings[0] > 0)
	assert_int(_playing(sounds.land_sound)).is_equal(1)
	await _arena.wait(0.1)
	assert_int(landings[0]).is_equal(1)


func test_landing_reports_the_speed_of_the_frame_it_landed() -> void:
	var player := _arena.spawn("res://scenes/player.tscn", Vector2(0.0, -30.0)) as CharacterBody2D
	var speeds: Array[float] = []
	player.connect("landed", func(speed: float) -> void: speeds.append(speed))
	var last_air_speed := 0.0
	for i in 60:
		if not player.is_on_floor():
			last_air_speed = player.velocity.y
		await get_tree().physics_frame
	assert_int(speeds.size()).is_equal(1)
	# One more frame of gravity than the last frame spent fully in the air.
	assert_float(speeds[0]).is_greater(last_air_speed)


func test_tiny_drops_do_not_thud() -> void:
	var runner := scene_runner("res://scenes/test_level.tscn")
	var player := runner.scene().get_node("Player") as CharacterBody2D
	var sounds := player.get_node("PlayerSounds") as PlayerSounds
	await _arena.wait_until(player.is_on_floor)
	_stop_all()
	player.emit_signal("landed", sounds.min_land_speed - 1.0)
	assert_int(_playing(sounds.land_sound)).is_equal(0)
	player.emit_signal("landed", sounds.min_land_speed)
	assert_int(_playing(sounds.land_sound)).is_equal(1)


func test_player_wall_jump_sound() -> void:
	var runner := scene_runner("res://scenes/test_level.tscn")
	var player := runner.scene().get_node("Player") as CharacterBody2D
	var sounds := player.get_node("PlayerSounds") as PlayerSounds
	# Same approach as player_test: push into the wall in mid-air, then jump.
	var wall := runner.scene().get_node("Wall") as Node2D
	await _arena.wait(0.1)
	player.global_position = wall.global_position + Vector2(-40.0, -20.0)
	runner.simulate_action_press("move_right")
	await _arena.wait_until(player.is_on_wall_only)
	runner.simulate_action_press("jump")
	await _arena.wait(0.05)
	runner.simulate_action_release("jump")
	runner.simulate_action_release("move_right")
	assert_int(_playing(sounds.wall_jump_sound)).is_equal(1)
	assert_int(_playing(sounds.jump_sound)).is_equal(0)

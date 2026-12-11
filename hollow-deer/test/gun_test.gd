extends GdUnitTestSuite
## Tests for the gun: finding it, its hidden sprite and pickup hint, firing,
## running out, and keeping it.

const ENEMY := "res://scenes/actors/enemies/enemy_base.tscn"
const PLAYER := "res://scenes/player.tscn"
const GUN_DROP := "res://scenes/components/gun_drop.tscn"

var _arena: TestArena


func before_test() -> void:
	Gun.forget()
	_arena = auto_free(TestArena.new())
	add_child(_arena)
	_arena.add_floor(-400.0, 400.0)


func after_test() -> void:
	Input.action_release("shoot")
	Gun.forget()
	for node in get_tree().root.find_children("*", "Bullet", true, false):
		node.free()


func _gun(player: Node) -> Gun:
	return player.get_node("Gun") as Gun


func _prompt_panel(gun: Gun) -> Control:
	return gun.get_node("GunPrompt/Panel") as Control


func _assert_equipped_without_artwork(gun: Gun) -> void:
	# The parent stays visible because gameplay uses it as the equipped flag.
	assert_bool(gun.visible).is_true()
	assert_bool((gun.get_node("Sprite2D") as Sprite2D).is_visible_in_tree()).is_false()
	assert_bool((gun.get_node("AmmoUI") as CanvasLayer).visible).is_true()


func _bullets() -> int:
	return get_tree().root.find_children("*", "Bullet", true, false).size()


func _spawn_still_enemy(x: float) -> EnemyBase:
	var enemy := (load(ENEMY) as PackedScene).instantiate() as EnemyBase
	enemy.patrol_distance = 0.0
	enemy.move_speed = 0.0
	enemy.position = Vector2(x, 0.0)
	_arena.add_child(enemy)
	return enemy


## A GunDrop watching count enemies.
func _drop_with_enemies(count: int, chance: float) -> Array[EnemyBase]:
	var group := Node2D.new()
	_arena.add_child(group)
	var spawned: Array[EnemyBase] = []
	for i in count:
		var enemy := _spawn_still_enemy(50.0 * i)
		enemy.reparent(group)
		spawned.append(enemy)
	var drop := (load(GUN_DROP) as PackedScene).instantiate() as GunDrop
	drop.enemies = group
	drop.drop_chance = chance
	_arena.add_child(drop)
	return spawned


func _pickups() -> Array[Node]:
	return _arena.find_children("*", "GunPickup", true, false)


func test_cannot_shoot_before_finding_it() -> void:
	var gun := _gun(_arena.spawn(PLAYER, Vector2.ZERO))
	gun.shoot()
	assert_bool(gun.visible).is_false()
	assert_int(_bullets()).is_equal(0)


func test_hint_and_ammo_ui_are_hidden_before_pickup() -> void:
	var gun := _gun(_arena.spawn(PLAYER, Vector2.ZERO))
	await _arena.wait(0.4)
	assert_float(_prompt_panel(gun).modulate.a).is_equal_approx(0.0, 0.01)
	assert_bool((gun.get_node("AmmoUI") as CanvasLayer).visible).is_false()


func test_shoot_input_turns_hint_green_then_hides_it_only_once() -> void:
	var player := _arena.spawn(PLAYER, Vector2.ZERO)
	player.call("give_gun")
	var gun := _gun(player)
	var panel := _prompt_panel(gun)
	var shots := [0]
	gun.fired.connect(func() -> void: shots[0] += 1)
	await _arena.wait(0.4)
	assert_float(panel.modulate.a).is_equal_approx(1.0, 0.01)
	assert_that(panel.modulate).is_equal(Color.WHITE)

	# Verify the right mouse button is mapped to the action used below.
	var right_click_shoots := false
	for event: InputEvent in InputMap.action_get_events("shoot"):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
			right_click_shoots = true
	assert_bool(right_click_shoots).is_true()
	Input.action_press("shoot")
	await _arena.wait(0.05)
	Input.action_release("shoot")
	assert_int(shots[0]).is_equal(1)
	assert_int(gun.get_ammo()).is_equal(gun.max_ammo - 1)
	assert_that(panel.modulate).is_equal(TutorialPrompt.DONE_COLOR)
	_assert_equipped_without_artwork(gun)
	await _arena.wait(0.4)
	assert_float(panel.modulate.a).is_equal_approx(1.0, 0.01)
	await _arena.wait(0.9)
	assert_float(panel.modulate.a).is_equal_approx(0.0, 0.01)

	# A later shot must not restart the green flash or bring the hint back.
	gun.shoot()
	assert_int(gun.get_ammo()).is_equal(gun.max_ammo - 2)
	await _arena.wait(0.05)
	assert_float(panel.modulate.a).is_equal_approx(0.0, 0.01)


func test_empty_click_does_not_complete_the_hint() -> void:
	var player := _arena.spawn(PLAYER, Vector2.ZERO)
	player.call("give_gun")
	var gun := _gun(player)
	await _arena.wait(0.4)
	gun._set_ammo(0)
	gun.shoot()
	assert_int(_bullets()).is_equal(0)
	assert_that(_prompt_panel(gun).modulate).is_equal(Color.WHITE)
	await _arena.wait(1.2)
	assert_float(_prompt_panel(gun).modulate.a).is_equal_approx(1.0, 0.01)


func test_bullet_hurts_an_enemy_once_and_disappears() -> void:
	var player := _arena.spawn(PLAYER, Vector2.ZERO)
	var enemy := _spawn_still_enemy(80.0)
	player.call("give_gun")
	_gun(player).aim_at(enemy.global_position + Vector2(0.0, -5.0))
	_gun(player).shoot()
	assert_int(_bullets()).is_equal(1)
	await _arena.wait(0.6)
	assert_int(enemy._health).is_equal(enemy.max_health - 1)
	assert_int(_bullets()).is_equal(0)


func test_walls_stop_bullets() -> void:
	var player := _arena.spawn(PLAYER, Vector2.ZERO)
	var enemy := _spawn_still_enemy(90.0)
	_arena.add_wall(50.0)
	player.call("give_gun")
	_gun(player).aim_at(enemy.global_position + Vector2(0.0, -5.0))
	_gun(player).shoot()
	await _arena.wait(0.6)
	assert_int(enemy._health).is_equal(enemy.max_health)
	assert_int(_bullets()).is_equal(0)


func test_bullets_do_not_hurt_the_player() -> void:
	var player := _arena.spawn(PLAYER, Vector2.ZERO)
	var health: int = player.get("health")
	player.call("give_gun")
	_gun(player).aim_at(Vector2(0.0, -100.0))
	_gun(player).shoot()
	await _arena.wait(0.2)
	assert_int(player.get("health")).is_equal(health)


func test_cooldown_and_running_out_of_ammo() -> void:
	var player := _arena.spawn(PLAYER, Vector2.ZERO)
	player.call("give_gun")
	var gun := _gun(player)
	var clicks := [0]
	gun.clicked_empty.connect(func() -> void: clicks[0] += 1)
	gun.aim_at(Vector2(0.0, -100.0))
	gun.shoot()
	gun.shoot()
	assert_int(gun.get_ammo()).is_equal(gun.max_ammo - 1)
	for i in gun.max_ammo:
		gun._cooldown_left = 0.0
		gun.shoot()
	assert_int(gun.get_ammo()).is_equal(0)
	assert_int(clicks[0]).is_equal(1)
	assert_int(_bullets()).is_equal(gun.max_ammo)


func test_dying_puts_it_away() -> void:
	var player := _arena.spawn(PLAYER, Vector2.ZERO)
	player.call("give_gun")
	await _arena.wait(0.4)
	assert_float(_prompt_panel(_gun(player)).modulate.a).is_equal_approx(1.0, 0.01)
	player.call("take_damage", 99)
	_gun(player).shoot()
	assert_bool(_gun(player).visible).is_false()
	assert_bool((_gun(player).get_node("AmmoUI") as CanvasLayer).visible).is_false()
	assert_int(_bullets()).is_equal(0)
	await _arena.wait(0.4)
	assert_float(_prompt_panel(_gun(player)).modulate.a).is_equal_approx(0.0, 0.01)


func test_kept_and_refilled_in_the_next_level_but_not_a_new_game() -> void:
	var first := _arena.spawn(PLAYER, Vector2.ZERO)
	first.call("give_gun")
	_gun(first).shoot()
	first.free()
	var second := _arena.spawn(PLAYER, Vector2.ZERO)
	_assert_equipped_without_artwork(_gun(second))
	assert_int(_gun(second).get_ammo()).is_equal(_gun(second).max_ammo)
	await _arena.wait(0.4)
	assert_float(_prompt_panel(_gun(second)).modulate.a).is_equal_approx(0.0, 0.01)
	second.free()
	Gun.forget()
	assert_bool(_gun(_arena.spawn(PLAYER, Vector2.ZERO)).visible).is_false()


func test_unfinished_hint_does_not_repeat_on_respawn_but_returns_in_a_new_game() -> void:
	var first := _arena.spawn(PLAYER, Vector2.ZERO)
	first.call("give_gun")
	first.free() # Leave before firing: ownership still suppresses the next hint.
	var second := _arena.spawn(PLAYER, Vector2.ZERO)
	await _arena.wait(0.4)
	_assert_equipped_without_artwork(_gun(second))
	assert_float(_prompt_panel(_gun(second)).modulate.a).is_equal_approx(0.0, 0.01)
	second.free()
	Gun.forget()
	var new_player := _arena.spawn(PLAYER, Vector2.ZERO)
	new_player.call("give_gun")
	await _arena.wait(0.4)
	var label := _gun(new_player).get_node("GunPrompt/Panel/Label") as RichTextLabel
	assert_str(label.text).is_equal("Aim with mouse and right click to shoot")
	assert_that(_prompt_panel(_gun(new_player)).modulate).is_equal(Color.WHITE)


func test_enemy_drops_it_once_and_touching_it_gives_the_gun() -> void:
	var enemies := _drop_with_enemies(3, 1.0)
	for enemy in enemies:
		enemy.take_damage(enemy.max_health)
	await _arena.wait(0.1)
	assert_int(_pickups().size()).is_equal(1)
	var pickup_sprite := _pickups()[0].get_node("Sprite2D") as Sprite2D
	assert_bool(pickup_sprite.is_visible_in_tree()).is_true()
	var player := _arena.spawn(PLAYER, (_pickups()[0] as Node2D).global_position)
	await _arena.wait(0.5)
	_assert_equipped_without_artwork(_gun(player))
	assert_int(_pickups().size()).is_equal(0)
	var label := _gun(player).get_node("GunPrompt/Panel/Label") as RichTextLabel
	assert_str(label.text).is_equal("Aim with mouse and right click to shoot")
	assert_that(_prompt_panel(_gun(player)).modulate).is_equal(Color.WHITE)


func test_last_enemy_always_drops_it() -> void:
	var enemies := _drop_with_enemies(2, 0.0)
	enemies[0].take_damage(enemies[0].max_health)
	await _arena.wait(0.1)
	assert_int(_pickups().size()).is_equal(0)
	enemies[1].take_damage(enemies[1].max_health)
	await _arena.wait(0.1)
	assert_int(_pickups().size()).is_equal(1)


func test_does_not_drop_if_already_owned() -> void:
	var enemies := _drop_with_enemies(1, 1.0)
	Gun.is_owned = true
	enemies[0].take_damage(enemies[0].max_health)
	await _arena.wait(0.1)
	assert_int(_pickups().size()).is_equal(0)


func test_level_1_enemies_can_drop_it() -> void:
	var level := scene_runner("res://scenes/levels/level_1.tscn").scene()
	var drop := level.get_node("GunDrop") as GunDrop
	assert_int(drop._enemies_left).is_equal(
			level.get_node("Enemies").find_children("*", "EnemyBase", true, false).size())
	assert_int(drop._enemies_left).is_greater(0)


func _ammo_pickups() -> Array[Node]:
	return _arena.find_children("*", "AmmoPickup", true, false)


func _ammo_drop(enemies: Node, chance: float) -> void:
	var drop := (load("res://scenes/components/ammo_drop.tscn") as PackedScene).instantiate() as AmmoDrop
	drop.enemies = enemies
	drop.drop_chance = chance
	_arena.add_child(drop)


func test_enemies_drop_ammo_only_once_the_gun_is_found() -> void:
	var first := _spawn_still_enemy(0.0)
	var second := _spawn_still_enemy(50.0)
	_ammo_drop(_arena, 1.0)
	first.take_damage(first.max_health)
	await _arena.wait(0.1)
	assert_int(_ammo_pickups().size()).is_equal(0)
	Gun.is_owned = true
	second.take_damage(second.max_health)
	await _arena.wait(0.1)
	assert_int(_ammo_pickups().size()).is_equal(1)


func test_ammo_does_not_drop_at_zero_chance() -> void:
	var enemy := _spawn_still_enemy(0.0)
	Gun.is_owned = true
	_ammo_drop(_arena, 0.0)
	enemy.take_damage(enemy.max_health)
	await _arena.wait(0.1)
	assert_int(_ammo_pickups().size()).is_equal(0)


func test_ammo_is_left_until_there_is_room_and_never_overfills() -> void:
	var player := _arena.spawn(PLAYER, Vector2.ZERO)
	player.call("give_gun")
	var gun := _gun(player)
	_arena.spawn("res://scenes/components/ammo_pickup.tscn", Vector2.ZERO)
	await _arena.wait(0.2)
	assert_int(_ammo_pickups().size()).is_equal(1)
	gun.aim_at(Vector2(0.0, -100.0))
	gun.shoot()
	await _arena.wait(0.2)
	assert_int(_ammo_pickups().size()).is_equal(0)
	assert_int(gun.get_ammo()).is_equal(gun.max_ammo)


func test_both_levels_can_drop_ammo() -> void:
	for level: String in ["level_1", "level_2"]:
		var scene := scene_runner("res://scenes/levels/%s.tscn" % level).scene()
		var drop := scene.get_node("AmmoDrop") as AmmoDrop
		assert_object(drop.enemies).is_same(scene.get_node("Enemies"))


func test_ammo_count_turns_red_when_nearly_out() -> void:
	var player := _arena.spawn(PLAYER, Vector2.ZERO)
	player.call("give_gun")
	var gun := _gun(player)
	var label := gun.get_node("%AmmoLabel") as Label
	gun._set_ammo(Gun.LOW_AMMO + 1)
	assert_str(label.text).is_equal(str(Gun.LOW_AMMO + 1))
	assert_that(label.modulate).is_equal(Color.WHITE)
	gun._set_ammo(Gun.LOW_AMMO)
	assert_that(label.modulate).is_equal(Gun.LOW_AMMO_COLOR)
	assert_bool(gun.add_ammo(6)).is_true()
	assert_that(label.modulate).is_equal(Color.WHITE)

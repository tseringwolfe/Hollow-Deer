extends CharacterBody2D

signal jumped
signal wall_jumped
signal landed(fall_speed: float)

signal attack_started
signal attack_finished

signal dash_started
signal dash_ended
signal dash_available_changed(available: bool)

const ATTACK_COMMAND := preload("res://scripts/commands/attack_command.gd")

const SPEED = 100.0
const JUMP_VELOCITY = -200.0
const TIME_BEFORE_SLIDING = 0.25
const WALL_SLIDE_ACCELERATION = 40.0
const WALL_SLIDE_MAX_SPEED = 220.0
const WALL_JUMP_PUSH_X = 160.0
const WALL_JUMP_VELOCITY_Y = -200.0
const WALL_JUMP_LOCKOUT = 0.12

#dash related exports
@export var dash_speed: float = 300.0
@export var dash_time: float = 0.15
@export var dash_cooldown: float = 0.4
@export var was_on_floor: bool = false

@export_group("Melee Attack")
@export_range(1, 100) var attack_damage: int = 1
@export_range(1.0, 100.0) var attack_range: float = 24.0
@export_range(1.0, 100.0) var attack_height: float = 16.0
@export_range(0.01, 2.0) var attack_active_duration: float = 0.12
@export_range(0.01, 5.0) var attack_cooldown: float = 0.35
@export var attack_uses_animation: bool = false
@export_group("")

var _attack_time_left := 0.0
var _attack_cooldown_left := 0.0
var fire1 := ATTACK_COMMAND.new()
var _attacking := false

@onready var _melee_hit_box := %MeleeHitBox

var _is_dashing := false
var _dash_timer := 0.0
var _dash_cooldown_timer := 0.0 #stops player from dashing forever
var _dash_direction := 1.0
var _can_air_dash := true #we have a one-air-dash limit

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
@onready var animated_sprite := $AnimatedSprite2D

var _wall_jump_lockout := 0.0
var _wall_cling_time := 0.0
var _fall_speed := 0.0 #speed on the last frame in the air; landing zeroes velocity.y


func _physics_process(delta: float) -> void:
	_attack_cooldown_left = maxf(_attack_cooldown_left - delta, 0.0)
	if is_on_floor() and not _can_air_dash:
		_can_air_dash = true
		dash_available_changed.emit(true)

	if _dash_cooldown_timer > 0.0:
		_dash_cooldown_timer -= delta #reduce timer

	if Input.is_action_just_pressed("dash") and _dash_cooldown_timer <= 0.0 and (is_on_floor() or _can_air_dash):
		_start_dash()

	if _is_dashing:
		if not (_attacking and attack_uses_animation):
			animated_sprite.play("jump")
		_update_dash(delta)
		move_and_slide() #move player using dash velocity
		_update_floor_state()
		_update_melee(delta)
		return

	var on_wall := is_on_wall_only()
	var clinging := on_wall and velocity.y >= 0.0

	# Gravity only applies when not clinging; clinging takes over the Y velocity.
	if not is_on_floor() and not clinging:
		velocity += get_gravity() * delta

	# Wall cling: hold still briefly, then accelerate into a slide up to a max.
	if clinging:
		if _wall_cling_time < TIME_BEFORE_SLIDING:
			velocity.y = 0.0
		else:
			var slide_time := _wall_cling_time - TIME_BEFORE_SLIDING
			velocity.y = min(slide_time * WALL_SLIDE_ACCELERATION, WALL_SLIDE_MAX_SPEED)
		_wall_cling_time += delta
	else:
		_wall_cling_time = 0.0

	# Handle jump / wall jump.
	if Input.is_action_just_pressed("jump"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
			jumped.emit()
		elif on_wall:
			var wall_normal := get_wall_normal()
			velocity.x = wall_normal.x * WALL_JUMP_PUSH_X
			velocity.y = WALL_JUMP_VELOCITY_Y
			_wall_jump_lockout = WALL_JUMP_LOCKOUT
			VFXManager.play_particle("wall_dust", global_position, Vector2.ZERO)
			wall_jumped.emit()

	if _wall_jump_lockout > 0.0:
		_wall_jump_lockout -= delta

	# Get the input direction and handle the movement/deceleration.
	var direction := Input.get_axis("move_left", "move_right")

	# Flip the sprite
	if direction > 0:
		animated_sprite.flip_h = true
	elif direction < 0:
		animated_sprite.flip_h = false

	# An animation-controlled attack owns the sprite until finish_attack().
	if not (_attacking and attack_uses_animation):
		# play animations
		if is_on_floor():
			if direction == 0:
				animated_sprite.play("idle")
			else:
				animated_sprite.play("walk")
		else:
			# TODO: add dash animation
			# TODO: swap to a wall_slide animation when it exists.
			animated_sprite.play("jump")

	# During the lockout, preserve the wall-jump push instead of taking input.
	if _wall_jump_lockout <= 0.0:
		if direction:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	_update_floor_state()
	_update_melee(delta)

func _start_dash() -> void:
	_is_dashing = true
	_dash_timer = dash_time
	_dash_cooldown_timer = dash_cooldown
	
	if not is_on_floor():
		_can_air_dash = false
		dash_available_changed.emit(false)

	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0:
		animated_sprite.flip_h = direction > 0.0
		_dash_direction = sign(direction)
	#if you press dash without left or right just dash the way youre already facing
	elif animated_sprite.flip_h:
		_dash_direction = 1.0 #right
	else:
		_dash_direction = -1.0 #left
	
	# TODO: implement offset calculation
	# TODO: create dictionary for parameters
	if is_on_floor():
		VFXManager.play_animation("dash", global_position, _dash_direction < 0)
	else:
		VFXManager.play_animation("air_dash", global_position, _dash_direction < 0)
		
	dash_started.emit()

signal health_changed(current: int, maximum: int)
signal died

@export var max_health: int = 5
@export var invincible_time: float = 0.5 #seconds player cant be hurt after a hit

var health: int = 5
var _invincible: bool = false
var _dead: bool = false


func _ready() -> void:
	_melee_hit_box.configure(attack_range, attack_height)
	%PlayerSounds.track(self)
	%PlayerSounds.track_gun(%Gun)
	%Gun.hold(self)
	died.connect(%Gun.put_away)
	health = max_health
	health_changed.emit(health, max_health)#show HP when level starts

#false while dead or briefly invincible after a hit
func can_take_damage() -> bool:
	return not _dead and not _invincible

#called by enemies
func take_damage(amount: int) -> void:
	if not can_take_damage():
		return

	health = maxi(health - amount, 0)
	health_changed.emit(health, max_health)

	if health == 0:
		_die()
		return

	_invincible = true
	animated_sprite.modulate = Color.RED #tints the deer red
	await get_tree().create_timer(invincible_time).timeout #creates timer for invincible_time
	animated_sprite.modulate = Color.WHITE #undo tint
	_invincible = false

#called by the gun pickup
func give_gun() -> void:
	%Gun.unlock()

#called by ammo pickups, returns false if the gun is full (or not found yet)
func give_ammo(amount: int) -> bool:
	return %Gun.add_ammo(amount)

#health potions add HP
func heal(amount: int) -> void:
	if _dead:
		return
	health = mini(health + amount, max_health)
	health_changed.emit(health, max_health) #HUD updates automatically

func _die() -> void:
	VFXManager.play_particle("death_explosion", global_position, Vector2(0,-5), Color.CRIMSON)
	_dead = true
	finish_attack()
	velocity = Vector2.ZERO
	set_physics_process(false)#stop moving
	died.emit()

func _update_dash(delta: float) -> void:
	velocity.x = _dash_direction * dash_speed
	velocity.y = 0.0
	_dash_timer -= delta
	if _dash_timer <= 0.0:
		_is_dashing = false
		dash_ended.emit()

#TODO: add attack animation

func attack() -> void:
	if _dead or not is_physics_processing() or _attacking or _attack_cooldown_left > 0.0:
		return
	_attacking = true
	_attack_time_left = attack_active_duration
	_attack_cooldown_left = attack_cooldown
	_melee_hit_box.reset_swing()
	if not attack_uses_animation:
		begin_attack_window()
	
	var facing := 1.0 if animated_sprite.flip_h else -1.0
	VFXManager.play_animation("small_slash", global_position, facing < 0.0, Vector2(facing * attack_range * 0.5, -8.0))
	
	attack_started.emit()


#call on the first damaging frame
func begin_attack_window() -> void:
	if _attacking and not _dead and is_physics_processing():
		_melee_hit_box.begin_attack_window()


#call after the last damaging frame
func end_attack_window() -> void:
	_melee_hit_box.end_attack_window()


#call at the end
func finish_attack() -> void:
	end_attack_window()
	_attack_time_left = 0.0
	if _attacking:
		_attacking = false
		attack_finished.emit()


func _update_melee(delta: float) -> void:
	var facing := 1.0 if animated_sprite.flip_h else -1.0
	var turned := signf(_melee_hit_box.position.x) != facing
	_melee_hit_box.position = Vector2(facing * attack_range * 0.5, -8.0)
	if Input.is_action_just_pressed("attack"):
		fire1.execute(self)
	if not _attacking:
		return
	if turned:
		return
	_melee_hit_box.check_hit(attack_damage)
	if _dead or not is_physics_processing():
		finish_attack()
		return
	if not attack_uses_animation:
		_attack_time_left = maxf(_attack_time_left - delta, 0.0)
		if _attack_time_left == 0.0:
			finish_attack()

func _update_floor_state() -> void:
	var on_floor := is_on_floor()
	if on_floor and not was_on_floor:
		VFXManager.play_particle("landing_dust", global_position, Vector2.ZERO)
		landed.emit(_fall_speed)
	_fall_speed = 0.0 if on_floor else velocity.y
	was_on_floor = on_floor

extends CharacterBody2D

signal jumped
signal wall_jumped
signal landed(fall_speed: float)

signal attack_started
signal attack_finished
signal bounced #off something hit with a down slash

signal dash_started
signal dash_ended
signal dash_available_changed(available: bool)

const ATTACK_COMMAND := preload("res://scripts/commands/attack_command.gd")
const SLASH_SCENE := preload("res://scenes/components/vfx/small_slash.tscn")

const SPEED = 120.0
const JUMP_VELOCITY = -260.0
#letting go of jump early slows the rise to this, so a tap is a hop and a hold is a full jump
const JUMP_CUT_VELOCITY = -100.0
const FALL_GRAVITY_SCALE = 1.25 #falling is faster than rising, so jumps don't feel floaty
const MAX_FALL_SPEED = 300.0
const COYOTE_TIME = 0.1 #can still jump this long after leaving a ledge or wall
const JUMP_BUFFER_TIME = 0.12 #jumping this early before landing still counts
const POGO_VELOCITY = -240.0 #bounce from hitting an enemy with a down slash
const RECOIL_SPEED = 80.0 #pushed back by hitting an enemy with a side slash
const RECOIL_TIME = 0.06
const KNOCKBACK_SPEED = 160.0 #how hard an enemy hit pushes the deer away
const KNOCKBACK_UP = -120.0 #small hop so the hit is easy to see
const KNOCKBACK_TIME = 0.2 #seconds you can't steer after a hit (shorter than the 0.5 s i-frames)
const SPRITE_Y = -8.0
const AFTERIMAGE_INTERVAL = 0.03
const TIME_BEFORE_SLIDING = 0.25
const WALL_SLIDE_ACCELERATION = 40.0
const WALL_SLIDE_MAX_SPEED = 220.0
const WALL_JUMP_PUSH_X = 160.0
const WALL_JUMP_VELOCITY_Y = -240.0
const WALL_JUMP_LOCKOUT = 0.12
const ATTACK_HIT_START_FRAME := 1
const ATTACK_HIT_END_FRAME := 4
const ATTACK_ORIGIN  := Vector2(0,-8) #add fixed aim origin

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
@export_range(1.0, 100.0) var attack_distance: float = 12.0
@export var attack_uses_animation: bool = false
@export_group("")

var _attack_time_left := 0.0
var _attack_cooldown_left := 0.0
var fire1 := ATTACK_COMMAND.new()
var _attacking := false
var _attack_direction := Vector2.RIGHT # for mouse aimed attack

@onready var _melee_hit_box := %MeleeHitBox

var _is_dashing := false
var _dash_timer := 0.0
var _dash_cooldown_timer := 0.0 #stops player from dashing forever
var _dash_direction := 1.0
var _can_air_dash := true #we have a one-air-dash limit

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
@onready var animated_sprite := $AnimatedSprite2D

@onready var _pickup_prompt: TutorialPrompt = $PickupPrompt
var _pickup_message_timer: Tween

var _wall_jump_lockout := 0.0
var _wall_cling_time := 0.0
var _coyote_left := 0.0
var _wall_coyote_left := 0.0
var _jump_buffer_left := 0.0
var _last_wall_normal := Vector2.ZERO
var _can_cut_jump := false
var _recoil_left := 0.0
var _recoil_direction := 0.0
var _knockback_left := 0.0 #time left being pushed after a hit
var _knockback_direction := 0.0 #-1 = pushed left, 1 = pushed right
var _hit_stun_left := 0.0 #time left with no steering/dashing after a hit (a wall jump can't end this early)
var _afterimage_left := 0.0
var _fall_speed := 0.0 #speed going into this frame's move; landing zeroes velocity.y


func _physics_process(delta: float) -> void:
	if _dead:
		return #a dead deer stays still even if a cutscene turns physics back on
	_attack_cooldown_left = maxf(_attack_cooldown_left - delta, 0.0)
	_update_jump_timers(delta)
	_update_sprite_scale(delta)
	if is_on_floor() and not _can_air_dash:
		_can_air_dash = true
		dash_available_changed.emit(true)

	if _dash_cooldown_timer > 0.0:
		_dash_cooldown_timer -= delta #reduce timer

	#no dashing right after a hit, so a hit can't be dashed out of
	if Input.is_action_just_pressed("dash") and _dash_cooldown_timer <= 0.0 and _hit_stun_left <= 0.0 and (is_on_floor() or _can_air_dash):
		_start_dash()

	if _is_dashing:
		if not (_attacking and attack_uses_animation):
			animated_sprite.play("jump")
		_update_dash(delta)
		_fall_speed = velocity.y
		move_and_slide() #move player using dash velocity
		_update_floor_state()
		_update_melee(delta)
		return

	var on_wall := is_on_wall_only()
	var clinging := on_wall and velocity.y >= 0.0

	# Gravity only applies when not clinging; clinging takes over the Y velocity.
	if not is_on_floor() and not clinging:
		var gravity_scale := FALL_GRAVITY_SCALE if velocity.y > 0.0 else 1.0
		velocity += get_gravity() * gravity_scale * delta
		velocity.y = minf(velocity.y, MAX_FALL_SPEED)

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
	if _jump_buffer_left > 0.0:
		if _coyote_left > 0.0:
			_begin_jump(JUMP_VELOCITY)
			jumped.emit()
		elif _wall_coyote_left > 0.0:
			velocity.x = _last_wall_normal.x * WALL_JUMP_PUSH_X
			_begin_jump(WALL_JUMP_VELOCITY_Y)
			_wall_jump_lockout = WALL_JUMP_LOCKOUT
			_knockback_left = 0.0 #wall jump replaces the knockback push (steering stays locked by _hit_stun_left)
			VFXManager.play_particle("wall_dust", global_position, Vector2.ZERO)
			wall_jumped.emit()

	# Released early: cut the jump short.
	if velocity.y >= 0.0:
		_can_cut_jump = false
	elif _can_cut_jump and not Input.is_action_pressed("jump"):
		velocity.y = maxf(velocity.y, JUMP_CUT_VELOCITY)
		_can_cut_jump = false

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
		if clinging and velocity.y >= 0.0:
			animated_sprite.play("cling")
			animated_sprite.flip_h = get_wall_normal().x < 0.0
		elif is_on_floor():
			if direction == 0:
				animated_sprite.play("idle")
			else:
				animated_sprite.play("walk")
		else:
			animated_sprite.play("jump")

	# During the lockout, preserve the wall-jump push instead of taking input.
	if _hit_stun_left > 0.0: #just got hit: can't steer, and attack recoil can't move us
		_hit_stun_left -= delta
		_recoil_left = 0.0
		if _knockback_left > 0.0: #still being pushed away from the enemy
			_knockback_left -= delta
			velocity.x = _knockback_direction * KNOCKBACK_SPEED
		#otherwise we wall-jumped out of the hit, so keep that wall-jump push
	elif _recoil_left > 0.0:
		_recoil_left -= delta
		velocity.x = _recoil_direction * RECOIL_SPEED
	elif _wall_jump_lockout <= 0.0:
		if direction:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)

	_fall_speed = velocity.y
	move_and_slide()
	_update_floor_state()
	_update_melee(delta)

func _update_jump_timers(delta: float) -> void:
	_coyote_left = COYOTE_TIME if is_on_floor() else maxf(_coyote_left - delta, 0.0)
	_wall_coyote_left = maxf(_wall_coyote_left - delta, 0.0)
	if is_on_wall_only():
		_wall_coyote_left = COYOTE_TIME
		_last_wall_normal = get_wall_normal()
	_jump_buffer_left = maxf(_jump_buffer_left - delta, 0.0)
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_left = JUMP_BUFFER_TIME

func _begin_jump(jump_velocity: float) -> void:
	velocity.y = jump_velocity
	_jump_buffer_left = 0.0
	_coyote_left = 0.0
	_wall_coyote_left = 0.0
	_recoil_left = 0.0
	_can_cut_jump = true
	_squash(Vector2(0.75, 1.25))

#stretches the deer, then _update_sprite_scale eases it back to normal
func _squash(sprite_scale: Vector2) -> void:
	animated_sprite.scale = sprite_scale

func _update_sprite_scale(delta: float) -> void:
	animated_sprite.scale = animated_sprite.scale.lerp(Vector2.ONE, minf(12.0 * delta, 1.0))
	animated_sprite.position.y = SPRITE_Y * animated_sprite.scale.y #keeps the feet on the ground

func _shake_camera(strength: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera != null and camera.has_method("shake"):
		camera.call("shake", strength)

#leaves a fading copy of the deer behind during a dash
func _update_afterimages(delta: float) -> void:
	_afterimage_left -= delta
	if _afterimage_left > 0.0:
		return
	_afterimage_left = AFTERIMAGE_INTERVAL
	var ghost := Sprite2D.new()
	ghost.texture = animated_sprite.sprite_frames.get_frame_texture(animated_sprite.animation, animated_sprite.frame)
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ghost.flip_h = animated_sprite.flip_h
	ghost.modulate = Color(0.6, 0.85, 1.0, 0.6)
	ghost.z_index = -1
	ghost.top_level = true #stays where it was left instead of following the deer
	add_child(ghost)
	ghost.global_transform = animated_sprite.global_transform
	var fade := ghost.create_tween()
	fade.tween_property(ghost, "modulate:a", 0.0, 0.25)
	fade.tween_callback(ghost.queue_free)

func _start_dash() -> void:
	_is_dashing = true
	_can_cut_jump = false
	_recoil_left = 0.0
	_afterimage_left = 0.0
	_squash(Vector2(1.3, 0.7))
	_dash_timer = dash_time
	_dash_cooldown_timer = dash_cooldown
	
	if not is_on_floor():
		_can_air_dash = false
		dash_available_changed.emit(false)

	var direction := Input.get_axis("move_left", "move_right")
	if is_on_wall_only(): #dash off the wall instead of into it
		direction = get_wall_normal().x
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
## When true, take_damage() is ignored. Set by the debug menu (F2).
var god_mode: bool = false
var _invincible: bool = false
var _dead: bool = false
#false in the tutorial: hits still flash and knock back, but no heart is lost
var loses_health: bool = true

#health carries accross levels
#start with full health after dying
static var _carried_health: int = 0

func _ready() -> void:
	_melee_hit_box.configure(attack_range, attack_height)
	%PlayerSounds.track(self)
	%LowHealthGlow.track(%PlayerSounds)
	%PlayerSounds.track_gun(%Gun)
	%Gun.hold(self)
	died.connect(%Gun.put_away)
	if _carried_health > 0:
		health = mini(_carried_health, max_health) #keep the HP from the last level
	else:
		health = max_health #new game or just died so start full
	health_changed.emit(health, max_health)#show HP when level starts
	
	animated_sprite.frame_changed.connect(_on_sprite_frame_changed)
	animated_sprite.animation_finished.connect(_on_sprite_animation_finished)

#title screen calls so old HP isn't carried in from old game
static func reset_carried_health() -> void:
	_carried_health = 0

#runs when the player leaves the scene (level change, restart, main menu)
func _exit_tree() -> void:
	_carried_health = health #remember HP for the next level

#false while dead, briefly invincible after a hit, or in debug god mode
func can_take_damage() -> bool:
	return not _dead and not _invincible and not god_mode

#called by enemies
func take_damage(amount: int) -> void:
	if not can_take_damage():
		return

	if loses_health:
		health = maxi(health - amount, 0)
		health_changed.emit(health, max_health)
	_shake_camera(5.0)
	VFXManager.hit_stop(0.1)

	if health == 0:
		_die()
		return

	_invincible = true
	animated_sprite.modulate = Color.RED #tints the deer red
	await get_tree().create_timer(invincible_time).timeout #creates timer for invincible_time
	animated_sprite.modulate = Color.WHITE #undo tint
	_invincible = false

#called by enemies after their hit lands, pushes the deer away from the enemy
func knockback_from(source_position: Vector2) -> void:
	if _dead:
		return
	_knockback_direction = signf(global_position.x - source_position.x) #away from the enemy
	if _knockback_direction == 0.0: #enemy exactly on top of us, push backwards
		_knockback_direction = -1.0 if animated_sprite.flip_h else 1.0
	_knockback_left = KNOCKBACK_TIME
	_hit_stun_left = KNOCKBACK_TIME
	velocity.y = KNOCKBACK_UP
	if _is_dashing: #a hit stops the dash
		_is_dashing = false
		dash_ended.emit()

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
	_update_afterimages(delta)
	velocity.x = _dash_direction * dash_speed
	velocity.y = 0.0
	_dash_timer -= delta
	if _dash_timer <= 0.0:
		_is_dashing = false
		dash_ended.emit()

## Stops a dash in progress. Used when a cutscene takes control of the deer,
## so a paused dash cannot resume once physics is turned back on.
func cancel_dash() -> void:
	if not _is_dashing:
		return
	_is_dashing = false
	_dash_timer = 0.0
	dash_ended.emit()


#TODO: add attack animation

func attack() -> void:
	if _dead or not is_physics_processing() or _attacking or _attack_cooldown_left > 0.0:
		return
	_attacking = true
	_attack_time_left = attack_active_duration
	_attack_cooldown_left = attack_cooldown
	_melee_hit_box.reset_swing()
	if attack_uses_animation:
		animated_sprite.play("attack")
	else:
		begin_attack_window()

	#make slash effect child of melee hit box
	var slash := SLASH_SCENE.instantiate()
	_melee_hit_box.add_child(slash)
	slash.position = Vector2.ZERO
	slash.rotation = 0.0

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


#updated for mouse aim attacks
func _attack_offset() -> Vector2:
	return ATTACK_ORIGIN + (_attack_direction * attack_distance)


func _on_melee_hit() -> void:
	VFXManager.hit_stop(0.05)
	_shake_camera(2.0)
	if not is_on_floor() and _attack_direction.y > 0.7: #update for mouse aimed attack to be direction of cone downward
		#bounce off the enemy, and get the air dash back
		if _is_dashing:
			_is_dashing = false
			dash_ended.emit()
		velocity.y = POGO_VELOCITY
		bounced.emit()
		_can_cut_jump = false
		_squash(Vector2(0.75, 1.25))
		if not _can_air_dash:
			_can_air_dash = true
			dash_available_changed.emit(true)
	elif absf(_attack_direction.x) > 0.7 and not _is_dashing:
		_recoil_direction = -signf(_attack_direction.x)
		_recoil_left = RECOIL_TIME


func _update_melee(delta: float) -> void:
	_update_attack_aim()

	_melee_hit_box.position = _attack_offset()
	_melee_hit_box.rotation = _attack_direction.angle()

	if Input.is_action_just_pressed("attack"):
		fire1.execute(self)
	if not _attacking:
		return
	if _melee_hit_box.check_hit(attack_damage):
		_on_melee_hit()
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
		if _fall_speed > 100.0:
			_squash(Vector2(1.3, 0.7))
	was_on_floor = on_floor

func _on_sprite_frame_changed() -> void:
	if not _attacking or animated_sprite.animation != &"attack":
		return
	if animated_sprite.frame == ATTACK_HIT_START_FRAME:
		begin_attack_window()
	elif animated_sprite.frame == ATTACK_HIT_END_FRAME:
		end_attack_window()

func _on_sprite_animation_finished() -> void:
	if animated_sprite.animation == &"attack":
		finish_attack()

func _update_attack_aim() -> void:
	var mouse_local := to_local(_attack_mouse_position())
	var toward_mouse := mouse_local - ATTACK_ORIGIN

	if toward_mouse.length_squared() > 1.0:
		_attack_direction = toward_mouse.normalized()


# Kept separate so headless tests can supply a cursor without an OS window.
func _attack_mouse_position() -> Vector2:
	return get_global_mouse_position()

# show ammo full or health full msg to player
func show_pickup_message(message: String) -> void:
	if _pickup_message_timer:
		_pickup_message_timer.kill()

	_pickup_prompt.show_text(message)
	_pickup_message_timer = create_tween()
	_pickup_message_timer.tween_interval(1.5)
	_pickup_message_timer.tween_callback(_pickup_prompt.hide_text)


func is_ammo_full() -> bool:
	return %Gun.visible and %Gun.get_ammo() >= %Gun.max_ammo

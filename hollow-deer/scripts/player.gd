extends CharacterBody2D

const SPEED = 100.0
const JUMP_VELOCITY = -200.0

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
@onready var animated_sprite = $AnimatedSprite2D

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("move_left", "move_right")
	
	# Flip the sprite
	if direction > 0:
		animated_sprite.flip_h = true
	elif direction < 0:
		animated_sprite.flip_h = false
	
	# play animations
	if is_on_floor():
		if direction == 0:
			animated_sprite.play("idle")
		else:
			animated_sprite.play("walk")
	else:
		animated_sprite.play("jump")
	
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

signal health_changed(current: int, maximum: int)
signal died

@export var max_health: int = 5
@export var invincible_time: float = 0.5 #seconds player cant be hurt after a hit

var health: int = 5
var _invincible: bool = false
var _dead: bool = false


func _ready() -> void:
	health = max_health
	health_changed.emit(health, max_health)#show HP when level starts

#called by enemies
func take_damage(amount: int) -> void:
	if _dead or _invincible:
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


func _die() -> void:
	_dead = true
	velocity = Vector2.ZERO
	set_physics_process(false)#stop moving
	died.emit()

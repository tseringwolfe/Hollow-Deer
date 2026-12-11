class_name Gun
extends Node2D
## The player's Glock. Hidden and unusable until unlock(). Aims at the mouse and
## fires on "shoot" (right-click) until it runs out of ammo. Enemies drop more.
## Once found it is kept between levels and restarts, refilled each time a
## level loads, until a new game starts.

signal fired
## Tried to fire with no ammo left.
signal clicked_empty
signal ammo_changed(current: int, maximum: int)

const BULLET_SCENE := preload("res://scenes/components/bullet.tscn")
const LAST_SHOOT_FRAME := 8
const SHOOT_ANIM_TIME := 0.2
## The ammo count turns red at this many bullets or fewer.
const LOW_AMMO := 3
const LOW_AMMO_COLOR := Color(1.0, 0.35, 0.35)

## Whether the player has found the gun. Static, because each level has its own
## copy of the player.
static var is_owned: bool = false

@export var max_ammo: int = 12
@export var damage: int = 1
@export var cooldown: float = 0.35

var _ammo: int = 0
var _cooldown_left: float = 0.0
var _holder: Node2D = null
var _anim: Tween

@onready var _sprite: Sprite2D = %Sprite2D
@onready var _ammo_ui: CanvasLayer = %AmmoUI
@onready var _ammo_label: Label = %AmmoLabel
@onready var _gun_prompt: TutorialPrompt = $GunPrompt

func _ready() -> void:
	ammo_changed.connect(_on_ammo_changed)
	put_away()


func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	# The holder stops processing during cutscenes and when dead.
	if not visible or _holder == null or not _holder.is_physics_processing():
		return
	aim_at(get_global_mouse_position())
	if Input.is_action_just_pressed("shoot"):
		shoot()


## The player calls this once ready. Takes the gun out if it was already found.
func hold(holder: Node2D) -> void:
	_holder = holder
	if is_owned:
		unlock()


func unlock() -> void:
	var first_pickup := not is_owned
	is_owned = true
	show()
	_ammo_ui.show()
	_set_ammo(max_ammo)
	
	if first_pickup:
		_gun_prompt.show_text("Aim with mouse and right click to shoot")
		fired.connect(_gun_prompt.complete, CONNECT_ONE_SHOT)


func put_away() -> void:
	hide()
	_ammo_ui.hide()
	_gun_prompt.hide_text()


## Forgets the gun, for starting a new game.
static func forget() -> void:
	is_owned = false


## Returns false if there is no gun or no room for more.
func add_ammo(amount: int) -> bool:
	if not visible or _ammo >= max_ammo:
		return false
	_set_ammo(mini(_ammo + amount, max_ammo))
	return true


func get_ammo() -> int:
	return _ammo


func aim_at(point: Vector2) -> void:
	rotation = (point - global_position).angle()
	# Flipped when aiming left, so it isn't upside down.
	scale.y = -1.0 if absf(rotation) > PI / 2.0 else 1.0


func shoot() -> void:
	if not visible or _cooldown_left > 0.0:
		return
	_cooldown_left = cooldown
	if _ammo <= 0:
		clicked_empty.emit()
		return
	_set_ammo(_ammo - 1)
	var bullet: Bullet = BULLET_SCENE.instantiate()
	var scene := get_tree().current_scene
	(scene if scene != null else get_tree().root as Node).add_child(bullet)
	# From the grip, not the muzzle, which can poke through a wall.
	bullet.launch(global_position, Vector2.from_angle(rotation), damage)
	if _anim:
		_anim.kill()
	_sprite.frame = 0
	_anim = create_tween()
	_anim.tween_property(_sprite, "frame", LAST_SHOOT_FRAME, SHOOT_ANIM_TIME)
	fired.emit()


func _on_ammo_changed(current: int, _maximum: int) -> void:
	_ammo_label.text = str(current)
	_ammo_label.modulate = LOW_AMMO_COLOR if current <= LOW_AMMO else Color.WHITE


func _set_ammo(amount: int) -> void:
	_ammo = amount
	ammo_changed.emit(_ammo, max_ammo)

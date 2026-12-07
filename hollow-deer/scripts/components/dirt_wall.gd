@tool
class_name DirtWall
extends StaticBody2D
## Encounter barrier that rises out of the floor when a fight starts and sinks
## back down when it ends. Drawn from the cave tileset so it matches the level.
## EncounterTrigger calls set_raised(); `raised` is what tests should check.
## The node sits at the wall's centre, same as the old ColorRect barriers.

const TEXTURE := preload("res://assets/PixelFantasy_Caves_1.0/mainlev_build.png")
## Pointed rock piece for the top of the wall (16 wide).
const CAP_REGION := Rect2(144, 634, 16, 38)
## Plain dirt tiles for the body, cycled so the wall doesn't look repeated.
const FILL_TILES: Array[Vector2i] = [
	Vector2i(17, 47), Vector2i(15, 49), Vector2i(19, 47), Vector2i(18, 48), Vector2i(14, 48)]
const TILE := 16.0

@export var size: Vector2 = Vector2(16.0, 64.0):
	set(value):
		size = value
		_update_shape()
		queue_redraw()
## Seconds to rise or sink.
@export var move_time: float = 0.6

var raised: bool = false

## 0 = fully underground, 1 = fully up.
var _amount: float = 1.0:
	set(value):
		_amount = value
		queue_redraw()
var _tween: Tween

@onready var _shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	_shape.shape = RectangleShape2D.new()  # own shape per wall, sizes differ
	_update_shape()
	if Engine.is_editor_hint():
		return
	# Apply whatever set_raised() asked for before the wall entered the tree.
	_amount = 1.0 if raised else 0.0
	visible = raised
	_shape.disabled = not raised


## Raise (close) or lower (open) the wall.
func set_raised(value: bool) -> void:
	if value == raised and not Engine.is_editor_hint():
		return
	raised = value
	if _tween != null:
		_tween.kill()
	if not is_inside_tree():
		_amount = 1.0 if value else 0.0
		visible = value
		if _shape != null:  # before _ready(), _ready() applies `raised` instead
			_shape.disabled = not value
		return
	# Solid as soon as it starts rising, passable as soon as it starts sinking.
	_shape.set_deferred("disabled", not value)
	visible = true
	_dust()
	_tween = create_tween()
	_tween.tween_property(self, "_amount", 1.0 if value else 0.0, move_time) \
			.set_trans(Tween.TRANS_BACK if value else Tween.TRANS_QUAD) \
			.set_ease(Tween.EASE_OUT if value else Tween.EASE_IN)
	if not value:
		_tween.tween_callback(hide)


func _draw() -> void:
	# Only the part above the floor shows: the top `shown` pixels of the wall,
	# drawn so their bottom sits on the floor line (y = size.y / 2).
	var shown := size.y * clampf(_amount, 0.0, 1.0)
	if shown <= 0.0:
		return
	var floor_y := size.y * 0.5
	var top := floor_y - shown
	var left := -size.x * 0.5
	var cap_h := minf(CAP_REGION.size.y, shown)
	for col: int in ceili(size.x / TILE):
		var x := left + col * TILE
		var w := minf(TILE, size.x - col * TILE)
		draw_texture_rect_region(TEXTURE, Rect2(x, top, w, cap_h),
				Rect2(CAP_REGION.position, Vector2(w, cap_h)))
		var y := CAP_REGION.size.y
		var row := 0
		while y < shown:
			var h := minf(TILE, shown - y)
			var t: Vector2i = FILL_TILES[(row + col) % FILL_TILES.size()]
			draw_texture_rect_region(TEXTURE, Rect2(x, top + y, w, h),
					Rect2(Vector2(t) * TILE, Vector2(w, h)))
			y += TILE
			row += 1


func _dust() -> void:
	if Engine.is_editor_hint() or not has_node("/root/VFXManager"):
		return
	var vfx := get_node("/root/VFXManager")
	vfx.play_particle("landing_dust", global_position + Vector2(0, size.y * 0.5))


func _update_shape() -> void:
	if _shape != null and _shape.shape is RectangleShape2D:
		(_shape.shape as RectangleShape2D).size = size

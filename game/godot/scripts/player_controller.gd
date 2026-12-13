extends CharacterBody2D
class_name PlayerController

signal noise_emitted(world_position: Vector2, radius: float)

const WALK_SPEED := 104.0
const SPRINT_SPEED := 154.0
const CROUCH_SPEED := 54.0
const FOOTSTEP_INTERVAL := {"walk": 0.58, "sprint": 0.34, "crouch": 0.90}
const NOISE_RADIUS := {"walk": 88.0, "sprint": 165.0, "crouch": 38.0}
const PALETTE := {
	"light": Color("#D8E2DC"),
	"mid": Color("#9DB4C0"),
	"shadow": Color("#5C6B73"),
	"deep": Color("#253237")
}

var movement_mode := "walk"
var is_crouching := false
var is_sprinting := false
var _footstep_clock := 0.0
var _facing := Vector2.DOWN
var _animation_clock := 0.0
var _moving := false

func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	is_crouching = Input.is_action_pressed("crouch")
	is_sprinting = Input.is_action_pressed("sprint") and not is_crouching
	movement_mode = "sprint" if is_sprinting else ("crouch" if is_crouching else "walk")
	var speed := WALK_SPEED
	if movement_mode == "sprint":
		speed = SPRINT_SPEED
	elif movement_mode == "crouch":
		speed = CROUCH_SPEED
	velocity = input_vector * speed
	_moving = input_vector.length_squared() > 0.01
	if _moving:
		_facing = input_vector.normalized()
		_animation_clock += delta * (13.0 if movement_mode == "sprint" else 8.0 if movement_mode == "walk" else 4.0)
	else:
		_animation_clock = fposmod(_animation_clock, TAU)
	move_and_slide()
	_update_footsteps(delta, _moving)
	queue_redraw()

func _update_footsteps(delta: float, moving: bool) -> void:
	if not moving:
		_footstep_clock = 0.0
		return
	_footstep_clock += delta
	if _footstep_clock >= float(FOOTSTEP_INTERVAL[movement_mode]):
		_footstep_clock = 0.0
		noise_emitted.emit(global_position, float(NOISE_RADIUS[movement_mode]))

func _draw() -> void:
	var step := sin(_animation_clock) * (2.0 if _moving else 0.0)
	var lean := 1.0 if _facing.x > 0.35 else -1.0 if _facing.x < -0.35 else 0.0
	# Contact shadow and feet.
	draw_set_transform(Vector2(0, 9), 0.0, Vector2(1.0, 0.48))
	draw_circle(Vector2.ZERO, 8.0, Color("#182326", 0.82))
	draw_set_transform(Vector2.ZERO)
	draw_set_transform(Vector2(0, 3 if is_crouching else 0), 0.0, Vector2(1.0, 0.78 if is_crouching else 1.0))
	draw_rect(Rect2(-4 + step, -4, 3, 5), PALETTE.deep)
	draw_rect(Rect2(1 - step, -4, 3, 5), PALETTE.deep)
	# Dark trousers and a tired, slightly hunched shirt silhouette.
	draw_rect(Rect2(-5, -12, 10, 10), PALETTE.deep)
	draw_rect(Rect2(-5 + lean, -17, 10, 9), PALETTE.light)
	draw_rect(Rect2(-6 + lean, -16, 2, 7), PALETTE.shadow)
	draw_rect(Rect2(4 + lean, -16, 2, 7), PALETTE.shadow)
	# Narrow tie, collar and head; facial detail is intentionally minimal at 32x48 scale.
	draw_rect(Rect2(-1, -16, 2, 7), PALETTE.deep)
	draw_rect(Rect2(-3, -20, 6, 5), PALETTE.mid)
	draw_rect(Rect2(-3, -25, 6, 6), PALETTE.shadow)
	draw_rect(Rect2(-2, -24, 4, 2), PALETTE.light)
	# Hair and side profile vary with facing.
	if _facing.y < -0.45:
		draw_rect(Rect2(-4, -27, 8, 3), PALETTE.deep)
	elif _facing.x > 0.35:
		draw_rect(Rect2(-2, -27, 6, 3), PALETTE.deep)
	elif _facing.x < -0.35:
		draw_rect(Rect2(-4, -27, 6, 3), PALETTE.deep)
	else:
		draw_rect(Rect2(-4, -26, 8, 2), PALETTE.deep)
	draw_set_transform(Vector2.ZERO)

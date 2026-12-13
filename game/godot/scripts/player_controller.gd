extends CharacterBody2D
class_name PlayerController

signal noise_emitted(world_position: Vector2, radius: float)

const WALK_SPEED := 104.0
const SPRINT_SPEED := 154.0
const CROUCH_SPEED := 54.0
const FOOTSTEP_INTERVAL := {"walk": 0.58, "sprint": 0.34, "crouch": 0.90}
const NOISE_RADIUS := {"walk": 88.0, "sprint": 165.0, "crouch": 38.0}

var movement_mode := "walk"
var _footstep_clock := 0.0
var _facing := Vector2.DOWN

func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	movement_mode = "sprint" if Input.is_action_pressed("sprint") else ("crouch" if Input.is_action_pressed("crouch") else "walk")
	var speed := WALK_SPEED
	if movement_mode == "sprint":
		speed = SPRINT_SPEED
	elif movement_mode == "crouch":
		speed = CROUCH_SPEED
	velocity = input_vector * speed
	if input_vector.length_squared() > 0.01:
		_facing = input_vector.normalized()
	move_and_slide()
	_update_footsteps(delta, input_vector.length_squared() > 0.01)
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
	draw_set_transform(Vector2(0, 8), 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2.ZERO, 7.0, Color("#253237"))
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(-4, -13, 8, 17), Color("#D8E2DC"))
	draw_rect(Rect2(-3, -20, 6, 7), Color("#9DB4C0"))

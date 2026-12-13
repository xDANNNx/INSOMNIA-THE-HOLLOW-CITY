extends CharacterBody2D
class_name GuardAI

enum State { PATROL, INVESTIGATE, SEARCH, RETURN }
const PATROL_LEFT := 285.0
const PATROL_RIGHT := 490.0
const HOME := Vector2(325, 126)

@export var patrol_speed := 35.0
@export var investigate_speed := 58.0
@export var return_speed := 48.0
@export var view_distance := 178.0
@export var view_half_angle := 0.62

var state: State = State.PATROL
var facing := 1.0
var target_position := Vector2.ZERO
var search_time := 0.0
var suspicion := 0.0
var alert_count := 0
var player: PlayerController
var _patrol_wait := 0.0

func _ready() -> void:
	add_to_group("guards")

func set_player(target: PlayerController) -> void:
	player = target

func hear_noise(source_position: Vector2, radius: float) -> void:
	if state != State.PATROL or global_position.distance_to(source_position) > radius:
		return
	if not _has_line_of_sight(source_position):
		return
	state = State.INVESTIGATE
	target_position = source_position
	search_time = 4.5

func _physics_process(delta: float) -> void:
	if player == null:
		return
	_update_state(delta)
	_update_vision(delta)
	queue_redraw()

func _update_state(delta: float) -> void:
	match state:
		State.PATROL:
			velocity = Vector2(facing * patrol_speed, 0)
			move_and_slide()
			if global_position.x >= PATROL_RIGHT:
				global_position.x = PATROL_RIGHT
				facing = -1.0
			elif global_position.x <= PATROL_LEFT:
				global_position.x = PATROL_LEFT
				facing = 1.0
		State.INVESTIGATE:
			_move_toward(target_position, investigate_speed)
			if global_position.distance_to(target_position) < 6.0:
				state = State.SEARCH
				search_time = 2.8
		State.SEARCH:
			velocity = Vector2.ZERO
			search_time -= delta
			facing = signf(sin(Time.get_ticks_msec() / 260.0))
			if search_time <= 0.0:
				state = State.RETURN
				target_position = HOME
		State.RETURN:
			_move_toward(HOME, return_speed)
			if global_position.distance_to(HOME) < 5.0:
				global_position = HOME
				state = State.PATROL
				facing = 1.0

func _move_toward(point: Vector2, speed: float) -> void:
	var direction := global_position.direction_to(point)
	facing = 1.0 if direction.x >= 0.0 else -1.0
	velocity = direction * speed
	move_and_slide()

func _update_vision(delta: float) -> void:
	var offset := player.global_position - global_position
	var distance := offset.length()
	var facing_vector := Vector2(facing, 0)
	var in_cone := distance <= view_distance and absf(facing_vector.angle_to(offset)) <= view_half_angle
	var detected := in_cone and _has_line_of_sight(player.global_position) and not player.is_in_group("hidden")
	if detected:
		suspicion = minf(100.0, suspicion + delta * 28.0)
	else:
		suspicion = maxf(0.0, suspicion - delta * 13.0)
	if suspicion >= 100.0:
		alert_count += 1
		GameState.set_value("Alerts", int(GameState.values["Alerts"]) + 1)
		suspicion = 55.0
		player.global_position = Vector2(74, 292)

func _has_line_of_sight(point: Vector2) -> bool:
	var query := PhysicsRayQueryParameters2D.create(global_position, point)
	query.exclude = [get_rid()]
	if player != null:
		query.exclude.append(player.get_rid())
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func _draw() -> void:
	draw_rect(Rect2(-6, -4, 12, 9), Color("#253237"))
	draw_rect(Rect2(-5, -17, 10, 13), Color("#9DB4C0"))
	draw_rect(Rect2(-3, -23, 6, 6), Color("#D8E2DC"))

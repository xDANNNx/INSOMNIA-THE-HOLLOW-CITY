extends CharacterBody2D
class_name GuardAI

signal suspicion_changed(value: float)
signal alert_triggered(alert_total: int)
signal state_changed(next_state: int)

enum State { PATROL, INVESTIGATE, SEARCH, RETURN }
const PATROL_LEFT := 285.0
const PATROL_RIGHT := 490.0
const HOME := Vector2(325, 126)

@export var patrol_speed := 35.0
@export var investigate_speed := 58.0
@export var return_speed := 48.0
@export var view_distance := 178.0
@export var view_half_angle := 0.62
@export var crouch_detection_multiplier := 0.58
@export var sprint_detection_multiplier := 1.22

var state: State = State.PATROL
var facing := 1.0
var target_position := Vector2.ZERO
var search_time := 0.0
var suspicion := 0.0
var alert_count := 0
var player: PlayerController
var _alerted_this_encounter := false
var _last_known_player_position := Vector2.ZERO

func _ready() -> void:
	add_to_group("guards")

func set_player(target: PlayerController) -> void:
	player = target

func hear_noise(source_position: Vector2, radius: float) -> void:
	if state == State.SEARCH or state == State.INVESTIGATE:
		return
	var effective_radius := radius
	if player != null and player.is_crouching:
		effective_radius *= 0.65
	if global_position.distance_to(source_position) > effective_radius:
		return
	if not _has_line_of_sight(source_position):
		return
	_set_state(State.INVESTIGATE)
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
				_set_state(State.SEARCH)
				search_time = 2.8
		State.SEARCH:
			velocity = Vector2.ZERO
			search_time -= delta
			facing = signf(sin(Time.get_ticks_msec() / 260.0))
			if search_time <= 0.0:
				_set_state(State.RETURN)
				target_position = HOME
		State.RETURN:
			_move_toward(HOME, return_speed)
			if global_position.distance_to(HOME) < 5.0:
				global_position = HOME
				_set_state(State.PATROL)
				facing = 1.0

func _move_toward(point: Vector2, speed: float) -> void:
	var direction := global_position.direction_to(point)
	if absf(direction.x) > 0.05:
		facing = 1.0 if direction.x >= 0.0 else -1.0
	velocity = direction * speed
	move_and_slide()

func _update_vision(delta: float) -> void:
	var offset := player.global_position - global_position
	var distance := offset.length()
	var facing_vector := Vector2(facing, 0)
	var in_cone := distance <= view_distance and absf(facing_vector.angle_to(offset)) <= view_half_angle
	var detected := in_cone and _has_line_of_sight(player.global_position) and not player.is_in_group("hidden")
	var gain_rate := 28.0
	# Darkness lowers suspicion growth but never makes a visible player undetectable.
	gain_rate *= lerpf(0.42, 1.0, _get_player_light_exposure())
	if player.is_crouching:
		gain_rate *= crouch_detection_multiplier
	elif player.is_sprinting:
		gain_rate *= sprint_detection_multiplier
	if detected:
		_last_known_player_position = player.global_position
		suspicion = minf(100.0, suspicion + delta * gain_rate)
	else:
		suspicion = maxf(0.0, suspicion - delta * 13.0)
		if suspicion <= 0.0:
			_alerted_this_encounter = false
	if suspicion >= 100.0 and not _alerted_this_encounter:
		_alerted_this_encounter = true
		alert_count += 1
		GameState.set_value("Alerts", int(GameState.values["Alerts"]) + 1)
		target_position = _last_known_player_position
		_set_state(State.SEARCH)
		search_time = 4.0
		suspicion = 68.0
		alert_triggered.emit(alert_count)
	suspicion_changed.emit(suspicion)


func respond_to_security_alert(source_position: Vector2) -> void:
	if state == State.SEARCH and global_position.distance_to(target_position) < 18.0:
		return
	target_position = source_position
	_last_known_player_position = source_position
	search_time = 5.5
	suspicion = maxf(suspicion, 72.0)
	_set_state(State.INVESTIGATE)

func _set_state(next_state: State) -> void:
	if state == next_state:
		return
	state = next_state
	state_changed.emit(state)

func get_state_label() -> String:
	match state:
		State.PATROL: return "PATROL"
		State.INVESTIGATE: return "INVESTIGATE"
		State.SEARCH: return "SEARCH"
		State.RETURN: return "RETURN"
	return "UNKNOWN"

func _has_line_of_sight(point: Vector2) -> bool:
	var query := PhysicsRayQueryParameters2D.create(global_position, point)
	query.exclude = [get_rid()]
	if player != null:
		query.exclude.append(player.get_rid())
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func _draw() -> void:
	var cone_color := Color("#D8B36A", 0.07) if state == State.PATROL else Color("#C97863", 0.10)
	var direction := 1.0 if facing >= 0.0 else -1.0
	var points := PackedVector2Array([Vector2.ZERO])
	for step in range(13):
		var angle := lerpf(-view_half_angle, view_half_angle, float(step) / 12.0)
		points.append(Vector2(cos(angle) * view_distance * direction, sin(angle) * view_distance))
	draw_colored_polygon(points, cone_color)
	draw_rect(Rect2(-6, -4, 12, 9), Color("#253237"))
	draw_rect(Rect2(-5, -17, 10, 13), Color("#9DB4C0"))
	draw_rect(Rect2(-3, -23, 6, 6), Color("#D8E2DC"))
	var indicator := Color("#C97863") if state == State.SEARCH else Color("#D8B36A") if state == State.INVESTIGATE else Color("#9DB4C0")
	draw_circle(Vector2(0, -29), 2.5, indicator)

func _get_player_light_exposure() -> float:
	var strongest_exposure := 0.0
	for source in get_tree().get_nodes_in_group("stealth_lights"):
		if source is StealthLight:
			strongest_exposure = maxf(strongest_exposure, source.get_exposure_at(player.global_position))
	return strongest_exposure

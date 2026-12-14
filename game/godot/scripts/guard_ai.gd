extends CharacterBody2D
class_name GuardAI

signal suspicion_changed(value: float)
signal alert_triggered(alert_total: int)
signal state_changed(next_state: int)

enum State { PATROL, INVESTIGATE, CHASE, SEARCH, RETURN }
@export var patrol_left := 285.0
@export var patrol_right := 490.0
@export var home_position := Vector2(325, 126)
const SEARCH_OFFSETS := [
	Vector2(0, 0),
	Vector2(-34, 0),
	Vector2(0, 28),
	Vector2(34, 0),
	Vector2(0, -28)
]

@export var patrol_speed := 35.0
@export var investigate_speed := 58.0
@export var chase_speed := 92.0
@export var return_speed := 48.0
@export var view_distance := 178.0
@export var view_half_angle := 0.62
@export var crouch_detection_multiplier := 0.58
@export var sprint_detection_multiplier := 1.22
@export_range(0.4, 3.0, 0.1) var lost_sight_grace := 1.15
@export_range(4.0, 14.0, 0.5) var search_duration := 8.0

var state: State = State.PATROL
var facing := 1.0
var target_position := Vector2.ZERO
var search_time := 0.0
var suspicion := 0.0
var alert_count := 0
var player: PlayerController
var behavior_memory: GuardBehaviorMemory
var _memory_retarget_cooldown := 0.0
var _alerted_this_encounter := false
var _last_known_player_position := Vector2.ZERO
var _lost_sight_timer := 0.0
var _search_points: Array[Vector2] = []
var _search_point_index := 0
var _noise_retarget_cooldown := 0.0
var _blocked_time := 0.0
var _avoidance_timer := 0.0
var _avoidance_direction := Vector2.ZERO
var _investigation_position := Vector2.ZERO
var _noise_priority := 0.0
var _noise_memory_timer := 0.0
var _investigation_radius := 36.0
var _search_center := Vector2.ZERO
var _search_evidence := 0.5
var _guard_report_cooldown := 0.0
var _guard_report_priority := 0.0
var _guard_report_memory := 0.0

var _cast_sprite: AnimatedSprite2D
var _look_direction := Vector2.RIGHT
var _patrol_blocked_time := 0.0
var _awareness: Node2D

func _ready() -> void:
	add_to_group("guards")
	_cast_sprite = AnimatedSprite2D.new()
	_cast_sprite.sprite_frames = load("res://insomnia_cast/detail/HollowLong.tres") as SpriteFrames
	_cast_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_cast_sprite.offset = Vector2(0, -88)
	_cast_sprite.scale = Vector2.ONE * 0.30
	add_child(_cast_sprite)
	_cast_sprite.play("idle")
	var awareness_scene := load("res://insomnia_vfx/Awareness.tscn") as PackedScene
	_awareness = awareness_scene.instantiate() as Node2D
	_awareness.set("state", 0)
	_awareness.scale = Vector2.ONE * 0.55
	_awareness.set("height", 110.0)
	add_child(_awareness)

func _update_cast(real_motion: Vector2) -> void:
	if not is_instance_valid(_cast_sprite):
		return
	var anim := "idle" if real_motion.length_squared() < 4.0 else ("run" if state == State.CHASE else "walk")
	CastMotion.pose(_cast_sprite, anim, _look_direction)
	var awareness := 2 if state == State.CHASE else (1 if state in [State.INVESTIGATE, State.SEARCH] or suspicion >= 25.0 else 0)
	if int(_awareness.get("state")) != awareness:
		_awareness.set("state", awareness)
		if awareness > 0:
			InsomniaAudio.play_spatial("alert" if awareness == 2 else "suspicion", global_position)
	_awareness.set("reduced_motion", not bool(SettingsManager.get_setting("ambient_effects", true)))

func set_player(target: PlayerController) -> void:
	player = target

func set_behavior_memory(memory: GuardBehaviorMemory) -> void:
	behavior_memory = memory

func hear_noise(source_position: Vector2, radius: float, stimulus_kind: String = "FOOTSTEP_WALK", strength: float = 1.0, reliability: float = 0.7, share_report: bool = true) -> void:
	if player == null or not is_instance_valid(player) or radius <= 0.0:
		return
	# Visual pursuit always outranks ambient sound.
	if state == State.CHASE and _can_see_player():
		return
	var kind := stimulus_kind.to_upper()
	var weights := {
		"FOOTSTEP_CROUCH": 0.32,
		"FOOTSTEP_WALK": 0.62,
		"FOOTSTEP_SPRINT": 1.0,
		"OBJECT_IMPACT": 1.12,
		"METAL_TRAY": 1.25,
		"ELECTRICAL_RELAY": 0.82
	}
	var kind_weight := float(weights.get(kind, 0.75))
	var effective_radius := radius
	if kind.begins_with("FOOTSTEP") and player.is_crouching:
		effective_radius *= 0.65
	# Sound crosses walls with attenuation; it never grants visual knowledge of the player.
	var query := PhysicsRayQueryParameters2D.create(global_position, source_position)
	query.exclude = [get_rid(), player.get_rid()]
	if not get_world_2d().direct_space_state.intersect_ray(query).is_empty():
		effective_radius *= 0.58
	var distance := global_position.distance_to(source_position)
	if distance > effective_radius:
		return
	var distance_factor := 1.0 - distance / maxf(1.0, effective_radius)
	var priority := clampf(strength, 0.0, 2.0) * kind_weight * clampf(reliability, 0.0, 1.0) * distance_factor
	if priority < 0.10 or priority < _noise_priority * 0.72:
		return
	if _noise_retarget_cooldown > 0.0 and priority <= _noise_priority:
		return
	_noise_priority = priority
	_noise_memory_timer = 2.8
	_noise_retarget_cooldown = 0.42
	_investigation_position = source_position
	_investigation_radius = effective_radius
	target_position = source_position
	search_time = 4.5
	if state != State.CHASE or not _can_see_player():
		_set_state(State.INVESTIGATE)
	if share_report:
		_broadcast_guard_report(source_position, priority, "noise")

func _physics_process(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		return
	_noise_retarget_cooldown = maxf(0.0, _noise_retarget_cooldown - delta)
	_guard_report_cooldown = maxf(0.0, _guard_report_cooldown - delta)
	_memory_retarget_cooldown = maxf(0.0, _memory_retarget_cooldown - delta)
	_guard_report_memory = maxf(0.0, _guard_report_memory - delta)
	if _guard_report_memory <= 0.0:
		_guard_report_priority = maxf(0.0, _guard_report_priority - delta * 0.18)
	_noise_memory_timer = maxf(0.0, _noise_memory_timer - delta)
	if _noise_memory_timer <= 0.0:
		_noise_priority = maxf(0.0, _noise_priority - delta * 0.22)
	_avoidance_timer = maxf(0.0, _avoidance_timer - delta)
	var previous_position := global_position
	_update_state(delta)
	_update_vision(delta)
	_update_cast((global_position - previous_position) / maxf(delta, 0.001))
	queue_redraw()

func _update_state(delta: float) -> void:
	match state:
		State.PATROL:
			_look_direction = Vector2(facing, 0)
			velocity = _look_direction * patrol_speed
			var previous := global_position
			move_and_slide()
			if global_position.distance_to(previous) < patrol_speed * delta * 0.18:
				_patrol_blocked_time += delta
			else:
				_patrol_blocked_time = 0.0
			if (facing > 0.0 and global_position.x >= patrol_right) or (facing < 0.0 and global_position.x <= patrol_left) or _patrol_blocked_time >= 0.45:
				# Turn rather than teleporting through a collision or walking against a wall forever.
				facing *= -1.0
				_look_direction = Vector2(facing, 0)
				_patrol_blocked_time = 0.0
				_consider_memory_detour()
		State.INVESTIGATE:
			search_time -= delta
			if search_time <= 0.0 or global_position.distance_to(target_position) < 6.0:
				# If the sound is unreachable, search the accessible vicinity instead.
				var center := _investigation_position if global_position.distance_to(target_position) < 6.0 else global_position
				_begin_search(4.5, center, maxf(_noise_priority, _guard_report_priority), _investigation_radius)
			else:
				_move_toward(target_position, investigate_speed, delta)
		State.CHASE:
			if _can_see_player():
				_lost_sight_timer = 0.0
				_last_known_player_position = player.global_position
				target_position = _last_known_player_position
				_move_toward(target_position, chase_speed, delta)
			else:
				_lost_sight_timer += delta
				_move_toward(_last_known_player_position, investigate_speed, delta)
				if _lost_sight_timer >= lost_sight_grace:
					_begin_search(search_duration, _last_known_player_position, 1.0, 54.0)
		State.SEARCH:
			search_time -= delta
			_inspect_nearby_hiding_spots()
			if _search_point_index < _search_points.size():
				var search_target := _search_points[_search_point_index]
				_move_toward(search_target, investigate_speed * 0.78, delta)
				if global_position.distance_to(search_target) < 7.0:
					_search_point_index += 1
					facing *= -1.0
					_look_direction = -_look_direction
			else:
				# The guard has completed the sweep; it waits briefly instead of retracing it.
				velocity = Vector2.ZERO
			if search_time <= 0.0:
				_set_state(State.RETURN)
				target_position = home_position
		State.RETURN:
			_move_toward(home_position, return_speed, delta)
			if global_position.distance_to(home_position) < 5.0:
				global_position = home_position
				_set_state(State.PATROL)
				facing = 1.0
				_look_direction = Vector2.RIGHT

func _consider_memory_detour() -> void:
	if behavior_memory == null or not is_instance_valid(behavior_memory) or _memory_retarget_cooldown > 0.0:
		return
	var hotspot: Dictionary = behavior_memory.get_best_hotspot(global_position, 190.0)
	if hotspot.is_empty() or float(hotspot.get("confidence", 0.0)) < 0.48:
		return
	_investigation_position = hotspot.get("position", global_position)
	_investigation_radius = 42.0
	_noise_priority = float(hotspot.get("confidence", 0.0))
	_noise_memory_timer = 3.0
	_guard_report_priority = maxf(_guard_report_priority, _noise_priority)
	_guard_report_memory = 2.5
	target_position = _investigation_position
	search_time = 3.8
	_memory_retarget_cooldown = 18.0
	_set_state(State.INVESTIGATE)

func _inspect_nearby_hiding_spots() -> void:
	if player == null or not is_instance_valid(player) or not player.is_hidden_in_spot:
		return
	if player.active_hiding_spot == null or not is_instance_valid(player.active_hiding_spot):
		return
	if global_position.distance_to(player.active_hiding_spot.global_position) > 22.0:
		return
	# A hiding place is checked only when the search reaches its immediate vicinity.
	var hiding_memory := 0.0
	if behavior_memory != null and is_instance_valid(behavior_memory):
		hiding_memory = behavior_memory.get_hiding_risk(player.active_hiding_spot.spot_id)
	var evidence_score := maxf(_guard_report_priority, _search_evidence)
	# Repeated use raises inspection priority only after the guard reaches the hiding place.
	if suspicion >= 62.0 or evidence_score >= 0.78 or hiding_memory >= 0.62:
		player.leave_hiding_spot()
		_last_known_player_position = player.global_position
		target_position = _last_known_player_position
		_set_state(State.CHASE)
		_lost_sight_timer = 0.0

func _begin_search(duration: float, center: Vector2, evidence_strength: float = 0.5, evidence_radius: float = 36.0) -> void:
	_set_state(State.SEARCH)
	_search_center = center
	_search_evidence = clampf(evidence_strength, 0.0, 1.0)
	_search_point_index = 0
	_search_points.clear()
	# Stronger and more reliable evidence justifies a wider, longer sweep.
	var sweep_radius := clampf(evidence_radius * (0.16 + _search_evidence * 0.18), 18.0, 58.0)
	var rotation_angle := 0.0 if facing >= 0.0 else PI * 0.5
	var offsets := [
		Vector2.ZERO,
		Vector2(sweep_radius, 0.0),
		Vector2(0.0, sweep_radius),
		Vector2(-sweep_radius, 0.0),
		Vector2(0.0, -sweep_radius),
		Vector2(sweep_radius * 0.72, sweep_radius * 0.72),
		Vector2(-sweep_radius * 0.72, sweep_radius * 0.72),
		Vector2(-sweep_radius * 0.72, -sweep_radius * 0.72),
		Vector2(sweep_radius * 0.72, -sweep_radius * 0.72)
	]
	for offset in offsets:
		_search_points.append(center + offset.rotated(rotation_angle))
	# Never cycle through completed points: each sweep visits every point once.
	search_time = clampf(maxf(duration, 5.0) * (0.72 + _search_evidence * 0.55), 5.0, 14.0)
	target_position = center
	velocity = Vector2.ZERO

func _move_toward(point: Vector2, speed: float, delta: float) -> void:
	var to_target := point - global_position
	if to_target.length() <= 2.0:
		velocity = Vector2.ZERO
		move_and_slide()
		_blocked_time = 0.0
		return
	var direct_direction := to_target.normalized()
	var direction := _get_obstacle_aware_direction(direct_direction)
	_look_direction = direction.normalized()
	if absf(direction.x) > 0.05:
		facing = 1.0 if direction.x >= 0.0 else -1.0
	velocity = direction * speed
	var previous_position := global_position
	move_and_slide()
	var travelled := global_position.distance_to(previous_position)
	if travelled < speed * delta * 0.18 and to_target.length() > 12.0:
		_blocked_time += delta
	else:
		_blocked_time = maxf(0.0, _blocked_time - delta * 2.0)
	if _blocked_time >= 0.34:
		_avoidance_direction = _choose_clear_side(direct_direction)
		_avoidance_timer = 0.72
		_blocked_time = 0.0

func _get_obstacle_aware_direction(direct_direction: Vector2) -> Vector2:
	if _avoidance_timer > 0.0 and _avoidance_direction != Vector2.ZERO:
		var blended := direct_direction + _avoidance_direction * 0.72
		if blended.length_squared() > 0.001:
			return blended.normalized()
	if _is_path_clear(direct_direction, 30.0):
		return direct_direction
	return _choose_clear_side(direct_direction)

func _choose_clear_side(direct_direction: Vector2) -> Vector2:
	var best_direction := direct_direction
	var best_score := -INF
	for angle in [-1.25, 1.25, -0.78, 0.78, -1.57, 1.57]:
		var candidate := direct_direction.rotated(angle)
		var query := PhysicsRayQueryParameters2D.create(global_position, global_position + candidate * 38.0)
		query.exclude = [get_rid()]
		if player != null and is_instance_valid(player):
			query.exclude.append(player.get_rid())
		query.collide_with_areas = false
		var hit := get_world_2d().direct_space_state.intersect_ray(query)
		var clearance := 1.0 if hit.is_empty() else global_position.distance_to(hit.position) / 38.0
		var score := candidate.dot(direct_direction) * 1.6 + clearance
		if hit.is_empty():
			score += 0.35
		if score > best_score:
			best_score = score
			best_direction = candidate
	return best_direction.normalized()

func _is_path_clear(direction: Vector2, distance: float) -> bool:
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + direction * distance)
	query.exclude = [get_rid()]
	if player != null and is_instance_valid(player):
		query.exclude.append(player.get_rid())
	query.collide_with_areas = false
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func _is_in_view_cone(offset: Vector2) -> bool:
	if offset.length_squared() > view_distance * view_distance:
		return false
	if offset.is_zero_approx():
		return true
	return absf(_look_direction.angle_to(offset)) <= view_half_angle

func _can_see_player() -> bool:
	if not is_instance_valid(player) or player.is_defeated or player.is_hidden_in_spot or player.is_in_group("hidden"):
		return false
	if not _is_in_view_cone(player.global_position - global_position):
		return false
	return _has_line_of_sight(player.global_position)

func _update_vision(delta: float) -> void:
	var detected := _can_see_player()
	var gain_rate := 28.0
	gain_rate *= lerpf(0.42, 1.0, _get_player_light_exposure())
	if player.is_crouching:
		gain_rate *= crouch_detection_multiplier
	elif player.is_sprinting:
		gain_rate *= sprint_detection_multiplier
	if detected:
		_last_known_player_position = player.global_position
		suspicion = minf(100.0, suspicion + delta * gain_rate)
		if _alerted_this_encounter and state != State.CHASE:
			_lost_sight_timer = 0.0
			_set_state(State.CHASE)
	else:
		suspicion = maxf(0.0, suspicion - delta * 13.0)
		if suspicion <= 0.0:
			_alerted_this_encounter = false
	if suspicion >= 100.0 and not _alerted_this_encounter:
		_alerted_this_encounter = true
		alert_count += 1
		GameState.set_value("Alerts", int(GameState.values.get("Alerts", 0)) + 1)
		_last_known_player_position = player.global_position
		target_position = _last_known_player_position
		_lost_sight_timer = 0.0
		_set_state(State.CHASE)
		suspicion = 72.0
		alert_triggered.emit(alert_count)
		_broadcast_guard_report(_last_known_player_position, 1.0, "visual_contact")
	suspicion_changed.emit(suspicion)

func respond_to_security_alert(source_position: Vector2, severity: float = 0.92) -> void:
	if state == State.CHASE and _can_see_player():
		return
	_receive_guard_report(source_position, severity, "security_camera")
	_broadcast_guard_report(source_position, severity, "security_camera")

func receive_security_alert(source_position: Vector2, severity: float = 0.92) -> void:
	# Room-level alarm dispatch: receive camera evidence without rebroadcasting it.
	_receive_guard_report(source_position, severity, "security_camera")

func _broadcast_guard_report(source_position: Vector2, confidence: float, report_kind: String) -> void:
	if _guard_report_cooldown > 0.0:
		return
	_guard_report_cooldown = 1.8
	for candidate in get_tree().get_nodes_in_group("guards"):
		if candidate == self or not is_instance_valid(candidate) or not (candidate is GuardAI):
			continue
		var distance := global_position.distance_to(candidate.global_position)
		if distance > 280.0:
			continue
		var distance_confidence := clampf(1.0 - distance / 420.0, 0.35, 1.0)
		candidate._receive_guard_report(source_position, confidence * distance_confidence, report_kind)

func _receive_guard_report(source_position: Vector2, confidence: float, report_kind: String) -> void:
	var report_confidence := clampf(confidence, 0.0, 1.0)
	# Never pull a guard away from a currently visible, direct pursuit.
	if state == State.CHASE and _can_see_player():
		return
	# A weaker radio/voice report cannot replace stronger evidence already being checked.
	if state == State.INVESTIGATE or state == State.SEARCH:
		if report_confidence < _guard_report_priority * 0.85:
			return
	if report_confidence < 0.18:
		return
	_guard_report_priority = report_confidence
	_guard_report_memory = 3.5
	_investigation_position = source_position
	_investigation_radius = lerpf(28.0, 150.0, report_confidence)
	target_position = source_position
	search_time = lerpf(3.5, 6.5, report_confidence)
	_lost_sight_timer = 0.0
	if report_kind == "visual_contact":
		suspicion = maxf(suspicion, 58.0)
	elif report_kind == "security_camera":
		suspicion = maxf(suspicion, lerpf(34.0, 68.0, report_confidence))
	else:
		suspicion = maxf(suspicion, 34.0)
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
		State.CHASE: return "CHASE"
		State.SEARCH: return "SEARCH"
		State.RETURN: return "RETURN"
	return "UNKNOWN"

func _has_line_of_sight(point: Vector2) -> bool:
	var query := PhysicsRayQueryParameters2D.create(global_position, point)
	query.exclude = [get_rid()]
	if player != null:
		query.exclude.append(player.get_rid())
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func _get_player_light_exposure() -> float:
	var strongest_exposure := 0.0
	for source in get_tree().get_nodes_in_group("stealth_lights"):
		if source is StealthLight:
			strongest_exposure = maxf(strongest_exposure, source.get_exposure_at(player.global_position))
	return strongest_exposure

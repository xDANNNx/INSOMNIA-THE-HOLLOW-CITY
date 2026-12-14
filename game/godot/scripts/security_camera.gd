extends Node2D
class_name SecurityCamera
## Stationary security sensor with a visible cone and stealth-aware detection.

signal detection_changed(value: float)
signal camera_alerted(camera_id: String, world_position: Vector2)

@export var camera_id := "OMNI_CAM_01"
@export_range(40.0, 320.0, 1.0) var view_distance := 210.0
@export_range(0.1, 1.4, 0.01) var view_half_angle := 0.48
@export_range(1.0, 100.0, 1.0) var detection_rate := 32.0
@export var is_active := true

var player: PlayerController
var alarm_manager: SecurityAlarm
var detection := 0.0
var _reported := false
var _cooldown := 0.0

func _ready() -> void:
	add_to_group("security_cameras")
	z_index = 2
	queue_redraw()

func configure(target: PlayerController, manager: SecurityAlarm) -> void:
	player = target
	alarm_manager = manager

func _physics_process(delta: float) -> void:
	if not is_active or player == null or not is_instance_valid(player):
		return
	_cooldown = maxf(0.0, _cooldown - delta)
	var visible := _can_see_player()
	if visible:
		detection = minf(100.0, detection + _effective_detection_rate() * delta)
	else:
		detection = maxf(0.0, detection - 22.0 * delta)
		if detection <= 0.0:
			_reported = false
	if detection >= 100.0 and not _reported and _cooldown <= 0.0:
		_reported = true
		_cooldown = 8.0
		camera_alerted.emit(camera_id, player.global_position)
		if alarm_manager != null:
			alarm_manager.trigger_alarm(camera_id, player.global_position)
	detection_changed.emit(detection)
	queue_redraw()

func _can_see_player() -> bool:
	if player.is_defeated:
		return false
	var offset := player.global_position - global_position
	var distance := offset.length()
	if distance > view_distance or distance < 1.0:
		return false
	var forward := Vector2.RIGHT.rotated(global_rotation)
	if absf(forward.angle_to(offset)) > view_half_angle:
		return false
	var query := PhysicsRayQueryParameters2D.create(global_position, player.global_position)
	query.exclude = [player.get_rid()]
	query.collide_with_areas = false
	# Physical props (including released or secured crates) remain valid vision blockers.
	query.collide_with_bodies = true
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func _effective_detection_rate() -> float:
	var multiplier := 1.0
	if player.is_crouching:
		multiplier *= 0.52
	elif player.is_sprinting:
		multiplier *= 1.18
	var exposure := 0.0
	for source in get_tree().get_nodes_in_group("stealth_lights"):
		if source is StealthLight:
			exposure = maxf(exposure, source.get_exposure_at(player.global_position))
	multiplier *= lerpf(0.48, 1.0, exposure)
	var network_multiplier := 1.0
	if alarm_manager != null:
		match alarm_manager.security_level:
			SecurityAlarm.SecurityLevel.ELEVATED:
				network_multiplier = 1.18
			SecurityAlarm.SecurityLevel.LOCKDOWN:
				network_multiplier = 1.38
	return detection_rate * multiplier * network_multiplier

func _draw() -> void:
	var cone_color := Color("#C97863", 0.12) if detection >= 65.0 else Color("#9DB4C0", 0.085)
	var points := PackedVector2Array([Vector2.ZERO])
	for step in range(17):
		var angle := lerpf(-view_half_angle, view_half_angle, float(step) / 16.0)
		points.append(Vector2.RIGHT.rotated(angle) * view_distance)
	draw_colored_polygon(points, cone_color)
	draw_arc(Vector2.ZERO, view_distance, -view_half_angle, view_half_angle, 18, Color("#9DB4C0", 0.45), 1.0)
	draw_rect(Rect2(-7, -5, 14, 10), Color("#253237"))
	draw_rect(Rect2(-4, -3, 8, 6), Color("#9DB4C0"))
	draw_circle(Vector2(4, 0), 2.0, Color("#C97863") if detection >= 65.0 else Color("#D8E2DC"))

extends Node
class_name SecurityAlarm
## Building-wide security response with bounded escalation and recovery.

signal alarm_triggered(camera_id: String, world_position: Vector2)
signal alarm_state_changed(level: float, active: bool)
signal security_level_changed(level: int, label: String)

enum SecurityLevel { NORMAL, ELEVATED, LOCKDOWN }

var alarm_level := 0.0
var is_active := false
var security_level: SecurityLevel = SecurityLevel.NORMAL
var last_report_position := Vector2.ZERO
var last_camera_id := ""
var _reset_timer := 0.0
var _recovery_timer := 0.0
var _reported_cameras: Array[String] = []
const ACTIVE_DURATION := 12.0
const RECOVERY_DURATION := 9.0

func _process(delta: float) -> void:
	if is_active:
		_reset_timer = maxf(0.0, _reset_timer - delta)
		if _reset_timer <= 0.0:
			is_active = false
			security_level = SecurityLevel.ELEVATED
			alarm_level = 35.0
			_recovery_timer = RECOVERY_DURATION
			security_level_changed.emit(security_level, get_level_label())
			alarm_state_changed.emit(alarm_level, is_active)
	elif security_level != SecurityLevel.NORMAL:
		_recovery_timer = maxf(0.0, _recovery_timer - delta)
		if _recovery_timer <= 0.0:
			security_level = SecurityLevel.NORMAL
			alarm_level = 0.0
			_reported_cameras.clear()
			security_level_changed.emit(security_level, get_level_label())
			alarm_state_changed.emit(alarm_level, false)

func trigger_alarm(camera_id: String, world_position: Vector2) -> void:
	# A distinct camera report escalates the building response once per cycle.
	if _reported_cameras.has(camera_id):
		return
	_reported_cameras.append(camera_id)
	last_camera_id = camera_id
	last_report_position = world_position
	is_active = true
	_reset_timer = ACTIVE_DURATION
	if security_level == SecurityLevel.NORMAL:
		security_level = SecurityLevel.ELEVATED
	elif security_level == SecurityLevel.ELEVATED and _reported_cameras.size() >= 2:
		security_level = SecurityLevel.LOCKDOWN
	alarm_level = 65.0 if security_level == SecurityLevel.ELEVATED else 100.0
	if GameState.values.has("Alerts"):
		GameState.set_value("Alerts", int(GameState.values["Alerts"]) + 1)
	alarm_triggered.emit(camera_id, world_position)
	security_level_changed.emit(security_level, get_level_label())
	alarm_state_changed.emit(alarm_level, is_active)

func clear_alarm() -> void:
	is_active = false
	security_level = SecurityLevel.NORMAL
	alarm_level = 0.0
	_reset_timer = 0.0
	_recovery_timer = 0.0
	_reported_cameras.clear()
	security_level_changed.emit(security_level, get_level_label())
	alarm_state_changed.emit(alarm_level, is_active)

func get_level_label() -> String:
	match security_level:
		SecurityLevel.ELEVATED:
			return "ELEVATED"
		SecurityLevel.LOCKDOWN:
			return "LOCKDOWN"
	return "NORMAL"

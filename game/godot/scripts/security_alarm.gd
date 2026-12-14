extends Node
class_name SecurityAlarm
## Room-level alarm coordinator. One activation is counted per alarm cycle.

signal alarm_triggered(camera_id: String, world_position: Vector2)
signal alarm_state_changed(level: float, active: bool)

var alarm_level := 0.0
var is_active := false
var _reset_timer := 0.0
const ACTIVE_DURATION := 12.0

func _process(delta: float) -> void:
	if not is_active:
		return
	_reset_timer = maxf(0.0, _reset_timer - delta)
	if _reset_timer <= 0.0:
		is_active = false
		alarm_level = 35.0
		alarm_state_changed.emit(alarm_level, is_active)

func trigger_alarm(camera_id: String, world_position: Vector2) -> void:
	if is_active:
		return
	is_active = true
	alarm_level = 100.0
	_reset_timer = ACTIVE_DURATION
	if GameState.values.has("Alerts"):
		GameState.set_value("Alerts", int(GameState.values["Alerts"]) + 1)
	alarm_triggered.emit(camera_id, world_position)
	alarm_state_changed.emit(alarm_level, is_active)

func clear_alarm() -> void:
	is_active = false
	alarm_level = 0.0
	_reset_timer = 0.0
	alarm_state_changed.emit(alarm_level, is_active)

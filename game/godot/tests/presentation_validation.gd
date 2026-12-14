extends Node

func _ready() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		get_tree().quit(1)
	return condition

func _run() -> void:
	var old: Dictionary = SettingsManager.values.duplicate(true)
	var rain_scene := load("res://insomnia_vfx/Rain.tscn") as PackedScene
	var rain := rain_scene.instantiate() as Node2D
	add_child(rain)
	SettingsManager.values["particles"] = false
	SettingsManager.settings_changed.emit()
	if not _check(not rain.is_processing(), "Disabled rain still processes."):
		return
	SettingsManager.values["particles"] = true
	SettingsManager.values["ambient_effects"] = true
	SettingsManager.values["effect_density"] = 0.5
	SettingsManager.settings_changed.emit()
	if not _check(rain.is_processing(), "Rain did not resume."):
		return
	var light := PointLight2D.new()
	light.enabled = false
	light.shadow_enabled = true
	light.add_to_group("insomnia_gameplay_light")
	add_child(light)
	SettingsManager.values["lighting"] = 3
	SettingsManager.values["shadow_quality"] = 3
	SettingsManager._apply_graphics_to_node(light)
	if not _check(not light.enabled and light.shadow_enabled, "Graphics quality changed flashlight state."):
		return
	SettingsManager.values = old
	SettingsManager.settings_changed.emit()
	print("Presentation validation passed")
	get_tree().quit(0)

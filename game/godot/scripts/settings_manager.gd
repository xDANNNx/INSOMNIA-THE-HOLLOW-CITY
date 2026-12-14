extends Node
## User preferences are independent from narrative save data.

signal settings_changed

var FILE_PATH := "user://insomnia_validation_settings.cfg" if OS.get_environment("INSOMNIA_QA") == "1" else "user://insomnia_settings.cfg"
const RESOLUTIONS := ["1280x720", "1366x768", "1600x900", "1920x1080", "2560x1440", "3840x2160"]
const PRESETS := {
	"Low": {"particles": false, "ambient_effects": false, "lighting": 0, "shadow_quality": 0, "post_processing": false, "effect_density": 0.25},
	"Medium": {"particles": true, "ambient_effects": true, "lighting": 1, "shadow_quality": 1, "post_processing": false, "effect_density": 0.55},
	"High": {"particles": true, "ambient_effects": true, "lighting": 2, "shadow_quality": 2, "post_processing": true, "effect_density": 0.8},
	"Ultra": {"particles": true, "ambient_effects": true, "lighting": 3, "shadow_quality": 3, "post_processing": true, "effect_density": 1.0}
}
const DEFAULT_KEYBINDS := {
	"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
	"move_up": [KEY_W, KEY_UP], "move_down": [KEY_S, KEY_DOWN],
	"interact": [KEY_E, KEY_SPACE, KEY_ENTER], "pause": [KEY_ESCAPE],
	"sprint": [KEY_SHIFT], "crouch": [KEY_CTRL], "case_file": [KEY_I], "listen": [KEY_Q],
	"flashlight": [KEY_F],
	"attack": [KEY_J], "block": [KEY_K], "dodge": [KEY_L]
}
const DEFAULTS := {
	"graphics_preset": "Medium",
	"interface_language": "en",
	"subtitle_language": "en",
	"voice_language": "en",
	"voice_volume": 1.0,
	"resolution": "1280x720",
	"display_mode": "Windowed",
	"vsync": true,
	"fps_limit": 120,
	"render_scale": 100,
	"particles": true,
	"ambient_effects": true,
	"lighting": 1,
	"shadow_quality": 1,
	"post_processing": false,
	"effect_density": 0.55,
	"master_volume": 1.0,
	"music_volume": 0.8,
	"sfx_volume": 1.0,
	"ambience_volume": 0.85,
	"mute_on_focus_loss": true,
	"subtitles": true,
	"subtitle_size": 100,
	"camera_shake": true,
	"reduced_motion": false,
	"screen_flash": true,
	"auto_save": true,
	"hold_to_crouch": true,
	"mouse_sensitivity": 1.0,
	"invert_mouse_y": false,
	"controller_deadzone": 0.18,
	"controller_vibration": true,
	"controller_aim_sensitivity": 1.0
}


var values: Dictionary = {}
var keybinds: Dictionary = {}

func _ready() -> void:
	load_settings()
	get_tree().node_added.connect(_on_scene_node_added)
	apply_all()

func load_settings() -> void:
	values = DEFAULTS.duplicate(true)
	var config := ConfigFile.new()
	if config.load(FILE_PATH) == OK:
		for key in DEFAULTS:
			if config.has_section_key("settings", key):
				values[key] = config.get_value("settings", key)
	keybinds = DEFAULT_KEYBINDS.duplicate(true)
	if config.load(FILE_PATH) == OK:
		for action in DEFAULT_KEYBINDS:
			if config.has_section_key("keybinds", action):
				keybinds[action] = config.get_value("keybinds", action)
	# Keep user-customized graphics values loaded from the config file.

func save_settings() -> void:
	var config := ConfigFile.new()
	for key in values:
		config.set_value("settings", key, values[key])
	for action in keybinds:
		config.set_value("keybinds", action, keybinds[action])
	var error := config.save(FILE_PATH)
	if error != OK:
		push_warning("Could not save settings: %s" % error_string(error))

func get_setting(key: String, fallback: Variant = null) -> Variant:
	return values.get(key, fallback)

func get_keybinds(action: String) -> Array:
	return keybinds.get(action, DEFAULT_KEYBINDS.get(action, [])).duplicate()

func set_keybind(action: String, physical_keycode: int) -> bool:
	if not DEFAULT_KEYBINDS.has(action) or physical_keycode <= KEY_NONE:
		return false
	# Esc remains a universal menu/rebind escape; do not assign it to gameplay.
	if physical_keycode == KEY_ESCAPE and action != "pause":
		return false
	for other in DEFAULT_KEYBINDS:
		if other != action and get_keybinds(other).has(physical_keycode):
			return false
	keybinds[action] = [physical_keycode]
	InputRouter.apply_keyboard_bindings()
	save_settings()
	return true

func set_setting(key: String, value: Variant) -> void:
	if not DEFAULTS.has(key):
		push_warning("Unknown setting: %s" % key)
		return
	values[key] = value
	if key == "graphics_preset":
		_apply_preset_values()
	apply_all()
	save_settings()
	settings_changed.emit()

func set_graphics_preset(preset: String) -> void:
	if not PRESETS.has(preset):
		return
	values["graphics_preset"] = preset
	_apply_preset_values()
	apply_all()
	save_settings()
	settings_changed.emit()

func _apply_preset_values() -> void:
	var preset: String = str(values.get("graphics_preset", "Medium"))
	if not PRESETS.has(preset):
		preset = "Medium"
		values["graphics_preset"] = preset
	for key in PRESETS[preset]:
		values[key] = PRESETS[preset][key]

func apply_all() -> void:
	_apply_display()
	_apply_audio()
	Engine.max_fps = int(values.get("fps_limit", 120))
	apply_input_settings()
	_apply_graphics_to_tree(get_tree().root)
	# Renderer/driver changes are startup-only; quality effects are runtime-adjustable.

func _on_scene_node_added(node: Node) -> void:
	_apply_graphics_to_node(node)

func _apply_graphics_to_tree(node: Node) -> void:
	_apply_graphics_to_node(node)
	for child in node.get_children():
		_apply_graphics_to_tree(child)

func _apply_graphics_to_node(node: Node) -> void:
	var particles_on := bool(values.get("particles", true))
	var density := clampf(float(values.get("effect_density", 0.55)), 0.0, 1.0)
	if node is GPUParticles2D:
		node.emitting = particles_on
		node.amount_ratio = density
	elif node is CPUParticles2D:
		if not node.has_meta("insomnia_base_amount"):
			node.set_meta("insomnia_base_amount", node.amount)
		var base_amount := int(node.get_meta("insomnia_base_amount"))
		node.amount = maxi(1, roundi(float(base_amount) * density))
		node.emitting = particles_on
	if node is Light2D:
		if not node.has_meta("insomnia_base_energy"):
			node.set_meta("insomnia_base_energy", node.energy)
		var light_levels := PackedFloat32Array([0.0, 0.55, 0.82, 1.0])
		var light_level: float = light_levels[clampi(int(values.get("lighting", 1)), 0, 3)]
		if not node.has_meta("insomnia_base_shadows"):
			node.set_meta("insomnia_base_shadows", node.shadow_enabled)
		# Quality settings must not override the player's flashlight switch.
		if node.is_in_group("insomnia_gameplay_light"):
			light_level = maxf(0.55, light_level)
		node.energy = float(node.get_meta("insomnia_base_energy")) * light_level
		var shadow_quality := clampi(int(values.get("shadow_quality", 1)), 0, 3)
		node.shadow_enabled = bool(node.get_meta("insomnia_base_shadows")) and shadow_quality > 0
		node.shadow_filter = Light2D.SHADOW_FILTER_PCF13 if shadow_quality == 3 else (Light2D.SHADOW_FILTER_PCF5 if shadow_quality == 2 else Light2D.SHADOW_FILTER_NONE)
	if node is CanvasItem and node.is_in_group("insomnia_ambient_effects"):
		node.visible = bool(values.get("ambient_effects", true))
	if node is CanvasItem and node.is_in_group("insomnia_post_processing"):
		node.visible = bool(values.get("post_processing", false))

func apply_input_settings() -> void:
	var deadzone := clampf(float(values.get("controller_deadzone", 0.18)), 0.05, 0.5)
	for action in ["move_left", "move_right", "move_up", "move_down"]:
		if InputMap.has_action(action):
			InputMap.action_set_deadzone(action, deadzone)

func _apply_display() -> void:
	if not is_inside_tree():
		return
	var mode := str(values.get("display_mode", "Windowed"))
	match mode:
		"Fullscreen":
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		"Borderless":
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		_:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
	var parts := str(values.get("resolution", "1280x720")).split("x")
	if parts.size() == 2 and mode == "Windowed":
		var size := Vector2i(int(parts[0]), int(parts[1]))
		DisplayServer.window_set_size(size)
		var screen := DisplayServer.window_get_current_screen()
		var screen_size := DisplayServer.screen_get_size(screen)
		DisplayServer.window_set_position((screen_size - size) / 2)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(values.get("vsync", true)) else DisplayServer.VSYNC_DISABLED)

func _apply_audio() -> void:
	_set_bus_volume("Master", float(values.get("master_volume", 1.0)))
	_set_bus_volume("Music", float(values.get("music_volume", 0.8)))
	_set_bus_volume("SFX", float(values.get("sfx_volume", 1.0)))
	_set_bus_volume("Ambience", float(values.get("ambience_volume", 0.85)))
	_set_bus_volume("Dialogue", float(values.get("voice_volume", 1.0)))

func _set_bus_volume(bus_name: String, linear: float) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		return
	var amount := clampf(linear, 0.0, 1.0)
	AudioServer.set_bus_mute(index, amount <= 0.001)
	if amount > 0.001:
		AudioServer.set_bus_volume_db(index, linear_to_db(amount))

func reset_defaults() -> void:
	values = DEFAULTS.duplicate(true)
	keybinds = DEFAULT_KEYBINDS.duplicate(true)
	apply_all()
	if is_instance_valid(InputRouter):
		InputRouter.apply_keyboard_bindings()
	save_settings()
	settings_changed.emit()

func active_renderer_name() -> String:
	return RenderingServer.get_current_rendering_method()

func active_driver_name() -> String:
	return RenderingServer.get_current_rendering_driver_name()

func active_gpu_name() -> String:
	return RenderingServer.get_video_adapter_name()

func active_gpu_vendor() -> String:
	return RenderingServer.get_video_adapter_vendor()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and bool(values.get("mute_on_focus_loss", true)):
		var master := AudioServer.get_bus_index("Master")
		if master >= 0:
			AudioServer.set_bus_mute(master, true)
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_apply_audio()

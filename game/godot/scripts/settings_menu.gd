extends Control
## Runtime settings menu. Each control writes through SettingsManager.

const BG := Color("#10191D")
const PANEL := Color("#1C2A30")
const EDGE := Color("#5C6B73")
const TEXT := Color("#D8E2DC")
const MUTED := Color("#9DB4C0")
const CATEGORIES := ["Options", "Gameplay", "Display", "Graphics", "Audio", "Mouse & Keyboard", "Controller"]

var category_picker: OptionButton
var content: VBoxContainer
var status_label: Label
var _rebind_action := ""
var _rebind_button: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_show_category("Options")

func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.04, 0.045, 0.94)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(570, 330)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.border_color = EDGE
	style.set_border_width_all(2)
	style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	panel.add_child(outer)

	var header := HBoxContainer.new()
	outer.add_child(header)
	var title := Label.new()
	title.text = "INSOMNIA  /  SETTINGS"
	title.add_theme_color_override("font_color", TEXT)
	title.add_theme_font_size_override("font_size", 18)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close := Button.new()
	close.text = "BACK  [ESC]"
	close.pressed.connect(close_menu)
	header.add_child(close)

	category_picker = OptionButton.new()
	for category in CATEGORIES:
		category_picker.add_item(category)
	category_picker.item_selected.connect(func(index: int): _show_category(CATEGORIES[index]))
	outer.add_child(category_picker)

	var line := ColorRect.new()
	line.custom_minimum_size.y = 1
	line.color = EDGE
	outer.add_child(line)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size.y = 210
	outer.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 8)
	scroll.add_child(content)

	status_label = Label.new()
	status_label.add_theme_color_override("font_color", MUTED)
	status_label.add_theme_font_size_override("font_size", 10)
	outer.add_child(status_label)

	var footer := HBoxContainer.new()
	outer.add_child(footer)
	var reset := Button.new()
	reset.text = "RESTORE DEFAULTS"
	reset.pressed.connect(func():
		SettingsManager.reset_defaults()
		_show_category(CATEGORIES[category_picker.selected])
		_set_status("Default settings restored.")
	)
	footer.add_child(reset)
	var done := Button.new()
	done.text = "DONE"
	done.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	done.pressed.connect(close_menu)
	footer.add_child(done)

func _clear_content() -> void:
	for child in content.get_children():
		child.queue_free()

func _show_category(category: String) -> void:
	_clear_content()
	match category:
		"Options":
			_add_check("Subtitles", "subtitles", "Show dialogue subtitles.")
			_add_slider("Subtitle size", "subtitle_size", 75, 150, 5, "%")
			_add_check("Auto save", "auto_save", "Enable automatic checkpoint saving when checkpoints are implemented.")
		"Gameplay":
			_add_check("Camera shake", "camera_shake", "Allow camera impact and movement feedback.")
			_add_check("Screen flashes", "screen_flash", "Allow brief visual flashes. Disable for reduced visual intensity.")
			_add_check("Hold to crouch", "hold_to_crouch", "Hold the crouch binding instead of toggling.")
		"Display":
			_add_option("Display mode", "display_mode", ["Windowed", "Borderless", "Fullscreen"])
			_add_option("Resolution", "resolution", SettingsManager.RESOLUTIONS)
			_add_check("Vertical sync", "vsync", "Synchronize frame presentation with the display.")
			_add_option("Frame rate limit", "fps_limit", ["30", "60", "90", "120", "144", "165", "240", "Unlimited"])
			_add_slider("Render scale", "render_scale", 50, 100, 5, "%")
			_add_note("Resolution and display mode apply immediately. Render scale is a stored quality target; pixel-art viewport scaling remains integer-safe.")
		"Graphics":
			_add_option("Graphics preset", "graphics_preset", ["Low", "Medium", "High", "Ultra"])
			_add_check("Particles", "particles", "Controls atmospheric particle systems when present.")
			_add_check("Ambient effects", "ambient_effects", "Controls fog, drifting dust and environmental overlays when present.")
			_add_option("Lighting quality", "lighting", ["Off / Minimal", "Low", "High", "Ultra"])
			_add_option("Shadow quality", "shadow_quality", ["Off", "Low", "High", "Ultra"])
			_add_check("Post-processing", "post_processing", "Enable supported color grading and screen effects.")
			_add_slider("Effect density", "effect_density", 0, 100, 5, "%")
			_add_note("Windows graphics driver is selected by Godot at startup: Forward+ uses Vulkan or Direct3D 12. Compatibility uses OpenGL; Direct3D 11 is available only through an ANGLE-enabled build, not as a native renderer.")
			_add_note("Renderer: %s  |  Driver: %s  |  GPU: %s (%s)" % [SettingsManager.active_renderer_name(), SettingsManager.active_driver_name(), SettingsManager.active_gpu_name(), SettingsManager.active_gpu_vendor()])
		"Audio":
			_add_slider("Master volume", "master_volume", 0, 100, 1, "%")
			_add_slider("Music volume", "music_volume", 0, 100, 1, "%")
			_add_slider("Sound effects", "sfx_volume", 0, 100, 1, "%")
			_add_slider("Ambience", "ambience_volume", 0, 100, 1, "%")
			_add_check("Mute when unfocused", "mute_on_focus_loss", "Mute audio while the game window is not active.")
		"Mouse & Keyboard":
			_add_slider("Mouse sensitivity", "mouse_sensitivity", 10, 300, 5, "%")
			_add_check("Invert mouse Y", "invert_mouse_y", "Invert vertical mouse look where mouse-look is used.")
			_add_rebind("Move up", "move_up")
			_add_rebind("Move down", "move_down")
			_add_rebind("Move left", "move_left")
			_add_rebind("Move right", "move_right")
			_add_rebind("Interact", "interact")
			_add_rebind("Sprint", "sprint")
			_add_rebind("Crouch", "crouch")
			_add_rebind("Pause", "pause")
		"Controller":
			_add_slider("Stick deadzone", "controller_deadzone", 5, 50, 1, "%")
			_add_slider("Aim sensitivity", "controller_aim_sensitivity", 10, 300, 5, "%")
			_add_check("Controller vibration", "controller_vibration", "Enable vibration on supported controllers.")
			_add_note("Controller layouts are detected through Godot's InputMap. Button prompts and per-device remapping will be expanded with the controller UI pass.")

func _add_row(label_text: String, control: Control, hint: String = "") -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	content.add_child(row)
	var line := HBoxContainer.new()
	row.add_child(line)
	var label := Label.new()
	label.text = label_text
	label.add_theme_color_override("font_color", TEXT)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(label)
	control.custom_minimum_size.x = 190
	line.add_child(control)
	if not hint.is_empty():
		var note := Label.new()
		note.text = hint
		note.add_theme_color_override("font_color", MUTED)
		note.add_theme_font_size_override("font_size", 9)
		row.add_child(note)

func _add_check(caption: String, key: String, hint: String = "") -> void:
	var control := CheckButton.new()
	control.button_pressed = bool(SettingsManager.get_setting(key, false))
	control.toggled.connect(func(value: bool): SettingsManager.set_setting(key, value))
	_add_row(caption, control, hint)

func _add_option(caption: String, key: String, options: Array) -> void:
	var control := OptionButton.new()
	for option in options:
		control.add_item(str(option))
	var current := str(SettingsManager.get_setting(key, options[0]))
	var selected := options.find(current)
	if selected < 0:
		selected = 0
	control.select(selected)
	control.item_selected.connect(func(index: int):
		var value: Variant = options[index]
		if key == "fps_limit":
			value = 0 if str(value) == "Unlimited" else int(value)
		if key in ["lighting", "shadow_quality"]:
			value = index
		SettingsManager.set_setting(key, value)
	)
	_add_row(caption, control)

func _add_slider(caption: String, key: String, minimum: float, maximum: float, step: float, suffix: String) -> void:
	var holder := HBoxContainer.new()
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step
	var current := float(SettingsManager.get_setting(key, 1.0))
	slider.value = current * 100.0 if key in ["master_volume", "music_volume", "sfx_volume", "ambience_volume", "effect_density", "mouse_sensitivity", "controller_aim_sensitivity", "controller_deadzone"] else current
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.add_child(slider)
	var value_label := Label.new()
	value_label.custom_minimum_size.x = 42
	value_label.text = str(roundi(slider.value)) + suffix
	holder.add_child(value_label)
	slider.value_changed.connect(func(value: float):
		value_label.text = str(roundi(value)) + suffix
		var stored := value / 100.0 if key in ["master_volume", "music_volume", "sfx_volume", "ambience_volume", "effect_density", "mouse_sensitivity", "controller_aim_sensitivity", "controller_deadzone"] else value
		SettingsManager.set_setting(key, stored)
	)
	_add_row(caption, holder)

func _add_rebind(caption: String, action: String) -> void:
	var button := Button.new()
	button.text = _action_key_name(action) + "  ·  Change"
	button.set_meta("action_name", action)
	button.pressed.connect(func():
		_rebind_action = action
		_rebind_button = button
		button.text = "Press a key..."
		_set_status("Press a keyboard key. Esc cancels.")
	)
	_add_row(caption, button)

func _action_key_name(action: String) -> String:
	if not InputMap.has_action(action):
		return "Unassigned"
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			return OS.get_keycode_string(event.physical_keycode if event.physical_keycode != 0 else event.keycode)
	return "Unassigned"

func _input(event: InputEvent) -> void:
	var is_escape := event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE
	if not is_escape and not event.is_action_pressed("pause"):
		return
	if not _rebind_action.is_empty():
		var action := _rebind_action
		_rebind_action = ""
		if is_instance_valid(_rebind_button):
			_rebind_button.text = _action_key_name(action) + "  ·  Change"
		_rebind_button = null
		_set_status("Key binding cancelled.")
	else:
		close_menu()
	get_viewport().set_input_as_handled()

func _unhandled_key_input(event: InputEvent) -> void:
	if _rebind_action.is_empty() or not event is InputEventKey or not event.pressed or event.echo:
		return
	var action := _rebind_action
	_rebind_action = ""
	for old_event in InputMap.action_get_events(action):
		if old_event is InputEventKey:
			InputMap.action_erase_event(action, old_event)
	var replacement := InputEventKey.new()
	replacement.physical_keycode = event.physical_keycode if event.physical_keycode != 0 else event.keycode
	InputMap.action_add_event(action, replacement)
	SettingsManager.set_keybind(action, replacement.physical_keycode)
	if is_instance_valid(_rebind_button):
		_rebind_button.text = _action_key_name(action) + "  ·  Change"
	_rebind_button = null
	_set_status("%s is now %s." % [action, OS.get_keycode_string(replacement.physical_keycode)])
	get_viewport().set_input_as_handled()

func _add_note(message: String) -> void:
	var label := Label.new()
	label.text = message
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", MUTED)
	label.add_theme_font_size_override("font_size", 9)
	content.add_child(label)

func _set_status(message: String) -> void:
	status_label.text = message

func close_menu() -> void:
	queue_free()
	get_tree().paused = false

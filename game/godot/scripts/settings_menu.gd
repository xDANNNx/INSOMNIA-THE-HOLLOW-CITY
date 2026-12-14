extends Control
## Runtime settings menu. Each control writes through SettingsManager.

const BG := Color("#253237")
const PANEL := Color("#253237")
const EDGE := Color("#5C6B73")
const TEXT := Color("#D8E2DC")
const MUTED := Color("#9DB4C0")
const CATEGORIES := ["Options", "Language", "Gameplay", "Display", "Graphics", "Audio", "Mouse & Keyboard", "Controller"]
const LANGUAGE_IDS := ["en", "zh_CN", "es", "fr", "de", "ru", "ja", "ko", "ar"]
const VOICE_LANGUAGE_IDS := ["en", "ar"]

var category_picker: OptionButton
var content: VBoxContainer
var status_label: Label
var _rebind_action := ""
var _rebind_button: Button
var _current_category := "Options"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("settings_menu")
	LocalizationManager.locale_changed.connect(_on_locale_changed)
	_build_ui()
	_show_category(_current_category)

func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout_direction = Control.LAYOUT_DIRECTION_RTL if LocalizationManager.is_rtl() else Control.LAYOUT_DIRECTION_LTR
	var shade := ColorRect.new()
	shade.color = Color("#253237")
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
	title.text = "INSOMNIA  /  " + _t("settings")
	title.add_theme_color_override("font_color", TEXT)
	title.add_theme_font_size_override("font_size", 18)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close := Button.new()
	close.text = _t("back")
	close.pressed.connect(close_menu)
	header.add_child(close)

	category_picker = OptionButton.new()
	for category in CATEGORIES:
		category_picker.add_item(_category_label(category))
	category_picker.item_selected.connect(func(index: int): _show_category(CATEGORIES[index]))
	outer.add_child(category_picker)

	var line := ColorRect.new()
	line.custom_minimum_size.y = 1
	line.color = EDGE
	outer.add_child(line)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size.y = 130
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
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
	reset.text = _t("restore_defaults")
	reset.pressed.connect(func():
		SettingsManager.reset_defaults()
		LocalizationManager.set_subtitle_language("en")
		LocalizationManager.set_interface_language("en")
		_show_category(CATEGORIES[category_picker.selected])
		_set_status(_t("restore_defaults"))
	)
	footer.add_child(reset)
	var done := Button.new()
	done.text = _t("done")
	done.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	done.pressed.connect(close_menu)
	footer.add_child(done)

func _t(key: String) -> String:
	return LocalizationManager.get_text(key)

func _category_label(category: String) -> String:
	var keys := {"Options":"options", "Language":"language_category", "Gameplay":"gameplay", "Display":"display", "Graphics":"graphics", "Audio":"audio", "Mouse & Keyboard":"mouse_keyboard", "Controller":"controller"}
	return _t(str(keys.get(category, category)))

func _on_locale_changed(_locale: String) -> void:
	call_deferred("_rebuild_for_locale")

func _rebuild_for_locale() -> void:
	for child in get_children():
		remove_child(child)
		child.free()
	category_picker = null
	content = null
	status_label = null
	_build_ui()
	_show_category(_current_category)

func _clear_content() -> void:
	for child in content.get_children():
		child.queue_free()

func _show_category(category: String) -> void:
	_current_category = category
	if is_instance_valid(category_picker):
		var category_index := CATEGORIES.find(category)
		if category_index >= 0:
			category_picker.select(category_index)
	_clear_content()
	match category:
		"Options":
			_add_check(_t("auto_save"), "auto_save", "Save a checkpoint automatically after a scene transition.")
		"Language":
			_add_note(_t("language_menu_description"))
			_add_option(_t("language"), "interface_language", LANGUAGE_IDS)
			_add_option(LocalizationManager.get_text("subtitle_language", "Subtitle language"), "subtitle_language", LANGUAGE_IDS)
			_add_option(LocalizationManager.get_text("voice_language", "Voice language"), "voice_language", ["en", "ar"])
			_add_note(LocalizationManager.get_text("voice_fallback_note", "Missing voice recordings fall back to English or visible subtitles."))
			_add_check(_t("subtitles"), "subtitles", "Show dialogue subtitles.")
			_add_slider(_t("subtitle_size"), "subtitle_size", 75, 150, 5, "%")
		"Gameplay":
			_add_check("Reduced motion" if SettingsManager.get_setting("interface_language") != "ar" else "\u062a\u0642\u0644\u064a\u0644 \u0627\u0644\u062d\u0631\u0643\u0629", "reduced_motion", "Keep the image stable during insomnia episodes.")
			_add_check(_t("camera_shake"), "camera_shake", "Allow camera impact and movement feedback.")
			_add_check(_t("screen_flashes"), "screen_flash", "Allow brief visual flashes. Disable for reduced visual intensity.")
			_add_check(_t("hold_to_crouch"), "hold_to_crouch", "Hold the crouch binding instead of toggling.")
		"Display":
			_add_option(_t("display_mode"), "display_mode", ["Windowed", "Borderless", "Fullscreen"])
			_add_option(_t("resolution"), "resolution", SettingsManager.RESOLUTIONS)
			_add_check(_t("vsync"), "vsync", "Synchronize frame presentation with the display.")
			_add_option(_t("fps_limit"), "fps_limit", ["30", "60", "90", "120", "144", "165", "240", "Unlimited"])
			_add_slider(_t("render_scale"), "render_scale", 50, 100, 5, "%")
			_add_note("Resolution and display mode apply immediately. Render scale is a stored quality target; pixel-art viewport scaling remains integer-safe.")
		"Graphics":
			_add_option(_t("graphics_preset"), "graphics_preset", ["Low", "Medium", "High", "Ultra"])
			_add_check(_t("particles"), "particles", "Controls atmospheric particle systems when present.")
			_add_check(_t("ambient_effects"), "ambient_effects", "Controls fog, drifting dust and environmental overlays when present.")
			_add_option(_t("lighting"), "lighting", ["Off / Minimal", "Low", "High", "Ultra"])
			_add_option(_t("shadow"), "shadow_quality", ["Off", "Low", "High", "Ultra"])
			_add_check(_t("post_processing"), "post_processing", "Enable supported color grading and screen effects.")
			_add_slider(_t("effect_density"), "effect_density", 0, 100, 5, "%")
			_add_note("Windows graphics driver is selected by Godot at startup: Forward+ uses Vulkan or Direct3D 12. Compatibility uses OpenGL; Direct3D 11 is available only through an ANGLE-enabled build, not as a native renderer.")
			_add_note("Renderer: %s  |  Driver: %s  |  GPU: %s (%s)" % [SettingsManager.active_renderer_name(), SettingsManager.active_driver_name(), SettingsManager.active_gpu_name(), SettingsManager.active_gpu_vendor()])
		"Audio":
			_add_slider(_t("master_volume"), "master_volume", 0, 100, 1, "%")
			_add_slider(_t("music_volume"), "music_volume", 0, 100, 1, "%")
			_add_slider(_t("sfx_volume"), "sfx_volume", 0, 100, 1, "%")
			_add_slider(_t("ambience"), "ambience_volume", 0, 100, 1, "%")
			_add_slider(_t("voice_volume"), "voice_volume", 0, 100, 1, "%")
			_add_check(_t("mute_focus"), "mute_on_focus_loss", "Mute audio while the game window is not active.")
		"Mouse & Keyboard":
			_add_slider(_t("mouse_sensitivity"), "mouse_sensitivity", 10, 300, 5, "%")
			_add_check(_t("invert_mouse"), "invert_mouse_y", "Invert vertical mouse look where mouse-look is used.")
			_add_rebind(_t("move_up"), "move_up")
			_add_rebind(_t("move_down"), "move_down")
			_add_rebind(_t("move_left"), "move_left")
			_add_rebind(_t("move_right"), "move_right")
			_add_rebind(_t("interact"), "interact")
			_add_rebind(_t("sprint"), "sprint")
			_add_rebind(_t("crouch"), "crouch")
			_add_rebind(_t("pause"), "pause")
		"Controller":
			_add_slider(_t("deadzone"), "controller_deadzone", 5, 50, 1, "%")
			_add_slider(_t("aim_sensitivity"), "controller_aim_sensitivity", 10, 300, 5, "%")
			_add_check(_t("vibration"), "controller_vibration", "Enable vibration on supported controllers.")
			_add_note("LS / L3: Sprint   •   RS / R3: Crouch   •   LB / L1: Flashlight   •   RB / R1: Listen. Per-device remapping is not available yet.")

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
		var option_label := LocalizationManager.language_name(str(option)) if key in ["interface_language", "subtitle_language", "voice_language"] else str(option)
		if str(option) in ["Low", "Medium", "High", "Ultra", "Windowed", "Borderless", "Fullscreen", "Unlimited"]:
			option_label = _t(str(option).to_lower())
		control.add_item(option_label)
	var current := str(SettingsManager.get_setting(key, options[0]))
	var selected := options.find(current)
	if key in ["lighting", "shadow_quality"]:
		selected = clampi(int(SettingsManager.get_setting(key, 1)), 0, options.size() - 1)
	elif key == "fps_limit" and current == "0":
		selected = options.find("Unlimited")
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
		if key == "interface_language":
			LocalizationManager.set_interface_language(str(value))
		elif key == "subtitle_language":
			LocalizationManager.set_subtitle_language(str(value))
	)
	_add_row(caption, control)

func _add_slider(caption: String, key: String, minimum: float, maximum: float, step: float, suffix: String) -> void:
	var holder := HBoxContainer.new()
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step
	var current := float(SettingsManager.get_setting(key, 1.0))
	slider.value = current * 100.0 if key in ["master_volume", "music_volume", "sfx_volume", "ambience_volume", "voice_volume", "effect_density", "mouse_sensitivity", "controller_aim_sensitivity", "controller_deadzone"] else current
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.add_child(slider)
	var value_label := Label.new()
	value_label.custom_minimum_size.x = 42
	value_label.text = str(roundi(slider.value)) + suffix
	holder.add_child(value_label)
	slider.value_changed.connect(func(value: float):
		value_label.text = str(roundi(value)) + suffix
		var stored := value / 100.0 if key in ["master_volume", "music_volume", "sfx_volume", "ambience_volume", "voice_volume", "effect_density", "mouse_sensitivity", "controller_aim_sensitivity", "controller_deadzone"] else value
		SettingsManager.set_setting(key, stored)
	)
	_add_row(caption, holder)

func _add_rebind(caption: String, action: String) -> void:
	var button := Button.new()
	button.text = _action_key_name(action) + "  ·  " + _t("change")
	button.set_meta("action_name", action)
	button.pressed.connect(func():
		_rebind_action = action
		_rebind_button = button
		button.text = _t("press_key")
		_set_status(_t("key_prompt"))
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
	var is_escape: bool = event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_ESCAPE or event.physical_keycode == KEY_ESCAPE)
	# Capture remapping before focused GUI buttons consume Space/Enter or other keys.
	if not _rebind_action.is_empty() and event is InputEventKey and event.pressed and not event.echo and not is_escape:
		_capture_rebind(event)
		return
	if not is_escape and not event.is_action_pressed("pause"):
		return
	if not _rebind_action.is_empty():
		var action := _rebind_action
		_rebind_action = ""
		if is_instance_valid(_rebind_button):
			_rebind_button.text = _action_key_name(action) + "  ·  " + _t("change")
		_rebind_button = null
		_set_status(_t("cancelled"))
	else:
		close_menu()
	get_viewport().set_input_as_handled()

func _capture_rebind(event: InputEventKey) -> void:
	var action := _rebind_action
	var code: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
	get_viewport().set_input_as_handled()
	if not SettingsManager.set_keybind(action, code):
		_set_status("Key already assigned or reserved. Choose another key.")
		return
	_rebind_action = ""
	if is_instance_valid(_rebind_button):
		_rebind_button.text = _action_key_name(action) + "  ·  " + _t("change")
	_rebind_button = null
	_set_status("%s: %s" % [action, OS.get_keycode_string(code)])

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

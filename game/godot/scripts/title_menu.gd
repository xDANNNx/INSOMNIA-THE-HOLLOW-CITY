extends Control
## Non-canonical front-end shell. Story begins only after New Game.

const BG := Color("#253237")
const PANEL := Color("#253237")
const EDGE := Color("#5C6B73")
const LIGHT := Color("#D8E2DC")
const MID := Color("#9DB4C0")
const SHADOW := Color("#5C6B73")

var new_game_button: Button
var continue_button: Button
var settings_button: Button
var quit_button: Button
var status_label: Label

func _ready() -> void:
	call_deferred("_initialize_screen")

func _initialize_screen() -> void:
	_build_screen()
	_refresh_localized_text()
	if not LocalizationManager.locale_changed.is_connected(_refresh_localized_text):
		LocalizationManager.locale_changed.connect(_refresh_localized_text)
	continue_button.disabled = not SaveManager.has_compatible_save()
	if continue_button.disabled:
		continue_button.tooltip_text = LocalizationManager.get_text("no_compatible_checkpoint", "No compatible checkpoint was found.")

func _build_screen() -> void:
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var skyline := TextureRect.new()
	skyline.texture = load("res://insomnia_ui/skyline.png") as Texture2D
	skyline.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	skyline.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	skyline.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	skyline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	skyline.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	skyline.offset_top = -150.0
	skyline.modulate = Color(0.55, 0.65, 0.72, 0.75)
	add_child(skyline)

	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(390, 320)
	frame.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	frame.offset_left = -195.0
	frame.offset_top = -160.0
	frame.offset_right = 195.0
	frame.offset_bottom = 160.0
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.043, 0.075, 0.118, 0.94)
	panel_style.border_color = EDGE
	panel_style.set_border_width_all(2)
	panel_style.set_content_margin_all(24)
	frame.add_theme_stylebox_override("panel", panel_style)
	add_child(frame)

	var layout := VBoxContainer.new()
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", 6)
	frame.add_child(layout)

	var eyebrow := Label.new()
	eyebrow.text = "A PSYCHOLOGICAL THRILLER"
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.add_theme_font_size_override("font_size", 9)
	eyebrow.add_theme_color_override("font_color", MID)
	layout.add_child(eyebrow)

	var title := Label.new()
	title.text = "INSOMNIA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	if TypographyManager.terminal_font != null:
		title.add_theme_font_override("font", TypographyManager.terminal_font)
	title.add_theme_color_override("font_color", LIGHT)
	layout.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "THE HOLLOW CITY"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", MID)
	layout.add_child(subtitle)

	var divider := ColorRect.new()
	divider.custom_minimum_size.y = 1
	divider.color = EDGE
	layout.add_child(divider)

	new_game_button = _make_button("")
	new_game_button.pressed.connect(_start_new_game)
	layout.add_child(new_game_button)

	continue_button = _make_button("")
	continue_button.pressed.connect(_continue_game)
	layout.add_child(continue_button)

	settings_button = _make_button("")
	settings_button.pressed.connect(_open_settings)
	layout.add_child(settings_button)

	quit_button = _make_button("")
	quit_button.pressed.connect(func(): get_tree().quit())
	layout.add_child(quit_button)

	status_label = Label.new()
	status_label.text = "WASD / ARROWS  ·  E INTERACT  ·  ESC SETTINGS"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 8)
	status_label.add_theme_color_override("font_color", SHADOW)
	layout.add_child(status_label)
	new_game_button.grab_focus()

func _refresh_localized_text(_locale: String = "") -> void:
	if not is_instance_valid(new_game_button):
		return
	new_game_button.text = LocalizationManager.get_text("new_game", "NEW GAME")
	continue_button.text = LocalizationManager.get_text("continue", "CONTINUE")
	settings_button.text = LocalizationManager.get_text("settings", "SETTINGS")
	quit_button.text = LocalizationManager.get_text("quit", "QUIT")
	if continue_button.disabled:
		continue_button.tooltip_text = LocalizationManager.get_text("no_compatible_checkpoint", "No compatible checkpoint was found.")
	status_label.text = LocalizationManager.get_text("title_controls_hint", "WASD / ARROWS · E INTERACT · SHIFT SPRINT · ESC SETTINGS")

func _make_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 34)
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 11)
	button.add_theme_color_override("font_color", LIGHT)
	button.add_theme_color_override("font_hover_color", LIGHT)
	button.add_theme_color_override("font_pressed_color", MID)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#253237")
	normal.border_color = EDGE
	normal.set_border_width_all(1)
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = Color("#5C6B73")
	button.add_theme_stylebox_override("hover", hover)
	var pressed := normal.duplicate()
	pressed.bg_color = Color("#253237")
	button.add_theme_stylebox_override("pressed", pressed)
	return button

func _start_new_game() -> void:
	GameState.reset_new_game()
	var error := get_tree().change_scene_to_file("res://scenes/intro_cinematic.tscn")
	if error != OK:
		status_label.text = "COULD NOT START THE GAME  /  " + error_string(error)

func _continue_game() -> void:
	if not SaveManager.has_compatible_save():
		continue_button.disabled = true
		status_label.text = "NO COMPATIBLE CHECKPOINT"
		return
	if not SaveManager.load_game():
		status_label.text = "SAVE COULD NOT BE LOADED"
		return
	status_label.text = "RESTORING CHECKPOINT..."

func _open_settings() -> void:
	var packed := load("res://scenes/settings_menu.tscn") as PackedScene
	if packed == null:
		status_label.text = "SETTINGS MENU IS UNAVAILABLE"
		return
	var menu := packed.instantiate()
	var overlay := CanvasLayer.new()
	overlay.layer = 90
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child(overlay)
	menu.tree_exited.connect(overlay.queue_free)
	overlay.add_child(menu)

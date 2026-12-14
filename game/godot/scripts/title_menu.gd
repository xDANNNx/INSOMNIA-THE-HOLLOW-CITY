extends Control
## Non-canonical front-end shell. Story begins only after New Game.

const BG := Color("#10191D")
const PANEL := Color("#1C2A30")
const EDGE := Color("#5C6B73")
const LIGHT := Color("#D8E2DC")
const MID := Color("#9DB4C0")
const SHADOW := Color("#5C6B73")

var continue_button: Button
var status_label: Label

func _ready() -> void:
	_build_screen()
	continue_button.disabled = not SaveManager.has_compatible_save()
	if continue_button.disabled:
		continue_button.tooltip_text = "No compatible checkpoint was found."

func _build_screen() -> void:
	var background := ColorRect.new()
	background.color = BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(390, 320)
	frame.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	frame.size = Vector2(390, 320)
	frame.position = Vector2(-195, -160)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = PANEL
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

	var new_game := _make_button("NEW GAME")
	new_game.pressed.connect(_start_new_game)
	layout.add_child(new_game)

	continue_button = _make_button("CONTINUE")
	continue_button.pressed.connect(_continue_game)
	layout.add_child(continue_button)

	var settings := _make_button("SETTINGS")
	settings.pressed.connect(_open_settings)
	layout.add_child(settings)

	var quit := _make_button("QUIT")
	quit.pressed.connect(func(): get_tree().quit())
	layout.add_child(quit)

	status_label = Label.new()
	status_label.text = "WASD / ARROWS  ·  E INTERACT  ·  ESC SETTINGS"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 8)
	status_label.add_theme_color_override("font_color", SHADOW)
	layout.add_child(status_label)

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
	hover.bg_color = Color("#34454A")
	button.add_theme_stylebox_override("hover", hover)
	var pressed := normal.duplicate()
	pressed.bg_color = Color("#182326")
	button.add_theme_stylebox_override("pressed", pressed)
	return button

func _start_new_game() -> void:
	GameState.reset_new_game()
	var error := get_tree().change_scene_to_file("res://scenes/chapter_01_apartment.tscn")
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
	get_tree().root.add_child(menu)

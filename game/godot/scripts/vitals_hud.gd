extends CanvasLayer
## Persistent pixel-noir vitals HUD shared by every campaign scene.

const LIGHT := Color("#D8E2DC")
const MID := Color("#9DB4C0")
const SHADOW := Color("#5C6B73")
const LOW_HEALTH := Color("#D8E2DC")

var _player: PlayerController
var _health_bar: ProgressBar
var _stamina_bar: ProgressBar
var _health_value: Label
var _stamina_value: Label
var _status_label: Label
var _insomnia_bar: ProgressBar
var _insomnia_value: Label
var _status_timer := 0.0

func _ready() -> void:
	layer = 15
	get_tree().node_added.connect(_on_node_added)
	get_tree().root.child_entered_tree.connect(_on_scene_changed, CONNECT_DEFERRED)
	call_deferred("_initialize_hud")

func _initialize_hud() -> void:
	_build_hud()
	_update_scene_visibility(get_tree().current_scene)
	if not LocalizationManager.locale_changed.is_connected(_on_locale_changed):
		LocalizationManager.locale_changed.connect(_on_locale_changed)
	var existing := get_tree().get_first_node_in_group("player")
	if existing is PlayerController:
		_bind_player(existing)

func _on_scene_changed(_child: Node) -> void:
	_update_scene_visibility(get_tree().current_scene)

func _update_scene_visibility(scene: Node) -> void:
	if scene == null:
		visible = true
		return
	var scene_name := scene.scene_file_path.get_file().get_basename().to_lower()
	visible = scene_name not in ["title_menu", "mainmenu", "intro_cinematic"]

func _on_locale_changed(_locale: String) -> void:
	# Recreate only the presentation layer; the player binding remains intact.
	for child in get_children():
		remove_child(child)
		child.queue_free()
	call_deferred("_rebuild_localized_hud")


func _rebuild_localized_hud() -> void:
	_build_hud()
	if is_instance_valid(_player):
		_on_health_changed(_player.health, PlayerController.MAX_HEALTH)
		_on_stamina_changed(_player.stamina, PlayerController.MAX_STAMINA)


func _process(delta: float) -> void:
	if _status_timer > 0.0:
		_status_timer = maxf(0.0, _status_timer - delta)
		if _status_timer <= 0.0 and is_instance_valid(_status_label):
			_status_label.visible = false

func _on_node_added(node: Node) -> void:
	if node is PlayerController:
		call_deferred("_bind_player", node)
		call_deferred("_update_scene_visibility", get_tree().current_scene)

func _bind_player(candidate: PlayerController) -> void:
	if not is_instance_valid(candidate) or candidate.is_queued_for_deletion():
		return
	if _player == candidate:
		return
	if is_instance_valid(_player):
		if _player.health_changed.is_connected(_on_health_changed):
			_player.health_changed.disconnect(_on_health_changed)
		if _player.stamina_changed.is_connected(_on_stamina_changed):
			_player.stamina_changed.disconnect(_on_stamina_changed)
		if _player.damaged.is_connected(_on_damaged):
			_player.damaged.disconnect(_on_damaged)
	_player = candidate
	_player.health_changed.connect(_on_health_changed)
	_player.stamina_changed.connect(_on_stamina_changed)
	_player.damaged.connect(_on_damaged)
	_on_health_changed(_player.health, PlayerController.MAX_HEALTH)
	_on_stamina_changed(_player.stamina, PlayerController.MAX_STAMINA)

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var panel := PanelContainer.new()
	root.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 8
	panel.offset_right = -8
	panel.offset_top = -24
	panel.offset_bottom = -4
	panel.custom_minimum_size = Vector2(0, 20)
	panel.add_theme_stylebox_override("panel", _panel_style())

	var stack := HBoxContainer.new()
	stack.add_theme_constant_override("separation", 4)
	stack.layout_direction = Control.LAYOUT_DIRECTION_RTL if LocalizationManager.is_rtl() else Control.LAYOUT_DIRECTION_LTR
	panel.add_child(stack)

	var health_row := HBoxContainer.new()
	health_row.add_theme_constant_override("separation", 7)
	stack.add_child(health_row)
	_add_icon(health_row, "health")
	var health_caption := _make_caption(LocalizationManager.get_text("health", "HEALTH"))
	health_row.add_child(health_caption)
	_health_bar = _make_bar(Color("#9DB4C0"))
	health_row.add_child(_health_bar)
	_health_value = _make_value()
	health_row.add_child(_health_value)

	var stamina_row := HBoxContainer.new()
	stamina_row.add_theme_constant_override("separation", 7)
	stack.add_child(stamina_row)
	_add_icon(stamina_row, "stamina")
	var stamina_caption := _make_caption(LocalizationManager.get_text("stamina", "STAMINA"))
	stamina_row.add_child(stamina_caption)
	_stamina_bar = _make_bar(MID)
	stamina_row.add_child(_stamina_bar)
	_stamina_value = _make_value()
	stamina_row.add_child(_stamina_value)

	var insomnia_row := HBoxContainer.new()
	insomnia_row.add_theme_constant_override("separation", 7)
	stack.add_child(insomnia_row)
	_add_icon(insomnia_row, "insomnia")
	insomnia_row.add_child(_make_caption(LocalizationManager.get_text("insomnia", "INSOMNIA")))
	_insomnia_bar = _make_bar(MID)
	insomnia_row.add_child(_insomnia_bar)
	_insomnia_value = _make_value()
	insomnia_row.add_child(_insomnia_value)
	_update_insomnia(GameState.values.get("Insomnia", 0.0))
	if not GameState.state_changed.is_connected(_on_game_state_changed):
		GameState.state_changed.connect(_on_game_state_changed)

	_status_label = Label.new()
	_status_label.position = Vector2(8, 314)
	_status_label.add_theme_font_size_override("font_size", 9)
	_status_label.add_theme_color_override("font_color", LOW_HEALTH)
	_status_label.text = LocalizationManager.get_text("injury_reported", "INJURY REPORTED")
	_status_label.visible = false
	root.add_child(_status_label)

func _add_icon(row: HBoxContainer, key: String) -> void:
	var icon := TextureRect.new()
	icon.texture = load("res://insomnia_ui/icons/" + key + ".png") as Texture2D
	icon.custom_minimum_size = Vector2(10, 10)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	row.add_child(icon)

func _make_caption(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.custom_minimum_size.x = 32
	label.add_theme_font_size_override("font_size", 8)
	label.add_theme_color_override("font_color", LIGHT)
	return label

func _make_value() -> Label:
	var label := Label.new()
	label.custom_minimum_size.x = 21
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.add_theme_font_size_override("font_size", 8)
	label.add_theme_color_override("font_color", LIGHT)
	return label

func _make_bar(fill_color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(42, 7)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.show_percentage = false
	var background := StyleBoxFlat.new()
	background.bg_color = Color("#253237")
	background.set_border_width_all(1)
	background.border_color = SHADOW
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	bar.add_theme_stylebox_override("background", background)
	bar.add_theme_stylebox_override("fill", fill)
	return bar

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#253237")
	style.border_color = SHADOW
	style.set_border_width_all(1)
	style.set_content_margin_all(4)
	style.set_corner_radius_all(1)
	return style

func _on_health_changed(current: float, maximum: float) -> void:
	if not is_instance_valid(_health_bar):
		return
	_health_bar.max_value = maximum
	_health_bar.value = current
	_health_value.text = "%d" % roundi(current)
	var fill := StyleBoxFlat.new()
	fill.bg_color = LOW_HEALTH if current <= maximum * 0.25 else Color("#9DB4C0")
	_health_bar.add_theme_stylebox_override("fill", fill)

func _on_stamina_changed(current: float, maximum: float) -> void:
	if not is_instance_valid(_stamina_bar):
		return
	_stamina_bar.max_value = maximum
	_stamina_bar.value = current
	_stamina_value.text = "%d" % roundi(current)

func _on_damaged(_amount: float) -> void:
	if not is_instance_valid(_status_label):
		return
	_status_label.visible = true
	_status_timer = 1.5

func _on_game_state_changed() -> void:
	_update_insomnia(GameState.values.get("Insomnia", 0.0))

func _update_insomnia(value: Variant) -> void:
	if not is_instance_valid(_insomnia_bar) or not is_instance_valid(_insomnia_value):
		return
	var level := clampf(float(value), 0.0, 100.0)
	_insomnia_bar.value = level
	_insomnia_value.text = "%d" % roundi(level)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("#9DB4C0") if level < 50.0 else MID if level < 75.0 else Color("#D8E2DC")
	_insomnia_bar.add_theme_stylebox_override("fill", fill)

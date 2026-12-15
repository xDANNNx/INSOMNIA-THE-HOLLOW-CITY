extends CanvasLayer
## Reusable evidence and objective journal. Toggle with the case_file input action.

var panel: PanelContainer
var content_box: VBoxContainer
var inventory_list: VBoxContainer
var visible_state := false

func _ready() -> void:
	layer = 20
	call_deferred("_initialize_ui")

func _initialize_ui() -> void:
	_build_ui()
	visible = false
	if not LocalizationManager.locale_changed.is_connected(_on_locale_changed):
		LocalizationManager.locale_changed.connect(_on_locale_changed)
	if not GameState.state_changed.is_connected(refresh):
		GameState.state_changed.connect(refresh)
	if not QuestManager.quest_updated.is_connected(_on_quest_updated):
		QuestManager.quest_updated.connect(_on_quest_updated)
	if not QuestManager.quest_started.is_connected(_on_quest_updated):
		QuestManager.quest_started.connect(_on_quest_updated)
	if not QuestManager.quest_completed.is_connected(_on_quest_updated):
		QuestManager.quest_completed.connect(_on_quest_updated)
	refresh()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("case_file"):
		var scene := get_tree().current_scene
		if is_instance_valid(scene) and scene.has_method("reserves_case_file_action") and bool(scene.call("reserves_case_file_action")):
			visible_state = false
			visible = false
			return
		visible_state = not visible_state
		visible = visible_state
		if visible_state:
			refresh()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause") and visible_state:
		visible_state = false
		visible = false
		get_viewport().set_input_as_handled()

func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.layout_direction = Control.LAYOUT_DIRECTION_RTL if LocalizationManager.is_rtl() else Control.LAYOUT_DIRECTION_LTR
	backdrop.color = Color("#253237")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(backdrop)
	var panel_art := TextureRect.new()
	panel_art.name = "JournalAssetPanel"
	panel_art.texture = load("res://insomnia_hollow_city_assets_godot48/assets/ui/ui_investigation_journal.png")
	panel_art.position = Vector2(50, 25)
	panel_art.size = Vector2(540, 310)
	panel_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	panel_art.stretch_mode = TextureRect.STRETCH_SCALE
	panel_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.add_child(panel_art)

	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-270, -155)
	panel.size = Vector2(540, 310)
	panel.add_theme_stylebox_override("panel", _panel_style())
	backdrop.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	panel.add_child(margin)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 22)
	margin.add_child(columns)

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(left)
	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 220
	columns.add_child(right)

	var header := Label.new()
	header.text = LocalizationManager.get_text("case_file_title", "CASE FILE / FIELD JOURNAL")
	header.add_theme_font_size_override("font_size", 17)
	header.add_theme_color_override("font_color", Color("#D8E2DC"))
	left.add_child(header)

	var hint := Label.new()
	hint.text = LocalizationManager.get_text("active_objectives", "ACTIVE OBJECTIVES")
	hint.add_theme_font_size_override("font_size", 10)
	hint.add_theme_color_override("font_color", Color("#9DB4C0"))
	left.add_child(hint)

	content_box = VBoxContainer.new()
	content_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(content_box)

	var evidence_header := Label.new()
	evidence_header.text = LocalizationManager.get_text("collected_evidence", "COLLECTED EVIDENCE")
	evidence_header.add_theme_font_size_override("font_size", 11)
	evidence_header.add_theme_color_override("font_color", Color("#9DB4C0"))
	right.add_child(evidence_header)

	var close_hint := Label.new()
	close_hint.text = LocalizationManager.get_text("close_hint", "I / ESC · CLOSE")
	close_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	close_hint.add_theme_font_size_override("font_size", 9)
	close_hint.add_theme_color_override("font_color", Color("#5C6B73"))
	right.add_child(close_hint)

	var evidence_scroll := ScrollContainer.new()
	evidence_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(evidence_scroll)
	var evidence_list := VBoxContainer.new()
	evidence_list.name = "EvidenceList"
	evidence_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	evidence_scroll.add_child(evidence_list)
	var inventory_header := Label.new()
	inventory_header.text = LocalizationManager.get_text("inventory", "INVENTORY")
	inventory_header.add_theme_font_size_override("font_size", 11)
	inventory_header.add_theme_color_override("font_color", Color("#9DB4C0"))
	right.add_child(inventory_header)
	inventory_list = VBoxContainer.new()
	inventory_list.name = "InventoryList"
	inventory_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(inventory_list)

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.043, 0.075, 0.118, 0.0)
	style.border_color = Color("#5C6B73")
	style.set_border_width_all(2)
	style.set_corner_radius_all(2)
	return style

func _on_quest_updated(_quest_id: String = "") -> void:
	refresh()


func _on_locale_changed(_locale: String) -> void:
	# Rebuild static labels so the journal follows the global language selector.
	for child in get_children():
		remove_child(child)
		child.queue_free()
	call_deferred("_rebuild_localized_ui")


func _rebuild_localized_ui() -> void:
	_build_ui()
	visible = visible_state
	refresh()

func refresh() -> void:
	if content_box == null:
		return
	for child in content_box.get_children():
		child.queue_free()
	for entry in preload("res://scripts/field_log.gd").entries():
		_add_label(content_box,entry,11,Color("#D8E2DC"))
	var active_ids := QuestManager.get_active_quest_ids()
	if active_ids.is_empty():
		_add_label(content_box, LocalizationManager.get_text("no_active_objectives", "No active objectives."), 12, Color("#9DB4C0"))
	else:
		for quest_id in active_ids:
			var definition := QuestManager.find_quest(quest_id)
			var title := str(definition.get("title", quest_id))
			_add_label(content_box, title, 12, Color("#D8E2DC"))
			var progress := QuestManager.get_quest_progress(quest_id)
			var objectives: Dictionary = progress.get("objectives", {})
			for objective_id in objectives:
				var mark := "[x]" if bool(objectives[objective_id]) else "[ ]"
				_add_label(content_box, "%s %s" % [mark, str(objective_id).replace("_", " ")], 10, Color("#9DB4C0"))
	var evidence_list := get_node_or_null("PanelContainer/MarginContainer/HBoxContainer/VBoxContainer2/ScrollContainer/EvidenceList")
	if evidence_list == null:
		evidence_list = _find_evidence_list()
	if evidence_list == null:
		return
	for child in evidence_list.get_children():
		child.queue_free()
	if GameState.evidence_records.is_empty():
		_add_label(evidence_list, LocalizationManager.get_text("no_evidence", "No evidence collected."), 10, Color("#5C6B73"))
	else:
		for record in GameState.evidence_records:
			_add_evidence_row(evidence_list, str(record.get("title", record.get("id", "Evidence"))))
			var description := str(record.get("description", ""))
			if not description.is_empty():
				_add_label(evidence_list, description, 9, Color("#9DB4C0"))
	var tapes: Dictionary = preload("res://scripts/city_echoes.gd").TAPES
	var arabic: bool = SettingsManager.get_setting("interface_language") == "ar"
	var found: Array = tapes.keys().filter(func(id): return GameState.puzzle_flags.has("echo_"+id))
	if not found.is_empty():
		_add_label(evidence_list, ("%s  %d / %d" % [("\u0635\u062f\u0649" if arabic else "CITY ECHOES"),found.size(),tapes.size()]),11,Color("#D8E2DC"))
		for id in found:
			_add_label(evidence_list, str(tapes[id][3 if arabic else 2]),10,Color("#D8E2DC"))
	if inventory_list == null or not is_instance_valid(inventory_list):
		inventory_list = _find_named_list("InventoryList")
	if inventory_list == null:
		return
	for child in inventory_list.get_children():
		child.queue_free()
	if GameState.inventory_items.is_empty():
		_add_label(inventory_list, LocalizationManager.get_text("inventory_empty", "No field items."), 9, Color("#5C6B73"))
	else:
		for item_id in GameState.inventory_items:
			var icon_file := "item_clue_key.png" if item_id.contains("key") else "item_clue_notebook.png"
			_add_evidence_row(inventory_list, item_id.replace("_", " ").capitalize(), icon_file)

func _add_evidence_row(parent: Node, title: String, icon_file: String = "item_clue_notebook.png") -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	var icon := TextureRect.new()
	icon.texture = load("res://insomnia_ui/icons/key.png" if "key" in icon_file else "res://insomnia_ui/icons/folder.png")
	icon.custom_minimum_size = Vector2(15, 15)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var label := Label.new()
	label.text = title
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", Color("#D8E2DC"))
	row.add_child(label)
	parent.add_child(row)

func _find_named_list(target_name: String) -> VBoxContainer:
	if panel == null:
		return null
	var stack: Array[Node] = [panel]
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		if current is VBoxContainer and current.name == target_name:
			return current
		for child in current.get_children():
			stack.append(child)
	return null

func _find_evidence_list() -> VBoxContainer:
	if panel == null:
		return null
	var stack: Array[Node] = [panel]
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		if current is VBoxContainer and current.name == "EvidenceList":
			return current
		for child in current.get_children():
			stack.append(child)
	return null

func _add_label(parent: Node, value: String, font_size: int, color: Color) -> void:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)

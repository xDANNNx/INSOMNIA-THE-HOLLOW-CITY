extends Node
## Data-driven dialogue and choice presentation shared by all chapters.

signal dialogue_completed(dialogue_id: String)
signal choice_resolved(choice_id: String, option_id: String)

var _active_dialogue: Dictionary = {}
var _active_choice: Dictionary = {}
var _line_index := 0
var _layer: CanvasLayer
var _panel: PanelContainer
var _speaker: Label
var _body: RichTextLabel
var _advance_button: Button
var _choice_box: VBoxContainer

func _ready() -> void:
	call_deferred("_build_ui")

func _build_ui() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 20
	get_tree().root.add_child(_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(root)
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.04
	_panel.anchor_right = 0.96
	_panel.anchor_top = 0.65
	_panel.anchor_bottom = 0.97
	_panel.visible = false
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 8)
	_panel.add_child(layout)
	_speaker = Label.new()
	_speaker.add_theme_color_override("font_color", Color("#9DB4C0"))
	layout.add_child(_speaker)
	_body = RichTextLabel.new()
	_body.fit_content = true
	_body.scroll_active = false
	_body.bbcode_enabled = false
	_body.add_theme_color_override("default_color", Color("#D8E2DC"))
	layout.add_child(_body)
	_choice_box = VBoxContainer.new()
	layout.add_child(_choice_box)
	_advance_button = Button.new()
	_advance_button.text = LocalizationManager.get_text("continue", "Continue")
	_advance_button.pressed.connect(advance)
	layout.add_child(_advance_button)
	if not LocalizationManager.locale_changed.is_connected(_on_locale_changed):
		LocalizationManager.locale_changed.connect(_on_locale_changed)


func _on_locale_changed(_locale: String) -> void:
	if is_instance_valid(_advance_button):
		_advance_button.text = LocalizationManager.get_text("continue", "Continue")

func start_dialogue(dialogue_id: String) -> bool:
	var entry := _find_dialogue(dialogue_id)
	if entry.is_empty():
		push_warning("Dialogue not found: %s" % dialogue_id)
		return false
	_active_dialogue = entry
	_active_choice = {}
	_line_index = 0
	_panel.visible = true
	_choice_box.visible = false
	_advance_button.visible = true
	_render_line()
	return true

func start_choice(choice_id: String) -> bool:
	for choice in ContentDatabase.dialogue_and_quests.get("choices", []):
		if str(choice.get("id", "")) == choice_id:
			_active_choice = choice
			_active_dialogue = {}
			_panel.visible = true
			_choice_box.visible = true
			_advance_button.visible = false
			_speaker.text = LocalizationManager.get_text("choice", "CHOICE")
			_body.text = str(choice.get("prompt", ""))
			_clear_choices()
			for option in choice.get("options", []):
				var button := Button.new()
				button.text = str(option.get("label", option.get("id", "Select")))
				button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				button.pressed.connect(_on_choice_selected.bind(option))
				_choice_box.add_child(button)
			return true
	push_warning("Choice not found: %s" % choice_id)
	return false

func advance() -> void:
	if _active_dialogue.is_empty():
		return
	_line_index += 1
	var lines: Array = _active_dialogue.get("lines", [])
	if _line_index >= lines.size():
		var completed_id := str(_active_dialogue.get("id", ""))
		_apply_completion(_active_dialogue.get("on_complete", []))
		close()
		dialogue_completed.emit(completed_id)
		return
	_render_line()

func close() -> void:
	VoiceManager.stop_voice()
	_panel.visible = false
	_active_dialogue.clear()
	_active_choice.clear()
	_clear_choices()

func _render_line() -> void:
	var lines: Array = _active_dialogue.get("lines", [])
	if _line_index < 0 or _line_index >= lines.size():
		close()
		return
	var line: Dictionary = lines[_line_index]
	_speaker.text = str(line.get("speaker", ""))
	_body.visible = bool(SettingsManager.get_setting("subtitles", true))
	_body.add_theme_font_size_override("normal_font_size", roundi(16.0 * float(SettingsManager.get_setting("subtitle_size", 100)) / 100.0))
	_body.text = LocalizationManager.get_dialogue_text(str(_active_dialogue.get("id", "")), _line_index, str(line.get("text", "")))
	VoiceManager.play_dialogue_line(str(_active_dialogue.get("id", "")), _line_index, str(line.get("speaker", "")))

func _find_dialogue(dialogue_id: String) -> Dictionary:
	for entry in ContentDatabase.dialogue_and_quests.get("dialogueGroups", []):
		if str(entry.get("id", "")) == dialogue_id:
			return entry
	for chapter in ContentDatabase.dialogue_and_quests.get("chapters", []):
		for entry in chapter.get("dialogues", []):
			if str(entry.get("id", "")) == dialogue_id:
				return entry
	return {}

func _on_choice_selected(option: Dictionary) -> void:
	var resolved_choice_id := str(_active_choice.get("id", ""))
	var resolved_option_id := str(option.get("id", ""))
	_apply_effects(option.get("effects", {}), true)
	if resolved_choice_id == "C01_REPORT_CHOICE":
		QuestManager.complete_objective("Q01_OMNICORP_REPORT", "choose_forge_or_refuse")
	close()
	choice_resolved.emit(resolved_choice_id, resolved_option_id)

func _apply_completion(effects: Variant) -> void:
	if effects is Array:
		for effect in effects:
			if not effect is Dictionary:
				continue
			if effect.has("set"):
				GameState.set_value(str(effect["set"]), effect.get("value"))
			elif effect.has("start_quest"):
				QuestManager.start_quest(str(effect["start_quest"]))
	elif effects is Dictionary:
		_apply_effects(effects, true)

func _apply_effects(effects: Dictionary, additive: bool = false) -> void:
	for key in effects:
		var value: Variant = effects[key]
		if additive and (value is int or value is float):
			value = float(GameState.values.get(key, 0)) + float(value)
		GameState.set_value(str(key), value)

func _clear_choices() -> void:
	for child in _choice_box.get_children():
		child.queue_free()

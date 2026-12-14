extends Node
## Shared cinematic dialogue presentation: animated entrance, speaker identity and typewriter reveal.

signal dialogue_completed(dialogue_id: String)
signal choice_resolved(choice_id: String, option_id: String)

const LIGHT := Color("#D8E2DC")
const MID := Color("#9DB4C0")
const DEEP := Color("#253237")
const SPEAKER_COLORS := {
	"Alex": Color("#9DB4C0"),
	"Kai": Color("#D8E2DC"),
	"Maya": Color("#D8E2DC"),
	"Vance": Color("#9DB4C0"),
	"Cross": Color("#D8E2DC"),
	"Marcus": Color("#9DB4C0"),
	"Henderson": Color("#9DB4C0"),
	"Narrator": Color("#9DB4C0")
}

var _active_dialogue: Dictionary = {}
var _active_choice: Dictionary = {}
var _line_index := 0
var _layer: CanvasLayer
var _panel: PanelContainer
var _speaker: Label
var _body: RichTextLabel
var _advance_button: Button
var _choice_box: VBoxContainer
var _portrait: PanelContainer
var _portrait_mark: Label
var _portrait_image: TextureRect
var _root: Control
var _portrait_cache: Dictionary = {}
var _typing := false
var _type_accumulator := 0.0
var _panel_tween: Tween

func _ready() -> void:
	_build_ui()

func _process(delta: float) -> void:
	if not _typing or not is_instance_valid(_body):
		return
	_type_accumulator += delta * 42.0
	var reveal_to := mini(_body.get_total_character_count(), int(_type_accumulator))
	_body.visible_characters = reveal_to
	if reveal_to >= _body.get_total_character_count():
		_finish_typing()

func _build_ui() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 100
	add_child(_layer)
	_root = Control.new()
	_layer.add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bottom := VBoxContainer.new()
	_root.add_child(bottom)
	bottom.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bottom.offset_left = 24
	bottom.offset_right = -24
	bottom.offset_top = 8
	bottom.offset_bottom = -24
	bottom.alignment = BoxContainer.ALIGNMENT_END
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel = PanelContainer.new()
	_panel.visible = false
	_panel.modulate.a = 0.0
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.z_index = 100
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = DEEP
	panel_style.border_color = LIGHT
	panel_style.set_border_width_all(1)
	panel_style.set_content_margin_all(12)
	panel_style.corner_radius_top_left = 2
	panel_style.corner_radius_top_right = 2
	_panel.add_theme_stylebox_override("panel", panel_style)
	bottom.add_child(_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 7)
	_panel.add_child(layout)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	layout.add_child(header)
	_portrait = PanelContainer.new()
	_portrait.custom_minimum_size = Vector2(46, 46)
	var portrait_style := StyleBoxFlat.new()
	portrait_style.bg_color = DEEP
	portrait_style.border_color = MID
	portrait_style.set_border_width_all(1)
	_portrait.add_theme_stylebox_override("panel", portrait_style)
	header.add_child(_portrait)
	_portrait_mark = Label.new()
	_portrait_mark.text = "?"
	_portrait_mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_portrait_mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_portrait_mark.add_theme_font_size_override("font_size", 18)
	_portrait_mark.add_theme_color_override("font_color", LIGHT)
	_portrait.add_child(_portrait_mark)
	_portrait_image = TextureRect.new()
	_portrait_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait_image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_image.hide()
	_portrait.add_child(_portrait_image)
	var speaker_column := VBoxContainer.new()
	speaker_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speaker_column.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_child(speaker_column)
	_speaker = Label.new()
	_speaker.add_theme_font_size_override("font_size", 12)
	_speaker.add_theme_color_override("font_color", MID)
	speaker_column.add_child(_speaker)
	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 1
	rule.color = Color("#5C6B73")
	speaker_column.add_child(rule)
	_body = RichTextLabel.new()
	_body.fit_content = false
	_body.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.scroll_active = true
	_body.scroll_following_visible_characters = true
	_body.bbcode_enabled = false
	_body.custom_minimum_size.y = 80
	_body.add_theme_constant_override("line_separation", 3)
	_body.add_theme_color_override("default_color", LIGHT)
	_body.add_theme_font_size_override("normal_font_size", 15)
	layout.add_child(_body)
	_choice_box = VBoxContainer.new()
	_choice_box.add_theme_constant_override("separation", 5)
	layout.add_child(_choice_box)
	_advance_button = Button.new()
	_advance_button.text = LocalizationManager.get_text("continue", "Continue")
	_advance_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_advance_button.custom_minimum_size.y = 24
	_advance_button.pressed.connect(advance)
	layout.add_child(_advance_button)
	if not LocalizationManager.locale_changed.is_connected(_on_locale_changed):
		LocalizationManager.locale_changed.connect(_on_locale_changed)
	_on_locale_changed(LocalizationManager.current_locale)

func _on_locale_changed(_locale: String) -> void:
	_root.layout_direction = Control.LAYOUT_DIRECTION_RTL if LocalizationManager.is_rtl() else Control.LAYOUT_DIRECTION_LTR
	if is_instance_valid(_advance_button):
		_advance_button.text = "…" if _typing else LocalizationManager.get_text("continue", "Continue")

func _set_portrait(speaker_name: String) -> void:
	var key := speaker_name.strip_edges().split(" ")[0]
	if key in ["Alex", "Kai", "Maya", "Vance", "Cross", "Marcus", "Henderson", "Hollow"]:
		if not _portrait_cache.has(key):
			_portrait_cache[key] = load("res://insomnia_ui/portraits/" + key + ".png") as Texture2D
		_portrait_image.texture = _portrait_cache[key] as Texture2D
	else:
		_portrait_image.texture = null
	_portrait_image.visible = _portrait_image.texture != null
	_portrait_mark.visible = not _portrait_image.visible

func _configure_text(value: String) -> void:
	# The text language is independent of the interface language. Detect Arabic
	# fallback text too, since not every canonical line has a translation.
	var rtl := false
	for character in value:
		var code: int = character.unicode_at(0)
		if code >= 0x0600 and code <= 0x06FF:
			rtl = true
			break
	_body.layout_direction = Control.LAYOUT_DIRECTION_RTL if rtl else Control.LAYOUT_DIRECTION_LTR
	_body.text_direction = Control.TEXT_DIRECTION_RTL if rtl else Control.TEXT_DIRECTION_LTR
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if rtl else HORIZONTAL_ALIGNMENT_LEFT
	var font := TypographyManager.dialogue_font(rtl)
	if font != null:
		_body.add_theme_font_override("normal_font", font)
	_body.text = value
	_body.scroll_to_line(0)

func start_dialogue(dialogue_id: String) -> bool:
	if is_presenting():
		return str(_active_dialogue.get("id", "")) == dialogue_id
	var entry := _find_dialogue(dialogue_id)
	if entry.is_empty():
		push_warning("Dialogue not found: %s" % dialogue_id)
		return false
	_active_dialogue = entry.duplicate(true)
	_active_choice = {}
	_line_index = 0
	_panel.visible = true
	_choice_box.visible = false
	_advance_button.visible = true
	_play_panel_entrance()
	_render_line()
	_focus_if_visible.call_deferred(_advance_button)
	return true

func start_choice(choice_id: String) -> bool:
	if is_presenting():
		return str(_active_choice.get("id", "")) == choice_id
	for choice in ContentDatabase.dialogue_and_quests.get("choices", []):
		if str(choice.get("id", "")) == choice_id:
			_active_choice = choice.duplicate(true)
			VoiceManager.stop_voice()
			_typing = false
			_active_dialogue = {}
			_panel.visible = true
			_choice_box.visible = true
			_advance_button.visible = false
			_speaker.text = LocalizationManager.get_text("choice", "CHOICE")
			_speaker.remove_theme_font_override("font")
			_body.show()
			_body.add_theme_font_size_override("normal_font_size", 15)
			_configure_text(LocalizationManager.get_choice_text(choice_id, "prompt", str(choice.get("prompt", ""))))
			_body.visible_characters = -1
			_portrait_mark.text = "?"
			_set_portrait("")
			_clear_choices()
			for option in choice.get("options", []):
				var button := Button.new()
				button.text = LocalizationManager.get_choice_text(choice_id, str(option.get("id", "")), str(option.get("label", "Select")))
				button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				button.custom_minimum_size.y = 26
				button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				button.pressed.connect(_on_choice_selected.bind(option))
				_choice_box.add_child(button)
			_play_panel_entrance()
			if _choice_box.get_child_count() > 0:
				_focus_if_visible.call_deferred(_choice_box.get_child(0))
			return true
	push_warning("Choice not found: %s" % choice_id)
	return false

func _focus_if_visible(control: Control) -> void:
	if is_instance_valid(control) and control.is_visible_in_tree() and not control.is_queued_for_deletion():
		control.grab_focus()

func _play_panel_entrance() -> void:
	if _panel_tween and _panel_tween.is_running():
		_panel_tween.kill()
	_panel.modulate.a = 0.0
	_panel_tween = create_tween()
	_panel_tween.tween_property(_panel, "modulate:a", 1.0, 0.22)

func advance() -> void:
	if _active_dialogue.is_empty():
		return
	if _typing:
		_body.visible_characters = -1
		_finish_typing()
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

func _finish_typing() -> void:
	_typing = false
	if is_instance_valid(_advance_button):
		_advance_button.text = LocalizationManager.get_text("continue", "Continue")

func close() -> void:
	VoiceManager.stop_voice()
	_typing = false
	_panel.visible = false
	_active_dialogue = {}
	_active_choice = {}
	if _panel_tween and _panel_tween.is_running():
		_panel_tween.kill()
	_clear_choices()

func _render_line() -> void:
	var lines: Array = _active_dialogue.get("lines", [])
	if _line_index < 0 or _line_index >= lines.size():
		close()
		return
	var line: Dictionary = lines[_line_index]
	var speaker_name := str(line.get("speaker", ""))
	var speaker_color: Color = SPEAKER_COLORS.get(speaker_name, MID)
	_speaker.text = speaker_name.to_upper()
	if TypographyManager.terminal_font != null:
		_speaker.add_theme_font_override("font", TypographyManager.terminal_font)
	_speaker.add_theme_color_override("font_color", speaker_color)
	_portrait_mark.text = speaker_name.substr(0, 1).to_upper() if not speaker_name.is_empty() else "?"
	_portrait_mark.add_theme_color_override("font_color", speaker_color)
	_set_portrait(speaker_name)
	var portrait_style := StyleBoxFlat.new()
	portrait_style.bg_color = Color("#253237")
	portrait_style.border_color = speaker_color
	portrait_style.set_border_width_all(1)
	_portrait.add_theme_stylebox_override("panel", portrait_style)
	_body.add_theme_font_size_override("normal_font_size", clampi(roundi(15.0 * float(SettingsManager.get_setting("subtitle_size", 100)) / 100.0), 10, 24))
	_configure_text(LocalizationManager.get_dialogue_text(str(_active_dialogue.get("id", "")), _line_index, str(line.get("text", ""))))
	var voice_available := VoiceManager.play_dialogue_line(str(_active_dialogue.get("id", "")), _line_index, speaker_name)
	_body.visible = bool(SettingsManager.get_setting("subtitles", true)) or not voice_available or VoiceManager.playback_language != LocalizationManager.get_voice_language()
	_body.visible_characters = 0 if _body.visible else -1
	_type_accumulator = 0.0
	_typing = _body.visible and _body.get_total_character_count() > 0
	_advance_button.text = LocalizationManager.get_text("continue", "Continue") if not _typing else "…"

func _find_dialogue(dialogue_id: String) -> Dictionary:
	for entry in ContentDatabase.dialogue_and_quests.get("dialogue_groups", []):
		if str(entry.get("id", "")) == dialogue_id:
			return entry
	for chapter in ContentDatabase.dialogue_and_quests.get("chapters", []):
		for entry in chapter.get("dialogues", []):
			if str(entry.get("id", "")) == dialogue_id:
				return entry
	return {}

func _on_choice_selected(option: Dictionary) -> void:
	if _active_choice.is_empty():
		return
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
		_choice_box.remove_child(child)
		child.queue_free()

func is_presenting() -> bool:
	return not _active_dialogue.is_empty() or not _active_choice.is_empty()

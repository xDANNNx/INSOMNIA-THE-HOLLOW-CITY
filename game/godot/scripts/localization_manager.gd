extends Node
## Runtime locale catalog for UI and translated narrative strings.

signal locale_changed(locale: String)

const CATALOG_PATH := "res://data/localization.json"
var catalog: Dictionary = {}
var current_locale := "en"
var subtitle_locale := "en"
var languages: Array = []
var choice_catalog: Dictionary = {}

func _ready() -> void:
	var file := FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if file == null:
		push_error("Localization catalogue is missing.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		catalog = parsed
		languages = catalog.get("languages", [])
	var choice_file := FileAccess.open("res://data/choice_localization.json", FileAccess.READ)
	if choice_file != null:
		var parsed_choices: Variant = JSON.parse_string(choice_file.get_as_text())
		if parsed_choices is Dictionary:
			choice_catalog = parsed_choices
	current_locale = str(SettingsManager.get_setting("interface_language", "en"))
	subtitle_locale = str(SettingsManager.get_setting("subtitle_language", current_locale))
	set_interface_language(current_locale, false)

func get_text(key: String, fallback: String = "") -> String:
	var ui: Dictionary = catalog.get("ui", {}).get(current_locale, {})
	if ui.has(key):
		return str(ui[key])
	var english: Dictionary = catalog.get("ui", {}).get("en", {})
	return str(english.get(key, fallback if not fallback.is_empty() else key))

func get_language_names() -> Array:
	var result: Array = []
	for language in languages:
		result.append(str(language.get("name", language.get("id", ""))))
	return result

func get_language_ids() -> Array:
	var result: Array = []
	for language in languages:
		result.append(str(language.get("id", "")))
	return result

func language_name(locale: String) -> String:
	for language in languages:
		if str(language.get("id", "")) == locale:
			return str(language.get("name", locale))
	return locale

func set_interface_language(locale: String, emit_signal: bool = true) -> void:
	if not catalog.get("ui", {}).has(locale):
		locale = "en"
	current_locale = locale
	if emit_signal:
		locale_changed.emit(current_locale)

func set_subtitle_language(locale: String) -> void:
	if catalog.get("ui", {}).has(locale):
		subtitle_locale = locale

func is_rtl() -> bool:
	return current_locale == "ar"

func get_dialogue_text(dialogue_id: String, line_index: int, fallback: String) -> String:
	var dialogue_catalog: Dictionary = catalog.get("dialogue", {}).get(subtitle_locale, {})
	var dialogue_lines: Dictionary = dialogue_catalog.get(dialogue_id, {})
	var key := str(line_index)
	if dialogue_lines.has(key):
		return str(dialogue_lines[key])
	# Until a translation row is authored, preserve the canonical source line.
	return fallback

func get_voice_language() -> String:
	var selected := str(SettingsManager.get_setting("voice_language", "en"))
	return selected if selected in ["ar", "en"] else "en"

func get_choice_text(choice_id: String, key: String, fallback: String) -> String:
	var entry: Dictionary = choice_catalog.get(subtitle_locale, {}).get(choice_id, {})
	return str(entry.get(key, fallback))

extends Node

func _ready() -> void:
	call_deferred("_run_validation")

func _require(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		get_tree().quit(1)
	return condition

func _run_validation() -> void:
	await get_tree().process_frame
	if not _require(is_instance_valid(DialogueManager._panel), "Missing dialogue panel."):
		return
	if not _require(is_instance_valid(VoiceManager._player), "Missing dialogue audio player."):
		return
	var original: Dictionary = ContentDatabase.dialogue_and_quests.duplicate(true)
	var old_interface := LocalizationManager.current_locale
	var old_subtitle := LocalizationManager.subtitle_locale
	var old_subtitles: Variant = SettingsManager.values.get("subtitles", true)
	LocalizationManager.set_interface_language("en")
	LocalizationManager.set_subtitle_language("ar")
	SettingsManager.values["subtitles"] = true
	if not _require(DialogueManager.start_dialogue("D01_MAYA_CLINIC"), "Canonical opening dialogue missing."):
		return
	if not _require(DialogueManager._panel.visible and DialogueManager._portrait_image.texture != null, "Dialogue portrait or panel missing."):
		return
	if not _require(DialogueManager._body.text_direction == Control.TEXT_DIRECTION_RTL, "Arabic subtitle did not use RTL with an English interface."):
		return
	DialogueManager.advance()
	if not _require(not DialogueManager._typing and DialogueManager._line_index == 0, "First advance did not reveal full line."):
		return
	DialogueManager.advance()
	if not _require(DialogueManager._line_index == 1, "Second advance did not advance line."):
		return
	DialogueManager.close()
	if not _require(DialogueManager.start_dialogue("D01_MAYA_CLINIC"), "Dialogue could not be reopened after close."):
		return
	DialogueManager.close()
	for locale in LocalizationManager.get_language_ids():
		LocalizationManager.set_interface_language(str(locale))
		LocalizationManager.set_subtitle_language(str(locale))
		if not _require(DialogueManager.start_choice("C01_REPORT_CHOICE"), "Canonical choice could not be reopened."):
			return
		if not _require(DialogueManager._choice_box.get_child_count() == 2, "Choice buttons missing or duplicated."):
			return
		if not _require(DialogueManager._body.visible and not DialogueManager._typing, "Choice text hidden or typing."):
			return
		DialogueManager.close()
	if not _require(ContentDatabase.dialogue_and_quests == original, "Closing a dialogue or choice mutated canonical story data."):
		return
	LocalizationManager.set_interface_language(old_interface)
	LocalizationManager.set_subtitle_language(old_subtitle)
	SettingsManager.values["subtitles"] = old_subtitles
	await get_tree().process_frame
	print("Dialogue runtime validation passed: portraits, Arabic shaping direction, typewriter, repeated choices and canonical data integrity.")
	get_tree().quit(0)

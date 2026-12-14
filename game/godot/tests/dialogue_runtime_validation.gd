extends Node

func _ready() -> void:
	call_deferred("_run_validation")

func _run_validation() -> void:
	await get_tree().process_frame
	if not is_instance_valid(DialogueManager._panel):
		push_error("Dialogue UI was not initialized before runtime use.")
		get_tree().quit(1)
		return
	if not is_instance_valid(VoiceManager._player):
		push_error("Dialogue audio player was not initialized before the first line.")
		get_tree().quit(1)
		return
	if not DialogueManager.start_dialogue("D01_MAYA_CLINIC"):
		push_error("Canonical opening dialogue could not be started.")
		get_tree().quit(1)
		return
	if not DialogueManager._panel.visible:
		push_error("Dialogue panel did not become visible.")
		get_tree().quit(1)
		return
	DialogueManager.close()
	print("Dialogue runtime validation passed: UI and audio services initialize before the first canonical dialogue.")
	get_tree().quit(0)

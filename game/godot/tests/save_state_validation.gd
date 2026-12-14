extends SceneTree

const GameStateScript = preload("res://scripts/game_state.gd")


func _initialize() -> void:
	call_deferred("_run_validation")


func _run_validation() -> void:
	var state: Node = GameStateScript.new()
	root.add_child(state)
	await process_frame

	var valid_payload: Dictionary = state.export_save()
	valid_payload["puzzle_flags"] = {
		"CH05_PROGRESS": {"stage": 3, "file_step": 3, "site_entered": true, "device_found": false},
		"CH06_PROGRESS": {"stage": 5, "wave_number": 2, "enemies": [{"x": 120.5, "y": 88.0, "hp": 1, "cooldown": 0.4}]},
		"CH07_PROGRESS": {"stage": 1, "floor_index": 2, "current_floor": 20},
		"CH08_PROGRESS": {"stage": 4, "countdown_seconds": 123.5, "countdown_running": true, "kai_health": 2}
	}
	valid_payload["active_quests"] = {
		"Q_TEST": {
			"status": "active",
			"objectives": {"reach_exit": false}
		}
	}
	if not state.import_save(valid_payload):
		push_error("A valid save payload was rejected.")
		quit(1)
		return
	if not state.active_quests.has("Q_TEST"):
		push_error("Valid active quest progress was not restored.")
		quit(1)
		return
	var restored_ch06: Dictionary = state.puzzle_flags.get("CH06_PROGRESS", {})
	var restored_enemies: Array = restored_ch06.get("enemies", [])
	if restored_enemies.size() != 1 or int(restored_enemies[0].get("hp", 0)) != 1:
		push_error("Nested chapter checkpoint progress was not restored.")
		quit(1)
		return

	state.set_value("Trust_Maya", 73.0)
	state.set_value("Trust_Maya", "invalid")
	if float(state.values.get("Trust_Maya", -1.0)) != 73.0:
		push_error("A value with the wrong runtime type changed game state.")
		quit(1)
		return
	state.set_value("Clues_Collected", 99)
	if int(state.values.get("Clues_Collected", -1)) != 25:
		push_error("Clue count did not clamp to the supported maximum.")
		quit(1)
		return
	state.set_value("CurrentChapter", 99)
	if int(state.values.get("CurrentChapter", -1)) != 8:
		push_error("Current chapter did not clamp to the supported range.")
		quit(1)
		return
	state.set_value("Insomnia", INF)
	if not is_finite(float(state.values.get("Insomnia", INF))):
		push_error("A non-finite runtime value entered game state.")
		quit(1)
		return
	var malformed_payload: Dictionary = valid_payload.duplicate(true)
	malformed_payload["active_quests"]["Q_TEST"]["objectives"]["reach_exit"] = "not-a-boolean"
	if state.import_save(malformed_payload):
		push_error("Malformed objective data was accepted.")
		quit(1)
		return
	if float(state.values.get("Trust_Maya", -1.0)) != 73.0:
		push_error("Rejected save data partially mutated the current game state.")
		quit(1)
		return

	malformed_payload = valid_payload.duplicate(true)
	malformed_payload["evidence_records"] = "invalid-record-list"
	if state.import_save(malformed_payload):
		push_error("Malformed evidence records were accepted.")
		quit(1)
		return

	malformed_payload = valid_payload.duplicate(true)
	malformed_payload["values"]["Clues_Collected"] = 26
	if state.import_save(malformed_payload):
		push_error("Out-of-range clue count was accepted.")
		quit(1)
		return

	malformed_payload = valid_payload.duplicate(true)
	malformed_payload["values"]["CurrentChapter"] = 0
	if state.import_save(malformed_payload):
		push_error("Invalid current chapter was accepted.")
		quit(1)
		return

	print("Save-state validation passed: nested chapter restore, strict value types and ranges, runtime clamping, malformed quest/evidence rejection, and atomic state preservation.")
	quit(0)

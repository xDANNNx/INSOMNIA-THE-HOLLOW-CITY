extends SceneTree

const GameStateScript = preload("res://scripts/game_state.gd")


func _initialize() -> void:
	call_deferred("_run_validation")


func _run_validation() -> void:
	var state: Node = GameStateScript.new()
	root.add_child(state)
	await process_frame

	var valid_payload: Dictionary = state.export_save()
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

	state.set_value("Trust_Maya", 73.0)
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

	print("Save-state validation passed: valid restore, malformed quest rejection, atomic state preservation, and evidence-record rejection.")
	quit(0)

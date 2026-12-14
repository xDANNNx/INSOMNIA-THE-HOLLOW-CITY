extends Node

const GameStateScript = preload("res://scripts/game_state.gd")
const SaveManagerScript = preload("res://scripts/save_manager.gd")
const PlayerControllerScript = preload("res://scripts/player_controller.gd")


func _ready() -> void:
	call_deferred("_run_validation")


func _run_validation() -> void:
	var state: Variant = GameStateScript.new()
	get_tree().root.add_child(state)
	await get_tree().process_frame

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
		get_tree().quit(1)
		return
	if not state.active_quests.has("Q_TEST"):
		push_error("Valid active quest progress was not restored.")
		get_tree().quit(1)
		return
	var restored_ch06: Dictionary = state.puzzle_flags.get("CH06_PROGRESS", {})
	var restored_enemies: Array = restored_ch06.get("enemies", [])
	if restored_enemies.size() != 1 or int(restored_enemies[0].get("hp", 0)) != 1:
		push_error("Nested chapter checkpoint progress was not restored.")
		get_tree().quit(1)
		return

	state.set_value("Trust_Maya", 73.0)
	state.set_value("Trust_Maya", "invalid")
	if float(state.values.get("Trust_Maya", -1.0)) != 73.0:
		push_error("A value with the wrong runtime type changed game state.")
		get_tree().quit(1)
		return
	state.set_value("Clues_Collected", 99)
	if int(state.values.get("Clues_Collected", -1)) != 25:
		push_error("Clue count did not clamp to the supported maximum.")
		get_tree().quit(1)
		return
	state.set_value("CurrentChapter", 99)
	if int(state.values.get("CurrentChapter", -1)) != 8:
		push_error("Current chapter did not clamp to the supported range.")
		get_tree().quit(1)
		return
	state.set_value("Insomnia", INF)
	if not is_finite(float(state.values.get("Insomnia", INF))):
		push_error("A non-finite runtime value entered game state.")
		get_tree().quit(1)
		return
	var malformed_payload: Dictionary = valid_payload.duplicate(true)
	malformed_payload["active_quests"]["Q_TEST"]["objectives"]["reach_exit"] = "not-a-boolean"
	if state.import_save(malformed_payload):
		push_error("Malformed objective data was accepted.")
		get_tree().quit(1)
		return
	if float(state.values.get("Trust_Maya", -1.0)) != 73.0:
		push_error("Rejected save data partially mutated the current game state.")
		get_tree().quit(1)
		return

	malformed_payload = valid_payload.duplicate(true)
	malformed_payload["evidence_records"] = "invalid-record-list"
	if state.import_save(malformed_payload):
		push_error("Malformed evidence records were accepted.")
		get_tree().quit(1)
		return

	malformed_payload = valid_payload.duplicate(true)
	malformed_payload["values"]["Clues_Collected"] = 26
	if state.import_save(malformed_payload):
		push_error("Out-of-range clue count was accepted.")
		get_tree().quit(1)
		return

	malformed_payload = valid_payload.duplicate(true)
	malformed_payload["values"]["CurrentChapter"] = 0
	if state.import_save(malformed_payload):
		push_error("Invalid current chapter was accepted.")
		get_tree().quit(1)
		return

	# Exercise the production atomic writer against an isolated test path.
	var save_manager: Variant = SaveManagerScript.new()
	if save_manager._parse_save_json("{") != null:
		push_error("Malformed save JSON was not rejected safely.")
		get_tree().quit(1)
		return
	var test_save_path := "user://insomnia_validation_atomic_save.json"
	var test_payload := {
		"format_version": 2,
		"saved_at": "validation-first-write",
		"game_state": valid_payload.duplicate(true),
		"checkpoint": {
			"scene_path": "res://scenes/chapter_01_apartment.tscn",
			"player_position": [148.25, 92.5],
			"health": 87.5,
			"stamina": 42.0
		}
	}
	if not save_manager._is_compatible_payload(test_payload):
		push_error("A complete scene/player checkpoint envelope was rejected.")
		get_tree().quit(1)
		return
	if not save_manager._write_payload_atomically(test_payload, test_save_path):
		push_error("The atomic save writer could not persist a valid checkpoint.")
		get_tree().quit(1)
		return
	if not FileAccess.file_exists(test_save_path):
		push_error("The atomic save writer reported success without creating a save.")
		get_tree().quit(1)
		return
	var saved_file := FileAccess.open(test_save_path, FileAccess.READ)
	var saved_payload: Variant = JSON.parse_string(saved_file.get_as_text()) if saved_file != null else null
	if saved_file != null:
		saved_file.close()
	if not save_manager._is_compatible_payload(saved_payload):
		push_error("The persisted checkpoint could not be parsed and validated.")
		get_tree().quit(1)
		return
	var saved_checkpoint: Dictionary = saved_payload.get("checkpoint", {})
	if saved_checkpoint.get("player_position", []) != [148.25, 92.5] or float(saved_checkpoint.get("health", 0.0)) != 87.5:
		push_error("Player position or combat resources changed during save serialization.")
		get_tree().quit(1)
		return

	# A second write must replace the previous generation without leaving stale temp/backup files.
	test_payload["saved_at"] = "validation-second-write"
	if not save_manager._write_payload_atomically(test_payload, test_save_path):
		push_error("The atomic writer failed when replacing an existing save.")
		get_tree().quit(1)
		return
	saved_file = FileAccess.open(test_save_path, FileAccess.READ)
	saved_payload = JSON.parse_string(saved_file.get_as_text()) if saved_file != null else null
	if saved_file != null:
		saved_file.close()
	if not saved_payload is Dictionary or str(saved_payload.get("saved_at", "")) != "validation-second-write":
		push_error("The replacement save did not become the active save generation.")
		get_tree().quit(1)
		return
	var previous: Variant = JSON.parse_string(FileAccess.get_file_as_string(test_save_path + ".bak"))
	if not previous is Dictionary or previous.get("saved_at") != "validation-first-write":
		push_error("The backup did not preserve the previous save generation.")
		get_tree().quit(1)
		return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_save_path + ".bak"))
	if FileAccess.file_exists(test_save_path + ".tmp"):
		push_error("Atomic save left temporary files after a successful commit.")
		get_tree().quit(1)
		return

	var invalid_checkpoint: Dictionary = test_payload.duplicate(true)
	invalid_checkpoint["checkpoint"]["player_position"] = [NAN, 10.0]
	if save_manager._is_compatible_payload(invalid_checkpoint):
		push_error("A checkpoint containing a non-finite player coordinate was accepted.")
		get_tree().quit(1)
		return
	var invalid_game_state: Dictionary = test_payload.duplicate(true)
	invalid_game_state["game_state"]["values"]["Clues_Collected"] = 26
	if save_manager._is_compatible_payload(invalid_game_state):
		push_error("Continue accepted a save whose narrative values violate GameState rules.")
		get_tree().quit(1)
		return
	invalid_game_state = test_payload.duplicate(true)
	invalid_game_state["game_state"]["collected_evidence"] = ["valid-evidence", 42]
	if save_manager._is_compatible_payload(invalid_game_state):
		push_error("Continue accepted a save containing malformed evidence IDs.")
		get_tree().quit(1)
		return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_save_path))

	# Sprint consumes stamina; exhaustion stops sprinting and recovery restores the resource.
	var player: Variant = PlayerControllerScript.new()
	get_tree().root.add_child(player)
	await get_tree().process_frame
	player.stamina = 80.0
	player.is_sprinting = true
	player._moving = true
	player.movement_mode = "sprint"
	player._update_stamina(1.0)
	if not is_equal_approx(player.stamina, 56.0):
		push_error("Sprinting did not consume stamina at the configured rate.")
		get_tree().quit(1)
		return
	player.stamina = 10.0
	player.is_sprinting = true
	player._moving = true
	player.movement_mode = "sprint"
	player._update_stamina(1.0)
	if player.stamina != 0.0 or player.is_sprinting or player.movement_mode != "walk":
		push_error("Stamina exhaustion did not cancel sprinting safely.")
		get_tree().quit(1)
		return
	player.stamina = 50.0
	player.is_sprinting = false
	player._moving = false
	player._update_stamina(1.0)
	if not is_equal_approx(player.stamina, 68.0):
		push_error("Stamina did not recover at the configured rate.")
		get_tree().quit(1)
		return
	player.queue_free()
	state.queue_free()
	save_manager.free()
	await get_tree().process_frame

	print("Validation passed: chapter save restoration, atomic persistence, malformed save rejection, and sprint stamina drain/exhaustion/recovery.")
	get_tree().quit(0)

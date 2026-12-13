extends Node
## Runtime quest graph backed by the canonical chapter JSON.

signal quest_started(quest_id: String)
signal objective_completed(quest_id: String, objective_id: String)
signal quest_updated(quest_id: String)
signal quest_completed(quest_id: String)
signal quest_failed(quest_id: String)

func find_quest(quest_id: String) -> Dictionary:
	for chapter in ContentDatabase.dialogue_and_quests.get("chapters", []):
		for quest in chapter.get("quests", []):
			if str(quest.get("id", "")) == quest_id:
				return quest
	return {}

func start_quest(quest_id: String) -> bool:
	var definition := find_quest(quest_id)
	if definition.is_empty() or GameState.completed_quests.has(quest_id):
		return false
	if GameState.active_quests.has(quest_id):
		return str(GameState.active_quests[quest_id].get("status", "")) == "active"
	var objectives: Dictionary = {}
	for objective_id in definition.get("objectives", []):
		objectives[str(objective_id)] = false
	GameState.active_quests[quest_id] = {"status": "active", "objectives": objectives}
	GameState.state_changed.emit()
	quest_started.emit(quest_id)
	quest_updated.emit(quest_id)
	return true

func complete_objective(quest_id: String, objective_id: String) -> bool:
	if GameState.completed_quests.has(quest_id):
		return false
	if not GameState.active_quests.has(quest_id):
		if not start_quest(quest_id):
			return false
	var progress: Dictionary = GameState.active_quests[quest_id]
	if str(progress.get("status", "")) != "active":
		return false
	var objectives: Dictionary = progress.get("objectives", {})
	if not objectives.has(objective_id):
		return false
	if bool(objectives[objective_id]):
		return true
	objectives[objective_id] = true
	progress["objectives"] = objectives
	GameState.active_quests[quest_id] = progress
	objective_completed.emit(quest_id, objective_id)
	var all_done := true
	for completed in objectives.values():
		if not completed:
			all_done = false
			break
	if all_done:
		progress["status"] = "completed"
		GameState.active_quests[quest_id] = progress
		GameState.complete_quest(quest_id)
		_apply_effects(find_quest(quest_id).get("completion_effects", {}))
		for unlocked_id in find_quest(quest_id).get("unlocks", []):
			start_quest(str(unlocked_id))
		quest_completed.emit(quest_id)
	GameState.state_changed.emit()
	quest_updated.emit(quest_id)
	return true

func fail_quest(quest_id: String) -> bool:
	if not GameState.active_quests.has(quest_id) or GameState.completed_quests.has(quest_id):
		return false
	var progress: Dictionary = GameState.active_quests[quest_id]
	if str(progress.get("status", "")) != "active":
		return false
	progress["status"] = "failed"
	GameState.active_quests[quest_id] = progress
	_apply_effects(find_quest(quest_id).get("failure_effects", {}))
	GameState.state_changed.emit()
	quest_failed.emit(quest_id)
	quest_updated.emit(quest_id)
	return true

func get_quest_progress(quest_id: String) -> Dictionary:
	if not GameState.active_quests.has(quest_id):
		return {}
	return GameState.active_quests[quest_id].duplicate(true)

func get_active_quest_ids() -> Array[String]:
	var result: Array[String] = []
	for quest_id in GameState.active_quests:
		if str(GameState.active_quests[quest_id].get("status", "")) == "active":
			result.append(str(quest_id))
	return result

func _apply_effects(effects: Dictionary) -> void:
	for key in effects:
		var current: Variant = GameState.values.get(key, 0)
		var amount: Variant = effects[key]
		if current is float or current is int:
			GameState.set_value(str(key), float(current) + float(amount))
		else:
			GameState.set_value(str(key), amount)

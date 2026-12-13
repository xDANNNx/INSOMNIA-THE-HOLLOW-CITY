extends Node
## Runtime quest graph backed by the canonical chapter JSON.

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
		return true
	var objectives: Dictionary = {}
	for objective_id in definition.get("objectives", []):
		objectives[str(objective_id)] = false
	GameState.active_quests[quest_id] = {"status": "active", "objectives": objectives}
	GameState.state_changed.emit()
	return true

func complete_objective(quest_id: String, objective_id: String) -> bool:
	if not GameState.active_quests.has(quest_id):
		if not start_quest(quest_id):
			return false
	var progress: Dictionary = GameState.active_quests[quest_id]
	var objectives: Dictionary = progress.get("objectives", {})
	if not objectives.has(objective_id):
		return false
	objectives[objective_id] = true
	progress["objectives"] = objectives
	GameState.active_quests[quest_id] = progress
	var all_done := true
	for completed in objectives.values():
		if not completed:
			all_done = false
			break
	if all_done:
		progress["status"] = "completed"
		GameState.complete_quest(quest_id)
		_apply_effects(find_quest(quest_id).get("completion_effects", {}))
		for unlocked_id in find_quest(quest_id).get("unlocks", []):
			start_quest(str(unlocked_id))
	GameState.state_changed.emit()
	return true

func _apply_effects(effects: Dictionary) -> void:
	for key in effects:
		var current: Variant = GameState.values.get(key, 0)
		var amount: Variant = effects[key]
		if current is float or current is int:
			GameState.set_value(str(key), float(current) + float(amount))
		else:
			GameState.set_value(str(key), amount)

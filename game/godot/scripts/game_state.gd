extends Node
## Persistent narrative state shared by every chapter and input device.

signal state_changed
signal evidence_collected(evidence_id: String)

const DEFAULTS := {
	"Insomnia": 60.0,
	"Trust_Maya": 35.0,
	"Influence_Kai": 50.0,
	"Suspicion_Vance": 0.0,
	"Clues_Collected": 0,
	"Alerts": 0,
	"CurrentChapter": 1,
	"CurrentLevel": 1,
	"CurrentDayPhase": "day",
	"Health": 100.0,
	"Stamina": 100.0,
	"ApartmentReportChoice": "undecided",
	"MayaSafehouseUnlocked": false,
	"MarcusDefeated": false,
	"ZeroDayDisarmed": false,
	"VancePersuaded": false,
	"CountdownStopped": false,
	"SecretStealthRunComplete": false,
	"Chapter02SabotageComplete": false,
	"Chapter02Complete": false,
	"Chapter03EscapeComplete": false,
	"Chapter03Complete": false,
	"Chapter04Complete": false,
	"Chapter05Complete": false,
	"Chapter06Complete": false,
	"Chapter07Complete": false,
	"Chapter08Complete": false,
	"EndingId": "undecided",
	"BombMapSecured": false,
	"Mission02Compromised": false
}

var values: Dictionary = {}
var completed_quests: Array[String] = []
var collected_evidence: Array[String] = []
var evidence_records: Array[Dictionary] = []
var inventory_items: Array[String] = []
var puzzle_flags: Dictionary = {}
var active_quests: Dictionary = {}

func _ready() -> void:
	reset_new_game()

func reset_new_game() -> void:
	values = DEFAULTS.duplicate(true)
	completed_quests.clear()
	collected_evidence.clear()
	evidence_records.clear()
	inventory_items.clear()
	puzzle_flags.clear()
	active_quests.clear()
	state_changed.emit()

func set_value(key: String, value: Variant) -> void:
	if not DEFAULTS.has(key):
		push_warning("Unknown game-state key: %s" % key)
		return
	var expected: Variant = DEFAULTS[key]
	if expected is bool and not value is bool:
		push_warning("Rejected non-boolean game-state value: %s" % key)
		return
	if expected is String and not value is String:
		push_warning("Rejected non-string game-state value: %s" % key)
		return
	if expected is int or expected is float:
		if not (value is int or value is float) or not is_finite(float(value)):
			push_warning("Rejected non-finite or non-numeric game-state value: %s" % key)
			return
		var numeric := float(value)
		match key:
			"Clues_Collected":
				value = clampi(roundi(numeric), 0, 25)
			"CurrentChapter":
				value = clampi(roundi(numeric), 1, 8)
			"CurrentLevel":
				value = clampi(roundi(numeric), 1, 12)
			"Alerts":
				value = maxi(0, roundi(numeric))
			_:
				value = clampf(numeric, 0.0, 100.0)
	values[key] = value
	state_changed.emit()

func add_evidence(evidence_id: String, title: String = "", description: String = "") -> bool:
	if evidence_id.is_empty() or collected_evidence.has(evidence_id):
		return false
	collected_evidence.append(evidence_id)
	evidence_records.append({
		"id": evidence_id,
		"title": title if not title.is_empty() else evidence_id.replace("_", " ").capitalize(),
		"description": description,
		"chapter": int(values.get("CurrentChapter", 1)),
		"collected_at": Time.get_datetime_string_from_system(true)
	})
	values["Clues_Collected"] = mini(25, int(values["Clues_Collected"]) + 1)
	evidence_collected.emit(evidence_id)
	state_changed.emit()
	return true

func complete_quest(quest_id: String) -> void:
	if not completed_quests.has(quest_id):
		completed_quests.append(quest_id)
		state_changed.emit()

func export_save() -> Dictionary:
	return {
		"save_version": 1,
		"saved_at": Time.get_datetime_string_from_system(true),
		"chapter": int(values["CurrentChapter"]),
		"values": values.duplicate(true),
		"completed_quests": completed_quests.duplicate(),
		"collected_evidence": collected_evidence.duplicate(),
		"evidence_records": evidence_records.duplicate(true),
		"inventory_items": inventory_items.duplicate(),
		"puzzle_flags": puzzle_flags.duplicate(true),
		"active_quests": active_quests.duplicate(true)
	}

func import_save(data: Dictionary) -> bool:
	if int(data.get("save_version", -1)) != 1:
		return false
	var incoming: Variant = data.get("values", null)
	var incoming_completed: Variant = data.get("completed_quests", null)
	var incoming_evidence: Variant = data.get("collected_evidence", null)
	var incoming_records: Variant = data.get("evidence_records", null)
	var incoming_inventory: Variant = data.get("inventory_items", [])
	var incoming_puzzles: Variant = data.get("puzzle_flags", null)
	var incoming_active: Variant = data.get("active_quests", null)
	if not incoming is Dictionary:
		return false
	if not _is_string_array(incoming_completed) or not _is_string_array(incoming_evidence):
		return false
	if not incoming_records is Array or not _is_string_array(incoming_inventory):
		return false
	if not incoming_puzzles is Dictionary or not incoming_active is Dictionary:
		return false
	for record in incoming_records:
		if not record is Dictionary:
			return false
	for key in incoming:
		if not DEFAULTS.has(key):
			return false
		var expected: Variant = DEFAULTS[key]
		var actual: Variant = incoming[key]
		if expected is bool and not actual is bool:
			return false
		if expected is String and not actual is String:
			return false
		if (expected is int or expected is float) and not (actual is int or actual is float):
			return false
		if actual is int or actual is float:
			if not is_finite(float(actual)):
				return false
			var numeric := float(actual)
			match key:
				"Clues_Collected":
					if numeric < 0.0 or numeric > 25.0 or not is_equal_approx(numeric, roundf(numeric)):
						return false
				"CurrentChapter":
					if numeric < 1.0 or numeric > 8.0 or not is_equal_approx(numeric, roundf(numeric)):
						return false
				"CurrentLevel":
					if numeric < 1.0 or numeric > 12.0 or not is_equal_approx(numeric, roundf(numeric)):
						return false
				"Alerts":
					if numeric < 0.0 or not is_equal_approx(numeric, roundf(numeric)):
						return false
				_:
					if numeric < 0.0 or numeric > 100.0:
						return false
	if not _is_valid_active_quests(incoming_active):
		return false

	# Apply only after the complete payload has passed validation.
	var restored_values := DEFAULTS.duplicate(true)
	for key in DEFAULTS:
		if incoming.has(key):
			restored_values[key] = incoming[key]
	var restored_completed: Array[String] = []
	for quest_id in incoming_completed:
		restored_completed.append(quest_id)
	var restored_evidence: Array[String] = []
	for evidence_id in incoming_evidence:
		restored_evidence.append(evidence_id)
	var restored_records: Array[Dictionary] = []
	for record in incoming_records:
		restored_records.append(record.duplicate(true))
	var restored_inventory: Array[String] = []
	for item_id in incoming_inventory:
		if restored_inventory.has(item_id):
			return false
		restored_inventory.append(item_id)
	values = restored_values
	completed_quests = restored_completed
	collected_evidence = restored_evidence
	evidence_records = restored_records
	inventory_items = restored_inventory
	puzzle_flags = incoming_puzzles.duplicate(true)
	active_quests = incoming_active.duplicate(true)
	state_changed.emit()
	return true


func _is_string_array(candidate: Variant) -> bool:
	if not candidate is Array:
		return false
	for item in candidate:
		if not item is String or item.is_empty():
			return false
	return true


func _is_valid_active_quests(candidate: Dictionary) -> bool:
	for quest_id in candidate:
		if not quest_id is String or quest_id.is_empty():
			return false
		var progress: Variant = candidate[quest_id]
		if not progress is Dictionary:
			return false
		if not ["active", "failed", "completed"].has(str(progress.get("status", ""))):
			return false
		var objectives: Variant = progress.get("objectives", null)
		if not objectives is Dictionary:
			return false
		for objective_id in objectives:
			if not objective_id is String or not objectives[objective_id] is bool:
				return false
	return true

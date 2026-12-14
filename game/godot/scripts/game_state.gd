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
var puzzle_flags: Dictionary = {}
var active_quests: Dictionary = {}

func _ready() -> void:
	reset_new_game()

func reset_new_game() -> void:
	values = DEFAULTS.duplicate(true)
	completed_quests.clear()
	collected_evidence.clear()
	evidence_records.clear()
	puzzle_flags.clear()
	active_quests.clear()
	state_changed.emit()

func set_value(key: String, value: Variant) -> void:
	if not values.has(key):
		push_warning("Unknown game-state key: %s" % key)
		return
	var default_value: Variant = DEFAULTS[key]
	if default_value is float or default_value is int:
		value = clampf(float(value), 0.0, 100.0) if key != "Clues_Collected" and key != "CurrentChapter" and key != "Alerts" else value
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
		"puzzle_flags": puzzle_flags.duplicate(true),
		"active_quests": active_quests.duplicate(true)
	}

func import_save(data: Dictionary) -> bool:
	if int(data.get("save_version", -1)) != 1:
		return false
	var incoming: Variant = data.get("values", {})
	if not incoming is Dictionary:
		return false
	values = DEFAULTS.duplicate(true)
	for key in DEFAULTS:
		if incoming.has(key):
			values[key] = incoming[key]
	completed_quests.assign(data.get("completed_quests", []))
	collected_evidence.assign(data.get("collected_evidence", []))
	evidence_records.clear()
	for record in data.get("evidence_records", []):
		if record is Dictionary:
			evidence_records.append(record.duplicate(true))
	puzzle_flags = data.get("puzzle_flags", {}).duplicate(true)
	active_quests = data.get("active_quests", {}).duplicate(true)
	state_changed.emit()
	return true

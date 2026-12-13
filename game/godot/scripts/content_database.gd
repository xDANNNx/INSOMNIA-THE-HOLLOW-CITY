extends Node
## Loads the canonical narrative and puzzle data bundled with the Godot project.

var dialogue_and_quests: Dictionary = {}
var puzzle_design: Dictionary = {}
var chapter_02: Dictionary = {}
var save_schema: Dictionary = {} # Legacy Chapter 01 HTML prototype schema\nvar godot_save_schema: Dictionary = {}
var loaded := false

func _ready() -> void:
	var ok := true
	ok = _load_json("res://data/dialogue_and_quests.json", dialogue_and_quests) and ok
	ok = _load_json("res://data/puzzles_and_dialogue_design.json", puzzle_design) and ok
	ok = _load_json("res://data/chapter_02_seven_rules.json", chapter_02) and ok
	ok = _load_json("res://data/save_schema_v1.json", save_schema) and ok\n\tok = _load_json("res://data/save_schema_godot_v1.json", godot_save_schema) and ok
	loaded = ok

func _load_json(path: String, target: Dictionary) -> bool:
	if not FileAccess.file_exists(path):
		push_error("Missing game data: %s" % path)
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Cannot read game data: %s" % path)
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		push_error("Invalid JSON object: %s" % path)
		return false
	target.clear()
	target.merge(parsed, true)
	return true

func find_puzzle(puzzle_id: String) -> Dictionary:
	for puzzle in puzzle_design.get("puzzles", []):
		if str(puzzle.get("id", "")) == puzzle_id:
			return puzzle
	return {}

func find_chapter(chapter_number: int) -> Dictionary:
	for chapter in dialogue_and_quests.get("chapters", []):
		if int(chapter.get("number", -1)) == chapter_number:
			return chapter
	return {}

extends Node
## Campaign facade over the established story, quest, dialogue, inventory, and save systems.

signal level_changed(level: int)
signal inventory_changed(item_id: String, added: bool)

const LEVELS: Array[Dictionary] = [
	{"id": 1, "title": "The Alley", "asset": "res://insomnia_hollow_city_assets_godot48/assets/world_levels/chapter_01_hollow_entry_backdrop.png", "scene": "res://scenes/Level_01_TheAlley.tscn"},
	{"id": 2, "title": "Subway Station", "asset": "res://insomnia_hollow_city_assets_godot48/assets/world_levels/level_02_subway_station.png", "scene": "res://scenes/chapter_01_metro.tscn"},
	{"id": 3, "title": "Foggy Docks", "asset": "res://insomnia_hollow_city_assets_godot48/assets/world_levels/level_03_foggy_docks.png", "scene": "res://scenes/chapter_02_financial_district.tscn"},
	{"id": 4, "title": "Precinct", "asset": "res://insomnia_hollow_city_assets_godot48/assets/world_levels/level_04_precinct.png", "scene": "res://scenes/chapter_03_police_interview.tscn"},
	{"id": 5, "title": "Industrial Yard", "asset": "res://insomnia_hollow_city_assets_godot48/assets/world_levels/level_05_industrial_yard.png", "scene": "res://scenes/chapter_02_omnicorp.tscn"},
	{"id": 6, "title": "Downtown", "asset": "res://insomnia_hollow_city_assets_godot48/assets/world_levels/level_06_downtown.png", "scene": "res://scenes/chapter_01_omnicorp.tscn"},
	{"id": 7, "title": "Old Asylum", "asset": "res://insomnia_hollow_city_assets_godot48/assets/world_levels/level_07_old_asylum.png", "scene": "res://scenes/chapter_04_hospital_basement.tscn"},
	{"id": 8, "title": "The Hollow Core", "asset": "res://insomnia_hollow_city_assets_godot48/assets/world_levels/level_08_the_hollow_core.png", "scene": "res://scenes/chapter_08_mirror_fracture.tscn"},
	{"id": 9, "title": "Underground Generator", "asset": "res://insomnia_hollow_city_assets_godot48/assets/world_levels/level_09_underground_generator.png", "scene": "res://scenes/chapter_04_sewer_approach.tscn"},
	{"id": 10, "title": "Secret Lab Archives", "asset": "res://insomnia_hollow_city_assets_godot48/assets/world_levels/level_10_secret_lab_archives.png", "scene": "res://scenes/chapter_03_office.tscn"},
	{"id": 11, "title": "Maintenance Depot", "asset": "res://insomnia_hollow_city_assets_godot48/assets/world_levels/level_11_maintenance_depot.png", "scene": "res://scenes/chapter_02_basement.tscn"},
	{"id": 12, "title": "The Grand Void", "asset": "res://insomnia_hollow_city_assets_godot48/assets/world_levels/level_12_the_grand_void.png", "scene": "res://scenes/chapter_07_ascending_hell.tscn"}
]

func get_level(level_id: int) -> Dictionary:
	if level_id < 1 or level_id > LEVELS.size():
		return {}
	return LEVELS[level_id - 1].duplicate(true)

func start_level(level_id: int) -> bool:
	var level := get_level(level_id)
	if level.is_empty() or not ResourceLoader.exists(str(level["scene"])):
		push_warning("Playable scene is not available for level %d." % level_id)
		return false
	GameState.set_value("CurrentLevel", level_id)
	level_changed.emit(level_id)
	return get_tree().change_scene_to_file(str(level["scene"])) == OK

func unlock_next_level() -> int:
	var next_level := mini(12, int(GameState.values.get("CurrentLevel", 1)) + 1)
	var unlocked: Array = GameState.puzzle_flags.get("unlocked_levels", [1])
	if not unlocked.has(next_level):
		unlocked.append(next_level)
	GameState.puzzle_flags["unlocked_levels"] = unlocked
	GameState.state_changed.emit()
	return next_level

func add_inventory_item(item_id: String) -> bool:
	if item_id.is_empty() or GameState.inventory_items.has(item_id):
		return false
	GameState.inventory_items.append(item_id)
	GameState.state_changed.emit()
	inventory_changed.emit(item_id, true)
	return true

func remove_inventory_item(item_id: String) -> bool:
	if not GameState.inventory_items.has(item_id):
		return false
	GameState.inventory_items.erase(item_id)
	GameState.state_changed.emit()
	inventory_changed.emit(item_id, false)
	return true

func collect_clue(clue_id: String, title: String = "", description: String = "") -> bool:
	return GameState.add_evidence(clue_id, title, description)

func begin_dialogue(dialogue_id: String) -> bool:
	return DialogueManager.start_dialogue(dialogue_id)

func save_dossier() -> bool:
	return SaveManager.save_game()

func load_dossier() -> bool:
	return SaveManager.load_game()

func cross_district(destination: String, index: int) -> void:
	GameState.puzzle_flags["district_id"] = index
	GameState.puzzle_flags["district_destination"] = destination
	get_tree().change_scene_to_file("res://scenes/district.tscn")

func _process(delta: float) -> void:
	var scene := get_tree().current_scene
	if scene == null or get_tree().paused or JournalUI.visible_state:
		return
	var location := scene.scene_file_path.get_file()
	if location.begins_with("chapter_") or location == "district.tscn":
		GameState.puzzle_flags["play_seconds"] = float(GameState.puzzle_flags.get("play_seconds",0.0))+delta

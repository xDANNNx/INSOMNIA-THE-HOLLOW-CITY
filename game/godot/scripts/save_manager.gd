extends Node
## Platform-neutral save API. Godot maps user:// to each platform's writable app data.

const SAVE_PATH := "user://insomnia_save_v1.json"

func save_game() -> bool:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not open save file for writing: %s" % FileAccess.get_open_error())
		return false
	file.store_string(JSON.stringify(GameState.export_save(), "\t"))
	file.close()
	return true

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return false
	return GameState.import_save(parsed)

extends SceneTree
const FINAL_SCENE := "res://scenes/chapter_08_mirror_fracture.tscn"

func _initialize() -> void:
	run.call_deferred()

func fail(message: String) -> void:
	push_error(message)
	quit(1)

func run() -> void:
	var state: Node = root.get_node("GameState")
	var saves: Node = root.get_node("SaveManager")
	saves.set("SAVE_PATH","user://insomnia_validation_checkpoint.json")
	saves.set("_restoring_checkpoint", true)
	state.call("reset_new_game")
	state.call("set_value", "CurrentChapter", 8)
	if change_scene_to_file(FINAL_SCENE) != OK:
		fail("Cannot enter Chapter 08")
		return
	for i in range(120):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path == FINAL_SCENE:
			break
	if not is_instance_valid(current_scene) or current_scene.scene_file_path != FINAL_SCENE:
		fail("Chapter 08 did not initialize")
		return
	var chapter: Node = current_scene
	chapter.set("stage", 4)
	chapter.set("countdown_seconds", 120.0)
	chapter.set("countdown_running", true)
	chapter.call("_save_chapter_progress")
	saves.set("_restoring_checkpoint", false)
	if not bool(saves.call("save_game")):
		fail("Could not save final checkpoint")
		return
	var original_id := chapter.get_instance_id()
	chapter.set("stage", 6)
	chapter.set("countdown_running", false)
	chapter.call("_save_chapter_progress")
	if not bool(saves.call("load_game")):
		fail("Could not reload final checkpoint")
		return
	for i in range(120):
		await process_frame
		if not bool(saves.get("_restoring_checkpoint")):
			break
	if not is_instance_valid(current_scene) or current_scene.get_instance_id() == original_id or bool(saves.get("_restoring_checkpoint")):
		fail("Same-scene checkpoint was not reconstructed")
		return
	if int(current_scene.get("stage")) != 4 or not bool(current_scene.get("countdown_running")) or float(current_scene.get("countdown_seconds")) < 115.0:
		fail("Final countdown and stage were not restored")
		return
	# Verify that saved ending presentation also survives loading the same scene.
	current_scene.call("_finish_ending", "awakening")
	if not bool(saves.call("save_game")) or not bool(saves.call("load_game")):
		fail("Could not save/reload ending")
		return
	for i in range(120):
		await process_frame
		if not bool(saves.get("_restoring_checkpoint")):
			break
	if not is_instance_valid(current_scene) or int(current_scene.get("stage")) != 5 or str(current_scene.get("ending_id")) != "awakening" or bool(current_scene.get("countdown_running")):
		fail("Saved ending state not restored")
		return
	var label := current_scene.get("prompt") as Label
	if label == null or not label.text.contains("AWAKENING"):
		fail("Saved ending label not restored")
		return
	print("Final checkpoint validation passed")
	quit(0)

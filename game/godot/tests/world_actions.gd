extends SceneTree
func _initialize() -> void:
	run.call_deferred()

func use() -> void:
	await process_frame
	Input.action_press("interact")
	await process_frame
	await process_frame
	Input.action_release("interact")
	await process_frame

func switch_to(path: String) -> bool:
	if change_scene_to_file(path) != OK:
		return false
	for frame in range(120):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.scene_file_path == path:
			return true
	return false

func run() -> void:
	root.get_node("SaveManager").set("_restoring_checkpoint",true)
	var state := root.get_node("GameState")
	if not await switch_to("res://scenes/chapter_04_safehouse.tscn"):
		push_error("Failed to load chapter_04_safehouse")
		quit(1)
		return
	var room := current_scene
	room.player.position = room.KIT
	room.player.health = 100
	await use()
	assert(not state.puzzle_flags.has("safehouse_kit"))
	room.player.health = 50
	await use()
	assert(room.player.health == 85)
	await use()
	assert(room.player.health == 85)
	if not await switch_to("res://scenes/chapter_04_sewer_approach.tscn"):
		push_error("Failed to load chapter_04_sewer_approach")
		quit(1)
		return
	var sewer := current_scene
	sewer.player.position = sewer.VALVE
	await use()
	assert(sewer.steam > 7)
	sewer.player.position = Vector2(360,155)
	await process_frame
	assert(sewer.alert == 0)
	sewer.steam = 0.01
	for i in 5:
		await process_frame
	assert(sewer.alert > 0)
	print("First aid and steam cover passed")
	quit()

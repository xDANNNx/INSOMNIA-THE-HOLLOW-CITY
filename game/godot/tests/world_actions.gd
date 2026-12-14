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

func run() -> void:
	root.get_node("SaveManager").set("_restoring_checkpoint",true)
	var state := root.get_node("GameState")
	change_scene_to_file("res://scenes/chapter_04_safehouse.tscn")
	await scene_changed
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
	change_scene_to_file("res://scenes/chapter_04_sewer_approach.tscn")
	await scene_changed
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

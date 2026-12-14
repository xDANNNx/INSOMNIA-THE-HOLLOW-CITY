extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	root.get_node("SaveManager").set("_restoring_checkpoint",true)
	change_scene_to_file("res://scenes/chapter_08_mirror_fracture.tscn")
	await scene_changed
	var chapter := current_scene
	chapter.stage = 1
	chapter.player.position = Vector2(100,246)
	var start: float = chapter.kai_position.distance_to(chapter.player.position)
	for i in 50:
		await physics_frame
	assert(chapter.kai_position.distance_to(chapter.player.position)<start-65)
	chapter.stage = 2
	for pos in chapter.PUZZLE_POSITIONS:
		chapter.player.position = pos
		await process_frame
		await process_frame
		assert(chapter.player.position.distance_to(pos)<2)
	chapter.stage = 5
	await process_frame
	await process_frame
	assert(not chapter.player.visible)
	print("Pursuit and gallery access passed")
	quit()

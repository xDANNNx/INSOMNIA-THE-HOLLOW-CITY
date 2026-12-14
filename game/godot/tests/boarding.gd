extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func settle() -> void:
	for i in range(5):
		await physics_frame

func run() -> void:
	root.get_node("SaveManager").set("_restoring_checkpoint", true)
	change_scene_to_file("res://scenes/Level_01_TheAlley.tscn")
	await settle()
	var alley: Node = current_scene
	alley.player.position = Vector2(581, 315)
	await settle()
	assert(alley.metro.can_interact())
	Input.action_press("interact")
	await process_frame
	await settle()
	Input.action_release("interact")
	var station: Node = current_scene
	assert(station.scene_file_path.ends_with("chapter_01_metro.tscn"))
	station.player.position = station.train_door.position + Vector2(0, 14)
	await settle()
	assert(not station.train_door.can_interact())
	station.train_offset = 0.0
	station.player.position = Vector2(552, 205)
	await settle()
	assert(not station.train_door.can_interact())
	for i in 45:
		await physics_frame
	assert(station.train_door.can_interact())
	Input.action_press("interact")
	await settle()
	Input.action_release("interact")
	assert(current_scene.scene_file_path.ends_with("chapter_01_omnicorp.tscn"))
	current_scene.player.position = Vector2(531, 304)
	await settle()
	assert(current_scene.report_terminal.can_interact())
	print("Boarding route passed")
	quit()

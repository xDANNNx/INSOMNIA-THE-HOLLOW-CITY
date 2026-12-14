extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	root.get_node("SaveManager").set("_restoring_checkpoint",true)
	var state := root.get_node("GameState")
	var count := 0
	for file in DirAccess.get_files_at("res://scenes"):
		if not file.begins_with("chapter_") or not file.ends_with(".tscn"):
			continue
		assert(change_scene_to_file("res://scenes/"+file) == OK)
		for i in 5:
			await process_frame
		var echo := current_scene.get_node_or_null("CityEchoes")
		if not echo or not echo.TAPES.has(echo.key):
			continue
		echo.actor.position = echo.contact + Vector2(0,25)
		for i in 3:
			await process_frame
		assert(echo.active and echo.marker.visible)
		state.puzzle_flags.erase("echo_"+echo.key)
		var before := int(state.values.Clues_Collected)
		var event := InputEventAction.new()
		event.action = &"listen"
		event.pressed = true
		root.push_input(event)
		var release := InputEventAction.new()
		release.action = &"listen"
		release.pressed = false
		root.push_input(release)
		await process_frame
		if not state.puzzle_flags.has("echo_"+echo.key) or before != int(state.values.Clues_Collected):
			push_error("Echo failed: "+file)
			continue
		assert(not echo.marker.visible)
		count += 1
		echo.radio.stop()
		OS.delay_msec(30)
	# Audio mixing uses wall time even under --fixed-fps.
	OS.delay_msec(150)
	unload_current_scene()
	await process_frame
	await create_timer(0.12).timeout
	print("City echoes: ", count, " / 18")
	quit(0 if count == 18 else 1)

extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func settle() -> void:
	for i in 6:
		await physics_frame

func run() -> void:
	root.get_node("SaveManager").set("_restoring_checkpoint",true)
	var state := root.get_node("GameState")
	for entry in [["01_apartment","DeskLamp"],["01_omnicorp","Coffee"],["02_basement","Phone"]]:
		change_scene_to_file("res://scenes/chapter_"+entry[0]+".tscn")
		await settle()
		var item: Node = current_scene.get_node(entry[1])
		var before: int = state.values.Clues_Collected
		var previous: float = state.values.Insomnia
		current_scene.player.position = item.position+Vector2(0,18)
		await settle()
		assert(item.can_interact())
		var e := InputEventAction.new()
		e.action = "interact"
		e.pressed = true
		root.push_input(e)
		e.pressed = false
		root.push_input(e)
		assert(item.visual.active)
		assert(state.values.Clues_Collected==before)
		if entry[1]=="Coffee":
			assert(state.values.Insomnia==minf(100,previous+5))
			assert(not item.can_interact())
		elif entry[1]=="DeskLamp":
			assert(item.visual.get_node("Light").visible)
			item.interact()
			assert(not item.visual.get_node("Light").visible)
		else:
			assert(current_scene.message_timer>0)
			assert(current_scene.departure_interaction == null or current_scene.departure_interaction.evidence_id.is_empty())
	print("Field interactions passed")
	quit()

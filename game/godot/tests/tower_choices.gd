extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func interact_at(point: Vector2) -> void:
	current_scene.player.position = point
	await process_frame
	Input.action_press("interact")
	await process_frame
	Input.action_release("interact")
	await process_frame

func run() -> void:
	root.get_node("SaveManager").set("_restoring_checkpoint",true)
	var state := root.get_node("GameState")
	var rules = load("res://scripts/ending_rules.gd")
	change_scene_to_file("res://scenes/chapter_07_ascending_hell.tscn")
	await scene_changed
	var lobby := current_scene
	await interact_at(lobby.MAYA)
	assert(not state.puzzle_flags.has("tower_recipient"))
	state.set_value("Trust_Maya",55)
	state.set_value("Clues_Collected",13)
	for id in lobby.ECHOES.TAPES:
		if int(id.left(2))<7:
			state.puzzle_flags["echo_"+id] = true
	await interact_at(lobby.MAYA)
	assert(state.puzzle_flags.tower_recipient=="Maya")
	var flags: Dictionary = rules.evaluate(state.values.Clues_Collected,state.values.Trust_Maya,70,0,true,true)
	assert(flags.awakening and flags.secret)
	await interact_at(lobby.RELAY)
	assert(state.puzzle_flags.tower_recipient=="Maya")
	state.reset_new_game()
	state.set_value("Influence_Kai",70)
	await interact_at(lobby.RELAY)
	assert(state.puzzle_flags.tower_recipient=="Kai")
	lobby.current_floor=20
	lobby._on_dialogue_completed("D08_VANCE_FLOOR_20")
	flags = rules.evaluate(13,55,state.values.Influence_Kai,0,state.values.VancePersuaded,true)
	assert(flags.tragic)
	print("Tower branch validation passed")
	quit()

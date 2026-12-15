extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	root.get_node("SaveManager").set("_restoring_checkpoint",true)
	var state := root.get_node("GameState")
	for id in 8:
		state.puzzle_flags["district_id"] = id
		change_scene_to_file("res://scenes/district.tscn")
		await scene_changed
		for frame in 2:
			await physics_frame
		var scene := current_scene
		var visited := {}
		var queue := [scene.plaza(int(scene.SITES[id][0]))]
		while not queue.is_empty():
			var cell: Vector2i = queue.pop_back()
			if visited.has(cell):
				continue
			visited[cell] = true
			for dir: Vector2i in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				if scene.cells.has(cell+dir):
					queue.append(cell+dir)
		assert(visited.size() == scene.cells.size())
		scene.interact(3)
		assert(scene.mode == 1)
		scene.interact(-1)
		for n in 4:
			scene.player.position = scene.sites[n].position+Vector2(32,16)
			assert(scene.near() == n)
			scene.interact(n)
			if scene.mode == 3:
				var solution: Array = scene.board.history.duplicate()
				solution.reverse()
				for step in solution:
					if not scene.board.visible:
						break
					scene.board.cursor = step
					scene.board.confirm()
				assert(scene.mode == 1 and not scene.board.visible)
			if n < 3:
				scene.interact(n)
		assert(scene.mode == 2 and scene.found == 7)
		scene.selected = 1-scene.Cases[id][7]
		scene.interact(3)
		assert(scene.mode == 1 and not scene.leaving)
		scene.interact(-1)
		scene.interact(3)
		scene.selected = scene.Cases[id][7]
		scene.interact(3)
		await scene_changed
		for frame in 2:
			await physics_frame
		assert(state.collected_evidence.has("street_case_"+str(id)))
	print("District investigations passed")
	quit()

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
			assert(walk(scene,scene.plaza(int(scene.SITES[id][n+1]))+Vector2i.RIGHT))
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

# Find a path with the real detective shape and replay each segment against physics.
func walk(scene: Node, goal: Vector2i) -> bool:
	var actor: CharacterBody2D = scene.player
	var start := Vector2i(roundi(actor.position.x/64+actor.position.y/32),roundi(actor.position.y/32-actor.position.x/64))
	var parent := {start:start}
	var queue := [start]
	while not queue.is_empty() and not parent.has(goal):
		var cell: Vector2i = queue.pop_front()
		var from := Transform2D(0,scene.iso(cell))
		for step: Vector2i in [Vector2i.RIGHT,Vector2i.UP,Vector2i.LEFT,Vector2i.DOWN]:
			var to := cell+step
			if not scene.cells.has(to) or parent.has(to) or actor.test_move(from,scene.iso(step)):
				continue
			queue.append(to)
			parent[to] = cell
	if not parent.has(goal):
		return false
	var path: Array[Vector2i] = []
	while goal != start:
		path.push_front(goal)
		goal = parent[goal]
	for cell in path:
		if actor.move_and_collide(scene.iso(cell)-actor.position) != null:
			return false
	return true

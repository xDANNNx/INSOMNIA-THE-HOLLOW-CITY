extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var guard: Variant = load("res://scripts/guard_ai.gd").new()
	var camera: Variant = load("res://scripts/security_camera.gd").new()
	var player: Variant = load("res://scripts/player_controller.gd").new()
	guard.set_player(player)
	camera.configure(player, null)
	guard._look_direction = Vector2.DOWN
	assert(guard._is_in_view_cone(Vector2(0, 70)))
	assert(not guard._is_in_view_cone(Vector2(70, 0)))
	guard._look_direction = Vector2(1, -1).normalized()
	assert(guard._is_in_view_cone(Vector2(35, -35)))
	assert(not guard._is_in_view_cone(Vector2(350, -350)))
	player.is_hidden_in_spot = true
	assert(not guard._can_see_player())
	assert(not camera._can_see_player())
	guard.state = guard.State.INVESTIGATE
	guard.target_position = Vector2(500, 500)
	guard._investigation_position = guard.target_position
	guard.search_time = 0.01
	guard._update_state(0.02)
	assert(guard.state == guard.State.SEARCH)
	assert(guard._search_center == Vector2.ZERO)
	assert(guard.search_time > 0.0)
	guard.free()
	camera.free()
	player.free()
	print("Stealth regression passed")
	quit(0)

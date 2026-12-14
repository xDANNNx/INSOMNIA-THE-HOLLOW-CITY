extends Node
## Opens the shared settings/pause overlay in every gameplay scene.

func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if event is InputEventKey and event.echo:
		return
	# Let an already-open settings menu receive the same action and close itself.
	if not get_tree().get_nodes_in_group("settings_menu").is_empty():
		return
	var packed := load("res://scenes/settings_menu.tscn") as PackedScene
	if packed == null:
		push_error("Settings menu scene could not be loaded.")
		return
	var menu := packed.instantiate()
	var overlay := CanvasLayer.new()
	overlay.layer = 110
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child(overlay)
	menu.tree_exited.connect(overlay.queue_free)
	overlay.add_child(menu)
	get_tree().paused = true
	get_viewport().set_input_as_handled()

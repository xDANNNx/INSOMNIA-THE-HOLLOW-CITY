extends Node
## Versioned save API with scene-aware player checkpoints.

signal notification_requested(message: String)
signal checkpoint_restored(scene_path: String)

const SAVE_PATH := "user://insomnia_save_v1.json"
const FORMAT_VERSION := 2
const RESTORE_WAIT_FRAMES := 120

var _checkpoint: Dictionary = {}
var _notification_layer: CanvasLayer
var _notification_label: Label
var _notification_timer := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_notification_ui()

func _process(delta: float) -> void:
	_notification_timer = maxf(0.0, _notification_timer - delta)
	if is_instance_valid(_notification_label):
		_notification_label.visible = _notification_timer > 0.0

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or not event.ctrl_pressed:
		return
	if event.keycode == KEY_F5:
		var saved := save_game()
		_show_notification("Checkpoint saved." if saved else "Save failed.")
		get_viewport().set_input_as_handled()
	elif event.keycode == KEY_F9:
		var loaded := load_game()
		_show_notification("Progress restored." if loaded else "No compatible save found.")
		get_viewport().set_input_as_handled()

func _build_notification_ui() -> void:
	_notification_layer = CanvasLayer.new()
	_notification_layer.layer = 90
	add_child(_notification_layer)
	_notification_label = Label.new()
	_notification_label.position = Vector2(18, 12)
	_notification_label.add_theme_font_size_override("font_size", 10)
	_notification_label.add_theme_color_override("font_color", Color("#D8E2DC"))
	_notification_label.add_theme_color_override("font_shadow_color", Color("#182326"))
	_notification_label.add_theme_constant_override("shadow_offset_x", 1)
	_notification_label.add_theme_constant_override("shadow_offset_y", 1)
	_notification_label.visible = false
	_notification_layer.add_child(_notification_label)

func _show_notification(message: String) -> void:
	if is_instance_valid(_notification_label):
		_notification_label.text = message
		_notification_label.visible = true
		_notification_timer = 2.8
	notification_requested.emit(message)

func _capture_checkpoint() -> void:
	var scene := get_tree().current_scene
	var player := get_tree().get_first_node_in_group("player")
	if scene == null or scene.scene_file_path.is_empty() or player == null or not player is PlayerController:
		return
	_checkpoint = {
		"scene_path": scene.scene_file_path,
		"player_position": [player.global_position.x, player.global_position.y],
		"health": player.health,
		"stamina": player.stamina
	}

func save_game() -> bool:
	_capture_checkpoint()
	var payload := {
		"format_version": FORMAT_VERSION,
		"saved_at": Time.get_datetime_string_from_system(true),
		"game_state": GameState.export_save(),
		"checkpoint": _checkpoint.duplicate(true)
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not open save file for writing: %s" % FileAccess.get_open_error())
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	return true

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return false

	# Backward compatibility: earlier builds stored GameState.export_save() directly.
	if int(parsed.get("save_version", -1)) == 1:
		_checkpoint = {}
		return GameState.import_save(parsed)

	if int(parsed.get("format_version", -1)) != FORMAT_VERSION:
		return false
	var game_data: Variant = parsed.get("game_state", {})
	var checkpoint_data: Variant = parsed.get("checkpoint", {})
	if not game_data is Dictionary or not checkpoint_data is Dictionary:
		return false
	if not GameState.import_save(game_data):
		return false
	_checkpoint = checkpoint_data.duplicate(true)
	if not _checkpoint.is_empty():
		call_deferred("_restore_checkpoint_after_scene_change")
	return true

func _restore_checkpoint_after_scene_change() -> void:
	var target_scene := str(_checkpoint.get("scene_path", ""))
	if target_scene.is_empty() or not ResourceLoader.exists(target_scene):
		push_warning("Saved checkpoint scene is unavailable: %s" % target_scene)
		return
	var current_scene := get_tree().current_scene
	if current_scene == null or current_scene.scene_file_path != target_scene:
		var error := get_tree().change_scene_to_file(target_scene)
		if error != OK:
			push_warning("Could not restore checkpoint scene: %s" % target_scene)
			return
		await get_tree().scene_changed

	var player: Node = null
	for frame_index in range(RESTORE_WAIT_FRAMES):
		player = get_tree().get_first_node_in_group("player")
		if player is PlayerController:
			break
		await get_tree().process_frame
	if not player is PlayerController:
		push_warning("Checkpoint loaded, but no PlayerController joined the player group.")
		return

	var saved_position: Variant = _checkpoint.get("player_position", [])
	if saved_position is Array and saved_position.size() == 2:
		player.global_position = Vector2(float(saved_position[0]), float(saved_position[1]))
	player.health = clampf(float(_checkpoint.get("health", GameState.values.get("Health", 100.0))), 0.0, PlayerController.MAX_HEALTH)
	player.stamina = clampf(float(_checkpoint.get("stamina", 100.0)), 0.0, PlayerController.MAX_STAMINA)
	player.is_defeated = player.health <= 0.0
	player.health_changed.emit(player.health, PlayerController.MAX_HEALTH)
	player.stamina_changed.emit(player.stamina, PlayerController.MAX_STAMINA)
	GameState.set_value("Health", player.health)
	GameState.set_value("Stamina", player.stamina)
	checkpoint_restored.emit(target_scene)

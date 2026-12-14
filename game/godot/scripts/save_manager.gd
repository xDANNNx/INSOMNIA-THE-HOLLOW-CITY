extends Node
## Versioned save API with scene-aware player checkpoints.

signal notification_requested(message: String)
signal checkpoint_restored(scene_path: String)

var SAVE_PATH := "user://insomnia_validation_checkpoint.json" if OS.get_environment("INSOMNIA_QA") == "1" else "user://insomnia_save_v1.json"
const FORMAT_VERSION := 2
const RESTORE_WAIT_FRAMES := 120

var _checkpoint: Dictionary = {}
var _restoring_checkpoint := false
var _notification_layer: CanvasLayer
var _notification_label: Label
var _notification_timer := 0.0
var _death_layer: CanvasLayer
var _death_panel: PanelContainer
var _death_heading: Label
var _death_message: Label
var _death_hint: Label
var _retry_button: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.child_entered_tree.connect(_on_root_child_entered)
	call_deferred("_initialize_save_ui")

func _initialize_save_ui() -> void:
	_build_notification_ui()
	_build_death_ui()
	if not LocalizationManager.locale_changed.is_connected(_refresh_localized_ui):
		LocalizationManager.locale_changed.connect(_refresh_localized_ui)

func _refresh_localized_ui(_locale: String = "") -> void:
	if is_instance_valid(_death_message) and is_instance_valid(_retry_button):
		var checkpoint_available := has_checkpoint()
		_death_message.text = LocalizationManager.get_text("death_return_checkpoint", "Return to your last saved checkpoint.") if checkpoint_available else LocalizationManager.get_text("death_no_checkpoint", "No checkpoint exists. Restart this scene from its beginning.")
		_retry_button.text = LocalizationManager.get_text("retry_checkpoint", "RETRY LAST CHECKPOINT [R]") if checkpoint_available else LocalizationManager.get_text("restart_scene", "RESTART SCENE [R]")
	if is_instance_valid(_death_heading):
		_death_heading.text = LocalizationManager.get_text("death_heading", "ALEX IS DOWN")
	if is_instance_valid(_death_hint):
		_death_hint.text = LocalizationManager.get_text("death_story_preserved", "Story, evidence and completed objectives are preserved.")


func _on_root_child_entered(added_node: Node) -> void:
	# Observe only direct scene-root additions. Defer until Godot 4.8 has
	# assigned current_scene after change_scene_to_file completes.
	if added_node == get_tree().root or added_node.get_parent() != get_tree().root:
		return
	call_deferred("_save_scene_checkpoint_for_node", added_node)

func _save_scene_checkpoint_for_node(added_node: Node) -> void:
	if added_node != get_tree().current_scene:
		return
	if _restoring_checkpoint or not bool(SettingsManager.get_setting("auto_save", true)):
		return
	call_deferred("_save_scene_checkpoint")

func _save_scene_checkpoint() -> void:
	# Wait one frame so the destination chapter has finished creating its player.
	await get_tree().process_frame
	if get_tree().current_scene == null:
		return
	if not save_game():
		push_warning("Automatic checkpoint could not be saved after scene transition.")

func _process(delta: float) -> void:
	_notification_timer = maxf(0.0, _notification_timer - delta)
	if is_instance_valid(_notification_label):
		_notification_label.visible = _notification_timer > 0.0

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if _death_layer != null and _death_layer.visible and event.keycode == KEY_R:
		retry_after_death()
		get_viewport().set_input_as_handled()
		return
	if not event.ctrl_pressed:
		return
	if event.keycode == KEY_F5:
		var saved := save_game()
		_show_notification(LocalizationManager.get_text("checkpoint_saved", "Checkpoint saved.") if saved else LocalizationManager.get_text("save_failed", "Save failed."))
		get_viewport().set_input_as_handled()
	elif event.keycode == KEY_F9:
		var loaded := load_game()
		_show_notification(LocalizationManager.get_text("progress_restoring", "Progress restoring...") if loaded else LocalizationManager.get_text("no_compatible_save", "No compatible save found."))
		get_viewport().set_input_as_handled()

func _build_notification_ui() -> void:
	_notification_layer = CanvasLayer.new()
	_notification_layer.layer = 90
	add_child(_notification_layer)
	_notification_label = Label.new()
	_notification_label.position = Vector2(18, 12)
	_notification_label.add_theme_font_size_override("font_size", 10)
	_notification_label.add_theme_color_override("font_color", Color("#D8E2DC"))
	_notification_label.add_theme_color_override("font_shadow_color", Color("#253237"))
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

func _build_death_ui() -> void:
	_death_layer = CanvasLayer.new()
	_death_layer.layer = 100
	_death_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	_death_layer.visible = false
	add_child(_death_layer)

	var dimmer := ColorRect.new()
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.color = Color("#253237")
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	_death_layer.add_child(dimmer)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.add_child(center)

	_death_panel = PanelContainer.new()
	_death_panel.custom_minimum_size = Vector2(310, 174)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#253237")
	panel_style.border_color = Color("#5C6B73")
	panel_style.set_border_width_all(2)
	panel_style.set_content_margin_all(18)
	_death_panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(_death_panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	_death_panel.add_child(content)

	_death_heading = Label.new()
	_death_heading.text = LocalizationManager.get_text("death_heading", "ALEX IS DOWN")
	_death_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_heading.add_theme_font_size_override("font_size", 18)
	_death_heading.add_theme_color_override("font_color", Color("#D8E2DC"))
	content.add_child(_death_heading)

	_death_message = Label.new()
	_death_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_death_message.add_theme_font_size_override("font_size", 10)
	_death_message.add_theme_color_override("font_color", Color("#9DB4C0"))
	content.add_child(_death_message)

	_retry_button = Button.new()
	_retry_button.custom_minimum_size = Vector2(0, 38)
	_retry_button.text = LocalizationManager.get_text("retry_checkpoint", "RETRY LAST CHECKPOINT [R]")
	_retry_button.pressed.connect(retry_after_death)
	content.add_child(_retry_button)

	_death_hint = Label.new()
	_death_hint.text = LocalizationManager.get_text("death_story_preserved", "Story, evidence and completed objectives are preserved.")
	_death_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_hint.add_theme_font_size_override("font_size", 8)
	_death_hint.add_theme_color_override("font_color", Color("#9DB4C0"))
	content.add_child(_death_hint)

func has_compatible_save() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = _parse_save_json(file.get_as_text())
	file.close()
	return _is_compatible_payload(parsed)


func _parse_save_json(source: String) -> Variant:
	var parser := JSON.new()
	if parser.parse(source) != OK:
		return null
	return parser.data


func _is_compatible_payload(parsed: Variant) -> bool:
	if not parsed is Dictionary or int(parsed.get("format_version", -1)) != FORMAT_VERSION:
		return false
	var game_data: Variant = parsed.get("game_state", null)
	var checkpoint: Variant = parsed.get("checkpoint", null)
	if not game_data is Dictionary or not checkpoint is Dictionary:
		return false
	if int(game_data.get("save_version", -1)) != 1 or not game_data.get("values", null) is Dictionary:
		return false
	if not game_data.get("completed_quests", null) is Array:
		return false
	if not game_data.get("collected_evidence", null) is Array:
		return false
	if not game_data.get("evidence_records", null) is Array:
		return false
	for record in game_data["evidence_records"]:
		if not record is Dictionary:
			return false
	if not game_data.get("puzzle_flags", null) is Dictionary:
		return false
	if not game_data.get("active_quests", null) is Dictionary:
		return false
	if not GameState._is_valid_active_quests(game_data["active_quests"]):
		return false
	# Continue must be disabled for payloads that pass the outer envelope but fail
	# GameState import rules (types, numeric ranges, finite values, and list contents).
	var state_validator: Node = load("res://scripts/game_state.gd").new()
	var state_payload_valid: bool = state_validator.import_save(game_data)
	state_validator.free()
	if not state_payload_valid:
		return false
	var scene_path := str(checkpoint.get("scene_path", ""))
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return false
	var position: Variant = checkpoint.get("player_position", null)
	if not position is Array or position.size() != 2:
		return false
	if not (position[0] is int or position[0] is float) or not (position[1] is int or position[1] is float):
		return false
	if not is_finite(float(position[0])) or not is_finite(float(position[1])):
		return false
	var health: Variant = checkpoint.get("health", null)
	var stamina: Variant = checkpoint.get("stamina", null)
	if not (health is int or health is float) or not (stamina is int or stamina is float):
		return false
	if not is_finite(float(health)) or not is_finite(float(stamina)):
		return false
	if float(health) < 0.0 or float(health) > PlayerController.MAX_HEALTH:
		return false
	if float(stamina) < 0.0 or float(stamina) > PlayerController.MAX_STAMINA:
		return false
	return true

func has_checkpoint() -> bool:
	if _checkpoint.is_empty():
		return false
	var scene_path := str(_checkpoint.get("scene_path", ""))
	return not scene_path.is_empty() and ResourceLoader.exists(scene_path)

func show_death_screen() -> void:
	if _death_layer == null:
		return
	var checkpoint_available := has_checkpoint()
	_death_message.text = LocalizationManager.get_text("death_return_checkpoint", "Return to your last saved checkpoint.") if checkpoint_available else LocalizationManager.get_text("death_no_checkpoint", "No checkpoint exists. Restart this scene from its beginning.")
	_retry_button.text = LocalizationManager.get_text("retry_checkpoint", "RETRY LAST CHECKPOINT [R]") if checkpoint_available else LocalizationManager.get_text("restart_scene", "RESTART SCENE [R]")
	_death_layer.visible = true

func retry_after_death() -> void:
	if _death_layer == null or not _death_layer.visible:
		return
	if has_checkpoint():
		if load_game():
			_death_layer.visible = false
			_show_notification(LocalizationManager.get_text("progress_restoring", "Progress restoring..."))
		else:
			_death_message.text = "The saved checkpoint could not be loaded. Your current progress has not been reset."
		return

	var scene := get_tree().current_scene
	if scene == null or scene.scene_file_path.is_empty():
		_death_message.text = "This scene cannot be restarted automatically."
		return
	# Restore only combat resources; narrative variables, evidence and quests remain untouched.
	GameState.set_value("Health", PlayerController.MAX_HEALTH)
	GameState.set_value("Stamina", PlayerController.MAX_STAMINA)
	var error := get_tree().change_scene_to_file(scene.scene_file_path)
	if error == OK:
		_death_layer.visible = false
	else:
		_death_message.text = "Scene restart failed. Please return to the title screen."

func _capture_checkpoint() -> bool:
	var scene := get_tree().current_scene
	var player := get_tree().get_first_node_in_group("player") as PlayerController
	if scene == null or scene.scene_file_path.is_empty() or player == null:
		return false
	_checkpoint = {
		"scene_path": scene.scene_file_path,
		"player_position": [player.global_position.x, player.global_position.y],
		"health": player.health,
		"stamina": player.stamina
	}
	return true

func save_game() -> bool:
	if not _capture_checkpoint():
		push_warning("Save skipped because the active scene has no player checkpoint.")
		return false
	var payload := {
		"format_version": FORMAT_VERSION,
		"saved_at": Time.get_datetime_string_from_system(true),
		"game_state": GameState.export_save(),
		"checkpoint": _checkpoint.duplicate(true)
	}
	return _write_payload_atomically(payload)


func _write_payload_atomically(payload: Dictionary, destination_path: String = SAVE_PATH) -> bool:
	# The optional destination keeps the exact production write path testable without
	# touching a player's real save file from automated validation.
	var temporary_path := destination_path + ".tmp"
	var backup_path := destination_path + ".bak"
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		push_error("Could not open temporary save file: %s" % FileAccess.get_open_error())
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		push_error("Temporary save write failed: %s" % error_string(write_error))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary_path))
		return false

	var destination := ProjectSettings.globalize_path(destination_path)
	var temporary := ProjectSettings.globalize_path(temporary_path)
	var backup := ProjectSettings.globalize_path(backup_path)
	var had_previous_save := FileAccess.file_exists(destination_path)
	if had_previous_save and FileAccess.file_exists(backup_path):
		DirAccess.remove_absolute(backup)
	if had_previous_save:
		var backup_error := DirAccess.rename_absolute(destination, backup)
		if backup_error != OK:
			push_error("Could not preserve the previous save: %s" % error_string(backup_error))
			DirAccess.remove_absolute(temporary)
			return false

	var commit_error := DirAccess.rename_absolute(temporary, destination)
	if commit_error != OK:
		push_error("Could not commit the new save: %s" % error_string(commit_error))
		if had_previous_save:
			var rollback_error := DirAccess.rename_absolute(backup, destination)
			if rollback_error != OK:
				push_error("Save rollback also failed: %s" % error_string(rollback_error))
		DirAccess.remove_absolute(temporary)
		return false

	return true

func load_game() -> bool:
	if _restoring_checkpoint:
		return false
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = _parse_save_json(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return false

	# Backward compatibility: earlier builds stored GameState.export_save() directly.
	if int(parsed.get("save_version", -1)) == 1:
		_checkpoint = {}
		return GameState.import_save(parsed)

	if not _is_compatible_payload(parsed):
		return false
	var game_data: Dictionary = parsed["game_state"]
	var checkpoint_data: Dictionary = parsed["checkpoint"]
	# Validate the entire envelope before mutating the live narrative state.
	if not GameState.import_save(game_data):
		return false
	_checkpoint = checkpoint_data.duplicate(true)
	if not _checkpoint.is_empty():
		_restoring_checkpoint = true
		call_deferred("_restore_checkpoint_after_scene_change")
	return true

func _restore_checkpoint_after_scene_change() -> void:
	var target_scene := str(_checkpoint.get("scene_path", ""))
	if target_scene.is_empty() or not ResourceLoader.exists(target_scene):
		push_warning("Saved checkpoint scene is unavailable: %s" % target_scene)
		_restoring_checkpoint = false
		return
	# Recreate even when loading the current chapter: node-local stages, timers,
	# enemies and props must be rebuilt from the imported puzzle flags.
	var current_scene := get_tree().current_scene
	var old_instance_id: int = current_scene.get_instance_id() if is_instance_valid(current_scene) else 0
	var error := get_tree().change_scene_to_file(target_scene)
	if error != OK:
		push_warning("Could not restore checkpoint scene: %s" % target_scene)
		_restoring_checkpoint = false
		return
	var scene_ready := false
	for frame_index in range(RESTORE_WAIT_FRAMES):
		await get_tree().process_frame
		current_scene = get_tree().current_scene
		if is_instance_valid(current_scene) and current_scene.scene_file_path == target_scene and current_scene.get_instance_id() != old_instance_id:
			scene_ready = true
			break
	if not scene_ready:
		push_warning("Timed out while waiting for checkpoint scene: %s" % target_scene)
		_restoring_checkpoint = false
		return

	var player: PlayerController = null
	for frame_index in range(RESTORE_WAIT_FRAMES):
		player = get_tree().get_first_node_in_group("player") as PlayerController
		if player != null:
			break
		await get_tree().process_frame
	if player == null:
		push_warning("Checkpoint loaded, but no PlayerController joined the player group.")
		_restoring_checkpoint = false
		return

	var saved_position: Variant = _checkpoint.get("player_position", [])
	if saved_position is Array and saved_position.size() == 2:
		player.global_position = Vector2(float(saved_position[0]), float(saved_position[1]))
	player.health = clampf(float(_checkpoint.get("health", GameState.values.get("Health", 100.0))), 0.0, PlayerController.MAX_HEALTH)
	player.stamina = clampf(float(_checkpoint.get("stamina", 100.0)), 0.0, PlayerController.MAX_STAMINA)
	player.is_defeated = false
	player._invulnerability_timer = 0.0
	player._knockback_velocity = Vector2.ZERO
	player.health_changed.emit(player.health, PlayerController.MAX_HEALTH)
	player.stamina_changed.emit(player.stamina, PlayerController.MAX_STAMINA)
	GameState.set_value("Health", player.health)
	GameState.set_value("Stamina", player.stamina)
	checkpoint_restored.emit(target_scene)
	_restoring_checkpoint = false

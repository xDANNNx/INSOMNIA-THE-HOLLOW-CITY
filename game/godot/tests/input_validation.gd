extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func _has_button(action: StringName, button: JoyButton) -> bool:
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadButton and event.button_index == button:
			return true
	return false

func _has_key(action: StringName, code: int) -> bool:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey and event.physical_keycode == code:
			return true
	return false

func run() -> void:
	assert(_has_button(&"sprint", JOY_BUTTON_LEFT_STICK))
	assert(_has_button(&"crouch", JOY_BUTTON_RIGHT_STICK))
	assert(_has_button(&"flashlight", JOY_BUTTON_LEFT_SHOULDER))
	assert(_has_button(&"attack", JOY_BUTTON_X))
	assert(not root.get_node("SettingsManager").set_keybind("sprint", KEY_E))
	assert(not root.get_node("SettingsManager").set_keybind("sprint", KEY_ESCAPE))
	assert(root.get_node("SettingsManager").set_keybind("sprint", KEY_T))
	assert(_has_key(&"sprint", KEY_T) and not _has_key(&"sprint", KEY_SHIFT))
	assert(_has_button(&"sprint", JOY_BUTTON_LEFT_STICK))
	assert(root.get_node("SettingsManager").set_keybind("sprint", KEY_SHIFT))
	var player: Variant = load("res://scripts/player_controller.gd").new()
	player._update_crouch_input(true, true, true)
	assert(player.is_crouching)
	player._update_crouch_input(true, false, false)
	assert(not player.is_crouching)
	player._update_crouch_input(false, true, true)
	assert(player.is_crouching)
	player._update_crouch_input(false, false, false)
	assert(player.is_crouching)
	player._update_crouch_input(false, true, true)
	assert(not player.is_crouching)
	player._update_crouch_input(false, true, false)
	assert(not player.is_crouching)
	player._update_crouch_input(true, false, false)
	assert(not player.is_crouching)
	player.free()
	print("Input validation passed")
	quit(0)

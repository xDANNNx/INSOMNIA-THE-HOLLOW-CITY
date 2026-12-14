extends Node
## Central input contract. Gameplay reads actions, never device-specific keys.

const ACTIONS := {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"move_up": [KEY_W, KEY_UP],
	"move_down": [KEY_S, KEY_DOWN],
	"interact": [KEY_E, KEY_SPACE, KEY_ENTER],
	"pause": [KEY_ESCAPE],
	"sprint": [KEY_SHIFT],
	"crouch": [KEY_CTRL],
	"case_file": [KEY_I], "listen": [KEY_Q],
	"flashlight": [KEY_F],
	"attack": [KEY_J],
	"block": [KEY_K],
	"dodge": [KEY_L],
}

func _ready() -> void:
	for action_name in ACTIONS:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
	apply_keyboard_bindings()
	_add_gamepad_defaults()
	SettingsManager.apply_input_settings()


func apply_keyboard_bindings() -> void:
	for action_name in ACTIONS:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		# Remove project defaults before applying saved bindings; otherwise old keys
		# remain active after a user remaps an action.
		for old_event in InputMap.action_get_events(action_name):
			if old_event is InputEventKey:
				InputMap.action_erase_event(action_name, old_event)
		var configured_keys: Array = SettingsManager.get_keybinds(action_name)
		if configured_keys.is_empty():
			configured_keys = ACTIONS[action_name]
		for keycode in configured_keys:
			if int(keycode) <= KEY_NONE:
				continue
			var event := InputEventKey.new()
			event.physical_keycode = int(keycode)
			InputMap.action_add_event(action_name, event)

func _add_gamepad_defaults() -> void:
	_add_joy_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_add_joy_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	_add_joy_axis("move_up", JOY_AXIS_LEFT_Y, -1.0)
	_add_joy_axis("move_down", JOY_AXIS_LEFT_Y, 1.0)
	var pause_event := InputEventJoypadButton.new()
	pause_event.button_index = JOY_BUTTON_START
	if not InputMap.action_has_event("pause", pause_event):
		InputMap.action_add_event("pause", pause_event)
	var interact_event := InputEventJoypadButton.new()
	interact_event.button_index = JOY_BUTTON_A
	if not InputMap.action_has_event("interact", interact_event):
		InputMap.action_add_event("interact", interact_event)
	_add_joy_button("case_file", JOY_BUTTON_BACK)
	_add_joy_button("listen", JOY_BUTTON_RIGHT_SHOULDER)
	_add_joy_button("attack", JOY_BUTTON_X)
	_add_joy_button("block", JOY_BUTTON_Y)
	_add_joy_button("dodge", JOY_BUTTON_B)
	_add_joy_button("sprint", JOY_BUTTON_LEFT_STICK)
	_add_joy_button("crouch", JOY_BUTTON_RIGHT_STICK)
	_add_joy_button("flashlight", JOY_BUTTON_LEFT_SHOULDER)

func _add_joy_axis(action_name: String, axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	if not InputMap.action_has_event(action_name, event):
		InputMap.action_add_event(action_name, event)

func _add_joy_button(action_name: String, button_index: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button_index
	if not InputMap.action_has_event(action_name, event):
		InputMap.action_add_event(action_name, event)

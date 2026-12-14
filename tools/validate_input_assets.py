#!/usr/bin/env python3
from pathlib import Path
root = Path(__file__).resolve().parents[1] / "game/godot"
router = (root / "scripts/input_router.gd").read_text()
for action, button in {"sprint":"LEFT_STICK", "crouch":"RIGHT_STICK", "flashlight":"LEFT_SHOULDER", "attack":"X", "block":"Y", "dodge":"B"}.items():
    assert f'_add_joy_button("{action}", JOY_BUTTON_{button})' in router, action
settings = (root / "scripts/settings_manager.gd").read_text()
assert 'get_keybinds(other).has(physical_keycode)' in settings
assert 'InputRouter.apply_keyboard_bindings()' in settings
player = (root / "scripts/player_controller.gd").read_text()
assert 'Input.is_action_just_pressed("crouch")' in player
assert 'func _update_crouch_input(' in player
assert (root / 'tests/input_validation.gd').is_file()
print('Input wiring static validation passed: six gamepad bindings, conflict guard, crouch mode and runtime test.')

# INSOMNIA — Godot 4 project

This is the new native game project. Open **this folder** in Godot 4 (Compatibility renderer).

## First playable foundation
- Main scene: `scenes/main.tscn`
- Unified keyboard/gamepad action map: `scripts/input_router.gd`
- Canonical JSON loader: `scripts/content_database.gd` and `data/`
- Data-driven dialogue and choices: `scripts/dialogue_manager.gd`
- JSON-driven quest objectives: `scripts/quest_manager.gd`
- Shared story state: `scripts/game_state.gd`
- Platform-neutral save API: `scripts/save_manager.gd`
- Player walk/sprint/crouch and emitted footstep noise.
- Guard patrol, hearing investigation, search, return and basic directional vision.
- Initial cover zones and a basic touch directional pad and interaction controls.
- Close-range evidence interaction with the established 28-unit design radius.

## Controls
- WASD / arrows: move
- E / Space / Enter: interact
- Shift: sprint
- Ctrl: crouch
- I: case-file status
- Ctrl+F5: save; Ctrl+F9: load

## Important
This is the first migration foundation and a small systems test room, not the completed eight-chapter game. Existing HTML prototypes and canonical JSON/story documents remain in the repository as migration references. No final Windows/mobile export is claimed yet.

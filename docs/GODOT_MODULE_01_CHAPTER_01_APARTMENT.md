# Godot Module 01 — Chapter 01 Apartment Slice

## Scope delivered
A first Godot-native room for **Cadence of the Dead** is now the project's boot scene.

- Scene: `game/godot/scenes/chapter_01_apartment.tscn`
- Script: `game/godot/scripts/chapter_01_apartment.gd`
- Main scene reference: `game/godot/project.godot`

## Implemented interactions
The apartment routine quest is loaded from the canonical Chapter 01 quest data:
- `wash_face`
- `take_sleeping_pills`
- `dress_for_work`

Each action completes its matching quest objective. Once all three are completed, the quest manager records the routine as complete. The exit remains interactable but does not advance to a fabricated scene.

A brief mirror apparition is triggered once when Alex approaches the mirror. It is visual only and does not introduce new dialogue or alter the canon.

## Input and interaction
- Keyboard: WASD / arrows; E, Space or Enter to interact.
- Gamepad: shared actions from InputRouter.
- Touch: directional buttons and an interact button are shown only when Godot reports a touchscreen.
- The interaction radius remains exactly 28 world units.
- Only the nearest available interactable displays the subtle corner FX.
- No floating object labels, waypoint arrows, objective banners or solution glows.

## Persistence
The routine objectives use QuestManager and GameState. Completed objective flags are included in the existing JSON save record. On loading the scene, already-completed routine objects remain completed.

## Technical notes
- Uses the project's 640×360 logical canvas and established four-colour blue-grey palette.
- The room and props are currently primitive pixel-style geometry drawn in GDScript, not final production art.
- Collision is present for room boundaries and partitions; furniture collision and final Y-sorting are not complete.
- The exit is a non-transitioning placeholder until the Metro/OmniCorp sequence is implemented.

## Verification status
Static source review confirms the scene resource points to the new script, the project boot path references the scene, and the three objective IDs match the canonical Chapter 01 quest definition. JSON content is retained unchanged.

Godot Editor is not installed in the current execution environment. Therefore no Godot parser run, live scene launch, input-device test, or Windows export has been performed. This module is source-authored, not runtime-certified.

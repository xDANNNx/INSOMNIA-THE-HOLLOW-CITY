# INSOMNIA — Migration to Godot 4

## Engine decision
Godot 4 is now the target engine. The primary release target remains Windows 10/11. Web, Android and iOS remain secondary targets and must pass their own export and device tests before being described as supported.

## Preservation policy
- `docs/STORY_BIBLE.md` remains the canonical narrative source. No character, dialogue, chapter beat, ending, or countdown discrepancy is silently changed.
- Existing JSON content remains the source for quests, dialogue, puzzle design, chapter fragments and save migration.
- Existing HTML5 prototypes are retained as behavioral references; they are not the shipping game.
- Construct 3 planning documents are historical references until each is replaced by a Godot-specific implementation or migration note.

## New project location
Open `game/godot/project.godot` with Godot 4. Use Godot 4.4+; desktop defaults to Forward+ for Vulkan / Direct3D 12 support, with Compatibility/OpenGL fallback enabled. Mobile remains on Compatibility until device profiling validates a stronger profile.

## Architecture
- `InputRouter`: maps keyboard and gamepad input to named gameplay actions. Touch controls will call the same actions; gameplay scripts must not depend on touch UI.
- `ContentDatabase`: loads the canonical dialogue/quest, puzzle, Chapter 02 and save-schema JSON into the runtime project.
- `DialogueManager`: displays data-driven dialogue lines and choice options, applying their declared story effects.
- `QuestManager`: starts quests, tracks objectives, applies completion effects and unlocks follow-up quests; active objective progress is saved.
- `GameState`: shared narrative variables, quest completion, evidence and puzzle flags.
- `SaveManager`: versioned JSON save through Godot's `user://` storage abstraction.
- `SettingsManager`: separate persistent user preferences, display/audio application and quality presets.
- `SettingsMenu`: pause-accessible categories for Options, Gameplay, Display, Graphics, Audio, Mouse & Keyboard and Controller.
- `PlayerController`: eight-direction movement, walk/sprint/crouch and periodic footstep noise.
- `GuardAI`: patrol, investigate, search and return states with abstract game-world hearing and directional vision.
- `Interactable`: nearest-range interaction; existing 28-unit proximity rule is retained.
- `Cover zones`: initial abstract cover volumes mark the player hidden for the guard perception check.
- `Touch`: basic directional controls and an interact button use the same gameplay actions. Responsive layout and device testing remain outstanding.
- Scene tree and UI will be expanded chapter-by-chapter; one shared gameplay state serves every platform.

## Migration phases
1. **Foundation (started):** valid Godot project configuration, boot scene, input abstraction, player, guard, interaction, state and save services.
2. **Vertical slice:** replace the isolated OmniCorp HTML scene with Godot-native room geometry, collision, camera, stealth feedback, case file and evidence persistence.
3. **Chapter 01 (in progress):** apartment morning routine and mirror flash are authored in Godot; metro, OmniCorp report choice, Maya clinic meeting, fire sequence, tutorial brawl and basement transition remain.
4. **Chapter 02:** basement Seven Rules puzzle, optional Marcus conversation, OmniCorp infiltration and cross-chapter evidence.
5. **Shared systems:** puzzle framework and complete quest-to-scene integration, combat, insomnia effects, audio, accessibility and endings.
6. **Content production:** chapters 03–08, side missions, boss encounters, cutscenes and three canonical endings.
7. **Platform QA:** Windows first, then web and mobile builds, gamepad/touch UX, save migration, performance and accessibility.
8. **Release:** installer/package, settings, credits, localization and verified builds.

## Acceptance gates
- Project opens in Godot 4 without parse/import errors.
- Main scene runs with no script errors.
- Keyboard and gamepad actions call the same gameplay methods.
- No objective arrows, floating hints, solution glows or waypoint markers.
- Interactable feedback only appears within the 28-unit interaction radius.
- No platform is marked supported until an exported build is tested on that platform.

## Graphics API policy
Godot 4.4+ Forward+/Mobile supports Vulkan and Direct3D 12 rendering drivers on Windows. Godot's Compatibility renderer uses OpenGL; Direct3D 11 is not a native renderer and is only possible through an ANGLE-enabled packaging path. Renderer/driver changes happen at startup, not dynamically from a running menu. NVIDIA, AMD and Intel GPU support is determined by the APIs and feature levels exposed by their drivers; Intel Core and AMD Ryzen CPUs use the same x86-64 game build.

## Current limitations
This initial foundation is authored but has not yet been run in the Godot editor or exported. Guard navigation is direct steering rather than production pathfinding. responsive touch polish, chapter scene conversion, quest/puzzle runtime, combat, audio and complete save migration are not yet implemented.

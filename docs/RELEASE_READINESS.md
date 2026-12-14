# INSOMNIA: THE HOLLOW CITY — Release Readiness

**Status:** Active development. The project is not yet a complete, release-ready game.

## Previous verified baseline

- Godot 4.4 project import and script parsing passed.
- Configured title screen launched in headless mode.
- Save-state validation and atomic restore tests passed.
- All 24 scene files launched individually in headless smoke tests.
- Windows x86_64 export completed.
- Exported Windows executable launched in the Windows runner without reported Godot runtime errors.
- Installer build/install/launch/uninstall workflow is still running for the latest revision; do not mark it passed until the workflow reports success.

The recorded run above used Godot 4.4 and predates the current Godot 4.8 workflow. A fresh run for the current source has not been confirmed.

## Current source checks

- The project is configured for Godot 4.8-stable and Windows x86_64 export.
- Chapter scripts use the four approved cold art colors and install the shared isometric noir treatment; the content validator enforces both rules.
- Godot 4.8 local import, configured title startup, dialogue and save-state harnesses, all 24 packaged scenes, Windows x86_64 export, and a headless launch of the exported executable passed on 14 December 2026.
- `tools/validate_content_refs.py` passes against the current source, including palette, chapter treatment, story references and reachability.

## Implemented source, not yet proven as a complete playthrough

- Main story scene graph contains all eight chapter scenes and three ending conditions.
- Dialogue, quest, evidence, save, settings, localization, combat, stealth and chapter progression systems are present in source.
- The opening cinematic has been expanded to 90 seconds across eight authored shots, with localized tagline and skip prompt in all nine languages.
- The new opening timeline and its locale keys are checked by tools/validate_content_refs.py.

Headless scene startup does not prove that every mission, choice, combat encounter, puzzle, checkpoint, ending or platform input path works during a human playthrough.

## Release blockers

1. **Interactive campaign QA:** play Chapters 01–08 in order; test all scene transitions, objectives, choices, clues, failures, boss fights, save/load, death/retry and all three endings.
2. **Bilingual character voices:** the voice manifest contains 42 required line records. At the time of this audit, 1 record is marked as an external pilot pending approval and 41 are marked not_generated. Arabic and English dialogue audio is therefore not complete. Missing audio must continue to fall back safely to subtitles.
3. **Final art and animation:** current chapter environments and some character visuals still use procedural placeholder geometry. Replace and verify production pixel-art sprites, portraits, tile sets, environment animations and cinematic acting without breaking the four-colour palette.
4. **Audio implementation:** finish ambience, music, combat and interaction sound design; confirm audio buses and language-specific voice playback in a real build.
5. **Input/device QA:** test keyboard/mouse and gamepad on Windows; test touch controls only after a dedicated mobile build and device pass.
6. **Platform release QA:** verify the installed Windows build on real Windows 10 and Windows 11 systems, then validate any secondary platform separately.

## Required release gate

Do not label the game complete or publish a final release until the interactive campaign QA, required voice assets, production art pass, Windows installer test and final regression suite all pass. Keep the current successful headless and export checks as baseline CI gates.


## Shared isometric environment pass — 14 December 2026

- Added `scripts/iso_world_kit.gd`, a reusable 2.5D environment dressing layer with theme variants.
- Integrated the kit into all 21 chapter environment scripts: street, metro, office, apartment, clinic, underground, ruins, rooftop and surreal locations.
- Added `assets/iso/environment_prop_atlas.svg` and its source documentation.
- The new art layer is procedural and palette-locked. It improves environmental consistency, but does not replace final character sprite sheets, bespoke animated NPCs, portraits, voice recordings, or authored cinematic animation.

**Verification:** GitHub Actions run 49354078413 is validating the new class and every packaged scene. Until that run completes successfully, do not treat this visual pass as engine-verified. Even after CI passes, the game still requires an interactive Windows playthrough and the release gates above.

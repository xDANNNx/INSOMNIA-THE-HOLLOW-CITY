# INSOMNIA: THE HOLLOW CITY — Release Readiness

**Status:** Active development. The project is not yet a complete, release-ready game.

## Verified in the latest CI run

- Godot 4.4 project import and script parsing passed.
- Configured title screen launched in headless mode.
- Save-state validation and atomic restore tests passed.
- All 24 scene files launched individually in headless smoke tests.
- Windows x86_64 export completed.
- Exported Windows executable launched in the Windows runner without reported Godot runtime errors.
- Installer build/install/launch/uninstall workflow is still running for the latest revision; do not mark it passed until the workflow reports success.

Latest workflow: https://github.com/xDANNNx/INSOMNIA-THE-HOLLOW-CITY/actions/runs/49292248035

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

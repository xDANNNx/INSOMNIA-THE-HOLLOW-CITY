# INSOMNIA: THE HOLLOW CITY — v0.1.1 Playtest

This Godot 4.8 Windows playtest updates the chapter environments to follow the approved Pixel Noir direction: a slight isometric angle, four cold tones, hard shadows, readable architectural layers, and restrained effects.

## Play

- **New Game** starts the opening sequence and Chapter 01.
- **Continue** resumes a compatible checkpoint.
- **WASD / arrow keys:** move
- **E / Space / Enter:** interact
- **Shift:** sprint · **Ctrl:** crouch
- **I:** case file · **Esc:** pause and settings
- **Ctrl+F5:** save · **Ctrl+F9:** load

## Windows downloads

### Portable

Download `INSOMNIA-Windows-x86_64.zip`, extract both files into one folder, and run `INSOMNIA.exe`.

### Installer

Download and run `INSOMNIA-Setup-x64.exe`. It installs for the current Windows user and adds an uninstall entry.

Verify either download with `SHA256SUMS.txt`.

## Visual updates

- Removed the full-screen line and diamond overlay that crossed floors, walls, characters, props, and interface elements.
- Added scene-bounded isometric floor seams and separated the basement wall from its tiled floor.
- Rebuilt the opening street from the matching Chapter 01 isometric art panel in the provided pack; added playable road and vehicle collision, the metro stair interaction, and sparse rain streaks. The pack's file named `level_01_the_alley.png` is labeled Industrial Yard, so it is not used as the alley backdrop.
- Refined the apartment composition: moved the floor seams to the foreground, separated the sink and desk, and integrated the pack's desk, chair, and cabinet sprites with hard occluders.
- Made the status panel and interaction/dialogue backplates opaque so scene details do not show through text.
- Applied the same four-tone treatment across all eight chapters.

## Build and scope

- Godot 4.8-stable, Windows x86_64, Compatibility renderer.
- The 640×360 game view uses the approved four-tone cold Pixel Noir palette.
- Godot import, save-state and dialogue checks, all packaged scenes, Windows export, and exported headless startup passed for this build.
- This is a pre-release playtest, not a final release. Full campaign, branch, ending, device, audio, and production-art QA is still outstanding; some visuals remain procedural placeholders.
- The Windows package is unsigned.

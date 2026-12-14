# INSOMNIA: THE HOLLOW CITY — v0.1.0 Playtest

This is the first Windows playtest build. The repository contains all eight chapter flows, but a complete human playthrough has not yet been verified. Treat this as an early playable build, not a final release.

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

## Build details

- Godot 4.8-stable, Windows x86_64, Compatibility renderer.
- The 640×360 game view uses the four-tone cold Pixel Noir palette.
- Initial scene, save-state and dialogue checks, all 24 packaged scenes, Windows export, and exported headless startup passed with Godot 4.8.

## Known limitations

- The full campaign, all branches and all three endings have not been playtested end to end.
- Some characters and environments still use procedural placeholder art; production animation and final pixel-art assets are outstanding.
- Final Arabic/English dialogue recordings, music and sound effects are incomplete. Missing voice files fall back to subtitles.
- The Windows package is unsigned.

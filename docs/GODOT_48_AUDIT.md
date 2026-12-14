# Godot 4.8 Compatibility Audit

**Audit date:** 14 December 2026  
**Target:** Godot 4.8-stable, Windows 10/11, 2D pixel-art project  
**Status:** Source-level corrections committed; a fresh Godot 4.8 CI run and interactive campaign QA are still required. This document is not a release certification.

## Scope inspected

- `game/godot/project.godot` and Windows export preset.
- Godot validation and Windows export workflows.
- Save/checkpoint manager and save-state test harness.
- Dialogue manager, voice manager, localization/settings services.
- Chapter scripts for Chapters 01–08 and their scene-transition/dialogue entry points.
- Voice manifest and dialogue audio bus.

## Corrections committed

1. Migrated the remaining Godot 3 `PoolStringArray` values in `export_presets.cfg` to Godot 4 `PackedStringArray()`.
2. Set the renderer to `gl_compatibility`, matching the project's 2D pixel-art and broad Windows hardware target instead of the mismatched Forward+ setting.
3. Made the DialogueManager build its UI synchronously in `_ready`. Previously, it deferred UI construction, so a chapter could call `start_dialogue()` before `_panel`, `_body`, and related controls existed.
4. Made VoiceManager create its AudioStreamPlayer synchronously in `_ready`. Previously, the first dialogue line could be requested before the deferred player initialization completed.
5. Added a headless regression scene that checks dialogue UI/audio service readiness and starts the canonical `D01_MAYA_CLINIC` dialogue.
6. Extended Godot 4.8 validation to reject obsolete export preset syntax and verify the selected renderer and project feature version.

## Important findings that remain open

- The voice manifest lists 42 dialogue lines with two external pilot language assets awaiting approval; 82 of the 84 Arabic/English line-language recordings remain ungenerated. The external previews are not equivalent to committed in-game OGG assets.
- The chapter scripts and scenes have not been certified by a complete human playthrough. Headless scene startup does not validate combat balance, quest gating, all branch outcomes, save/restore across every chapter, or the three endings.
- Static content-reference validation cannot prove every dynamically assembled ID or runtime node reference is valid.
- Some project documentation still contains historical Godot 4.4 references and older statements that the editor/build had not yet been run. Treat those as historical notes, not current compatibility evidence.
- A fresh Godot 4.8 Actions run for the latest commits has not yet been confirmed. Do not treat these source changes as passing the engine until the workflow result is green.

## Required release gates

1. Godot 4.8 headless editor import with zero script/resource errors.
2. Dialogue runtime regression test and save-state tests pass.
3. Every scene starts without errors, and every chapter transition is exercised.
4. Full playthrough from New Game to each of the three endings, including reloads from checkpoints.
5. Windows x64 export, portable launch, installer install/launch/uninstall.
6. Verify all packaged resources, especially audio/font files, are present and loadable.
7. Separate human QA on Windows 10 and Windows 11.

## Commits

- Export preset migration: `6591dd8e400442ab1bc722bb5df16dc7d63449e4`
- Dialogue UI initialization: `753b581ca89e3f9d237cef2b47137b5cebd78b49`
- Voice player initialization: `907a9ab3d96cf0e33175b55ea8927eda70b8bb4e`
- Dialogue runtime regression test and workflow: `fc023e6b370ec5f551441e4f2a106bc2164a4ab9`
- Renderer compatibility: `8bc014614ea1051a2ec7f57a1cb8878386814f7e`
- Renderer/export validation gates: `ac95f6b6a7252b082f9936431b9bf7a12a48d81d`

## Visual, subtitle and audio integration pass — 14 December 2026

### Changes committed
- Dialogue presentation now renders on CanvasLayer 100, above the vitals HUD (layer 15) and other ordinary HUD layers.
- Dialogue panel moved into a dedicated lower safe-area region with wider side margins and additional subtitle line height.
- Subtitle text follows the selected script direction (RTL for Arabic, LTR otherwise) and uses matching horizontal alignment.
- The Language category now exposes one global interface-language selector; it applies the same language to subtitles and maps Arabic to Arabic voice preference, all other supported locales to English voice preference until their voice packs exist.
- Voice playback now applies the saved voice-volume preference and logs an explicit warning when a referenced file cannot be loaded.
- Alex's procedural placeholder drawing was replaced with a layered three-quarter pixel-noir silhouette, separate feet/coat/head planes and a grounded contact shadow.

### Not yet completed — do not mark as fixed
- The 2.5D visual direction is not yet implemented across all eight chapters. Existing chapter environments still rely heavily on flat procedural primitives and require a complete isometric environment/art pass, depth sorting, character animation sets, foreground occlusion and cinematic camera work.
- No full Arabic/English dialogue audio pack is present in the repository. VoiceManager can play correctly named OGG files, but it cannot play files that have not been generated and added to `audio/voice/`. The previous external MP3 pilot is not packaged as an offline game asset.
- Ambient soundtrack, environment loops, combat and interaction sound effects are still incomplete.
- Latest source edits have been committed, but a fresh Godot 4.8 CI result and human in-engine visual/audio verification are still required.

## Shared art direction pass — 14 December 2026

- Replaced off-palette paint colors throughout the Godot scripts with the four approved cold tones; alarm, warning and low-health states now use contrast and labels within that palette.
- Updated the clear color to the deep palette tone and simplified the shared chapter floor treatment to hard-edged isometric seams with six sparse motes.
- Every chapter script installs the shared visual treatment. `tools/validate_content_refs.py` now rejects off-palette color literals and chapters missing that treatment.
- Corrected the Godot project guide to describe the active Compatibility renderer, Godot 4.8 workflows and actual release gates.
- Godot 4.8 editor import, title startup, save/dialogue harnesses, all 24 scene launches and Windows x86_64 export plus exported headless startup pass locally. Static content validation also passes.
- Interactive chapter QA, final art/animation and audio remain open; the headless checks do not certify those release gates.

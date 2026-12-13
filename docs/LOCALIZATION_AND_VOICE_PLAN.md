# Localization and Character Voice Pipeline

## Supported player-facing languages

The interface locale catalogue includes:
- English (`en`)
- Simplified Chinese (`zh_CN`)
- Spanish (`es`)
- French (`fr`)
- German (`de`)
- Russian (`ru`)
- Japanese (`ja`)
- Korean (`ko`)
- Arabic (`ar`)

Interface language and subtitle language are separate settings. Arabic interface layout switches to right-to-left. Locale labels and UI strings live in `game/godot/data/localization.json`; runtime lookup is handled by `LocalizationManager`.

## Narrative translation policy

The canonical story and dialogue source remains `data/dialogue_and_quests.json`. Each dialogue translation must be keyed by the exact dialogue ID and zero-based line index in `localization.json`. Do not translate or alter quest IDs, choice IDs, variable names, evidence IDs, or story conditions.

Current status:
- Settings interface labels have initial translations for all nine locales.
- English (`en`) is now populated for all 9 canonical dialogue groups and all 42 lines.
- Spanish (`es`) and French (`fr`) are populated for all 9 canonical dialogue groups and all 42 lines each. German (`de`) is now populated for all 9 groups and all 42 lines. Simplified Chinese, Russian, Japanese and Korean dialogue tables remain pending. Arabic remains the canonical source.
- Until a locale's line is translated, the game preserves the canonical Arabic source line rather than pretending an untranslated line is localized.
- Fonts with Arabic, Latin, Cyrillic, kana, Hangul and Simplified Chinese glyph coverage must be bundled and assigned as explicit font fallbacks before release exports. Do not rely on whichever fonts happen to be installed on a player's operating system.
- UI clipping, line wrapping, punctuation, RTL mixed-script names and subtitle safe areas must be reviewed per locale.

## Typography system\n\nThe game uses a restrained retro-terminal treatment for short labels and headings, while keeping dialogue and long-form text highly legible. The bundled font set is downloaded from the official Google Fonts repository by `tools/download_insomnia_fonts.ps1`: Noto Sans (Latin and Cyrillic), Noto Sans Mono (terminal-style UI accents), Noto Sans Arabic, Noto Sans SC, Noto Sans JP and Noto Sans KR. These families are licensed under the SIL Open Font License; keep the included `fonts/OFL.txt` with redistributed font assets. `scripts/typography_manager.gd` loads the files as optional font resources and assigns script fallbacks. Until the font download script is run, Godot's default font remains the fallback. The pixel-art identity is carried by spacing, palette and restrained mono labels rather than forcing pixel fonts onto scripts they do not support.\n\n## Voice-over languages

Character dialogue voice-over targets Arabic and English only. The independent voice-language preference is stored as `voice_language`; dialogue loudness uses the dedicated `Dialogue` audio bus.

Asset naming convention:

```
game/godot/audio/voice/{ar|en}/{speaker}/{dialogue_id}_{line_number_2_digits}.ogg
```

Example:

```
audio/voice/en/alex/d01_maya_clinic_01.ogg
audio/voice/ar/alex/d01_maya_clinic_01.ogg
```

The exact required recordings, speakers, dialogue IDs and source lines are listed in `game/godot/data/voice_manifest.json`. All listed recordings are currently marked `not_recorded`; no placeholder file should be presented as finished character acting. Missing voice files do not block dialogue; subtitles remain available.

## Completion gates

1. Complete and review the remaining four non-source dialogue locales (Simplified Chinese, Russian, Japanese and Korean), preserving dialogue IDs and zero-based line indices.
2. Record and edit every required Arabic and English performance, then place the OGG files at the manifest paths.
3. Run `tools/download_insomnia_fonts.ps1` to populate the bundled Noto font set (Latin/Cyrillic, Arabic, Simplified Chinese, Japanese and Korean), retain the OFL license, then review glyph coverage and layout in exported Windows builds.
4. Test interface switching, subtitle switching, RTL layout, voice selection, missing-file fallback, subtitle size and audio levels in an actual Godot runtime.

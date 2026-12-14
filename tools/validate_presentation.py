#!/usr/bin/env python3
from pathlib import Path
import json
root = Path(__file__).resolve().parents[1] / "game/godot"
loc = json.loads((root / "data/localization.json").read_text(encoding="utf-8"))
for locale, ui in loc["ui"].items():
    assert all(ui.get(k) for k in ("subtitle_language", "voice_language", "voice_fallback_note")), locale
menu = (root / "scripts/settings_menu.gd").read_text()
assert '"subtitle_language", LANGUAGE_IDS' in menu and '"voice_language", ["en", "ar"]' in menu
palette = (root / "scenes/pixel_noir_post_process.tscn").read_text()
assert 'layer = 8' in palette and 'insomnia_post_processing' in palette
assert (root / "insomnia_ui/skyline.png").read_bytes().startswith(b"\x89PNG\r\n\x1a\n")
assert 'SettingsManager.settings_changed.connect(_apply_quality)' in (root / "insomnia_vfx/effect.gd").read_text()
assert (root / "tests/presentation_validation.tscn").is_file()
print(f"Presentation static validation: {len(loc['ui'])} locales, independent language selectors, skyline, quality wiring and regression test present.")

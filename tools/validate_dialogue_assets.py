#!/usr/bin/env python3
"""Validate localized choices and supplied dialogue art; does not run Godot."""
import json
from pathlib import Path

root = Path(__file__).resolve().parents[1] / "game/godot"
read = lambda name: json.loads((root / "data" / name).read_text(encoding="utf-8"))
story = read("dialogue_and_quests.json")
localization = read("localization.json")
choices = read("choice_localization.json")
assert set(choices) == set(localization["ui"])
for locale, catalog in choices.items():
    for choice in story["choices"]:
        expected = {"prompt", *(option["id"] for option in choice["options"])}
        assert set(catalog[choice["id"]]) == expected, (locale, choice["id"])
        assert all(isinstance(text, str) and text.strip() for text in catalog[choice["id"]].values())
for name in ("Alex", "Kai", "Maya", "Vance", "Cross", "Marcus", "Henderson", "Hollow"):
    assert (root / "insomnia_ui/portraits" / (name + ".png")).read_bytes().startswith(b"\x89PNG\r\n\x1a\n")
for name in ("VironTerminal.ttf", "NotoKufiArabic-Regular.ttf"):
    assert (root / "insomnia_ui/fonts" / name).stat().st_size > 0
assert 'data/*.json' in (root / "export_presets.cfg").read_text()
print(f"Dialogue assets: {len(choices)} locales, {len(story['choices'])} canonical choice, 8 portraits, 2 font files, JSON export filter verified.")

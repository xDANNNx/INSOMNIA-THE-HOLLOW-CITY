#!/usr/bin/env python3
"""Validate literal chapter-script references against canonical story data and scenes."""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CONTENT_FILE = ROOT / "game" / "godot" / "data" / "dialogue_and_quests.json"
SCRIPTS_DIR = ROOT / "game" / "godot" / "scripts"

QUEST_CALL = re.compile(
    r'(?:start_quest|complete_objective)\(\s*"([^"]+)"(?:\s*,\s*"([^"]+)")?'
)
DIALOGUE_CALL = re.compile(
    r'(?:start_dialogue|play_dialogue)\(\s*"([^"]+)"'
)
SCENE_CALL = re.compile(r'change_scene_to_file\(\s*"res://([^"]+)"')


def main() -> int:
    try:
        data = json.loads(CONTENT_FILE.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        print(f"ERROR: cannot load canonical story data: {exc}", file=sys.stderr)
        return 2

    quests: dict[str, set[str]] = {}
    dialogues: set[str] = set()
    for chapter in data.get("chapters", []):
        for quest in chapter.get("quests", []):
            quest_id = quest.get("id")
            if not isinstance(quest_id, str) or quest_id in quests:
                print(f"ERROR: invalid or duplicate quest ID: {quest_id!r}")
                return 1
            quests[quest_id] = set(quest.get("objectives", []))
        for dialogue in chapter.get("dialogues", []):
            dialogue_id = dialogue.get("id")
            if not isinstance(dialogue_id, str) or dialogue_id in dialogues:
                print(f"ERROR: invalid or duplicate dialogue ID: {dialogue_id!r}")
                return 1
            dialogues.add(dialogue_id)

    errors: list[str] = []
    checked_quest_refs = 0
    checked_dialogue_refs = 0
    checked_scene_refs = 0
    for script in sorted(SCRIPTS_DIR.glob("chapter_*.gd")):
        source = script.read_text(encoding="utf-8")
        for quest_id, objective_id in QUEST_CALL.findall(source):
            checked_quest_refs += 1
            if quest_id not in quests:
                errors.append(f"{script.name}: unknown quest {quest_id}")
            elif objective_id and objective_id not in quests[quest_id]:
                errors.append(
                    f"{script.name}: unknown objective {quest_id}.{objective_id}"
                )
        for dialogue_id in DIALOGUE_CALL.findall(source):
            checked_dialogue_refs += 1
            if dialogue_id not in dialogues:
                errors.append(f"{script.name}: unknown dialogue {dialogue_id}")
        for scene_path in SCENE_CALL.findall(source):
            checked_scene_refs += 1
            if not (ROOT / "game" / "godot" / scene_path).is_file():
                errors.append(f"{script.name}: missing scene res://{scene_path}")

    if errors:
        print("Canonical content/scene reference validation FAILED:")
        for error in errors:
            print(f" - {error}")
        return 1

    print(
        "Canonical references OK: "
        f"{len(quests)} quests, {len(dialogues)} dialogues, "
        f"{checked_quest_refs} literal quest/objective calls, "
        f"{checked_dialogue_refs} literal dialogue calls, and "
        f"{checked_scene_refs} scene transitions across chapter scripts."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""Validate canonical content IDs and the static main-story scene graph."""
from __future__ import annotations

import json
import re
import sys
from collections import deque
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GODOT = ROOT / "game" / "godot"
CONTENT_FILE = GODOT / "data" / "dialogue_and_quests.json"
SCRIPTS_DIR = GODOT / "scripts"
SCENES_DIR = GODOT / "scenes"

QUEST_CALL = re.compile(
    r'(?:start_quest|complete_objective)\(\s*"([^"]+)"(?:\s*,\s*"([^"]+)")?'
)
DIALOGUE_CALL = re.compile(
    r'(?:start_dialogue|play_dialogue)\(\s*"([^"]+)"'
)
SCENE_CALL = re.compile(r'change_scene_to_file\(\s*"res://([^"]+)"')
SITE_DATA = re.compile(r'const\s+SITE_DATA\s*:=\s*\[(.*?)\n\]', re.S)
SITE_QUEST = re.compile(r'"quest"\s*:\s*"([^"]+)"')
EXT_SCRIPT = re.compile(
    r'\[ext_resource\s+type="Script"\s+path="res://([^"]+)"\s+id="([^"]+)"\]'
)
ROOT_SCRIPT = re.compile(r'^script\s*=\s*ExtResource\("([^"]+)"\)', re.M)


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
            objectives = quest.get("objectives", [])
            if not isinstance(quest_id, str) or quest_id in quests:
                print(f"ERROR: invalid or duplicate quest ID: {quest_id!r}")
                return 1
            if not isinstance(objectives, list) or not all(
                isinstance(item, str) for item in objectives
            ):
                print(f"ERROR: invalid objectives for quest {quest_id}")
                return 1
            quests[quest_id] = set(objectives)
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
    script_sources: dict[str, str] = {}

    for script in sorted(SCRIPTS_DIR.glob("chapter_*.gd")):
        source = script.read_text(encoding="utf-8")
        script_sources[f"res://scripts/{script.name}"] = source
        quest_refs = list(QUEST_CALL.findall(source))
        for quest_id, objective_id in quest_refs:
            checked_quest_refs += 1
            if quest_id not in quests:
                errors.append(f"{script.name}: unknown quest {quest_id}")
            elif objective_id and objective_id not in quests[quest_id]:
                errors.append(
                    f"{script.name}: unknown objective {quest_id}.{objective_id}"
                )

        # Chapter 05 stores site quest IDs in a constant table and passes them
        # through variables, so validate those data-driven calls explicitly.
        site_block = SITE_DATA.search(source)
        if site_block:
            for quest_id in SITE_QUEST.findall(site_block.group(1)):
                for objective_id in (
                    "locate_primary_device",
                    "disarm_primary_device",
                ):
                    checked_quest_refs += 1
                    if quest_id not in quests:
                        errors.append(f"{script.name}: unknown site quest {quest_id}")
                    elif objective_id not in quests[quest_id]:
                        errors.append(
                            f"{script.name}: unknown objective {quest_id}.{objective_id}"
                        )
                # The entry objective is also data-driven in SITE_DATA.
                entry_match = re.search(
                    r'"quest"\s*:\s*"' + re.escape(quest_id)
                    + r'".*?"enter"\s*:\s*"([^"]+)"',
                    site_block.group(1),
                    re.S,
                )
                if entry_match:
                    checked_quest_refs += 1
                    if entry_match.group(1) not in quests.get(quest_id, set()):
                        errors.append(
                            f"{script.name}: unknown objective "
                            f"{quest_id}.{entry_match.group(1)}"
                        )

        for dialogue_id in DIALOGUE_CALL.findall(source):
            checked_dialogue_refs += 1
            if dialogue_id not in dialogues:
                errors.append(f"{script.name}: unknown dialogue {dialogue_id}")

    # Build a graph from each scene's root script and literal scene changes.
    scene_files = sorted(SCENES_DIR.glob("*.tscn"))
    scene_scripts: dict[str, str] = {}
    for scene in scene_files:
        scene_text = scene.read_text(encoding="utf-8")
        resources = {rid: path for path, rid in EXT_SCRIPT.findall(scene_text)}
        root_script_id = ROOT_SCRIPT.search(scene_text)
        if root_script_id:
            script_path = resources.get(root_script_id.group(1))
            if script_path:
                scene_scripts[f"res://scenes/{scene.name}"] = f"res://{script_path}"

    graph: dict[str, set[str]] = {}
    for scene_path, script_path in scene_scripts.items():
        source = script_sources.get(script_path)
        if source is None:
            local_script = GODOT / script_path.removeprefix("res://")
            if local_script.is_file():
                source = local_script.read_text(encoding="utf-8")
                script_sources[script_path] = source
        if source is None:
            continue
        targets = set(SCENE_CALL.findall(source))
        graph[scene_path] = {f"res://{target}" for target in targets}
        for target in targets:
            checked_scene_refs += 1
            if not (GODOT / target).is_file():
                errors.append(
                    f"{Path(script_path).name}: missing scene res://{target}"
                )

    project_text = (GODOT / "project.godot").read_text(encoding="utf-8")
    main_match = re.search(r'^run/main_scene="(res://[^"]+)"', project_text, re.M)
    if not main_match:
        errors.append("project.godot: run/main_scene is missing")
        start_scene = ""
    else:
        start_scene = main_match.group(1)

    reachable: set[str] = set()
    if start_scene:
        queue = deque([start_scene])
        while queue:
            current = queue.popleft()
            if current in reachable:
                continue
            reachable.add(current)
            queue.extend(graph.get(current, set()) - reachable)

    ending_scene = "res://scenes/chapter_08_mirror_fracture.tscn"
    if ending_scene not in reachable:
        errors.append(
            "main-story graph: Chapter 08 is not reachable from the configured start scene"
        )

    chapter_scenes = [
        f"res://{scene.relative_to(GODOT).as_posix()}"
        for scene in scene_files
        if re.match(r"chapter_0[1-8].*\\.tscn$", scene.name)
    ]
    unreachable_chapters = [scene for scene in chapter_scenes if scene not in reachable]
    for scene in unreachable_chapters:
        errors.append(f"main-story graph: chapter scene is unreachable: {scene}")

    if errors:
        print("Canonical content/scene graph validation FAILED:")
        for error in errors:
            print(f" - {error}")
        return 1

    reachable_chapters = sum(scene in reachable for scene in chapter_scenes)
    print(
        "Validation OK: "
        f"{len(quests)} quests, {len(dialogues)} dialogues, "
        f"{checked_quest_refs} quest/objective references, "
        f"{checked_dialogue_refs} dialogue references, "
        f"{checked_scene_refs} scene transitions; "
        f"{reachable_chapters}/{len(chapter_scenes)} chapter scenes reachable "
        f"from {start_scene}, including Chapter 08."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

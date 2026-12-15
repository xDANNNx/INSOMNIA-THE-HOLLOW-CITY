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
LOCALIZATION_FILE = GODOT / "data" / "localization.json"
SCRIPTS_DIR = GODOT / "scripts"
SCENES_DIR = GODOT / "scenes"

QUEST_CALL = re.compile(
    r'(?:start_quest|complete_objective)\(\s*"([^"]+)"(?:\s*,\s*"([^"]+)")?'
)
DIALOGUE_CALL = re.compile(
    r'(?:start_dialogue|play_dialogue)\(\s*"([^"]+)"'
)
SCENE_CALL = re.compile(r'(?:change_scene_to_file|GameManager\.cross_district)\(\s*"res://([^"]+)"')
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

    try:
        localization = json.loads(LOCALIZATION_FILE.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        print(f"ERROR: cannot load localization data: {exc}", file=sys.stderr)
        return 2

    quests: dict[str, set[str]] = {}
    dialogues: set[str] = set()
    dialogue_line_counts: dict[str, int] = {}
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
            lines = dialogue.get("lines", [])
            if not isinstance(lines, list) or not all(
                isinstance(line, dict)
                and isinstance(line.get("speaker"), str)
                and isinstance(line.get("text"), str)
                for line in lines
            ):
                print(f"ERROR: invalid canonical dialogue lines for {dialogue_id}")
                return 1
            dialogue_line_counts[dialogue_id] = len(lines)

    errors: list[str] = []
    allowed_art_colors = {"D8E2DC", "9DB4C0", "5C6B73", "253237"}
    for script_path in sorted(SCRIPTS_DIR.glob("*.gd")):
        source = script_path.read_text(encoding="utf-8")
        for color in re.findall(r"#([0-9A-Fa-f]{6})", source):
            palette = {"0B131E", "1C3144", "4A707A", "94B0B7"} if script_path.name == "architecture.gd" else allowed_art_colors
            if color.upper() not in palette:
                errors.append(
                    f"{script_path.name}: color #{color.upper()} is outside the four-tone art palette"
                )
        missing_chapter_treatment = (
            script_path.name.startswith("chapter_")
            and "NoirWorldTreatment.install(self)" not in source
        )
        if missing_chapter_treatment:
            errors.append(
                f"{script_path.name}: shared isometric noir treatment is not installed"
            )

    language_entries = localization.get("languages", [])
    language_ids = [
        entry.get("id") for entry in language_entries
        if isinstance(entry, dict) and isinstance(entry.get("id"), str)
    ]
    if len(language_ids) != len(language_entries) or len(set(language_ids)) != len(language_ids):
        errors.append("localization: language IDs are missing, invalid, or duplicated")
    ui_catalog = localization.get("ui", {})
    english_ui = ui_catalog.get("en", {})
    if not isinstance(english_ui, dict) or not english_ui:
        errors.append("localization: English UI catalogue is missing")
    else:
        english_keys = set(english_ui)
        for language_id in language_ids:
            translated_ui = ui_catalog.get(language_id)
            if not isinstance(translated_ui, dict):
                errors.append(f"localization: missing UI catalogue for {language_id}")
                continue
            missing_keys = english_keys - set(translated_ui)
            extra_keys = set(translated_ui) - english_keys
            if missing_keys:
                errors.append(
                    f"localization: {language_id} is missing UI keys: "
                    + ", ".join(sorted(missing_keys))
                )
            if extra_keys:
                errors.append(
                    f"localization: {language_id} has unknown UI keys: "
                    + ", ".join(sorted(extra_keys))
                )

    # Keep the opening cinematic's authored timeline and localized prompts in sync.
    intro_script = GODOT / "scripts" / "intro_cinematic.gd"
    try:
        intro_source = intro_script.read_text(encoding="utf-8")
    except OSError as exc:
        errors.append(f"intro cinematic: cannot read script: {exc}")
        intro_source = ""
    shot_match = re.search(
        r"const\s+SHOT_LENGTHS\s*:=\s*\[([^]]+)\]", intro_source
    )
    total_match = re.search(
        r"const\s+TOTAL_LENGTH\s*:=\s*([0-9]+(?:\.[0-9]+)?)",
        intro_source,
    )
    if not shot_match or not total_match:
        errors.append("intro cinematic: shot timeline or total duration is missing")
    else:
        try:
            shot_lengths = [
                float(value.strip())
                for value in shot_match.group(1).split(",")
                if value.strip()
            ]
            total_length = float(total_match.group(1))
            if not shot_lengths or any(length <= 0 for length in shot_lengths):
                errors.append("intro cinematic: every shot must have a positive duration")
            elif abs(sum(shot_lengths) - total_length) > 0.01:
                errors.append(
                    "intro cinematic: shot durations do not equal TOTAL_LENGTH"
                )
            if len(shot_lengths) < 8 or total_length < 80:
                errors.append(
                    "intro cinematic: opening sequence must contain at least 8 shots "
                    "and run for at least 80 seconds"
                )
        except ValueError:
            errors.append("intro cinematic: invalid numeric shot duration")
    for key in ("intro_tagline", "skip_intro"):
        for language_id in language_ids:
            language_ui = ui_catalog.get(language_id, {})
            if not isinstance(language_ui, dict) or not str(
                language_ui.get(key, "")
            ).strip():
                errors.append(
                    f"localization: {language_id} is missing opening cinematic key {key}"
                )

    dialogue_catalog = localization.get("dialogue", {})
    for language_id in language_ids:
        # Arabic dialogue text is canonical in dialogue_and_quests.json.
        if language_id == "ar":
            continue
        localized = dialogue_catalog.get(language_id)
        if not isinstance(localized, dict):
            errors.append(f"localization: missing dialogue catalogue for {language_id}")
            continue
        unknown_ids = set(localized) - set(dialogue_line_counts)
        if unknown_ids:
            errors.append(
                f"localization: {language_id} contains unknown dialogue IDs: "
                + ", ".join(sorted(unknown_ids))
            )
        for dialogue_id, line_count in dialogue_line_counts.items():
            translated_lines = localized.get(dialogue_id)
            if not isinstance(translated_lines, dict):
                errors.append(
                    f"localization: {language_id} is missing dialogue {dialogue_id}"
                )
                continue
            expected_indices = {str(index) for index in range(line_count)}
            actual_indices = set(translated_lines)
            if actual_indices != expected_indices:
                errors.append(
                    f"localization: {language_id}/{dialogue_id} line indices do not "
                    f"match canonical content"
                )
            for index in expected_indices & actual_indices:
                if not isinstance(translated_lines[index], str) or not translated_lines[index].strip():
                    errors.append(
                        f"localization: empty or invalid line {language_id}/{dialogue_id}/{index}"
                    )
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
        if re.match(r"chapter_0[1-8].*\.tscn$", scene.name)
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
        f"from {start_scene}, including Chapter 08; "
        f"{len(language_ids)} UI locales and {len(dialogue_line_counts)} canonical dialogue groups checked."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

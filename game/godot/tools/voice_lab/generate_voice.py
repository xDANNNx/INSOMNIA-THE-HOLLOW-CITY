from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path
from typing import Any

import imageio_ffmpeg
import numpy as np
import soundfile as sf
import torch
from chatterbox.mtl_tts import ChatterboxMultilingualTTS


HERE = Path(__file__).resolve().parent
PROJECT_ROOT = HERE.parents[1]  # game/godot
MANIFEST_PATH = PROJECT_ROOT / "data" / "voice_manifest.json"
LOCALIZATION_PATH = PROJECT_ROOT / "data" / "localization.json"
REFERENCE_ROOT = HERE / "references"


def load_json(path: Path) -> dict[str, Any]:
    if not path.is_file():
        raise FileNotFoundError(f"Required project file not found: {path}")
    return json.loads(path.read_text(encoding="utf-8"))


def save_manifest(manifest: dict[str, Any]) -> None:
    MANIFEST_PATH.write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )


def emotion_controls(direction: str) -> dict[str, float]:
    value = (direction or "").lower()

    if any(word in value for word in ("fear", "fright", "panic", "horrif", "desperate", "shocked", "terrified", "خوف", "مذعور", "صدمة")):
        return {"exaggeration": 0.78, "cfg_weight": 0.30, "temperature": 0.86}
    if any(word in value for word in ("angry", "anger", "rage", "furious", "commanding", "غاضب", "غضب", "حازم")):
        return {"exaggeration": 0.74, "cfg_weight": 0.32, "temperature": 0.84}
    if any(word in value for word in ("whisper", "menace", "threat", "taunting", "quietly", "همس", "تهديد")):
        return {"exaggeration": 0.58, "cfg_weight": 0.28, "temperature": 0.76}
    if any(word in value for word in ("sad", "sorrow", "exhausted", "vulnerable", "grief", "حزين", "مرهق")):
        return {"exaggeration": 0.64, "cfg_weight": 0.34, "temperature": 0.76}
    if any(word in value for word in ("calm", "measured", "clinical", "gentle", "هادئ", "طبي")):
        return {"exaggeration": 0.46, "cfg_weight": 0.45, "temperature": 0.74}
    return {"exaggeration": 0.58, "cfg_weight": 0.36, "temperature": 0.80}


def build_arabic_source(dialogue_source: dict[str, Any]) -> dict[str, dict[str, str]]:
    result: dict[str, dict[str, str]] = {}
    for chapter in dialogue_source.get("chapters", []):
        for dialogue in chapter.get("dialogues", []):
            dialogue_id = dialogue.get("id")
            if not dialogue_id:
                continue
            result[dialogue_id] = {
                str(index): line.get("text", "")
                for index, line in enumerate(dialogue.get("lines", []))
            }
    return result


def resolve_text(
    localization: dict[str, Any],
    arabic_source: dict[str, dict[str, str]],
    language: str,
    dialogue_id: str,
    line_index: int,
) -> str | None:
    if language == "ar":
        text = arabic_source.get(dialogue_id, {}).get(str(line_index))
    else:
        locale_map = localization.get("dialogue", {}).get(language, {})
        dialogue = locale_map.get(dialogue_id, {})
        text = dialogue.get(str(line_index))
    return text.strip() if isinstance(text, str) and text.strip() else None


def resolve_output(record: dict[str, Any], language: str) -> Path:
    relative = record.get("files", {}).get(language)
    if not relative:
        raise ValueError(f"No output path for {language}: {record.get('dialogue_id')}")
    return PROJECT_ROOT / relative


def make_ogg(model: ChatterboxMultilingualTTS, text: str, language: str, reference: Path, output: Path, controls: dict[str, float]) -> None:
    output.parent.mkdir(parents=True, exist_ok=True)
    temp_wav = output.with_suffix(".voice-lab.tmp.wav")
    wav = model.generate(
        text,
        language_id=language,
        audio_prompt_path=str(reference),
        exaggeration=controls["exaggeration"],
        cfg_weight=controls["cfg_weight"],
        temperature=controls["temperature"],
    )
    audio = wav.squeeze().detach().cpu().numpy().astype(np.float32)
    if audio.size == 0:
        raise RuntimeError("The model returned empty audio.")
    sf.write(str(temp_wav), audio, model.sr, subtype="PCM_16")
    ffmpeg = imageio_ffmpeg.get_ffmpeg_exe()
    command = [
        ffmpeg, "-y", "-loglevel", "error", "-i", str(temp_wav),
        "-ac", "1", "-ar", "48000", "-c:a", "libvorbis", "-q:a", "5",
        str(output),
    ]
    subprocess.run(command, check=True)
    temp_wav.unlink(missing_ok=True)


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Generate cinematic INSOMNIA dialogue with local Chatterbox Multilingual V3."
    )
    scope = parser.add_mutually_exclusive_group(required=True)
    scope.add_argument("--all", action="store_true", help="Process all manifest dialogue lines.")
    scope.add_argument("--dialogue-id", help="Process one dialogue group, e.g. D01_MAYA_CLINIC.")
    parser.add_argument("--line-number", type=int, help="Optional 1-based line number within the selected dialogue.")
    parser.add_argument("--speaker", help="Optional speaker filter: alex, kai, maya, vance, cross, marcus.")
    parser.add_argument("--language", choices=("ar", "en", "both"), default="both")
    parser.add_argument("--device", choices=("auto", "cuda", "cpu"), default="auto")
    parser.add_argument("--overwrite", action="store_true", help="Replace existing audio files.")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    manifest = load_json(MANIFEST_PATH)
    localization = load_json(LOCALIZATION_PATH)
    dialogue_source = load_json(PROJECT_ROOT / "data" / "dialogue_and_quests.json")
    arabic_source = build_arabic_source(dialogue_source)

    records = manifest.get("required_recordings", [])
    languages = ("ar", "en") if args.language == "both" else (args.language,)
    selected = []
    for record in records:
        if args.dialogue_id and record.get("dialogue_id") != args.dialogue_id:
            continue
        if args.line_number and int(record.get("line_number", 0)) != args.line_number:
            continue
        if args.speaker and str(record.get("speaker", "")).lower() != args.speaker.lower():
            continue
        selected.append(record)

    if not selected:
        print("No matching dialogue lines were found.")
        return 2

    tasks = []
    for record in selected:
        dialogue_id = record["dialogue_id"]
        line_index = int(record["line_index"])
        speaker = str(record["speaker"]).lower()
        direction = record.get("emotional_direction") or record.get("performance_direction", "")
        controls = emotion_controls(direction)
        for language in languages:
            text = resolve_text(localization, arabic_source, language, dialogue_id, line_index)
            if not text:
                print(f"[SKIP] Missing {language} text: {dialogue_id} line {line_index + 1}")
                continue
            output = resolve_output(record, language)
            reference = REFERENCE_ROOT / language / f"{speaker}.wav"
            if not reference.is_file():
                print(f"[NEED VOICE REF] {reference}")
                continue
            if output.exists() and not args.overwrite:
                print(f"[EXISTS] {output.relative_to(PROJECT_ROOT)} (use --overwrite to replace)")
                continue
            tasks.append((record, language, text, output, reference, controls))

    if not tasks:
        print("Nothing generated. Add the missing references or select lines without existing files.")
        return 3

    if args.device == "auto":
        device = "cuda" if torch.cuda.is_available() else "cpu"
    else:
        device = args.device
    if device == "cuda" and not torch.cuda.is_available():
        print("CUDA is not available in this Python environment. Re-run with --device cpu.")
        return 4

    if device == "cuda":
        print(f"GPU: {torch.cuda.get_device_name(0)}")
        print(f"VRAM: {torch.cuda.get_device_properties(0).total_memory / (1024**3):.1f} GB")
    print(f"Loading Chatterbox Multilingual V3 on {device}. First run downloads model weights...")
    model = ChatterboxMultilingualTTS.from_pretrained(device=device, t3_model="v3")

    completed = 0
    for record, language, text, output, reference, controls in tasks:
        dialogue_id = record["dialogue_id"]
        line_number = int(record["line_number"])
        print(f"[GENERATING] {language.upper()} / {record['speaker']} / {dialogue_id} / line {line_number}")
        try:
            make_ogg(model, text, language, reference, output, controls)
            record.setdefault("local_generated_assets", {})[language] = {
                "path": output.relative_to(PROJECT_ROOT).as_posix(),
                "provider": "local",
                "model": "Chatterbox Multilingual V3",
                "language": language,
                "sample_rate_hz": 48000,
                "channels": 1,
                **controls,
            }
            expected = record.get("files", {})
            all_present = all(
                (PROJECT_ROOT / expected.get(lang, "")).is_file()
                for lang in ("ar", "en")
            )
            record["recording_status"] = (
                "generated_local_pending_review" if all_present
                else "partially_generated_local_pending_review"
            )
            save_manifest(manifest)
            completed += 1
            print(f"[OK] {output.relative_to(PROJECT_ROOT)}")
        except torch.cuda.OutOfMemoryError:
            print("GPU memory exhausted. Stop here and rerun with --device cpu.")
            return 5
        except Exception as exc:
            print(f"[ERROR] {dialogue_id} line {line_number} ({language}): {exc}")
            return 6

    print(f"Finished: {completed} audio file(s) generated.")
    print("Review every take before shipping. No existing file was overwritten unless --overwrite was used.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

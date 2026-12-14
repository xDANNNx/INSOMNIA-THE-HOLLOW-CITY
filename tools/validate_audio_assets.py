#!/usr/bin/env python3
"""Check audio routing and original asset coverage without running Godot."""
from pathlib import Path
import re
import wave
ROOT = Path(__file__).resolve().parents[1] / 'game/godot'
audio = ROOT / 'insomnia_audio'
script = (audio/'audio.gd').read_text()
mapping = dict(re.findall(r'"(chapter_[^"]+|Level_01_TheAlley)":\s*"([^"]+)"', script))
scenes = {p.stem for p in (ROOT/'scenes').glob('chapter_*.tscn')}
assert scenes <= mapping.keys(), sorted(scenes-mapping.keys())
for clip in set(mapping.values()) | {'Metro','Control_Room'}:
    assert (audio/'ambience'/f'{clip}.ogg').read_bytes().startswith(b'OggS'), clip
for group, count in [('music',8),('ambience',8)]:
    files=list((audio/group).glob('*.ogg'))
    assert len(files)==count and all(p.read_bytes().startswith(b'OggS') for p in files), group
for clip in ['alert','suspicion','blackout','clue']+[f'{base}{i}' for base in ['block','heavy','punch','swing','step_carpet','step_concrete','step_metal','step_wet','step_wood'] for i in range(1,5)]+[f'heart{i}' for i in range(1,4)]+[f'door_{kind}_{action}' for kind in ['locker','steel','wood'] for action in ['close','locked','open','slam']]:
    with wave.open(str(audio/'sfx'/f'{clip}.wav'),'rb') as w:
        assert w.getnframes()>0, clip
assert 'bus/5/send = &"SFX"' in (ROOT/'audio/default_bus_layout.tres').read_text()
assert 'InsomniaAudio.play_spatial(' in (ROOT/'scripts/guard_ai.gd').read_text()
assert (ROOT/'tests/audio_integration_validation.gd').is_file()
print(f'Audio assets: {len(scenes)} campaign scenes mapped, 8 music, 8 ambience, 55 WAV files checked.')

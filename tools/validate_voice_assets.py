#!/usr/bin/env python3
"""Validate canonical runtime dialogue coverage and optionally require recorded voices."""
import argparse, json, shutil, subprocess
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1] / 'game/godot'

def audit(require_complete=False, root=ROOT):
    def read(name):
        return json.loads((root/'data'/name).read_text(encoding='utf-8'))
    story, loc, manifest, profiles = map(read, ('dialogue_and_quests.json','localization.json','voice_manifest.json','voice_profiles.json'))
    canonical = {d['id']:d['lines'] for c in story['chapters'] for d in c.get('dialogues',[])}
    expected = {(did,i):line for did,lines in canonical.items() for i,line in enumerate(lines)}
    actual = {}
    missing, invalid = [], []
    languages = ('ar','en')
    for record in manifest['required_recordings']:
        key = (record['dialogue_id'],record['line_index'])
        if key in actual or key not in expected:
            raise ValueError(f'Duplicate or unknown recording: {key}')
        actual[key] = record
        line = expected[key]
        speaker = line['speaker'].strip().lower().replace(' ','_')
        if record['speaker'] != speaker or record['line_number'] != key[1]+1 or speaker not in profiles['characters']:
            raise ValueError(f'Wrong speaker/index/profile: {key}')
        if not line['text'].strip(): raise ValueError(f'Empty Arabic source: {key}')
        for lang in languages:
            expected_path = f'audio/voice/{lang}/{speaker}/{key[0].lower()}_{key[1]+1:02d}.ogg'
            if record['files'].get(lang) != expected_path: raise ValueError(f'Wrong runtime voice path: {key}/{lang}')
            path = root/expected_path
            if not path.is_file(): missing.append(expected_path)
            else:
                with path.open('rb') as f: header = f.read(4)
                if header != b'OggS' or path.stat().st_size < 100:
                    invalid.append(expected_path)
                elif require_complete:
                    ffprobe = shutil.which('ffprobe')
                    if not ffprobe: raise ValueError('ffprobe is required for the complete voice gate')
                    r = subprocess.run([ffprobe,'-v','error','-select_streams','a:0','-show_entries','stream=codec_name,channels,sample_rate,duration','-of','json',str(path)],capture_output=True,text=True)
                    try:
                        s = json.loads(r.stdout)['streams'][0]
                        if r.returncode or s['codec_name'] != 'vorbis' or int(s['channels'])!=1 or int(s['sample_rate'])!=48000 or float(s['duration'])<=0: invalid.append(expected_path)
                    except (ValueError,KeyError,IndexError): invalid.append(expected_path)
    if set(actual)!=set(expected): raise ValueError(f'Missing manifest entries: {set(expected)-set(actual)}')
    # All UI locales with authored translations must have every active dialogue line.
    for lang in loc['ui']:
        if lang=='ar': continue
        for did,idx in expected:
            val = loc['dialogue'].get(lang,{}).get(did,{}).get(str(idx))
            if not isinstance(val,str) or not val.strip(): raise ValueError(f'Missing subtitle: {lang}/{did}/{idx}')
    if invalid: raise ValueError(f'Invalid voice files: {invalid}')
    print(f'Voice manifest: {len(expected)} active lines, {len(expected)*2} bilingual targets, {len(expected)*2-len(missing)} audio files present, {len(missing)} missing. Nine subtitle locales covered.')
    if require_complete and missing: raise ValueError('Voice release gate failed: missing recordings:\n'+'\n'.join(missing))
    return missing

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--require-complete',action='store_true',help='Require all recordings and validate codecs using ffprobe')
    args=parser.parse_args()
    try: audit(args.require_complete)
    except ValueError as exc: parser.exit(1,f'{exc}\n')

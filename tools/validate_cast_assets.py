"""Static checks for original atlas cells and combat wiring; no engine required."""
from pathlib import Path
import re, struct
ROOT = Path(__file__).resolve().parents[1] / 'game/godot'
labels = ['s','se','e','ne','n','nw','w','sw']
actions = ['walk','run','sneak','guard','punch','hit','down','rise','dodge','crouch']
count = 0
for f in sorted((ROOT/'insomnia_cast').glob('*/*.tres')):
    text = f.read_text()
    data = f.with_suffix('.png').read_bytes()
    assert struct.unpack('>II', data[16:24]) == (1536,768), f
    for i, label in enumerate(labels):
        assert f'id="p{i}"' in text
        assert re.search(r'\{"frames":\[\{"duration":1\.0,"texture":SubResource\("p'+str(i)+r'"\)\}\],"loop":true,"name":&"idle_'+label+r'"', text), (f,label)
        count += 1
    for action in actions:
        for prefix in ['', 'rear_']:
            assert f'"name":&"{prefix}{action}"' in text, (f,action)
assert count == 128
for chapter in ['chapter_01_brawl','chapter_04_hospital_basement','chapter_06_betrayal_pit','chapter_08_mirror_fracture']:
    text = (ROOT/'scripts'/f'{chapter}.gd').read_text()
    for action in ['punch','guard','dodge']:
        assert f'player.play_combat_pose("{action}"' in text, (chapter,action)
print(f'Cast static validation: {count} original directional idle cells exposed, 16 resources, 4 combat scripts checked.')

"""Dependency-free source and generated floor checks (not a Godot runtime test)."""
import hashlib
import re
import struct
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1] / 'game/godot'
materials = ('wet','concrete','ceramic','metal','wood','carpet','industrial','paving')
hashes = set()
for material in materials:
    path = ROOT/'neo_viron/tiles/surfaces'/f'{material}.png'
    data = path.read_bytes()
    assert data[:8] == b'\x89PNG\r\n\x1a\n' and struct.unpack('>II', data[16:24]) == (640,360), path
    hashes.add(hashlib.sha256(data).digest())
assert len(hashes) == len(materials), 'Duplicate floor textures'
for material in ('wet','concrete','metal','wood','carpet'):
    for variant in range(1,5):
        assert (ROOT/'insomnia_audio/sfx'/f'step_{material}{variant}.wav').is_file()
count = 0
for path in ROOT.rglob('*'):
    if path.suffix not in ('.gd','.tscn','.tres','.godot') or not path.is_file():
        continue
    for resource in re.findall(r'res://([^"\n\r]+)"',path.read_text(encoding='utf-8')):
        if not Path(resource).suffix or '%' in resource or not re.fullmatch(r'[\w\-./ ]+',resource):
            continue
        assert (ROOT/resource).exists(), (path,resource)
        count += 1
print(f'Neo-Viron static validation: {len(materials)} distinct floor textures, 20 footstep clips, {count} explicit resource references; no missing paths.')

# Check the actual scene resources, not merely filenames in an asset directory.
atlas = ROOT/'neo_viron/tiles/ground_atlas.png'
assert struct.unpack('>II', atlas.read_bytes()[16:24]) == (512, 32)
resource = (ROOT/'neo_viron/tiles/ground_atlas.tres').read_text()
assert 'tile_shape = 1' in resource and 'tile_size = Vector2i(64, 32)' in resource
for i, material in enumerate(materials):
    assert f'{i}:0/0/custom_data_0 = "{material}"' in resource
scene_count = layer_count = 0
for path in sorted((ROOT/'scenes').glob('chapter_*.tscn')):
    scene = path.read_text()
    layers = re.findall(r'\[node name="([^"\n]+)" type="TileMapLayer" parent="\."\]\nz_index = (-?\d+)\ntile_set = ExtResource\("ground_tiles"\)\nscript = ExtResource\("ground_script"\)\nbounds = Rect2\(([^)]+)\)\nsurface = "([^"\n]+)"', scene)
    if not layers:
        continue
    scene_count += 1
    for name, z, bounds, surface in layers:
        x,y,w,h = map(int,bounds.split(', '))
        assert int(z)<0 and 0<=x<x+w<=640 and 0<=y<y+h<=360 and surface in materials, (path,name)
        layer_count += 1
assert (scene_count,layer_count)==(21,33)
print(f'Ground atlas: {scene_count} chapter scenes, {layer_count} bounded TileMapLayer nodes, 8 material IDs.')

# Disjoint per-stage layers; missing stages deliberately retain full-screen artwork.
stage_cases = {
    '05_hunting_ghosts': ['concrete','metal','industrial','metal','concrete',None],
    '06_betrayal_pit': ['industrial']*2+['concrete']*8,
    '07_ascending_hell': [None]+['carpet']*4,
    '08_mirror_fracture': ['industrial','concrete','metal',None,'industrial','industrial','industrial'],
}
for chapter, expected in stage_cases.items():
    path = ROOT/'scenes'/f'chapter_{chapter}.tscn'
    actual = [None]*len(expected)
    for surface, stages in re.findall(r'surface = "(\w+)"\nactive_stages = PackedInt32Array\(([^)]+)\)\nvisible = false', path.read_text()):
        for stage in map(int, stages.split(', ')):
            assert actual[stage] is None, (chapter, stage, 'overlapping layers')
            actual[stage] = surface
    assert actual == expected, (chapter, actual, expected)
    script = (ROOT/'scripts'/f'chapter_{chapter}.gd').read_text()
    assert 'NeoVironWorld.sync_stage_ground(self, stage)' in script
    assert 'NeoVironWorld.install_scene_edges(self)' in script
    assert 'if not NeoVironWorld.has_stage_ground(self):' in script
# Check every dynamic asset name referenced by the crop table.
art = (ROOT/'scripts/noir_art.gd').read_text().split('const NEO_PROP_BOUNDS := {',1)[1].split('}',1)[0]
prop_names = re.findall(r'"(\w+)": Rect2\(', art)
assert len(prop_names) == 16
for name in prop_names:
    assert (ROOT/'neo_viron/props'/f'{name}.png').is_file(), name
print(f'Late chapter stage maps: {sum(map(len,stage_cases.values()))} stage states checked, {len(prop_names)} supplied prop frames present.')

# Painted street uses a material-only layer; the other new layers render.
for chapter, material in {"01_street":"wet", "02_financial_district":"wet", "03_car_chase":"wet", "04_sewer_approach":"metal"}.items():
    scene = (ROOT/"scenes"/f"chapter_{chapter}.tscn").read_text()
    assert f'surface = "{material}"' in scene
    if chapter == "01_street":
        assert 'material_only = true' in scene and 'z_index = -20' in scene
    else:
        assert 'name="VistaBackdrop"' in scene and 'z_index = -20' in scene
        assert 'Art.vista(self,' not in (ROOT/"scripts"/f"chapter_{chapter}.gd").read_text()
print("Four remaining chapter maps: 3 rendered floor layers and 1 material-only street layer.")

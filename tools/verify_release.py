#!/usr/bin/env python3
"""Cross-platform release gate. Requires the requested Godot version for runtime checks."""
import argparse, os, re, shutil, subprocess, sys, tempfile
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / 'game/godot'
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--godot', default=os.getenv('GODOT_BIN', 'godot'))
parser.add_argument('--static-only', action='store_true')
parser.add_argument('--require-voices', action='store_true', help='Require and validate all Arabic and English recordings before release')
parser.add_argument('--export', action='store_true', help='Export Windows only after all runtime checks pass.')
args = parser.parse_args()
if args.static_only and args.export:
    parser.error('--export requires runtime checks')
for test in sorted((ROOT / 'tools').glob('validate_*.py')):
    subprocess.run([sys.executable, str(test)], cwd=ROOT, check=True)
if args.require_voices:
    subprocess.run([sys.executable, str(ROOT/'tools/validate_voice_assets.py'), '--require-complete'], cwd=ROOT, check=True)
if args.static_only:
    print('STATIC checks passed. Runtime and export NOT tested.'); sys.exit(0)
exe = shutil.which(args.godot)
if not exe:
    sys.exit('Godot 4.8 executable not found. Supply --godot <path>. Runtime not tested.')
version = subprocess.check_output([exe, '--version'], text=True).strip()
if not re.match(r'^4\.8(?:[.\-]|$)', version):
    sys.exit(f'Expected Godot 4.8, got {version}')
logs = ROOT / 'build' / 'qa-logs'; logs.mkdir(parents=True, exist_ok=True)
ERROR = re.compile(r'SCRIPT ERROR:|Parse Error:|Failed to load script|(?:^|\s)ERROR:', re.M)
def run(label, *flags, marker=None, timeout=180):
    cmd = [exe, '--headless', '--path', str(GAME), *flags]
    with tempfile.TemporaryDirectory(prefix='insomnia-test-') as profile:
        env = dict(os.environ, INSOMNIA_QA="1", XDG_DATA_HOME=profile, APPDATA=profile)
        if label == "windows-export":
            # The editor locates installed export templates via APPDATA/XDG_DATA_HOME.
            env = dict(os.environ, INSOMNIA_QA="1")
        try:
            proc = subprocess.run(cmd, text=True, encoding='utf-8', errors='replace', stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=timeout, env=env)
        except subprocess.TimeoutExpired as exc:
            output = exc.stdout or b''
            (logs / (label+'.log')).write_text(output.decode('utf-8', errors='replace') if isinstance(output, bytes) else output, encoding='utf-8')
            sys.exit(f'TIMEOUT {label}; see {logs / (label+".log")}')
    (logs / (label+'.log')).write_text(proc.stdout, encoding='utf-8')
    if proc.returncode or ERROR.search(proc.stdout) or (marker and marker not in proc.stdout):
        sys.exit(f'FAILED {label}; see {logs / (label+".log")}')
    print('PASS', label, flush=True)
def runtime_checks():
    run('import', '--import', timeout=300)
    run('startup', '--fixed-fps', '60', '--quit-after', '180')
    for scene in sorted((GAME/'scenes').glob('*.tscn')):
        run('scene-'+scene.stem, 'res://scenes/'+scene.name, '--fixed-fps', '60', '--quit-after', '60')
    for scene, marker in [('save_state_validation.tscn','Validation passed: chapter save restoration'),('dialogue_runtime_validation.tscn','Dialogue runtime validation passed'),('presentation_validation.tscn','Presentation validation passed')]:
        run(scene, 'res://tests/'+scene, '--quit-after','600',marker=marker)
    for script, marker in [('tower_choices.gd','Tower branch validation passed'),('pursuit.gd','Pursuit and gallery access passed'),('field_actions.gd','Field interactions passed'),('districts.gd','District investigations passed'),('boarding.gd','Boarding route passed'),('neo_viron_validation.gd','Neo-Viron floor and footprint validation passed'),('cast_motion_validation.gd','Cast motion resource validation passed'),('world_actions.gd','First aid and steam cover passed'),('echoes.gd','City echoes: 18 / 18'),('ending_rules_validation.gd','Ending rules validation passed: 14 cases'),('final_checkpoint_validation.gd','Final checkpoint validation passed'),('audio_integration_validation.gd','Audio integration validation passed'),('stealth_regression.gd','Stealth regression passed'),('input_validation.gd','Input validation passed')]:
        run(script,'--script','res://tests/'+script,'--fixed-fps','60','--quit-after','600',marker=marker)
    if args.export:
        build = GAME/'build'; build.mkdir(exist_ok=True)
        run('windows-export','--export-release','Windows Desktop',str(build/'INSOMNIA.exe'),timeout=600)
        for name in ('INSOMNIA.exe','INSOMNIA.pck'):
            if not (build/name).is_file() or not (build/name).stat().st_size:
                sys.exit(f'Export missing {name}')
        print('Windows files exported; Windows launch and manual playtest still required.')
runtime_checks()
print('Runtime release gate passed. Manual visual and campaign QA still required.')

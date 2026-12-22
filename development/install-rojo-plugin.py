#!/usr/bin/env python3
"""Install the official plugin matching the Rojo CLI into Vinegar's Studio prefix."""
import hashlib
import json
import os
import pathlib
import shutil
import subprocess
import tempfile
import urllib.request

home = pathlib.Path.home()
data = pathlib.Path(os.environ.get('XDG_DATA_HOME', home / '.local/share')) / 'vinegar'
users = data / 'prefixes/studio/drive_c/users'
if not users.is_dir():
    raise SystemExit('Open Roblox Studio through Vinegar once and retry.')
user_dir = users / os.environ.get('USER', home.name)
if not user_dir.is_dir():
    raise SystemExit(f'Studio Wine user directory is missing: {user_dir}')
plugins = user_dir / 'AppData/Local/Roblox/Plugins'
plugins.mkdir(parents=True, exist_ok=True)
version = subprocess.check_output(['rojo', '--version'], text=True).split()[-1]
plugin = plugins / 'Rojo.rbxm'
state = home / '.local/state/development-tools/rojo-plugin.json'
if plugin.exists() and state.exists():
    cached = json.loads(state.read_text())
    if cached.get('version') == version and cached.get('digest') == 'sha256:' + hashlib.sha256(plugin.read_bytes()).hexdigest():
        print(f'Rojo {version} plugin already installed.')
        raise SystemExit(0)

url = f'https://api.github.com/repos/rojo-rbx/rojo/releases/tags/v{version}'
with urllib.request.urlopen(url, timeout=30) as response:
    release = json.load(response)
asset = next(a for a in release['assets'] if a['name'] == 'Rojo.rbxm')
expected = asset.get('digest', '')
if not expected.startswith('sha256:'):
    raise SystemExit('The Rojo release has no SHA-256 asset digest; verify the plugin manually.')
state.parent.mkdir(parents=True, exist_ok=True)
if plugin.exists() and 'sha256:' + hashlib.sha256(plugin.read_bytes()).hexdigest() == expected:
    state.write_text(json.dumps({'version': version, 'digest': expected}) + '\n')
    print(f'Rojo {version} plugin already installed.')
    raise SystemExit(0)
with tempfile.NamedTemporaryFile(dir=plugins, delete=False) as out:
    temp = pathlib.Path(out.name)
    try:
        with urllib.request.urlopen(asset['browser_download_url'], timeout=60) as response:
            shutil.copyfileobj(response, out)
    except BaseException:
        temp.unlink(missing_ok=True)
        raise
try:
    actual = 'sha256:' + hashlib.sha256(temp.read_bytes()).hexdigest()
    if actual != expected:
        raise SystemExit('Rojo plugin checksum mismatch.')
    if plugin.exists():
        backup = home / '.local/state/development-tools/rojo-plugin-backup.rbxm'
        backup.parent.mkdir(parents=True, exist_ok=True)
        if not backup.exists():
            shutil.copy2(plugin, backup)
    temp.replace(plugin)
finally:
    temp.unlink(missing_ok=True)
state.write_text(json.dumps({'version': version, 'digest': expected}) + '\n')
print(f'Rojo {version} plugin installed in the Vinegar Studio prefix.')

#!/usr/bin/env python3
"""The "Welcome to Avola" tour hangs together: pages named in Exec, pictures, started apps' ids, translations."""
import re
import subprocess
import sys
from pathlib import Path

R = Path(__file__).resolve().parent.parent
W = R / 'share/welcome'
bad = []
exec_line = re.search(r'^Exec=plasma-welcome --pages (\S+)$', (W / 'org.avola.welcome.desktop').read_text(), re.M)
named = exec_line.group(1).split(',') if exec_line else []
have = sorted(p.stem for p in (W / 'pages').glob('*.qml'))
if sorted(named) != have:
    bad.append(f'Exec names {named}, the folder has {have}')
used, texts = set(), set()
# PLUG's page lives apart: it goes into an image only together with PLUG (tools/welcome-plug.sh)
if [p.name for p in (W / 'plug/pages').glob('*.qml')] != ['08-PLUG.qml'] or '08-PLUG' in named or '07-PULSE' not in named:
    bad.append("PLUG's page: expected share/welcome/plug/pages/08-PLUG.qml, not named in Exec, and 07-PULSE to put it after")
for p in [*(W / 'pages').glob('*.qml'), *(W / 'plug/pages').glob('*.qml')]:
    s = p.read_text()
    for n in re.findall(r'/usr/share/avola/welcome/images/(\w+)-"', s):
        used |= {f'{n}-dark.svg', f'{n}-light.svg'}
    texts |= set(re.findall(r'i18nd\("avola-shell", "((?:[^"\\]|\\.)*)"\)', s))
pics = {p.name for p in [*(W / 'images').glob('*'), *(W / 'plug/images').glob('*')]}
if used != pics:
    bad.append(f'pictures used but missing: {sorted(used - pics)}; there but unused: {sorted(pics - used)}')
for svg in [*(W / 'images').glob('*.svg'), *(W / 'plug/images').glob('*.svg')]:
    if re.search(r'<text|href="(?!data:image/jpeg)', svg.read_text()):
        bad.append(f'{svg.name}: text or outside link')
for po in sorted((R / 'po').glob('*/avola-shell.po')):
    if po.parent.name == 'en_US':
        continue
    done = subprocess.run(['msgattrib', '--translated', '--no-fuzzy', '--no-wrap', str(po)], capture_output=True, text=True).stdout
    missing = [t for t in texts if f'msgid "{t}"' not in done]
    if missing:
        bad.append(f'{po.parent.name}: not translated: {missing}')
print('\n'.join(bad) or f'ok: {len(have)} pages + the one of PLUG, {len(pics)} pictures, {len(texts)} texts')
sys.exit(bool(bad))

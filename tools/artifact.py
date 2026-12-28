"""Baut aus docs/ eine Fassung für Seiten, die keine gepackten Dateien ausliefern: alles steckt als Text in JavaScript."""
import base64, glob, json, os, re, shutil, sys
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
for f in glob.glob(out + '/gamedata*.js') + [out + '/index.wasm']:
    if os.path.exists(f): os.remove(f)
for f in ('index.js', 'index.audio.worklet.js', 'index.audio.position.worklet.js', 'index.png'):
    shutil.copy('docs/' + f, out)
PART = 15_000_000
names = []
lands = {}
for name in ('index.pck', 'index.wasm', *(os.path.basename(f)[:-2] for f in sorted(glob.glob('docs/land_*.z')))):
    b = base64.b64encode(open(f'docs/{name}.z', 'rb').read()).decode()
    for i in range(0, len(b), PART):
        if name.startswith('land_'):         # lädt die Seite erst bei der Reise
            f = f'gamedata_{name[5:-4]}{i // PART + 1 if i else ""}.js'
            lands.setdefault(name[5:-4], []).append(f)
        else:
            f = f'gamedata{len(names) + 1 if names else ""}.js'
            names.append(f)
        open(f'{out}/{f}', 'w').write('// Kunterpark, gepackt, siehe tools/pack.py\n((self.KUNTERDATEN ??= {})["' + name + '"] ??= []).push("' + b[i:i + PART] + '");\n')
h = open('docs/index.html').read()
h = h.replace('<script src="index.js"></script>', '<script src="index.js"></script>' + '\n<script>window.KUNTERLAND = ' + json.dumps(lands) + ';</script>' + ''.join(f'\n<script src="{n}"></script>' for n in names))
h = re.sub(r'<!--app-->.*?<!--/app-->\n', '', h, flags=re.S)
open(out + '/index.html', 'w').write(h)
print(names, lands, sum(os.path.getsize(f'{out}/{n}') for n in names) / 1e6, 'MB')

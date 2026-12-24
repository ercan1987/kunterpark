"""Baut aus docs/ eine Fassung für Seiten, die keine gepackten Dateien ausliefern: alles steckt als Text in JavaScript."""
import base64, glob, os, re, shutil, sys
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
for f in glob.glob(out + '/gamedata*.js') + [out + '/index.wasm']:
    if os.path.exists(f): os.remove(f)
for f in ('index.js', 'index.audio.worklet.js', 'index.audio.position.worklet.js', 'index.png'):
    shutil.copy('docs/' + f, out)
PART = 15_000_000
names = []
for name in ('index.pck', 'index.wasm'):
    b = base64.b64encode(open(f'docs/{name}.z', 'rb').read()).decode()
    for i in range(0, len(b), PART):
        names.append(f'gamedata{len(names) + 1 if names else ""}.js')
        open(f'{out}/{names[-1]}', 'w').write('// Kunterpark, gepackt, siehe tools/pack.py\n((self.KUNTERDATEN ??= {})["' + name + '"] ??= []).push("' + b[i:i + PART] + '");\n')
h = open('docs/index.html').read()
h = h.replace('<script src="index.js"></script>', '<script src="index.js"></script>' + ''.join(f'\n<script src="{n}"></script>' for n in names))
h = re.sub(r'<!--app-->.*?<!--/app-->\n', '', h, flags=re.S)
open(out + '/index.html', 'w').write(h)
print(names, sum(os.path.getsize(f'{out}/{n}') for n in names) / 1e6, 'MB')

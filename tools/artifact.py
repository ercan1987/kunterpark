"""Baut aus docs/ eine Fassung für Seiten, die keine .pck-Dateien ausliefern (Spieldaten als JavaScript)."""
import base64, os, shutil, sys, re
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
for f in ('index.js', 'index.wasm', 'index.audio.worklet.js', 'index.audio.position.worklet.js', 'index.png'):
    shutil.copy('docs/' + f, out)
b = base64.b64encode(open('docs/index.pck', 'rb').read()).decode()
# in Stücke geteilt, weil eine einzelne Datei höchstens 32 MB groß sein darf
PART = 20_000_000
parts = [b[i:i + PART] for i in range(0, len(b), PART)]
for i, x in enumerate(parts):
    name = 'gamedata.js' if i == 0 else f'gamedata{i + 1}.js'
    open(f'{out}/{name}', 'w').write('// Spieldaten von Kunterpark (Modelle, Klänge, Skripte), siehe tools/artifact.py\nself.KUNTERDATEN = (self.KUNTERDATEN || "") + "' + x + '";\n')
tags = ''.join(f'\n<script src="gamedata{"" if i == 0 else i + 1}.js"></script>' for i in range(len(parts)))
h = open('docs/index.html').read()
h = h.replace('<script src="index.js"></script>', '<script src="index.js"></script>' + tags)
h = re.sub(r'<!--app-->.*?<!--/app-->\n', '', h, flags=re.S)
a = h.index('else engine.startGame('); e = h.index('}).then(', a)
h = h[:a] + '''else engine.config.update({ onProgress: (a, b) => {
	const g = 32012415;
	$('#b i').style.width = Math.min(100, a / (b || g) * 100) + '%';
	if (a >= (b || g)) $('#t').textContent = 'Gleich geht es los …';
} }), Promise.all([engine.init(cfg.executable), engine.preloadFile(Uint8Array.from(atob(KUNTERDATEN), c => c.charCodeAt(0)).buffer, 'index.pck')])
	.then(() => engine.start({ args: ['--main-pack', 'index.pck'] })).then(''' + h[e + len('}).then('):]
open(out + '/index.html', 'w').write(h)

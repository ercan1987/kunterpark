"""Baut aus docs/ eine Fassung für Seiten, die keine .pck-Dateien ausliefern (Spieldaten als JavaScript)."""
import base64, os, shutil, sys, re
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
for f in ('index.js', 'index.wasm', 'index.audio.worklet.js', 'index.audio.position.worklet.js', 'index.png'):
    shutil.copy('docs/' + f, out)
b = base64.b64encode(open('docs/index.pck', 'rb').read()).decode()
open(out + '/gamedata.js', 'w').write('// Spieldaten von Kunterpark (Modelle, Klänge, Skripte), siehe tools/artifact.py\nself.KUNTERDATEN = "' + b + '";\n')
h = open('docs/index.html').read()
h = h.replace('<script src="index.js"></script>', '<script src="index.js"></script>\n<script src="gamedata.js"></script>')
a = h.index('else engine.startGame('); e = h.index('}).then(', a)
h = h[:a] + '''else engine.config.update({ onProgress: (a, b) => {
	const g = 32012415;
	$('#b i').style.width = Math.min(100, a / (b || g) * 100) + '%';
	if (a >= (b || g)) $('#t').textContent = 'Gleich geht es los …';
} }), Promise.all([engine.init(cfg.executable), engine.preloadFile(Uint8Array.from(atob(KUNTERDATEN), c => c.charCodeAt(0)).buffer, 'index.pck')])
	.then(() => engine.start({ args: ['--main-pack', 'index.pck'] })).then(''' + h[e + len('}).then('):]
open(out + '/index.html', 'w').write(h)

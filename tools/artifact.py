"""Baut aus docs/ eine Fassung für Seiten, die keine gepackten Dateien ausliefern: alles steckt als Text in JavaScript."""
import glob, json, os, re, shutil, sys
import numpy as np
# Eine Fassung darf höchstens 256 MiB groß sein, mit Base64 sprengen die neun Länder das. Darum 13 Bit auf zwei Zeichen (Aufschlag 23 statt 33 Prozent).
ABC = np.array([c for c in range(33, 127) if chr(c) not in '"\\<'], 'u1')          # 91 Zeichen, 91 * 91 > 8192
def pack13(b):
    """vorn die Länge und ein Leerzeichen, dann je 13 Bit zwei Zeichen"""
    bits = np.unpackbits(np.frombuffer(b, 'u1')); bits = np.pad(bits, (0, -len(bits) % 13)).reshape(-1, 13)
    v = bits @ (1 << np.arange(12, -1, -1)); return f'{len(b)} ' + np.stack([ABC[v // 91], ABC[v % 91]], 1).tobytes().decode()
UNPACK = """(s => {
				const p = s.slice(0, 12).indexOf(' ');
				if (p < 0) return Uint8Array.from(atob(s), c => c.charCodeAt(0));           // ältere Datei, noch Base64
				const n = +s.slice(0, p), o = new Uint8Array(n), T = new Uint8Array(127);
				for (let c = 33, k = 0; c < 127; c++) if (c != 34 && c != 60 && c != 92) T[c] = k++;
				for (let i = p + 1, j = 0, b = 0, h = 0; j < n; i += 2) {
					b = b << 13 | T[s.charCodeAt(i)] * 91 + T[s.charCodeAt(i + 1)];
					for (h += 13; h >= 8 && j < n;) o[j++] = b >> (h -= 8) & 255;
				}
				return o;
			})(src.join(''))"""
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
for f in glob.glob(out + '/gamedata*.js') + [out + '/index.wasm']:
    if os.path.exists(f): os.remove(f)
for f in ('index.js', 'index.audio.worklet.js', 'index.audio.position.worklet.js', 'index.png'):
    shutil.copy('docs/' + f, out)
PART = 15_000_000
names = []
lands = {}
for name in ('index.pck', 'index.wasm', *(os.path.basename(f)[:-2] for f in sorted(glob.glob('docs/land_*.z')))):
    b = pack13(open(f'docs/{name}.z', 'rb').read())
    for i in range(0, len(b), PART):
        if name.startswith('land_'):         # lädt die Seite erst bei der Reise
            f = f'gamedata_{name[5:-4]}{i // PART + 1 if i else ""}.js'
            lands.setdefault(name[5:-4], []).append(f)
        else:
            f = f'gamedata{len(names) + 1 if names else ""}.js'
            names.append(f)
        open(f'{out}/{f}', 'w').write('// Kunterpark, gepackt, siehe tools/pack.py\n((self.KUNTERDATEN ??= {})["' + name + '"] ??= []).push("' + b[i:i + PART] + '");\n')
h = open('docs/index.html').read()
old = "Uint8Array.from(atob(src.join('')), c => c.charCodeAt(0))"; assert old in h; h = h.replace(old, UNPACK)
h = h.replace('<script src="index.js"></script>', '<script src="index.js"></script>' + '\n<script>window.KUNTERLAND = ' + json.dumps(lands) + ';</script>' + ''.join(f'\n<script src="{n}"></script>' for n in names))
h = re.sub(r'<!--app-->.*?<!--/app-->\n', '', h, flags=re.S)
open(out + '/index.html', 'w').write(h)
print(names, lands, sum(os.path.getsize(f'{out}/{n}') for n in names) / 1e6, 'MB')
print('zusammen', sum(os.path.getsize(f) for f in glob.glob(out + '/*')) / 2 ** 20, 'MiB von 256')

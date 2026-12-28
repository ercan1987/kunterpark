#!/usr/bin/env python3
"""Bommels Stimme. Spricht alle festen Sätze aus dem Spiel und legt sie nach assets/voice/.

    python3 -I tools/bommel.py <Ordner tts> [--nur-liste]

Sprecher: Thorsten-Voice mit Gefühlen (Thorsten Müller, CC0), Modell „thorsten_emotional“ von Piper, abgespielt mit sherpa-onnx (<2).
Danach macht WORLD (pyworld) die Stimme höher, kleiner und die Satzmelodie viel größer. Von mehreren Versuchen bleibt
der lebhafteste, den die Spracherkennung (Whisper) noch richtig versteht.
Der Dateiname ist ein Kürzel des Satzes, siehe Voice.key() im Spiel.
"""
import sys, os, re, glob, hashlib, json, subprocess, difflib
import numpy as np
ROOT = os.path.abspath(sys.argv[1]); HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); OUT = HERE + '/assets/voice'
STR = r'"((?:[^"\\]|\\.)*)"'


def split(t):
    t = t.replace('\\n', ' ').replace('\\"', '"')
    return [s.strip() for s in re.findall(r'[^.!?…]+(?:[.!?…]+[“"]?|$)', t) if re.search(r'\w', s)]


def key(s):
    return hashlib.md5(s.encode()).hexdigest()[:12]


def lines():
    L = []
    def grab(f, pat, group=1):
        for m in re.finditer(pat, open(f'{HERE}/scripts/{f}', encoding='utf-8').read()): L.append(m[group])
    for f in glob.glob(HERE + '/scripts/**/*.gd', recursive=True):
        f = f[len(HERE) + 9:]
        for row in open(f'{HERE}/scripts/{f}', encoding='utf-8'):
            if re.search(r'Game\.say\.emit\(|\bsay\.emit\(|hud\.say\(|Game\.speak\("|^\s*say\(\[', row) and 'race_say' not in row: L += re.findall(STR, row)
            if f in ('ui/guide.gd', 'ui/lessons.gd') and '"text": ' in row: L += re.findall(STR, row.split('"text": ')[1].split('", "')[0] + '"')
            if f in ('core/game.gd', 'world/isles.gd') and '"tip": ' in row: L += re.findall(r'"tip": ' + STR, row)
            if f == 'core/tale_text.gd' and '["bommel", ' in row:
                L += re.findall(r'\["bommel", ' + STR, row)
                if '"opts"' in row: L += re.findall(r'\["(?:[^"\\]|\\.)*", ' + STR + r'\]', row.split('"opts"')[1])
    grab('core/director.gd', r'return "((?:Upsi|Das Geld)[^"]*)"'); grab('world/isles.gd', r'"(Ein Sandsturm![^"]*)"'); grab('world/isles.gd', r'"(Es hat geschneit![^"]*)"')
    grab('world/isles.gd', r'"(Über Nacht[^"]*)"'); grab('world/isles.gd', r'"(Kleine Wölkchen[^"]*)"'); grab('world/isles.gd', r'"(Die Strömung[^"]*)"')
    town = open(HERE + '/scripts/world/outside.gd', encoding='utf-8').read()
    for k in ('park', 'bus', 'harbor', 'hangar', 'station'):
        for n in re.findall(STR, re.search(r'"%s": \{"stars": \d+, "names": \[(.*?)\]' % k, town)[1]): L.append(f'Die Leute vom Bau „{n}“ finden nicht zum Tor!')
    for g in ('Weltklasse!', 'Super Bahn!', 'Macht Spaß.', 'Geht so.', 'Langweilig.'):
        for w in ('Achterbahn', 'Panoramabahn', 'Kanufahrt'): L.append(f'{w}: {g}')
    grab('rides/track_judge.gd', r', "([A-ZÄÖÜ][^"]{12,}[.!])"\]')
    L += REACT_ALL
    out = {}
    for t in L:
        for s in split(t):
            if '%' in s or '{' in s or len(s) < 3 or not re.search(r'[.!?…]', s) : continue
            out[s] = key(s)
    return out


# Ausrufe für Sätze, die sich ändern (Namen, Zahlen) und deshalb nicht fertig gesprochen sein können
REACT = {'froh': ['Juhu!', 'Hurra!', 'Jippie!', 'Wow!', 'Super!', 'Hihihi!', 'Klasse!'], 'schreck': ['Oh nein!', 'Oje, oje!', 'Achtung!', 'Uiuiui!', 'Ach du liebe Zeit!'], 'neugier': ['Oh!', 'Guck mal!', 'Schau mal!', 'Na so was!', 'Huhu!']}
REACT_ALL = [w for l in REACT.values() for w in l]


def mood(s):
    if re.search(r'Iih|Müll|kotz|Pfütze', s): return ['disgusted', 'surprised']
    if re.search(r'traurig|weint|schuld|vermisst|ach, nichts|zersprungen|unwichtig|Geld war alle|leiht dir', s): return ['neutral', 'drunk', 'surprised']
    if re.search(r'Oje|Oh nein|kaputt|müde|Sturm|sturm|Achtung|Schnell|HALT|klaut|Frechdachs|quietsch|finden nicht|ärgern|Uiui|liebe Zeit|Hilf', s): return ['surprised', 'angry']
    return ['amused', 'surprised']


def main():
    W = lines(); print(len(W), 'Sätze,', sum(map(len, W)), 'Zeichen')
    json.dump(W, open('/tmp/bommel.json', 'w'), ensure_ascii=False, indent=0)
    if '--nur-liste' in sys.argv: return
    import sherpa_onnx, pyworld as pw
    D = glob.glob(ROOT + '/e/vits*')[0]; H = glob.glob(ROOT + '/sherpa-onnx-whisper-base')[0]
    SID = dict(amused=0, angry=1, disgusted=2, drunk=3, neutral=4, sleepy=5, surprised=6, whisper=7)
    def tts(ns, nw): return sherpa_onnx.OfflineTts(sherpa_onnx.OfflineTtsConfig(model=sherpa_onnx.OfflineTtsModelConfig(vits=sherpa_onnx.OfflineTtsVitsModelConfig(model=glob.glob(D + '/*.onnx')[0], tokens=D + '/tokens.txt', data_dir=D + '/espeak-ng-data', noise_scale=ns, noise_scale_w=nw), num_threads=1)))
    T = tts(.9, .95)
    R = sherpa_onnx.OfflineRecognizer.from_whisper(encoder=H + '/base-encoder.int8.onnx', decoder=H + '/base-decoder.int8.onnx', tokens=H + '/base-tokens.txt', language='de', num_threads=1)
    norm = lambda s: re.sub(r'[^a-zäöüß0-9 ]', '', s.lower()).strip()

    def hear(x, sr):
        q = R.create_stream(); q.accept_waveform(sr, np.pad(x, 4000).astype(np.float32)); R.decode_stream(q); return q.result.text

    def creature(x, sr, pitch, wide, size, bend, wob):
        f, t = pw.harvest(x, sr, f0_floor=60, f0_ceil=480, frame_period=5); f = pw.stonemask(x, f, t, sr); sp = pw.cheaptrick(x, f, t, sr); ap = pw.d4c(x, f, t, sr)
        v = f > 0
        if not v.any(): return None, 0
        # Oktavsprünge der Messung glätten, sonst quiekt es
        lf = np.log(np.where(v, f, np.nan)); med = np.nanmedian(lf); lf = np.where(np.abs(lf - med) > np.log(1.75), med + np.sign(lf - med) * np.log(1.75), lf)
        i = np.arange(len(f)); g = np.interp(i, i[v], lf[v]); w = np.hanning(9); g = np.convolve(np.pad(g, 4, 'edge'), w / w.sum(), 'valid')
        n = i / len(f); g = med + (g - med) * wide + np.log(pitch) + bend * (n - .5) + wob * np.sin(i * .005 * 2 * np.pi * 6.4)
        g = np.where(v, np.clip(np.exp(g), 150, 900), 0); k = sp.shape[1]; q = np.arange(k) / size
        s2 = np.stack([np.interp(q, np.arange(k), r) for r in sp]); a2 = np.stack([np.interp(q, np.arange(k), r) for r in ap])
        y = pw.synthesize(g.astype(float), s2.copy(order='C'), a2.copy(order='C'), sr, 5); u = g[g > 0]
        return y, 12 * np.log2(np.percentile(u, 95) / np.percentile(u, 5))

    os.makedirs(OUT, exist_ok=True); poor = []
    for no, (s, k) in enumerate(W.items()):
        fn = f'{OUT}/{k}.ogg'
        if os.path.exists(fn): continue
        say = s.replace('+1', 'plus eins').replace('„', '').replace('“', '').replace('HALT', 'Halt').replace('gaaanz', 'gaanz')
        sad = mood(s)[0] in ('neutral', 'drunk'); best = None
        for m in mood(s):
            for sp_ in ((.92, 1.0) if not sad else (.85,)):
                a = T.generate(say, sid=SID[m], speed=sp_); x = np.array(a.samples, dtype=float); sr = a.sample_rate
                if len(x) < 2000: continue
                y, span = creature(x, sr, 1.95 if m in ('amused', 'neutral', 'drunk', 'disgusted') else 2.0, 1.25 if sad else 1.75, 1.26, -.35 if sad else .22 if s.endswith(('!', '?')) else 0., .035 if sad else .012)
                if y is None: continue
                ok = difflib.SequenceMatcher(None, norm(say), norm(hear(y / np.abs(y).max() * .8, sr))).ratio() if len(s) > 14 else 1.
                score = min(ok, .93) * 100 + min(span, 22)
                if best is None or score > best[0]: best = (score, ok, span, m, y, sr)
        score, ok, span, m, y, sr = best; e = np.abs(y); on = np.nonzero(e > .02 * e.max())[0]; y = y[max(0, on[0] - 400):on[-1] + 1500]
        y = y / np.sqrt(np.mean(y ** 2)) * .13; y = np.tanh(y * 1.15) / 1.15; y[-600:] *= np.linspace(1, 0, 600)
        subprocess.run(['ffmpeg', '-y', '-v', 'error', '-f', 'f32le', '-ar', str(sr), '-ac', '1', '-i', '-', '-af', 'highpass=f=140,treble=g=2:f=5000', '-c:a', 'libvorbis', '-q:a', '1', fn], input=y.astype('<f4').tobytes(), check=True)
        if ok < .8: poor.append((round(ok, 2), s))
        print(no, k, m, 'verstanden %.2f Spanne %.0f' % (ok, span), s, flush=True)
    print('schlecht verstanden:', poor)


main()

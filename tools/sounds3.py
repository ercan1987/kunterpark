#!/usr/bin/env python3
"""Dritte Lieferung Geräusche: jubelnde Mitfahrer, Technik der Achterbahnen, Buden, Gäste, Feuerwerk. Echte Aufnahmen aus FSD50K, nur CC0.

    python3 tools/sounds3.py <Ordner mit den Quellen> [name …]

Die Aufnahmen holt das Skript einzeln von huggingface.co/datasets/Fhrozen/FSD50k nach <Quellen>/fsd/clips. <Quellen>/fsd/cc0.json: Liste der
gemeinfreien Aufnahmen (aus den Angaben von FSD50K). Die passenden Stellen sucht find() aus sounds2.py, das Erkennungsnetz muss das Gewünschte hören.
Horrorschreie sind ausgeschlossen, hier jubeln nur Leute, die Spaß haben.
"""
import sys, os, json, importlib.util, subprocess
import numpy as np
here = os.path.dirname(os.path.abspath(__file__))
sp = importlib.util.spec_from_file_location('snd2', here + '/sounds2.py'); Z = importlib.util.module_from_spec(sp); sp.loader.exec_module(Z); S = Z.S; SR = S.SR; ONLY = sys.argv[2:]
F = S.ROOT + '/fsd'; CC0 = json.load(open(F + '/cc0.json')); os.makedirs(F + '/clips', exist_ok=True); used = {}


def load(k, a=0., b=None):
    k = str(k); r = CC0[k]; f = f'{F}/clips/{k}.wav'
    if not os.path.exists(f): subprocess.run(['curl', '-sfL', '-m', '120', '-o', f, f"https://huggingface.co/datasets/Fhrozen/FSD50k/resolve/main/clips/{r['s']}/{k}.wav"], check=True)
    used[k] = (r['t'], r['u'], f'https://freesound.org/s/{k}/')
    x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', f, '-ac', '1', '-ar', str(SR), '-f', 'f32le', '-'], capture_output=True, check=True).stdout, np.float32).astype(float); return x[int(a * SR):int(b * SR) if b else None]


S.load = load
KIDS = ['Screaming', 'Children shouting', 'Cheering', 'Shout', 'Yell', 'Whoop', 'Laughter', 'Child speech, kid speaking', 'Children playing', 'Baby laughter', 'Giggle', 'Crowd']
R = {   # Name: (Aufnahmen, erwartet, Anzahl, kürzeste, längste, Tonhöhe, Angaben für cut, Fläche?)
    'woo': ([333421, 333418, 333420, 274510, 267984, 62375, 62378, 333411], KIDS, 7, .5, 2.2, 1.1, dict(fi=.02, fo=.4, hi=7000, rms=.08, lo=150), False),
    'woah': ([397317, 324890, 274510], KIDS + ['Speech', 'Sigh', 'Crowd'], 4, .5, 2.4, 1.08, dict(fi=.02, fo=.4, hi=6500, rms=.08), False),
    'kidslaugh': ([416703, 244331, 244332, 371342, 178419, 209210, 184616, 184618, 36938, 428504, 323702, 238638, 218308], ['Laughter', 'Giggle', 'Baby laughter', 'Chuckle, chortle', 'Belly laugh'], 9, .7, 2.8, 1.04, dict(fi=.02, fo=.3, hi=7500, rms=.08, lo=170), False),
    'hooray': ([139971, 139972, 139973, 403057, 182571, 182572, 267246, 267248, 267249], KIDS + ['Applause', 'Clapping'], 5, 1.2, 3.6, 1.1, dict(fi=.05, fo=1., hi=7000, rms=.085), False),
    'fair': ([320469, 341509, 361400, 340962], KIDS + ['Speech', 'Hubbub, speech noise, speech babble', 'Chatter'], 5, 7, 11, 1.04, dict(fi=2., fo=2.6, hi=4200, lo=170, rms=.055), True),
    'cafe': ([363712, 324783, 411542, 380803], ['Speech', 'Hubbub, speech noise, speech babble', 'Chatter', 'Conversation', 'Crowd'], 3, 6, 8, 1.03, dict(fi=1.2, fo=1.6, hi=3200, lo=170, rms=.045), True),
    'lift': ([171510, 108849, 375708, 375709, 252015], ['Ratchet, pawl', 'Mechanisms', 'Clicking', 'Tools', 'Sewing machine', 'Typewriter'], 4, 1.1, 1.5, .85, dict(fi=.03, fo=.12, hi=5000, rms=.06), True),
    'hiss': ([140036, 263116, 234782, 182359, 352449], ['Hiss', 'Steam', 'Air brake', 'Spray', 'Whoosh, swoosh, swish', 'Pour'], 4, .35, 1.5, 1., dict(fi=.01, fo=.5, hi=8000, lo=300, rms=.055), False),
    'latch': ([125343, 386207, 386204, 399012, 147018], None, 4, .1, .6, .9, dict(fi=.003, fo=.12, hi=6000, rms=.07), False),
    'wheels': ([340462, 340463, 340464, 432372, 254778, 103025], ['Train', 'Rail transport', 'Railroad car, train wagon', 'Vehicle', 'Clickety-clack'], 4, 3.2, 3.6, 1.1, dict(fi=.6, fo=1., hi=2600, lo=90, rms=.06), True),
    'popcorn': ([199512, 428938], None, 3, 2, 2.6, 1., dict(fi=.1, fo=.5, hi=8000, rms=.05), True),
    'fryer': ([239639, 137258, 351406, 232691, 233296], ['Frying (food)', 'Sizzle', 'Boiling'], 4, 2, 2.6, 1., dict(fi=.15, fo=.7, hi=9000, lo=250, rms=.045), True),
    'icecubes': ([380273, 380285, 199400, 119917, 95741], None, 5, .3, 1.5, 1., dict(fi=.004, fo=.25, hi=9000, rms=.05), False),
    'milk': ([153290, 216012, 118202], ['Steam', 'Hiss', 'Coffee', 'Boiling', 'Water', 'Pour', 'Mechanisms'], 3, 1.5, 2.6, 1., dict(fi=.05, fo=.6, hi=8000, lo=200, rms=.045), False),
    'balloonpop': ([324529, 324530, 324531, 324532, 324533, 324534, 324535], None, 5, .03, .5, 1.05, dict(fi=.001, fo=.1, hi=6000, rms=.06, peak=.7), False),
    'burp': ([392227, 181951, 426739, 51803, 378564, 382645, 232451], ['Burping, eructation'], 6, .18, .9, 1.28, dict(fi=.01, fo=.12, hi=4500, rms=.07), False),
    'yawn': ([252226, 238399, 399623, 202105, 240139, 272030], None, 5, .8, 2.4, 1.22, dict(fi=.05, fo=.4, hi=5000, rms=.05), False),
    'crunch': ([333825, 275015, 191653, 382660, 362024, 420463, 244243], None, 7, .12, .8, 1.05, dict(fi=.004, fo=.12, hi=9000, rms=.055), False),
    'squeaktoy': ([11567, 11568, 11569, 11571, 201285], None, 5, .08, .7, 1., dict(fi=.004, fo=.08, hi=6500, rms=.045), False),
    'rocket': ([186931, 186933, 404434, 404436, 140721, 140723, 140725], None, 5, .6, 2., 1., dict(fi=.02, fo=.3, hi=6500, rms=.045), False),
    'crackle': ([140717, 353171, 213235, 213240, 213241], ['Fireworks', 'Firecracker', 'Explosion', 'Boom', 'Crackle', 'Crowd', 'Gunshot, gunfire'], 4, 1.2, 3.0, 1., dict(fi=.02, fo=1., hi=7000, rms=.05), True),
    'windchime': ([423491, 423492, 423495, 118978, 118979, 361427], ['Wind chime', 'Chime', 'Bell', 'Glockenspiel', 'Tinkle', 'Jingle bell'], 5, 2, 4.5, 1., dict(fi=.05, fo=1.2, hi=10000, lo=300, rms=.035), True),
    'thunderfar': ([414064, 193333, 434352, 159685, 237542], ['Thunder', 'Thunderstorm', 'Rumble'], 4, 4, 7, 1., dict(fi=.8, fo=2.2, hi=900, lo=35, rms=.06), True),
    'macaw': ([392030], None, 3, .2, 1.4, 1.1, dict(fi=.01, fo=.15, hi=7000, rms=.045), False),
    'monkey': ([332724], None, 3, 1.4, 2.8, 1.25, dict(fi=.2, fo=.7, hi=4500, rms=.045), True),
    'wrench': ([386202, 386206, 399011, 147018, 386205], None, 5, .15, 1.2, 1., dict(fi=.004, fo=.15, hi=6500, rms=.055), False),
    'wheel': ([433861, 252015, 375708], None, 3, 1.6, 2.4, 1., dict(fi=.01, fo=.4, hi=7000, rms=.05), True),
    'baby': ([416664, 416681, 416689, 416701, 170786, 416700], ['Child speech, kid speaking', 'Speech', 'Babbling', 'Baby laughter', 'Laughter'], 6, .3, 1.8, 1., dict(fi=.02, fo=.2, hi=7000, rms=.065), False),
    'gallop': ([175356, 392235, 392236, 165532, 197212], ['Horse', 'Clip-clop', 'Livestock, farm animals, working animals', 'Animal', 'Run'], 4, 1.6, 2.2, 1.08, dict(fi=.05, fo=.35, hi=4000, rms=.06), True),
    'cancrash': ([398981, 275681], None, 3, .2, 1.1, 1.1, dict(fi=.003, fo=.2, hi=9000, rms=.06), False),
    'register': ([209578, 32904, 32903, 108278, 233286], None, 4, .3, 1.6, 1.05, dict(fi=.004, fo=.25, hi=8000, rms=.055), False),
    'windup': ([336606, 336607, 336608, 171233], None, 4, .5, 2., 1., dict(fi=.01, fo=.2, hi=7000, rms=.045), False),
    'dunk': ([190081, 190092, 190101, 190128, 189504, 269003], ['Splash, splatter', 'Water', 'Liquid', 'Slosh'], 6, .5, 2.2, 1., dict(fi=.004, fo=.5, hi=8000, rms=.075), False),
    'quack': ([233103, 416893, 160686, 233135], ['Duck', 'Quack', 'Goose', 'Honk', 'Fowl', 'Bird'], 4, .15, 1., 1.05, dict(fi=.01, fo=.15, hi=6000, rms=.045), False),
}
TAKES = {}
for name, (ids, want, n, lo, hi, p, fmt, tex) in R.items():
    if ONLY and name not in ONLY: continue
    Z.BASE = set(used); G = Z.find([str(i) for i in ids], want, n, lo, hi, tex, .10)
    for i, g in enumerate(G): S.save(f'{name}_{i}', S.cut(S.pitch(g[6], p), **fmt), 2)
    TAKES[name] = len(G); print(f'{name:11s} {len(G)}/{n}', ' '.join(f'{g[3]}@{g[4]:.1f}-{g[5]:.1f}:{g[2][:14]}{g[1]:.2f}' for g in G), flush=True)


def screams():
    """Ein ganzer Zug voll Leute: die fröhlich kreischende Menge vom Jahrmarkt, darüber einzelne Kinder und Frauen. Schwillt an, wird im Vorbeifahren etwas tiefer."""
    L = {'menge': (124022, None), 'kind1': (315828, (0, 1.3)), 'kind2': (315833, (0, 1.6)), 'kinder': (397317, (.3, 3.6)), 'frauen': (184416, (2.4, 5.2)), 'juhu': (82800, (.6, 3.4)), 'woo': (333421, (.1, 2.3)), 'hurra': (403057, (.2, 3.0))}
    T = [(.4, ['kind1', 'frauen'], 1.06, 2.4), (2.0, ['kind2', 'woo'], 1.10, 2.2), (4.6, ['kinder', 'kind1'], 1.02, 2.8), (6.2, ['juhu', 'kind2'], 1.08, 2.4), (8.4, ['frauen', 'kinder'], 1.12, 2.6), (10.8, ['kind1', 'hurra'], .98, 2.4), (12.6, ['kinder', 'woo'], 1.06, 2.0), (14.6, ['kind2', 'frauen'], 1.14, 2.8), (16.2, ['juhu', 'kind1'], 1.0, 2.6)]
    nrm = lambda x: x / max(1e-6, np.percentile(np.abs(x), 99)); r = np.random.default_rng(8)
    for i, (a, w, p, d) in enumerate(T):
        n = int(d * SR); y = np.zeros(n + SR)
        def put(x, at, v): b = int(at * SR); x = x[:len(y) - b]; y[b:b + len(x)] += x * v
        put(nrm(S.pitch(load(124022, a, a + d * p * 1.1), p)), 0, .8)
        for q, k in enumerate(w): f, c = L[k]; put(nrm(S.pitch(load(f, *c), p * r.uniform(.95, 1.08))), [.08, .35][q], [.75, .5][q])
        t = np.arange(len(y)) / SR; at = np.cumsum(1.035 - .07 / (1 + np.exp(-(t - d * .55) * 5))); y = np.interp(at, np.arange(len(y)), y)[:n]          # im Vorbeifahren tiefer
        y *= np.minimum(1, (t[:n] / .28) ** 1.3 + .12); S.save(f'scream_{i}', S.cut(y, lo=170, hi=7000, fi=.03, fo=.9, rms=.085), 2)
    TAKES['scream'] = len(T); print('scream', len(T))


if not ONLY or 'scream' in ONLY: screams()
old = json.load(open('/tmp/takes3.json')) if os.path.exists('/tmp/takes3.json') else {}; old.update(TAKES); json.dump(old, open('/tmp/takes3.json', 'w'))
u = json.load(open('/tmp/used3.json')) if os.path.exists('/tmp/used3.json') else {}; u.update({k: list(v) for k, v in used.items()}); json.dump(u, open('/tmp/used3.json', 'w'), ensure_ascii=False)

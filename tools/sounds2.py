#!/usr/bin/env python3
"""Zweite Lieferung Geräusche: jede Bahn klingt nach sich selbst, dazu Buden, Tiere, Inseln und lustige Töne.

    python3 tools/sounds2.py <Ordner mit den Quellen> [name …]

Aufnahmen: dieselben gemeinfreien Quellen wie in sounds.py. Die passenden Stellen sucht das Skript selbst (laut genug, sauber
eingegrenzt, und das Erkennungsnetz YAMNet hört dort wirklich das Gewünschte). Melodien und Quatschtöne: FluidR3 GM.
"""
import sys, os, importlib.util, glob, csv, json, subprocess
import numpy as np
here = os.path.dirname(os.path.abspath(__file__))
sp = importlib.util.spec_from_file_location('snd', here + '/sounds.py'); S = importlib.util.module_from_spec(sp); sp.loader.exec_module(S)
from scipy.signal import butter, sosfiltfilt, resample_poly
SR, ROOT, ONLY = S.SR, S.ROOT, sys.argv[2:]
rng = np.random.default_rng(11)

# --- Erkennungsnetz ------------------------------------------------------------------------------------------------
from ai_edge_litert.interpreter import Interpreter
CLS = [r['display_name'] for r in csv.DictReader(open(ROOT + '/yam/cm.csv'))]
I = Interpreter('/tmp/yt/m/package/src/model/yamnet.tflite'); I.allocate_tensors(); A, B = I.get_input_details()[0], I.get_output_details()[0]


def heard(x, want):
    y = resample_poly(x, 160, 441); y = y / max(1e-6, np.abs(y).max()) * .7; y = np.pad(y, (0, max(0, 16000 - len(y)))); m = np.zeros(521)
    for a in range(0, max(1, len(y) - 15599), 7800):
        z = np.pad(y[a:a + 15600], (0, max(0, 15600 - len(y[a:a + 15600])))).astype(np.float32); I.set_tensor(A['index'], z.reshape(A['shape'])); I.invoke(); m = np.maximum(m, I.get_tensor(B['index']).reshape(-1)[:521])
    return max([m[CLS.index(c)] for c in want if c in CLS] or [0.]), CLS[int(np.argmax(m))]


def esc(cat):
    return [r['filename'].rsplit('-', 1)[0] for r in csv.DictReader(open(ROOT + '/esc/meta/esc50.csv')) if r['category'] == cat and r['filename'].rsplit('-', 1)[0] in S.ESC and S.ESC[r['filename'].rsplit('-', 1)[0]][3] == 'CC0']


def parts(x, lo, hi):
    """Einzelne Ereignisse: von leise zu laut zu leise."""
    w = int(.02 * SR); e = np.sqrt(np.convolve(x * x, np.ones(w) / w, 'same')); top = np.percentile(e, 99.7)
    if top < .004: return
    on = e > max(.13 * top, 2.2 * np.percentile(e, 12)); i, n = 0, len(x)
    while i < n:
        if not on[i]: i += 1; continue
        j, q = i, 0
        while j < n and q < .11 * SR and j - i < hi * SR: q = 0 if on[j] else q + 1; j += 1
        if (j - q - i) >= lo * SR: yield max(0, i - int(.012 * SR)), min(n, j)
        i = j + 1


def find(src, want, n, lo, hi, texture=False, least=.12):
    got = []
    for k in src:
        try: x = S.load(k)[:SR * 30]
        except Exception as e: print('   fehlt', k, e); S.used.pop(str(k), None); S.used.pop(k, None); continue
        L = []
        if texture:
            m = int(hi * SR)
            for a in range(0, max(1, len(x) - m), int(m * .7)): L.append((a, a + m))
        else: L = list(parts(x, lo, hi))
        for a, b in L[:14]:
            y = x[a:b]
            if len(y) < lo * SR * .8 or np.abs(y).max() < .01: continue
            p, best = heard(y, want) if want else (1., '')
            crest = np.sqrt(np.mean(y * y))
            got.append((p + min(.2, crest), p, best, k, a / SR, b / SR, y))
    got.sort(key=lambda g: -g[0]); out, per = [], {}
    for cap in (1, 2, 4):              # erst aus verschiedenen Aufnahmen
        for g in got:
            if len(out) >= n: break
            if g[1] < least or per.get(g[3], 0) >= cap or any(o is g for o in out): continue
            out.append(g); per[g[3]] = per.get(g[3], 0) + 1
    keep = {str(g[3]) for g in out}
    for k in src:
        if str(k) not in keep and k not in BASE and str(k) not in BASE: S.used.pop(str(k), None); S.used.pop(k, None)
    return out


BASE = set()
E = esc
# Name: (Quellen, erwartet, Anzahl, kürzeste, längste, Tonhöhe, Angaben für cut, Fläche?)
R = {
    # Fahrgeschäfte
    'creak': (E('door_wood_creaks'), ['Creak', 'Squeak', 'Door'], 5, .3, 1.6, .8, dict(rms=.05, hi=4000, fo=.2)),
    'slosh': ([440, 444, 451, 457, 464, 306, 5], ['Water', 'Splash, splatter', 'Slosh', 'Waves, surf', 'Stream', 'Pour'], 4, .35, 1.6, .9, dict(rms=.06, hi=5000, fo=.3)),
    'paddle': ([451, 454], ['Water', 'Splash, splatter', 'Slosh', 'Rowboat, canoe, kayak'], 4, .2, 1.5, 1, dict(rms=.06, hi=5000, fo=.25)),
    'stream': ([142, 155, 173, 186, 194], ['Stream', 'Water', 'Waterfall', 'Gurgling'], 3, 3, 5.5, 1, dict(rms=.05, hi=5000, fi=1.2, fo=1.8), True),
    'plunge': ([448, 446, 459, 466, 469], ['Splash, splatter', 'Water'], 4, .3, 1.8, .85, dict(rms=.09, hi=6000, fo=.5)),
    'bubble': (E('water_drops') + [438], ['Drip', 'Water', 'Bubble', 'Gurgling', 'Liquid', 'Plop'], 5, .06, 1.2, .85, dict(rms=.06, hi=5000, fo=.12)),
    'buzz': ([18] + E('insects'), ['Bee, wasp, etc.', 'Insect', 'Fly, housefly', 'Buzz'], 4, .5, 2.4, 1, dict(rms=.04, hi=4500, fi=.25, fo=.6), True),
    'motor': ([426, 412, 425, 405] + E('engine'), ['Engine', 'Idling', 'Bus', 'Truck', 'Medium engine (mid frequency)', 'Vehicle'], 4, 2, 3.4, 1, dict(rms=.06, hi=1800, fi=.5, fo=1.), True),
    'brakes': ([396, 388], ['Air brake', 'Squeal', 'Tire squeal', 'Vehicle', 'Train', 'Car'], 2, .5, 2.2, 1.1, dict(rms=.05, hi=3500, fi=.05, fo=.4)),
    'steam': (E('train') + [402, 420], ['Train', 'Steam', 'Steam whistle', 'Railroad car, train wagon', 'Rail transport'], 4, 1.6, 2.8, 1.1, dict(rms=.06, hi=3500, fi=.3, fo=.7), True),
    'toot': ([413, 392, 399, 406], ['Train whistle', 'Steam whistle', 'Train horn', 'Whistle', 'Train', 'Toot'], 4, .4, 2.4, 1.15, dict(rms=.06, hi=4500, fo=.5)),
    'burner': ([169, 187, 156, 151], ['Fire', 'Steam', 'White noise', 'Hiss', 'Crackle'], 3, .8, 2.0, .8, dict(rms=.06, hi=3500, fi=.12, fo=.5), True),
    'fire': (E('crackling_fire') + [174, 200, 189, 146], ['Fire', 'Crackle'], 3, 3, 5, 1, dict(rms=.05, hi=6000, fi=.8, fo=1.4), True),
    'washer': (E('washing_machine'), ['Washing machine', 'Mechanical fan', 'Boiling', 'Engine', 'Vibration'], 4, 2.2, 3.6, 1.1, dict(rms=.06, hi=2600, fi=.5, fo=.9), True),
    'propeller': (E('helicopter') + [38], ['Helicopter', 'Propeller, airscrew', 'Aircraft'], 3, 2.2, 3.6, 1.25, dict(rms=.06, hi=2400, fi=.7, fo=1.2), True),
    'bikebell': ([389, 397, 410, 429, 104, 395], ['Bicycle bell', 'Bell', 'Ding'], 5, .25, 1.6, 1, dict(rms=.05, hi=8000, fo=.5)),
    'clink': ([326, 351, 375, 60], ['Glass', 'Chink, clink', 'Dishes, pots, and pans', 'Clang'], 5, .06, .9, 1.05, dict(rms=.05, hi=8000, fo=.3)),
    'ice': ([281, 190], None, 4, .12, .8, .9, dict(rms=.05, hi=6000, fo=.15)),
    'gulls': ([144, 226, 199], ['Gull, seagull', 'Bird', 'Waves, surf', 'Ocean'], 2, 3, 5, 1, dict(rms=.04, hi=6000, fi=1., fo=1.6), True),
    'evil': ([483, 490, 498, 479], ['Laughter', 'Chuckle, chortle', 'Belly laugh', 'Snicker'], 4, 1.2, 2.4, 1.15, dict(rms=.07, hi=5000, fo=.4), True),
    'clocktick': (E('clock_tick'), ['Tick-tock', 'Tick', 'Clock'], 3, 1.5, 3, .9, dict(rms=.05, hi=5000, fi=.1, fo=.4), True),
    'crow': (E('crow'), ['Crow', 'Caw', 'Bird'], 3, .25, 1.6, 1, dict(rms=.05, hi=5500, fo=.2)),
    'robo': ([109, 96, 105, 112], ['Robot', 'Speech synthesizer', 'Synthesizer', 'Sound effect', 'Video game music', 'Oink', 'Music'], 3, .3, 1.6, 1, dict(rms=.05, hi=5000, fo=.2)),
    'beeps': ([137, 123, 98, 99, 135, 124], ['Beep, bleep', 'Telephone', 'Alarm', 'Chirp tone', 'Sine wave'], 5, .08, .8, 1, dict(rms=.035, hi=5000, fo=.06)),
    'rattle': ([329, 340, 430, 433, 435], None, 4, .1, .9, 1, dict(rms=.05, hi=6000, fo=.15)),
    'laughs': ([489, 497, 476, 496, 481, 486], ['Laughter', 'Belly laugh', 'Chuckle, chortle', 'Giggle'], 5, 1.2, 2.6, 1.18, dict(rms=.07, hi=6000, fi=.08, fo=.6), True),
    'gasp': ([470, 234, 499, 487], ['Gasp', 'Breathing', 'Crowd', 'Sigh'], 3, .3, 1.8, 1.2, dict(rms=.06, hi=6000, fo=.4)),
    'snap': ([474, 488, 494], ['Finger snapping', 'Clapping', 'Hands'], 3, .04, .4, 1, dict(rms=.05, hi=7000, fo=.08)),
    # Buden
    'can': (E('can_opening'), None, 4, .2, 1.6, 1, dict(rms=.06, hi=8000, fo=.25)),
    'sip': (E('drinking_sipping'), ['Slurp', 'Gurgling', 'Liquid', 'Water', 'Chewing, mastication', 'Drink'] if 'Drink' in CLS else ['Slurp', 'Gurgling', 'Liquid', 'Water', 'Chewing, mastication'], 4, .25, 1.4, 1.12, dict(rms=.05, hi=6000, fo=.2)),
    'sizzle': ([195, 190, 157], None, 3, 1.4, 2.2, 1.25, dict(rms=.04, lo=2600, hi=11000, fi=.06, fo=1.1), True),
    'cutlery': ([431, 447, 461, 449, 434], ['Cutlery, silverware', 'Dishes, pots, and pans'], 4, .15, 1.2, 1, dict(rms=.05, hi=8000, fo=.2)),
    'scissors': ([358], None, 3, .15, 1.0, 1, dict(rms=.05, hi=8000, fo=.12)),
    'velcro': ([263, 268, 272, 315, 317], ['Tearing', 'Zipper (clothing)', 'Crumpling, crinkling', 'Scratch'], 3, .15, .9, 1, dict(rms=.05, hi=8000, fo=.1)),
    'typing': ([365, 370, 384, 361], ['Typing', 'Typewriter', 'Computer keyboard', 'Clicking'], 3, .4, 1.4, 1, dict(rms=.05, hi=6000, fo=.15)),
    'keys': ([344, 356, 378], ['Keys jangling', 'Jingle, tinkle'], 3, .2, 1.1, 1, dict(rms=.05, hi=9000, fo=.2)),
    # Tiere und Inseln
    'cow': (E('cow'), ['Moo', 'Cattle, bovinae'], 3, .6, 2.6, .86, dict(rms=.06, hi=3500, fi=.05, fo=.4)),
    'sheep': (E('sheep'), ['Bleat', 'Sheep', 'Goat'], 3, .4, 1.6, 1.1, dict(rms=.05, hi=5000, fo=.25)),
    'pig': (E('pig'), ['Oink', 'Pig'], 3, .2, 1.2, 1.15, dict(rms=.05, hi=4500, fo=.2)),
    'hen': (E('hen'), ['Cluck', 'Chicken, rooster', 'Fowl'], 3, .3, 1.6, 1.05, dict(rms=.05, hi=6000, fo=.25)),
    'duck': ([258], ['Duck', 'Quack', 'Goose'], 4, .1, 1.0, 1.05, dict(rms=.05, hi=5000, fo=.15)),
    'wind': (E('wind') + [171, 188, 197, 209, 176], ['Wind', 'Wind noise (microphone)', 'Howl', 'Rustling leaves', 'White noise'], 4, 5, 8, 1, dict(rms=.05, hi=2400, fi=2.2, fo=3.), True),
    'jungle': ([183, 164, 203, 198, 254], ['Bird', 'Bird vocalization, bird call, bird song', 'Insect', 'Cricket', 'Chirp, tweet', 'Frog'], 4, 5, 8, .94, dict(rms=.045, lo=500, hi=7000, fi=1.8, fo=2.6), True),
    'cicada': ([164, 167] + E('crickets'), ['Cricket', 'Insect', 'Mosquito'], 3, 4, 6, .9, dict(rms=.03, lo=1500, hi=7000, fi=1.4, fo=2.), True),
    'churchbell': (E('church_bells'), ['Church bell', 'Bell', 'Change ringing (campanology)'], 2, 3, 4.8, .95, dict(rms=.05, hi=3500, fi=.05, fo=2.2), True),
    'snowstep': ([281, 288, 322], None, 5, .08, .5, .95, dict(rms=.05, hi=6000, fo=.06)),
    'sandstep': ([312, 288, 308, 287, 260], None, 5, .08, .5, .85, dict(rms=.045, hi=3200, fo=.06)),
    'skate': ([244], None, 3, .3, 1.8, 1, dict(rms=.05, hi=4500, fi=.05, fo=.3)),
    'alarm': (E('siren') + [401], ['Siren', 'Civil defense siren', 'Alarm', 'Police car (siren)'], 2, .8, 2.2, 1.1, dict(rms=.05, hi=3000, fi=.1, fo=.6), True),
}


def recordings():
    for name, v in R.items():
        if ONLY and name not in ONLY: continue
        src, want, n, lo, hi, p, fmt = v[:7]; g = find(src, want, n, lo, hi, len(v) > 7)
        for i, (_, q, best, k, a, b, y) in enumerate(g): S.save(f'{name}_{i}', S.cut(S.pitch(y, p), **fmt), 2 if len(y) < 2 * SR else 1)
        TAKES[name] = len(g); print(f'{name:10} {len(g)}/{n} ', ' '.join(f'{k}@{a:.1f}-{b:.1f}({q:.2f} {best[:14]})' for _, q, best, k, a, b, _ in g), flush=True)


# --- Melodien je Bahn ------------------------------------------------------------------------------------------------
def motif(name, layers, q=.16, g=.42, wet=.22):
    if ONLY and name not in ONLY: return
    m = S.Mix(6)
    for ins, mel, vol, pan in layers:
        t = 0.
        for w in mel.split():
            n, d = w.split(':'); d = float(d)
            if n != 'r':
                for x in n.split('+'): m.add(t, ins, x, max(.12, d * q * 1.05), vol, pan)
            t += d * q
    m.out(name, g, wet, 7500, 2); TAKES[name.rsplit('_', 1)[0]] = max(TAKES.get(name.rsplit('_', 1)[0], 0), int(name.rsplit('_', 1)[1]) + 1)


M = {   # kurze Erkennungsmelodie beim Losfahren
    'scarab': [('pizzicato_strings', 'd4:1 e-4:1 f#4:1 g4:1 a4:2 g4:1 f#4:1 d4:4', .5, -.1), ('melodic_tom', 'd3:2 a3:1 a3:1 d3:2 a3:2 d3:3', .4, .15), ('xylophone', 'r:8 d6:1 a5:1 d6:3', .16, .3)],
    'genie': [('shanai', 'd4:3 e-4:1 f#4:2 g4:1 f#4:1 e-4:2 d4:4', .3, -.1), ('orchestral_harp', 'd4:1 f#4:1 a4:1 d5:1 f#5:1 a5:1 d6:3', .4, .15), ('celesta', 'r:9 a5:1 b-5:1 d6:4', .2, .3)],
    'husky': [('accordion', 'c4:1 e4:1 g4:1 e4:1 a4:2 g4:1 e4:1 f4:1 e4:1 d4:1 g3:1 c4:4', .4, -.1), ('tinkle_bell', 'c5:1 c5:1 c5:1 c5:1 c5:1 c5:1 c5:1 c5:1 c5:1 c5:1 c5:1 c5:1', .2, .2), ('tuba', 'c2:2 g2:2 c2:2 g2:2 c2:4', .4, .1)],
    'angler': [('bassoon', 'c3:2 e3:1 g3:1 a3:2 g3:2 f3:1 e3:1 d3:1 g2:1 c3:4', .5, -.1), ('xylophone', 'r:2 g5:1 e5:1 r:2 c6:1 a5:1 r:2 g5:1 b5:1 c6:3', .2, .25)],
    'skate': [('music_box', 'g5:2 e5:1 c5:2 e5:1 d5:2 f5:1 b4:3 c5:1 e5:1 g5:1 c6:4', .4, -.1), ('pizzicato_strings', 'c3:1 g3:1 e4:1 c3:1 g3:1 e4:1 g2:1 g3:1 f4:1 g2:1 g3:1 f4:1 c3:3', .35, .15)],
    'polar': [('tuba', 'c2:3 g2:1 a2:2 g2:2 f2:2 g2:2 c2:4', .5, -.1), ('celesta', 'r:1 e5:1 g5:1 c6:1 r:1 a5:1 c6:1 e6:1 r:1 d6:1 b5:1 g5:1 c6:4', .25, .2)],
    'snowtower': [('clarinet', 'c4:1 d4:1 e4:1 f4:1 g4:1 a4:1 b4:1 c5:2 r:1 g4:1 e4:1 c4:4', .42, -.1), ('glockenspiel', 'r:7 c6:1 e6:1 g6:1 r:1 e6:1 c6:4', .2, .25)],
    'skilift': [('acoustic_guitar_nylon', 'c4:1 g4:1 e4:1 g4:1 f4:1 a4:1 c5:1 a4:1 g4:1 b4:1 d5:1 b4:1 c5:4', .45, -.1), ('flute', 'r:4 a5:2 g5:2 b5:2 g5:2 c6:4', .2, .2)],
    'aurora': [('orchestral_harp', 'c4:1 e4:1 g4:1 b4:1 d5:1 f#5:1 g5:1 b5:1 d6:4', .45, -.1), ('flute', 'c4:4 d4:4 g4:6', .25, .15), ('celesta', 'r:8 g6:1 f#6:1 d6:1 b5:3', .18, .3)],
    'iglu': [('celesta', 'c5:1 e5:1 g5:2 f5:1 e5:1 d5:2 e5:1 g5:1 c6:4', .32, -.1), ('pizzicato_strings', 'c3:2 g3:2 d3:2 g3:2 c3:1 g3:1 c4:3', .42, .15)],
    'cactus': [('marimba', 'd4:1 f#4:1 a4:1 r:1 d4:1 g4:1 b-4:1 r:1 a4:1 d5:3', .5, -.1), ('pizzicato_strings', 'd3:2 a3:2 g3:2 d3:2 a3:1 d3:3', .4, .15), ('woodblock', 'd5:1 r:1 d5:1 r:1 d5:1 d5:1 r:2 d5:1', .16, .3)],
    'snake': [('oboe', 'a4:2 b-4:1 a4:1 g4:1 f#4:1 g4:1 a4:1 f#4:1 e-4:1 d4:4', .42, -.1), ('melodic_tom', 'd3:2 d3:1 a3:1 d3:2 a3:2 d3:2 a3:1 a3:1 d3:2', .4, .15)],
    'funnel': [('orchestral_harp', 'd5:1 b-4:1 a4:1 g4:1 f#4:1 e-4:1 d4:1 a3:1 d4:1 f#4:1 a4:1 d5:3', .5, -.1), ('clarinet', 'r:4 d4:2 f#4:1 g4:1 a4:2 d4:4', .3, .15)],
    'oasis': [('acoustic_guitar_nylon', 'd4:2 a4:2 g4:1 f#4:1 e-4:2 f#4:1 g4:1 a4:4', .5, -.1), ('flute', 'r:4 d5:3 c5:1 b-4:2 a4:5', .22, .2)],
    'fennek': [('celesta', 'a5:2 f#5:2 g5:2 d5:2 e-5:1 f#5:1 d5:4', .3, -.1), ('pizzicato_strings', 'd4:2 a3:2 b-3:2 g3:2 a3:2 d4:3', .42, .15)],
    'pyramid': [('french_horn', 'd3:3 e-3:1 f#3:4 a3:2 d4:5', .5, -.1), ('timpani', 'd2:3 r:1 d2:4 a2:2 d2:4', .5, .1), ('orchestral_harp', 'r:8 a4:1 b-4:1 d5:1 f#5:3', .25, .25)],
    'carousel': [('accordion', 'g4:1 c5:1 e5:1 g5:2 e5:1 c5+e5+g5:4', .4, -.1), ('glockenspiel', 'r:3 g5:2 e5:1 c6:4', .16, .3)],
    'whale': [('french_horn', 'c3:3 g3:3 c4:6', .5, -.1), ('timpani', 'c3:3 r:3 g2:4', .5, .1), ('ocarina', 'r:5 g5:2 e5:4', .2, .3)],
    'ferris': [('celesta', 'c5:1 e5:1 g5:1 c6:1 e6:1 g6:4', .4, 0), ('orchestral_harp', 'c4:1 g4:1 c5:1 e5:1 g5:1 c6:4', .35, .2)],
    'frog': [('bassoon', 'c3:1 r:1 c3:1 r:1 g3:1 r:1 c4:3', .5, 0), ('xylophone', 'r:4 g5:1 r:1 c6:3', .25, .2)],
    'coaster': [('trumpet', 'g4:1 g4:1 g4:1 c5:3 g4:1 c5+e5:5', .45, -.1), ('timpani', 'g2:1 g2:1 g2:1 c3:3 g2:1 c3:4', .5, .1)],
    'mono': [('vibraphone', 'e5:2 c5:2 g4:2 c5+e5:5', .45, 0)],
    'river': [('pan_flute', 'g4:1 a4:1 c5:2 a4:1 c5:1 d5:4', .5, -.1), ('melodic_tom', 'c3:2 g3:1 c3:2 g3:1 c3:3', .4, .2)],
    'slide': [('xylophone', 'c6:1 b5:1 a5:1 g5:1 f5:1 e5:1 d5:1 c5:3', .4, 0), ('tuba', 'r:7 c3:3', .5, 0)],
    'cups': [('celesta', 'g5:1 e5:1 g5:1 c6:2 a5:1 g5:3', .4, .1), ('pizzicato_strings', 'c4:2 g3:2 c4:3', .4, -.1)],
    'bumper': [('honkytonk_piano', 'c5:1 e5:1 g5:1 e5:1 c5:1 a4:1 g4:3', .45, 0), ('banjo', 'c4:2 g3:2 c4:3', .4, .2)],
    'jelly': [('vibraphone', 'c5:1 g5:1 d5:1 a5:1 e5:1 b5:4', .4, 0), ('kalimba', 'c4:2 e4:2 g4:3', .4, .2)],
    'ghost': [('church_organ', 'a4:1 g4:1 a4:4 g4:1 f4:1 e4:1 d4:1 c#4:2 d4:4', .4, 0)],
    'balloons': [('flute', 'c5:2 d5:1 e5:1 g5:4', .42, -.1), ('orchestral_harp', 'c4:1 e4:1 g4:1 c5:1 e5:1 g5:3', .35, .2)],
    'train': [('harmonica', 'g4:1 g4:1 e4:1 g4:2 a4:1 g4:4', .45, 0), ('banjo', 'c4:1 g4:1 c4:1 g4:1 c4:1 g4:1 c4:3', .3, .25)],
    'bus': [('tuba', 'c3:2 g2:2 c3:2 g2:2', .5, -.1), ('clarinet', 'c5:1 c5:1 d5:1 e5:1 r:1 c5:1 g5:3', .4, .1)],
    'sled': [('tinkle_bell', 'c6:1 c6:1 c6:2 c6:1 c6:1 c6:2 c6:1 e6:1 c6:3', .3, 0), ('glockenspiel', 'e5:1 e5:1 e5:2 g5:2 c6:4', .3, .2)],
    'giraffe': [('oboe', 'c4:1 d4:1 e4:1 g4:1 c5:1 e5:1 g5:4', .42, 0), ('pizzicato_strings', 'c3:2 e3:2 g3:2 c4:3', .4, .2)],
    'bees': [('fiddle', 'e5:.5 f5:.5 e5:.5 d#5:.5 e5:.5 f5:.5 g5:.5 g#5:.5 a5:3', .4, 0), ('kalimba', 'a4:1 c5:1 e5:1 a5:3', .35, .2)],
    'splash': [('accordion', 'd4:1 d4:1 f4:1 a4:2 g4:1 f4:1 d4:3', .42, 0), ('timpani', 'd3:2 a2:2 d3:4', .45, 0)],
    'fun': [('trombone', 'c4:1 b3:1 a#3:1 b3:1 c4:3', .45, 0), ('xylophone', 'c5:1 g5:1 f#5:1 g5:1 c6:3', .35, .2)],
    'octo': [('bassoon', 'e3:1 g3:1 b3:1 e4:2 d#4:1 e4:3', .45, 0), ('steel_drums', 'e5:2 b4:2 e5:3', .35, .2)],
    'mouse': [('piccolo', 'g5:.7 a5:.7 b5:.7 c6:1 g5:.7 c6:2', .32, 0), ('woodblock', 'g4:.7 g4:.7 g4:.7 c5:1 g4:.7 c5:2', .35, .2)],
    'caravan': [('shanai', 'd4:1 d#4:1 f#4:1 g4:2 f#4:1 d#4:1 d4:4', .36, 0), ('melodic_tom', 'd3:1 r:1 d3:1 d3:1 r:1 d3:1 d3:3', .4, .2)],
    'carpet': [('sitar', 'd4:1 f#4:1 g4:1 a4:1 a#4:1 a4:4', .5, 0), ('orchestral_harp', 'd4:.5 d#4:.5 f#4:.5 g4:.5 a4:.5 a#4:.5 c#5:.5 d5:3', .35, .2)],
    'bob': [('french_horn', 'g3:1 c4:1 e4:1 g4:4', .5, -.1), ('tinkle_bell', 'c6:1 c6:1 c6:1 c6:1 e6:3', .25, .2)],
    'floe': [('glockenspiel', 'e5:1 b5:1 g5:1 e6:1 b5:1 e6:4', .35, 0), ('vibraphone', 'e4:3 b4:4', .35, 0)],
    'ape': [('marimba', 'c4:.5 e4:.5 g4:.5 a4:.5 g4:.5 e4:.5 c4:1 d4:.5 f4:.5 a4:.5 c5:.5 a4:.5 f4:.5 g4:2.5', .5, -.1), ('woodblock', 'c5:1 r:1 c5:1 c5:1 r:1 c5:1 c5:2', .25, .2)],
    'croc': [('bassoon', 'c3:1.5 r:.5 g2:1.5 r:.5 a2:1 b2:1 c3:3', .5, -.1), ('marimba', 'r:1 e4:1 r:1 d4:1 r:1 f4:1 e4:3', .35, .2)],
    'falls': [('timpani', 'c2:1 r:1 c2:1 r:1 g2:.5 g2:.5 g2:.5 g2:.5 c3:3', .5, 0), ('french_horn', 'c4:2 g4:2 e4:1 f4:1 g4:4', .4, .1)],
    'toucan': [('flute', 'g4:.5 c5:.5 e5:1 d5:.5 e5:.5 g5:1 f5:.5 d5:.5 c5:3', .4, -.1), ('orchestral_harp', 'c3:1 g3:1 c4:1 g3:1 f3:1 c4:1 c3:3', .35, .2)],
    'jumbo': [('tuba', 'c2:1 g2:1 c2:1 g2:1 f2:1 c3:1 g2:1 c2:3', .5, -.1), ('clarinet', 'e4:1 g4:1 e4:1 g4:1 a4:1 c5:1 b4:1 c5:3', .3, .2)],
    'chameleon': [('xylophone', 'c4:.5 d#4:.5 f4:.5 f#4:.5 g4:1 r:.5 f#4:.5 f4:.5 d#4:.5 c4:2.5', .4, -.1), ('pizzicato_strings', 'c3:1 r:1 g3:1 r:1 c3:1 r:1 c4:2', .4, .2)],
    'treetop': [('orchestral_harp', 'c3:.5 g3:.5 c4:.5 e4:.5 g4:.5 c5:.5 e5:.5 g5:.5 c6:3', .45, -.1), ('flute', 'r:4 e5:1 d5:1 e5:3', .3, .2)],
    'temple': [('melodic_tom', 'c3:.75 c3:.75 g3:.5 c3:.75 c3:.75 a3:.5 c3:3', .5, -.1), ('marimba', 'r:2 g4:.5 a#4:.5 c5:1 a#4:.5 g4:.5 c5:3', .35, .2)],
    'lambs': [('music_box', 'c5:1 e5:1 g5:1 e5:1 f5:1 d5:1 e5:1 c5:3', .4, -.1), ('pizzicato_strings', 'c3:1 g3:1 c3:1 g3:1 d3:1 g3:1 c3:3', .4, .15)],
    'windmill': [('flute', 'g4:.5 a4:.5 b4:.5 d5:1.5 b4:.5 a4:.5 g4:1 a4:.5 b4:.5 g4:3', .4, -.1), ('orchestral_harp', 'g3:1 d4:1 g4:1 d4:1 c4:1 d4:1 g3:3', .35, .2)],
    'moonlift': [('celesta', 'e5:1.5 d5:.5 c5:1 g4:1 a4:1 c5:1 g4:4', .34, -.1), ('orchestral_harp', 'c3:1 g3:1 e4:1 g4:1 f3:1 c4:1 c3:3', .4, .15)],
    'airship': [('accordion', 'c4:1 e4:1 g4:1 e4:1 f4:1 a4:1 g4:3', .35, -.1), ('tuba', 'c2:1 g2:1 c2:1 g2:1 f2:1 g2:1 c2:3', .4, .1)],
    'unicorns': [('glockenspiel', 'g5:.5 c6:.5 e6:1 d6:.5 c6:.5 a5:1 g5:.5 a5:.5 c6:3', .28, .2), ('orchestral_harp', 'c3:.5 e3:.5 g3:.5 c4:.5 f3:.5 a3:.5 c4:.5 f4:.5 g3:.5 b3:.5 d4:.5 g4:.5 c4:3', .42, -.1)],
    'storm': [('timpani', 'c2:.5 c2:.5 g2:1 c2:.5 c2:.5 a2:1 g2:1 c3:3', .5, 0), ('french_horn', 'g3:2 c4:1 e4:1 d4:1 g4:4', .38, .1)],
    'drake': [('french_horn', 'c4:1 g4:2 f4:.5 e4:.5 d4:1 a4:2 g4:3', .4, -.1), ('orchestral_harp', 'c3:.5 g3:.5 c4:.5 e4:.5 f3:.5 c4:.5 f4:.5 a4:.5 g3:.5 d4:.5 g4:.5 b4:.5 c5:3', .35, .2)],
    'dreamland': [('music_box', 'e5:1 g5:1 c6:1.5 b5:.5 a5:1 f5:1 g5:3', .36, -.1), ('celesta', 'c4:1 g4:1 e4:1 g4:1 f4:1 a4:1 c5:3', .24, .2)],
    'moby': [('french_horn', 'c3:2 g3:2 e3:1 f3:1 g3:4', .42, -.1), ('orchestral_harp', 'c4:.5 e4:.5 g4:.5 c5:.5 g4:.5 e4:.5 f4:.5 a4:.5 c5:.5 a4:.5 g4:3', .36, .15)],
    'seahorses': [('celesta', 'g4:1 c5:1 e5:1 d5:1 c5:1 g4:1 a4:1 c5:1 g4:3', .34, -.1), ('orchestral_harp', 'c3:1 g3:1 e4:1 f3:1 c4:1 a4:1 g3:1 d4:1 c3:3', .4, .15)],
    'medusa': [('vibraphone', 'e4:1.5 g4:1.5 b4:1 d5:1.5 b4:.5 g4:4', .38, -.1), ('flute', 'r:4 b4:1 d5:1 e5:3', .26, .2)],
    'clams': [('marimba', 'c4:.5 e4:.5 g4:.5 r:.5 g4:.5 e4:.5 c4:1 f4:.5 a4:.5 c5:.5 r:.5 g4:1.5', .46, -.1), ('tinkle_bell', 'r:1.5 c6:1 r:2 c6:1 r:1.5 e6:2', .2, .2)],
    'manta': [('orchestral_harp', 'd3:.5 a3:.5 d4:.5 f4:.5 a4:.5 d5:.5 c5:.5 a4:.5 f4:.5 g4:.5 a4:3', .42, -.1), ('ocarina', 'd4:2 f4:1 g4:1 a4:4', .3, .15)],
    'puffer': [('tuba', 'c2:.5 d2:.5 e2:.5 f2:.5 g2:.5 a2:.5 b2:.5 c3:1 r:.5 c2:2', .5, -.1), ('xylophone', 'r:4 c5:.5 g5:.5 e5:.5 c5:1.5', .3, .2)],
    'kraken': [('accordion', 'd4:1 f4:1 a4:1 g4:1 f4:1 e4:1 d4:3', .38, -.1), ('timpani', 'd2:1.5 a2:1.5 d2:1.5 a2:1.5 d2:3', .45, .1)],
    'subs': [('vibraphone', 'c5:3 r:1 c5:3', .3, .2), ('bassoon', 'c3:.75 e3:.75 g3:.5 a3:1 g3:1 f3:.75 e3:.75 c3:2.5', .42, -.1)],
    'turtles': [('steel_drums', 'c4:1 e4:.5 g4:.5 a4:1 g4:1 e4:.5 f4:.5 d4:1 c4:2.5', .42, -.1), ('acoustic_guitar_nylon', 'c3:1 g3:1 e3:1 g3:1 f3:1 g3:1 c3:2', .36, .15)],
    'trex': [('timpani', 'c2:.5 c2:.5 g2:1 c2:.5 c2:.5 g2:1 c2:.5 g2:.5 c3:2', .5, 0), ('trombone', 'g3:1 g3:.5 c4:1.5 a3:1 g3:1 c4:2.5', .4, .1)],
    'dinos': [('bassoon', 'c3:.5 g3:.5 e3:.5 g3:.5 f3:.5 a3:.5 g3:1 e3:.5 d3:.5 c3:2', .44, -.1), ('marimba', 'c4:.5 r:.5 e4:.5 r:.5 f4:.5 r:.5 e4:1 d4:.5 g4:.5 c5:2', .36, .15)],
    'pteros': [('pan_flute', 'd4:1.5 a4:1.5 g4:.5 f4:.5 g4:1 a4:1 d5:3', .42, -.1), ('orchestral_harp', 'd3:.5 a3:.5 d4:.5 f4:.5 g3:.5 b3:.5 d4:.5 g4:.5 a3:.5 c4:.5 d4:3', .36, .15)],
    'eggs': [('xylophone', 'c5:.5 r:.5 c5:.5 r:.25 c5:.25 e5:.5 g5:.5 r:.5 g5:.5 c6:2', .34, .1), ('pizzicato_strings', 'c3:.5 g3:.5 c3:.5 g3:.5 e3:.5 c4:.5 g3:1 c3:2', .44, -.1)],
    'bronto': [('french_horn', 'f3:2 c4:2 a3:1 g3:1 f3:3', .42, -.1), ('orchestral_harp', 'f3:.5 a3:.5 c4:.5 f4:.5 a4:.5 f4:.5 c4:.5 a3:.5 g3:.5 c4:.5 f4:3', .36, .15)],
    'horns': [('tuba', 'g2:1 d2:1 g2:1 d2:1 c3:1 g2:1 d2:1 g2:2', .5, -.1), ('accordion', 'b3:1 d4:1 b3:1 d4:1 e4:1 d4:1 c4:1 b3:2', .32, .15)],
    'geysers': [('kalimba', 'c4:.5 e4:.5 g4:.5 c5:.5 d4:.5 f4:.5 a4:.5 d5:.5 e5:2.5', .46, -.1), ('ocarina', 'r:4 e4:1 g4:1 c5:2', .32, .2)],
    'lavaboat': [('french_horn', 'a3:1 e4:2 d4:.5 c4:.5 e4:1 a4:3', .4, -.1), ('timpani', 'a2:.5 a2:.5 e2:1 a2:.5 a2:.5 e2:1 a2:3', .46, .1)],
    'raptors': [('acoustic_guitar_nylon', 'e3:.25 e3:.25 g3:.5 e3:.25 e3:.25 a3:.5 e3:.25 g3:.25 b3:.5 d4:.5 e4:2', .5, -.1), ('melodic_tom', 'c3:.5 c3:.25 c3:.25 g3:.5 c3:.5 c3:.25 c3:.25 g3:.5 c4:1', .46, .1)],
    'fossil': [('xylophone', 'a4:.5 c5:.5 e5:.5 c5:.5 b4:.5 d5:.5 a4:1 e5:.5 e5:.5 a4:2', .36, .1), ('bassoon', 'a2:1 e3:1 f3:1 e3:1 a2:1 e3:1 a2:2', .42, -.1)],
    'wreck': [('accordion', 'e4:.5 a4:1 b4:.5 c5:1 b4:.5 a4:.5 e4:1 g4:1 a4:3', .36, -.1), ('pizzicato_strings', 'a2:1 e3:1 a2:1 e3:1 f3:1 g3:1 a2:3', .42, .15)],
    'zip': [('melodic_tom', 'c3:.7 c3:.7 g3:.7 c3:.7 g3:.7 c4:1.5', .5, 0), ('pan_flute', 'r:2 g4:1 c5:1 g5:4', .45, .1)],
    'lily': [('ocarina', 'd5:1 f5:1 a5:1 d5:1 f5:1 a5:3', .42, 0), ('kalimba', 'd4:1 a4:1 d5:1 a4:1 d5:3', .4, .2)],
    'comet': [('celesta', 'c5:.5 d5:.5 e5:.5 g5:.5 a5:.5 c6:.5 d6:.5 e6:.5 g6:4', .4, 0), ('french_horn', 'c4:4 g4:4', .4, 0)],
    'dream': [('music_box', 'e5:1 g5:1 b5:1 e6:1 d6:1 b5:4', .4, 0), ('choir_aahs', 'e4+g4+b4:8', .25, 0)],
    'rollpizza': [('accordion', 'c5:1 e5:1 g5:1 c5:1 e5:1 g5:3', .36, 0), ('fiddle', 'g5:1 f5:1 e5:1 d5:1 c5:3', .32, .2)],
    'cycle': [('clarinet', 'g4:1 c5:1 d5:1 e5:1 g5:1 e5:3', .42, 0), ('pizzicato_strings', 'c4:1 g4:1 c4:1 g4:1 c4:3', .4, .2)],
    'flume': [('banjo', 'g4:.7 a4:.7 b4:.7 d5:.7 b4:.7 a4:.7 g4:2.5', .5, 0), ('harmonica', 'g4:2 d5:3', .35, .2)],
    'washer': [('honkytonk_piano', 'c4:.6 e4:.6 g4:.6 c5:.6 g4:.6 e4:.6 c4:.6 g4:.6 c5:2', .4, 0)],
    'disco': [('synth_drum', 'c3:1 r:1 c3:1 r:1 c3:1 c3:.5 c3:.5 c3:2', .5, 0), ('trumpet', 'r:1 g4+c5:1 r:1 g4+c5:1 a4+d5:1 g4+c5:3', .4, .1)],
    'raft': [('pan_flute', 'd5:1 c5:1 a4:1 c5:1 d5:4', .42, 0), ('timpani', 'd3:1 d3:1 a2:1 a2:1 d3:3', .5, 0)],
    'space': [('vibraphone', 'c4:1 f#4:1 b4:1 f5:1 a#5:4', .4, 0), ('ocarina', 'r:3 c6:1 g5:1 c6:3', .25, .2)],
    'panda': [('koto', 'a4:1 c5:1 d5:1 e5:1 g5:1 a5:3', .5, 0), ('shakuhachi', 'r:3 a4:4', .4, .1)],
    'prop': [('trumpet', 'c4:1 e4:1 g4:1 c5:1 g4:1 c5+e5:4', .42, 0), ('timpani', 'c3:1 c3:1 c3:1 c3:1 g2:1 c3:3', .45, 0)],
    'volcano': [('timpani', 'c3:.5 c3:.5 c3:.5 c3:.5 c3:.5 c3:.5 g2:1 c3:3', .6, 0), ('trombone', 'c3:3 c#3:1 c3:4', .5, 0)],
    'puppet': [('xylophone', 'c5:1 c5:1 g5:1 g5:1 a5:1 a5:1 g5:3', .4, 0), ('bassoon', 'c3:2 e3:2 f3:2 c3:3', .4, 0)],
    'stage': [('trumpet', 'c5:1 c5:1 c5:1 e5+g5:4', .42, 0), ('timpani', 'c3:.4 c3:.4 c3:.4 c3:.4 c3:.4 c3:.4 c3:.6 c3:3', .5, 0)],
}
ENDS = [[('marimba', 'g5:1 e5:1 c5:3', .4, 0)], [('vibraphone', 'e5:1 g5:1 c6:3', .35, 0)], [('clarinet', 'c5:1 g4:1 c5:3', .36, 0)], [('pizzicato_strings', 'g4:1 g4:1 c5:3', .45, 0)], [('glockenspiel', 'c6:1 g5:1 e6:3', .25, 0)]]


def bend(ins, n, d, curve, v=.6):
    """Ein Instrumententon, dessen Höhe einer Kurve folgt (1 = unverändert)."""
    x = S.tone(ins, S.midi(n), d * 3 + 1.2, v); m = int(d * SR); r = curve(np.arange(m) / m); at = np.cumsum(r)
    y = np.interp(at, np.arange(len(x)), x, right=0.); f = int(.03 * SR); y[-f:] *= np.linspace(1, 0, f); return y


def silly():
    def put(name, y, rms=.07, hi=7000):
        if not ONLY or name.rsplit('_', 1)[0] in ONLY: S.save(name, S.cut(y, lo=70, hi=hi, fi=.004, fo=.05, rms=rms), 2)
        b, i = name.rsplit('_', 1); TAKES[b] = max(TAKES.get(b, 0), int(i) + 1)
    for i, (ins, n, f, w) in enumerate([('kalimba', 'c4', 13, .30), ('banjo', 'g3', 16, .34), ('kalimba', 'g3', 11, .4), ('banjo', 'd4', 14, .3)]):
        put(f'boing_{i}', bend(ins, n, .75, lambda t: (1 + w * np.exp(-3.2 * t) * np.sin(2 * np.pi * f * t * .75)) * (1 + .25 * t)))
    for i, (ins, n, d) in enumerate([('whistle', 'g4', .55), ('ocarina', 'c5', .5), ('whistle', 'c5', .4)]):
        put(f'slideup_{i}', bend(ins, n, d, lambda t: 2 ** (1.1 * t ** 1.5) * (1 + .012 * np.sin(2 * np.pi * 7 * d * t))), .05)
        put(f'slidedown_{i}', bend(ins, n, d * 1.25, lambda t: 2 ** (.9 - 1.3 * t ** 1.2) * (1 + .012 * np.sin(2 * np.pi * 7 * d * t))), .05)
    for i, (ins, n) in enumerate([('bassoon', 'c3'), ('oboe', 'f3'), ('trombone', 'e3')]):      # Hupe: tröööt
        put(f'tröt_{i}'.replace('ö', 'oe'), S.mix((0, bend(ins, n, .22, lambda t: 1.0 + .12 * np.sin(np.pi * t))), (.25, bend(ins, n, .42, lambda t: .84 - .06 * t))), .06, 3500)
    put('whalecall_0', bend('shakuhachi', 'c4', 2.2, lambda t: .5 * 2 ** (.7 * np.sin(np.pi * t * 1.3))), .05, 3000); put('whalecall_1', bend('ocarina', 'g4', 2.0, lambda t: .5 * 2 ** (.6 * np.cos(np.pi * t * 1.6))), .05, 3000)
    # wah wah waaah
    w = [bend('trombone', n, d, lambda t, d=d: 1 + (.03 * np.sin(2 * np.pi * 6 * d * t) - .05 * t) * (d > .5)) for n, d in (('a#3', .3), ('a3', .3), ('g#3', .3), ('g3', 1.1))]; put('womp_0', S.mix((0, w[0]), (.34, w[1]), (.68, w[2]), (1.02, w[3])), .06, 4000)


def jingles():
    for k, v in M.items(): motif(f'go_{k}_0', v)
    for i, v in enumerate(ENDS): motif(f'done_{i}', v, .13, .3)
    g = 'c5 d5 e5 g5 a5 c6 d6 e6 g6 c7'.split()
    motif('sparkle_0', [('celesta', ' '.join(f'{n}:.35' for n in g), .3, 0), ('orchestral_harp', ' '.join(f'{n}:.35' for n in g), .3, .2)], .16, .3); motif('sparkle_1', [('music_box', 'e6:.4 g6:.4 c7:.4 g6:.4 e6:.4 c7:2', .3, 0)], .16, .28); motif('sparkle_2', [('glockenspiel', 'c6:.5 e6:.5 g6:.5 c7:2', .25, 0), ('vibraphone', 'c5:.5 e5:.5 g5:.5 c6:2', .25, 0)], .16, .3)
    motif('tada_0', [('trumpet', 'g4+c5+e5:1 r:.3 g4+c5+e5:5', .42, 0), ('timpani', 'c3:1.3 c3:4', .5, 0)], .14, .45); motif('tada_1', [('french_horn', 'c4:1 e4:1 g4+c5:5', .45, 0), ('glockenspiel', 'r:2 c6:1 e6:1 g6:3', .2, .2)], .14, .42); motif('tada_2', [('honkytonk_piano', 'c4:.5 e4:.5 g4:.5 c5:.5 e5:.5 g5+c5:4', .42, 0), ('tuba', 'c3:2.5 c3:4', .4, 0)], .15, .42)
    motif('drumroll_0', [('timpani', ' '.join(['c3:.35'] * 22) + ' g2:.6 c3:4', .4, 0)], .13, .4)
    motif('uh_0', [('trombone', 'e3:1 d#3:4', .45, 0)], .16, .36); motif('uh_1', [('bassoon', 'g3:1 f#3:1 f3:3', .45, 0)], .16, .36)
    # Disko: vier Takte zum Mitwippen
    beat = 'c3:1 r:1 c3:1 r:1 c3:1 r:1 c3:1 c3:1 ' * 2
    motif('disco_0', [('synth_drum', beat, .5, 0), ('acoustic_bass', 'c2:1 r:1 c3:1 c2:1 r:1 a#2:1 g2:1 a2:1 ' * 2, .5, 0), ('steel_drums', 'r:2 e5:1 g5:1 r:1 e5:1 d5:1 c5:1 r:2 g5:1 a5:1 r:1 g5:1 e5:1 c5:1', .3, .2)], .2, .5, .12)


TAKES = {}
if __name__ == '__main__':
    recordings(); jingles(); silly()
    f = '/tmp/takes.json'; old = json.load(open(f)) if os.path.exists(f) and ONLY else {}
    old.update(TAKES); json.dump(old, open(f, 'w')); json.dump({k: list(v) for k, v in S.used.items()}, open('/tmp/used2.json', 'w'), ensure_ascii=False)
    print(len(TAKES), 'Töne', sum(TAKES.values()), 'Fassungen')

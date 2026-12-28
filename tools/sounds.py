#!/usr/bin/env python3
"""Baut alle Geräusche und die Musik des Parks aus echten Aufnahmen.

    python3 -I tools/sounds.py <Ordner mit den Quellen> [name …]

Geräusche: gemeinfreie Aufnahmen (CC0) aus FSD50K, ESC-50 und den Paketen von Kenney.
Musik: eigene Melodien, gespielt mit den gesampelten Instrumenten von FluidR3 GM.
Woher jede einzelne Aufnahme stammt, schreibt das Skript nach assets/audio/QUELLEN.md.

Quellen-Ordner (alles auf GitHub):
    moyutv-sound-library/  500 CC0-Aufnahmen aus FSD50K mit attribution.csv
    esc/                   ESC-50 von karolpiczak – hier NUR die als [CC0] markierten Aufnahmen
    kenney-…/, opengameart-kenney-sound-effect/   Kenney, CC0
    sfx-audio-library/     Kassenklingel, CC0
    gl/FluidR3_GM/         midi-js-soundfonts von gleitz, CC BY 3.0
"""
import sys, os, csv, glob, re, base64, subprocess, io
import numpy as np
from scipy.signal import butter, sosfiltfilt, fftconvolve, resample_poly

SR = 44100
ROOT = os.path.abspath(sys.argv[1])
ONLY = sys.argv[2:] if __name__ == '__main__' else []
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'audio')
FSD = list(csv.DictReader(open(f'{ROOT}/moyutv-sound-library/attribution.csv', encoding='utf-8-sig')))
ESC = {}
for l in open(f'{ROOT}/esc/LICENSE', encoding='utf-8'):
    m = re.match(r'- \[(\S+?)\.ogg\]: clip derived from (.*?) \((http\S+)\) by (.*?) \[(.*?)\]', l)
    if m: ESC[m[1]] = m.groups()[1:]
used = {}
LOUD = 1.75     # Grundlautheit aller Aufnahmen


def path(k):
    if isinstance(k, int):
        r = FSD[k]; assert 'zero' in r['audio license'].lower() or 'cc0' in r['audio license'].lower(), r
        used[str(k)] = (r['original title'], r['creator'], r['source']); return f"{ROOT}/moyutv-sound-library/{r['file']}"
    if k == 'cash':
        used[k] = ('Cha Ching.wav', 'deleted_user_96253', 'https://freesound.org/people/deleted_user_96253/sounds/351304/')
        return f'{ROOT}/sfx-audio-library/04_Climax_Impacts/cash_register_cha_ching.mp3'
    if k[0].isdigit():
        t, u, a, lic = ESC[k]; assert lic == 'CC0', k
        used[k] = (t, a, u); return glob.glob(f'{ROOT}/esc/audio/{k}-*.wav')[0]
    used[k] = (k, 'Kenney', 'https://kenney.nl'); return sorted(glob.glob(f'{ROOT}/**/{k}.ogg', recursive=True))[0]


def load(k, a=0.0, b=None):
    x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', path(k), '-ac', '1', '-ar', str(SR), '-f', 'f32le', '-'], capture_output=True, check=True).stdout, np.float32).astype(float)
    return x[int(a * SR):int(b * SR) if b else None]


def pitch(x, p):                       # schneller = höher, wie ein Kind statt eines Erwachsenen
    if p == 1: return x
    n = int(len(x) / p); return np.interp(np.arange(n) * p, np.arange(len(x)), x)


def cut(x, lo=90, hi=9000, fi=.008, fo=.15, rms=.1, peak=.92):
    rms = rms * LOUD
    x = sosfiltfilt(butter(2, [lo, hi], 'band', fs=SR, output='sos'), np.pad(x, 400))[400:-400]
    A, B = max(2, int(fi * SR)), min(len(x) - 1, int(fo * SR))
    x[:A] *= .5 - .5 * np.cos(np.linspace(0, np.pi, A)); x[-B:] *= .5 + .5 * np.cos(np.linspace(0, np.pi, B))
    w = int(.05 * SR); e = np.convolve(x * x, np.ones(w) / w, 'same')
    x = x * rms / np.sqrt(max(1e-9, np.percentile(e, 90)))
    return np.where(np.abs(x) > peak * .6, np.sign(x) * (peak * .6 + peak * .4 * np.tanh((np.abs(x) - peak * .6) / (peak * .4))), x)


def save(name, x, q=2):
    x = np.asarray(x); ch = 1 if x.ndim == 1 else 2
    subprocess.run(['ffmpeg', '-y', '-v', 'error', '-f', 'f32le', '-ar', str(SR), '-ac', str(ch), '-i', '-', '-c:a', 'libvorbis', '-q:a', str(q), f'{OUT}/{name}.ogg'], input=x.astype('<f4').tobytes(), check=True)


def mix(*parts):
    n = max(int(t * SR) + len(x) for t, x in parts); y = np.zeros(n)
    for t, x in parts: i = int(t * SR); y[i:i + len(x)] += x
    return y


# Name: Liste von Fassungen (Quelle, von, bis, Tonhöhe, weitere Angaben für cut)
S = {
    # Stimmen
    'giggle': [('4-164243-A', 0, 1.2, 1.08), ('4-164243-A', 2.88, 4.25, 1.05), ('4-181599-A', .22, 1.02, 1.0), ('1-72695-A', .85, 2.35, 1.0), ('3-118487-A', 1.4, 2.6, 1.0), (492, 7.25, 9.4, 1.0), (492, 2.15, 3.4, 1.0), ('1-36164-B', .7, 2.15, 1.18), (492, 7.3, 8.4, 1.12), ('4-164243-A', 1.2, 2.6, 1.12)],
    'cheer': [(228, .2, 3.5, 1.12), (242, 0, 1.9, 1.15), (485, 0, 4.2, 1.14), (471, 0, 3.5, 1.1)],
    'whee': [(259, 3, 5.4, 1.2), (259, 8.2, 10.8, 1.22), (259, 14, 16.4, 1.18), (259, 19.5, 22, 1.2), (471, .2, 2.4, 1.2)],
    'ooh': [(234, .1, 2.6, 1.15), (234, 4.9, 7.6, 1.15)],
    'clap': [('5-221567-A', .2, 3.4, 1), ('5-221568-A', 1.6, 4.6, 1), (495, 2, 5.2, 1)],
    # Alltag im Park
    'flush': [('1-51170-A', .1, 3.6, 1.05), ('1-51170-A', .1, 3.0, 1.15), ('5-197913-A', 0, 2.25, 1), ('5-185908-A', .1, 3.7, 1), ('1-28005-A', 0, 3.6, 1.05)],
    'splash': [(446, 0, 1.2, 1), (448, 0, 1.6, 1.05), (459, 0, .9, 1)],
    'hammer': [(330, .15, .75, 1), (330, .9, 1.5, 1.04), (330, 1.6, 2.2, .97), (330, 2.35, 2.95, 1.02)],
    'clank': [(363, .45, 1.3, 1), (363, 4.65, 5.5, 1.05), (359, 2.35, 3.2, 1)],
    'clack': [('impact_metal_light_000', 0, None, .8), ('impact_metal_light_001', 0, None, .85), ('impact_metal_light_002', 0, None, .8), ('impact_metal_light_003', 0, None, .84)],
    'break': [(359, 5.1, 6.5, 1), (363, 1.15, 2.9, .9)],
    'bell': [(385, 0, 1.8, .9), (100, 0, 2.2, 1.0)],
    'horn': [(392, .3, 2.9, 1), (413, .3, 3.2, 1.12)],
    'bus': [(423, .3, 3.6, 1)],
    'coin': [('handleCoins', 0, None, 1), ('handleCoins2', 0, None, 1), ('chipsHandle1', 0, None, 1.1)],
    'paper': [(357, .15, .7, 1), (357, 1.35, 1.85, 1), (357, 2.8, 3.3, 1.05)],
    'camera': [(380, 0, None, 1)],
    'door': [('doorOpen_1', 0, None, 1), ('doorClose_2', 0, None, 1)],
    'bin': [(443, 0, None, 1), ('impact_tin_medium_001', 0, None, .9)],
    'bump': [('impact_soft_heavy_000', 0, None, 1), ('impact_soft_heavy_002', 0, None, 1), ('impact_soft_heavy_003', 0, None, 1.06)],
    'boom': [(77, 0, None, .9), (79, 0, None, 1), (68, 0, 2.6, 1), (57, 0, None, 1)],
    'thunder': [(140, .4, 7, 1)],
    'step': [(f'footstep_concrete_00{i}', 0, None, 1) for i in range(5)],
    'grass': [(f'footstep_grass_00{i}', 0, None, 1) for i in range(4)],
    # Menschen
    'yay': [(485, .3, 1.8, 1.25), (242, .2, 1.7, 1.3), (228, .3, 1.8, 1.28), (471, .5, 2.0, 1.25)],
    'sneeze': [('5-221518-A', 3.6, 4.28, 1.18), ('4-156844-A', 4.45, 5.0, 1.22), ('4-157297-A', .95, 2.15, 1.25)],
    'eat': [('5-204114-A', 1.85, 2.6, 1), ('5-204114-A', 1.85, 2.6, 1.12), ('5-204114-A', 1.85, 2.6, .9), ('3-169907-A', 1.75, 3.0, 1.05)],
    'pour': [(467, 1.7, 3.6, 1), ('3-108451-A', 1.05, 3.0, 1), ('1-118559-A', 1.6, 3.55, 1)],
    'snore': [('4-183882-A', .1, 1.4, 1.15), ('2-52001-A', 0, 1.06, 1.12), ('4-183882-A', 4.15, 5.0, 1.15), ('3-151557-B', 1.45, 3.0, 1.1)],
    'cry': [('3-151081-A', 2.85, 4.95, .88), ('4-185575-B', 2.4, 4.9, .86), ('4-167077-C', 0, 2.2, .88)],
    'sigh': [('1-30709-A', 1.8, 2.8, 1.25), ('1-30709-A', .05, 1.1, 1.2)],
    'applause': [(478, .1, 3.7, 1), (491, .6, 4.2, 1), (475, .6, 4.2, 1)],
    'tap': [(463, 1.0, 3.0, 1), (467, 3.6, 5.6, 1.1)],
    'knock': [(332, 0, .6, 1.05)],
    # Tiere und Fahrzeuge
    'bark': [('2-118964-A', .1, .95, 1.2), ('2-114587-A', 0, 1.1, 1.25), ('4-192236-A', 2.75, 3.3, 1.15)],
    'meow': [('5-256452-A', 0, .8, 1.1), ('5-214759-A', 0, .75, 1.1), ('5-177614-A', .33, .78, 1.1)],
    'croak': [('5-187201-A', 0, 1.8, 1), ('5-187201-B', 1, 2.8, 1)],
    'rooster': [('5-233160-A', .25, 1.95, 1)],
    'honk': [(394, 1.42, 2.0, 1.1), (418, 1.12, 1.66, 1.1), (134, .35, .95, 1.1)],
    'car': [(419, 4.5, 9.5, 1), (422, 4.2, 8.8, 1), (415, 5.5, 9.4, 1.05)],
    'plane': [(417, 2, 8.5, 1)],
    # Baustelle, Technik
    'saw': [('1-9886-A', .1, 1.7, 1), ('3-96606-A', 0, 1.6, 1), ('2-184077-A', 1, 2.5, 1)],
    'drill': [(336, 2, 3.4, 1), (336, 9, 10.3, 1.05), (328, 6, 7.3, 1)],
    'chime': [(192, 0, 3.0, 1), (121, .1, 2.0, 1), (125, 3.5, 6.2, 1)],
    'zip': [(270, .2, .68, 1), (289, 1.15, 1.72, 1)],
    'whoosh': [(35, .45, .95, .9), (29, .05, .55, .85), (29, 1.45, 1.9, .8)],
    'robot': [(105, 0, 1.6, 1)],
    # Kasse
    'cash': [('cash', 0, None, 1)],
    'drawer': [(455, 0, None, 1)],
    'printer': [(350, .3, 3.0, 1)],
    'key': [(361, 0, .35, 1), (373, 1.75, 2.05, 1), (373, 3.45, 3.8, 1)],
    # Bedienung: leise Holz- und Papiertöne statt Piepsen
    'click': [('impact_wood_light_000', 0, None, 1.3), ('impact_wood_light_001', 0, None, 1.3), ('impact_wood_light_003', 0, None, 1.35)],
    'pop': [('cloth2', 0, None, 1.1), ('cloth3', 0, None, 1.1)],
    'place': [('impact_wood_heavy_001', 0, None, 1), ('impact_wood_heavy_003', 0, None, 1), ('impact_plank_medium_002', 0, None, 1)],
    'error': [('impact_wood_medium_002', 0, None, .7)],
    'page': [('bookFlip1', 0, None, 1), ('bookFlip3', 0, None, 1)],
    'swish': [('cloth1', 0, None, 1), ('cloth4', 0, None, 1)],
}
FMT = {'yay': dict(fi=.06, fo=.6, hi=6500), 'sneeze': dict(fo=.12, hi=7000), 'eat': dict(fo=.2, rms=.06, hi=7000), 'pour': dict(fi=.1, fo=.5, rms=.06), 'snore': dict(fi=.08, fo=.3, hi=3500, rms=.07), 'cry': dict(fi=.08, fo=.5, hi=5000, rms=.06), 'sigh': dict(fi=.05, fo=.3, rms=.05, hi=5000), 'applause': dict(fi=.4, fo=1.4, hi=7000), 'tap': dict(fi=.2, fo=.6, rms=.05), 'knock': dict(rms=.07), 'bark': dict(rms=.07, hi=6000), 'meow': dict(rms=.07, hi=6000), 'croak': dict(fi=.1, fo=.4, rms=.05), 'rooster': dict(fo=.3, rms=.06, hi=5000), 'honk': dict(rms=.06, hi=4000, fo=.12), 'car': dict(fi=1.2, fo=1.6, hi=2500, rms=.07), 'plane': dict(fi=1.8, fo=2.2, hi=2500, rms=.07), 'saw': dict(fi=.08, fo=.25, hi=5000, rms=.07), 'drill': dict(fi=.05, fo=.2, hi=4000, rms=.06), 'chime': dict(fo=.9, rms=.05), 'zip': dict(rms=.05), 'whoosh': dict(fi=.04, fo=.15, rms=.06), 'robot': dict(fo=.3, rms=.07, hi=5000),
    'giggle': dict(fo=.2, lo=180), 'cheer': dict(fi=.15, fo=1.2, hi=6500), 'whee': dict(fi=.25, fo=1.0, hi=6500), 'ooh': dict(fi=.05, fo=.9, hi=6000), 'clap': dict(fi=.3, fo=1.4, hi=7000),
    'flush': dict(fi=.1, fo=1.3, hi=5000), 'splash': dict(fo=.5, hi=7000), 'horn': dict(fi=.05, fo=.7, hi=4500, rms=.09), 'bus': dict(hi=1400, fi=.4, fo=1.4, rms=.07), 'bell': dict(fo=1., rms=.06), 'clank': dict(fo=.4, hi=6000, rms=.07), 'break': dict(fo=.5, hi=5000),
    'clack': dict(fo=.05, hi=4000, rms=.06), 'click': dict(fo=.03, hi=3500, rms=.05), 'pop': dict(rms=.05, fo=.08, hi=6000), 'place': dict(rms=.09, fo=.1, hi=4000), 'error': dict(rms=.07, hi=2500), 'boom': dict(lo=40, hi=5000, fo=.4), 'thunder': dict(lo=40, hi=2500, fi=.05, fo=3.),
    'step': dict(rms=.05, hi=5000, fo=.04), 'grass': dict(rms=.05, hi=6000, fo=.04), 'paper': dict(rms=.06, hi=7000), 'coin': dict(rms=.07, hi=9000), 'key': dict(rms=.06, hi=5000, fo=.05), 'printer': dict(rms=.06, hi=5000, fo=.4), 'cash': dict(rms=.08, hi=8000), 'bin': dict(rms=.06, hi=5000), 'hammer': dict(rms=.09, hi=5000), 'page': dict(rms=.05), 'swish': dict(rms=.05), 'camera': dict(rms=.06)}


def nature():
    """Hintergrund: lange, ruhige Stücke mit Ein- und Ausblende. Sfx streut sie mit Pausen, nichts läuft im Kreis."""
    for i, (k, a, b, hi) in enumerate([(149, 4.5, 13.8, 7000), (159, 1.2, 13.2, 7000), (172, .5, 9.6, 7000), ('4-182795-A', 0, 4.9, 7000), (154, 6, 14, 6500)]):
        save(f'birds_{i}', cut(load(k, a, b), lo=1100, hi=hi, fi=1.2, fo=1.8, rms=.05), 2)
    for i, (k, a, b) in enumerate([(150, 0, 10), (150, 9, 20), (165, 1, 13)]):
        save(f'sea_{i}', cut(load(k, a, b), lo=90, hi=3800, fi=2.5, fo=3.5, rms=.07), 1)
    for i, (k, a, b) in enumerate([('4-202749-A', 0, 5), (193, 1.6, 7)]):
        save(f'crickets_{i}', cut(load(k, a, b), lo=1500, hi=6000, fi=1.2, fo=1.6, rms=.03), 2)
    for i, (k, a, b, p) in enumerate([(256, 1, 15, 1.12), (184, 1, 15, 1.1), (256, 5, 16, 1.2)]):
        save(f'crowd_{i}', cut(pitch(load(k, a, b), p), lo=160, hi=2600, fi=3, fo=3.5, rms=.06), 1)
    for i, (k, a, b) in enumerate([(180, 0, 10), (161, 1, 13), (157, 0, 5.3)]):
        save(f'rain_{i}', cut(load(k, a, b), lo=200, hi=5500, fi=1.6, fo=1.8, rms=.06), 1)
    # Fahrgeräusch der Bahnen: 9 s, nahtlos; es klingt nur, solange ein Wagen in der Nähe wirklich fährt
    x = cut(load(420, 1, 12.3), lo=60, hi=1500, fi=.01, fo=.01, rms=.09); n, f = 9 * SR, 2 * SR; r = np.sqrt(np.linspace(0, 1, f))
    y = x[:n].copy(); y[:f] = y[:f] * r + x[n:n + f] * r[::-1]; save('roll', y, 1)


# ---- Musik und Klänge aus gesampelten Instrumenten -----------------------------------------
NOTE = {'c': 0, 'd': 2, 'e': 4, 'f': 5, 'g': 7, 'a': 9, 'b': 11}
FLAT = ['C', 'Db', 'D', 'Eb', 'E', 'F', 'Gb', 'G', 'Ab', 'A', 'Bb', 'B']
_inst, _smp = {}, {}


def midi(n):
    s = NOTE[n[0]]; i = 1
    while n[i] in '#-': s += 1 if n[i] == '#' else -1; i += 1
    return 12 * (int(n[i:]) + 1) + s


def tone(ins, m, d, v):
    if ins not in _inst:
        _inst[ins] = dict(re.findall(r'"([A-G]b?\d)": ?"data:audio/mp3;base64,([^"]+)"', open(f'{ROOT}/gl/FluidR3_GM/{ins}-mp3.js').read()))
    k = (ins, m)
    if k not in _smp:
        b = base64.b64decode(_inst[ins][f'{FLAT[m % 12]}{m // 12 - 1}'])
        x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', '-', '-ac', '1', '-ar', str(SR), '-f', 'f32le', '-'], input=b, capture_output=True).stdout, np.float32).astype(float)
        i = int(np.argmax(np.abs(x) > .02 * np.abs(x).max())); x = x[max(0, i - 60):]; _smp[k] = x / max(1e-6, np.abs(x[:SR]).max())
    n = min(len(_smp[k]), int((d + .22) * SR)); x = _smp[k][:n].copy(); r = min(n, int(.2 * SR)); x[-r:] *= np.linspace(1, 0, r) ** 1.5
    return x * v


class Mix:
    def __init__(s, d): s.y = np.zeros((int((d + 3) * SR), 2)); s.r = np.random.default_rng(5)
    def add(s, t, ins, n, d, v, pan=0.):
        x = tone(ins, midi(n) if isinstance(n, str) else n, d, v * s.r.uniform(.86, 1.06)); i = max(0, int((t + s.r.normal(0, .006)) * SR)); x = x[:len(s.y) - i]
        s.y[i:i + len(x), 0] += x * np.sqrt(.5 * (1 - pan)); s.y[i:i + len(x), 1] += x * np.sqrt(.5 * (1 + pan))
    def out(s, name, g=.8, wet=.25, hi=7000, q=3):
        m = int(1.3 * SR); ir = s.r.normal(size=(m, 2)) * np.exp(-np.arange(m) / SR / .3)[:, None]; ir = sosfiltfilt(butter(1, 3500, fs=SR, output='sos'), ir, axis=0); ir[:, 1] = .7 * ir[:, 0] + .5 * ir[:, 1]; ir /= np.sqrt((ir ** 2).sum(0))
        y = s.y + wet * np.stack([fftconvolve(s.y[:, c], ir[:, c])[:len(s.y)] for c in (0, 1)], 1)
        y = sosfiltfilt(butter(1, [50, hi], 'band', fs=SR, output='sos'), y, axis=0); f = int(1.5 * SR); y[-f:] *= np.linspace(1, 0, f)[:, None]
        e = np.nonzero(np.abs(y).max(1) > 1e-3 * np.abs(y).max())[0][-1]; y = y[:e]; save(name, y / np.abs(y).max() * g, q)


CH = {'C': 'c3 e3 g3', 'G7': 'b2 f3 g3', 'G': 'b2 d3 g3', 'Dm': 'd3 f3 a3', 'F': 'c3 f3 a3', 'Am': 'c3 e3 a3', 'C7': 'c3 e3 b-3', 'D7': 'c3 d3 f#3', 'Em': 'b2 e3 g3', 'D': 'd3 f#3 a3', 'E7': 'd3 e3 g#3', 'A7': 'c#3 e3 g3'}
RT = {'C': ('c2', 'g2'), 'G7': ('g2', 'd2'), 'G': ('g2', 'd2'), 'Dm': ('d2', 'a2'), 'F': ('f2', 'c2'), 'Am': ('a2', 'e2'), 'C7': ('c2', 'g2'), 'D7': ('d2', 'a2'), 'Em': ('e2', 'b2'), 'D': ('d2', 'a2'), 'E7': ('e2', 'b2'), 'A7': ('a2', 'e2')}
up = lambda n, k=12: midi(n) + k


def play(m, t0, mel, q, voices, gap=.92):
    t = t0
    for w in mel.split():
        n, d = w.split(':'); d = float(d)
        if n != 'r':
            for ins, k, v, pan in voices: m.add(t, ins, up(n, k), d * q * gap, v, pan)
        t += d * q


def waltz():
    q = 60 / 126; bar = 3 * q      # gemütlicher Walzer: Klarinette, Akkordeon, gezupfter Bass
    A1 = 'g4:1 c5:1 e5:1 g5:2 e5:1 f5:1 d5:1 b4:1 g4:3 a4:1 d5:1 f5:1 a5:2 f5:1 e5:1 g5:1 e5:1 c5:2 g4:1'
    A2 = 'g4:1 c5:1 e5:1 g5:2 e5:1 f5:1 d5:1 b4:1 g4:3 a4:1 b4:1 c5:1 d5:1 f5:1 b4:1 c5:3 c5:1 r:2'
    B1 = 'a5:2 f5:1 c5:2 f5:1 g5:1 e5:1 c5:1 g4:3 f5:2 d5:1 b4:2 d5:1 e5:1 f5:1 e5:1 c5:3'
    form = [(A1, 'C C G7 G7 Dm Dm C C', 0), (A2, 'C C G7 G7 F G7 C C', 0), (B1, 'F F C C G7 G7 C C7', 1), (A2, 'C C G7 G7 F G7 C C', 2)]
    m = Mix(bar * 32)
    for j, (mel, ch, st) in enumerate(form):
        t0 = j * 8 * bar
        play(m, t0, mel, q, [[('clarinet', 0, .42, -.15)], [('flute', 0, .36, .1), ('celesta', 12, .1, .3)], [('clarinet', 0, .34, -.15), ('flute', 12, .16, .15)]][st])
        for i, c in enumerate(ch.split()):
            b = t0 + i * bar; m.add(b, 'pizzicato_strings', RT[c][i % 2], q * 1.6, .5)
            for k in (1, 2):
                for x in CH[c].split(): m.add(b + k * q, 'accordion', up(x), q * .45, .075, .2)
    m.out('music_waltz')


def stroll():
    q = 60 / 96; bar = 4 * q       # Spaziergang: Marimba, Gitarre, Kontrabass
    A = 'd5:.5 e5:.5 g5:1 b4:1 d5:1 e5:.5 d5:.5 b4:1 g4:2 a4:.5 b4:.5 c5:1 e5:1 d5:.5 c5:.5 b4:1 d5:1 a4:2 d5:.5 e5:.5 g5:1 b4:1 d5:1 e5:.5 g5:.5 b5:1 a5:2 g5:.5 e5:.5 d5:1 b4:.5 c5:.5 a4:1 g4:1 b4:.5 d5:.5 g5:1 r:1'
    B = 'e5:1.5 f#5:.5 g5:1 e5:1 d5:1.5 e5:.5 d5:1 b4:1 c5:1 e5:1 a5:1 g5:1 f#5:1 e5:1 d5:2 e5:1.5 f#5:.5 g5:1 b5:1 a5:1.5 g5:.5 e5:1 d5:1 c5:.5 d5:.5 e5:.5 c5:.5 b4:.5 c5:.5 d5:.5 b4:.5 a4:1 c5:1 g4:2'
    m = Mix(bar * 24)
    for j, (mel, ch, st) in enumerate([(A, 'G G C D7 G Em D7 G', 0), (B, 'Em G Am D7 Em D C D7', 1), (A, 'G G Am D7 G Em D7 G', 2)]):
        t0 = j * 8 * bar
        play(m, t0, mel, q, [[('marimba', 0, .5, -.1)], [('clarinet', 0, .33, -.1)], [('marimba', 0, .4, -.1), ('flute', 0, .2, .15)]][st])
        for i, c in enumerate(ch.split()):
            b = t0 + i * bar; tri = CH[c].split()
            for k in (0, 2): m.add(b + k * q, 'acoustic_bass', RT[c][k // 2], q * 1.5, .42)
            for k, x in enumerate([0, 1, 2, 1, 0, 1, 2, 1]):
                if k % 4: m.add(b + k * q / 2, 'acoustic_guitar_nylon', up(tri[x]), q, .2, .3)
    m.out('music_stroll')


def lullaby():
    q = 60 / 72; bar = 4 * q       # Abendlied: Spieluhr und Gitarre
    mel = 'e5:2 g5:1 e5:1 c5:3 d5:1 a4:2 c5:2 b4:3 g4:1 e5:2 g5:1 c6:1 b5:2 g5:2 a5:1 g5:1 f5:1 e5:1 d5:4'
    m = Mix(bar * 9); play(m, 0, mel + ' c5:4', q, [('music_box', 0, .4, .1)])
    for i, c in enumerate('C Am F G C Em F G C'.split()):
        tri = CH[c].split()
        for k in range(8 if i < 8 else 1): m.add(i * bar + k * q / 2, 'acoustic_guitar_nylon', up(tri[[0, 1, 2, 1][k % 4]], 0 if k % 4 == 0 else 12), q * 1.4, .22, -.2)
    m.out('music_night', .75, .35, 5500)


PARADE_A = 'c5:1 c5:.5 d5:.5 e5:1 g5:1 a5:1 g5:.5 e5:.5 g5:2 f5:1 f5:.5 e5:.5 d5:1 a4:1 b4:1 d5:.5 b4:.5 g4:2 c5:1 c5:.5 d5:.5 e5:1 g5:1 a5:.5 b5:.5 c6:1 a5:1 f5:1 e5:1 g5:1 d5:1 b4:1 c5:2 r:2'
PARADE_B = 'e5:.5 f5:.5 g5:1 e5:1 c5:1 d5:.5 e5:.5 f5:1 d5:1 b4:1 c5:1 e5:.5 g5:.5 c6:1 g5:1 a5:1 f5:1 d5:2 e5:1 g5:1 c6:1 g5:1 f5:1 a5:1 d5:1 f5:1 b4:1 d5:1 g5:1 f5:1 c5:2 r:2'
SHOW_A = 'g4:1 b4:1 d5:1 b4:1 c5:1 e5:1 d5:2 g4:1 b4:1 d5:1 g5:1 f#5:1 e5:1 d5:2 e5:1 e5:.5 e5:.5 g5:1 e5:1 d5:1 d5:.5 d5:.5 b4:1 g4:1 a4:1 c5:1 b4:1 a4:1 g4:2 r:2'
SHOW_B = 'd5:1 d5:1 e5:1 d5:1 b4:1 g4:1 a4:2 c5:1 c5:1 d5:1 c5:1 a4:1 f#4:1 g4:2 e5:1 e5:.5 e5:.5 g5:1 e5:1 d5:1 d5:.5 d5:.5 b4:1 g4:1 a4:1 c5:1 b4:1 a4:1 g4:2 r:2'


def parade():
    q = 60 / 104; bar = 4 * q      # Umzug: Trompete, Piccolo, Tuba, große Trommel
    m = Mix(bar * 24)
    for j, (mel, ch, st) in enumerate([(PARADE_A, 'C C Dm G7 C F G7 C', 0), (PARADE_B, 'C G7 C F C Dm G7 C', 1), (PARADE_A, 'C C Dm G7 C F G7 C', 2)]):
        t0 = j * 8 * bar
        play(m, t0, mel, q, [[('trumpet', 0, .36, -.1)], [('piccolo', 0, .26, .15), ('glockenspiel', 12, .08, .3)], [('trumpet', 0, .32, -.1), ('piccolo', 12, .14, .2)]][st], .8)
        for i, c in enumerate(ch.split()):
            b = t0 + i * bar
            for k in (0, 2):
                m.add(b + k * q, 'tuba', RT[c][k // 2], q * .85, .42); m.add(b + k * q, 'taiko_drum', 'c3', q, .3)
            for k in (1, 3):
                for x in CH[c].split(): m.add(b + k * q, 'accordion', up(x), q * .4, .07, .2)
                m.add(b + k * q, 'woodblock', 'g4', .2, .1, .3)
    m.out('music_parade')


def show():
    q = 60 / 108; bar = 4 * q      # Bühnenlied, auch fürs Rhythmusspiel; die Noten landen in song_chart.gd
    m = Mix(bar * 16)
    for j, (mel, ch) in enumerate([(SHOW_A, 'G C G D7 C G D7 G'), (SHOW_B, 'G D7 C G C G D7 G')]):
        t0 = j * 8 * bar
        play(m, t0, mel, q, [('marimba', 0, .5, -.05), ('clarinet', 0, .2 if j else .0001, .15)])
        for i, c in enumerate(ch.split()):
            b = t0 + i * bar; tri = CH[c].split()
            for k in (0, 2): m.add(b + k * q, 'acoustic_bass', RT[c][k // 2], q, .42); m.add(b + k * q, 'taiko_drum', 'g3', q, .12)
            for k in (1, 3):
                for x in tri: m.add(b + k * q, 'pizzicato_strings', up(x), q * .6, .12, .2)
                m.add(b + k * q, 'woodblock', 'c5', .2, .12, .3)
    m.out('music_show')
    notes, t = [], 0.0
    for w in (SHOW_A + ' ' + SHOW_B).split():
        n, d = w.split(':')
        if n != 'r': notes.append((round(t * q, 3), midi(n)))
        t += float(d)
    lane = lambda k: 0 if k <= 69 else 1 if k <= 72 else 2 if k <= 74 else 3
    open(os.path.join(OUT, '..', '..', 'scripts', 'ui', 'song_chart.gd'), 'w').write('class_name SongChart\n## Von tools/sounds.py erzeugt: [Zeit in Sekunden, Spur 0 bis 3] zu music_show.ogg\n\nconst LENGTH := %.2f\nconst NOTES := [%s]\n' % (t * q, ', '.join('[%s, %d]' % (a, lane(b)) for a, b in notes)))


def little():
    """Kurze Belohnungstöne: ein paar warme Noten auf echten Instrumenten."""
    def seq(name, notes, st, ins, v=.5, g=.4, d=.5):
        m = Mix(len(notes) * st + .6)
        for i, n in enumerate(notes):
            for x in n.split('+'): m.add(i * st, ins, x, d, v)
        m.out(name, g, .15, 6000, 2)
    seq('star_0', ['g5', 'c6'], .11, 'marimba', g=.32); seq('star_1', ['e5', 'g5'], .11, 'marimba', g=.32); seq('star_2', ['a5', 'c6'], .11, 'marimba', g=.32)
    seq('fixed_0', ['c5', 'g5'], .13, 'vibraphone', g=.28); seq('fixed_1', ['d5', 'g5'], .13, 'vibraphone', g=.28)
    seq('fanfare_0', ['c5+e4', 'e5+g4', 'g5+c5', 'c6+e5+g4'], .16, 'pizzicato_strings', g=.4, d=.7)
    seq('fanfare_1', ['g4+d5', 'b4+g5', 'd5+b5', 'g5+d5+b4'], .16, 'marimba', g=.38, d=.7)


def extras():
    # Übel: Husten eines Erwachsenen, höher gespielt, dazu ein kurzer Platscher
    for i, (k, a, b, p, w) in enumerate([('5-209719-A', 0, .5, 1.35, .35), ('4-155650-A', 1.45, 2.0, 1.3, .32), ('3-142604-A', 1.55, 2.0, 1.2, .3), ('5-204604-A', 0, .8, 1.3, .45), ('2-123896-A', 0, 1.1, 1.3, .8)]):
        save(f'sick_{i}', mix((0, cut(pitch(load(k, a, b), p), lo=200, hi=4500, rms=.07)), (w, cut(load(459, 0, .6), lo=150, hi=2200, fi=.03, fo=.3, rms=.045))))
    # Besen: weiche Striche
    for i, a in enumerate([.4, 1.3, 2.2]):
        save(f'sweep_{i}', cut(load('5-218196-A', a, a + .55), lo=700, hi=5000, fi=.1, fo=.25, rms=.05))
    # Buh: Windheulen, sanft gefiltert – danach lachen die Kinder
    save('boo_0', cut(pitch(load(188, 7, 11), 1.3), lo=250, hi=1300, fi=.7, fo=1.4, rms=.09)); save('boo_1', cut(pitch(load(188, 14.5, 18), 1.45), lo=250, hi=1400, fi=.6, fo=1.2, rms=.09))
    save('hello_0', cut(load(360, .2, 3.0), lo=150, hi=4000, fo=1.4, rms=.05))


def credits():
    L = ['# Woher die Töne kommen', '', 'Erzeugt von `tools/sounds.py`. Alle Aufnahmen sind gemeinfrei (CC0), geschnitten, gefiltert und zum Teil in der Tonhöhe verändert.', '',
         'Die Musik (`music_*`) und die kurzen Belohnungstöne (`star`, `fixed`, `fanfare`) sind eigene Melodien, gespielt mit Instrumenten aus **FluidR3 GM** (Frank Wen), aufbereitet von [midi-js-soundfonts](https://github.com/gleitz/midi-js-soundfonts), Lizenz [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/us/).', '',
         '| Aufnahme | Von | Quelle |', '|---|---|---|']
    L += [f'| {t} | {a} | {u} |' for t, a, u in sorted(set(used.values()), key=lambda r: (r[1].lower(), r[0]))]
    open(f'{OUT}/QUELLEN.md', 'w').write('\n'.join(L) + '\n')


def main():
    os.makedirs(OUT, exist_ok=True)
    want = lambda n: not ONLY or n in ONLY
    for name, vs in S.items():
        if want(name):
            for i, (k, a, b, p) in enumerate(vs): save(f'{name}_{i}', cut(pitch(load(k, a, b), p), **FMT.get(name, {})))
    for f in (nature, waltz, stroll, lullaby, parade, show, little, extras):
        if want(f.__name__): f()
    if not ONLY: credits()


if __name__ == '__main__':
    main()

#!/usr/bin/env python3
"""Klang des Weihnachtswunderlands: Schlittenglöckchen, große Glocke, Spieluhr, „Ho ho ho“ und eine Winterstimmung mit fernen Glöckchen.
Glöckchen: gemeinfreie Aufnahmen (CC0) von freesound.org, siehe assets/audio/QUELLEN.md. „Ho ho ho“ spricht Theos Sprachmodell, fünf Halbtöne tiefer (librosa pitch_shift) und langsamer.
    python3 tools/sounds_xmas.py <Ordner mit 127551.wav … und hoho_*.wav>"""
import glob, os, sys
import numpy as np
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'sounds_dino.py')).read().split('cow = [')[0]      # Werkzeug: load, lp, bp, speed, save, room
exec(src); Q = sys.argv[1]
def takes(n): return [load(p) for p in sorted(glob.glob(f'{OUT}/{n}_?.ogg'))]
def norm(x): return x / max(1e-6, np.abs(x).max())
def trim(x, lim=.03):
    on = np.nonzero(np.abs(x) > lim * np.abs(x).max())[0]; return x[max(0, on[0] - 400):on[-1] + int(.15 * SR)]
def soft(x, f=9500): return bp(x, 300, f)                        # nichts Schrilles
J = {k: soft(trim(norm(load(f'{Q}/{k}.wav')))) for k in ('127551', '127552', '127553', '127554', '235465', '261006') if os.path.exists(f'{Q}/{k}.wav')}
cuts = [('127551', 0, 1.9, .92), ('127552', 0, 2.2, .90), ('127553', 0, 2.3, .94), ('235465', 0, 2.0, .88), ('261006', 0, 2.2, .92), ('127553', 3.0, 2.2, .86)]
for i, (k, a, d, v) in enumerate(cuts):
    x = J[k][int(a * SR):int((a + d) * SR)]; x = speed(x, v); f = int(.5 * SR); x[-f:] *= np.linspace(1, 0, f) ** 1.4; save(f'jingles_{i}', room(x, .5, .10, np.random.default_rng(i)), .060)
def ring(f, d, parts, g):                                       # eine Glocke aus ihren Teiltönen
    t = np.arange(int(d * SR)) / SR; x = np.zeros(len(t))
    for r, a, q in parts: x += a * np.sin(2 * np.pi * f * r * (1 + g.uniform(-.0015, .0015)) * t + g.uniform(0, 6)) * np.exp(-t * q)
    return x * np.minimum(1, t / .004)
BIG = [(.5, .55, .9), (1, 1, 1.2), (1.19, .50, 1.6), (1.5, .32, 2.0), (2, .55, 2.2), (2.52, .18, 3.4), (3.01, .14, 4.4), (4.1, .06, 6.5)]
for i, f in enumerate((311, 349, 392, 330)):
    g = np.random.default_rng(10 + i); x = ring(f, 3.4, BIG, g); x[:len(x)] += .05 * bp(g.normal(size=len(x)), 1500, 5000) * np.exp(-np.arange(len(x)) / SR * 40); save(f'bigbell_{i}', room(lp(x, 5200), 1.2, .16, g), .070)
BOX = [(1, 1, 3.2), (2.0, .22, 5), (3.98, .16, 9), (6.2, .05, 16)]
M = lambda n: 440 * 2 ** ((n - 69) / 12)
TUNES = [[(0, 84), (.4, 88), (.8, 91), (1.2, 89), (1.4, 88), (1.6, 86), (2.0, 88), (2.4, 84)], [(0, 79), (.3, 84), (.6, 86), (.9, 88), (1.5, 91), (1.8, 88), (2.1, 86), (2.4, 84)],
         [(0, 91), (.3, 89), (.6, 88), (.9, 84), (1.2, 86), (1.5, 88), (1.8, 86), (2.1, 79), (2.4, 84)], [(0, 88), (.2, 91), (.4, 96), (.9, 95), (1.2, 91), (1.5, 88), (1.8, 89), (2.1, 91), (2.4, 84)]]
for i, T in enumerate(TUNES):                                   # Spieluhr: kurze eigene Melodien
    g = np.random.default_rng(20 + i); x = np.zeros(int(4.2 * SR))
    for a, n in T:
        for q, v in ((n, 1), (n - 12, .22)):
            y = ring(M(q), 1.5, BOX, g) * v * g.uniform(.8, 1); s = int((a * 1.05 + g.uniform(0, .012)) * SR); x[s:s + len(y)] += y[:len(x) - s]
    save(f'musicbox_{i}', room(x, .7, .16, g), .055)
for i, p in enumerate(sorted(glob.glob(f'{Q}/hoho_*.wav'))[:4]):
    x = trim(norm(load(p)), .02); save(f'hoho_{i}', room(lp(speed(x, .80), 5200), .5, .08, np.random.default_rng(30 + i)), .10)
wi = takes('wind'); wc = takes('windchime')
for i in range(4):                                              # Winterstimmung: leiser Wind, ferne Schlitten, eine Turmglocke, Windspiel
    g = np.random.default_rng(40 + i); n = int(SR * (10 + i)); w = wi[i % len(wi)]; w = np.tile(w, n // len(w) + 1)[:n]; x = lp(w, 900) / np.sqrt((w * w).mean()) * .010
    def put(y, at, v):
        a = int(at * SR); y = y[:max(0, n - a)]; x[a:a + len(y)] += y * v
    k = list(J)[i % len(J)]; far = lp(J[k][:int(3 * SR)], 4200); put(room(norm(far), 1.4, .6, g), 1.2 + .5 * i, .050); put(room(norm(lp(J[list(J)[(i + 2) % len(J)]][:int(2.5 * SR)], 3600)), 1.4, .6, g), 6.4, .035)
    put(room(norm(ring(262 + 30 * i, 3.4, BIG, g)), 1.6, .5, g), 4.0 + .3 * i, .030); put(room(norm(wc[i % len(wc)]), 1.0, .4, g), 8.0, .025)
    f = int(1.6 * SR); x[:f] *= np.linspace(0, 1, f) ** 1.5; x[-f:] *= np.linspace(1, 0, f) ** 1.5; save(f'jingle_{i}', x, .045, '60k')

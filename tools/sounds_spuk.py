#!/usr/bin/env python3
"""Klang des Halloweenlands: Eulen, schnurrende Katzen, freundliche Huhu-Rufe und eine Abendstimmung mit Grillen, knarrendem Holz und Windspiel.
Gebaut aus eigenen Tönen und den Aufnahmen im Spiel.   python3 tools/sounds_spuk.py"""
import glob, importlib.util, os, sys, io, contextlib
import numpy as np
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'sounds_dino.py')).read().split('cow = [')[0]      # Werkzeug: load, lp, bp, speed, save, room
exec(src)
def takes(n): return [load(p) for p in sorted(glob.glob(f'{OUT}/{n}_?.ogg'))]
def norm(x): return x / max(1e-6, np.abs(x).max())
def hoot(f, d, g):                           # ein runder Eulenton mit etwas Atem
    n = int(d * SR); t = np.arange(n) / SR; e = np.minimum(1, t / .05) * np.minimum(1, (d - t) / .10) ** 1.3
    fr = f * (1 + .035 * np.sin(np.pi * t / d) + .004 * np.sin(2 * np.pi * 6 * t)); ph = 2 * np.pi * np.cumsum(fr) / SR
    return (np.sin(ph) + .16 * np.sin(2 * ph) + .05 * np.sin(3 * ph) + .05 * bp(g.normal(size=n), f * .9, f * 2.4) / .05 * .2) * e
def owl(kind, f, g):
    seq = [[(0, .20), (.34, .16), (.56, .62)], [(0, .55)], [(0, .18), (.28, .18), (.62, .18), (.86, .70)]][kind]
    x = np.zeros(int((seq[-1][0] + seq[-1][1] + .1) * SR))
    for a, d in seq: y = hoot(f * g.uniform(.985, 1.015), d, g); i = int(a * SR); x[i:i + len(y)] += y
    return room(x, 1.1, .22, g)
for i in range(3): g = np.random.default_rng(i); save(f'owl_{i}', owl(i, [392, 350, 420][i], g), .075)
for i in range(3):                           # Schnurren: Ein- und Ausatmen, 25 Schläge je Sekunde
    g = np.random.default_rng(10 + i); n = int(2.6 * SR); t = np.arange(n) / SR; ph = np.cumsum(24 + 2 * i + 2.5 * np.sin(2 * np.pi * .75 * t)) / SR
    pulse = np.maximum(0, np.cos(2 * np.pi * ph)) ** 3; x = bp(g.normal(size=n), 60, 420) * pulse + .25 * bp(g.normal(size=n), 420, 1500) * pulse
    save(f'purr_{i}', x * (.55 + .45 * np.sin(2 * np.pi * .75 * t - .6)), .085)
wo = takes('woo')
for i in range(4):                           # Huhu: Kinderrufe, etwas tiefer, mit Hall – klingt nach Verstecken, nicht nach Gruseln
    g = np.random.default_rng(20 + i); x = speed(norm(wo[i % len(wo)]), [.88, .94, .84, 1.0][i])[:int(1.7 * SR)]; save(f'huhu_{i}', room(lp(x, 3600), 1.0, .30, g), .10)
cr = takes('crickets'); ck = takes('creak'); wc = takes('windchime')
for i in range(4):                           # Abendstimmung
    g = np.random.default_rng(40 + i); n = int(SR * (10 + i)); t = np.arange(n) / SR; c = cr[i % len(cr)]; c = np.tile(c, n // len(c) + 1)[:n]
    x = c / np.sqrt((c * c).mean()) * .020 + bp(g.normal(size=n), 120, 700) / .1 * .0022 * (.5 + .5 * np.sin(t * .6 + i))
    def put(y, at, v):
        a = int(at * SR); y = y[:max(0, n - a)]; x[a:a + len(y)] += y * v
    put(norm(owl(i % 3, 330 + 30 * i, g)), 1.6 + .6 * i, .10); put(norm(owl((i + 1) % 3, 430, g)), 6.6, .05)
    put(room(lp(norm(ck[i % len(ck)]), 1800), .8, .4, g), 4.4 + .3 * i, .045); put(room(norm(wc[i % len(wc)]), 1.0, .4, g), 3.0 + i, .035)
    f = int(1.6 * SR); x[:f] *= np.linspace(0, 1, f) ** 1.5; x[-f:] *= np.linspace(1, 0, f) ** 1.5; save(f'haunt_{i}', x, .050, '60k')

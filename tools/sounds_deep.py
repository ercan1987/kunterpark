#!/usr/bin/env python3
"""Klang der Unterwasserwelt: dumpfes Rauschen, Blasenketten und ferne Walrufe, zusammengesetzt aus eigenen Tönen und den Aufnahmen im Spiel.
    python3 tools/sounds_deep.py"""
import numpy as np, subprocess, os, glob
from scipy.signal import butter, sosfiltfilt, fftconvolve
SR = 44100; OUT = os.path.join(os.path.dirname(__file__), '..', 'assets/audio')
def load(p):
    r = subprocess.run(['ffmpeg', '-v', 'error', '-i', p, '-ac', '1', '-ar', str(SR), '-f', 'f32le', '-'], capture_output=True).stdout
    return np.frombuffer(r, np.float32).astype(float)
def lp(x, f): return sosfiltfilt(butter(3, f, 'low', fs=SR, output='sos'), x)
def bp(x, a, b): return sosfiltfilt(butter(2, [a, b], 'band', fs=SR, output='sos'), x)
bub = [load(p) for p in sorted(glob.glob(OUT + '/bubble_?.ogg'))]; whale = [load(p) for p in sorted(glob.glob(OUT + '/whalecall_?.ogg'))]
for take in range(4):
    g = np.random.default_rng(40 + take); n = int(SR * (9.5 + take)); t = np.arange(n) / SR
    x = bp(g.normal(size=n), 60, 420) * (.6 + .4 * np.sin(t * .9 + take)) * .5 + bp(g.normal(size=n), 300, 900) * (.5 + .5 * np.sin(t * .55 + 2 * take)) * .12
    x = x / np.sqrt((x * x).mean()) * .030
    def put(y, at, v):
        a = int(at * SR); y = y[:max(0, n - a)]; x[a:a + len(y)] += y * v
    for c in range(3 + take % 2):                        # Blasenketten, steigen auf und werden heller
        at = g.uniform(.6, n / SR - 2.6)
        for i in range(g.integers(5, 12)):
            f0 = g.uniform(260, 520) * (1 + i * .07); d = g.uniform(.05, .11); m = int(d * SR); q = np.arange(m) / SR
            y = np.sin(2 * np.pi * (f0 * q + f0 * 2.4 * q * q / d * .5)) * np.exp(-q / d * 3.2) * np.minimum(1, q / .004)
            put(y, at, g.uniform(.035, .10)); at += g.uniform(.05, .19)
    for i in range(2): y = bub[g.integers(len(bub))]; put(lp(y, 2600), g.uniform(.5, n / SR - 1.5), .22)
    if take in (1, 3):
        y = lp(whale[take // 2 % len(whale)], 1100); r = np.exp(-np.arange(int(2.2 * SR)) / SR * 2.4) * g.normal(size=int(2.2 * SR)); w = fftconvolve(y, r); w = w / np.abs(w).max(); put(w, 1.8, .14)
    f = int(1.8 * SR); x[:f] *= np.linspace(0, 1, f) ** 1.5; x[-f:] *= np.linspace(1, 0, f) ** 1.5
    x = np.tanh(x * 1.4) / 1.4; x *= .055 / np.sqrt((x * x).mean()); x = np.clip(x, -.95, .95)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-b:a', '60k', f'{OUT}/deep_{take}.ogg'], input=x.astype(np.float32).tobytes(), check=True)
    print(take, len(x) / SR, round(float(np.sqrt((x * x).mean())), 3), round(float(np.abs(x).max()), 2))

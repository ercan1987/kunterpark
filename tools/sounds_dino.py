#!/usr/bin/env python3
"""Klang des Dinolands: große und kleine Saurierstimmen, Stampfer und ein fernes Vulkangrollen, gebaut aus eigenen Tönen und den Tieraufnahmen im Spiel.
    python3 tools/sounds_dino.py"""
import numpy as np, subprocess, os, glob
from scipy.signal import butter, sosfiltfilt, fftconvolve
SR = 44100; OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets/audio')
def load(p):
    r = subprocess.run(['ffmpeg', '-v', 'error', '-i', p, '-ac', '1', '-ar', str(SR), '-f', 'f32le', '-'], capture_output=True).stdout
    return np.frombuffer(r, np.float32).astype(float)
def lp(x, f): return sosfiltfilt(butter(3, f, 'low', fs=SR, output='sos'), x)
def bp(x, a, b): return sosfiltfilt(butter(2, [a, b], 'band', fs=SR, output='sos'), x)
def speed(x, v): return np.interp(np.arange(0, len(x) - 1, v), np.arange(len(x)), x)
def save(name, x, rms, br='72k'):
    x = x - x.mean(); f = int(.012 * SR); x[:f] *= np.linspace(0, 1, f); g = min(len(x) // 3, int(.25 * SR)); x[-g:] *= np.linspace(1, 0, g) ** 1.5
    a = np.abs(x) > .02 * np.abs(x).max(); x = x * rms / np.sqrt((x[a] ** 2).mean()); x = np.tanh(x * 1.2) / 1.2
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-b:a', br, f'{OUT}/{name}.ogg'], input=np.clip(x, -.95, .95).astype(np.float32).tobytes(), check=True)
    print(name, round(len(x) / SR, 2), round(float(np.abs(x).max()), 2))
def room(x, s, v, g):
    r = np.exp(-np.arange(int(s * SR)) / SR * 4 / s) * g.normal(size=int(s * SR)); w = lp(fftconvolve(x, r), 2400)
    y = np.concatenate([x, np.zeros(len(r) - 1)]); return y / np.abs(y).max() + v * w / np.abs(w).max()
cow = [load(p) for p in sorted(glob.glob(OUT + '/cow_?.ogg'))]; pig = [load(p) for p in sorted(glob.glob(OUT + '/pig_?.ogg'))]; sheep = [load(p) for p in sorted(glob.glob(OUT + '/sheep_?.ogg'))]
def trill(x, f, d, g):                       # rollendes R: schnelles, leicht unregelmäßiges Flattern
    t = np.arange(len(x)) / SR; ph = 2 * np.pi * np.cumsum(f * (1 + .12 * np.sin(2 * np.pi * 1.7 * t + g.uniform(0, 6)))) / SR; return x * (1 - d + d * (.5 + .5 * np.sin(ph)) ** .8)
for i in range(4):                           # groß: tiefe Kuhstimme, darunter ein rauer Unterton
    g = np.random.default_rng(i); a = speed(cow[i % len(cow)], [.50, .56, .46, .60][i]); b = speed(cow[(i + 1) % len(cow)], [.36, .40, .34, .42][i]); n = min(len(a), len(b), int(2.4 * SR)); x = a[:n] / np.abs(a).max() + .6 * b[:n] / np.abs(b).max()
    x = trill(x, 27 + 2 * i, .55, g); e = lp(np.abs(x), 14); x = x + .35 * bp(g.normal(size=n), 140, 900) * e / e.max(); save(f'roar_{i}', room(lp(x, 2600), .9, .22, g), .16)
src = [(sheep, .86), (pig, .80), (sheep, 1.05), (cow, 1.7), (sheep, .74)]
for i, (s, v) in enumerate(src):             # klein: Rawr der Saurierkinder
    g = np.random.default_rng(10 + i); a = speed(s[i % len(s)], v); a = a[:int(1.1 * SR)]; x = trill(lp(a, 4200), 34 + 3 * i, .5, g); save(f'rawr_{i}', room(x, .35, .10, g), .13)
for i in range(4):                           # Stampfer: weicher Bumms mit etwas Kies
    g = np.random.default_rng(20 + i); n = int(.55 * SR); t = np.arange(n) / SR; f = 46 + 6 * i
    x = np.sin(2 * np.pi * (f * t + 34 * (1 - np.exp(-t * 26)) / 26)) * np.exp(-t * 9) + .20 * bp(g.normal(size=n), 700, 3200) * np.exp(-t * 20) * np.minimum(1, t / .006) + .3 * bp(g.normal(size=n), 90, 320) * np.exp(-t * 13); save(f'stomp_{i}', x, .15)
bub = [load(p) for p in sorted(glob.glob(OUT + '/bubble_?.ogg'))]
for i in range(4):                           # Vulkan: fernes Grollen, dicke Blasen, ab und zu ruft weit weg jemand
    g = np.random.default_rng(30 + i); n = int(SR * (9 + i)); t = np.arange(n) / SR; sw = np.clip(.45 + .55 * lp(g.normal(size=n), .6) / .004, .1, 1.3) if False else .55 + .45 * np.sin(t * .7 + i) * np.sin(t * .31 + 2 * i)
    x = bp(g.normal(size=n), 38, 170) * sw; x = x / np.sqrt((x * x).mean()) * .05 + bp(g.normal(size=n), 200, 900) * .006 * (.5 + .5 * np.sin(t * .9))
    def put(y, at, v):
        a = int(at * SR); y = y[:max(0, n - a)]; x[a:a + len(y)] += y * v
    for q in range(5 + i): y = speed(bub[g.integers(len(bub))], g.uniform(.38, .55)); put(lp(y, 900) / max(1e-6, np.abs(y).max()), g.uniform(.6, n / SR - 2), g.uniform(.05, .11))
    if i in (1, 3): y = speed(cow[i % len(cow)], .42); w = room(lp(y, 700), 1.6, .8, g); put(w / np.abs(w).max(), 2.6, .06)
    f = int(1.8 * SR); x[:f] *= np.linspace(0, 1, f) ** 1.5; x[-f:] *= np.linspace(1, 0, f) ** 1.5; save(f'volcano_{i}', x, .050, '60k')

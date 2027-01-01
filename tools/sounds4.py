#!/usr/bin/env python3
"""Vierte Lieferung: Fahrgeräusche. Nahtlose Flächen, die nur klingen, solange sich eine Bahn bewegt (Sfx.drive). Echte Aufnahmen aus FSD50K, nur CC0.

    python3 tools/sounds4.py <Ordner mit den Quellen wie bei sounds3.py>
"""
import sys, os, json, subprocess
import numpy as np
from scipy.signal import butter, sosfiltfilt, resample_poly
SR = 44100; F = sys.argv[1] + '/fsd'; CC0 = json.load(open(F + '/cc0.json')); OUT = os.path.dirname(os.path.abspath(__file__)) + '/../assets/audio'; used = {}


def load(k, a, b, p=1.):
    k = str(k); f = f'{F}/clips/{k}.wav'
    if not os.path.exists(f): subprocess.run(['curl', '-sfL', '-m', '120', '-o', f, f"https://huggingface.co/datasets/Fhrozen/FSD50k/resolve/main/clips/{CC0[k]['s']}/{k}.wav"], check=True)
    used[k] = CC0[k]
    x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', f, '-ac', '1', '-ar', str(SR), '-f', 'f32le', '-'], capture_output=True, check=True).stdout, np.float32).astype(float)[int(a * SR):int(b * SR)]
    return x if p == 1. else np.interp(np.arange(0, len(x) - 1, p), np.arange(len(x)), x)


def band(x, lo, hi): return sosfiltfilt(butter(2, [lo, hi], 'band', fs=SR, output='sos'), x)


def even(x, much=.8):
    """Gleicht langsame Lautstärkeschwankungen aus: Die Bewegung der Bahn soll man hören, nicht die der Aufnahme."""
    w = int(.5 * SR); e = np.sqrt(np.convolve(x * x, np.hanning(w) / np.hanning(w).sum(), 'same')) + 1e-6
    return x * (np.median(e) / e) ** much


def loop(x, n, f=1.2):
    """Ende weich in den Anfang geblendet."""
    a, b = int(n * SR), int(f * SR); b = min(b, len(x) - a); assert b > SR * .3, (len(x) / SR, n)
    y = x[:a].copy(); r = np.sin(np.linspace(0, np.pi / 2, b)); y[:b] = y[:b] * r + x[a:a + b] * r[::-1]
    return y


def save(name, x, rms=.11):
    x = x * rms / np.sqrt(np.mean(x * x)); x = np.tanh(x * 1.1) / 1.1
    subprocess.run(['ffmpeg', '-y', '-v', 'error', '-f', 'f32le', '-ar', str(SR), '-ac', '1', '-i', '-', '-ar', '32000', '-c:a', 'libvorbis', '-q:a', '1', f'{OUT}/run_{name}.ogg'], input=x.astype('<f4').tobytes(), check=True)
    f = np.fft.rfftfreq(len(x), 1 / SR); s = np.abs(np.fft.rfft(x)) ** 2; c = np.cumsum(s) / s.sum(); print(f'{name:8s} {len(x)/SR:.1f} s  Mitte {f[np.searchsorted(c, .5)]:.0f} Hz  95% {f[np.searchsorted(c, .95)]:.0f} Hz')


n1 = lambda x: x / np.sqrt(np.mean(x * x))
# Elektromotor mit Getriebe: gleichmäßiges Surren, auch auf kleinen Lautsprechern hörbar
a = even(band(load(219488, 1, 11.5), 130, 2400)); b = even(band(load(219489, 5, 15.5), 90, 900)); save('motor', loop(n1(a) + .6 * n1(b), 9))
# Holzräder und Bohlen: eine Karre rumpelt vorbei
save('wood', loop(even(band(load(113524, 2, 12.5), 110, 3200), .9), 9))
# Stahlschiene aus der Nähe, aus dem Inneren einer U-Bahn
save('rail', loop(even(band(load(382005, 1.5, 12.0), 120, 3000)), 9))
# Wasser in der Rinne
a = even(band(load(164039, .2, 9.6), 250, 6500)); b = band(load(348818, 5, 14.4), 200, 4500); m = min(len(a), len(b)); save('water', loop(n1(a[:m]) + .5 * n1(b[:m]), 8), .09)
# Fahrtwind
save('air', loop(even(band(load(162415, 0, 7.8), 160, 2600)), 6.5), .1)
# Kettenzug am Lifthügel: eine echte Achterbahn
save('chain', loop(even(band(load(171510, 3.4, 13.8, .92), 180, 4200), .5), 9), .08)
# Blubbern im Kessel
a = even(band(load(332658, .6, 12.5), 150, 3000), .5); save('bubble', loop(a, 9), .08)
# Hydraulik: Pumpe unter Last
save('hydro', loop(even(band(load(340686, 1.2, 12), 120, 2200)), 9))
print('\n'.join(f"| `run_…` | {v['t']} | {v['u']} | https://freesound.org/s/{k}/ |" for k, v in used.items()))

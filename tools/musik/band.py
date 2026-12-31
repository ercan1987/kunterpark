#!/usr/bin/env python3
"""Die Parkkapelle: spielt die Stücke aus den Notenheften (tools/musik/<land>.txt) mit den gesampelten Instrumenten von FluidR3 GM.

    python3 tools/musik/band.py <Ordner mit gl/FluidR3_GM> <Zielordner> <land> [nummer …]   (--pruefen: nur Takte und Klänge prüfen)

Notenheft: Je Stück ein Block.
    = Titel | Tonhöhe in Halbtönen | Achtel je Takt | Tempo (Viertel je Minute, bei 6/8 punktierte Viertel) | Stil
    A: Melodie in ABC-Schrift, Grundlänge Achtel, Takte mit |        (C = c1, c = c2, c' = c3, C, = kleines c, ^ _ = Vorzeichen, z = Pause)
    a: Akkorde je Takt, mehrere im Takt durch Leerzeichen
    B: / b:  zweiter Teil,  C: / c: dritter Teil (freiwillig)
    solo: Instrumente der Melodie, je Strophe; + heißt zusammen
    mit: Stimme=Instrument …   tauscht Instrumente des Stils
"""
import sys, os, re, base64, subprocess, json, glob
import numpy as np
from scipy.signal import butter, sosfiltfilt, fftconvolve, resample_poly
SR = 32000
HERE = os.path.dirname(os.path.abspath(__file__))
FLAT = ['C', 'Db', 'D', 'Eb', 'E', 'F', 'Gb', 'G', 'Ab', 'A', 'Bb', 'B']
STEP = {'c': 0, 'd': 2, 'e': 4, 'f': 5, 'g': 7, 'a': 9, 'b': 11}
SHORT = {'geige': 'violin', 'streicher': 'string_ensemble_1', 'zupf': 'pizzicato_strings', 'zitter': 'tremolo_strings', 'gitarre': 'acoustic_guitar_nylon', 'stahl': 'acoustic_guitar_steel', 'klavier': 'acoustic_grand_piano', 'saloon': 'honkytonk_piano', 'harfe': 'orchestral_harp',
         'horn': 'french_horn', 'trompete': 'trumpet', 'posaune': 'trombone', 'fagott': 'bassoon', 'klarinette': 'clarinet', 'floete': 'flute', 'pan': 'pan_flute', 'spieluhr': 'music_box', 'glocke': 'glockenspiel', 'roehren': 'tubular_bells', 'chor': 'choir_aahs', 'stimme': 'voice_oohs',
         'bass': 'acoustic_bass', 'kbass': 'contrabass', 'akkordeon': 'accordion', 'pfeifen': 'whistle', 'steel': 'steel_drums', 'mund': 'harmonica', 'blaeser': 'brass_section', 'gedaempft': 'muted_trumpet', 'sax': 'alto_sax', 'barisax': 'baritone_sax', 'tango': 'tango_accordion',
         'cembalo': 'harpsichord', 'warm': 'pad_2_warm', 'himmel': 'pad_4_choir', 'kristall': 'fx_3_crystal', 'hack': 'dulcimer', 'orgel': 'reed_organ', 'epiano': 'electric_piano_1', 'ebass': 'fretless_bass', 'vibra': 'vibraphone', 'flasche': 'blown_bottle', 'fiedel': 'fiddle', 'cello': 'cello', 'englisch': 'english_horn', 'jazz': 'electric_guitar_jazz'}
HOLD = {'violin', 'string_ensemble_1', 'tremolo_strings', 'french_horn', 'trumpet', 'trombone', 'bassoon', 'clarinet', 'flute', 'pan_flute', 'choir_aahs', 'voice_oohs', 'contrabass', 'accordion', 'whistle', 'harmonica', 'brass_section', 'muted_trumpet', 'alto_sax', 'baritone_sax', 'tango_accordion', 'pad_2_warm', 'pad_4_choir', 'reed_organ', 'blown_bottle', 'fiddle', 'cello', 'english_horn', 'oboe', 'ocarina', 'recorder', 'shakuhachi', 'piccolo', 'tuba', 'church_organ', 'shanai', 'bagpipe', 'viola', 'soprano_sax'}
SOFT = {'violin': .75, 'trumpet': .8, 'piccolo': .6, 'shanai': .55, 'steel_drums': .85, 'glockenspiel': .6, 'fiddle': .75, 'whistle': .7, 'harmonica': .7, 'oboe': .8, 'recorder': .75, 'xylophone': .8, 'bagpipe': .4, 'celesta': .85, 'brass_section': .8}
RANGE = {'flute': (60, 96), 'piccolo': (74, 105), 'clarinet': (50, 90), 'oboe': (58, 88), 'english_horn': (52, 80), 'bassoon': (36, 70), 'french_horn': (41, 77), 'trumpet': (55, 84), 'trombone': (40, 72), 'tuba': (28, 56), 'cello': (36, 76), 'violin': (55, 98), 'music_box': (60, 100), 'glockenspiel': (72, 106), 'celesta': (60, 103), 'recorder': (72, 98), 'pan_flute': (60, 93), 'ocarina': (60, 90), 'whistle': (72, 98)}

# --- Klang ---------------------------------------------------------------------------------------------------------------
_inst, _smp = {}, {}
GL = ''


def sample(ins, m):
    if (ins, m) in _smp: return _smp[ins, m]
    if ins not in _inst: _inst[ins] = dict(re.findall(r'"([A-G]b?\d)": ?"data:audio/mp3;base64,([^"]+)"', open(f'{GL}/{ins}-mp3.js').read()))
    mm = m
    while f'{FLAT[mm % 12]}{mm // 12 - 1}' not in _inst[ins]: mm += 12 if mm < 60 else -12
    x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', '-', '-ac', '1', '-ar', str(SR), '-f', 'f32le', '-'], input=base64.b64decode(_inst[ins][f'{FLAT[mm % 12]}{mm // 12 - 1}']), capture_output=True).stdout, np.float32).astype(float)
    if len(x) < 100: x = np.zeros(1000)
    i = int(np.argmax(np.abs(x) > .02 * np.abs(x).max())); x = x[max(0, i - 40):]
    w = x[:int(.5 * SR)]; r = np.sqrt(np.mean(w * w)); p = np.abs(x[:SR]).max()
    x = x / max(1e-6, .5 * p + 1.6 * r)      # Lautheit statt Spitze
    _smp[ins, m] = x; return x


def note(ins, m, d, v):
    x = sample(ins, m); n = int((d + .25) * SR)
    if ins in HOLD:
        y = x[:int(2.0 * SR)]
        e = np.sqrt(np.convolve(y * y, np.ones(1600) / 1600, 'same')); full = len(np.nonzero(e > .35 * e.max())[0]) and np.nonzero(e > .35 * e.max())[0][-1]
        full = max(int(.6 * SR), min(full, len(x) - 1)); a = int(full * .45); L = full - a
        out = x[:full].copy(); f = L // 3
        while len(out) < n and L > 2000:          # der Ton steht länger, als er aufgenommen ist
            seg = x[a:full]; r = np.sqrt(np.linspace(0, 1, f)); out[-f:] = out[-f:] * r[::-1] + seg[:f] * r; out = np.concatenate([out, seg[f:]])
        x = out[:n].copy(); rel = min(len(x), int(.18 * SR))
    else:
        x = x[:int((d + .9) * SR)].copy(); rel = min(len(x), int(.6 * SR))
    if rel > 1: x[-rel:] *= np.linspace(1, 0, rel) ** 1.6
    return x * v * SOFT.get(ins, 1.)


_rng = np.random.default_rng(4)


def _noise(d, lo, hi, dec, att=.001):
    n = int(d * SR); t = np.arange(n) / SR; x = _rng.normal(size=n); x = sosfiltfilt(butter(2, [lo, min(hi, SR * .48)], 'band', fs=SR, output='sos'), x); return x * np.exp(-t / dec) * np.minimum(1, t / att) * .5 / max(1e-6, np.sqrt(np.mean(x * x)) * 2)


def _tom(f, d, drop=.5, dec=.12):
    t = np.arange(int(d * SR)) / SR; ph = 2 * np.pi * np.cumsum(f * (1 + drop * np.exp(-t / .03))) / SR; return np.sin(ph) * np.exp(-t / dec)


def drums():
    D = {}
    D['k'] = [_tom(58, .4, .9, .12) * .9 + np.pad(_noise(.02, 800, 3000, .004) * .12, (0, int(.4 * SR) - int(.02 * SR)))]                                  # Trommel tief
    D['s'] = [np.pad(_noise(.22, 900 + 90 * i, 7000, .06) * .5, (0, 0)) + _tom(190, .22, .2, .05) * .25 for i in range(3)]                             # Besen auf der kleinen Trommel
    D['h'] = [_noise(.07, 6500 + 300 * i, 14000, .016) * .3 for i in range(4)]                                                                      # Becken, kurz
    D['r'] = [_noise(.09, 4500 + 400 * i, 12000, .028, .018) * .28 for i in range(4)]                                                               # Rassel
    D['j'] = [sum(np.sin(2 * np.pi * f * np.arange(int(.3 * SR)) / SR + p) for f, p in zip((5150 + 37 * i, 6320, 7480 + 29 * i, 9130), (0, 1, 2, 3))) * np.exp(-np.arange(int(.3 * SR)) / SR / .055) * .06 + _noise(.3, 6000, 14000, .04) * .10 for i in range(4)]   # Schellen
    D['g'] = [sum(np.sin(2 * np.pi * f * np.arange(int(1.4 * SR)) / SR) * w for f, w in ((4186, 1), (6270, .5), (9400, .3))) * np.exp(-np.arange(int(1.4 * SR)) / SR / .35) * .08]                # Triangel
    D['c'] = [np.sum([np.pad(_noise(.12, 900, 5000, .018), (int(o * SR), int(.05 * SR) - int(o * SR))) for o in (0, .009, .019)], 0) * .3 for i in range(3)]                           # Klatschen
    D['d'] = [_tom(92, .45, .35, .14)]                                                                                                              # Darbuka tief
    D['t'] = [_noise(.08, 1800, 6500, .014) * .35 + _tom(420, .08, .1, .02) * .2 for i in range(3)]                                                  # Darbuka Rand
    D['o'] = [_tom(205, .3, .12, .085) * .7]; D['O'] = [_tom(148, .35, .12, .11) * .8]                                                              # Conga hoch, tief
    D['b'] = [sum(np.sin(2 * np.pi * f * np.arange(int(.25 * SR)) / SR) for f in (820, 1230)) * np.exp(-np.arange(int(.25 * SR)) / SR / .05) * .16]   # Kuhglocke
    D['w'] = [_tom(f, .1, .05, .016) * .5 for f in (980, 1010)]; D['W'] = [_tom(720, .12, .05, .02) * .5]                                            # Holzblock
    D['T'] = [_tom(74, 1.1, .12, .38) * .9]                                                                                                          # Pauke
    D['z'] = [_noise(1.6, 3500, 13000, .45, .02) * .28]                                                                                             # großes Becken
    return D


DR = None
DPAN = {'k': 0, 's': .1, 'h': .3, 'r': -.35, 'j': .35, 'g': .5, 'c': -.2, 'd': -.1, 't': .2, 'o': .3, 'O': .15, 'b': -.4, 'w': .4, 'W': .25, 'T': 0, 'z': .2}


class Mix:
    def __init__(s, d, seed=5): s.y = np.zeros((int((d + 4) * SR), 2)); s.r = np.random.default_rng(seed); s.end = 0

    def put(s, t, x, v, pan):
        i = max(0, int(t * SR)); x = x[:max(0, len(s.y) - i)]
        if len(x): s.y[i:i + len(x), 0] += x * v * np.sqrt(.5 * (1 - pan)); s.y[i:i + len(x), 1] += x * v * np.sqrt(.5 * (1 + pan)); s.end = max(s.end, i + len(x))

    def add(s, t, ins, m, d, v, pan=0.):
        lo, hi = RANGE.get(ins, (24, 104))
        while m < lo: m += 12
        while m > hi: m -= 12
        s.put(t + s.r.normal(0, .006), note(ins, m, d, 1), v * s.r.uniform(.88, 1.06), pan)

    def hit(s, t, k, v): s.put(t + s.r.normal(0, .004), DR[k][s.r.integers(len(DR[k]))], v * s.r.uniform(.8, 1.08), DPAN.get(k, 0))

    def out(s, path, wet=.25, room=.34, hi=11000):
        y = s.y[:s.end + int(1.2 * SR)]; m = int(1.6 * SR); r = np.random.default_rng(3); ir = r.normal(size=(m, 2)) * np.exp(-np.arange(m) / SR / room)[:, None]; ir[:int(.012 * SR)] = 0
        ir = sosfiltfilt(butter(1, [180, 4200], 'band', fs=SR, output='sos'), ir, axis=0); ir[:, 1] = .5 * ir[:, 0] + .7 * ir[:, 1]; ir /= np.sqrt((ir ** 2).sum(0))
        y = y + wet * np.stack([fftconvolve(y[:, c], ir[:, c])[:len(y)] for c in (0, 1)], 1)
        y = sosfiltfilt(butter(2, 45, 'high', fs=SR, output='sos'), y, axis=0); y = sosfiltfilt(butter(1, hi, fs=SR, output='sos'), y, axis=0)
        # sanft zusammenhalten: laute Stellen etwas zurück, dann auf feste Lautheit
        w = int(.4 * SR); e = np.sqrt(np.convolve((y ** 2).mean(1), np.ones(w) / w, 'same')) + 1e-6; ref = np.percentile(e, 70); g = np.minimum(1.5, (ref / e) ** .35); y = y * g[:, None]
        y *= .115 / np.sqrt(np.mean(y[e > .3 * ref] ** 2)); y = np.where(np.abs(y) > .6, np.sign(y) * (.6 + .35 * np.tanh((np.abs(y) - .6) / .35)), y)
        f = int(1.1 * SR); y[-f:] *= np.linspace(1, 0, f)[:, None]
        subprocess.run(['ffmpeg', '-y', '-v', 'error', '-f', 'f32le', '-ar', str(SR), '-ac', '2', '-i', '-', '-c:a', 'libvorbis', '-q:a', '0', path], input=y.astype('<f4').tobytes(), check=True)
        return len(y) / SR


# --- Noten lesen ------------------------------------------------------------------------------------------------------------
TOK = re.compile(r"(\^{1,2}|_{1,2}|=)?([a-gA-Gz])([,']*)(\d*)(/?)(\d*)(-?)")


def melody(s, per, where=''):
    """-> Liste (Beginn in Achteln, MIDI oder None, Länge). (3abc = Triole aus Achteln."""
    out, t0 = [], 0.
    for nr, bar in enumerate([b for b in s.split('|') if b.strip()]):
        t, i, bar, trio = 0., 0, bar.replace(' ', ''), 0
        while i < len(bar):
            if bar.startswith('(3', i): trio = 3; i += 2; continue
            m = TOK.match(bar, i)
            assert m, (where, nr + 1, bar[i:])
            acc, n, o, a, sl, b, tie = m.groups(); L = (float(a) if a else 1.) / ((float(b) if b else 2.) if sl else 1.)
            if trio: L *= 2 / 3; trio -= 1
            if n != 'z':
                p = 60 + STEP[n.lower()] + (12 if n.islower() else 0) + 12 * o.count("'") - 12 * o.count(',') + {'^': 1, '^^': 2, '_': -1, '__': -2}.get(acc, 0)
                if out and out[-1][3] and out[-1][1] == p: out[-1] = (out[-1][0], p, out[-1][2] + L, bool(tie))
                else: out.append((t0 + t, p, L, bool(tie)))
            t += L; i = m.end()
        assert abs(t - per) < 1e-3, f'{where} Takt {nr + 1}: {t} statt {per} Achtel: {bar}'
        t0 += per
    return out, t0


QUAL = {'': (0, 4, 7), 'm': (0, 3, 7), '7': (0, 4, 7, 10), 'maj7': (0, 4, 7, 11), 'm7': (0, 3, 7, 10), 'dim': (0, 3, 6), 'dim7': (0, 3, 6, 9), 'm7b5': (0, 3, 6, 10), 'aug': (0, 4, 8), 'sus4': (0, 5, 7), 'sus2': (0, 2, 7), '6': (0, 4, 7, 9), 'm6': (0, 3, 7, 9), 'add9': (0, 2, 4, 7), '9': (0, 4, 10, 14), 'madd9': (0, 2, 3, 7), '5': (0, 7, 12), 'mmaj7': (0, 3, 7, 11), '7b9': (0, 4, 7, 10, 13)}


def chord(c):
    m = re.match(r'([A-G])([b#]?)([^/]*)(?:/([A-G][b#]?))?$', c); assert m and m[3] in QUAL, c
    pc = lambda n: (STEP[n[0].lower()] + (1 if n[1:] == '#' else -1 if n[1:] == 'b' else 0)) % 12
    r = pc(m[1] + m[2]); return r, [(r + q) % 12 for q in QUAL[m[3]]], pc(m[4]) if m[4] else r


def chords(s, per):
    out, t = [], 0.
    for bar in [b for b in s.split('|') if b.strip()]:
        w = bar.split()
        for c in w: out.append((t, per / len(w), chord(c))); t += per / len(w)
    return out, t


def voicing(pcs, near, last=None):
    """Akkord eng um near, mit möglichst kleinen Schritten zum vorigen."""
    best = None
    for inv in range(len(pcs)):
        o = pcs[inv:] + pcs[:inv]; m = [o[0]]
        for p in o[1:]: m.append(m[-1] + ((p - m[-1]) % 12 or 12))
        for k in range(2, 8):
            v = [x + 12 * k for x in m]; c = abs(np.mean(v) - near) * .6 + (sum(min(abs(a - b) for b in last) for a in v) if last else 0)
            if best is None or c < best[0]: best = (c, v)
    return best[1]


# --- Stile ------------------------------------------------------------------------------------------------------------------
# Stimme: (Instrument, Muster je Takt, Lautstärke, Seite, Lage, Notenlänge in Schritten)
# Muster: x = Akkord, 0-9 = einzelner Akkordton, R Grundton, F Quinte, T Terz, H Oktave, Q Quinte darunter, - hält, . Pause; Großbuchstabe X betont
exec(open(HERE + '/stile.py', encoding='utf-8').read())


def pattern(mix, t0, per, q8, C, lay, dyn, swing, state):
    ins, pat, vol, pan, near, hold = lay; pats = pat.split('/')
    nbar = int(round(sum(d for _, d, _ in C) / per)); key = (ins, pat)
    for b in range(nbar):
        P = pats[b % len(pats)].replace(' ', ''); n = len(P); st = per / n
        for i, ch in enumerate(P):
            if ch in '.-': continue
            L = 1
            while i + L < n and P[i + L] == '-': L += 1
            t = b * per + i * st; r, pcs, low = next(c for a, d, c in reversed(C) if a <= t + 1e-6)
            sw = swing * st if swing and st <= 1.01 and i % 2 else 0
            if st == .5 and swing: sw = 0
            d = (L * st * hold) * q8; T = t0 + (t + sw) * q8; v = vol * dyn * (1.18 if ch == 'X' else 1.) * (1.06 if i == 0 else 1.)
            if ch in 'xX' or ch.isdigit():
                V = voicing(pcs, near, state.get(key)); state[key] = V
                if ch in 'xX':
                    for k, m in enumerate(V[:4]): mix.add(T + k * .006, ins, m, d, v * .62, pan)
                else:
                    k = int(ch); mix.add(T, ins, V[k % len(V)] + 12 * (k // len(V)), d, v, pan)
            else:
                base = low if ch == 'R' else r
                m = {'R': 0, 'F': 7, 'H': 12, 'Q': -5}.get(ch)
                if ch == 'F' and (r + 7) % 12 not in pcs: m = next((p - r) % 12 for p in pcs[2:])
                if ch == 'T': m = (pcs[1] - r) % 12
                root = near - 6 + ((base - (near - 6)) % 12); mix.add(T, ins, root + m, d, v, pan)


def beat(mix, t0, per, q8, nbar, dr, dyn, swing, fill):
    for k, pat in dr.items():
        vol = 1.
        if '@' in pat: pat, vol = pat.split('@'); vol = float(vol)
        pats = pat.split('/')
        for b in range(nbar):
            P = pats[b % len(pats)].replace(' ', ''); n = len(P); st = per / n
            for i, ch in enumerate(P):
                if ch == '.': continue
                sw = swing * st if swing and abs(st - 1) < .01 and i % 2 else 0
                mix.hit(t0 + (b * per + i * st + sw) * q8, k, {'x': .7, 'X': 1., 'o': .38}[ch] * vol * dyn)
    if fill and 'z' in fill: mix.hit(t0, 'z', .55 * dyn)


def third(mel, C):
    """Zweite Stimme: der nächste Akkordton unter der Melodie."""
    out = []
    for t, m, L, _ in mel:
        _, pcs, _ = next(c for a, d, c in reversed(C) if a <= t + 1e-6)
        out.append((t, next((m - k for k in range(3, 10) if (m - k) % 12 in pcs), m - 12), L, False))
    return out


def line(C, near):
    """Ruhige Gegenstimme aus Terzen und Septimen, eine Note je Akkord, in kleinen Schritten."""
    out, last = [], near
    for t, d, (r, pcs, low) in C:
        cand = [p + 12 * k for p in pcs[1:] for k in range(3, 8)]; m = min(cand, key=lambda x: abs(x - last) + .35 * abs(x - near) + (1.5 if x == last else 0)); out.append((t, m, d, False)); last = m
    return out


def sing(mix, mel, t0, q8, voices, key, dyn, swing, gap=.94, breath=0):
    for t, m, L, _ in mel:
        on = (t * 2) % 2 == 0; sw = swing if swing and abs(t % 2 - 1) < .01 else 0; cutl = swing if swing and abs(t % 2) < .01 and L == 1 else 0
        peak = 1 + .012 * np.clip(m - 72, -10, 12)
        for ins, k, v, pan in voices:
            d = (L - sw + cutl) * q8 * (gap if L < 3 else .97); a = v * dyn * peak * (1.07 if t % 4 == 0 else .96)
            mix.add(t0 + (t + sw) * q8, ins, m + k + key, max(.09, d), a, pan)


def solos(w):
    out = []
    for n, p in enumerate(w.split('+')):
        m = re.match(r'([a-z_0-9]+?)([<>]*)(?:\*([\d.]+))?$', p); ins = SHORT.get(m[1], m[1]); v = float(m[3]) if m[3] else (1. if n == 0 else .55)
        out.append((ins, 12 * m[2].count('>') - 12 * m[2].count('<'), .36 * v, [-.12, .18, -.3][n % 3]))
    return out


def read(land):
    P = []
    for l in open(f'{HERE}/{land}.txt', encoding='utf-8'):
        l = l.rstrip('\n')
        if l.startswith('='):
            w = [x.strip() for x in l[1:].split('|')]; P.append({'titel': w[0], 'key': int(w[1]), 'per': int(w[2]), 'bpm': float(w[3]), 'stil': w[4]})
        elif ':' in l and not l.startswith('#'): k, v = l.split(':', 1); P[-1][k.strip()] = (P[-1].get(k.strip(), '') + ' | ' + v if k.strip() in P[-1] else v).strip()
    return P


def check(p):
    bad = []
    for a in 'ABC':
        if a not in p: continue
        M, n = melody(p[a], p['per'], p['titel'] + ' ' + a); C, m = chords(p[a.lower()], p['per'])
        if abs(n - m) > 1e-6: raise AssertionError(f"{p['titel']} {a}: {n / p['per']} Takte Melodie, {m / p['per']} Takte Akkorde")
        beat_ = 3 if p['per'] in (6, 12) and p['stil'] in SIX else 2; good = tot = 0
        for t, x, L, _ in M:
            if t % beat_ < .01 and L >= 1:
                _, pcs, _ = next(c for s, d, c in reversed(C) if s <= t + 1e-6); tot += L; ok = x % 12 in pcs; good += L * ok
                if not ok and L >= 3: bad.append(f'{a} Takt {int(t // p["per"]) + 1}: lang {FLAT[x % 12]}')
        p.setdefault('harm', []).append(round(good / max(1, tot), 2))
        hi, lo = max(x for _, x, _, _ in M), min(x for _, x, _, _ in M)
        if hi - lo > 24: bad.append(f'{a}: Umfang {hi - lo}')
    return bad


def play(p, path, seed):
    S = STILE[p['stil']]; per, key = p['per'], p['key']; six = p['stil'] in SIX
    q8 = (60 / p['bpm']) / (3 if six else 2); sw = S.get('swing', 0) * 1.
    sw = {0: 0}.get(sw, sw); lay = {k: list(v) for k, v in S['stimmen'].items()}
    for w in p.get('mit', '').split():
        k, v = w.split('=')
        if v == '-': lay.pop(k, None)
        elif k in lay: lay[k][0] = v
    for k in lay: lay[k][0] = SHORT.get(lay[k][0], lay[k][0])
    parts = {a: (melody(p[a], per)[0], chords(p[a.lower()], per)[0], int(round(chords(p[a.lower()], per)[1] / per))) for a in 'ABC' if a in p}
    # alle Akkorde und die Lage in die Tonart schieben
    parts = {a: (M, [(t, d, ((r + key) % 12, [(x + key) % 12 for x in pcs], (lo + key) % 12)) for t, d, (r, pcs, lo) in C], n) for a, (M, C, n) in parts.items()}
    form = (p.get('form') or S.get('form') or FORM3 if 'C' in p else p.get('form') or S.get('form') or FORM2).split(); solo = p.get('solo', S['solo']).split(); dr = dict(S.get('trommeln', {}))
    allk = list(lay); bars = sum(4 if f[0] in 'IO' else parts[f[0]][2] for f in form); mix = Mix(bars * per * q8 + 4, seed); lead = Mix(bars * per * q8 + 4, seed + 50); t = .15; st = {}
    for f in form:
        a, lv = f[0], int(f[1]) if len(f) > 1 else 1; low = lay.copy(); keep = S.get('stufen', {}).get(lv)
        if keep: low = {k: lay[k] for k in keep.split() if k in lay}
        dy = {0: .75, 1: .82, 2: .95, 3: .9, 4: 1.06}[lv]; dd = dr if lv >= 2 or S.get('immer') else {k: v for k, v in dr.items() if k in S.get('leise', 'rgjwh')}
        if a == 'I':
            M, C, n = parts['A']; C = [c for c in C if c[0] < 4 * per - 1e-6] if n >= 4 else C; nb = 4 if n >= 4 else n
            if p.get('intro') == '2': C = [c for c in C if c[0] < 2 * per - 1e-6]; nb = 2
            for l in low.values(): pattern(mix, t, per, q8, C, l, dy, sw, st)
            beat(mix, t, per, q8, nb, dd, dy, sw, None); t += nb * per * q8; continue
        if a == 'O':          # Ausklang: letzte Takte von A, langsamer, dann der Schlussakkord
            M, C, n = parts['A']; s = (n - 2) * per; M2 = [(x - s, m, L, q) for x, m, L, q in M if x >= s - 1e-6]; C2 = [(max(0, x - s), d, c) for x, d, c in C if x >= s - 1e-6]
            sing(lead, M2, t, q8 * 1.12, solos(solo[-1]), key, .8, 0); 
            for l in list(low.values())[:3]: pattern(mix, t, per, q8 * 1.12, C2, l, .7, 0, st)
            t += 2 * per * q8 * 1.12; r, pcs, lo = C[-1][2] if S.get('ende') != 'dur' else C[-1][2]; V = voicing(pcs[:3], 62)
            e = SHORT.get(S.get('schluss', 'harfe'), S.get('schluss', 'harfe'))
            for i, m in enumerate([lo + 36 if lo + 36 >= 38 else lo + 48] + V + [V[0] + 12, V[1] + 12]): mix.add(t + i * .075, e, m, 2.6, .26, -.3 + i * .12)
            t += 3; continue
        M, C, n = parts[a]; sl = solos(solo[min(len(solo) - 1, {1: 0, 2: 1, 3: 2, 4: 3}.get(lv, 0))])
        sing(lead, M, t, q8, sl, key, dy, sw, S.get('gap', .92))
        if lv in (2, 4) and S.get('terz', 1): x = sl[0]; sing(lead, third([(a_, m + key, L, q) for a_, m, L, q in M], C), t, q8, [(sl[-1][0], sl[-1][1], x[2] * .5, .3)], 0, dy, sw, S.get('gap', .92))
        if lv >= 3 and S.get('gegen'): g, v, near = S['gegen']; sing(mix, line(C, near), t, q8, [(SHORT.get(g, g), 0, v, -.35)], 0, dy, 0, .98)
        for l in low.values(): pattern(mix, t, per, q8, C, l, dy, sw, st)
        beat(mix, t, per, q8, n, dd, dy, sw, 'z' if lv == 4 and S.get('becken', 1) else None); t += n * per * q8
    # Melodie immer gut hörbar über der Begleitung, egal welche Instrumente gerade spielen
    n = max(mix.end, lead.end); w = int(.5 * SR); e = lambda y: np.sqrt((y[:n // w * w] ** 2).mean(1).reshape(-1, w).mean(1)); em, ea = e(lead.y), e(mix.y); on = em > .25 * np.percentile(em, 80)
    k = np.sqrt(np.mean(em[on] ** 2)) / max(1e-6, np.sqrt(np.mean(ea[on] ** 2))) / S.get('vorn', 1.35); mix.y = lead.y + mix.y * np.clip(k, .4, 2.2); mix.end = n
    return mix.out(path, S.get('hall', .25), S.get('raum', .34), S.get('hoehen', 11000))


def main():
    global GL, DR
    test = '--pruefen' in sys.argv; av = [a for a in sys.argv[1:] if not a.startswith('--')]
    GL, OUT, land = av[0] + '/gl/FluidR3_GM', av[1], av[2]; only = [int(x) for x in av[3:]]; P = read(land); DR = drums()
    for i, p in enumerate(P):
        if only and i + 1 not in only: continue
        assert p['stil'] in STILE, p['stil']; b = check(p); print(f"{land} {i + 1:2d} {p['titel']:<28} Akkordtreue {p['harm']} {'; '.join(b)}", flush=True)
        if not test:
            os.makedirs(OUT, exist_ok=True); f = f'{OUT}/{land}_{i}.ogg'; d = play(p, f, i + 7); print(f'      {d:.0f} s, {os.path.getsize(f) // 1024} KB', flush=True)


if __name__ == '__main__': main()

#!/usr/bin/env python3
"""Theos Stimme. Spricht alle festen Sätze aus dem Spiel und legt sie nach assets/voice/.

    python tools/theo.py --liste                      nur die Sätze zählen (geht mit jedem Python)
    python tools/theo.py <Modelle> <Vorbild.wav>      fehlende Sätze sprechen (Python mit qwen-tts, sherpa-onnx, speechmos)
    SPRACHE=en python tools/theo.py …                 dasselbe auf Englisch: Sätze aus lang/en.po, Aufnahmen nach assets/voice_en/

Sprecher: Qwen3-TTS 1.7B (Alibaba, Apache 2.0), läuft ganz ohne Internet. Das Vorbild hat dasselbe Modell nach einer Beschreibung
erfunden (tools/helfer/design.py), es gehört also keinem echten Menschen. Je Satz zwei Versuche; was die Spracherkennung (Whisper) schlecht
versteht oder aus dem Rahmen fällt, wird bis zu viermal neu gesprochen.
<Modelle> enthält Qwen3-TTS-12Hz-1.7B-Base und sherpa-onnx-whisper-base. Der Dateiname ist ein Kürzel des Satzes, siehe Sfx.say().
"""
import sys, os, re, glob, hashlib, json, subprocess, difflib
import numpy as np
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); LANG = os.environ.get('SPRACHE', 'de')
OUT = HERE + '/assets/voice' + ('' if LANG == 'de' else '_' + LANG)
NAMES = {'de': 'German', 'en': 'English', 'es': 'Spanish', 'fr': 'French', 'zh': 'Chinese', 'ja': 'Japanese'}
STR = r'"((?:[^"\\]|\\.)*)"'


def split(t):
    t = t.replace('\\n', ' ').replace('\\"', '"')
    return [s.strip() for s in re.findall(r'(?:[^.!?…]|\.(?=\d))+(?:[.!?…]+[“”"]?|$)', t) if re.search(r'\w', s)]


def words():
    """Deutsch -> Übersetzung"""
    if LANG == 'de': return {}
    import polib
    return {e.msgid: e.msgstr for e in polib.pofile(f'{HERE}/lang/{LANG}.po') if e.msgstr}


def key(s):
    return hashlib.md5(s.encode()).hexdigest()[:12]


def lines():
    L = []; PO = words(); tr = lambda t: PO.get(t, t)
    def grab(f, pat, group=1):
        for m in re.finditer(pat, open(f'{HERE}/scripts/{f}', encoding='utf-8').read()): L.append(m[group])
    for f in glob.glob(HERE + '/scripts/**/*.gd', recursive=True):
        f = f[len(HERE) + 9:]
        for row in open(f'{HERE}/scripts/{f}', encoding='utf-8'):
            if re.search(r'Game\.say\.emit\(|Game\.tell\(|Game\.theo\(|\bsay\(\"|\bsay\.emit\(|hud\.say\(|Game\.speak\("|^\s*say\(\[', row) and 'race_say' not in row: L += re.findall(STR, row)
            if f in ('ui/guide.gd', 'ui/lessons.gd') and '"text": ' in row: L += re.findall(STR, row.split('"text": ')[1].split('", "')[0] + '"')
            if f == 'core/tour.gd' and '"say": ' in row: L += re.findall(r'"say": ' + STR, row)
            if f in ('core/game.gd', 'world/isles.gd') and '"tip": ' in row: L += re.findall(r'"tip": ' + STR, row)
            if f == 'core/tale_text.gd' and '["theo", ' in row:
                L += re.findall(r'\["theo", ' + STR, row)
                if '"opts"' in row: L += re.findall(r'\["(?:[^"\\]|\\.)*", ' + STR + r'\]', row.split('"opts"')[1])
    grab('core/director.gd', r'return "((?:Upsi|Das Geld)[^"]*)"'); grab('world/isles.gd', r'"(Ein Sandsturm![^"]*)"'); grab('world/isles.gd', r'"(Es hat geschneit![^"]*)"')
    storm = re.search(r'const STORM := \{(.*?)\}', open(HERE + '/scripts/world/isles.gd', encoding='utf-8').read(), re.S)[1]; L += re.findall(r'"\w+": ' + STR, storm)
    grab('world/isles.gd', r'"(Über Nacht[^"]*)"'); grab('world/isles.gd', r'"(Kleine Wölkchen[^"]*)"'); grab('world/isles.gd', r'"(Die Strömung[^"]*)"')
    town = open(HERE + '/scripts/world/outside.gd', encoding='utf-8').read()
    for k in ('park', 'bus', 'harbor', 'hangar', 'station'):
        for n in re.findall(STR, re.search(r'"%s": \{"stars": \d+, "names": \[(.*?)\]' % k, town)[1]): L.append(tr('Die Leute vom Bau „%s“ finden nicht zum Tor! Male einen Gehweg, oder tippe den Bau an und lass ihn legen.').replace('%s', tr(n)))
    for g in ('Weltklasse!', 'Super Bahn!', 'Macht Spaß.', 'Geht so.', 'Langweilig.'):
        for w in ('Achterbahn', 'Panoramabahn', 'Kanufahrt'): L.append(f"{tr(w)}: {tr(g) if g in PO or LANG == 'de' else tr(g[:-1]) + '.'}")
    grab('rides/track_judge.gd', r', "([A-ZÄÖÜ][^"]{12,}[.!])"\]')
    L += REACT_ALL
    out = {}; CALL = {tr(w) for w in REACT_ALL} if LANG != 'de' else set()
    for t in L:
        if LANG != 'de':
            q = t.replace('\\n', '\n').replace('\\"', '"')
            if q not in PO and re.search('[äöüß„]', q): print('ohne Übersetzung:', q[:90])
            t = tr(q).replace('\n', ' ')
        for s in split(t):
            if '%' in s or '{' in s or len(s) < 3 or not re.search(r'[.!?…]', s) : continue
            out[s] = ('ruf_' if s in CALL else '') + key(s)
    return out


# Ausrufe für Sätze, die sich ändern (Namen, Zahlen) und deshalb nicht fertig gesprochen sein können
REACT = {'froh': ['Juhu!', 'Hurra!', 'Jippie!', 'Wow!', 'Super!', 'Hihihi!', 'Klasse!'], 'schreck': ['Oh nein!', 'Oje, oje!', 'Achtung!', 'Uiuiui!', 'Ach du liebe Zeit!'], 'neugier': ['Oh!', 'Guck mal!', 'Schau mal!', 'Na so was!', 'Huhu!']}
REACT_ALL = [w for l in REACT.values() for w in l]


REF_TEXT = 'Hallo, schön, dass du da bist! Ich bin Theo. Komm, ich zeig dir unseren Park. Das wird richtig schön, versprochen!'
SAY = [('K, N, O, P und F', 'Ka, En, Oh, Pe und Eff'), ('+1', 'plus eins'), ('„', ''), ('“', ''), ('HALT', 'Halt'), ('gaaanz', 'ganz'), ('laaa', 'la'), ('T-Rex', 'Tirex'), ('…', '...'),
       ('B, U, T, T, O and N', 'Bee, You, Tee, Tee, Oh and En'), ('”', ''), ('Shhh', 'Shh'), ('PS:', 'P.S.')]


def main():
    W = lines(); print(len(W), 'Sätze,', sum(map(len, W)), 'Zeichen')
    if '--liste' in sys.argv: return
    import time, torch, sherpa_onnx, soundfile as sf, librosa
    from speechmos import dnsmos
    from qwen_tts import Qwen3TTSModel
    ROOT, REF = sys.argv[1:3]; H = ROOT + '/sherpa-onnx-whisper-base'; torch.set_num_threads(2); N = int(os.environ.get('BATCH', 4))
    R = sherpa_onnx.OfflineRecognizer.from_whisper(encoder=H + '/base-encoder.int8.onnx', decoder=H + '/base-decoder.int8.onnx', tokens=H + '/base-tokens.txt', language=LANG, num_threads=2)
    norm = lambda s: re.sub(r'[^a-zäöüß0-9]', '', s.lower())
    M = Qwen3TTSModel.from_pretrained(ROOT + '/Qwen3-TTS-12Hz-1.7B-Base', device_map='cpu', dtype=torch.bfloat16)
    P = M.create_voice_clone_prompt(ref_audio=REF, ref_text=REF_TEXT)
    def hear(x, sr):
        y = librosa.resample(np.pad(x, 4000).astype(np.float32), orig_sr=sr, target_sr=16000); q = R.create_stream(); q.accept_waveform(16000, y); R.decode_stream(q); return q.result.text
    def rate(x, sr, s):
        """Note: verstanden, sauber, Tonlage und Tempo im Rahmen"""
        n = np.abs(x); on = np.nonzero(n > .02 * n.max())[0]; x = x[max(0, on[0] - int(.03 * sr)):on[-1] + int(.12 * sr)]
        y = librosa.resample(x.astype(np.float32), orig_sr=sr, target_sr=16000); y = np.clip(y / max(np.abs(y).max(), 1e-6) * .8, -1, 1)
        ok = difflib.SequenceMatcher(None, norm(s), norm(hear(x / np.abs(x).max() * .8, sr))).ratio()
        mos = float(dnsmos.run(np.pad(y, 2000), 16000)['ovrl_mos']); f0, v, _ = librosa.pyin(y, fmin=70, fmax=600, sr=16000); hz = float(np.nanmedian(f0)) if np.isfinite(f0).any() else 0
        long = len(x) / sr / (.45 + len(s) * .062)
        return x, dict(ok=round(ok, 2), mos=round(mos, 2), hz=round(hz), long=round(long, 2), note=round(min(ok, .96) * 2 + mos * .3 - .6 * abs(np.log2(max(hz, 60) / 228)) - .5 * max(0, abs(np.log2(long)) - .45), 3))
    os.makedirs(OUT, exist_ok=True); todo = sorted([(s, k) for s, k in W.items() if not os.path.exists(f'{OUT}/{k}.ogg')], key=lambda e: len(e[0])); best = {}; t0 = time.time(); log = open('/tmp/theo_stimme.log', 'a')
    print('offen', len(todo), flush=True)
    for run in range(6):
        for i in range(0, len(todo), N):
            B = todo[i:i + N]; T = []
            for s, k in B:
                t = s
                for a, b in SAY: t = t.replace(a, b)
                T.append(t.strip())
            torch.manual_seed(run * 1000 + i)
            X, sr = M.generate_voice_clone(text=T, language=[NAMES[LANG]] * len(B), voice_clone_prompt=P * len(B) if isinstance(P, list) else P, max_new_tokens=int(24 + max(map(len, T)) * 1.7))
            for (s, k), t, x in zip(B, T, X):
                x, q = rate(np.array(x, float), sr, t)
                if k not in best or q['note'] > best[k][0]:
                    best[k] = (q['note'], q); y = x / np.sqrt(np.mean(x ** 2)) * .12; y = np.tanh(y * 1.05) / 1.05; y[-600:] *= np.linspace(1, 0, 600); y[:120] *= np.linspace(0, 1, 120)
                    subprocess.run(['ffmpeg', '-y', '-v', 'error', '-f', 'f32le', '-ar', str(sr), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '3', f'{OUT}/{k}.ogg'], input=y.astype('<f4').tobytes(), check=True)
                log.write(f'{run} {k} {q} {s}\n'); log.flush()
            print(run, i + len(B), '/', len(todo), round(time.time() - t0), 's', flush=True)
        todo = [(s, k) for s, k in todo if best[k][1]['ok'] < (.9 if len(s) > 12 else .7) or best[k][1]['mos'] < 2.9 or not .55 < best[k][1]['long'] < 1.8 or not 165 < best[k][1]['hz'] < 330]
        print('Runde', run, 'noch einmal:', len(todo), flush=True)
        if not todo: break
    print('schwach:', [(s, best[k][1]) for s, k in todo])
    for f in os.listdir(OUT):                 # Sätze, die es nicht mehr gibt
        if f.endswith('.ogg') and f[:-4] not in W.values(): os.remove(f'{OUT}/{f}')


main()

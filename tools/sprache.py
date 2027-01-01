#!/usr/bin/env python3
"""Texte einsammeln und Übersetzungen prüfen. Deutsch steht im Code und ist der Schlüssel, die anderen Sprachen in lang/<sprache>.po.

    python3 tools/sprache.py                  prüfen: Was fehlt in welcher Sprache, stimmen die Platzhalter? (Rückgabe 1, wenn Englisch lückenhaft ist)
    python3 tools/sprache.py offen en         fehlende Sätze als Liste  Nummer<Tab>Deutsch  nach /tmp/offen_en.tsv
    python3 tools/sprache.py ein en datei     übersetzte Liste  Nummer<Tab>Übersetzung  aufnehmen („=“ heißt: bleibt gleich)
    python3 tools/sprache.py putzen           Sätze, die es im Code nicht mehr gibt, aus allen Sprachen entfernen
Braucht: pip install gdtoolkit polib
"""
import sys, os, re, glob, json, collections
import polib
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); os.chdir(HERE)
LANGS = {'en': 'en', 'es': 'es', 'fr': 'fr', 'zh': 'zh_CN', 'ja': 'ja'}
SKIP = {'MeshInstance3D'} | {'Deutsch', 'English', 'Español', 'Français', '简体中文', '日本語'}
SMALL = {'viel!', 'alle', 'traurig', 'zufrieden', 'begeistert', 'allein', 'unterwegs', 'einmal', 'zweimal', 'dreimal', 'viermal', 'hausen', 'welt', 'garten', 'reich', 'wiese', 'insel',
         'T-Rex-Express', 'T-Shirt-Laden', 'XXL-Becher', 'XXL-Limo', 'U-Boot-Wagen', 'KLING!', 'Kunterpark-Sicherung', 'im %s', 'auf der %s', 'in der %s', 'gratis', 'gestern', 'heute', 'kostenlos', 'morgen', 'pappsatt', '%s-mal', '%s-%s', ' und '}      # klein geschriebene Wörter, die der Spieler sieht
SPEC = re.compile(r'%[-+0-9.]*[sdfcx]')


def unquote(v):
    return v[1:-1].replace('\\n', '\n').replace('\\"', '"').replace("\\'", "'").replace('\\t', '\t').replace('\\u200b', '\u200b').replace('\\\\', '\\')


def is_text(s):
    if s in SKIP: return False
    if s in SMALL: return True
    if not re.search(r'[A-Za-zÄÖÜäöüß]', SPEC.sub('', s)): return False
    if re.match(r'^(res|user|https?|wss)://', s) or s.startswith(('uid:', 'sb_publishable')) or s.startswith('apikey'): return False
    if re.search(r'[äöüÄÖÜß„“…]', s): return True
    if re.match(r'^[a-z0-9_%./:#*+,|=\-{}]*$', s): return False
    if ' ' in s.strip() and re.search(r'[A-Za-z]{2,}', s): return True
    return bool(re.match(r'^[ .,(:+]*[A-Z][a-z]+', s) or re.match(r'^[A-Z]{3,}( |$)', s))


def collect():
    from gdtoolkit.parser import parser
    from lark import Tree
    out = collections.OrderedDict()
    for f in ['scripts/main.gd'] + sorted(glob.glob('scripts/*/*.gd')):
        if '/gfx/' in f and not f.endswith('fx.gd') or f.endswith('/loc.gd'): continue
        src = open(f, encoding='utf-8').read().split('\n')
        for s in sorted(parser.parse('\n'.join(src), gather_metadata=True).find_data('string'), key=lambda s: (s.meta.line, s.meta.column)):
            v = unquote(s.children[0].value)
            row = src[s.meta.line - 1]
            if not is_text(v) or re.search(r'^\s*(print|push_error|push_warning)\(|RegEx\.create|shader|get_node\("', row): continue
            out.setdefault(v, []).append((f, s.meta.line))
    return out


def po(l):
    f = f'lang/{l}.po'
    if os.path.exists(f): return polib.pofile(f, wrapwidth=0)
    p = polib.POFile(wrapwidth=0)
    p.metadata = {'Project-Id-Version': 'Kunterpark', 'Language': LANGS[l], 'MIME-Version': '1.0', 'Content-Type': 'text/plain; charset=utf-8', 'Content-Transfer-Encoding': '8bit'}
    return p


def wrong(de, x):
    """Passen die Platzhalter? Entweder dieselben in derselben Reihenfolge oder {0} {1} …"""
    a = SPEC.findall(de.replace('%%', '')); b = SPEC.findall(x.replace('%%', ''))
    n = sorted(int(i) for i in re.findall(r'\{(\d)\}', x))
    if re.search(r'\{\d\}', de): return sorted(re.findall(r'\{\d\}', de)) != sorted(re.findall(r'\{\d\}', x))
    if n: return b != [] or sorted(set(n)) != list(range(len(a)))
    return [q[-1] for q in a] != [q[-1] for q in b] or ('%%' in de) != ('%%' in x)


def main():
    a = sys.argv[1:] or ['pruefen']; S = collect()
    if a[0] == 'offen':
        have = {e.msgid for e in po(a[1]) if e.msgstr}
        rest = [s for s in S if s not in have]
        json.dump(rest, open(f'/tmp/offen_{a[1]}.json', 'w'), ensure_ascii=False)
        with open(f'/tmp/offen_{a[1]}.tsv', 'w') as o:
            last = ''
            for i, s in enumerate(rest):
                f = S[s][0][0][8:]
                if f != last: o.write(f'## {f}\n'); last = f
                o.write(f'{i}\t' + s.replace('\n', '\\n') + '\n')
        print(len(rest), 'offen')
    elif a[0] == 'ein':
        rest = json.load(open(f'/tmp/offen_{a[1]}.json')); p = po(a[1]); old = {e.msgid: e for e in p}; n = 0; bad = 0
        for row in open(a[2], encoding='utf-8'):
            row = row.rstrip('\n')
            if not row.strip() or row.startswith('##'): continue
            i, x = row.split('\t', 1); s = rest[int(i)]; x = s if x == '=' else x.replace('\\n', '\n')
            lead = re.match(r'^ *', s)[0]; tail = re.search(r' *$', s)[0]; x = lead + x.strip(' ') + tail
            if wrong(s, x): print('Platzhalter', i, repr(s), '->', repr(x)); bad += 1; continue
            if s in old: old[s].msgstr = x
            else: e = polib.POEntry(msgid=s, msgstr=x); p.append(e); old[s] = e
            n += 1
        order = {s: i for i, s in enumerate(S)}
        p.sort(key=lambda e: order.get(e.msgid, 1e9))
        for e in p: e.occurrences = [(S[e.msgid][0][0], str(S[e.msgid][0][1]))] if e.msgid in S else []
        p.save(f'lang/{a[1]}.po'); print(n, 'aufgenommen,', bad, 'abgelehnt')
    elif a[0] == 'putzen':
        for l in LANGS:
            if os.path.exists(f'lang/{l}.po'):
                p = po(l); k = len(p)
                for e in [e for e in p if e.msgid not in S]: p.remove(e)
                p.save(f'lang/{l}.po'); print(l, k - len(p), 'entfernt')
    else:
        print(len(S), 'Texte,', sum(map(len, S)), 'Zeichen'); fail = 0
        for l in LANGS:
            if not os.path.exists(f'lang/{l}.po'): print(l, 'noch nicht begonnen'); continue
            p = {e.msgid: e.msgstr for e in po(l) if e.msgstr}
            miss = [s for s in S if s not in p]; bad = [s for s in S if s in p and wrong(s, p[s])]
            print(l, 'fehlen', len(miss), 'falsche Platzhalter', len(bad))
            for s in (miss + bad)[:12]: print('   ', S[s][0][0], S[s][0][1], repr(s[:90]))
            if l == 'en': fail = len(miss) + len(bad)
        sys.exit(1 if fail else 0)


main()

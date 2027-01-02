"""Packt docs/index.pck und docs/index.wasm klein (…​.z). web/shell.html packt sie beim Laden wieder aus.

Modelle werden vor dem Zippen umsortiert: Unterschied zum vorigen Punkt statt der Zahl selbst, dann nach
Bytes getrennt. Dadurch schrumpfen sie auf ein Zehntel. Aufbau von index.pck.z nach dem Entzippen:
Länge der Liste (4 Bytes), Liste als JSON [[Art, Schritt, Anfang, Länge], …], Datei."""
import glob, json, os, re, struct, subprocess, sys, zlib
import numpy as np
try:
    import deflate
    gz = lambda b: deflate.gzip_compress(b, 12)
except ImportError:
    import gzip
    gz = lambda b: gzip.compress(b, 9)


def fold(kind, step, b):
    if kind == 'w':
        a = np.frombuffer(b, '<u2').reshape(-1, step // 2)
        d = np.diff(a, axis=0, prepend=np.zeros((1, step // 2), '<u2')).astype('<i2').astype(np.int32)
        z = (((d << 1) ^ (d >> 15)) & 0xffff).T.reshape(-1)
        return (z & 255).astype('u1').tobytes() + (z >> 8).astype('u1').tobytes()
    a = np.frombuffer(b, 'u1').reshape(-1, step)
    return np.diff(a, axis=0, prepend=np.zeros((1, step), 'u1')).T.tobytes()


def squeeze(name, files, done):
    """Ein Paket umsortieren und zippen: docs/<name> -> docs/<name>.z"""
    pck = bytearray(open('docs/' + name, 'rb').read())
    todo, at = [], 0
    for f in sorted(files):
        res = open('assets/meshes/' + f, 'rb').read()
        base = pck.find(res, at)
        if base < 0:
            base = pck.find(res)
        if base < 0:
            continue                         # steckt in einem anderen Paket
        done.add(f)
        at = base
        for kind, step, b in files[f]:
            q = res.index(b, 0)
            if len(b) >= 64:
                todo.append([kind, step, base + q, len(b)])
    todo.sort(key=lambda t: t[2])
    end = 0
    keep = []
    for t in todo:
        if t[2] >= end:                      # gleiche Daten nur einmal
            keep.append(t)
            end = t[2] + t[3]
    for kind, step, a, n in keep:
        pck[a:a + n] = fold(kind, step, bytes(pck[a:a + n]))
    head = json.dumps(keep, separators=(',', ':')).encode()
    z = gz(struct.pack('<I', len(head)) + head + bytes(pck))
    open(f'docs/{name}.z', 'wb').write(z)
    os.remove('docs/' + name)
    print(f'{name} {len(pck) / 1e6:.1f} -> {len(z) / 1e6:.1f} MB')
    return len(z)


def main():
    parts = '/tmp/kunterpark_parts'
    godot = os.environ.get('GODOT', '../tools/godot')
    subprocess.run([godot, '--headless', '-s', 'tools/parts.gd', '--', parts], stdout=subprocess.DEVNULL, timeout=120, check=True)
    subprocess.run([godot, '--headless', '-s', 'tools/lands.gd', '--', 'pack', 'docs'], stdout=subprocess.DEVNULL, timeout=120, check=True)
    raw = open(parts, 'rb').read()
    o, files = 0, {}
    while o < len(raw):
        e = raw.index(b'\n', o)
        f, kind, step, n = raw[o:e].decode().split()
        files.setdefault(f, []).append((kind, int(step), raw[e + 1:e + 1 + int(n)]))
        o = e + 1 + int(n)
    done = set()
    lands = {}
    for p in sorted(glob.glob('docs/land_*.pck')):
        n = os.path.basename(p)
        lands[n[5:-4]] = squeeze(n, files, done)
    z = squeeze('index.pck', files, done)
    assert len(done) == len(files), sorted(set(files) - done)[:9]
    w = gz(open('docs/index.wasm', 'rb').read())
    open('docs/index.wasm.z', 'wb').write(w)
    os.remove('docs/index.wasm')
    h = open('docs/index.html').read()
    h = h.replace('/*GROESSE*/0', str(z + len(w))).replace('/*LAENDER*/{}', json.dumps(lands)).replace("/*SPRACHEN*/['de', 'en']", json.dumps(['de'] + sorted(f[:-3] for f in os.listdir('lang') if f.endswith('.po'))))
    open('docs/index.html', 'w').write(h)
    print(f'erster Start {(z + len(w)) / 1e6:.1f} MB, Länder', lands)


main()

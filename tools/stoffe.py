"""Malt die beiden Oberflächen-Texturen des Spiels, nahtlos kachelbar. Je Kanal ein Muster, so reicht ein Zugriff.
assets/tex/stoff.webp  R Holzmaserung  G Stoffgewebe  B Pinselputz  A Stein (Körnung, Löcher)
assets/tex/boden.webp  R Gras hell/dunkel  G Gras warm/kühl  B Pflasterhöhe  A Zufallszahl je Stein
Aufruf: python3 tools/stoffe.py"""
import numpy as np
from scipy.ndimage import gaussian_filter as gf, map_coordinates
from PIL import Image, ImageDraw

rng = np.random.default_rng(7)
N = 512


def norm(a, lo=1.0, hi=99.0):
    p, q = np.percentile(a, [lo, hi])
    return np.clip((a - p) / (q - p), 0, 1)


def noise(sx, sy=None, n=N):
    return norm(gf(rng.standard_normal((n, n)), (sy or sx, sx), mode='wrap'), 0.5, 99.5)


def warp(a, dx, dy):
    y, x = np.mgrid[0:a.shape[0], 0:a.shape[1]].astype(float)
    return map_coordinates(a, [y + dy, x + dx], order=1, mode='grid-wrap')


def wood():
    # Fasern laufen waagerecht, dazu breite Jahresringe um ein paar Astlöcher
    y, x = np.mgrid[0:N, 0:N].astype(float)
    bend = (noise(90, 40) - 0.5) * 60
    knots = np.zeros((N, N))
    for cx, cy, r in [(120, 150, 26), (380, 330, 34), (300, 60, 18), (60, 420, 22)]:
        dx = (x - cx + N / 2) % N - N / 2
        dy = (y - cy + N / 2) % N - N / 2
        bend += dy / r * 34 * np.exp(-(dx / (r * 3.2)) ** 2 - (dy / (r * 1.2)) ** 2)
        knots += np.exp(-((dx / r) ** 2 + (dy / (r * 0.55)) ** 2) * 2.2)
    ring = np.sin((y + bend) / N * 2 * np.pi * 11) * 0.5 + 0.5
    fine = warp(noise(38, 0.8), 0, bend * 0.6)
    mid = warp(noise(60, 3.0), 0, bend * 0.8)
    h = 0.40 * ring ** 0.7 + 0.32 * mid + 0.34 * fine
    pores = warp(noise(14, 0.6), 0, bend * 0.6)
    h -= 0.35 * np.clip((pores - 0.78) * 5, 0, 1)
    return norm(h - 0.55 * knots)


def cloth():
    y, x = np.mgrid[0:N, 0:N].astype(float)
    n = 40
    u = x / N * n
    v = y / N * n
    over = (np.floor(u) + np.floor(v)) % 2
    a = np.sin(np.pi * (u % 1)) ** 0.6
    b = np.sin(np.pi * (v % 1)) ** 0.6
    weave = np.where(over > 0.5, a * (0.55 + 0.45 * b), b * (0.55 + 0.45 * a))
    thick = 0.80 + 0.35 * (np.repeat(rng.random(n), N // n + 1)[:N][None, :] + np.repeat(rng.random(n), N // n + 1)[:N][:, None] - 1.0)
    folds = noise(70, 30)
    return norm(weave * thick * 0.62 + folds * 0.55)


def strokes(count, lw, hw, field, soft=0.8):
    """Pinselstriche: viele Ellipsen übereinander, jede mit eigener Helligkeit"""
    im = Image.new('F', (N, N), 0.5)
    d = ImageDraw.Draw(im)
    for i in range(count):
        cx, cy = rng.random(2) * N
        an = field(cx, cy) + rng.normal(0, 0.35)
        l = rng.uniform(*lw)
        w = rng.uniform(*hw)
        t = np.linspace(0, 2 * np.pi, 14)
        px = np.cos(t) * l
        py = np.sin(t) * w + 0.0009 * px ** 2
        qx = px * np.cos(an) - py * np.sin(an)
        qy = px * np.sin(an) + py * np.cos(an)
        c = float(np.clip(rng.normal(0.5, 0.13), 0.1, 0.9))
        for ox in (-N, 0, N):
            for oy in (-N, 0, N):
                if -80 < cx + ox < N + 80 and -80 < cy + oy < N + 80:
                    d.polygon(list(zip(qx + cx + ox, qy + cy + oy)), fill=c)
    return gf(np.array(im), soft, mode='wrap')


def paint():
    a = strokes(2600, (16, 44), (4, 11), lambda x, y: 0.6 * np.sin(x / N * 2 * np.pi) + 0.8 * np.cos(y / N * 2 * np.pi), 1.6)
    return norm(a * 0.7 + noise(46) * 0.35 + noise(1.2) * 0.07)


def rock():
    a = noise(34) * 0.40 + noise(11) * 0.30 + noise(3.5) * 0.24 + noise(1.0) * 0.14
    pits = noise(4.5)
    a -= 0.5 * np.clip((pits - 0.80) * 6, 0, 1)
    return norm(a)


def grass():
    """Von oben gemalte Wiese: Büschel aus spitzen Halmen, unten dunkel, die obersten hell"""
    im = Image.new('F', (N, N), 0.30)
    d = ImageDraw.Draw(im)
    lay = 9000
    for i in range(lay):
        k = i / lay
        cx, cy = rng.random(2) * N
        an = 2.3 * np.sin(cx / N * 2 * np.pi + 1) + 1.9 * np.cos(cy / N * 4 * np.pi) + rng.normal(0, 0.55)
        l = rng.uniform(13, 30)
        w = rng.uniform(1.7, 3.4)
        nx, ny = np.cos(an), np.sin(an)
        cu = rng.normal(0, 0.28)
        mx, my = cx + nx * l * 0.5 - ny * l * cu * 0.5, cy + ny * l * 0.5 + nx * l * cu * 0.5
        tx, ty = cx + nx * l, cy + ny * l
        c = float(np.clip(0.22 + 0.52 * k + rng.normal(0, 0.11), 0, 1))
        p = [(cx - ny * w, cy + nx * w), (mx - ny * w * 0.7, my + nx * w * 0.7), (tx, ty), (mx + ny * w * 0.7, my - nx * w * 0.7), (cx + ny * w, cy - nx * w)]
        for ox in (-N, 0, N):
            for oy in (-N, 0, N):
                if -40 < cx + ox < N + 40 and -40 < cy + oy < N + 40:
                    d.polygon([(a + ox, b + oy) for a, b in p], fill=c)
                    d.line([(mx + ox, my + oy), (tx + ox, ty + oy)], fill=min(1.0, c + 0.14), width=1)
    a = np.array(im)
    a = a - gf(a, 40, mode='wrap') * 0.6
    return norm(gf(a, 0.6, mode='wrap'), 0.3, 99.7), norm(noise(30) * 0.6 + noise(9) * 0.4)


def cobble():
    """4 x 4 m Pflaster: sechs Reihen runder Steine, jeder ein wenig anders"""
    s = 2
    M = N * s
    y, x = np.mgrid[0:M, 0:M].astype(float) / M * 4.0
    wob = norm(gf(rng.standard_normal((M, M)), 26, mode='wrap')) - 0.5
    wo2 = norm(gf(rng.standard_normal((M, M)), 26, mode='wrap')) - 0.5
    x = x + wob * 0.055
    y = y + wo2 * 0.055
    rows = 6
    rh = 4.0 / rows
    d = np.full((M, M), 9.0)
    ident = np.zeros((M, M))
    for r in range(rows):
        k = 5
        w = rng.uniform(0.72, 1.28, k)
        w = w / w.sum() * 4.0
        x0 = rng.random() * 4.0
        for i in range(k):
            cx = x0 + w[:i].sum() + w[i] / 2
            cy = (r + 0.5) * rh
            hx, hy = w[i] / 2 - 0.028, rh / 2 - 0.028
            an = rng.normal(0, 0.028)
            dx = (x - cx + 2.0) % 4.0 - 2.0
            dy = (y - cy + 2.0) % 4.0 - 2.0
            u = dx * np.cos(an) + dy * np.sin(an)
            v = dy * np.cos(an) - dx * np.sin(an)
            v = v * (1 + 0.10 * rng.normal() * u)
            rad = rng.uniform(0.11, 0.18)
            qx = np.abs(u) - hx + rad
            qy = np.abs(v) - hy + rad
            e = np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - rad
            m = e < d
            d = np.where(m, e, d)
            ident = np.where(m, rng.random() * 0.94 + 0.03, ident)
    h = np.clip(-d / 0.13, 0, 1)
    h = 1 - (1 - h) ** 2.4                      # rund abfallende Kante
    rough = norm(gf(rng.standard_normal((M, M)), 9, mode='wrap')) - 0.5
    h = np.clip(h * (0.90 + 0.18 * rough), 0, 1)
    sm = lambda a: a.reshape(N, s, N, s).mean((1, 3))
    return sm(h), ident[::s, ::s]


def save(name, ch, levels=64):
    a = np.stack([np.round(np.clip(c, 0, 1) * (levels - 1)) / (levels - 1) for c in ch], -1)
    im = Image.fromarray((a * 255).round().astype('u1'), 'RGBA')
    im.save(f'assets/tex/{name}.webp', lossless=True, quality=100, method=6, exact=True)
    im.save(f'/tmp/s/tex_{name}.png')
    Image.fromarray(np.concatenate([(np.clip(c, 0, 1) * 255).astype('u1') for c in ch], 1)).save(f'/tmp/s/tex_{name}_k.png')


# der Boden kommt jetzt aus tools/bunt.py


def leaves():
    """Ein Laubbüschel für Baumkronen: runde Blätter um eine Mitte. R Deckung, G Helligkeit (Blattader, Rand, vorn heller)"""
    s = 4
    M = 256 * s
    al = Image.new('L', (M, M), 0)
    li = Image.new('L', (M, M), 120)
    da, dl = ImageDraw.Draw(al), ImageDraw.Draw(li)
    n = 84
    for i in range(n):
        k = i / n
        r = (1 - k) ** 0.62 * 0.405 * M * rng.uniform(0.86, 1.04)
        an = i * 2.399963 + rng.normal(0, 0.2)
        cx, cy = M / 2 + np.cos(an) * r, M / 2 + np.sin(an) * r
        d = an + rng.normal(0, 0.5)
        l = M * rng.uniform(0.115, 0.15)
        w = l * rng.uniform(0.50, 0.62)
        t = np.linspace(0, 1, 16)
        prof = np.sin(np.pi * t ** 0.85) ** 0.75 * w * 0.5 * 1.25
        xs = (t - 0.35) * l * 1.35
        up = np.stack([xs, prof], 1)
        dn = np.stack([xs[::-1], -prof[::-1]], 1)
        rot = np.array([[np.cos(d), np.sin(d)], [-np.sin(d), np.cos(d)]])
        half = lambda q: [tuple(p) for p in (q @ rot + [cx, cy])]
        base = 88 + 120 * k + rng.normal(0, 14)
        spine = np.stack([xs, xs * 0], 1)
        da.polygon(half(np.concatenate([up, dn])), fill=255)
        c = lambda v: int(np.clip(v, 0, 255))
        out = np.concatenate([up, dn]) * [1.04, 1.10]
        dl.polygon(half(out), fill=c(base - 34))
        dl.polygon(half(np.concatenate([up, spine[::-1]]) * 0.94), fill=c(base + 16))
        dl.polygon(half(np.concatenate([dn, spine]) * 0.94), fill=c(base - 6))
    f = lambda im: np.array(im).reshape(256, s, 256, s).mean((1, 3)).round().astype('u1')
    a, b = f(al), f(li)
    Image.fromarray(np.stack([a, b, b * 0], -1), 'RGB').save('assets/tex/laub.webp', lossless=True, quality=100, method=6)
    Image.fromarray(np.stack([b, b, b, a], -1), 'RGBA').save('/tmp/s/tex_laub.png')


leaves()


# Zufallsgitter für weiches Rauschen in den Shadern (ein Zugriff statt vier Sinus-Rechnungen)
r = np.random.default_rng(3)
a = np.arange(128 * 128) % 256
r.shuffle(a)
Image.fromarray(a.reshape(128, 128).astype('u1')).save('assets/tex/rausch.png')

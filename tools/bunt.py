"""Malt die Cartoon-Muster (Runde „Remake“, Fassung kunterbunt). 20 Bilder in einem Raster, je 512 x 512, nahtlos.
Kanäle: R gemalte Schattierung (128 = neutral, dunkler = Tuschelinie, heller = Glanzstrich), G Motiv (bekommt die Zweitfarbe), B Zufall je Stein/Brett/Schindel.
assets/tex/bunt.webp (Texture2DArray, 4 x 5), die letzten vier für die Leute. Aufruf: python3 tools/bunt.py"""
import numpy as np, math
from scipy.ndimage import gaussian_filter as gf, distance_transform_edt as edt
from PIL import Image, ImageDraw

rng = np.random.default_rng(11)
N, S = 512, 3
M = N * S
NAMES = ['bretter', 'schindeln', 'ziegel', 'putz', 'sterne', 'punkte', 'kringel', 'rauten', 'zacken', 'flicken', 'blech', 'blaetter', 'pinsel', 'waffel', 'wolle', 'konfetti', 'strick', 'jeans', 'haar', 'stroh']


def norm(a):
    p, q = np.percentile(a, [0.5, 99.5])
    return np.clip((a - p) / (q - p), 0, 1)


def noise(s, sy=None, n=M):
    k = 4                                  # grob rechnen, dann hochziehen: reicht für weiche Flecken
    m = n // k
    a = norm(gf(rng.standard_normal((m, m)), ((sy or s) / k, s / k), mode='wrap'))
    return np.repeat(np.repeat(a, k, 0), k, 1)


class Bild:
    """Zeichenfläche, auf der alles nahtlos über den Rand läuft"""
    def __init__(self, base=0):
        self.im = Image.new('F', (M, M), base)
        self.d = ImageDraw.Draw(self.im)

    def poly(self, pts, fill):
        pts = np.asarray(pts, float) * S
        lo, hi = pts.min(0), pts.max(0)
        for ox in (-M, 0, M):
            for oy in (-M, 0, M):
                if hi[0] + ox > 0 and lo[0] + ox < M and hi[1] + oy > 0 and lo[1] + oy < M:
                    self.d.polygon([(x + ox, y + oy) for x, y in pts], fill=float(fill))

    def line(self, pts, w, fill):
        """Pinselstrich, an den Enden dünn"""
        p = np.asarray(pts, float)
        t = np.gradient(p, axis=0)
        t /= np.linalg.norm(t, axis=1, keepdims=True) + 1e-6
        k = np.sin(np.linspace(0, np.pi, len(p))) ** 0.6 * w / 2
        o = np.stack([-t[:, 1], t[:, 0]], 1) * k[:, None]
        self.poly(np.concatenate([p + o, (p - o)[::-1]]), fill)

    def arr(self):
        return np.array(self.im)


def wobble(pts, amp, n=6):
    """aus geraden Kanten werden handgezeichnete"""
    p = np.asarray(pts, float)
    out = []
    for i in range(len(p)):
        a, b = p[i], p[(i + 1) % len(p)]
        d = b - a
        l = np.hypot(*d) + 1e-6
        o = np.array([-d[1], d[0]]) / l
        for j in range(n):
            t = j / n
            out.append(a + d * t + o * (rng.normal(0, amp) if j else 0))
    return np.array(out)


def smooth(p, it=2):
    for _ in range(it):
        q = np.roll(p, -1, 0)
        p = np.stack([p * 0.75 + q * 0.25, p * 0.25 + q * 0.75], 1).reshape(-1, 2)
    return p


def cells(shapes, gap=0.0, bevel=16, ink=4.0, lift=0.20, inkv=0.12):
    """Flächen mit Tuscherand, hellem Strich oben links und Schatten unten rechts. shapes: Liste von Umrissen (Pixel)"""
    idb = Bild(-1)
    for i, s in enumerate(shapes):
        idb.poly(s, i)
    ids = idb.arr()
    ids = np.round(ids).astype(int)
    big = np.pad(ids, 60, mode='wrap')
    same = np.ones_like(big, bool)
    for ax, sh in ((0, 1), (0, -1), (1, 1), (1, -1)):
        same &= np.roll(big, sh, ax) == big
    same &= big >= 0
    dist = edt(same)[60:-60, 60:-60] / S
    r = np.full((M, M), 0.5)
    gy, gx = np.gradient(gf(np.minimum(dist, bevel), 2.0 * S, mode='wrap'))
    lit = -(gx * 0.6 + gy * 0.8) * S            # Licht von oben links: Kante, die nach oben links schaut, steigt nach unten rechts
    edge = np.clip(1 - dist / bevel, 0, 1)
    r += -lit * -1.0 * 0 + (gx * 0.6 + gy * 0.8) * S * lift * edge * 1.6
    k = np.clip((dist - gap) / ink, 0, 1)
    k = k * k * (3 - 2 * k)
    r = inkv + (r - inkv) * k
    rnd = rng.permutation(np.linspace(0.04, 0.96, max(len(shapes), 1)))
    b = np.where(ids >= 0, rnd[np.clip(ids, 0, None)], 0.5)
    return r, b, ids, dist


def bretter():
    n = 5
    xs = np.cumsum(np.r_[0, rng.uniform(0.75, 1.25, n)])
    xs = xs / xs[-1] * N
    shapes = []
    cuts = []
    for i in range(n):
        a, b = xs[i], xs[i + 1]
        y = sorted(rng.uniform(0, N, 1).tolist() + [0])
        y0 = rng.uniform(0, N)
        ln = [rng.uniform(0.42, 0.58) * N]
        ln.append(N - ln[0])
        yy = y0
        for l in ln:
            t = rng.normal(0, 5, 4)
            q = wobble([(a + t[0] * 0.5, yy + t[1]), (b + t[2] * 0.5, yy + t[3]), (b + t[1] * 0.5, yy + l + t[3]), (a + t[3] * 0.5, yy + l + t[1])], 1.0, 8)
            shapes.append(q)
            cuts.append((a, b, yy, l))
            yy += l
    r, b, ids, dist = cells(shapes, 0.6, 13, 5.0, 0.24)
    g = Bild(0)
    d = Bild(0)
    for a, c, y, l in cuts:
        w = c - a
        cx = a + w * rng.uniform(0.35, 0.65)
        ky = y + l * rng.uniform(0.3, 0.7)
        for j in range(5):                       # Maserung läuft um das Astloch
            u = (j + 0.6) / 5.2
            x0 = a + w * u
            t = np.linspace(0.05, 0.95, 26)
            yy = y + l * t
            side = np.sign(x0 - cx) or 1
            push = side * (w * 0.20) * np.exp(-((yy - ky) / 26) ** 2)
            d.line(np.stack([x0 + push + 2.0 * np.sin(yy * 0.05 + j), yy], 1), rng.uniform(2.6, 4.6), -0.20 if j % 2 else 0.16)
        t = np.linspace(0, 2 * np.pi, 18)
        for rr, v in ((9, -0.30), (5.4, 0.10), (2.6, -0.34)):
            d.poly(np.stack([cx + np.cos(t) * rr * 0.75, ky + np.sin(t) * rr], 1), v)
        for yy in (y + 17, y + l - 17):           # Nägel
            for x in (a + 17, c - 17):
                d.poly(np.stack([x + np.cos(t) * 5.2, yy + np.sin(t) * 5.2], 1), -0.36)
                d.poly(np.stack([x - 1.3 + np.cos(t) * 2.6, yy - 1.3 + np.sin(t) * 2.6], 1), 0.34)
    r = r + d.arr() * np.clip((dist - 3) / 4, 0, 1)
    return r, g.arr(), b


def schindeln():
    """Dachschindeln wie Fischschuppen, jede Reihe liegt über der nächsten"""
    rows, cols = 6, 5
    h, w = N / rows, N / cols
    out = np.full((M, M), 0.5)
    idm = np.zeros((M, M))
    yy, xx = np.mgrid[0:M, 0:M] / S
    order = [(j, i) for j in range(rows + 1, -3, -1) for i in range(-1, cols + 1)]
    rnd = {}
    for j, i in order:
        key = (j % rows, i % cols)
        if key not in rnd:
            rnd[key] = (rng.uniform(0.04, 0.96), rng.normal(0, 3), rng.uniform(0.94, 1.04))
        v, dx, sc = rnd[key]
        cx = (i + 0.5 + 0.5 * ((j % rows) % 2)) * w + dx
        cy = j * h
        X = (xx - cx) / (w * 0.53 * sc)
        Y = (yy - cy) / (h * 1.42)
        inside = (np.abs(X) < 1) & (Y > -0.35) & (Y < np.sqrt(np.clip(1 - np.abs(X) ** 2.3, 0, 1)))
        lim = np.sqrt(np.clip(1 - np.abs(X) ** 2.3, 0, 1))
        dd = np.minimum((lim - Y) * h * 1.42 * 0.75, (1 - np.abs(X)) * w * 0.53)
        k = np.clip((dd - 0.8) / 4.5, 0, 1)
        s = 0.40 + 0.26 * np.clip(Y, 0, 1)                       # oben im Schatten der nächsten Reihe
        s += 0.20 * np.exp(-((dd - 11) / 4.0) ** 2) * np.clip((0.35 - X) * 3, 0, 1) * np.clip((Y - 0.10) * 5, 0, 1)      # gemalter Glanzbogen
        s = 0.10 + (s - 0.10) * k
        out = np.where(inside, s, out)
        idm = np.where(inside, v, idm)
    return out, np.zeros((M, M)), idm


def ziegel():
    rows = 6
    h = N / rows
    shapes = []
    for j in range(rows):
        k = 4
        w = rng.uniform(0.78, 1.22, k)
        w = w / w.sum() * N
        x = rng.uniform(0, N)
        for i in range(k):
            t = rng.normal(0, 3.0, 8)
            q = [(x + 3 + t[0], j * h + 3 + t[1]), (x + w[i] - 3 + t[2], j * h + 3 + t[3]), (x + w[i] - 3 + t[4], j * h + h - 3 + t[5]), (x + 3 + t[6], j * h + h - 3 + t[7])]
            shapes.append(smooth(wobble(q, 1.2, 3), 2))
            x += w[i]
    r, b, ids, dist = cells(shapes, 0.0, 17, 5.0, 0.26, 0.20)
    r = np.where(ids < 0, 0.26, r)
    d = Bild(0)
    for i in range(46):
        x, y = rng.uniform(0, N, 2)
        l = rng.uniform(8, 20)
        d.line([(x + l * t, y + 2.5 * np.sin(t * 5)) for t in np.linspace(0, 1, 8)], rng.uniform(3, 5), rng.choice([-0.11, 0.12]))
    return r + d.arr() * np.clip((dist - 6) / 4, 0, 1), np.zeros((M, M)), b


def flecken(amp):
    """Airbrush und Pinsel, damit große Flächen nie leer sind"""
    a = (noise(150) - 0.5) * amp * 1.5
    d = Bild(0)
    for i in range(150):
        x, y = rng.uniform(0, N, 2)
        an = 0.5 + 0.9 * math.sin(x / N * 2 * math.pi) + rng.normal(0, 0.25)
        l = rng.uniform(26, 62)
        t = np.linspace(-0.5, 0.5, 12)
        d.line(np.stack([x + np.cos(an) * l * t - np.sin(an) * 9 * t * t * 4, y + np.sin(an) * l * t + np.cos(an) * 9 * t * t * 4], 1), rng.uniform(5, 12), rng.choice([-1, 1]) * amp * 0.42)
    return a + gf(d.arr(), 1.2, mode='wrap')


def putz():
    r = 0.5 + flecken(0.20)
    b = np.full((M, M), 0.5)
    shapes = []
    for cx, cy in ((120, 130), (380, 350)):       # hier schaut das Mauerwerk durch
        for j in range(3):
            for i in range(2 + (j == 1)):
                w, h = 58, 30
                x = cx + (i - (1 if j != 1 else 1.5)) * w
                y = cy + (j - 1.5) * h
                shapes.append(smooth(wobble([(x + 2, y + 2), (x + w - 2, y + 2), (x + w - 2, y + h - 2), (x + 2, y + h - 2)], 1.0, 3), 1))
    r2, b2, ids, dist = cells(shapes, 0.0, 9, 4.0, 0.25, 0.22)
    r = np.where(ids >= 0, r2 * 0.94, r)
    b = np.where(ids >= 0, b2, b)
    d = Bild(0)
    for x, y, an in ((250, 60, 1.2), (60, 330, 0.4), (330, 220, 2.2), (470, 480, 1.0)):       # Risse
        p = [(x, y)]
        for k in range(6):
            an += rng.normal(0, 0.55)
            p.append((p[-1][0] + 13 * math.cos(an), p[-1][1] + 13 * math.sin(an)))
        d.line(p, 5.0, -0.30)
    return r + d.arr(), (ids >= 0) * 0.55, b


def motiv(shapes, amp=0.10, ink=4.0, bevel=12, field=None):
    """Bunte Zeichen auf ruhigem Grund: Zeichen in Zweitfarbe, mit Tuscherand und Glanz"""
    r, b, ids, dist = cells(shapes, 0.0, bevel, ink, 0.24, 0.16)
    base = 0.5 + flecken(amp)
    on = ids >= 0
    out = edt(~np.pad(on, 60, mode='wrap'))[60:-60, 60:-60] / S
    base *= 1 - 0.42 * np.exp(-(np.clip(out - 1, 0, None) / 6.0) ** 2) * (out > 0)       # Schlagschatten rundum
    return np.where(on, r + 0.05, base), gf(on.astype(float), 1.0, mode='wrap'), np.where(on, b, 0.5)


def stern(cx, cy, R, rot, inner=0.50, n=5):
    p = []
    for i in range(n * 2):
        a = rot + math.pi * i / n
        q = R if i % 2 == 0 else R * inner
        p.append((cx + math.cos(a) * q, cy + math.sin(a) * q))
    p = np.array(p)
    return smooth(np.repeat(p, 2, 0), 2)


def kreis(cx, cy, R, wob=0.03):
    t = np.linspace(0, 2 * np.pi, 40, endpoint=False)
    f = rng.uniform(0, 6, 2)
    q = R * (1 + wob * np.sin(2 * t + f[0]) + wob * np.sin(3 * t + f[1]))
    return np.stack([cx + np.cos(t) * q, cy + np.sin(t) * q], 1)


def streu(radii, gap=8, tries=6000):
    out = []
    for R in radii:
        for _ in range(tries):
            x, y = rng.uniform(0, N, 2)
            if all(math.hypot((x - a + N / 2) % N - N / 2, (y - b + N / 2) % N - N / 2) > R + r + gap for a, b, r in out):
                out.append((x, y, R))
                break
    return out


def sterne():
    s = [stern(x, y, r, rng.uniform(0, 6.28)) for x, y, r in streu([54] * 6 + [34] * 7 + [18] * 12, 8)]
    return motiv(s, 0.12, 4.5, 15)


def punkte():
    return motiv([kreis(x, y, r) for x, y, r in streu([46] * 7 + [30] * 9 + [15] * 14, 10)], 0.12, 4.0, 18)


def kringel():
    sh = []
    for x, y, r in streu([82] * 5 + [48] * 6 + [24] * 7, 6):
        ph = rng.uniform(0, 6.28)
        di = rng.choice([-1, 1])
        t = np.linspace(0.12, 1, 90)
        an = ph + di * t * 2 * np.pi * (2.1 if r > 40 else 1.5)
        w = r * 0.135 * np.sin(np.pi * np.clip(t * 0.93 + 0.05, 0, 1)) ** 0.5
        p = np.stack([x + np.cos(an) * r * t, y + np.sin(an) * r * t], 1)
        n = np.stack([np.cos(an), np.sin(an)], 1)
        sh.append(np.concatenate([p + n * w[:, None], (p - n * w[:, None])[::-1]]))
    return motiv(sh, 0.12, 3.4, 9)


def rauten():
    n = 4
    s = N / n
    sh, col = [], []
    for j in range(n * 2):
        for i in range(n):
            cx = (i + 0.5 * (j % 2)) * s
            cy = j * s / 2
            sh.append(wobble([(cx, cy - s / 2), (cx + s / 2, cy), (cx, cy + s / 2), (cx - s / 2, cy)], 1.3, 5))
            col.append((j % 2))
    r, b, ids, dist = cells(sh, 0.0, 15, 3.6, 0.22, 0.20)
    g = np.array(col)[np.clip(ids, 0, None)].astype(float)
    k = Bild(0)
    for j in range(n):
        for i in range(n):
            pass
    r = r + flecken(0.06)
    return r, gf(g, 1.0, mode='wrap'), b


def zacken():
    """breite Wellenbänder"""
    n = 6
    h = N / n
    yy, xx = np.mgrid[0:M, 0:M] / S
    wv = yy + 15 * np.sin(xx / N * 2 * np.pi * 4) + 4 * np.sin(xx / N * 2 * np.pi * 2 + 1)
    u = wv / h
    band = np.floor(u) % n
    f = u - np.floor(u)
    d = np.minimum(f, 1 - f) * h
    k = np.clip((d - 0.6) / 4.2, 0, 1)
    r = 0.5 + 0.16 * np.exp(-((f * h - 13) / 5) ** 2) - 0.12 * np.exp(-(((1 - f) * h - 9) / 7) ** 2) + flecken(0.06)
    r = 0.18 + (r - 0.18) * k
    rnd = rng.permutation(np.linspace(0.05, 0.95, n))
    return r, gf((band % 2).astype(float), 1.0, mode='wrap'), rnd[band.astype(int)]


def flicken():
    """Flickendecke mit Naht"""
    n = 4
    s = N / n
    pts = {(i, j): (i * s + rng.normal(0, 9), j * s + rng.normal(0, 9)) for i in range(n) for j in range(n)}
    g = lambda i, j: (pts[(i % n, j % n)][0] + (i // n) * N, pts[(i % n, j % n)][1] + (j // n) * N)
    sh, col = [], []
    for j in range(n):
        for i in range(n):
            sh.append(wobble([g(i, j), g(i + 1, j), g(i + 1, j + 1), g(i, j + 1)], 1.5, 6))
            col.append((i + j) % 2)
    r, b, ids, dist = cells(sh, 0.0, 20, 4.0, 0.22, 0.20)
    yy, xx = np.mgrid[0:M, 0:M] / S
    seam = np.exp(-((dist - 11) / 1.9) ** 2) * (np.sin((xx + yy) * 0.42) > -0.1)
    r += 0.30 * seam + flecken(0.09)
    return r, gf(np.array(col)[np.clip(ids, 0, None)].astype(float), 1.0, mode='wrap') * 0.8, b


def blech():
    """Tafeln mit Nieten und schrägem Glanz"""
    n = 3
    s = N / n
    sh = []
    for j in range(n):
        for i in range(n):
            x, y = i * s, j * s
            sh.append(smooth(wobble([(x + 3, y + 3), (x + s - 3, y + 3), (x + s - 3, y + s - 3), (x + 3, y + s - 3)], 0.8, 3), 1))
    r, b, ids, dist = cells(sh, 0.0, 14, 4.2, 0.26, 0.15)
    d = Bild(0)
    t = np.linspace(0, 2 * np.pi, 20)
    for j in range(n):
        for i in range(n):
            x, y = i * s, j * s
            for e, w in ((0.30, 20), (0.50, 8)):
                d.poly([(x + s * e, y + 14), (x + s * e + w, y + 14), (x + 14 + w * 0.3, y + s * e + w), (x + 14, y + s * e)], 0.17)
            for px in (22, s - 22):
                for py in (22, s - 22):
                    d.poly(np.stack([x + px + np.cos(t) * 9, y + py + np.sin(t) * 9], 1), -0.30)
                    d.poly(np.stack([x + px + np.cos(t) * 6.6, y + py + np.sin(t) * 6.6], 1), 0.04)
                    d.poly(np.stack([x + px - 2 + np.cos(t) * 2.7, y + py - 2 + np.sin(t) * 2.7], 1), 0.36)
    return r + d.arr() + flecken(0.05), np.zeros((M, M)), b


def blaetter():
    """dicht gelegte Blätter, die obersten hell"""
    r = np.full((M, M), 0.22)
    b = np.full((M, M), 0.5)
    im, ib = Bild(0.20), Bild(0.5)
    k = 620
    for i in range(k):
        x, y = rng.uniform(0, N, 2)
        an = rng.uniform(0, 6.28)
        l = rng.uniform(46, 72)
        w = l * 0.27
        t = np.linspace(0, 1, 18)
        pr = np.sin(np.pi * t ** 0.8) ** 0.8 * w
        X = (t - 0.5) * l
        rot = np.array([[math.cos(an), math.sin(an)], [-math.sin(an), math.cos(an)]])
        f = lambda u, v, s=1.0: np.stack([u * s, v * s], 1) @ rot + [x, y]
        o = np.concatenate([f(X * 1.08, pr + 3.0), f(X * 1.08, -pr - 3.0)[::-1]])
        c = 0.36 + 0.24 * i / k + rng.normal(0, 0.03)
        im.poly(o, 0.14)
        im.poly(np.concatenate([f(X, pr), f(X, pr * 0)[::-1]]), c + 0.10)
        im.poly(np.concatenate([f(X, -pr), f(X, pr * 0)[::-1]]), c - 0.02)
        im.line(f(X * 0.9, pr * 0), 3.0, c + 0.22)
        ib.poly(o, rng.uniform(0.05, 0.95))
    return im.arr(), np.zeros((M, M)), ib.arr()


def boden():
    """assets/tex/boden.webp: R gemalte Halme, G Wiese warm/kühl, B gemalte Pflastersteine (4 x 4 m), A Zufall je Stein"""
    im = Bild(0.30)
    k = 2600
    for i in range(k):
        x, y = rng.uniform(0, N, 2)
        an = -math.pi / 2 + rng.normal(0, 0.55) + 0.5 * math.sin(x / N * 2 * math.pi)
        for b in (-0.45, 0.0, 0.45):                 # Büschel aus drei Halmen
            a = an + b + rng.normal(0, 0.1)
            l = rng.uniform(24, 40) * (1.0 if b == 0 else 0.78)
            w = rng.uniform(4.0, 5.6)
            c = float(np.clip(0.36 + 0.30 * i / k + rng.normal(0, 0.045), 0, 1))
            t = np.linspace(0, 1, 9)
            cx = x + np.cos(a) * l * t + b * 14 * t * t
            cy = y + np.sin(a) * l * t
            n = np.array([-math.sin(a), math.cos(a)])
            h = (1 - t) ** 0.8 * w
            L = np.stack([cx, cy], 1)
            for e, v in ((1.5, c - 0.17), (0.0, c)):
                o = (h + e)[:, None] * n
                im.poly(np.concatenate([L + o, (L - o)[::-1]]), v)
            im.line(L - n * (h * 0.3)[:, None], 1.8, c + 0.13)
    g = im.arr()
    g = g - (gf(g, 40 * S, mode='wrap') - 0.5) * 0.7
    warm = norm(noise(44) * 0.6 + noise(15) * 0.4)
    rows = 6
    h = N / rows
    sh = []
    for j in range(rows):
        m = 5
        w = rng.uniform(0.74, 1.26, m)
        w = w / w.sum() * N
        x = rng.uniform(0, N)
        for i in range(m):
            t = rng.normal(0, 3.2, 8)
            q = [(x + 4 + t[0], j * h + 4 + t[1]), (x + w[i] - 4 + t[2], j * h + 4 + t[3]), (x + w[i] - 4 + t[4], j * h + h - 4 + t[5]), (x + 4 + t[6], j * h + h - 4 + t[7])]
            sh.append(smooth(wobble(q, 1.5, 2), 3))
            x += w[i]
    r, b, ids, dist = cells(sh, 0.0, 15, 4.2, 0.26, 0.20)
    d = Bild(0)
    for i in range(70):
        x, y = rng.uniform(0, N, 2)
        l = rng.uniform(7, 18)
        d.line([(x + l * t, y + 3 * np.sin(t * 4 + i)) for t in np.linspace(0, 1, 8)], rng.uniform(2.5, 4.5), rng.choice([-0.10, 0.12]))
    r = np.where(ids < 0, 0.24, r + d.arr() * np.clip((dist - 6) / 4, 0, 1))
    near = edt(np.pad(ids < 0, 60, mode='wrap'), return_indices=True)       # Zufallszahl bis in die Fuge ziehen
    yy, xx = near[1]
    b = np.pad(b, 60, mode='wrap')[yy, xx][60:-60, 60:-60]
    f = lambda a: np.clip(a, 0, 1).reshape(N, S, N, S).mean((1, 3))
    q = lambda a, l: (np.round(f(a) * l) / l * 255).round().astype('u1')
    a = np.stack([q(g, 42), q(warm, 24), q(r, 42), b[::S, ::S].__mul__(255).round().astype('u1')], -1)
    Image.fromarray(a, 'RGBA').save('assets/tex/boden.webp', lossless=True, quality=100, method=6, exact=True)
    Image.fromarray(np.concatenate([a[..., i] for i in range(4)], 1)).save('/tmp/s/boden_k.png')


def pinsel():
    """nur weiche Pinselstriche, für Weiß und Creme"""
    return 0.5 + flecken(0.16), np.zeros((M, M)), np.full((M, M), 0.5)


def waffel():
    n = 5
    s = N / n
    sh = [smooth(wobble([(i * s + 5, j * s + 5), (i * s + s - 5, j * s + 5), (i * s + s - 5, j * s + s - 5), (i * s + 5, j * s + s - 5)], 1.2, 3), 2) for j in range(n) for i in range(n)]
    r, b, ids, dist = cells(sh, 0.0, 20, 5.0, -0.30, 0.22)
    return np.where(ids < 0, 0.62, r - 0.05) + flecken(0.05), np.zeros((M, M)), b


def wolle():
    """Löckchen wie gemalte Zuckerwatte oder Fell"""
    d = Bild(0)
    for x, y, R in streu([44] * 16 + [30] * 26 + [20] * 30, -8):
        a0 = rng.uniform(0, 6.28)
        di = rng.choice([-1, 1])
        t = np.linspace(0, 1, 30)
        q = R * (0.28 + 0.62 * t)
        an = a0 + di * t * 4.1
        p = np.stack([x + np.cos(an) * q, y + np.sin(an) * q], 1)
        d.line(p + [1.6, 2.2], 7.5, -0.17)
        d.line(p, 5.0, 0.20)
    return 0.5 + d.arr() + flecken(0.10), np.zeros((M, M)), np.full((M, M), 0.5)


def konfetti():
    sh = []
    for x, y, r in streu([26] * 14 + [19] * 26 + [12] * 30, 7):
        a = rng.uniform(0, 6.28)
        k = rng.integers(0, 4)
        if k == 0: sh.append(stern(x, y, r, a))
        elif k == 1: sh.append(kreis(x, y, r * 0.8))
        else:
            e = np.array([[-1, -0.42], [1, -0.42], [1, 0.42], [-1, 0.42]]) * r
            sh.append(smooth(wobble(e @ np.array([[math.cos(a), math.sin(a)], [-math.sin(a), math.cos(a)]]) + [x, y], 0.8, 3), 1))
    return motiv(sh, 0.10, 3.2, 8)


def strick():
    """grobe Strickmaschen: lauter kleine V"""
    n, k = 8, 11
    w, h = N / n, N / k
    d = Bild(0.24)
    for j in range(k + 1, -2, -1):
        for i in range(n):
            x, y = (i + 0.5) * w, j * h
            c = 0.52 + rng.normal(0, 0.035)
            for s_ in (-1, 1):
                t = np.linspace(0, 1, 14)
                px = x + s_ * (w * 0.05 + w * 0.36 * t ** 0.9)
                py = y + h * 0.95 - h * 1.35 * t
                L = np.stack([px, py], 1)
                d.line(L, 23, 0.20)
                d.line(L, 18, c - (0.05 if s_ > 0 else 0.0))
                d.line(L[3:11] + [-3.2, -1.0], 5, c + 0.20)
    return d.arr() + flecken(0.05), np.zeros((M, M)), np.full((M, M), 0.5)


def jeans():
    """Köper mit ausgewaschenen Stellen und doppelter Naht"""
    yy, xx = np.mgrid[0:M, 0:M] / S
    tw = np.sin((xx + yy) / N * 2 * np.pi * 44) * 0.5 + 0.5
    r = 0.44 + 0.12 * tw + (noise(60) - 0.5) * 0.34 + (noise(3.0) - 0.5) * 0.10
    d = Bild(0)
    for x in (128, 384):
        d.poly([(x - 3, 0), (x + 3, 0), (x + 3, N), (x - 3, N)], -0.22)
        for y in range(0, N, 32):
            for o in (-13, 13):
                d.line([(x + o, y + 4 + t) for t in np.linspace(0, 20, 6)], 6, 0.42)
    return r + d.arr(), np.zeros((M, M)), np.full((M, M), 0.5)


def haar():
    """gemalte Strähnen von oben nach unten"""
    d = Bild(0.34)
    for i in range(420):
        x, y = rng.uniform(0, N, 2)
        l = rng.uniform(150, 330)
        a, f = rng.uniform(6, 20), rng.uniform(0, 6.28)
        t = np.linspace(0, 1, 26)
        px = x + a * np.sin(t * 3.4 + f) + 10 * math.sin(x / N * 6.28)
        L = np.stack([px, y + l * t], 1)
        w = rng.uniform(11, 24)
        c = float(np.clip(0.33 + 0.26 * i / 420 + rng.normal(0, 0.05), 0.2, 0.75))
        d.line(L + [w * 0.16, 1], w + 4.5, c - 0.20)
        d.line(L, w, c)
        d.line(L[5:20] - [w * 0.16, 0], w * 0.26, c + 0.20)
    return d.arr(), np.zeros((M, M)), np.full((M, M), 0.5)


def stroh():
    """geflochtene Hüte"""
    n = 12
    s = N / n
    d = Bild(0.24)
    for j in range(n):
        for i in range(n):
            x, y = (i + 0.5) * s, (j + 0.5) * s
            an = 0.72 if (i + j) % 2 else -0.72
            for o in (-0.27, 0.0, 0.27):
                u = np.array([math.cos(an), math.sin(an)])
                v = np.array([-u[1], u[0]])
                L = np.array([x, y]) + v * o * s + u * np.linspace(-0.62, 0.62, 10)[:, None] * s
                c = 0.50 + rng.normal(0, 0.06)
                d.line(L, 12.5, c - 0.22)
                d.line(L, 9.5, c)
                d.line(L[2:8] - v * 1.8, 3, c + 0.18)
    return d.arr() + flecken(0.06), np.zeros((M, M)), np.full((M, M), 0.5)


def main():
    sheet = np.zeros((5 * N, 4 * N, 3), 'u1')
    for i, n in enumerate(NAMES):
        r, g, b = globals()[n]()
        f = lambda a: np.clip(a, 0, 1).reshape(N, S, N, S).mean((1, 3))
        q = lambda a, l: np.round(f(a) * l) / l * 255
        t = np.stack([q(r, 42), q(g, 16), q(b, 24)], -1).round().astype('u1')
        y, x = divmod(i, 4)
        sheet[y * N:(y + 1) * N, x * N:(x + 1) * N] = t
    im = Image.fromarray(sheet, 'RGB')
    im.save('assets/tex/bunt.webp', lossless=True, quality=100, method=6)
    im.getchannel('R').save('/tmp/s/bunt_r.png')
    im.save('/tmp/s/bunt.png')


main()
boden()

"""Procedural pictures for the C64 demos: every renderer returns img[y][x] = (r, g, b), 160 x h.

The palettes are made of real C64 colours, so that the converter has good colours to pick from.
"""
import math
import random
from c64gfx import PAL, ramp, blank

RAMPS = {
    'fire': [0, 9, 8, 2, 10, 7, 1],
    'ice': [0, 6, 14, 3, 1],
    'toxic': [0, 11, 5, 13, 7, 1],
    'sunset': [0, 6, 4, 2, 10, 8, 7, 1],
    'violet': [0, 6, 4, 14, 10, 15, 1],
    'mono': [0, 11, 12, 15, 1],
    'sea': [0, 6, 14, 3, 13, 1],
    'gold': [0, 9, 8, 7, 1],
    'rose': [0, 2, 4, 10, 15, 1],
    'forest': [0, 9, 5, 13, 7],
    'candy': [6, 14, 4, 10, 2, 7, 1],
    'earth': [0, 9, 8, 5, 12, 15],
    'neon': [0, 6, 14, 3, 5, 7, 1],
    'blood': [0, 2, 10, 15, 1],
    'dusk': [0, 11, 6, 4, 10, 1],
}


def rstops(name):
    return [PAL[i] for i in RAMPS[name]]


def pick_ramp(r):
    return r.choice(list(RAMPS))


# ------------------------------------------------------------------ fractals

MANDEL_VIEWS = [
    (-0.75, 0.0, 3.2), (-0.7435, 0.1314, 0.012), (-0.1015, 0.9563, 0.05), (-1.25066, 0.02012, 0.0025),
    (-0.5, 0.0, 2.6), (0.28, 0.008, 0.06), (-1.7497, 0.0, 0.03), (-0.16, 1.0405, 0.026),
    (-0.8, 0.156, 0.1), (-0.743643887, 0.131825904, 0.0006), (0.3, 0.5, 0.35), (-1.401155, 0.0, 0.01),
    (-0.235125, 0.827215, 0.004), (-0.77568377, 0.13646737, 0.0008), (-1.94, 0.0, 0.04), (0.36, 0.1, 0.08),
]


def mandelbrot(seed, w=160, h=200):
    r = random.Random(seed)
    cx, cy, size = MANDEL_VIEWS[seed % len(MANDEL_VIEWS)]
    stops = rstops(pick_ramp(r))
    maxit = 90 if size > 0.01 else 140
    aspect = w * 0.5 / h  # the pixels are twice as tall as wide
    img = blank(w, h)
    cyc = r.choice([1.0, 2.0, 3.0])
    for y in range(h):
        ci = cy + (y / h - 0.5) * size
        for x in range(w):
            cr = cx + (x / w - 0.5) * size * 1.6
            zr = zi = 0.0
            n = 0
            while n < maxit:
                zr2, zi2 = zr * zr, zi * zi
                if zr2 + zi2 > 256:
                    break
                zi = 2 * zr * zi + ci
                zr = zr2 - zi2 + cr
                n += 1
            if n >= maxit:
                img[y][x] = (0, 0, 0)
            else:
                m = n + 1 - math.log(math.log(math.sqrt(zr * zr + zi * zi))) / math.log(2)
                img[y][x] = ramp(stops, (math.sin(m * 0.12 * cyc) * 0.5 + 0.5))
    return img


JULIA_C = [(-0.8, 0.156), (0.285, 0.01), (-0.4, 0.6), (-0.70176, -0.3842), (0.355, 0.355), (-0.54, 0.54), (0.37, -0.1),
           (-0.123, 0.745), (-0.75, 0.11), (0.0, 0.8), (-1.476, 0.0), (-0.1, 0.651)]


def julia(seed, w=160, h=200):
    r = random.Random(seed)
    cr, ci = JULIA_C[seed % len(JULIA_C)]
    stops = rstops(pick_ramp(r))
    img = blank(w, h)
    zoom = r.choice([1.0, 1.0, 0.7, 0.5])
    for y in range(h):
        for x in range(w):
            zr = (x / w - 0.5) * 3.4 * zoom
            zi = (y / h - 0.5) * 2.5 * zoom
            n = 0
            while n < 70 and zr * zr + zi * zi < 16:
                zr, zi = zr * zr - zi * zi + cr, 2 * zr * zi + ci
                n += 1
            img[y][x] = (0, 0, 0) if n >= 70 else ramp(stops, (n % 24) / 24.0 if seed % 2 else min(1, n / 40.0))
    return img


def burning_ship(seed, w=160, h=200):
    r = random.Random(seed)
    stops = rstops(pick_ramp(r))
    views = [(-1.75, -0.04, 0.12), (-1.62, -0.03, 0.04), (-0.5, -0.5, 3.0), (-1.86, -0.0, 0.02)]
    cx, cy, size = views[seed % len(views)]
    img = blank(w, h)
    for y in range(h):
        for x in range(w):
            cr = cx + (x / w - 0.5) * size * 1.6
            ci = cy + (y / h - 0.5) * size
            zr = zi = 0.0
            n = 0
            while n < 80 and zr * zr + zi * zi < 16:
                zr, zi = zr * zr - zi * zi + cr, 2 * abs(zr * zi) + ci
                n += 1
            img[y][x] = (0, 0, 0) if n >= 80 else ramp(stops, (n % 30) / 30.0)
    return img


def newton(seed, w=160, h=200):
    r = random.Random(seed)
    deg = 3 + seed % 3
    roots = [(math.cos(2 * math.pi * k / deg), math.sin(2 * math.pi * k / deg)) for k in range(deg)]
    cols = [PAL[c] for c in r.sample([2, 5, 6, 7, 3, 4, 14, 10], deg)]
    img = blank(w, h)
    for y in range(h):
        for x in range(w):
            z = complex((x / w - 0.5) * 3.2, (y / h - 0.5) * 2.4)
            n = 0
            while n < 30:
                zp = z ** (deg - 1)
                if abs(zp) < 1e-9:
                    break
                z2 = z - (zp * z - 1) / (deg * zp)
                if abs(z2 - z) < 1e-4:
                    z = z2
                    break
                z = z2
                n += 1
            k = min(range(deg), key=lambda i: abs(z - complex(*roots[i])))
            f = max(0.25, 1 - n / 22.0)
            c = cols[k]
            img[y][x] = (c[0] * f, c[1] * f, c[2] * f)
    return img


# ------------------------------------------------------------------ fields

def plasma(seed, w=160, h=200):
    r = random.Random(seed)
    stops = rstops(pick_ramp(r))
    k = [(r.uniform(0.02, 0.12), r.uniform(0.02, 0.12), r.uniform(0, 6.28)) for _ in range(5)]
    rad = [(r.uniform(0.02, 0.1), r.uniform(0, 100), r.uniform(0, 100)) for _ in range(2)]
    img = blank(w, h)
    for y in range(h):
        for x in range(w):
            xx, yy = x * 2, y
            v = 0.0
            for a, b, p in k[:3]:
                v += math.sin(xx * a + yy * b + p)
            v += math.sin(math.hypot(xx - rad[0][1], yy - rad[0][2]) * rad[0][0])
            v += math.sin(math.hypot(xx - 160 - rad[1][1], yy - 100) * rad[1][0] + k[3][2])
            img[y][x] = ramp(stops, (v / 10.0 + 0.5) % 1.0 if seed % 3 == 0 else (math.sin(v * 0.9) * 0.5 + 0.5))
    return img


def warp(seed, w=160, h=200):
    """domain warped noise, like marble or smoke"""
    r = random.Random(seed)
    stops = rstops(pick_ramp(r))
    pa = [r.uniform(0, 6.28) for _ in range(6)]
    f = r.uniform(0.9, 1.6)
    img = blank(w, h)
    for y in range(h):
        for x in range(w):
            u, v = x / w * 3.0 * f, y / h * 3.0 * f
            for _ in range(3):
                u, v = u + 0.5 * math.sin(v * 2.1 + pa[0]) + 0.25 * math.sin(v * 4.3 + pa[1]), v + 0.5 * math.sin(u * 1.9 + pa[2]) + 0.25 * math.sin(u * 4.1 + pa[3])
            t = math.sin(u * 3.0 + v * 2.0 + pa[4]) * 0.5 + 0.5
            img[y][x] = ramp(stops, t)
    return img


def rings(seed, w=160, h=200):
    """moire of ring patterns from two or three centres"""
    r = random.Random(seed)
    stops = rstops(pick_ramp(r))
    cs = [(r.uniform(20, 140), r.uniform(30, h - 30), r.uniform(0.25, 0.7)) for _ in range(r.choice([2, 3]))]
    img = blank(w, h)
    for y in range(h):
        for x in range(w):
            v = 0.0
            for cx, cy, f in cs:
                v += math.sin(math.hypot((x - cx) * 2, y - cy) * f)
            img[y][x] = ramp(stops, (v / (2 * len(cs)) + 0.5))
    return img


def metaballs(seed, w=160, h=200):
    r = random.Random(seed)
    stops = rstops(pick_ramp(r))
    balls = [(r.uniform(25, 135), r.uniform(30, h - 30), r.uniform(14, 34)) for _ in range(r.randint(4, 8))]
    img = blank(w, h)
    for y in range(h):
        for x in range(w):
            f = 0.0
            for bx, by, br in balls:
                d2 = ((x - bx) * 2) ** 2 + (y - by) ** 2 + 1
                f += br * br * 2 / d2
            img[y][x] = ramp(stops, min(1.0, f / 6.0) if f < 6 else 1.0) if f > 0.6 else (0, 0, 0)
    return img


def voronoi(seed, w=160, h=200):
    r = random.Random(seed)
    stops = rstops(pick_ramp(r))
    n = r.randint(10, 28)
    pts = [(r.uniform(0, w), r.uniform(0, h), r.random()) for _ in range(n)]
    img = blank(w, h)
    for y in range(h):
        for x in range(w):
            d1 = d2 = 1e9
            c = 0
            for px, py, pc in pts:
                d = ((x - px) * 2) ** 2 + (y - py) ** 2
                if d < d1:
                    d2, d1, c = d1, d, pc
                elif d < d2:
                    d2 = d
            edge = math.sqrt(d2) - math.sqrt(d1)
            v = ramp(stops, c * 0.85 + 0.1)
            f = min(1.0, edge / 7.0)
            img[y][x] = (v[0] * f, v[1] * f, v[2] * f)
    return img


def checker_tunnel(seed, w=160, h=200):
    r = random.Random(seed)
    stops = rstops(pick_ramp(r))
    sides = r.choice([4, 6, 8, 12])
    img = blank(w, h)
    for y in range(h):
        for x in range(w):
            dx, dy = (x - 80) * 2, (y - h / 2)
            d = math.hypot(dx, dy) + 0.01
            a = math.atan2(dy, dx)
            u = 80.0 / d
            v = a * sides / (2 * math.pi)
            ck = (int(u * 2) + int(v + 100)) & 1
            t = min(1.0, d / 130.0)
            base = ramp(stops, 0.25 + 0.7 * ck) if True else (0, 0, 0)
            f = min(1.0, d / 28.0)
            img[y][x] = (base[0] * f, base[1] * f, base[2] * f)
    return img


def attractor(seed, w=160, h=200):
    """Clifford and de Jong strange attractors as density plots"""
    r = random.Random(seed)
    stops = rstops(pick_ramp(r))
    kind = seed % 2

    def step(a, b, c, d, x, y):
        if kind:
            return math.sin(a * y) + c * math.cos(a * x), math.sin(b * x) + d * math.cos(b * y)
        return math.sin(a * y) - math.cos(b * x), math.sin(c * x) - math.cos(d * y)

    for _ in range(4000):
        a, b, c, d = [r.uniform(-2.4, 2.4) for _ in range(4)]
        x = y = 0.1
        for i in range(100):
            x, y = step(a, b, c, d, x, y)
        pts = []
        for i in range(2500):
            x, y = step(a, b, c, d, x, y)
            pts.append((x, y))
        x0 = min(p[0] for p in pts); x1 = max(p[0] for p in pts)
        y0 = min(p[1] for p in pts); y1 = max(p[1] for p in pts)
        if x1 - x0 < 1.0 or y1 - y0 < 1.0:
            continue
        cells = {(int((p[0] - x0) / (x1 - x0) * 19.99), int((p[1] - y0) / (y1 - y0) * 19.99)) for p in pts}
        if len(cells) > 120:
            break
    pts = []
    for i in range(150000):
        x, y = step(a, b, c, d, x, y)
        pts.append((x, y))
    x0 = min(p[0] for p in pts); x1 = max(p[0] for p in pts)
    y0 = min(p[1] for p in pts); y1 = max(p[1] for p in pts)
    hist = [[0] * w for _ in range(h)]
    for px, py in pts:
        ix = int((px - x0) / (x1 - x0 + 1e-9) * (w - 1))
        iy = int((py - y0) / (y1 - y0 + 1e-9) * (h - 1))
        hist[iy][ix] += 1
    mx = max(max(row) for row in hist) or 1
    img = blank(w, h)
    for yy in range(h):
        for xx in range(w):
            v = hist[yy][xx]
            if v:
                img[yy][xx] = ramp(stops, 0.22 + 0.8 * (math.log(1 + v) / math.log(1 + mx)) ** 0.7)
    return img


def rose(seed, w=160, h=200):
    """layered rose curves and spirographs, drawn with glow"""
    r = random.Random(seed)
    stops = rstops(pick_ramp(r))
    glow = [[0.0] * w for _ in range(h)]
    layers = r.randint(2, 4)
    for L in range(layers):
        k = r.choice([2, 3, 4, 5, 6, 7, 8, 9]) + r.choice([0, 0.5])
        rad = h * (0.46 - L * 0.07) * r.uniform(0.8, 1.0)
        wob = r.uniform(0, 1.5)
        for i in range(6000):
            t = i / 6000 * math.pi * 2 * (2 if k % 1 else 1)
            rr = rad * (math.cos(k * t) * 0.7 + 0.3 + wob * 0.0)
            px = w / 2 + math.cos(t) * rr / 2
            py = h / 2 + math.sin(t) * rr
            ix, iy = int(px), int(py)
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    if 0 <= ix + dx < w and 0 <= iy + dy < h:
                        glow[iy + dy][ix + dx] += (0.30 if dx or dy else 0.7) * (1 + L * 0.3)
    img = blank(w, h)
    for y in range(h):
        for x in range(w):
            v = glow[y][x]
            if v > 0:
                img[y][x] = ramp(stops, min(1.0, math.log(1 + v * 2) / 3.0))
    return img


# ------------------------------------------------------------------ scenes

def raytrace(seed, w=160, h=200):
    """spheres over a checkered floor with a mirror shine"""
    r = random.Random(seed)
    sky_top = PAL[r.choice([6, 0, 14, 4])]
    sky_hor = PAL[r.choice([14, 3, 10, 7, 13])]
    c1 = PAL[r.choice([1, 15, 7])]
    c2 = PAL[r.choice([11, 6, 2, 9, 4, 0])]
    n = r.randint(2, 4)
    spheres = []
    for i in range(n):
        x = r.uniform(-2.2, 2.2)
        z = r.uniform(3.2, 7.0)
        rad = r.uniform(0.6, 1.1)
        spheres.append((x, -1 + rad, z, rad, PAL[r.choice([2, 5, 6, 7, 3, 4, 10, 13, 14, 1, 8])], r.uniform(0.15, 0.55)))
    light = (-0.5, 0.8, -0.4)
    ll = math.sqrt(sum(c * c for c in light))
    light = tuple(c / ll for c in light)
    cam_y = 0.3

    def trace(ox, oy, oz, dx, dy, dz, depth):
        best, bi = 1e9, -1
        for i, (sx, sy, sz, sr, col, refl) in enumerate(spheres):
            lx, ly, lz = ox - sx, oy - sy, oz - sz
            b = lx * dx + ly * dy + lz * dz
            c = lx * lx + ly * ly + lz * lz - sr * sr
            disc = b * b - c
            if disc > 0:
                t = -b - math.sqrt(disc)
                if 0.001 < t < best:
                    best, bi = t, i
        floor_t = 1e9
        if dy < -1e-6:
            floor_t = (-1 - oy) / dy
        if bi >= 0 and best < floor_t:
            sx, sy, sz, sr, col, refl = spheres[bi]
            px, py, pz = ox + dx * best, oy + dy * best, oz + dz * best
            nx, ny, nz = (px - sx) / sr, (py - sy) / sr, (pz - sz) / sr
            diff = max(0.0, nx * light[0] + ny * light[1] + nz * light[2])
            hx, hy, hz = light[0] - dx, light[1] - dy, light[2] - dz
            hl = math.sqrt(hx * hx + hy * hy + hz * hz)
            spec = max(0.0, (nx * hx + ny * hy + nz * hz) / hl) ** 24
            base = tuple(c * (0.22 + 0.78 * diff) + 255 * spec * 0.8 for c in col)
            if depth < 2 and refl > 0.2:
                dn = dx * nx + dy * ny + dz * nz
                rc = trace(px, py, pz, dx - 2 * dn * nx, dy - 2 * dn * ny, dz - 2 * dn * nz, depth + 1)
                base = tuple(base[i] * (1 - refl) + rc[i] * refl for i in range(3))
            return base
        if floor_t < 1e8:
            px, pz = ox + dx * floor_t, oz + dz * floor_t
            ck = (int(math.floor(px)) + int(math.floor(pz))) & 1
            col = c1 if ck else c2
            py = -1
            # shadow
            sh = 1.0
            for sx, sy, sz, sr, _, _ in spheres:
                lx, ly, lz = px - sx, py - sy, pz - sz
                b = lx * light[0] + ly * light[1] + lz * light[2]
                c = lx * lx + ly * ly + lz * lz - sr * sr
                if b * b - c > 0 and -b > 0:
                    sh = 0.45
            fade = max(0.0, 1 - floor_t / 26.0)
            col = tuple(col[i] * sh * (0.4 + 0.6 * fade) + sky_hor[i] * (1 - fade) * 0.5 for i in range(3))
            if depth < 2:
                dn = dy
                rc = trace(px, py, pz, dx, -dy, dz, depth + 1)
                col = tuple(col[i] * 0.82 + rc[i] * 0.18 for i in range(3))
            return col
        t = max(0.0, min(1.0, dy * 1.6 + 0.1))
        return tuple(sky_hor[i] * (1 - t) + sky_top[i] * t for i in range(3))

    img = blank(w, h)
    for y in range(h):
        for x in range(w):
            dx = (x - w / 2) / (w / 2) * 1.0
            dy = -(y - h / 2) / (h / 2) * 0.62 + 0.0
            dz = 1.0
            l = math.sqrt(dx * dx + dy * dy + dz * dz)
            img[y][x] = trace(0, cam_y, 0, dx / l, dy / l, dz / l, 0)
    return img


def synthwave(seed, w=160, h=200):
    """a sun, mountains and a perspective grid"""
    r = random.Random(seed)
    sky = [PAL[c] for c in r.choice([[0, 6, 4, 2, 10], [0, 6, 4, 14, 3], [0, 9, 2, 10, 7], [0, 11, 6, 14, 1], [0, 6, 5, 13, 7]])]
    grid = PAL[r.choice([3, 4, 10, 13, 7, 14])]
    sun = [PAL[c] for c in r.choice([[7, 8, 2], [1, 7, 8], [3, 14, 6], [13, 5, 11], [10, 4, 6]])]
    hor = int(h * r.uniform(0.5, 0.62))
    sunr = r.uniform(26, 38)
    sx, sy = w * r.uniform(0.35, 0.65), hor - sunr * r.uniform(0.2, 0.9)
    pk = [r.uniform(0, 6.28) for _ in range(4)]
    img = blank(w, h)
    stars = {(r.randrange(w), r.randrange(int(hor * 0.7))) for _ in range(70)}
    for y in range(h):
        for x in range(w):
            if y < hor:
                t = y / hor
                c = ramp(sky, t * 0.95)
                d = math.hypot((x - sx) * 2, y - sy)
                if d < sunr:
                    band = (y - (sy - sunr)) / (2 * sunr)
                    gap = band > 0.55 and ((y // 3) % 3 == 0)
                    if not gap:
                        c = ramp(sun, band)
                elif d < sunr * 1.9:
                    f = (1 - (d - sunr) / (sunr * 0.9)) * 0.35
                    c = tuple(c[i] * (1 - f) + sun[0][i] * f for i in range(3))
                if (x, y) in stars:
                    c = (255, 255, 255)
                ridge = hor - 6 - 10 * (math.sin(x * 0.07 + pk[0]) * 0.6 + math.sin(x * 0.17 + pk[1]) * 0.3 + math.sin(x * 0.31 + pk[2]) * 0.1 + 0.7)
                if y > ridge:
                    c = (12, 6, 30)
                    if abs(y - ridge) < 1.2:
                        c = grid
                img[y][x] = c
            else:
                dy = y - hor + 0.5
                z = 60.0 / dy
                xx = (x - w / 2) * 2 / dy * 0.5
                gl = abs((xx * 1.0) % 1.0 - 0.5) * 2
                gz = abs((z * 1.0 + 0.0) % 1.0 - 0.5) * 2
                line = max(0.0, 1 - min(gl, gz) * 9) if min(gl, gz) < 0.12 else 0
                fade = min(1.0, dy / 30.0)
                base = (8, 2, 24)
                img[y][x] = tuple(base[i] * (1 - line * fade) + grid[i] * line * fade for i in range(3))
    return img


def planet(seed, w=160, h=200):
    """a shaded planet with noise bands and a starry sky"""
    r = random.Random(seed)
    stops = rstops(pick_ramp(r))
    ph = [r.uniform(0, 6.28) for _ in range(6)]
    cx, cy = w / 2 + r.uniform(-20, 20), h / 2 + r.uniform(-20, 10)
    rad = r.uniform(34, 46)
    ring = r.random() < 0.5
    img = blank(w, h)
    lx, ly, lz = -0.6, -0.5, 0.62
    for y in range(h):
        for x in range(w):
            dx, dy = (x - cx) * 2 / (rad * 2), (y - cy) / rad
            d2 = dx * dx + dy * dy
            c = (0, 0, 0)
            if r.random() < 0.01 and d2 > 1:
                c = (200, 200, 220)
            if d2 < 1:
                z = math.sqrt(1 - d2)
                u = math.atan2(dx, z)
                v = math.asin(dy)
                n = (math.sin(v * 9 + math.sin(u * 3 + ph[0]) * 1.5 + ph[1]) * 0.5 + math.sin(v * 21 + u * 2 + ph[2]) * 0.25 + math.sin(u * 7 + v * 5 + ph[3]) * 0.25) * 0.5 + 0.5
                light = max(0.0, dx * lx + dy * ly + z * lz)
                col = ramp(stops, n)
                f = 0.08 + 0.92 * light
                c = tuple(col[i] * f for i in range(3))
            if ring:
                rd = math.hypot(dx * 0.5, (dy + 0.0) * 1.0 * 4.0)
                rr = math.hypot(dx, dy * 3.2)
                if 1.35 < rr < 2.0 and not (d2 < 1 and dy > -0.1 * 0):
                    if not (d2 < 1.0 and dy > 0.0):
                        s = 0.4 + 0.6 * (math.sin(rr * 30) * 0.5 + 0.5)
                        col = ramp(stops, 0.8)
                        c = tuple(col[i] * s for i in range(3))
            img[y][x] = c
    return img


def terrain(seed, w=160, h=200):
    """layered hills with light fog and a sky gradient"""
    r = random.Random(seed)
    sky = [PAL[c] for c in r.choice([[14, 3, 1], [6, 14, 7], [0, 6, 10, 7], [11, 12, 15], [9, 8, 7, 1], [0, 4, 10, 15]])]
    hill = [PAL[c] for c in r.choice([[0, 6], [0, 11], [0, 9], [0, 5], [0, 2]])]
    far = sky[len(sky) // 2]
    layers = r.randint(4, 6)
    ph = [[r.uniform(0, 6.28) for _ in range(3)] for _ in range(layers)]
    img = blank(w, h)
    for y in range(h):
        for x in range(w):
            t = y / h
            c = ramp(sky, t * 1.1)
            for L in range(layers):
                base = h * (0.35 + 0.1 * L)
                amp = 10 + 9 * L
                ridge = base - amp * (math.sin(x * (0.03 + 0.012 * L) + ph[L][0]) * 0.55 + math.sin(x * (0.09 + 0.01 * L) + ph[L][1]) * 0.3 + math.sin(x * 0.21 + ph[L][2]) * 0.15)
                if y > ridge:
                    k = L / (layers - 1.0)
                    shade = 0.15 + 0.85 * ((y - ridge) / 50.0 if y - ridge < 50 else 1.0) * 0.5
                    col = ramp(hill, 0.35 + 0.4 * (1 - k))
                    fog = 0.7 * (1 - k)
                    col = tuple(col[i] * (1 - fog) + far[i] * fog for i in range(3))
                    c = tuple(col[i] * (0.55 + 0.45 * k) for i in range(3))
            img[y][x] = c
    return img


def truchet(seed, w=160, h=200):
    r = random.Random(seed)
    stops = rstops(pick_ramp(r))
    cell = r.choice([16, 20, 24, 32])
    cw = cell // 2
    tiles = {}
    img = blank(w, h)
    for y in range(h):
        for x in range(w):
            tx, ty = x // cw, y // cell
            t = tiles.setdefault((tx, ty), r.random() < 0.5)
            u, v = (x % cw) / cw, (y % cell) / cell
            if t:
                d1 = abs(math.hypot(u, v) - 0.5)
                d2 = abs(math.hypot(1 - u, 1 - v) - 0.5)
            else:
                d1 = abs(math.hypot(1 - u, v) - 0.5)
                d2 = abs(math.hypot(u, 1 - v) - 0.5)
            d = min(d1, d2)
            val = max(0.0, 1 - d * 6)
            img[y][x] = ramp(stops, val)
    return img


def noise_clouds(seed, w=160, h=200):
    r = random.Random(seed)
    stops = rstops(pick_ramp(r))
    G = 24
    grid = [[r.random() for _ in range(G)] for _ in range(G)]

    def vn(x, y):
        xi, yi = int(x) % G, int(y) % G
        xf, yf = x - int(x), y - int(y)
        xf, yf = xf * xf * (3 - 2 * xf), yf * yf * (3 - 2 * yf)
        a = grid[yi][xi] * (1 - xf) + grid[yi][(xi + 1) % G] * xf
        b = grid[(yi + 1) % G][xi] * (1 - xf) + grid[(yi + 1) % G][(xi + 1) % G] * xf
        return a * (1 - yf) + b * yf

    sc = r.uniform(0.05, 0.1)
    img = blank(w, h)
    for y in range(h):
        for x in range(w):
            v = 0.0
            amp, f = 0.5, sc
            for o in range(5):
                v += amp * vn(x * 2 * f + o * 7, y * f + o * 3)
                amp *= 0.5
                f *= 2.0
            img[y][x] = ramp(stops, v * 1.25)
    return img


def sine_waves(seed, w=160, h=200):
    """stacked glowing sine waves (a bit like an oscilloscope)"""
    r = random.Random(seed)
    stops = rstops(pick_ramp(r))
    g = [[0.0] * w for _ in range(h)]
    n = r.randint(6, 12)
    for k in range(n):
        a1, a2, f1, f2, p1, p2 = r.uniform(10, 50), r.uniform(5, 25), r.uniform(0.03, 0.09), r.uniform(0.08, 0.25), r.uniform(0, 6), r.uniform(0, 6)
        y0 = h * (0.15 + 0.7 * k / (n - 1))
        for x in range(w):
            y = y0 + a1 * 0.4 * math.sin(x * f1 + p1) + a2 * 0.25 * math.sin(x * f2 + p2)
            for dy in range(-3, 4):
                iy = int(y) + dy
                if 0 <= iy < h:
                    g[iy][x] += max(0.0, 1 - abs(dy) / 3.2) * (0.5 + k / n)
    img = blank(w, h)
    for y in range(h):
        for x in range(w):
            v = g[y][x]
            if v > 0:
                img[y][x] = ramp(stops, min(1.0, v * 0.8))
    return img


def sphere_grid(seed, w=160, h=200):
    """a wire-framed shaded globe"""
    r = random.Random(seed)
    stops = rstops(pick_ramp(r))
    cx, cy, rad = w / 2, h / 2, h * 0.38
    lat = r.choice([8, 12, 16])
    lon = r.choice([12, 16, 24])
    tilt = r.uniform(0.2, 0.7)
    img = blank(w, h)
    for y in range(h):
        for x in range(w):
            dx, dy = (x - cx) * 2 / rad, (y - cy) / rad
            d2 = dx * dx + dy * dy
            if d2 < 1:
                z = math.sqrt(1 - d2)
                # rotate by tilt about x
                yy = dy * math.cos(tilt) - z * math.sin(tilt)
                zz = dy * math.sin(tilt) + z * math.cos(tilt)
                la = math.asin(max(-1, min(1, yy)))
                lo = math.atan2(dx, zz)
                gl = abs(((la * lat / math.pi) % 1) - 0.5)
                gn = abs(((lo * lon / (2 * math.pi)) % 1) - 0.5)
                line = 1.0 if min(gl, gn) > 0.46 else 0.0
                light = max(0.0, -dx * 0.5 - dy * 0.5 + z * 0.7)
                v = 0.15 + 0.5 * light + 0.35 * line
                img[y][x] = ramp(stops, min(1.0, v))
    return img


ART = {
    'mandelbrot': mandelbrot, 'julia': julia, 'ship': burning_ship, 'newton': newton, 'plasma': plasma, 'warp': warp,
    'rings': rings, 'metaballs': metaballs, 'voronoi': voronoi, 'tunnel': checker_tunnel, 'attractor': attractor,
    'rose': rose, 'raytrace': raytrace, 'synthwave': synthwave, 'planet': planet, 'terrain': terrain, 'truchet': truchet,
    'clouds': noise_clouds, 'waves': sine_waves, 'globe': sphere_grid,
}

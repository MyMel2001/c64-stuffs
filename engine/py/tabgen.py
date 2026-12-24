"""Geometry and look up tables for the table effects (engine/asm/fx_tab.s)."""
import math
import random

# colour themes: (background, colour 1, colour 2, brightest which is the cell colour 0-7)
THEMES = {
    'fire': (0, 2, 8, 7), 'ice': (0, 6, 14, 1), 'toxic': (0, 11, 5, 7), 'violet': (0, 6, 4, 1), 'sea': (0, 6, 14, 3),
    'gold': (0, 9, 8, 7), 'rose': (0, 2, 10, 1), 'mono': (0, 11, 12, 1), 'sunset': (6, 4, 2, 7), 'candy': (6, 14, 10, 1),
    'forest': (0, 9, 5, 7), 'blood': (0, 2, 10, 1), 'cyan': (6, 3, 13, 1), 'purple': (0, 4, 10, 1), 'earth': (9, 8, 5, 7),
    'night': (0, 11, 6, 3), 'lava': (2, 8, 7, 1), 'mint': (6, 5, 13, 1), 'amber': (0, 9, 7, 1), 'steel': (11, 12, 15, 1),
}
THEME_NAMES = list(THEMES)


def ramp_font():
    """96 characters: pixel = clamp((level + threshold) // 32) in multicolour pixel pairs"""
    # 4x8 ordered dither thresholds 0..31
    thr = [[0, 16, 4, 20], [24, 8, 28, 12], [6, 22, 2, 18], [30, 14, 26, 10], [1, 17, 5, 21], [25, 9, 29, 13], [7, 23, 3, 19], [31, 15, 27, 11]]
    out = bytearray()
    for level in range(96):
        for y in range(8):
            b = 0
            for x in range(4):
                v = min(3, (level + thr[y][x]) // 32)
                b |= v << (6 - 2 * x)
            out.append(b)
    return bytes(out)


def cells():
    for cy in range(24):
        for cx in range(40):
            yield cx, cy, (cx - 19.5), (cy - 11.5)


def clamp8(v):
    return max(0, min(255, int(round(v))))


def lut(fn):
    return [max(0, min(95, int(round(fn(i))))) for i in range(256)]


def sw(i, n=1.0, ph=0.0):
    """sine wave over the 256 index range, 0..1"""
    return math.sin((i * n / 256.0) * 2 * math.pi + ph) * 0.5 + 0.5


def tri(i, n=1.0):
    v = (i * n / 256.0) % 1.0
    return 1 - abs(v * 2 - 1)


def saw(i, n=1.0):
    return (i * n / 256.0) % 1.0


def sq(i, n=1.0, duty=0.5):
    return 1.0 if ((i * n / 256.0) % 1.0) < duty else 0.0


def linear3(top=95, gamma=1.0, bands=1, floor=0):
    return lambda i: floor + (top - floor) * ((i / 255.0) ** gamma * bands % 1.0 if bands > 1 else (i / 255.0) ** gamma)


# ------------------------------------------------------------------ the effects
# each returns dict(a=[960], b=[960], l1=[256], l2=[256], l3=[256], op='eor'|'add', c=None|[960], pa, pb)

def eff_tunnel(r):
    k = r.choice([2.0, 3.0, 4.0, 6.0])
    twist = r.choice([0, 0, 0.5, 1.0, -0.8])
    n = r.choice([3, 4, 6, 8, 12])
    a, b, c = [], [], []
    scale = r.choice([22.0, 30.0, 40.0])
    for cx, cy, x, y in cells():
        rad = math.hypot(x, y * 1.0) + 0.001
        ang = math.atan2(y, x) / (2 * math.pi)
        depth = scale / rad
        a.append(clamp8(((ang * n + depth * twist / 20.0) % 1.0) * 256))
        b.append(clamp8((depth * 8) % 256))
        c.append(clamp8(min(70, rad * 3.2)))
    mode = r.choice(['stripes', 'checker', 'rings'])
    if mode == 'stripes':
        l1 = lut(lambda i: 46 * sw(i, 1))
        l2 = lut(lambda i: 46 * sw(i, 1, 1.0))
        op = 'add'
    elif mode == 'checker':
        l1 = lut(lambda i: 63 * sq(i, 1))
        l2 = lut(lambda i: 63 * sq(i, 2 if True else 1))
        op = 'eor'
    else:
        l1 = lut(lambda i: 40 * tri(i, 2))
        l2 = lut(lambda i: 54 * saw(i, 2))
        op = 'add'
    # c fades to dark in the centre: added as brightness through lut3 (c is used as an offset)
    l3 = lut(lambda i: min(95, i * 0.62))
    return dict(a=a, b=b, l1=l1, l2=l2, l3=l3, op=op, c=c, pa=r.choice([2, 3, -2, -3]), pb=r.choice([3, 4, 5, -4]))


def eff_ripple(r):
    cs = [(r.uniform(-14, 14), r.uniform(-8, 8)) for _ in range(2)]
    f = r.choice([2.5, 3.5, 5.0])
    a, b = [], []
    for cx, cy, x, y in cells():
        a.append(clamp8(math.hypot(x - cs[0][0], y - cs[0][1]) * f * 4))
        b.append(clamp8(math.hypot(x - cs[1][0], y - cs[1][1]) * f * 4))
    l1 = lut(lambda i: 47 * sw(i, r.choice([1, 2]) if False else 2))
    l2 = lut(lambda i: 47 * sw(i, 2, 1.5))
    l3 = lut(lambda i: 95 * sw(i, 1.0 if r.random() < .5 else 0.5, -1.57) if False else min(95, i * 1.0))
    return dict(a=a, b=b, l1=l1, l2=l2, l3=lut(lambda i: min(95, i * 1.0)), op='add', c=None, pa=r.choice([-4, -3, 3, 4]), pb=r.choice([-5, 3, 5, 6]))


def eff_plasma(r):
    k = [r.uniform(0.15, 0.5) for _ in range(4)]
    a, b = [], []
    for cx, cy, x, y in cells():
        a.append(clamp8(128 + 127 * math.sin(x * k[0] + y * k[1]) * 0.5 + 64 * math.sin(math.hypot(x, y) * k[2])))
        b.append(clamp8(128 + 127 * math.sin(x * k[3] - y * k[0]) * 0.5 + 64 * math.cos(y * k[1] * 1.3)))
    l1 = lut(lambda i: 47 * sw(i, 1))
    l2 = lut(lambda i: 47 * sw(i, 1, 2.0))
    steps = r.choice([1, 1, 2, 3])
    l3 = lut(lambda i: (i * steps * 0.74) % 96)
    return dict(a=a, b=b, l1=l1, l2=l2, l3=l3, op='add', c=None, pa=r.choice([3, 4, -3]), pb=r.choice([2, 5, -4]))


def eff_swirl(r):
    arms = r.choice([2, 3, 4, 5])
    tw = r.choice([0.6, 1.0, 1.6, -1.0])
    a, b = [], []
    for cx, cy, x, y in cells():
        rad = math.hypot(x, y) + 0.001
        ang = math.atan2(y, x) / (2 * math.pi)
        a.append(clamp8(((ang * arms + math.log(rad + 1) * tw) % 1.0) * 256))
        b.append(clamp8(rad * 7))
    l1 = lut(lambda i: 56 * saw(i, 1))
    l2 = lut(lambda i: 32 * sw(i, 2))
    return dict(a=a, b=b, l1=l1, l2=l2, l3=lut(lambda i: min(95, i * 0.95)), op='add', c=None, pa=r.choice([3, 4, 5, -4]), pb=r.choice([-3, 2, 4]))


def eff_floor(r):
    """flying chequered plane under a dark sky"""
    a, b, c = [], [], []
    hz = r.choice([6, 8, 9])
    zs = r.choice([28.0, 36.0])
    for cx, cy, x, y in cells():
        yy = cy - hz
        if yy <= 0:
            a.append(0)
            b.append(0)
            c.append(128)
        else:
            z = zs / yy
            a.append(clamp8(((x * z / 24.0) % 1.0) * 256))
            b.append(clamp8((z * 10) % 256))
            c.append(clamp8(min(60, yy * 4.5)))
    l1 = lut(lambda i: 63 * sq(i, 1))
    l2 = lut(lambda i: 63 * sq(i, 1))
    l3 = lut(lambda i: 4 + i * 0.8 if i < 128 else 3)
    return dict(a=a, b=b, l1=l1, l2=l2, l3=l3, op='eor', c=c, pa=0, pb=r.choice([6, 8, -6]))


def eff_sphere(r):
    a, b, c = [], [], []
    rad = r.choice([9.5, 10.5, 11.0])
    for cx, cy, x, y in cells():
        d2 = x * x + y * y
        if d2 < rad * rad:
            z = math.sqrt(rad * rad - d2)
            lon = math.atan2(x, z) / math.pi
            lat = math.asin(y / rad) / math.pi
            a.append(clamp8((lon + 0.5) * 256))
            b.append(clamp8((lat + 0.5) * 256))
            light = max(0.0, (-x * 0.5 - y * 0.4 + z * 0.75) / rad)
            c.append(clamp8(4 + 56 * light))
        else:
            a.append(0)
            b.append(0)
            c.append(128)
    n = r.choice([4, 6, 8, 10])
    l1 = lut(lambda i: 63 * sq(i, n))
    l2 = lut(lambda i: 63 * sq(i, max(1, n // 2)))
    l3 = lut(lambda i: i * 0.74 if i < 128 else 0)
    return dict(a=a, b=b, l1=l1, l2=l2, l3=l3, op='eor', c=c, pa=r.choice([2, 3, -2]), pb=0)


def eff_kaleido(r):
    n = r.choice([3, 4, 6, 8])
    a, b = [], []
    for cx, cy, x, y in cells():
        rad = math.hypot(x, y) + 0.001
        ang = math.atan2(y, x)
        seg = 2 * math.pi / n
        ang = abs(((ang % seg) - seg / 2)) / (seg / 2)
        a.append(clamp8(ang * 255))
        b.append(clamp8(rad * 10))
    l1 = lut(lambda i: 47 * sw(i, 3))
    l2 = lut(lambda i: 47 * sw(i, 2, 0.5))
    return dict(a=a, b=b, l1=l1, l2=l2, l3=lut(lambda i: min(95, i * 1.0)), op='add', c=None, pa=r.choice([2, 3, -3]), pb=r.choice([4, 6, -5]))


def eff_rays(r):
    n = r.choice([6, 8, 12, 16])
    a, b = [], []
    for cx, cy, x, y in cells():
        rad = math.hypot(x, y) + 0.001
        ang = math.atan2(y, x) / (2 * math.pi)
        a.append(clamp8(((ang * n) % 1.0) * 256))
        b.append(clamp8(rad * 12))
    l1 = lut(lambda i: 63 * tri(i, 1))
    l2 = lut(lambda i: 30 * sw(i, 1))
    return dict(a=a, b=b, l1=l1, l2=l2, l3=lut(lambda i: min(95, i * 0.9)), op='add', c=None, pa=r.choice([3, 4, -4, 5]), pb=r.choice([6, -6, 4]))


def eff_lens(r):
    """a texture scrolled behind a magnifying lens"""
    a, b = [], []
    rad = r.choice([9, 11, 13])
    cx0, cy0 = r.uniform(-6, 6), r.uniform(-3, 3)
    for cx, cy, x, y in cells():
        dx, dy = x - cx0, y - cy0
        d = math.hypot(dx, dy)
        if d < rad:
            f = 1 - (d / rad) ** 2
            u, v = x - dx * f * 0.6, y - dy * f * 0.6
        else:
            u, v = x, y
        a.append(clamp8(u * 6 + 128))
        b.append(clamp8(v * 9 + 128))
    t = r.choice(['check', 'sine'])
    if t == 'check':
        l1 = lut(lambda i: 63 * sq(i, 3))
        l2 = lut(lambda i: 63 * sq(i, 3))
        op = 'eor'
    else:
        l1 = lut(lambda i: 47 * sw(i, 3))
        l2 = lut(lambda i: 47 * sw(i, 3, 1.0))
        op = 'add'
    return dict(a=a, b=b, l1=l1, l2=l2, l3=lut(lambda i: min(95, i * 1.2)), op=op, c=None, pa=r.choice([-2, 2, 3]), pb=r.choice([3, -3, 2]))


def eff_flower(r):
    petals = r.choice([4, 5, 6, 8])
    a, b = [], []
    for cx, cy, x, y in cells():
        rad = math.hypot(x, y) + 0.001
        ang = math.atan2(y, x)
        petal = abs(math.cos(ang * petals / 2)) * 12
        a.append(clamp8((rad - petal) * 16 + 128))
        b.append(clamp8(rad * 9))
    l1 = lut(lambda i: 47 * sw(i, 2))
    l2 = lut(lambda i: 47 * sw(i, 1, 1.0))
    return dict(a=a, b=b, l1=l1, l2=l2, l3=lut(lambda i: (i * 1.2) % 96), op='add', c=None, pa=r.choice([4, 5, -4]), pb=r.choice([2, -2, 3]))


def eff_waves(r):
    """horizontal sine bands that roll over each other"""
    a, b = [], []
    k = r.choice([0.4, 0.6, 0.9])
    for cx, cy, x, y in cells():
        a.append(clamp8(y * 14 + 128 + 38 * math.sin(x * k)))
        b.append(clamp8(x * 5 + 128 + 30 * math.sin(y * 0.5)))
    l1 = lut(lambda i: 47 * sw(i, 2))
    l2 = lut(lambda i: 47 * sw(i, 1, 1.2))
    return dict(a=a, b=b, l1=l1, l2=l2, l3=lut(lambda i: min(95, i)), op='add', c=None, pa=r.choice([5, -5, 4]), pb=r.choice([3, -4, 2]))


EFFECTS = {
    'tunnel': eff_tunnel, 'ripple': eff_ripple, 'plasma': eff_plasma, 'swirl': eff_swirl, 'floor': eff_floor,
    'sphere': eff_sphere, 'kaleido': eff_kaleido, 'rays': eff_rays, 'lens': eff_lens, 'flower': eff_flower,
    'waves': eff_waves,
}

"""C64 picture conversion: RGB images to multicolour bitmap or hires bitmap data."""
import math

# Colodore palette
PAL = [(0, 0, 0), (255, 255, 255), (129, 51, 56), (117, 206, 200), (142, 60, 151), (86, 172, 77), (46, 44, 155),
       (237, 241, 113), (142, 80, 41), (85, 56, 0), (196, 108, 113), (74, 74, 74), (123, 123, 123), (169, 255, 159),
       (112, 109, 235), (178, 178, 178)]
BAYER4 = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


def _dist(a, b):
    # weighted so that luma matters most
    dr, dg, db = a[0] - b[0], a[1] - b[1], a[2] - b[2]
    return 0.30 * dr * dr + 0.59 * dg * dg + 0.11 * db * db


def nearest(c, allowed=range(16)):
    best, bi = 1e18, 0
    for i in allowed:
        d = _dist(c, PAL[i])
        if d < best:
            best, bi = d, i
    return bi


def to_multicolor(img, w=160, h=200, bg=None, dither=0.5):
    """img[y][x] = (r,g,b) floats, w x h (160 x up to 200).
    Returns (bitmap bytes, screen bytes, colour ram bytes, background colour)."""
    cw, ch = w // 4, h // 8
    # background colour: the most used nearest colour unless forced
    if bg is None:
        cnt = [0] * 16
        for y in range(0, h, 2):
            row = img[y]
            for x in range(0, w, 2):
                cnt[nearest(row[x])] += 1
        # prefer a dark colour when the image is mostly dark; the most common one is fine
        bg = max(range(16), key=lambda i: cnt[i])
    bitmap = bytearray(8000)
    screen = bytearray(1000)
    color = bytearray(1000)
    for cy in range(ch):
        for cx in range(cw):
            px = []
            for y in range(8):
                for x in range(4):
                    px.append(img[cy * 8 + y][cx * 4 + x])
            # count nearest colours (excluding the background)
            cnt = {}
            for p in px:
                n = nearest(p)
                if n != bg:
                    cnt[n] = cnt.get(n, 0) + 1
            order = sorted(cnt, key=lambda k: -cnt[k])
            pick = order[:3]
            # when fewer than 3 distinct, add close companions for dithering
            if len(pick) < 3:
                avg = tuple(sum(p[i] for p in px) / 32 for i in range(3))
                for c in sorted((i for i in range(16) if i != bg and i not in pick), key=lambda i: _dist(avg, PAL[i])):
                    pick.append(c)
                    if len(pick) == 3:
                        break
            cols = [bg] + pick
            cpal = [PAL[c] for c in cols]
            for y in range(8):
                byte = 0
                for x in range(4):
                    p = px[y * 4 + x]
                    t = (BAYER4[y & 3][x & 3] / 16.0 - 0.47) * 70 * dither * 2
                    q = (p[0] + t, p[1] + t, p[2] + t)
                    best, bi = 1e18, 0
                    for i in range(4):
                        d = _dist(q, cpal[i])
                        if d < best:
                            best, bi = d, i
                    byte |= bi << (6 - 2 * x)
                bitmap[(cy * cw + cx) * 8 + y] = byte
            screen[cy * cw + cx] = (cols[1] << 4) | cols[2]
            color[cy * cw + cx] = cols[3]
    return bytes(bitmap), bytes(screen), bytes(color), bg


def to_hires(img, w=320, h=200, fg=1, bg=0, threshold_dither=True):
    """Hires bitmap with two colours per 8x8 cell (chosen by the cell's brightest/darkest nearest colours)."""
    cw, ch = w // 8, h // 8
    bitmap = bytearray(8000)
    screen = bytearray(1000)
    for cy in range(ch):
        for cx in range(cw):
            px = [img[cy * 8 + y][cx * 8 + x] for y in range(8) for x in range(8)]
            cnt = {}
            for p in px:
                n = nearest(p)
                cnt[n] = cnt.get(n, 0) + 1
            order = sorted(cnt, key=lambda k: -cnt[k])
            c1 = order[0]
            c2 = order[1] if len(order) > 1 else (0 if c1 else 1)
            if sum(PAL[c1]) < sum(PAL[c2]):
                c1, c2 = c2, c1
            hi, lo = PAL[c1], PAL[c2]
            for y in range(8):
                byte = 0
                for x in range(8):
                    p = px[y * 8 + x]
                    t = (BAYER4[y & 3][x & 3] / 16.0 - 0.47) * 60
                    q = (p[0] + t, p[1] + t, p[2] + t)
                    bit = 1 if _dist(q, hi) < _dist(q, lo) else 0
                    byte |= bit << (7 - x)
                bitmap[(cy * cw + cx) * 8 + y] = byte
            screen[cy * cw + cx] = (c1 << 4) | c2
    return bytes(bitmap), bytes(screen)


def lerp(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def ramp(stops, t):
    """colour at t in 0..1 along a list of (r,g,b) stops"""
    t = max(0.0, min(0.9999, t))
    f = t * (len(stops) - 1)
    i = int(f)
    return lerp(stops[i], stops[i + 1], f - i)


def blank(w, h, c=(0, 0, 0)):
    return [[c] * w for _ in range(h)]

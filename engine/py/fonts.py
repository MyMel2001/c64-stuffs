"""Fonts made from the C64 character ROM: big letters (2x2 characters) and styled copies."""
import os

ROM_PLACES = ['/usr/share/vice/C64', '/usr/lib/vice/C64', '/usr/local/share/vice/C64', '/opt/homebrew/share/vice/C64']


def chargen():
    for env in (os.environ.get('C64_ROMS'),):
        if env:
            ROM_PLACES.insert(0, env)
    import glob
    for d in ROM_PLACES + glob.glob('/Applications/vice-*/*.app/Contents/Resources/share/vice/C64'):
        p = os.path.join(d, 'chargen-901225-01.bin')
        if os.path.exists(p):
            return open(p, 'rb').read()
    raise SystemExit('chargen ROM not found (set C64_ROMS)')


_CG = None


def rom_glyph(code):
    """8 rows of a screen code (upper case set) as lists of 0/1"""
    global _CG
    if _CG is None:
        _CG = chargen()
    return [[(_CG[code * 8 + y] >> (7 - x)) & 1 for x in range(8)] for y in range(8)]


def scale2x(g):
    """Scale2x with corner smoothing: 8x8 -> 16x16"""
    out = [[0] * 16 for _ in range(16)]
    def px(x, y):
        return g[y][x] if 0 <= x < 8 and 0 <= y < 8 else 0
    for y in range(8):
        for x in range(8):
            p = px(x, y)
            b, d, f, h = px(x, y - 1), px(x - 1, y), px(x + 1, y), px(x, y + 1)
            e0 = d if (d == b and b != f and d != h) else p
            e1 = f if (b == f and b != d and f != h) else p
            e2 = d if (d == h and d != b and h != f) else p
            e3 = f if (h == f and d != h and b != f) else p
            out[2 * y][2 * x], out[2 * y][2 * x + 1] = e0, e1
            out[2 * y + 1][2 * x], out[2 * y + 1][2 * x + 1] = e2, e3
    return out


def tiles(bm):
    """16x16 bitmap -> 4 chars (TL, TR, BL, BR) as 8 byte strings"""
    res = []
    for ty in range(2):
        for tx in range(2):
            res.append(bytes(sum(bm[ty * 8 + y][tx * 8 + x] << (7 - x) for x in range(8)) for y in range(8)))
    return res


def screen_code(ch):
    c = ord(ch.upper())
    if 65 <= c <= 90:
        return c - 64
    if ch == '@':
        return 0
    if 32 <= c <= 63:
        return c
    return 32


def big_text(text, first_char=128):
    """Returns (font bytes for the new chars, top row codes, bottom row codes). Each distinct glyph uses 4 chars."""
    glyphs = {}
    top, bot = [], []
    font = bytearray()
    nxt = first_char
    for ch in text:
        sc = screen_code(ch)
        if sc == 32:
            top += [32, 32]
            bot += [32, 32]
            continue
        if sc not in glyphs:
            t = tiles(scale2x(rom_glyph(sc)))
            glyphs[sc] = nxt
            for tt in t:
                font += tt
            nxt += 4
        base = glyphs[sc]
        top += [base, base + 1]
        bot += [base + 2, base + 3]
    return bytes(font), top, bot

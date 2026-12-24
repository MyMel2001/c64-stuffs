"""Tile and sprite pictures for the games. Multicolour tiles are 8 rows of 4 pixels:
. background  a multicolour 1 (dark)  b multicolour 2 (middle)  c the tile's own colour (bright)."""
import random

# ---------------------------------------------------------------- walls and blocks
WALLS = {
    'block': ['cccc', 'cbba', 'cbba', 'cbba', 'cbba', 'cbba', 'cbba', 'aaaa'],
    'brick': ['cccc', 'abbb', 'abbb', 'cccc', 'bbab', 'bbab', 'cccc', 'bbba'],
    'stone': ['cccb', 'cbbb', 'bbba', 'bbaa', 'cbbb', 'bbba', 'bbaa', 'aaaa'],
    'hedge': ['bcbb', 'cbcb', 'bbcb', 'bcbc', 'cbbb', 'bbcb', 'cbcb', 'abab'],
    'circuit': ['aaaa', 'acca', 'abba', 'acca', 'aaaa', 'caab', 'aaab', 'aaaa'],
    'ice': ['cccb', 'cbbb', 'cbbb', 'bbbb', 'bbbb', 'bbba', 'bbaa', 'baaa'],
    'plate': ['cbbb', 'baaa', 'baca', 'baaa', 'baaa', 'baca', 'baaa', 'bbbb'],
    'scale': ['bcbc', 'cbcb', 'abab', 'bcbc', 'cbcb', 'abab', 'bcbc', 'cbcb'],
    'lattice': ['cbbc', 'baab', 'baab', 'cbbc', 'cbbc', 'baab', 'baab', 'cbbc'],
    'rock': ['bbab', 'bcba', 'bbbb', 'abbc', 'bbab', 'cbbb', 'babb', 'bbba'],
    'wood': ['bbbb', 'cccc', 'bbbb', 'bbab', 'bbbb', 'cccc', 'bbbb', 'abab'],
    'dots': ['bbbb', 'bcbb', 'bbbb', 'bbbc', 'bbbb', 'bcbb', 'bbbb', 'bbbc'],
}
WALL_NAMES = list(WALLS)

# ---------------------------------------------------------------- items
ITEMS = {
    'apple': ['..b.', '.bb.', 'cccc', 'cccc', 'cccc', 'cccc', '.cc.', '....'],
    'gem': ['.cc.', 'cbbc', 'cbbc', '.cc.', '.bb.', '....', '....', '....'],
    'coin': ['.cc.', 'cbbc', 'cbbc', 'cbbc', 'cbbc', '.cc.', '....', '....'],
    'star': ['..c.', '.cc.', 'cccc', '.cc.', 'c..c', '....', '....', '....'],
    'heart': ['c..c', 'cccc', 'cccc', 'cccc', '.cc.', '..c.', '....', '....'],
    'mushroom': ['.cc.', 'cbbc', 'cccc', '.bb.', '.bb.', '.bb.', '....', '....'],
    'cherry': ['..bb', '.b.b', 'b..b', 'cc.c', 'cc.c', '....', '....', '....'],
    'diamond': ['..c.', '.cc.', 'cbbc', 'cbbc', '.cc.', '..c.', '....', '....'],
    'key': ['.cc.', 'c..c', '.cc.', '.c..', '.cc.', '.c..', '.cc.', '....'],
    'bolt': ['..cc', '.cc.', 'cc..', '.ccc', '..c.', '.c..', 'c...', '....'],
    'ring': ['.cc.', 'c..c', 'c..c', '.cc.', '....', '....', '....', '....'],
    'fish': ['.c.c', 'cccc', 'cbcc', 'cccc', '.c.c', '....', '....', '....'],
}
ITEM_NAMES = list(ITEMS)

BOMB = ['..c.', '.bb.', 'bbbb', 'bcbb', 'bbbb', 'bbbb', '.bb.', '....']
SKULL = ['.cc.', 'cccc', 'c..c', 'cccc', '.cc.', '.cc.', 'c..c', '....']
SPIKE = ['....', '....', '....', 'c..c', 'c..c', 'cccc', 'cccc', 'cccc']
LADDER = ['c..c', 'cccc', 'c..c', 'c..c', 'cccc', 'c..c', 'c..c', 'cccc']
DOOR = ['.cc.', 'cbbc', 'cbbc', 'cbbc', 'cbcc', 'cbbc', 'cbbc', 'cbbc']
DOT = ['....', '....', '.cc.', '.cc.', '....', '....', '....', '....']
PILL = ['....', '.cc.', 'cccc', 'cccc', 'cccc', 'cccc', '.cc.', '....']
DIRT = ['bbab', 'babb', 'bbba', 'abbb', 'bbab', 'bbbb', 'babb', 'bbba']
GRASS = ['bcbc', 'b.b.', '....', '....', '....', '....', '....', '....']
WATER = ['....', 'bbbb', '....', '....', 'bbbb', '....', '....', 'bbbb']
LOG = ['bbbb', 'cccc', 'bbbb', 'bbbb', 'cccc', 'bbbb', 'bbbb', 'cccc']
ROAD = ['....', '....', '....', 'cccc', '....', '....', '....', '....']


def mirror(rows):
    return [r[::-1] for r in rows]


def flip(rows):
    return rows[::-1]


# ---------------------------------------------------------------- sprites: symmetric creatures and ships

def _blank():
    return [['.'] * 12 for _ in range(21)]


def creature(seed, kind='blob', eyes=True, h=17):
    """A mirrored multicolour monster, 12 pixels wide (6 drawn and mirrored). a/c = shades, b = the sprite colour."""
    r = random.Random(seed * 977 + 31)
    g = _blank()
    top = 2
    half = 6
    for y in range(h):
        yy = top + y
        t = y / max(1, h - 1)
        if kind == 'blob':
            w = int(round(half * (0.55 + 0.45 * (1 - abs(2 * t - 1.1) ** 1.6))))
        elif kind == 'ghost':
            w = int(round(half * (0.85 if t > 0.25 else 0.55 + 1.2 * t)))
        elif kind == 'bug':
            w = int(round(half * (0.5 + 0.5 * abs((t * 3) % 2 - 1))))
        elif kind == 'saucer':
            w = int(round(half * (0.35 + 0.65 * (1 - abs(2 * t - 1) ** 2.5))))
        else:
            w = half
        w = max(1, min(half, w))
        for x in range(w):
            cx = half - 1 - x
            ch = 'b'
            if x == w - 1:
                ch = 'a'
            elif r.random() < 0.14:
                ch = 'c' if r.random() < .5 else 'a'
            g[yy][cx] = ch
            g[yy][11 - cx] = ch
    if kind == 'ghost':       # ragged skirt
        for x in range(0, 12, 2):
            g[top + h - 1][x] = '.'
        for x in range(1, 12, 4):
            g[top + h - 2][x] = '.'
    if eyes:
        ey = top + max(3, h // 3)
        for ex in (2, 3):
            g[ey][ex] = 'c'
            g[ey][11 - ex] = 'c'
            g[ey + 1][ex] = 'c'
            g[ey + 1][11 - ex] = 'c'
        g[ey + 1][3] = 'a'
        g[ey + 1][8] = 'a'
    return [''.join(row) for row in g]


def ship(seed, up=True, wing=True):
    """A mirrored ship, nose up"""
    r = random.Random(seed * 613 + 5)
    g = _blank()
    nose = 1
    for y in range(19):
        yy = nose + y
        base = min(5, 1 + y // 3) if y < 14 else 5
        if wing and y > 9:
            base = min(6, base + (y - 9) // 2)
        w = max(1, min(6, base))
        for x in range(w):
            cx = 5 - x
            ch = 'b'
            if x == w - 1:
                ch = 'a'
            if x == 0 and y > 2 and y < 12:
                ch = 'c'
            g[yy][cx] = ch
            g[yy][11 - cx] = ch
    # cockpit
    for y in range(5, 9):
        g[y][5] = 'c'
        g[y][6] = 'c'
    # flames
    g[20][4] = g[20][7] = 'c'
    g[20][5] = g[20][6] = 'c'
    # random cut-outs on the wings for variation
    for _ in range(r.randint(2, 4)):
        y = r.randint(12, 18)
        x = r.randint(0, 2)
        g[y][x] = '.'
        g[y][11 - x] = '.'
    rows = [''.join(row) for row in g]
    return rows if up else rows[::-1]


def ball(size=8):
    rows = [['.'] * 12 for _ in range(21)]
    cx, cy = 5.5, 10
    for y in range(21):
        for x in range(12):
            d = ((x - cx) / 2.8) ** 2 + ((y - cy) / 5.0) ** 2
            if d <= 1:
                rows[y][x] = 'b' if d < .5 else 'a'
                if (x - cx + 1.2) ** 2 / 2 + (y - cy + 2.5) ** 2 / 4 < 1.2:
                    rows[y][x] = 'c'
    return [''.join(r) for r in rows]


def small_ball():
    rows = ['.' * 12 for _ in range(21)]
    pat = ['..aa..', '.abba.', 'abccba', 'abbbba', '.abba.', '..aa..']
    out = list(rows)
    for i, p in enumerate(pat):
        out[8 + i] = '..' + '..' + p[:4] + '....' if False else ('...' + p + '...')
    return out


def paddle(w=12, shade='b'):
    rows = ['.' * 12 for _ in range(21)]
    rows[9] = 'a' * 12
    rows[10] = 'c' + 'b' * 10 + 'c'
    rows[11] = 'b' * 12
    rows[12] = 'a' * 12
    return rows


def bullet():
    rows = ['.' * 12 for _ in range(21)]
    for y in range(8, 14):
        rows[y] = '.....cc.....'
    rows[7] = '.....bb.....'
    return rows


def person(seed, frame=0, facing=1):
    """A little person, hand drawn: frame 0 stand, 1 walk, 2 jump"""
    g = [list('.' * 12) for _ in range(21)]
    def put(y, s):
        g[y] = list(s)
    put(1, '....aaaa....')
    put(2, '...abbbba...')
    put(3, '...abccba...')
    put(4, '...abbbba...')
    put(5, '....aaaa....')
    put(6, '.....aa.....')
    put(7, '...bbbbbb...')
    put(8, '..bbbbbbbb..')
    put(9, '..bb.bb.bb..')
    put(10, '..bb.bb.bb..')
    put(11, '..aa.bb.aa..')
    put(12, '....bbbb....')
    put(13, '....bbbb....')
    if frame == 0:
        put(14, '....bb.bb...')
        put(15, '....bb.bb...')
        put(16, '....bb.bb...')
        put(17, '....bb.bb...')
        put(18, '....bb.bb...')
        put(19, '...aaa.aaa..')
    elif frame == 1:
        put(14, '...bb...bb..')
        put(15, '..bb.....bb.')
        put(16, '..bb.....bb.')
        put(17, '.bb.......bb')
        put(18, '.bb.......bb')
        put(19, '.aaa.....aaa')
    else:
        put(14, '..bb.....bb.')
        put(15, '.bb.......bb')
        put(16, '.bb.......bb')
        put(17, '..aa.....aa.')
        put(8, '.bbbbbbbbbb.')
    rows = [''.join(r) for r in g]
    return [r[::-1] for r in rows] if facing < 0 else rows


def car(seed, up=True):
    r = random.Random(seed * 37 + 9)
    g = [list('.' * 12) for _ in range(21)]
    def put(y, s):
        g[y] = list(s)
    put(1, '...aaaaaa...')
    put(2, '..abbbbbba..')
    put(3, '..abccccba..')
    put(4, '..abccccba..')
    put(5, 'a.abbbbbba.a')
    put(6, 'aaabbbbbbaaa')
    put(7, 'aaabbbbbbaaa')
    put(8, 'a.abbbbbba.a')
    put(9, '..abbaabba..')
    put(10, '..abbaabba..')
    put(11, '..abbbbbba..')
    put(12, '..abbbbbba..')
    put(13, 'a.abbbbbba.a')
    put(14, 'aaabbbbbbaaa')
    put(15, 'aaabbbbbbaaa')
    put(16, 'a.abccccba.a')
    put(17, '..abccccba..')
    put(18, '..abbbbbba..')
    put(19, '...aaaaaa...')
    rows = [''.join(x) for x in g]
    return rows if up else rows[::-1]


def rock(seed, size=21):
    """A jagged asteroid, multicolour"""
    r = random.Random(seed * 211 + 3)
    g = [list('.' * 12) for _ in range(21)]
    cx, cy = 5.5, 10.0
    pts = []
    n = 12
    rad = []
    for i in range(n):
        rad.append(0.72 + r.random() * 0.28)
    import math
    for y in range(21):
        for x in range(12):
            dx, dy = (x - cx) / 5.6, (y - cy) / 9.8
            d = math.hypot(dx, dy)
            ang = (math.atan2(dy, dx) + math.pi) / (2 * math.pi) * n
            lim = rad[int(ang) % n] * (1 - frac(ang)) + rad[(int(ang) + 1) % n] * frac(ang)
            if d < lim:
                g[y][x] = 'b' if d < lim * .7 else 'a'
                if r.random() < .08:
                    g[y][x] = 'c'
    return [''.join(x) for x in g]


def frac(v):
    return v - int(v)


def sprite_from_tile(rows4):
    """enlarge an 8x4 MC tile to a 12x21 sprite (x3 wide, x2.6 tall)"""
    g = []
    for y in range(21):
        src = rows4[min(7, y * 8 // 21)]
        g.append(''.join(ch * 3 for ch in src))
    return g

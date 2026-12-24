"""Breakout games"""
import random
import gamegen
import gameart
from gamegen import Game, sprite_hi

COLS = [2, 7, 5, 3, 4, 6, 1]


def layout(kind, rows, seed, hard=False, steel=False, power=False):
    r = random.Random(seed)
    g = [[0] * 19 for _ in range(rows)]
    for y in range(rows):
        for x in range(19):
            if kind == 'rows':
                v = 1 + (y % 7)
            elif kind == 'checker':
                v = 1 + ((x + y) % 2) * 3 if (x + y) % 2 == 0 else 0
                v = (1 + y % 7) if (x + y) % 2 == 0 else 0
            elif kind == 'pyramid':
                v = (1 + y % 7) if abs(x - 9) <= y else 0
            elif kind == 'stripes':
                v = (1 + x % 7) if y % 2 == 0 else 0
            elif kind == 'diamond':
                v = (1 + (abs(x - 9) + abs(y - rows // 2)) % 7) if abs(x - 9) + abs(y - rows // 2) * 2 <= rows + 2 else 0
            elif kind == 'frame':
                v = (1 + y % 7) if y in (0, rows - 1) or x in (0, 18) or x in (1, 17) and y % 2 == 0 else 0
            elif kind == 'waves':
                v = (1 + (x // 2) % 7) if abs(y - (rows // 2 + int(round(2.2 * __import__('math').sin(x / 2.2))))) < 2 else 0
            elif kind == 'zigzag':
                v = (1 + y % 7) if (x + y * 2) % 8 < 4 else 0
            elif kind == 'invader':
                pic = ['..x.....x..', '...x...x...', '..xxxxxxx..', '.xx.xxx.xx.', 'xxxxxxxxxxx', 'x.xxxxxxx.x', 'x.x.....x.x', '...xx.xx...']
                py, px = y - 0, x - 4
                v = (1 + (y % 7)) if 0 <= py < len(pic) and 0 <= px < 11 and pic[py][px] == 'x' else 0
            elif kind == 'castle':
                v = 0
                if y >= 2 or x % 4 < 2:
                    v = 1 + (y % 7) if (y >= 1 and 2 <= x <= 16) or x % 4 < 2 else 0
                if 4 <= y and 8 <= x <= 10:
                    v = 0
            elif kind == 'columns':
                v = (1 + x % 7) if x % 3 != 2 else 0
            else:
                v = 1 + y % 7
            g[y][x] = v
    if hard:
        for x in range(19):
            if g[0][x]:
                g[0][x] = 8
    if steel:
        for y in range(1, rows - 1, 3):
            for x in range(19):
                if g[y][x] and r.random() < .25:
                    g[y][x] = 9
    if power:
        spots = [(y, x) for y in range(rows) for x in range(19) if g[y][x] and g[y][x] < 8]
        r.shuffle(spots)
        for k, (y, x) in enumerate(spots[:6]):
            g[y][x] = (10, 11, 12)[k % 3]
    return g


def brick_tiles(t):
    t.add('wall', gameart.WALLS['plate'], 1)
    def half(body, left):
        rows = ['bbbb'] + [('c' * 3 + 'a') if not left else ('cccc') for _ in range(6)] + ['aaaa']
        if left:
            return ['bbbb'] + ['cccc'] * 6 + ['aaaa']
        return ['bbbb'] + ['ccca'] * 6 + ['aaaa']
    # type 0 placeholder
    t.add('b0l', ['....'] * 8, 1)
    t.add('b0r', ['....'] * 8, 1)
    for i in range(7):
        t.add('b%dl' % (i + 1), half(0, True), COLS[i])
        t.add('b%dr' % (i + 1), half(0, False), COLS[i])
    t.add('b8l', ['bbbb', 'cbcb', 'bcbc', 'cbcb', 'bcbc', 'cbcb', 'bcbc', 'aaaa'], 1)
    t.add('b8r', ['bbbb', 'cbcb', 'bcbc', 'cbcb', 'bcbc', 'cbcb', 'bcba', 'aaaa'], 1)
    t.add('b9l', ['cccc', 'caaa', 'cabb', 'cabb', 'cabb', 'cabb', 'caaa', 'cccc'], 6)
    t.add('b9r', ['cccc', 'aaac', 'bbac', 'bbac', 'bbac', 'bbac', 'aaac', 'cccc'], 6)
    t.add('b10l', ['bbbb', 'ccbc', 'ccbc', 'cbcc', 'cbcc', 'ccbc', 'ccbc', 'aaaa'], 5)
    t.add('b10r', ['bbbb', 'cbcc', 'cbcc', 'bccb', 'bccb', 'cbcc', 'cbca', 'aaaa'], 5)
    t.add('b11l', ['bbbb', 'cacc', 'caac', 'cccc', 'cccc', 'cccc', 'cacc', 'aaaa'], 2)
    t.add('b11r', ['bbbb', 'ccac', 'caac', 'cccc', 'cccc', 'cccc', 'ccaa', 'aaaa'], 2)
    t.add('b12l', ['bbbb', 'cccc', 'cbbb', 'cccc', 'cccc', 'bbbc', 'cccc', 'aaaa'], 7)
    t.add('b12r', ['bbbb', 'cccc', 'bbbc', 'cccc', 'cccc', 'cbbb', 'ccca', 'aaaa'], 7)
    t.add('b13l', ['bbbb', 'cbcb', 'cccc', 'cbcc', 'cccc', 'cccb', 'cccc', 'aaaa'], 1)
    t.add('b13r', ['bbbb', 'bcbc', 'cccc', 'ccbc', 'cccc', 'bccc', 'ccca', 'aaaa'], 1)


def build(spec):
    rows = spec.get('rows', 8)
    g = Game(spec['name'], spec['title'], spec['tagline'],
             spec.get('controls', ['LEFT RIGHT MOVE THE PADDLE.', 'FIRE SERVES THE BALL.', spec.get('rule', 'SMASH EVERY BRICK.')]),
             'ge_breakout.s', spec['desc'])
    g.pal = spec.get('pal', 'night')
    g.song = spec.get('song', {'seed': 1})
    g.lives = spec.get('lives', 3)
    t = g.tiles
    brick_tiles(t)
    e = g.equ
    e['T_WALL'] = t.code('wall')
    e['T_BR'] = t.code('b0l')
    e['PADY'] = 226
    e['BR_SPEED0'] = spec.get('speed', 28)
    e['BR_PSPEED'] = spec.get('pspeed', 4)
    kinds = spec.get('layouts', ['rows'])
    e['BR_NLAY'] = len(kinds)
    e['BR_ROWS'] = rows
    e['BR_ROW0'] = 3
    out = []
    for i, k in enumerate(kinds):
        lay = layout(k, rows, spec.get('seed', 1) + i, spec.get('hard', False), spec.get('steel', False), spec.get('power', True))
        out.append('br_lay%d\n' % i + gamegen.byt([v for row in lay for v in row], per=19))
    out.append('br_laylo .byt ' + ','.join('<br_lay%d' % i for i in range(len(kinds))))
    out.append('br_layhi .byt ' + ','.join('>br_lay%d' % i for i in range(len(kinds))))
    g.data = '\n'.join(out) + '\n'
    if spec.get('wide'):
        g.defines.append('#define BR_WIDE 1')
    if spec.get('grav'):
        g.defines.append('#define BR_GRAV 1')
    if spec.get('invert'):
        g.defines.append('#define BR_INVERT 1')
    g.defines.append('#define KEEP_SCREEN 1')
    # sprites: paddle (bar), ball
    wpx = 24
    bar = ['#' * wpx] * 1
    pad = []
    pad.append('#' * wpx)
    for _ in range(4):
        pad.append('#' + '.' * (wpx - 2) + '#' if False else '#' * wpx)
    pad.append('#' * wpx)
    pad = ['#' * 24, '#.#####.#####.#####.###'[:23] + '#', '#' * 24, '#' * 24, '#.' * 12, '#' * 24, '.' + '#' * 22 + '.']
    pad = (pad + [('.' * 24)] * 21)[:21]
    ball = ['..####..', '.######.', '########', '########', '########', '########', '.######.', '..####..']
    ball = [b + '.' * 16 for b in ball] + ['.' * 24] * 13
    g.sprites.add('pad', sprite_hi(pad))
    g.sprites.add('ball', sprite_hi(ball))
    e['SP_PAD'] = g.sprites.ptr('pad')
    e['SP_BALL'] = g.sprites.ptr('ball')
    g.how = spec.get('how', ['Bounce the ball off the paddle to break every brick. Where the ball hits the paddle decides the angle. Falling bricks of power: the W brick widens the paddle, the heart gives a life and the S brick slows the ball.' if spec.get('power', True) else 'Bounce the ball off the paddle to break every brick.'])
    return g

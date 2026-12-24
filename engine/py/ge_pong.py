"""Pong, squash and friends"""
import gamegen
import gameart
from gamegen import Game, sprite_hi

BALLS = {
    'ball': ['..####..', '.######.', '########', '########', '########', '########', '.######.', '..####..'],
    'square': ['########'] * 8,
    'diamond': ['...##...', '..####..', '.######.', '########', '########', '.######.', '..####..', '...##...'],
    'ring': ['..####..', '.#....#.', '#......#', '#......#', '#......#', '#......#', '.#....#.', '..####..'],
}
PADS = {
    'bar': lambda h: ['########'] * h,
    'round': lambda h: ['..####..'] + ['.######.'] + ['########'] * (h - 4) + ['.######.', '..####..'],
    'stripe': lambda h: ['########' if (i // 3) % 2 == 0 else '###..###' for i in range(h)],
    'rails': lambda h: ['#.####.#'] * h,
}
BUMPS = [
    [(12, 6), (12, 12), (12, 18), (28, 8), (28, 14), (28, 20)][:6],
    [(16, 8), (24, 8), (20, 12), (16, 16), (24, 16), (20, 20)],
    [(10, 10), (30, 14), (20, 5), (20, 19), (14, 14), (26, 10)],
    [(14, 4), (14, 20), (26, 4), (26, 20), (20, 10), (20, 14)],
]
BUMPT = ['.cc.', 'cbbc', 'cbbc', '.cc.', '....', '....', '....', '....']
BUMPT = ['.cc.', 'cbbc', 'cbbc', 'cbbc', 'cbbc', '.cc.', '....', '....']
NETT = ['.cc.', '.cc.', '....', '....', '....', '....', '....', '....']


def build(spec):
    ph = spec.get('ph', 21)
    g = Game(spec['name'], spec['title'], spec['tagline'],
             spec.get('controls', ['MOVE YOUR PADDLE UP AND DOWN.', spec.get('rule', 'RETURN THE BALL. DONT LET IT PAST.'), spec.get('rule2', 'THE COMPUTER GETS BETTER EACH LEVEL.')]),
             'ge_pong.s', spec['desc'])
    g.pal = spec.get('pal', 'night')
    g.song = spec.get('song', {'seed': 1})
    g.lives = spec.get('lives', 3)
    t = g.tiles
    t.add('wall', gameart.WALLS[spec.get('wall', 'block')], spec.get('wallcol', 6))
    t.add('net', NETT, 7)
    t.add('bump', BUMPT, spec.get('bumpcol', 2))
    e = g.equ
    e['T_WALL'] = t.code('wall')
    e['T_NET'] = t.code('net')
    e['T_BMP'] = t.code('bump')
    ball = BALLS[spec.get('ball', 'ball')]
    pad = PADS[spec.get('pad', 'bar')](21)
    e['SP_BALL'] = g.sprites.add('ball', sprite_hi([r.ljust(24, '.') for r in ball] + ['.' * 24] * 13))
    e['SP_PAD'] = g.sprites.add('pad', sprite_hi([r.ljust(24, '.') for r in pad]))
    e['PG_PH'] = ph
    e['PG_BIG'] = 6 if ph == 42 else 0
    e['PG_X1'] = 8
    e['PG_X2'] = 232
    e['PG_X1L'] = (8 + 56) & 255
    e['PG_X2L'] = (232 + 56) & 255
    e['PG_SP0'] = spec.get('sp0', 2)
    e['PG_SPMAX'] = spec.get('spmax', 5)
    e['PG_CPU'] = spec.get('cpu', 2)
    e['PG_TARGET'] = spec.get('target', 5)
    e['PG_SERVE'] = 50
    e['PG_C1'] = spec.get('c1', 5)
    e['PG_C2'] = spec.get('c2', 2)
    for flag in ('squash', 'grav', 'bump', 'acc'):
        if spec.get(flag):
            g.defines.append('#define PG_%s 1' % flag.upper())
    if spec.get('two'):
        g.two = True
    flat = [v for lv in BUMPS for p in lv[:3] for v in p]
    g.data = 'pg_bump .byt ' + ','.join(str(v) for v in flat) + '\n'
    g.how = [spec.get('how', 'Move your paddle up and down to return the ball. Where the ball hits the paddle decides its angle. Beat the computer to the target score to reach the next level.')]
    return g

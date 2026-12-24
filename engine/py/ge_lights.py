"""Lights-out style grid puzzles"""
import gamegen
import gameart
from gamegen import Game, sprite_hi

PATTERNS = {
    'plus': [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)],
    'cross': [(0, 0), (1, 1), (-1, 1), (1, -1), (-1, -1)],
    'square': [(dx, dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1)],
    'ring': [(dx, dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1) if (dx, dy) != (0, 0)],
    'row': [(dx, 0) for dx in range(-7, 8)],
    'col': [(0, dy) for dy in range(-7, 8)],
    'rowcol': [(dx, 0) for dx in range(-7, 8)] + [(0, dy) for dy in range(-7, 8) if dy],
    'single': [(0, 0), (1, 0)],
    'knight': [(0, 0), (1, 2), (2, 1), (-1, 2), (-2, 1), (1, -2), (2, -1), (-1, -2), (-2, -1)],
    'line3': [(0, 0), (1, 0), (-1, 0)],
    'diamond': [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1), (2, 0), (-2, 0), (0, 2), (0, -2)],
    'diag': [(i, i) for i in range(-7, 8)] + [(i, -i) for i in range(-7, 8) if i],
}

CURSOR = [
    '.....############.......',
    '....#............#......',
    '...#..............#.....',
    '..#................#....',
    '..#................#....',
    '..#................#....',
    '..#................#....',
    '..#................#....',
    '..#................#....',
    '...#..............#.....',
    '....#............#......',
    '.....############.......',
]


def build(spec):
    n = spec['n']
    cs = 3 if n <= 7 and n * 3 <= 21 else 2
    cs = spec.get('cs', cs)
    states = spec.get('states', 2)
    g = Game(spec['name'], spec['title'], spec['tagline'],
             ['MOVE THE RING WITH THE JOYSTICK.', 'FIRE PRESSES THE CELL UNDER THE RING.', spec['effect']],
             'ge_lights.s', spec['desc'])
    g.pal = spec.get('pal', 'night')
    g.song = spec.get('song', {'seed': 1})
    g.lives = spec.get('lives', 3)
    t = g.tiles
    cols = spec.get('cols', [3, 7, 2])
    letters = ['a', 'c', 'b']
    for s in range(3):
        base = letters[s]
        for k in range(4):
            rows = []
            for r in range(8):
                row = ''
                for c in range(4):
                    ch = base
                    if s == 1 and r == 2 and c == 1:
                        ch = 'b' if base == 'c' else 'c'
                    if k & 1 and r < 1:
                        ch = '.'
                    if k & 2 and c < 1 and spec.get('style', 'flat') != 'wide':
                        ch = '.'
                    if spec.get('style') == 'round' and k == 3:
                        ch = '.'
                    rows.append(ch) if False else None
                    row += ch
                rows.append(row)
            t.add('s%dk%d' % (s, k), rows, cols[s])
    e = g.equ
    e['T_S'] = t.code('s0k0')
    e['LO_N'] = n
    e['LO_CS'] = cs
    e['LO_ST'] = states
    if states == 3:
        g.defines.append('#define LO_TRI 1')
    e['LO_BASE'] = spec.get('base', 3)
    e['LO_MAX'] = min(spec.get('max', n * n // 2 + 2), 40)
    e['LO_MOVES'] = spec.get('slack', 4)
    cur = g.sprites.add('cur', sprite_hi([r.ljust(24, '.') for r in CURSOR] + ['.' * 24] * 9))
    e['SP_CUR'] = cur
    pat = PATTERNS[spec['pattern']]
    out = ['lo_pat .byt ' + ','.join('%d' % (v & 255) for p in pat for v in p) + ',$80']
    g.data = '\n'.join(out) + '\n'
    g.how = ['Press a cell with fire and a pattern of cells changes state: ' + spec['effect'] + ' Turn every cell off (dark) before your moves run out. Every puzzle can be solved. Later levels need more presses.']
    return g

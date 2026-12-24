"""Falling block games"""
import gamegen
import gameart
from gamegen import Game

TETRO = {
    'I': [(0, 0), (1, 0), (2, 0), (3, 0)], 'O': [(0, 0), (1, 0), (0, 1), (1, 1)], 'T': [(0, 0), (1, 0), (2, 0), (1, 1)],
    'S': [(1, 0), (2, 0), (0, 1), (1, 1)], 'Z': [(0, 0), (1, 0), (1, 1), (2, 1)], 'J': [(0, 0), (0, 1), (1, 1), (2, 1)],
    'L': [(2, 0), (0, 1), (1, 1), (2, 1)],
}
PENTO = {
    'F': [(1, 0), (2, 0), (0, 1), (1, 1), (1, 2)], 'I': [(0, 0), (1, 0), (2, 0), (3, 0), (4, 0)], 'L': [(0, 0), (0, 1), (0, 2), (0, 3), (1, 3)],
    'N': [(1, 0), (1, 1), (0, 2), (1, 2), (0, 3)], 'P': [(0, 0), (1, 0), (0, 1), (1, 1), (0, 2)], 'T': [(0, 0), (1, 0), (2, 0), (1, 1), (1, 2)],
    'U': [(0, 0), (2, 0), (0, 1), (1, 1), (2, 1)], 'V': [(0, 0), (0, 1), (0, 2), (1, 2), (2, 2)], 'W': [(0, 0), (0, 1), (1, 1), (1, 2), (2, 2)],
    'X': [(1, 0), (0, 1), (1, 1), (2, 1), (1, 2)], 'Y': [(1, 0), (0, 1), (1, 1), (1, 2), (1, 3)], 'Z': [(0, 0), (1, 0), (1, 1), (1, 2), (2, 2)],
}
TRI = {'i': [(0, 0), (1, 0), (2, 0)], 'l': [(0, 0), (0, 1), (1, 1)], 'd': [(0, 0), (1, 0)], 'o': [(0, 0)], 'c': [(0, 0), (1, 0), (1, 1), (0, 1)]}
SETS = {
    'tetro': list(TETRO.values()),
    'pento': list(PENTO.values()),
    'tri': [TRI['i'], TRI['l'], TRI['d']],
    'mixed': [TETRO['I'], TETRO['T'], TETRO['O'], TRI['l'], TRI['i'], PENTO['P'], PENTO['U'], TETRO['L']],
    'chunky': [TETRO['O'], TETRO['I'], PENTO['P'], PENTO['X'], TETRO['T'], PENTO['W']],
    'twisty': [TETRO['S'], TETRO['Z'], PENTO['N'], PENTO['W'], PENTO['F'], TETRO['T']],
    'easy': [TETRO['O'], TETRO['I'], TRI['d'], TRI['i'], TETRO['L'], TETRO['J']],
}
PIECE_STYLES = ['block', 'plate', 'brick', 'scale', 'lattice', 'stone', 'dots', 'rock', 'wood', 'ice', 'circuit', 'hedge']
PIECE_COLS = [2, 3, 5, 7, 4, 6, 1, 2, 3, 5, 7, 4]


def rotate(cells):
    out = [(-y, x) for x, y in cells]
    mx = min(x for x, y in out)
    my = min(y for x, y in out)
    return sorted((x - mx, y - my) for x, y in out)


def build(spec):
    pieces = SETS[spec.get('set', 'tetro')]
    nc = max(len(p) for p in pieces)
    bw = spec.get('bw', 10)
    bh = spec.get('bh', 20)
    g = Game(spec['name'], spec['title'], spec['tagline'],
             spec.get('controls', ['LEFT RIGHT MOVE. UP TURNS.', 'DOWN DROPS. FIRE SLAMS THE PIECE.', spec.get('rule', 'CLEAR ROWS. DO NOT STACK TO THE TOP.')]),
             'ge_blocks.s', spec['desc'])
    g.pal = spec.get('pal', 'night')
    g.song = spec.get('song', {'seed': 1})
    g.lives = 1
    t = g.tiles
    wall = spec.get('wall', 'stone')
    t.add('wall', gameart.WALLS[wall], spec.get('wallcol', 1))
    styles = spec.get('styles', PIECE_STYLES)
    for i in range(len(pieces)):
        t.add('p%d' % i, gameart.WALLS[styles[i % len(styles)]], PIECE_COLS[(i + spec.get('colshift', 0)) % len(PIECE_COLS)])
    t.add('flash', ['cccc'] * 8, 1)
    t.add('flash2', ['cbbc', 'bccb', 'bccb', 'cbbc', 'cbbc', 'bccb', 'bccb', 'cbbc'], 1)
    e = g.equ
    e['BW'], e['BH'] = bw, bh
    e['BX0'] = max(10, min(14, 31 - bw))
    e['BY0'] = 2
    e['NC'] = nc
    e['NPT'] = len(pieces)
    e['T_BLOCK'] = t.code('p0')
    e['T_WALL'] = t.code('wall')
    e['T_FLASH'] = t.code('flash')
    e['BL_JUNK'] = spec.get('junk', 0)
    e['BL_LPL'] = spec.get('lpl', 8)
    if spec.get('rise'):
        g.defines.append('#define BL_RISE %d' % spec['rise'])
    if spec.get('goal'):
        g.defines.append('#define BL_GOAL %d' % spec['goal'])
    # the shapes
    tab = []
    for p in pieces:
        cells = sorted(p)
        for rot in range(4):
            c = list(cells)
            while len(c) < nc:
                c.append(c[0])
            for x, y in c:
                tab += [x, y]
            cells = rotate(cells)
    ptr_lo = ['<(pc_tab+%d)' % (i * 2 * nc) for i in range(len(pieces) * 4)]
    ptr_hi = ['>(pc_tab+%d)' % (i * 2 * nc) for i in range(len(pieces) * 4)]
    s0 = spec.get('speed0', 30)
    ds = spec.get('speedstep', 2)
    speeds = [max(spec.get('minspeed', 3), s0 - ds * i) for i in range(16)]
    g.data = ('pc_tab\n' + gamegen.byt(tab) + 'pc_rot_lo .byt ' + ','.join(ptr_lo) + '\npc_rot_hi .byt ' + ','.join(ptr_hi) + '\n' +
              'bl_speed\n' + gamegen.byt(speeds) + 'bl_score .byt $00,$10,$30,$50,$80,$99\n')
    g.how = spec.get('how', ['Pieces fall into a well %d cells wide. Fill whole rows to clear them. The game ends when the stack reaches the top.' % bw])
    return g

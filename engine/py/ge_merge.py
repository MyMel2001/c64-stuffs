"""Number tile merging games"""
import gamegen
import gameart
from gamegen import Game

COLS = [1, 7, 3, 5, 2, 6, 4]
TOP = ['....'] * 6 + ['cccc'] * 2
BOT = ['cccc'] * 2 + ['....'] * 6
LEFT = ['c...'] * 8
RIGHT = ['...c'] * 8
DOT = ['....', '....', '....', '.cc.', '.cc.', '....', '....', '....']


def txt(exp):
    v = 2 ** exp if exp else 0
    if exp == 0:
        s = '    '
    elif v < 10000:
        s = str(v).rjust(4)
    else:
        s = (str(v // 1024) + 'K').rjust(4)
    return [32 if ch == ' ' else (ord(ch) - 48 + 48 if ch.isdigit() else 11) for ch in s]


def build(spec):
    n = spec['n']
    g = Game(spec['name'], spec['title'], spec['tagline'],
             ['SLIDE ALL TILES WITH THE JOYSTICK.', 'EQUAL TILES MERGE INTO THE NEXT ONE.', spec.get('rule', 'REACH THE GOAL TILE. DONT FILL UP.')],
             'ge_merge.s', spec['desc'])
    g.pal = spec.get('pal', 'night')
    g.song = spec.get('song', {'seed': 1})
    g.lives = spec.get('lives', 3)
    t = g.tiles
    first = None
    for ci, col in enumerate(COLS):
        for kind, rows in enumerate((TOP, BOT, LEFT, RIGHT)):
            c = t.add('k%d_%d' % (ci, kind), rows, col)
            if first is None:
                first = c
    t.add('dot', DOT, 6)
    t.add('wall', gameart.WALLS[spec.get('wall', 'plate')], spec.get('wallcol', 6))
    e = g.equ
    e['T_K'] = first
    e['T_E'] = t.code('dot')
    e['T_WALL'] = t.code('wall')
    e['MG_N'] = n
    e['MG_GOAL'] = spec.get('goal', 11)
    e['MG_START'] = spec.get('start', 2)
    e['MG_SPAWN'] = spec.get('spawn', 1)
    e['MG_MOVES'] = spec.get('moves', 0)
    walls = spec.get('walls', [])
    out = ['mg_walls .byt ' + ','.join(str(v) for w in walls for v in w) + (',' if walls else '') + '$ff']
    lo, hi = [], []
    for ex in range(17):
        v = min(2 ** ex, 9999) if ex else 0
        lo.append(((v // 10) % 10) << 4 | v % 10)
        hi.append(((v // 1000) % 10) << 4 | (v // 100) % 10)
    out.append('mg_sclo .byt ' + ','.join(str(x) for x in lo))
    out.append('mg_schi .byt ' + ','.join(str(x) for x in hi))
    out.append('mg_txt')
    for ex in range(17):
        out.append(' .byt ' + ','.join(str(x) for x in txt(ex)))
    g.data = '\n'.join(out) + '\n'
    g.how = ['Slide every tile in the direction you push the joystick. When two tiles with the same number meet they merge into one tile with the next number up. Reach the goal tile to clear the level; each later level asks for a higher tile. A new tile appears after every move. If the board fills up and nothing can merge, you lose a life.' + spec.get('how', '')]
    return g

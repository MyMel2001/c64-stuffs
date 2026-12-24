"""Invader games"""
import random
import gamegen
import gameart
from gamegen import Game, sprite_hi, sprite_mc


def alien_tiles(seed):
    r = random.Random(seed * 131 + 7)
    rows = []
    for y in range(8):
        row = ''.join(r.choice('bbbc.a') if y not in (0, 7) else r.choice('.b.b') for _ in range(4))
        rows.append(row)
    rows[0] = r.choice(['..b.', '.b..', '...b', '..b.'])
    # body: fill the middle so it reads as one creature
    for y in range(2, 6):
        rows[y] = rows[y][:1] + 'bb' + rows[y][3:]
    rows[1] = '.' + r.choice(['bb', 'bc', 'cb']) + 'b'
    rows[3] = rows[3][0] + 'cb' + rows[3][3]
    f0 = list(rows)
    f1 = list(rows)
    f0[7] = r.choice(['b..b', 'b.b.', '.b.b'])
    f1[7] = r.choice(['.bb.', 'bb..', '..bb'])
    f1[6] = rows[6][1:] + rows[6][0]
    def pair(f):
        sw = {'b': 'c', 'c': 'b'}
        left = [''.join(sw.get(ch, ch) for ch in x) for x in f]
        right = [x[::-1] for x in left]
        return left, right
    a0, b0 = pair(f0)
    a1, b1 = pair(f1)
    return a0, b0, a1, b1


def build(spec):
    rows = spec.get('rows', 5)
    cols = spec.get('cols', 9)
    g = Game(spec['name'], spec['title'], spec['tagline'],
             spec.get('controls', ['LEFT RIGHT MOVE. FIRE SHOOTS.', 'SHOOT THE ALIENS BEFORE THEY LAND.', spec.get('rule', 'HIDE BEHIND THE SHIELDS.')]),
             'ge_invaders.s', spec['desc'])
    g.pal = spec.get('pal', 'night')
    g.song = spec.get('song', {'seed': 1})
    g.lives = spec.get('lives', 3)
    t = g.tiles
    t.add('wall', gameart.WALLS['block'], 1)
    cols_t = spec.get('alcols', [5, 3, 7])
    for i in range(3):
        a0, b0, a1, b1 = alien_tiles(spec.get('seed', 1) * 10 + i)
        t.add('al%d_0l' % i, a0, cols_t[i])
        t.add('al%d_0r' % i, b0, cols_t[i])
        t.add('al%d_1l' % i, a1, cols_t[i])
        t.add('al%d_1r' % i, b1, cols_t[i])
    sc = spec.get('shieldcol', 5)
    t.add('sh0', ['.bbb', 'bccc', 'cccc', 'cccc', 'cccc', 'cccc', 'cccc', 'cccc'], sc)
    t.add('sh1', ['.b.b', 'b.cc', 'c.cc', 'ccc.', 'cc.c', 'c.cc', 'cccc', 'c.cc'], sc)
    t.add('sh2', ['....', '...c', '.c..', '..c.', 'c...', '.c.c', '..c.', 'c..c'], sc)
    e = g.equ
    e['T_WALL'] = t.code('wall')
    e['T_AL'] = t.code('al0_0l')
    e['T_SH'] = t.code('sh0')
    e['IV_ROWS'] = rows
    e['IV_COLS'] = cols
    e['IV_FIRE'] = spec.get('fire', 45)
    e['IV_SPEED'] = spec.get('speed', 24)
    e['IV_MIN'] = spec.get('minstep', 2)
    e['IV_NSH'] = len(spec.get('shields', [5, 14, 23, 32]))
    e['IV_SHROW'] = 19
    e['PY'] = 226
    e['IV_PY0'] = 214
    e['IV_COOL'] = spec.get('cool', 14)
    e['IV_BSPEED'] = spec.get('bspeed', 3)
    e['IV_UFOWAIT'] = 250
    if spec.get('rapid'):
        g.defines.append('#define IV_RAPID 1')
    if spec.get('ufo', True):
        g.defines.append('#define IV_UFO 1')
    g.defines.append('#define KEEP_SCREEN 1')
    types = spec.get('types', [0, 1, 1, 2, 2, 2])
    g.data = ('iv_shx .byt ' + ','.join(str(x) for x in spec.get('shields', [5, 14, 23, 32])) + '\n' +
              'iv_type .byt ' + ','.join(str(x) for x in types) + '\n')
    ship = gameart.ship(spec.get('seed', 1), up=True)
    g.sprites.add('ship', sprite_mc(ship))
    bul = ['.' * 11 + '##' + '.' * 11] * 6 + ['.' * 24] * 15
    bul = ['.' * 23 + '#'] * 0 + [('.' * 11 + '##' + '.' * 11)] * 7 + ['.' * 24] * 14
    bomb = [('.' * 11 + '##' + '.' * 11), ('.' * 10 + '####' + '.' * 10), ('.' * 11 + '##' + '.' * 11), ('.' * 10 + '.##.' + '.' * 10), ('.' * 11 + '##' + '.' * 11)] + ['.' * 24] * 16
    g.sprites.add('bul', sprite_hi(bul))
    g.sprites.add('bomb', sprite_hi(bomb))
    ufo = gameart.creature(spec.get('seed', 1) + 5, 'saucer', h=9)
    g.sprites.add('ufo', sprite_mc(ufo))
    e['SP_SHIP'] = g.sprites.ptr('ship')
    e['SP_BUL'] = g.sprites.ptr('bul')
    e['SP_BOMB'] = g.sprites.ptr('bomb')
    e['SP_UFO'] = g.sprites.ptr('ufo')
    g.how = spec.get('how', ['Shoot all the aliens. They march sideways, drop a row at the edge and speed up as there are fewer of them. Shields protect you but crumble. If they reach the ground, it is over. The bonus ship flying across the top scores extra.'])
    return g

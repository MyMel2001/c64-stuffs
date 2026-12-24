"""Vertical shooters"""
import gamegen
import gameart
from gamegen import Game, sprite_mc, sprite_hi

SHOT = ['.' * 24] * 3 + ['.........##.........'.ljust(24, '.')[:24]] * 0
STAR = ['....', '....', '....', '.c..', '....', '....', '....', '....']
STAR2 = ['....', '....', '..c.', '.ccc', '..c.', '....', '....', '....']


def shot_rows(kind):
    rows = ['.' * 24 for _ in range(21)]
    if kind == 'bolt':
        for y in range(6, 15):
            rows[y] = '.' * 11 + '##' + '.' * 11
    elif kind == 'orb':
        pat = ['..####..', '.######.', '########', '########', '########', '########', '.######.', '..####..']
        for i, p in enumerate(pat):
            rows[7 + i] = '.' * 8 + p + '.' * 8
    elif kind == 'diamond':
        pat = ['...##...', '..####..', '.######.', '########', '.######.', '..####..', '...##...']
        for i, p in enumerate(pat):
            rows[7 + i] = '.' * 8 + p + '.' * 8
    else:
        for y in range(5, 16):
            rows[y] = '.' * 10 + '####' + '.' * 10
    return rows


def build(spec):
    g = Game(spec['name'], spec['title'], spec['tagline'],
             ['MOVE YOUR SHIP WITH THE JOYSTICK.', 'FIRE TO SHOOT. CLEAR THE ENEMY WAVES.', spec.get('rule', 'DODGE THEIR SHOTS AND THEIR SHIPS.')],
             'ge_shooter.s', spec['desc'])
    g.pal = spec.get('pal', 'night')
    g.song = spec.get('song', {'seed': 1})
    g.lives = spec.get('lives', 3)
    t = g.tiles
    t.add('star0', STAR, spec.get('starcol', 3))
    t.add('star1', STAR2, 7)
    e = g.equ
    e['T_STAR'] = t.code('star0')
    seed = spec.get('seed', 1)
    ship = gameart.ship(seed, wing=spec.get('wing', True))
    e['SP_SHIP'] = g.sprites.add('ship', sprite_mc(ship))
    kind = spec.get('kind', 'bug')
    en = gameart.creature(seed + 100, kind)
    en2 = ['.' * 12] + en[:-1]
    e['SP_EN'] = g.sprites.add('en0', sprite_mc(en))
    g.sprites.add('en1', sprite_mc(en2))
    e['SP_SHOT'] = g.sprites.add('shot', sprite_hi(shot_rows(spec.get('shot', 'bolt'))))
    e['SP_ESHOT'] = g.sprites.add('eshot', sprite_hi(shot_rows(spec.get('eshot', 'orb'))))
    e['SH_C0'] = spec.get('c0', 1)
    cols = spec.get('ecols', [2, 5, 7, 4])
    for i in range(4):
        e['SH_C%d' % (i + 1)] = cols[i]
    e['SH_PAT'] = spec.get('pat', 0)
    e['SH_VY'] = spec.get('vy', 2)
    e['SH_SPAWN'] = spec.get('spawn', 60)
    e['SH_FIREMASK'] = spec.get('firemask', 31)
    e['SH_COOL'] = spec.get('cool', 9)
    e['SH_HP'] = spec.get('hp', 1)
    e['SH_PTS'] = spec.get('pts', 0x10)
    e['SH_QUOTA0'] = spec.get('quota', 8)
    if spec.get('spread'):
        g.defines.append('#define SH_SPREAD 1')
    if spec.get('aim'):
        g.defines.append('#define SH_AIM 1')
    g.data = ''
    g.how = ['Fly your ship with the joystick and hold fire to shoot. Each wave brings enemies that fly in patterns and shoot back; destroy enough of them to clear the level. ' + spec.get('how', 'Later levels are faster and bring more enemies.')]
    return g

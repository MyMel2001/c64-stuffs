"""Boulder dig games"""
import gamegen
import gameart
from gamegen import Game, sprite_mc

BOULD = ['.bb.', 'bccb', 'bcbc', 'bbcb', 'bcbb', 'bbcb', '.bb.', '....']
STEEL = ['cccc', 'cbbc', 'cbbc', 'cccc', 'cccc', 'cbbc', 'cbbc', 'cccc']
BRICKT = ['cccc', 'bbcb', 'cccc', 'cbbb', 'cccc', 'bbcb', 'cccc', 'cbbb']
MAN = [['.cc.', '.cc.', 'cccc', '.cc.', '.cc.', 'c..c', 'c..c', '....'],
       ['.cc.', '.cc.', 'cccc', '.cc.', '.cc.', '.cc.', 'c..c', 'c...']]
EXITC = ['cccc', 'c..c', 'c..c', 'c..c', 'c..c', 'c..c', 'c..c', 'cccc']
EXITO = [['cccc', 'cbbc', 'cbbc', 'cbbc', 'cbbc', 'cbbc', 'cbbc', 'cccc'], ['cccc', 'cbbc', 'cbcc', 'ccbc', 'cbbc', 'cbbc', 'cbbc', 'cccc']]
EXPL = ['c.cc', '.cc.', 'cccc', 'bccb', 'cccc', '.cc.', 'cc.c', 'c..c']
EN = [['c..c', '.cc.', 'cbbc', 'bccb', 'cbbc', '.cc.', 'c..c', '....'],
      ['c.c.', '.cc.', 'cbcc', '.ccb', 'cbcc', '.cc.', 'c.c.', '....'],
      ['c..c', '.cc.', 'cbbc', 'bccb', 'cbbc', '.cc.', 'c..c', '....'],
      ['.c.c', '.cc.', 'ccbc', 'bcc.', 'ccbc', '.cc.', '.c.c', '....']]


def build(spec):
    g = Game(spec['name'], spec['title'], spec['tagline'],
             ['DIG AROUND. PUSH ROCKS SIDEWAYS.', 'COLLECT GEMS TO OPEN THE EXIT.', spec.get('rule', 'DONT GET CRUSHED OR CAUGHT.')],
             'ge_boulder.s', spec['desc'])
    g.pal = spec.get('pal', 'coal')
    g.song = spec.get('song', {'seed': 1})
    g.lives = spec.get('lives', 3)
    t = g.tiles
    t.add('dirt', gameart.DIRT, spec.get('dirtcol', 2))
    t.add('steel', STEEL, 1)
    t.add('brick', BRICKT, 2)
    t.add('boulder', BOULD, spec.get('rockcol', 1))
    t.add('boulder2', BOULD, spec.get('rockcol', 1))
    t.add('gem', gameart.ITEMS[spec.get('gem', 'diamond')], spec.get('gemcol', 3))
    t.add('gem2', gameart.ITEMS[spec.get('gem', 'diamond')], spec.get('gemcol', 3))
    for i in range(4):
        t.add('en%d' % i, EN[i], spec.get('encol', 2))
    t.add('man0', MAN[0], 7)
    t.add('man1', MAN[1], 7)
    t.add('exitc', EXITC, 1)
    t.add('exito0', EXITO[0], 5)
    t.add('exito1', EXITO[1], 7)
    t.add('expl', EXPL, 2)
    e = g.equ
    for k, n in (('T_DIRT', 'dirt'), ('T_STEEL', 'steel'), ('T_BRICK', 'brick'), ('T_BOULD', 'boulder'), ('T_GEM', 'gem'),
                 ('T_EN', 'en0'), ('T_PLAYER', 'man0'), ('T_EXITC', 'exitc'), ('T_EXITO', 'exito0'), ('T_EXPL', 'expl')):
        e[k] = t.code(n)
    d = spec.get('dens', dict(gem=6, boulder=15, brick=3, empty=8))
    a = d['gem'] * 256 // 100
    b = a + d['boulder'] * 256 // 100
    c = b + d['brick'] * 256 // 100
    dd = c + d['empty'] * 256 // 100
    e['BD_T1'], e['BD_T2'], e['BD_T3'], e['BD_T4'] = a, b, c, dd
    e['BD_TICK'] = spec.get('tick', 6)
    e['BD_NEN'] = spec.get('enemies', 4)
    e['BD_TIME0'] = spec.get('time', 200)
    e['BD_SEED'] = spec.get('seed', 17)
    g.defines.append('#define KEEP_SCREEN_NO 1')
    g.data = ''
    g.how = ['Dig through the dirt with the joystick. Collect the gems you need (shown at the bottom) to open the exit, then walk into it. Rocks and gems fall when nothing is under them; you can push a rock sideways but a falling rock will crush you. The creatures patrol the tunnels, and a rock falling on one turns it into gems. Beat the clock.']
    return g

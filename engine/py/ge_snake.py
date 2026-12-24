"""Snake games"""
import random
import gamegen
import gameart
from gamegen import Game

START = (8, 14, 11, 13)   # x0, x1, y0, y1 kept free

MAPS = {
    'open': [],
    'pillars': [(10, 6, 3, 3), (27, 6, 3, 3), (10, 17, 3, 3), (27, 17, 3, 3)],
    'bars': [(20, 5, 12, 1), (20, 19, 12, 1), (6, 8, 1, 3), (6, 15, 1, 3)],
    'box': [(18, 8, 14, 1), (18, 17, 14, 1), (31, 8, 1, 10)],
    'rooms': [(18, 2, 1, 8), (18, 15, 1, 9), (28, 5, 1, 9), (28, 18, 1, 6)],
    'comb': [(18, 2, 1, 7), (22, 6, 1, 8), (26, 2, 1, 7), (30, 6, 1, 8), (34, 2, 1, 7), (22, 17, 1, 7), (26, 15, 1, 7), (30, 17, 1, 7)],
    'frame': [(4, 4, 10, 1), (26, 4, 10, 1), (4, 20, 10, 1), (26, 20, 10, 1), (4, 4, 1, 4), (35, 4, 1, 4), (4, 17, 1, 4), (35, 17, 1, 4)],
    'steps': [(20, 4, 3, 1), (23, 6, 3, 1), (26, 8, 3, 1), (20, 20, 3, 1), (23, 18, 3, 1), (26, 16, 3, 1), (33, 10, 1, 5)],
    'cross': [(20, 3, 1, 7), (20, 15, 1, 8), (24, 12, 12, 1), (6, 5, 1, 4), (6, 18, 1, 4)],
    'spiral': [(16, 5, 18, 1), (33, 5, 1, 14), (20, 18, 14, 1), (23, 10, 1, 9), (23, 10, 7, 1)],
}


def check_map(rects, name):
    for (x, y, w, h) in rects:
        if x + w > START[0] and x <= START[1] + 6 and y + h > START[2] and y <= START[3]:
            raise ValueError('map %s blocks the start' % name)


def encode_maps(names):
    lines = []
    for i, n in enumerate(names):
        check_map(MAPS[n], n)
        vals = []
        for r in MAPS[n]:
            vals += list(r)
        vals.append(255)
        lines.append('sn_map%d\n' % i + gamegen.byt(vals))
    lines.append('sn_maplo .byt ' + ','.join('<sn_map%d' % i for i in range(len(names))))
    lines.append('sn_maphi .byt ' + ','.join('>sn_map%d' % i for i in range(len(names))))
    return '\n'.join(lines) + '\n'


HEADS = {
    'round': (['.bb.', 'bbbb', 'cbbc', 'bbbb', 'bbbb', 'bbbb', 'bbbb', '.bb.'],),
}


def head_set(style):
    up = ['.bb.', 'bbbb', 'cbbc', 'bbbb', 'bbbb', 'bbbb', 'bbbb', '.bb.']
    if style == 'fang':
        up = ['.bb.', 'bbbb', 'cbbc', 'bbbb', 'bbbb', 'cbbc', 'b..b', '....']
    elif style == 'robot':
        up = ['bbbb', 'bccb', 'bbbb', 'cbbc', 'bbbb', 'bbbb', 'bbbb', 'bbbb']
    down = up[::-1]
    left = ['.bbb', 'bbbb', 'cbbb', 'bbbb', 'bbbb', 'cbbb', 'bbbb', '.bbb']
    right = [r[::-1] for r in left]
    return up, down, left, right


BODIES = {
    'round': ['.bb.', 'bccb', 'bbbb', 'bbbb', 'bbbb', 'bbbb', 'baab', '.bb.'],
    'scale': ['.bb.', 'bcbb', 'bbcb', 'bcbb', 'bbcb', 'bcbb', 'bbcb', '.bb.'],
    'block': ['bbbb', 'bccb', 'bccb', 'bbbb', 'bbbb', 'bccb', 'bccb', 'bbbb'],
    'ring': ['.bb.', 'b..b', 'b..b', '.bb.', '.bb.', 'b..b', 'b..b', '.bb.'],
    'stripe': ['bbbb', 'cccc', 'bbbb', 'bbbb', 'cccc', 'bbbb', 'bbbb', 'cccc'],
}


def build(spec):
    name = spec['name']
    g = Game(name, spec['title'], spec['tagline'],
             spec.get('controls', ['STEER THE SNAKE WITH THE JOYSTICK', 'OR W A S D. EAT AND GROW.', spec.get('rule', 'DO NOT CRASH.')]),
             'ge_snake.s', spec['desc'])
    g.pal = spec.get('pal', 'night')
    g.song = spec.get('song', {'seed': 1})
    g.lives = spec.get('lives', 3)
    t = g.tiles
    wall = spec.get('wall', 'block')
    cw, cb, ch, cf, cbn, cp = spec.get('cols', (6, 5, 5, 2, 7, 4))
    t.add('wall', gameart.WALLS[wall], cw)
    t.add('body', gameart.mirror(BODIES[spec.get('body', 'round')]) if False else BODIES[spec.get('body', 'round')], cb)
    hu, hd, hl, hr = head_set(spec.get('head', 'round'))
    for nm, rows in (('hu', hu), ('hd', hd), ('hl', hl), ('hr', hr)):
        t.add(nm, rows, ch)
    t.add('food', gameart.ITEMS[spec.get('food', 'apple')], cf)
    t.add('bonus', gameart.ITEMS[spec.get('bonusitem', 'star')], cbn)
    t.add('poison', gameart.SKULL, cp)
    e = g.equ
    e['T_WALL'] = t.code('wall')
    e['T_BODY'] = t.code('body')
    e['T_HEAD'] = t.code('hu')
    e['T_FOOD'] = t.code('food')
    e['T_BONUS'] = t.code('bonus')
    e['T_POISON'] = t.code('poison')
    e['SN_DELAY0'] = spec.get('delay0', 9)
    e['SN_MINDELAY'] = spec.get('mindelay', 3)
    e['SN_EVERYMASK'] = spec.get('everymask', 1)
    e['SN_GROW'] = spec.get('grow', 3)
    e['SN_FOODS'] = spec.get('foods', 12)
    e['SN_OBST'] = spec.get('obst', 0)
    e['SN_OBSTINC'] = spec.get('obstinc', 0)
    e['SN_POISON'] = spec.get('poison', 0)
    maps = spec.get('maps', ['open'])
    e['SN_NMAPS'] = len(maps)
    if spec.get('wrap'):
        g.defines.append('#define SN_WRAP 1')
    if spec.get('bonus'):
        g.defines.append('#define SN_BONUS 1')
    if spec.get('hunger'):
        g.defines.append('#define SN_HUNGER %d' % spec['hunger'])
    g.data = encode_maps(maps)
    g.how = spec.get('how', ['Eat the food to grow. Clear %d pieces of food to finish a level; every level starts a little faster.' % spec.get('foods', 12)] +
                      (['The border wraps around.'] if spec.get('wrap') else ['Walls, your own tail and the border are deadly.']))
    g.title_row = spec.get('title_row', 4)
    return g

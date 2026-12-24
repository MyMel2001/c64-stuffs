"""Scrolling road racers"""
import gamegen
import gameart
from gamegen import Game, sprite_mc

# (background = grass, multicolour 1 = kerb, multicolour 2 = road, border)
gamegen.PALETTES.update({
    'rc_green': (0, 5, 11, 5), 'rc_sand': (0, 9, 12, 9), 'rc_snow': (0, 1, 12, 14), 'rc_night': (0, 6, 11, 0),
    'rc_lava': (0, 2, 9, 2), 'rc_moon': (0, 11, 15, 11), 'rc_candy': (0, 10, 4, 10), 'rc_sea': (0, 14, 11, 14),
})
gamegen.SPR_MC.update({k: (10, 1) for k in ('rc_green', 'rc_sand', 'rc_snow', 'rc_night', 'rc_lava', 'rc_moon', 'rc_candy', 'rc_sea')})

GRASS = ['aaaa', 'aaca', 'aaaa', 'aaaa', 'acaa', 'aaaa', 'aaaa', 'aaac']
ROCK = ['aaaa', 'abba', 'bbbb', 'bbcb', 'bbbb', 'abba', 'aaaa', 'aaaa']
RD = ['bbbb'] * 8
DASH = ['bccb', 'bccb', 'bccb', 'bccb', 'bbbb', 'bbbb', 'bbbb', 'bbbb']
K0 = ['cccc'] * 4 + ['....'] * 4
K1 = ['....'] * 4 + ['cccc'] * 4
CONE = ['bbbb', '..a.', '.aca', '.aca', 'aaaa', 'bbbb', 'bbbb', 'bbbb']
CONE = ['bccb', 'bccb', 'b..b', 'bccb', 'b..b', 'cccc', 'bbbb', 'bbbb']
BARRIER = ['bbbb', 'cc..', 'cc..', 'bbbb', 'bbbb', 'bbbb', 'bbbb', 'bbbb']
HOLE = ['bbbb', 'b..b', '....', '....', 'b..b', 'bbbb', 'bbbb', 'bbbb']
COIN = ['bbbb', 'bccb', 'cbbc', 'cbbc', 'cbbc', 'bccb', 'bbbb', 'bbbb']


def build(spec):
    g = Game(spec['name'], spec['title'], spec['tagline'],
             ['STEER L/R. UP IS FASTER, DOWN SLOWER.', spec.get('rule', 'AVOID OBSTACLES AND OTHER CARS.'), 'REACH THE FINISH BEFORE TIME RUNS OUT.'],
             'ge_racer.s', spec['desc'])
    g.pal = spec['pal']
    g.song = spec.get('song', {'seed': 1})
    g.lives = spec.get('lives', 3)
    t = g.tiles
    col = spec.get('col', 1)
    t.add('grass', GRASS, col)
    t.add('road', RD, col)
    t.add('dash', DASH, col)
    t.add('k0', K0, col)
    t.add('k1', K1, col)
    t.add('coin', COIN, col)
    t.add('rock', ROCK, col)
    t.add('cone', CONE, col)
    t.add('barrier', BARRIER, col)
    t.add('hole', HOLE, col)
    e = g.equ
    e['T_G'] = t.code('grass')
    e['T_TREE'] = t.code('rock')
    e['T_RD'] = t.code('road')
    e['T_DASH'] = t.code('dash')
    e['T_K0'] = t.code('k0')
    e['T_K1'] = t.code('k1')
    e['T_ROCK'] = t.code('cone')
    e['T_OIL'] = t.code('barrier')
    e['T_HOLE'] = t.code('hole')
    e['T_COIN'] = t.code('coin')
    e['T_OB0'] = t.code('rock')
    e['T_OB1'] = t.code('hole')
    car = gameart.car(spec.get('seed', 1), True)
    e['SP_CAR'] = g.sprites.add('car', sprite_mc(car))
    e['SP_EN'] = g.sprites.add('en', sprite_mc(gameart.car(spec.get('seed', 1) + 5, True)))
    e['SPR_P'] = spec.get('pcol', 2)
    e['SPR_E1'] = spec.get('e1', 7)
    e['SPR_E2'] = spec.get('e2', 5)
    e['RC_W'] = spec.get('w', 14)
    e['RC_CURVE'] = spec.get('curve', 7)
    e['RC_OBS'] = spec.get('obs', 3)
    e['RC_NEN'] = spec.get('nen', 1)
    e['RC_TIME'] = spec.get('time', 60)
    e['RC_DIST'] = spec.get('dist', 100)
    # obstacle table: hole / cone / barrier / coin mixes
    names = {'cone': 'T_ROCK', 'barrier': 'T_OIL', 'hole': 'T_HOLE', 'coin': 'T_COIN', 'rock': 'T_TREE'}
    mix = spec.get('mix', ['cone', 'coin', 'barrier', 'cone', 'coin', 'hole', 'cone', 'coin'])
    g.data = 'rc_obs .byt ' + ','.join(names[m] for m in mix) + '\n'
    g.how = ['Steer your car with left and right; push up to go faster and down to slow. Cones, barriers, holes and rocks beside the road will wreck you, and the other cars are in your way. Coins give extra time. Driving on the grass slows you to a crawl. Reach the finish line (the distance counter at the bottom) before the clock runs out.']
    return g

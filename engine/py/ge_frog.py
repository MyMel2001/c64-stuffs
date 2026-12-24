"""Lane crossing games"""
import random
import gamegen
import gameart
from gamegen import Game, sprite_mc

VEH = {
    'car': dict(front=['....', '..cc', 'cccc', 'cbbc', 'cccc', '.aa.', '....', '....'],
                back=['....', 'cc..', 'cccc', 'bbbc', 'cccc', '.aa.', '....', '....'],
                mid=['....', 'cccc', 'cccc', 'bbbb', 'cccc', '.aa.', '....', '....']),
    'tank': dict(front=['....', '....', '.cc.', 'cccc', 'bbbb', 'aaaa', '....', '....'],
                 back=['....', '....', 'cc..', 'cccc', 'bbbb', 'aaaa', '....', '....'],
                 mid=['....', '..cc', 'cccc', 'cccc', 'bbbb', 'aaaa', '....', '....']),
    'bike': dict(front=['....', '..c.', '.cc.', '..cc', '.a.a', '.a.a', '....', '....'],
                 back=['....', '....', 'c...', 'ccc.', 'a.a.', 'a.a.', '....', '....'],
                 mid=['....', '....', 'cccc', '....', '....', '....', '....', '....']),
    'ufo': dict(front=['....', '..cc', '.ccc', 'bbbb', '.aa.', '....', '....', '....'],
                back=['....', 'cc..', 'ccc.', 'bbbb', '.aa.', '....', '....', '....'],
                mid=['....', 'cccc', 'cccc', 'bbbb', '.aa.', '....', '....', '....']),
    'boat': dict(front=['....', '.c..', '.cc.', 'cccc', 'bbbb', '.bb.', '....', '....'],
                 back=['....', '....', 'cc..', 'cccc', 'bbbb', '.bbb', '....', '....'],
                 mid=['....', '.c..', '.c..', 'cccc', 'bbbb', 'bbbb', '....', '....']),
}
LOGL = ['....', '....', 'bbbc', 'bbbb', 'bbbb', 'bbbc', '....', '....']
LOGM = ['....', '....', 'bbbb', 'cbbb', 'bbbc', 'bbbb', '....', '....']
LOGR = ['....', '....', 'cbbb', 'bbbb', 'bbbb', 'cbbb', '....', '....']
TURA = ['....', '.cc.', 'cbbc', 'cbbc', '.cc.', 'c..c', '....', '....']
TURB = ['....', '.cc.', 'cbbc', 'cbbc', '.cc.', '.cc.', '....', '....']
WATER = ['....', 'bbbb', '....', '....', '....', 'bbbb', '....', '....']
ROADT = ['....', '....', '....', '....', '....', '....', 'a.a.', '....']
GRASST = ['....', 'c...', '....', '..c.', '....', '.c..', '....', '...c']
SLOT = ['cccc', 'c..c', 'c..c', 'c..c', 'c..c', 'c..c', 'c..c', 'cccc']
BUSH = ['bbbb', 'cbcb', 'bcbb', 'bbbc', 'bcbb', 'cbbc', 'bcbb', 'bbbb']
FROG = ['.c.c', 'cccc', 'cbbc', 'cccc', '.cc.', 'c..c', 'c..c', '....']


def mir(rows):
    return [r[::-1] for r in rows]


def lane(r, dr, kind, lens, gap, veh):
    """a 40 tile cyclic pattern: tile *names* resolved later"""
    items = []
    total = 0
    while True:
        L = r.choice(lens)
        g = r.randint(*gap)
        if total + L + g > 40:
            if total + L + gap[0] <= 40:
                g = 40 - total - L
            else:
                break
        items.append((L, g))
        total += L + g
        if total >= 40:
            break
    if not items:
        items = [(lens[0], 40 - lens[0])]
        total = 40
    rem = 40 - total
    if rem > 0:
        L, g = items[-1]
        items[-1] = (L, g + rem)
    out = []
    for L, g in items:
        if kind == 'road':
            if dr == 1:
                obj = ['v_rb'] + ['v_m'] * (L - 2) + ['v_rf']
            else:
                obj = ['v_lf'] + ['v_m'] * (L - 2) + ['v_lb']
            if L == 1:
                obj = ['v_rf' if dr else 'v_lf']
        elif kind == 'log':
            obj = ['logL'] + ['logM'] * (L - 2) + ['logR']
        else:
            obj = ['turA' if i % 2 == 0 else 'turB' for i in range(L)]
        out += obj + [None] * g
    k = r.randrange(40)
    out = out[k:] + out[:k]
    return out


def build(spec):
    g = Game(spec['name'], spec['title'], spec['tagline'],
             ['HOP ONE STEP AT A TIME WITH THE STICK.', spec.get('rule', 'DODGE THE TRAFFIC AND RIDE THE LOGS.'), 'FILL ALL FIVE HOME SLOTS AT THE TOP.'],
             'ge_frog.s', spec['desc'])
    g.pal = spec.get('pal', 'night')
    g.song = spec.get('song', {'seed': 1})
    g.lives = spec.get('lives', 4)
    t = g.tiles
    veh = VEH[spec.get('veh', 'car')]
    vc = spec.get('vehcol', [2, 7, 3, 4, 6])
    nroad = spec.get('road', 5)
    nriver = spec.get('river', 5)
    tot = nroad + nriver
    if tot < 16:
        nroad = max(1, round(nroad * 16 / tot))
        nriver = 16 - nroad if nriver else 0
        nroad = 16 - nriver
    # hazard tiles: contiguous
    t.add('v_rb', veh['back'], vc[0])
    t.add('v_rf', veh['front'], vc[0])
    t.add('v_lf', mir(veh['front']), vc[0])
    t.add('v_lb', mir(veh['back']), vc[0])
    t.add('v_m', veh['mid'], vc[0])
    t.add('logL', LOGL, spec.get('logcol', 7))
    t.add('logM', LOGM, spec.get('logcol', 7))
    t.add('logR', LOGR, spec.get('logcol', 7))
    t.add('turA', TURA, spec.get('turcol', 5))
    t.add('turB', TURB, spec.get('turcol', 5))
    t.add('water', WATER, spec.get('watercol', 6))
    t.add('road', ROADT, spec.get('roadcol', 1))
    t.add('grass', GRASST, spec.get('grasscol', 5))
    t.add('slot', SLOT, 7)
    t.add('filled', FROG, 5)
    t.add('bush', BUSH, spec.get('bushcol', 5))
    e = g.equ
    e['T_HZ0'] = t.code('v_rb')
    e['T_HZ1'] = t.code('v_m')
    e['T_LG0'] = t.code('logL')
    e['T_LG1'] = t.code('turB')
    e['T_SLOT'] = t.code('slot')
    e['T_FILLED'] = t.code('filled')
    e['FR_HOMES'] = 5
    e['FR_TIME'] = spec.get('time', 45)
    e['SP_FROG'] = g.sprites.add('frog', sprite_mc([r + '........' for r in FROG] + ['.' * 12] * 13))
    nlev = 3
    e['FR_NLEV'] = nlev
    r = random.Random(spec.get('seed', 1))
    levels = []
    for lv in range(nlev):
        rows = {}
        # row 23: start (grass), 22.. roads, then median, then river, row 1 home
        rows[23] = ('safe', 0, 0, ['grass'] * 40)
        y = 22
        for i in range(nroad):
            dr = (i + lv) % 2
            pat = lane(r, dr, 'road', spec.get('vlens', [2, 2, 3]), (spec.get('gapmin', 3), spec.get('gapmax', 8) + 2 - lv // 2 * 0), veh)
            rows[y] = ('road', dr, r.randint(spec.get('pmin', 3), spec.get('pmax', 8)), pat)
            y -= 1
        nmed = 21 - nroad - nriver
        for i in range(nmed):
            rows[y] = ('safe', 0, 0, ['grass'] * 40)
            y -= 1
        for i in range(nriver):
            dr = (i + 1) % 2
            kind = 'turtle' if (spec.get('turtles') and i % 3 == 1) else 'log'
            lens = spec.get('tlens', [2, 3]) if kind == 'turtle' else spec.get('llens', [3, 4, 5])
            pat = lane(r, dr, kind, lens, (spec.get('rgapmin', 2), spec.get('rgapmax', 5)), veh)
            rows[y] = ('river', dr, r.randint(spec.get('rmin', 4), spec.get('rmax', 9)), pat)
            y -= 1
        assert y == 1, y
        home = ['bush'] * 40
        for k in range(5):
            c = 4 + k * 8
            home[c] = 'slot'
            home[c + 1] = 'slot'
        rows[1] = ('home', 0, 0, home)
        levels.append(rows)
    names = {None: None}
    out = []
    for lv, rows in enumerate(levels):
        out.append('fr_lev%d' % lv)
        for y in range(1, 24):
            kind, dr, per, pat = rows[y]
            ty = {'safe': 0, 'road': 1, 'river': 2, 'home': 3}[kind]
            codes = []
            for n in pat:
                if n is None:
                    n = 'water' if kind == 'river' else ('road' if kind == 'road' else 'grass')
                codes.append(t.code(n))
            out.append(' .byt %d,%d,%d' % (ty, dr, per))
            out.append(gamegen.byt(codes, per=20))
    out.append('fr_levlo .byt ' + ','.join('<fr_lev%d' % i for i in range(nlev)))
    out.append('fr_levhi .byt ' + ','.join('>fr_lev%d' % i for i in range(nlev)))
    out.append('fr_bl .byt 0,' + ','.join('<(fr_buf+%d)' % (40 * i) for i in range(23)))
    out.append('fr_bh .byt 0,' + ','.join('>(fr_buf+%d)' % (40 * i) for i in range(23)))
    g.data = '\n'.join(out) + '\n'
    g.how = ['Hop from the bottom of the screen to the five home slots at the top. Cross the roads without being hit and ride the logs and turtles over the water; the water and the bushes at the top are deadly. Riding a log carries you sideways - do not get carried off the screen. Beat the clock for each frog. Everything speeds up on later levels.']
    return g

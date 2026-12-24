"""Sokoban games: levels are built backwards from the solved state, so every one can be solved"""
import random
import gamegen
import gameart
from gamegen import Game

FLOOR = ['....', '....', '....', '....', '....', '....', '....', '...a']
GOALT = ['....', '....', '.cc.', 'c..c', 'c..c', '.cc.', '....', '....']
BOXES = {
    'crate': ['cccc', 'cbbc', 'cbbc', 'cbbc', 'cbbc', 'cbbc', 'cbbc', 'cccc'],
    'barrel': ['.cc.', 'cbbc', 'cccc', 'cbbc', 'cbbc', 'cccc', 'cbbc', '.cc.'],
    'gem': ['.cc.', 'cbbc', 'cbbc', 'cbbc', 'cbbc', 'cbbc', '.cc.', '....'],
    'chest': ['cccc', 'cccc', 'cbbc', 'cccc', 'cbbc', 'cbbc', 'cbbc', 'cccc'],
    'ball': ['.cc.', 'cbbc', 'cbcc', 'cccc', 'cccc', 'cccc', '.cc.', '....'],
}
MAN = ['.cc.', '.cc.', 'cccc', 'cccc', '.cc.', '.cc.', 'c..c', 'c..c']


def make_level(seed, w, h, nbox, wall_density=0.08, max_steps=160):
    r = random.Random(seed)
    for attempt in range(400):
        # interior size w x h; border of walls is added around
        grid = [[1 if (x in (0, w - 1) or y in (0, h - 1)) else 2 for x in range(w)] for y in range(h)]
        # a few wall blocks
        for _ in range(int(w * h * wall_density)):
            x, y = r.randrange(2, w - 2), r.randrange(2, h - 2)
            grid[y][x] = 1
        free = [(x, y) for y in range(h) for x in range(w) if grid[y][x] == 2]
        if len(free) < nbox * 3 + 4:
            continue
        # boxes start on goals (the solved state) away from the border cells' corners
        spots = [(x, y) for (x, y) in free if 1 < x < w - 2 and 1 < y < h - 2]
        if len(spots) < nbox + 2:
            continue
        goals = r.sample(spots, nbox)
        boxes = set(goals)
        occupied_free = [p for p in free if p not in boxes]
        if not occupied_free:
            continue
        p = r.choice(occupied_free)
        steps = 0
        moved = set()
        tries = 0
        while steps < max_steps and tries < 4000:
            tries += 1
            d = r.choice([(1, 0), (-1, 0), (0, 1), (0, -1)])
            q = (p[0] + d[0], p[1] + d[1])
            if grid[q[1]][q[0]] != 2 or q in boxes:
                continue
            back = (p[0] - d[0], p[1] - d[1])
            if back in boxes and r.random() < 0.8:
                boxes.remove(back)
                boxes.add(p)
                moved.add(len(moved))
                pulled = True
            p = q
            steps += 1
        if steps < 20:
            continue
        off = [b for b in boxes if b not in goals]
        if len(off) < max(1, nbox - 1):
            continue
        # no box may sit in a corner it cannot leave: boxes on a goal are fine
        bad = False
        for b in off:
            x, y = b
            if (grid[y - 1][x] == 1 or grid[y + 1][x] == 1) and (grid[y][x - 1] == 1 or grid[y][x + 1] == 1):
                bad = True
        if bad:
            continue
        cells = []
        for y in range(h):
            for x in range(w):
                c = grid[y][x]
                if (x, y) in goals and (x, y) in boxes:
                    c = 5
                elif (x, y) in goals:
                    c = 3
                elif (x, y) in boxes:
                    c = 4
                if (x, y) == p:
                    c = 7 if (x, y) in goals else 6
                cells.append(c)
        budget = min(255, steps + steps // 2 + 25)
        return [budget, w, h] + cells
    raise RuntimeError('no level')


def build(spec):
    g = Game(spec['name'], spec['title'], spec['tagline'],
             ['PUSH EVERY BOX ONTO A GOAL SPOT.', 'YOU CAN ONLY PUSH, NEVER PULL.', 'FIRE RESTARTS. MOVES ARE LIMITED.'],
             'ge_sokoban.s', spec['desc'])
    g.pal = spec.get('pal', 'night')
    g.song = spec.get('song', {'seed': 1})
    g.lives = spec.get('lives', 3)
    t = g.tiles
    t.add('wall', gameart.WALLS[spec.get('wall', 'brick')], spec.get('wallcol', 2))
    t.add('floor', FLOOR, spec.get('floorcol', 6))
    t.add('goal', GOALT, spec.get('goalcol', 7))
    t.add('box', BOXES[spec.get('box', 'crate')], spec.get('boxcol', 2))
    t.add('boxg', BOXES[spec.get('box', 'crate')], spec.get('boxgcol', 5))
    t.add('pl', MAN, 1)
    t.add('plg', MAN, 7)
    e = g.equ
    for k, n in (('T_WALL', 'wall'), ('T_FLOOR', 'floor'), ('T_GOAL', 'goal'), ('T_BOX', 'box'), ('T_BOXG', 'boxg'), ('T_PL', 'pl'), ('T_PLG', 'plg')):
        e[k] = t.code(n)
    levels = []
    nlev = spec.get('nlev', 8)
    r = random.Random(spec.get('seed', 1))
    for i in range(nlev):
        w = min(spec.get('wmax', 14), spec.get('w0', 9) + i)
        h = min(spec.get('hmax', 10), spec.get('h0', 7) + i // 2)
        nb = min(spec.get('bmax', 6), spec.get('b0', 2) + (i * spec.get('bstep', 5)) // 10)
        levels.append(make_level(r.randrange(10 ** 6), w, h, nb, spec.get('walls', 0.08), spec.get('steps', 100 + 8 * i)))
    e['SK_NLEV'] = nlev
    out = []
    for i, lv in enumerate(levels):
        out.append('sk_l%d' % i)
        out.append(gamegen.byt(lv, per=16))
    out.append('sk_levlo .byt ' + ','.join('<sk_l%d' % i for i in range(nlev)))
    out.append('sk_levhi .byt ' + ','.join('>sk_l%d' % i for i in range(nlev)))
    g.data = '\n'.join(out) + '\n'
    g.how = ['Push every box onto a goal spot (the rings). You can push one box at a time and never pull, so think ahead. The number of moves is limited; if it runs out you lose a life and the level starts again. Press fire to restart a level that has gone wrong. Every level can be solved.']
    return g

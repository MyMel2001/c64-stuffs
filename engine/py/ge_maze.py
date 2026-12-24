"""Maze chase games"""
import random
import gamegen
import gameart
from gamegen import Game, sprite_mc


def gen_maze(seed, loops=0.15, deadfix=True):
    r = random.Random(seed)
    H, W, HW = 11, 19, 10
    passage = set()

    def add(a, b):
        passage.add((a, b))
        passage.add((b, a))
        (r1, c1), (r2, c2) = a, b
        m1, m2 = (r1, 18 - c1), (r2, 18 - c2)
        passage.add((m1, m2))
        passage.add((m2, m1))

    seen = set()
    stack = [(r.randrange(H), r.randrange(HW))]
    seen.add(stack[0])
    while stack:
        cur = stack[-1]
        nb = []
        for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            n = (cur[0] + dr, cur[1] + dc)
            if 0 <= n[0] < H and 0 <= n[1] < HW and n not in seen:
                nb.append(n)
        if not nb:
            stack.pop()
            continue
        n = r.choice(nb)
        seen.add(n)
        add(cur, n)
        stack.append(n)
    # loops
    cells = [(a, b) for a in range(H) for b in range(HW)]
    for _ in range(int(H * HW * loops * 3)):
        a = r.choice(cells)
        dr, dc = r.choice([(1, 0), (-1, 0), (0, 1), (0, -1)])
        b = (a[0] + dr, a[1] + dc)
        if 0 <= b[0] < H and 0 <= b[1] < HW and (a, b) not in passage and r.random() < loops * 3:
            add(a, b)
    if deadfix:
        for a in cells:
            cnt = sum(1 for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)) if (a, (a[0] + dr, a[1] + dc)) in passage)
            if cnt <= 1:
                opts = []
                for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    b = (a[0] + dr, a[1] + dc)
                    if 0 <= b[0] < H and 0 <= b[1] < HW + 0 and (a, b) not in passage and b[1] <= HW - 1:
                        opts.append(b)
                if opts:
                    add(a, r.choice(opts))
    g = [[1] * 39 for _ in range(23)]
    for (rr, cc) in [(a, b) for a in range(H) for b in range(W)]:
        g[2 * rr + 1][2 * cc + 1] = 0
    for (a, b) in passage:
        (r1, c1), (r2, c2) = a, b
        g[r1 + r2 + 1][c1 + c2 + 1] = 0
    # the tunnel on the middle row
    g[11][0] = 2
    g[11][38] = 2
    # home and start
    for dc in range(-1, 2):
        g[11][19 + dc] = 2
    g[21][19] = 2
    for rr, cc in ((1, 1), (1, 37), (21, 1), (21, 37)):
        g[rr][cc] = 3
    return g


def encode(g):
    out = []
    for row in g:
        out += row
    return out


PAC_R_OPEN = ['.bb.', 'bbbb', 'bbb.', 'bb..', 'bb..', 'bbb.', 'bbbb', '.bb.']
PAC_CLOSED = ['.bb.', 'bbbb', 'bbbb', 'bbbb', 'bbbb', 'bbbb', 'bbbb', '.bb.']
PAC_D_OPEN = ['.bb.', 'bbbb', 'bbbb', 'bbbb', 'bbbb', 'bb.b', 'b..b', 'b..b']
GH = [['.bb.', 'bbbb', 'cbbc', 'bbbb', 'bbbb', 'bbbb', 'bbbb', 'b.b.'], ['.bb.', 'bbbb', 'cbbc', 'bbbb', 'bbbb', 'bbbb', 'bbbb', '.b.b']]
SC = [['.aa.', 'aaaa', 'acca', 'aaaa', 'aaaa', 'acac', 'aaaa', 'a.a.'], ['.cc.', 'cccc', 'caac', 'cccc', 'cccc', 'cacа'.replace('а', 'a'), 'cccc', '.c.c']]


def spr4(rows):
    """a 4x8 multicolour picture in the top left corner of a 12x21 sprite"""
    out = [r + '........' for r in rows]
    out += ['.' * 12] * (21 - len(out))
    return sprite_mc(out)


def build(spec):
    g = Game(spec['name'], spec['title'], spec['tagline'],
             spec.get('controls', ['STEER THROUGH THE MAZE WITH THE STICK.', 'EAT EVERY DOT. AVOID THE GHOSTS.', spec.get('rule', 'POWER PILLS TURN THE TABLES.')]),
             'ge_maze.s', spec['desc'])
    g.pal = spec.get('pal', 'night')
    g.song = spec.get('song', {'seed': 1})
    g.lives = spec.get('lives', 3)
    t = g.tiles
    t.add('wall', gameart.WALLS[spec.get('wall', 'block')], spec.get('wallcol', 6))
    t.add('dot', gameart.DOT, spec.get('dotcol', 7))
    t.add('pill', gameart.PILL, spec.get('pillcol', 1))
    t.add('fruit', gameart.ITEMS[spec.get('fruit', 'cherry')], 2)
    e = g.equ
    e['T_WALL'] = t.code('wall')
    e['T_DOT'] = t.code('dot')
    e['T_PILL'] = t.code('pill')
    e['T_FRUIT'] = t.code('fruit')
    ng = spec.get('ghosts', 4)
    e['MZ_NG'] = ng
    mazes = spec.get('mazes', [1, 2, 3])
    e['MZ_NMAZE'] = len(mazes)
    e['MZ_FRIGHT'] = spec.get('fright', 350)
    e['MZ_HOMEC'] = 19
    e['MZ_HOMER'] = 12
    e['MZ_PSC'] = 19
    e['MZ_PSR'] = 22
    e['MZ_FRUITAT'] = 60
    if spec.get('fruit_on', True):
        g.defines.append('#define MZ_FRUIT 1')
    g.defines.append('#define KEEP_SCREEN 1')
    out = []
    for i, sd in enumerate(mazes):
        gm = gen_maze(sd, spec.get('loops', 0.12))
        out.append('mz_map%d\n' % i + gamegen.byt(encode(gm), per=39))
    out.append('mz_maplo .byt ' + ','.join('<mz_map%d' % i for i in range(len(mazes))))
    out.append('mz_maphi .byt ' + ','.join('>mz_map%d' % i for i in range(len(mazes))))
    types = spec.get('types', [0, 2, 1, 3])
    out.append('mz_type .byt ' + ','.join(str(types[i % len(types)]) for i in range(4)))
    gcols = spec.get('gcols', [2, 3, 10, 8])
    out.append('mz_gcol .byt ' + ','.join(str(c) for c in gcols))
    out.append('mz_spdtab .byt ' + ','.join(str(x) for x in spec.get('spd', [3, 3, 7, 7, 255])))
    g.data = '\n'.join(out) + '\n'
    # sprites: player 8 blocks (dir*2+frame), ghost 2, scared 2
    def mirror(rows):
        return [r[::-1] for r in rows]
    right = PAC_R_OPEN
    left = mirror(PAC_R_OPEN)
    down = PAC_D_OPEN
    up = down[::-1]
    pac = []
    for rows in (up, down, left, right):
        pac.append(rows)
        pac.append(PAC_CLOSED)
    first = None
    for i, rows in enumerate(pac):
        p = g.sprites.add('pac%d' % i, spr4(rows))
        if first is None:
            first = p
    e['SP_PAC'] = first
    e['SP_GH'] = g.sprites.add('gh0', spr4(GH[0]))
    g.sprites.add('gh1', spr4(GH[1]))
    e['SP_SC'] = g.sprites.add('sc0', spr4(SC[0]))
    g.sprites.add('sc1', spr4(SC[1]))
    g.how = spec.get('how', ['Eat every dot in the maze to clear the level. The ghosts hunt you in different ways. Eat a power pill and for a while the ghosts turn blue and you can eat them for points. Use the tunnel at the side to escape. A bonus fruit appears when half the dots are gone.'])
    return g

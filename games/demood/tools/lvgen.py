"""Seeded level generator for DEMOOD: rooms on a coarse grid, a spanning tree of corridors, key locks
along the main path, secret closets, monsters and items scaled by a power setting.

make(...) returns a level dict like the hand-built ones in leveldata.py.  Every result is checked with
the level compiler's own reachability test, and the seed is bumped until one passes.
"""
import random

import levels
import spec

PALETTE = {
    1: "hhhb", 2: "hhbb", 3: "hbbc", 4: "bbcg", 5: "bcgv", 6: "cgvw", 7: "gvwe", 8: "gvwee",
    9: "vwegg", 10: "wegW",
}
START_CH = {(1, 0): "P", (0, 1): "J", (-1, 0): "V", (0, -1): "N"}
LOCKS = [("R", "k"), ("B", "l"), ("Y", "m")]
MAXTHINGS = 40


class Fail(Exception):
    pass


def make(name, seed, w=7, density=0.8, locks=1, secrets=1, power=3, styles="12", floor=11, dark=11,
         shapes=("rect", "pillars", "chamfer"), boss="", weapons="", extra="", mirror=False, doorp=0.3,
         big=False, minrooms=6, loops=0.3, barrels=2, trig=None, par=None):
    for k in range(200):
        try:
            lv = _try(random.Random(seed * 1000 + k), dict(
                name=name, w=w, density=density, locks=locks, secrets=secrets, power=power, styles=styles,
                floor=floor, dark=dark, shapes=shapes, boss=boss, weapons=weapons, extra=extra,
                mirror=mirror, doorp=doorp, big=big, minrooms=minrooms, loops=loops, barrels=barrels,
                trig=trig, par=par))
        except Fail:
            continue
        grid, doors, things, start = levels.parse(lv)
        problems, _ = levels.reachability(lv, grid, doors, things, start)
        if problems or len(things) > MAXTHINGS + 2 or len(doors) > 32:
            continue
        lv["seed_used"] = seed * 1000 + k
        return lv
    raise SystemExit("lvgen: could not build %s" % name)


def _connected(cells, adj):
    cells = set(cells)
    if not cells:
        return False
    seen = set()
    stack = [next(iter(cells))]
    while stack:
        c = stack.pop()
        if c in seen:
            continue
        seen.add(c)
        for n in adj(c):
            if n in cells and n not in seen:
                stack.append(n)
    return seen == cells


def _try(rng, p):
    w = p["w"]
    g = 30 // w
    ox = (32 - g * w) // 2
    hm = (w - 3) // 2
    cx_of = lambda i: ox + i * w + w // 2

    def adj(c):
        i, j = c
        return [(i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)]

    def rparams(c):
        lo = max(1, hm - 2) if p["big"] else 1
        r = dict(rl=rng.randint(lo, hm), rr=rng.randint(lo, hm), ru=rng.randint(lo, hm), rd=rng.randint(lo, hm),
                 shape=rng.choice(p["shapes"]), style=rng.choice(p["styles"]))
        small = min(r["rl"], r["rr"], r["ru"], r["rd"])
        if r["shape"] in ("pillars", "cross") and small < 2:
            r["shape"] = "rect"
        if r["shape"] == "chamfer" and (r["rl"] + r["rr"] < 2 or r["ru"] + r["rd"] < 2):
            r["shape"] = "rect"
        return r

    allcells = [(i, j) for j in range(g) for i in range(g)]
    minr = min(len(allcells), p["minrooms"])
    present = set(allcells)
    half = g // 2
    if p["mirror"]:
        if g % 2:
            raise Fail()
        pool = [c for c in allcells if c[0] < half]
        left = set(pool)
        order = pool[:]
        rng.shuffle(order)
        for c in order:
            if len(left) <= max(3, minr // 2):
                break
            if rng.random() > p["density"]:
                t = left - {c}
                if _connected(t, adj):
                    left = t
        rows = [j for j in range(g) if (half - 1, j) in left]
        if not rows:
            raise Fail()
        present = left | {(g - 1 - i, j) for (i, j) in left}
    else:
        order = allcells[:]
        rng.shuffle(order)
        for c in order:
            if len(present) <= minr:
                break
            if rng.random() > p["density"]:
                t = present - {c}
                if _connected(t, adj):
                    present = t
    if len(present) < 3:
        raise Fail()

    room = {}
    for c in sorted(present):
        if p["mirror"] and c[0] >= half:
            m = room[(g - 1 - c[0], c[1])]
            room[c] = dict(m, rl=m["rr"], rr=m["rl"])
        else:
            room[c] = rparams(c)
    for c, r in room.items():
        r["cx"] = cx_of(c[0])
        r["cy"] = cx_of(c[1])

    # edges
    edges = []
    for (i, j) in present:
        if (i + 1, j) in present:
            edges.append(((i, j), (i + 1, j)))
        if (i, j + 1) in present:
            edges.append(((i, j), (i, j + 1)))
    parent = {c: c for c in present}

    def find(c):
        while parent[c] != c:
            parent[c] = parent[parent[c]]
            c = parent[c]
        return c

    tree = []
    if p["mirror"]:
        lefte = [e for e in edges if e[0][0] < half and e[1][0] < half]
        rng.shuffle(lefte)
        for a, b in lefte:
            if find(a) != find(b):
                parent[find(a)] = find(b)
                tree.append((a, b))
        mir = lambda c: (g - 1 - c[0], c[1])
        tree += [(mir(a), mir(b)) for a, b in tree]
        j = rng.choice(rows)
        tree.append(((half - 1, j), (half, j)))
    else:
        rng.shuffle(edges)
        for a, b in edges:
            if find(a) != find(b):
                parent[find(a)] = find(b)
                tree.append((a, b))
    if len(tree) != len(present) - 1:
        raise Fail()

    nbr = {c: [] for c in present}
    for a, b in tree:
        nbr[a].append(b)
        nbr[b].append(a)

    def bfs(src, banned=()):
        dist = {src: 0}
        par = {src: None}
        q = [src]
        for c in q:
            for n in nbr[c]:
                if n in dist or (c, n) in banned or (n, c) in banned:
                    continue
                dist[n] = dist[c] + 1
                par[n] = c
                q.append(n)
        return dist, par

    u = rng.choice(sorted(present))
    d0, _ = bfs(u)
    start = max(sorted(present), key=lambda c: (d0[c], rng.random()))
    dist, par = bfs(start)
    exitc = max(sorted(present), key=lambda c: (dist[c], rng.random()))
    path = [exitc]
    while par[path[-1]] is not None:
        path.append(par[path[-1]])
    path.reverse()                      # start .. exit
    pedges = [(path[i], path[i + 1]) for i in range(len(path) - 1)]
    nlock = min(p["locks"], max(0, len(pedges) - 1))
    lockidx = []
    for j in range(nlock):
        k = max(1, int(len(pedges) * (j + 1) / (nlock + 1)))
        while k in lockidx and k < len(pedges) - 1:
            k += 1
        lockidx.append(k)
    lockidx = sorted(set(lockidx))
    nlock = len(lockidx)
    lockedge = {pedges[k]: LOCKS[n] for n, k in enumerate(lockidx)}
    locked = list(lockedge)

    # extra loops, only inside one lock segment
    seg = {}
    for c in present:
        d, _ = bfs(c, banned=locked)
        seg[c] = frozenset(d)
    extra_edges = []
    for a, b in edges:
        if (a, b) in tree or (b, a) in tree:
            continue
        if b in seg[a] and rng.random() < p["loops"]:
            if p["mirror"]:
                continue
            extra_edges.append((a, b))
    allroads = tree + extra_edges

    # ---- carve -------------------------------------------------------------------------------
    solid = [[True] * 32 for _ in range(32)]
    owner = [[None] * 32 for _ in range(32)]
    grid = [["#"] * 32 for _ in range(32)]
    floors = {}
    for c, r in room.items():
        cx, cy = r["cx"], r["cy"]
        tiles = set()
        for y in range(cy - r["ru"], cy + r["rd"] + 1):
            for x in range(cx - r["rl"], cx + r["rr"] + 1):
                tiles.add((x, y))
        sh = r["shape"]
        if sh == "cross":
            tiles = {(x, y) for (x, y) in tiles if abs(x - cx) <= 1 or abs(y - cy) <= 1}
        elif sh == "chamfer":
            for (x, y) in ((cx - r["rl"], cy - r["ru"]), (cx + r["rr"], cy - r["ru"]),
                           (cx - r["rl"], cy + r["rd"]), (cx + r["rr"], cy + r["rd"])):
                tiles.discard((x, y))
        elif sh == "pillars":
            a = max(1, min(r["rl"], r["rr"]) - 1)
            b = max(1, min(r["ru"], r["rd"]) - 1)
            for sx in (-1, 1):
                for sy in (-1, 1):
                    tiles.discard((cx + sx * a, cy + sy * b))
        floors[c] = tiles
        for (x, y) in tiles:
            solid[y][x] = False
            owner[y][x] = c

    doorchars = {}
    corridor = {}
    for a0, b0 in allroads:
        a, b = min(a0, b0), max(a0, b0)
        ra, rb = room[a], room[b]
        if a[1] == b[1]:      # horizontal, a is left
            y = ra["cy"]
            tl = [(x, y) for x in range(ra["cx"] + ra["rr"] + 1, rb["cx"] - rb["rl"])]
        else:                 # vertical, a is above
            x = ra["cx"]
            tl = [(x, y) for y in range(ra["cy"] + ra["rd"] + 1, rb["cy"] - rb["ru"])]
        if not tl:
            raise Fail()
        corridor[(a, b)] = tl
        for (x, y) in tl:
            solid[y][x] = False
        k = len(tl) // 2
        if (a0, b0) in lockedge:
            doorchars[tl[k]] = lockedge[(a0, b0)][0]
        elif (b0, a0) in lockedge:
            doorchars[tl[k]] = lockedge[(b0, a0)][0]
        elif rng.random() < p["doorp"]:
            doorchars[tl[k]] = "D"

    # paint walls
    def style_at(x, y):
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, 1), (1, -1), (-1, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < 32 and 0 <= ny < 32 and owner[ny][nx] is not None:
                return room[owner[ny][nx]]["style"]
        return None

    fill = p["styles"][0]
    for y in range(32):
        for x in range(32):
            if solid[y][x]:
                grid[y][x] = style_at(x, y) or fill
            else:
                grid[y][x] = "."
    for (x, y), ch in doorchars.items():
        grid[y][x] = ch

    # exit switch on a free wall of the exit room
    er = room[exitc]
    sides = [(0, -1), (0, 1), (-1, 0), (1, 0)]
    rng.shuffle(sides)
    exit_pos = None
    for dx, dy in sides:
        if dx == 0:
            ty = er["cy"] - er["ru"] - 1 if dy < 0 else er["cy"] + er["rd"] + 1
            tx = er["cx"]
        else:
            tx = er["cx"] - er["rl"] - 1 if dx < 0 else er["cx"] + er["rr"] + 1
            ty = er["cy"]
        if 0 < tx < 31 and 0 < ty < 31 and solid[ty][tx] and (tx, ty) not in doorchars:
            if grid[ty][tx] not in "XD":
                exit_pos = (tx, ty)
                grid[ty][tx] = "X"
                break
    if exit_pos is None:
        raise Fail()

    used = set()
    thing_count = [0]

    def put(ch, x, y):
        grid[y][x] = ch
        used.add((x, y))
        thing_count[0] += 1

    # start
    sr = room[start]
    nxt = path[1]
    dxy = (nxt[0] - start[0], nxt[1] - start[1])
    sx, sy = sr["cx"], sr["cy"]
    grid[sy][sx] = START_CH[dxy]
    used.add((sx, sy))

    def free(c, avoid_cross=False, near=None, mind=0, maxd=99):
        out = []
        r = room[c]
        for (x, y) in sorted(floors[c]):
            if (x, y) in used or grid[y][x] != ".":
                continue
            if avoid_cross and (x == r["cx"] or y == r["cy"]):
                continue
            if near is not None:
                d = max(abs(x - near[0]), abs(y - near[1]))
                if d < mind or d > maxd:
                    continue
            out.append((x, y))
        return out

    def pick(c, **kw):
        t = free(c, **kw)
        if not t:
            return None
        return rng.choice(t)

    others = [c for c in sorted(present) if c != start and c != exitc]
    cdepth = dist
    maxd = max(dist.values()) or 1

    # secret closets
    nsec = 0
    secret_tiles = []
    for _ in range(p["secrets"]):
        placed = False
        cand = [(c, s) for c in sorted(present) for s in range(4)]
        rng.shuffle(cand)
        for c, s in cand:
            r = room[c]
            if s == 0:
                dx, dy, dtx, dty = 1, 0, r["cx"] + r["rr"] + 1, r["cy"]
            elif s == 1:
                dx, dy, dtx, dty = -1, 0, r["cx"] - r["rl"] - 1, r["cy"]
            elif s == 2:
                dx, dy, dtx, dty = 0, 1, r["cx"], r["cy"] + r["rd"] + 1
            else:
                dx, dy, dtx, dty = 0, -1, r["cx"], r["cy"] - r["ru"] - 1
            # closet interior 3 deep x 3 wide beyond the door, with a solid margin
            cells_ = []
            ok = True
            for depth in range(1, 4):
                for lat in (-1, 0, 1):
                    x = dtx + dx * depth + (lat if dx == 0 else 0)
                    y = dty + dy * depth + (lat if dy == 0 else 0)
                    cells_.append((x, y))
            for depth in range(0, 5):
                for lat in (-2, -1, 0, 1, 2):
                    x = dtx + dx * depth + (lat if dx == 0 else 0)
                    y = dty + dy * depth + (lat if dy == 0 else 0)
                    if not (1 <= x <= 30 and 1 <= y <= 30) or not solid[y][x] or grid[y][x] in "XDRBYSst":
                        ok = False
            if not ok or not solid[dty][dtx] or (dtx, dty) in doorchars:
                continue
            for (x, y) in cells_:
                grid[y][x] = "."
                solid[y][x] = False
            grid[dty][dtx] = rng.choice("Sst")
            secret_tiles.append(cells_)
            nsec += 1
            placed = True
            break
        if not placed:
            break

    # key rooms
    keyroom = {}
    prev = {start}
    for n, k in enumerate(lockidx):
        e = pedges[k]
        reg, _ = bfs(start, banned=[e])
        cand = [c for c in reg if c not in prev and c != start and c != exitc]
        if not cand:
            cand = [c for c in reg if c != start and c != exitc]
        if not cand:
            raise Fail()
        deep = sorted(cand, key=lambda c: (len(nbr[c]) == 1, dist[c]), reverse=True)
        keyroom[n] = rng.choice(deep[:max(1, len(deep) // 2 + 1)])
        prev = set(reg)

    for n, c in keyroom.items():
        t = pick(c, avoid_cross=True) or pick(c)
        if not t:
            raise Fail()
        put(LOCKS[n][1], *t)
    for ch in p["weapons"]:
        c = sorted(others, key=lambda c: dist[c])[int(len(others) * 0.45)] if others else start
        t = pick(c, avoid_cross=True) or pick(c)
        if not t:
            raise Fail()
        put(ch, *t)
        # a guard next to it
    # item pool
    pw = p["power"]
    pool = list("++++--A" + "!!|=")
    if pw >= 3:
        pool += list("H")
    if pw >= 4:
        pool += list("^r")
    if pw >= 6:
        pool += list("+A")
    if pw >= 7:
        pool += list("*C")
    if pw >= 9:
        pool += list("+r")
    pool += list(p["extra"])
    secrets_goodies = []
    valuable = [ch for ch in pool if ch in "AHrC"] + [ch for ch in pool if ch == "+"][:2]
    for cells_ in secret_tiles:
        pick_t = rng.sample(cells_, min(len(cells_), 3))
        for t in pick_t:
            if valuable:
                ch = valuable.pop(0)
                pool.remove(ch)
                put(ch, *t)
    # start room gets some basics
    for ch in ("!", "+"):
        if ch in pool:
            t = pick(start, near=(sx, sy), mind=2)
            if t:
                pool.remove(ch)
                put(ch, *t)
    rng.shuffle(pool)
    spots = others[:] or [exitc]
    for i, ch in enumerate(pool):
        c = spots[i % len(spots)]
        t = pick(c) or pick(start)
        if t:
            put(ch, *t)
    # barrels
    for i in range(p["barrels"]):
        c = rng.choice(others or [exitc])
        t = pick(c, avoid_cross=True)
        if t:
            put("o", *t)

    # monsters
    nmon = min(14 + 2 * pw, MAXTHINGS - thing_count[0] - len(p["boss"]))
    pal = PALETTE[min(10, max(1, pw))]
    rooms_w = []
    for c in sorted(present):
        if c == exitc and p["boss"]:
            area = len(floors[c]) * 0.5
        elif c == start:
            area = 0.0
        else:
            area = len(floors[c]) * (0.4 + dist[c] / maxd)
        rooms_w.append((c, area))
    total_w = sum(a for _, a in rooms_w) or 1.0
    placed_m = 0
    guard = 0
    while placed_m < nmon and guard < 600:
        guard += 1
        roll = rng.random() * total_w
        acc = 0.0
        chosen = rooms_w[-1][0]
        for c, a in rooms_w:
            acc += a
            if roll <= acc:
                chosen = c
                break
        ratio = dist[chosen] / maxd
        idx = int(min(0.999, max(0.0, ratio * 0.6 + rng.random() * 0.5)) * len(pal))
        ch = pal[idx]
        t = pick(chosen, near=(sx, sy), mind=5) if chosen == start else pick(chosen)
        if not t:
            continue
        put(ch, *t)
        placed_m += 1
    if p["boss"]:
        ex, ey = exit_pos
        for ch in p["boss"]:
            t = pick(exitc, near=(ex, ey), maxd=5)
            if not t:
                t = pick(exitc)
            if not t:
                raise Fail()
            put(ch, *t)

    # a few guards beside the weapon / keys are skipped on purpose: monsters roam in
    rows = ["".join(r) for r in grid]
    par = p["par"] or (90 + 14 * len(present) + 5 * pw)
    lv = dict(name=p["name"], ceil=0, floor=p["floor"], dark=p["dark"], par=par, map=rows)
    if p["trig"]:
        lv["trig"] = p["trig"]
    return lv


def preview(lv):
    out = ["%s  (seed %s)" % (lv["name"], lv.get("seed_used"))]
    out += lv["map"]
    return "\n".join(out)

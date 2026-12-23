"""DEMOOD levels, built with a tiny carve-the-rock builder.  See levels.py for the legend."""


class B:
    def __init__(self, wall="1"):
        self.g = [[wall] * 32 for _ in range(32)]

    def room(self, x0, y0, x1, y1, wall=None):
        if wall:
            for y in range(y0 - 1, y1 + 2):
                for x in range(x0 - 1, x1 + 2):
                    if 0 <= x < 32 and 0 <= y < 32 and self.g[y][x] != ".":
                        self.g[y][x] = wall
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.g[y][x] = "."
        return self

    def fill(self, x0, y0, x1, y1, ch):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.g[y][x] = ch
        return self

    def put(self, x, y, ch):
        self.g[y][x] = ch
        return self

    def many(self, ch, *pts):
        for (x, y) in pts:
            self.g[y][x] = ch
        return self

    def rows(self):
        return ["".join(r) for r in self.g]


def level1():
    b = B("1")
    b.room(2, 24, 8, 29, "1")                 # A: start
    b.room(10, 22, 18, 29, "2")               # B
    b.room(14, 14, 15, 21, "1")               # corridor north
    b.room(8, 8, 22, 13, "6")                 # C: big hall
    b.room(2, 9, 6, 13, "3")                  # D: west closet
    b.room(24, 9, 29, 11, "1")                # east passage
    b.room(24, 2, 29, 7, "7")                 # E: key room
    b.room(10, 2, 20, 6, "5")                 # F: exit room
    b.room(20, 20, 29, 29, "3")               # G: east wing
    b.room(16, 24, 19, 27, "1")               # link B-G
    b.put(9, 27, "D")
    b.put(14, 21, "D").put(15, 21, "D")
    b.put(7, 11, "D")
    b.put(23, 10, "D")
    b.put(15, 7, "R")
    b.put(19, 26, "D")
    b.put(26, 8, "D")
    b.put(26, 12, "D")
    b.room(26, 12, 26, 19, "1")               # link east passage down to G
    b.room(27, 17, 29, 19, "1")
    b.put(26, 20, "D")
    b.put(15, 1, "X")
    b.many("2", (13, 1), (14, 1), (16, 1), (17, 1))
    # pillars
    b.fill(12, 10, 12, 11, "2").fill(18, 10, 18, 11, "2")
    b.fill(5, 26, 5, 27, "2")
    b.fill(13, 25, 13, 26, "2").fill(16, 25, 16, 26, "2")
    b.fill(23, 24, 23, 25, "2").fill(26, 24, 26, 25, "2")
    # things
    b.put(3, 27, "P")
    b.many("!", (7, 25), (7, 28))
    b.many("h", (12, 24), (16, 28))
    b.put(11, 28, "o")
    b.many("h", (10, 10), (20, 12))
    b.put(15, 9, "b")
    b.many("+", (9, 9), (21, 9))
    b.many("|", (14, 12))
    b.many("A", (3, 10))
    b.many("$", (5, 12))
    b.many("=", (3, 12))
    b.many("k", (27, 4))
    b.many("c", (26, 5), (28, 6))
    b.many("h", (27, 10))
    b.many("g", (24, 26))
    b.many("c", (28, 22))
    b.many("-", (21, 21), (27, 27))
    b.many("H", (29, 28))
    b.many("!", (22, 28), (25, 21))
    b.many("o", (21, 27), (28, 25))
    b.many("h", (14, 3), (19, 4))
    b.many("+", (12, 3))
    return dict(name="HANGAR ZERO", ceil=0, floor=11, dark=11, par=150, map=b.rows())



def link(b, x0, y0, x1, y1, wall, door=None):
    """1-wide passage with an optional door at (door)."""
    b.room(x0, y0, x1, y1, wall)
    if door:
        b.put(door[0], door[1], door[2])
    return b


# ---------------------------------------------------------------------------------------------
def level2():
    """COOLANT LOOPS: a ring corridor around the pump hall."""
    b = B("6")
    b.fill(2, 3, 29, 29, ".")
    b.fill(6, 7, 25, 25, "8")
    b.room(10, 11, 21, 21, "7")
    b.room(15, 7, 15, 10, "7")
    b.put(15, 10, "D")
    b.room(15, 22, 15, 25, "7")
    b.put(15, 22, "D")
    b.put(15, 1, ".").put(15, 0, "X").put(15, 2, "B")
    # secret closets in the inner block
    b.room(7, 8, 9, 9, "7").put(6, 8, "S")
    b.room(22, 8, 24, 9, "7").put(25, 8, "s")
    b.room(7, 23, 9, 24, "7").put(6, 24, "s")
    b.room(22, 23, 24, 24, "7").put(25, 24, "S")
    # pipes in the ring
    for (x, y) in ((4, 12), (4, 18), (27, 12), (27, 18), (12, 4), (18, 4), (12, 27), (18, 27)):
        b.put(x, y, "7")
    b.fill(8, 5, 8, 6, "7").fill(23, 5, 23, 6, "7").fill(8, 26, 8, 27, "7").fill(23, 26, 23, 27, "7")
    b.put(3, 27, "P")
    b.many("!", (5, 27), (3, 22))
    b.many("h", (4, 15), (3, 6), (14, 4), (22, 4), (28, 10), (28, 22), (20, 27), (10, 27))
    b.many("b", (28, 15), (16, 5), (10, 28))
    b.many("o", (4, 9), (27, 9), (27, 21))
    b.many("+", (3, 10), (28, 26))
    b.many("=", (14, 28))
    b.many("|", (28, 5))
    # central hall
    b.many("l", (15, 16))
    b.many("%", (12, 13))
    b.many("h", (18, 13), (13, 19), (19, 19))
    b.many("b", (18, 16))
    b.many("A", (8, 9))
    b.many("-", (23, 9), (8, 24))
    b.many("H", (23, 24))
    b.many("c", (20, 20))
    return dict(name="COOLANT LOOPS", ceil=0, floor=6, dark=14, par=170, map=b.rows())


def level3():
    """REFINERY ROW: a long spine with six work rooms."""
    b = B("1")
    b.room(2, 14, 28, 17, "2")
    b.room(2, 3, 8, 10, "9")
    b.room(11, 3, 19, 10, "9")
    b.room(22, 3, 29, 10, "9")
    b.room(2, 21, 8, 28, "9")
    b.room(11, 21, 19, 28, "9")
    b.room(22, 21, 29, 28, "9")
    for x0, x1 in ((5, 5), (15, 15), (26, 26)):
        link(b, x0, 11, x1, 13, "2", (x0, 11, "D"))
        link(b, x0, 18, x1, 20, "2", (x0, 20, "D"))
    b.put(29, 15, "R").put(30, 15, ".").put(31, 15, "X")
    b.put(3, 15, "P")
    # crates and tanks
    b.fill(13, 5, 13, 6, "2").fill(17, 5, 17, 6, "2").fill(13, 8, 13, 9, "2").fill(17, 8, 17, 9, "2")
    b.fill(24, 5, 25, 5, "2").fill(24, 8, 25, 8, "2")
    b.fill(4, 23, 6, 23, "2").fill(4, 26, 6, 26, "2")
    b.fill(13, 23, 17, 23, "2").fill(13, 26, 17, 26, "2")
    b.fill(24, 23, 24, 26, "2").fill(27, 23, 27, 26, "2")
    b.fill(9, 15, 9, 16, "2").fill(21, 15, 21, 16, "2")
    # spine
    b.many("h", (8, 14), (13, 17), (19, 14), (25, 17))
    b.many("o", (11, 14), (23, 16))
    b.many("!", (5, 17), (14, 15))
    # NW
    b.many("h", (4, 5), (7, 8)).many("+", (3, 4)).many("=", (7, 4)).many("A", (3, 9))
    # N centre
    b.many("c", (15, 4), (12, 9)).many("b", (18, 5)).many("|", (11, 4)).many("&", (18, 9))
    # NE: red key
    b.many("k", (28, 4)).many("c", (23, 4), (27, 9)).many("b", (23, 9)).many("o", (26, 6))
    # SW
    b.many("h", (3, 25), (7, 22)).many("b", (3, 22)).many("H", (7, 27)).many("-", (4, 27))
    # S centre
    b.many("c", (12, 22), (18, 27)).many("g", (15, 25)).many("+", (12, 27)).many("^", (18, 22))
    # SE
    b.many("c", (23, 22), (28, 27)).many("g", (28, 23)).many("r", (23, 27)).many("%", (25, 25)).many("+", (29, 22))
    b.many("-", (21, 26), (9, 4))
    return dict(name="REFINERY ROW", ceil=0, floor=9, dark=9, par=190, map=b.rows())


def level4():
    """COMMAND DECK: a hub with four arms."""
    b = B("4")
    b.room(13, 13, 18, 18, "5")
    b.room(12, 3, 19, 10, "5")
    b.room(2, 12, 9, 19, "5")
    b.room(22, 12, 29, 19, "5")
    b.room(10, 23, 21, 29, "5")
    link(b, 15, 11, 15, 12, "5", (15, 11, "B"))
    link(b, 10, 15, 12, 15, "5", (12, 15, "D"))
    link(b, 19, 15, 21, 15, "5", (19, 15, "D"))
    link(b, 15, 19, 15, 22, "5", (15, 19, "D"))
    b.put(15, 2, "Y").put(15, 1, ".").put(15, 0, "X")
    b.put(15, 28, "N")
    # decoration
    b.fill(14, 5, 14, 8, "7").fill(17, 5, 17, 8, "7")
    b.fill(4, 14, 4, 17, "7").fill(7, 14, 7, 17, "7")
    b.fill(24, 14, 24, 17, "7").fill(27, 14, 27, 17, "7")
    b.fill(12, 25, 12, 27, "7").fill(19, 25, 19, 27, "7")
    b.many("!", (13, 28), (17, 28)).many("h", (11, 25), (20, 25), (15, 25))
    b.many("-", (11, 28)).many("+", (20, 28))
    # hub
    b.many("g", (14, 14), (17, 17)).many("b", (14, 17))
    # west: blue key + lobber
    b.many("l", (3, 15)).many("&", (8, 13)).many("^", (3, 13), (8, 18)).many("c", (5, 18), (6, 13)).many("g", (5, 15)).many("A", (3, 18))
    # east: yellow key
    b.many("m", (28, 15)).many("g", (26, 13), (26, 18)).many("c", (23, 15), (28, 12)).many("b", (25, 17)).many("+", (23, 18)).many("*", (28, 19))
    # north: the deck
    b.many("g", (13, 4), (18, 4)).many("c", (15, 9), (13, 8), (18, 7)).many("b", (16, 6)).many("w", (15, 4)).many("r", (13, 10)).many("+", (18, 10)).many("A", (12, 3))
    b.many("o", (13, 6), (18, 9))
    b.many("-", (4, 12), (27, 12))
    return dict(name="COMMAND DECK", ceil=0, floor=11, dark=12, par=220, map=b.rows())


def level5():
    """SPECIMEN VAULTS: a 3x3 grid of cells joined by short passages."""
    b = B("7")
    xs = (2, 13, 24)
    ys = (2, 13, 24)
    for yi in range(3):
        for xi in range(3):
            b.room(xs[xi], ys[yi], xs[xi] + 5, ys[yi] + 5, "6")
    # horizontal passages
    for yi in range(3):
        for xi in range(2):
            x0 = xs[xi] + 6
            y = ys[yi] + 2
            b.room(x0, y, x0 + 4, y, "6")
    # vertical passages
    for xi in range(3):
        for yi in range(2):
            y0 = ys[yi] + 6
            x = xs[xi] + 2
            b.room(x, y0, x, y0 + 4, "6")
    # doors (all passages are closed by a door)
    for yi in range(3):
        for xi in range(2):
            b.put(xs[xi] + 6, ys[yi] + 2, "D")
    for xi in range(3):
        for yi in range(2):
            b.put(xs[xi] + 2, ys[yi] + 6, "D")
    # the way to the exit vault is blue
    b.put(24 - 1 - 0, 4, "B")
    b.put(24 + 5 - 3, 1, ".")
    b.put(24 + 2, 1, ".").put(24 + 2, 0, "X")
    b.put(24 + 2, 2 + 0, ".")
    b.put(4, 27, "P")
    b.put(4, 27, "N")
    # bottom row (start, west) -> middle row -> top row
    b.many("!", (3, 25)).many("h", (6, 28)).many("-", (7, 28))
    b.many("h", (15, 27)).many("b", (17, 29)).many("+", (17, 27))
    b.many("w", (26, 26)).many("c", (28, 25)).many("=", (29, 29)).many("^", (24, 25))
    b.many("c", (3, 15)).many("g", (4, 14)).many("&", (2, 17)).many("+", (6, 14))
    b.many("v", (15, 15), (17, 17)).many("*", (14, 14)).many("A", (17, 14))
    b.many("v", (26, 15)).many("g", (28, 14)).many("|", (24, 13))
    b.many("l", (3, 3)).many("w", (6, 5)).many("e", (2, 5)).many("+", (7, 3))
    b.many("v", (13, 3)).many("g", (14, 5)).many("!", (18, 3)).many("-", (13, 5))
    b.many("e", (26, 4)).many("v", (25, 3)).many("g", (27, 5)).many("A", (29, 2))
    b.many("r", (7, 17)).many("C", (17, 18))
    return dict(name="SPECIMEN VAULTS", ceil=0, floor=2, dark=10, par=260, map=b.rows())


class Rng:
    def __init__(self, seed):
        self.s = seed

    def next(self, n):
        self.s = (self.s * 1103515245 + 12345) & 0x7FFFFFFF
        return (self.s >> 8) % n


def level6():
    """CORE PROCESSING: a maze of 7x7 processing cells (seeded, so the level is always the same)."""
    r = Rng(66)
    b = B("4")
    cx0 = lambda cx: 2 + 4 * cx
    for cy in range(7):
        for cx in range(7):
            b.room(cx0(cx), cx0(cy), cx0(cx) + 2, cx0(cy) + 2)
    # depth first maze from the start cell (0, 6)
    start = (0, 6)
    seen = {start}
    parent = {}
    order = [start]
    stack = [start]
    edges = set()
    while stack:
        c = stack[-1]
        opts = [(c[0] + dx, c[1] + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
                if 0 <= c[0] + dx < 7 and 0 <= c[1] + dy < 7 and (c[0] + dx, c[1] + dy) not in seen]
        if not opts:
            stack.pop()
            continue
        n = opts[r.next(len(opts))]
        seen.add(n)
        parent[n] = c
        edges.add((c, n))
        order.append(n)
        stack.append(n)
    depth = {start: 0}
    for c in order[1:]:
        depth[c] = depth[parent[c]] + 1
    far = max(order, key=lambda c: (depth[c], c))
    path = [far]
    while path[-1] != start:
        path.append(parent[path[-1]])
    path.reverse()

    def gap(a, c):
        ax, ay = cx0(a[0]) + 1, cx0(a[1]) + 1
        cx_, cy_ = cx0(c[0]) + 1, cx0(c[1]) + 1
        return ((ax + cx_) // 2, (ay + cy_) // 2)

    for (a, c) in edges:
        x, y = gap(a, c)
        b.put(x, y, ".")
    # lock: red door at ~60% of the path, red key in a cell outside the locked part
    k = max(2, int(len(path) * 0.6))
    lockedge = (path[k - 1], path[k])
    beyond = set()
    for c in order:
        p = c
        while p != start:
            if (parent[p], p) == lockedge:
                beyond.add(c)
                break
            p = parent[p]
    lx, ly = gap(*lockedge)
    b.put(lx, ly, "R")
    cand = [c for c in order if c not in beyond and depth[c] >= 3 and c != far]
    keycell = cand[r.next(len(cand))]
    # blue lock deeper on the path, key beyond the red lock but before the blue
    k2 = min(len(path) - 2, k + max(1, (len(path) - k) // 2))
    lock2 = (path[k2 - 1], path[k2])
    beyond2 = set()
    for c in order:
        p = c
        while p != start:
            if (parent[p], p) == lock2:
                beyond2.add(c)
                break
            p = parent[p]
    bx, by = gap(*lock2)
    b.put(bx, by, "B")
    cand2 = [c for c in order if c in beyond and c not in beyond2 and c != far]
    keycell2 = cand2[r.next(len(cand2))] if cand2 else path[k]
    # exit on the outside of the far cell
    fx, fy = cx0(far[0]), cx0(far[1])
    ex = fx + 1
    if far[1] == 0:
        b.put(ex, fy - 1, "X")
    elif far[0] == 6:
        b.put(fx + 3, fy + 1, "X")
    elif far[0] == 0:
        b.put(fx - 1, fy + 1, "X")
    else:
        b.put(ex, fy + 3, "X")
    # contents
    mons = ["h", "b", "c", "g", "v", "w", "e"]
    taken = {start, far, keycell, keycell2}
    sx_, sy_ = cx0(0) + 1, cx0(6) + 1
    facing = "N"
    for e in edges:
        if start in e:
            o = e[1] if e[0] == start else e[0]
            facing = "P" if o[0] > 0 else "N"
            break
    b.put(sx_, sy_, facing)
    mi = 0
    for c in order[1:]:
        x, y = cx0(c[0]), cx0(c[1])
        d = depth[c]
        if c == keycell:
            b.put(x + 1, y + 1, "k")
        if c == keycell2:
            b.put(x + 1, y + 1, "l")
        if c == far:
            b.many("W", (x + 1, y + 1))
            continue
        kind = mons[min(len(mons) - 1, (d * len(mons)) // 22 + r.next(2))]
        if c not in (keycell, keycell2) and r.next(100) < 30:
            b.put(x + 1, y + 1, kind)
        if r.next(100) < 8:
            b.put(x, y, mons[min(len(mons) - 1, r.next(max(2, d // 3 + 1)))])
        if r.next(100) < 18:
            pick = r.next(9)
            spots = {0: "+", 1: "!", 2: "=", 3: "|", 4: "-", 5: "!", 6: "o", 7: "^", 8: "*"}
            b.put(x + 2, y + 2, spots[pick])
    b.put(cx0(3) + 2, cx0(3), "~")
    b.many("A", (cx0(1) + 2, cx0(5)), (cx0(5) + 2, cx0(1)))
    b.many("+", (cx0(2) + 2, cx0(2)), (cx0(4), cx0(4)))
    return dict(name="CORE PROCESSING", ceil=0, floor=2, dark=2, par=300, map=b.rows(), strict=False)


def level7():
    """ARCHIVE STACKS: a serpentine of long shelf corridors."""
    b = B("9")
    b.fill(2, 2, 29, 29, ".")
    shelves = [26, 23, 20, 17, 14, 11, 8, 5]
    for i, y in enumerate(shelves):
        if i % 2 == 0:
            b.fill(2, y, 26, y, "a")           # attached west, gap at the east end
            b.fill(27, y, 29, y, "9")
            gx = 28
            b.put(27, y, "9").put(29, y, "9")
            b.put(gx, y, ".")
        else:
            b.fill(5, y, 29, y, "a")
            b.fill(2, y, 4, y, "9")
            gx = 3
            b.put(gx, y, ".")
        # a few shelf units stick out
    b.put(28, 17, "9")
    # doors in the gaps
    b.put(3, 17, "B")                          # shelf y=17 (i=3): gap at the west end
    b.put(28, 8, "R")                          # shelf y=8 (i=6): gap at the east end
    b.put(28, 17, "9")
    b.put(15, 1, "X")
    b.put(3, 28, "P")
    # decor: desks along the shelves
    for y in (24, 21, 18, 15, 12, 9, 6, 3):
        pass
    b.many("!", (6, 28)).many("h", (10, 28), (25, 28)).many("b", (20, 24)).many("-", (27, 28))
    b.many("c", (14, 24), (4, 22)).many("g", (22, 21)).many("o", (16, 22)).many("l", (5, 21)).many("+", (8, 22))
    b.many("v", (12, 19), (24, 18)).many("c", (6, 18)).many("&", (4, 19))
    b.many("g", (14, 16)).many("e", (8, 15), (20, 15)).many("^", (4, 16)).many("+", (14, 15))
    b.many("k", (9, 13)).many("v", (22, 13)).many("w", (5, 12)).many("A", (27, 13)).many("r", (6, 12))
    b.many("e", (10, 10)).many("v", (16, 9)).many("g", (26, 10)).many("*", (8, 9))
    b.many("W", (10, 7)).many("v", (20, 6)).many("e", (26, 6)).many("C", (28, 6)).many("Z", (4, 3))
    b.many("W", (22, 4)).many("v", (10, 3)).many("+", (27, 3)).many("-", (7, 4))
    return dict(name="ARCHIVE STACKS", ceil=0, floor=11, dark=11, par=300, map=b.rows())


def level8():
    """THE GATEHOUSE: the gate wardens hold the last door."""
    b = B("5")
    b.room(10, 12, 21, 24, "6")
    b.room(14, 25, 17, 29, "6")
    b.room(14, 4, 17, 10, "6")
    b.put(15, 11, "G").put(16, 11, "G")
    b.put(15, 11, "G")
    b.fill(16, 11, 16, 11, "6")
    b.put(15, 3, ".").put(15, 2, ".").put(15, 1, "X")
    b.put(15, 24, "D")
    b.room(2, 14, 7, 22, "6")
    b.put(8, 18, "D").put(9, 18, ".")
    b.room(24, 14, 29, 22, "6")
    b.put(22, 18, "D").put(23, 18, ".")
    b.put(8, 18, "D")
    # pillars in the hall
    for (x, y) in ((12, 14), (19, 14), (12, 18), (19, 18), (12, 22), (19, 22), (15, 17), (16, 19)):
        b.put(x, y, "7")
    b.put(15, 28, "N")
    b.many("W", (13, 13), (18, 13))
    b.many("g", (11, 16), (20, 16), (15, 15)).many("c", (11, 20), (20, 20)).many("v", (15, 21), (17, 21)).many("e", (13, 17))
    b.many("+", (15, 26), (16, 28)).many("!", (14, 28)).many("-", (17, 26))
    b.many("A", (3, 15), (28, 15)).many("+", (3, 21), (28, 21)).many("r", (6, 15), (25, 15)).many("*", (6, 21), (25, 21)).many("C", (3, 18))
    b.many("h", (5, 18), (26, 18)).many("b", (4, 17), (27, 17)).many("g", (5, 20), (26, 20))
    b.many("H", (28, 18)).many("~", (6, 18)).many("o", (11, 13), (20, 13), (11, 23), (20, 23)).many("|", (7, 21)).many("^", (24, 21))
    return dict(name="THE GATEHOUSE", ceil=0, floor=12, dark=11, par=240, map=b.rows(), trig="WARDEN")


def level9():
    """THE ICON'S CHAMBER."""
    b = B("4")
    b.room(4, 13, 27, 27, "5")
    b.room(12, 7, 19, 12, "5")
    b.room(13, 29, 17, 30, "5")
    b.put(15, 28, "D")
    b.put(3, 20, "G").put(2, 20, ".").put(1, 20, "X")
    # hidden den behind the throne
    b.room(13, 3, 17, 5, "n")
    b.put(15, 6, "s")
    # pillars
    for (x, y) in ((8, 16), (8, 20), (8, 24), (23, 16), (23, 20), (23, 24), (12, 18), (19, 18), (12, 23), (19, 23)):
        b.put(x, y, "7")
    b.fill(15, 16, 16, 17, "7")
    b.put(15, 30, "N")
    b.many("i", (15, 9))
    b.many("p", (5, 14), (26, 14), (5, 26), (26, 26))
    b.many("+", (14, 29), (16, 29)).many("!", (13, 30), (17, 30))
    b.many("h", (10, 15), (21, 15), (10, 26), (21, 26)).many("g", (7, 22), (24, 22)).many("c", (14, 20), (17, 20))
    b.many("r", (6, 20), (25, 20)).many("*", (7, 14), (24, 14)).many("C", (6, 25)).many("H", (25, 25)).many("+", (9, 18), (22, 18), (9, 26), (22, 26))
    b.many("A", (5, 18), (26, 18)).many("o", (11, 20), (20, 20)).many("W", (13, 15), (18, 15))
    b.many("q", (15, 4)).many("Z", (14, 4)).many("+", (16, 4)).many("-", (13, 5), (17, 5))
    return dict(name="THE ICON'S CHAMBER", ceil=0, floor=2, dark=2, par=300, map=b.rows(), trig="ICON")


# ---- generated levels (see lvgen.py): seed, grid size, locks and power set the shape ----------------------
def _gen():
    import lvgen
    return {
        "cargo": lvgen.make("CARGO BAYS", 31, w=7, density=0.85, locks=1, secrets=1, power=2, styles="29",
                            floor=12, dark=11, weapons="$", par=200),
        "barracks": lvgen.make("BARRACKS", 32, w=9, density=0.9, locks=1, secrets=2, power=3, styles="13",
                               floor=11, dark=12, big=True, weapons="%", par=230),
        "relay": lvgen.make("RELAY TOWER", 33, w=7, density=0.8, locks=2, secrets=1, power=4, styles="47",
                            floor=6, dark=14, boss="Wg", par=280),
        "tunnels": lvgen.make("FLOODED TUNNELS", 34, w=5, density=0.7, locks=2, secrets=2, power=4, styles="68",
                              floor=14, dark=6, shapes=("rect", "rect", "chamfer"), minrooms=14, par=260),
        "boneyard": lvgen.make("THE BONEYARD", 35, w=7, density=0.8, locks=2, secrets=2, power=5, styles="a2",
                               floor=8, dark=9, shapes=("cross", "chamfer", "rect"), par=290),
        "kennels": lvgen.make("THE KENNELS", 36, w=9, density=0.95, locks=2, secrets=2, power=6, styles="5a",
                              floor=2, dark=10, shapes=("pillars", "rect"), big=True, weapons="&", par=320),
        "furnace": lvgen.make("FURNACE WORKS", 37, w=7, density=0.85, locks=3, secrets=2, power=6, styles="37",
                              floor=8, dark=2, boss="WWg", par=360),
        "descent": lvgen.make("THE DESCENT", 38, w=7, density=0.85, locks=2, secrets=2, power=7, styles="4d",
                              floor=11, dark=11, shapes=("cross", "pillars", "chamfer"), par=340),
        "mirror": lvgen.make("MIRROR HALLS", 39, w=7, density=0.85, locks=1, secrets=2, power=7, styles="f7",
                             floor=12, dark=11, mirror=True, weapons="~", par=330),
        "crypt": lvgen.make("CRYPT OF WIRE", 40, w=5, density=0.75, locks=3, secrets=2, power=8, styles="n5",
                            floor=4, dark=6, shapes=("rect", "chamfer"), minrooms=16, par=380),
        "arena": lvgen.make("THE ARENA", 41, w=15, density=1.0, locks=1, secrets=2, power=8, styles="6f",
                            floor=2, dark=10, shapes=("pillars",), big=True, boss="WWW", barrels=4, par=420),
        "cathedral": lvgen.make("SERVER CATHEDRAL", 42, w=9, density=1.0, locks=2, secrets=3, power=9,
                                styles="d5", floor=5, dark=13, shapes=("cross", "pillars"), big=True,
                                boss="WW", extra="Z", par=440),
    }


_G = _gen()
LEVELS = [level1(), level2(), _G["cargo"], level3(), _G["barracks"], level4(), _G["relay"],
          level5(), _G["tunnels"], _G["boneyard"], level6(), _G["kennels"], level7(), _G["furnace"],
          _G["descent"], _G["mirror"], _G["crypt"], _G["arena"], _G["cathedral"], level8(), level9()]

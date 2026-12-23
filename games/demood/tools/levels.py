#!/usr/bin/env python3
"""Level compiler: ASCII maps (tools/leveldata.py) -> gen/levels.s, with sanity checks.

Map legend (32 x 32):
  .  floor            walls: see spec.WALLS            doors: see spec.DOORS
  things: see spec.THINGS
  start markers: P east, N north, V west, J south
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
GEN = os.path.join(os.path.dirname(HERE), "gen")

import spec

START = {"P": 0, "N": 3, "V": 2, "J": 1}      # facing east, north, west, south  (angle quarter turns, y down)

# skill tier pattern for monsters: a monster appears when skill >= tier
TIERS = [1, 1, 2, 3, 1, 2, 4, 3, 1, 5, 2, 4, 1, 3, 2, 5, 1, 2, 3, 4]


def parse(level):
    rows = level["map"]
    if len(rows) != 32 or any(len(r) != 32 for r in rows):
        bad = [(i, len(r)) for i, r in enumerate(rows) if len(r) != 32]
        raise SystemExit("%s: map must be 32x32 (rows=%d, bad=%s)" % (level["name"], len(rows), bad[:5]))
    grid = [[0] * 32 for _ in range(32)]
    doors = []
    things = []
    start = None
    mi = 0
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch == ".":
                continue
            if ch in spec.WALLS:
                grid[y][x] = spec.WALLS[ch]
            elif ch in spec.DOORS:
                kind, typ = spec.DOORS[ch]
                if len(doors) >= 32:
                    raise SystemExit("too many doors")
                grid[y][x] = 0x20 + len(doors)
                doors.append((x, y, kind, typ))
            elif ch in START:
                start = (x * 2 + 1, y * 2 + 1, START[ch])
            elif ch in spec.THINGS:
                name = spec.THINGS[ch]
                tier = 1
                if name in spec.MONSTERS:
                    tier = TIERS[mi % len(TIERS)]
                    mi += 1
                things.append((x * 2 + 1, y * 2 + 1, spec.T[name], tier, name))
            else:
                raise SystemExit("%s: unknown map char %r at %d,%d" % (level["name"], ch, x, y))
    if start is None:
        raise SystemExit("%s: no start" % level["name"])
    return grid, doors, things, start


def reachability(level, grid, doors, things, start):
    """Flood fill from the start.  Locked doors open once their key has been reached; gate doors
    open once everything else is explored (the player is assumed to kill the gate's guardians)."""
    keyof = {"KEYR": 1, "KEYB": 2, "KEYY": 3}
    held = set()
    gates = False
    sx, sy = start[0] // 2, start[1] // 2
    while True:
        seen = set()
        stack = [(sx, sy)]
        while stack:
            x, y = stack.pop()
            if (x, y) in seen or not (0 <= x < 32 and 0 <= y < 32):
                continue
            c = grid[y][x]
            if c != 0 and c < 0x20:
                continue
            if c >= 0x20:
                typ = doors[c - 0x20][3]
                if typ in (1, 2, 3) and typ not in held:
                    continue
                if typ == 5 and not gates:
                    continue
            seen.add((x, y))
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                stack.append((x + dx, y + dy))
        new = {keyof[n] for (hx, hy, t, tier, n) in things if n in keyof and (hx // 2, hy // 2) in seen}
        if new - held:
            held |= new
            continue
        if not gates:
            gates = True
            continue
        break
    problems = []
    for (hx, hy, t, tier, name) in things:
        if (hx // 2, hy // 2) not in seen:
            problems.append("unreachable thing %s at %d,%d" % (name, hx // 2, hy // 2))
        elif grid[hy // 2][hx // 2] != 0 and grid[hy // 2][hx // 2] < 0x20:
            problems.append("thing %s inside wall at %d,%d" % (name, hx // 2, hy // 2))
    exits = [(x, y) for y in range(32) for x in range(32) if grid[y][x] == 13]
    ok = False
    for (x, y) in exits:
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if (x + dx, y + dy) in seen:
                ok = True
    if not ok:
        problems.append("no reachable exit switch")
    for i in range(32):
        for (x, y) in ((i, 0), (i, 31), (0, i), (31, i)):
            if grid[y][x] == 0:
                problems.append("open border at %d,%d" % (x, y))
    have = {n for (_, _, _, _, n) in things}
    for (x, y, kind, typ) in doors:
        need = {1: "KEYR", 2: "KEYB", 3: "KEYY"}.get(typ)
        if need and need not in have:
            problems.append("locked door at %d,%d but no %s" % (x, y, need))
    return problems, seen


def rle(grid):
    """Cells are packed as: one byte $80|value for a single cell, else count (1..127) then value."""
    flat = [grid[y][x] for y in range(32) for x in range(32)]
    out = []
    i = 0
    while i < len(flat):
        v = flat[i]
        n = 1
        while i + n < len(flat) and flat[i + n] == v and n < 127:
            n += 1
        if n == 1:
            out.append(0x80 | v)
        else:
            out += [n, v]
        i += n
    return out


# segments the level data is spread over (see demood.s): after the sprites, in the main data block,
# and after the second code block.  Capacities are in bytes.
def _caps():
    sp = os.path.join(GEN, "sprites.bin")
    spritebytes = os.path.getsize(sp) if os.path.exists(sp) else 8768
    return {"a": 0x8000 - (0x4C00 + spritebytes), "c": 3700}


def compile_all(levels):
    """Returns {filename: text}: levels_a.s / levels_b.s / levels_c.s hold the level blobs, levels.s the tables."""
    blobs = []
    names = []
    for li, lv in enumerate(levels):
        grid, doors, things, start = parse(lv)
        problems, seen = reachability(lv, grid, doors, things, start)
        for p in problems:
            print("  [%s] %s" % (lv["name"], p))
        if problems and lv.get("strict", True):
            raise SystemExit("level %d has problems" % (li + 1))
        mons = sum(1 for t in things if t[4] in spec.MONSTERS)
        print("level %2d %-22s doors %2d things %2d monsters %2d" % (li + 1, lv["name"], len(doors), len(things), mons))
        if len(things) > 42:
            raise SystemExit("too many things (entities have 48 slots)")
        lines = ["lvl%d" % li]
        lines.append(" .byt %d,%d,%d" % (lv["ceil"], lv["floor"], lv["dark"]))
        lines.append(" .byt %d,%d,%d" % start)
        trig = spec.T[lv["trig"]] if lv.get("trig") else 0
        lines.append(" .byt %d,%d,%d" % (trig, lv.get("par", 120) & 255, lv.get("par", 120) >> 8))
        lines.append(" .byt %d" % len(doors))
        for d in doors:
            lines.append(" .byt %d,%d,%d,%d" % d)
        lines.append(" .byt %d" % len(things))
        for (hx, hy, t, tier, name) in things:
            lines.append(" .byt %d,%d,%d,%d" % (hx, hy, t, tier))
        r = rle(grid)
        for i in range(0, len(r), 32):
            lines.append(" .byt " + ",".join(str(v) for v in r[i:i + 32]))
        size = 3 + 3 + 3 + 1 + 4 * len(doors) + 1 + 4 * len(things) + len(r)
        blobs.append((li, size, lines))
        names.append(lv["name"])
    # first-fit decreasing into segment a, then c; whatever is left stays in the main block (b)
    caps = _caps()
    seg = {}
    left = dict(caps)
    for li, size, lines in sorted(blobs, key=lambda b: -b[1]):
        for k in ("a", "c"):
            if size <= left[k]:
                seg[li] = k
                left[k] -= size
                break
        else:
            seg[li] = "b"
    out = {}
    for k in "abc":
        body = ["; generated by tools/levels.py - do not edit"]
        total = 0
        for li, size, lines in blobs:
            if seg[li] == k:
                body += lines
                total += size
        out["levels_%s.s" % k] = "\n".join(body) + "\n"
        print("  level data segment %s: %d bytes%s" % (k, total, (" of %d" % caps[k]) if k in caps else ""))
    t = ["; generated by tools/levels.py - do not edit"]
    t.append("lvltab_lo")
    t.append(" .byt " + ",".join("<lvl%d" % i for i in range(len(levels))))
    t.append("lvltab_hi")
    t.append(" .byt " + ",".join(">lvl%d" % i for i in range(len(levels))))
    t.append("NUMLEVELS = %d" % len(levels))
    for i, n in enumerate(names):
        t.append('lvln%d .byt "%s",0' % (i, n))
    t.append("lvlname_lo")
    t.append(" .byt " + ",".join("<lvln%d" % i for i in range(len(levels))))
    t.append("lvlname_hi")
    t.append(" .byt " + ",".join(">lvln%d" % i for i in range(len(levels))))
    out["levels.s"] = "\n".join(t) + "\n"
    return out


def main():
    import leveldata
    files = compile_all(leveldata.LEVELS)
    os.makedirs(GEN, exist_ok=True)
    for name, text in files.items():
        with open(os.path.join(GEN, name), "w") as f:
            f.write(text)


if __name__ == "__main__":
    main()

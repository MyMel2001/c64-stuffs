"""Bit-exact Python model of the 6502 raycaster (for verification and profiling)."""
import math
import gen_tables as gt

N = 1024


def sq(n):
    return (n * n) // 4


def mul8(a, b):
    return a * b


def fmul(a, f16):
    # (a * f16) >> 8 computed like the 6502 routine
    f1, f0 = f16 >> 8, f16 & 255
    return (a * f1) + ((a * f0) >> 8)


INV = []
COST = []
for i in range(256):
    c = math.cos((i + 0.5) * 2 * math.pi / N)
    INV.append(min(0x2800, round(256 / c)))
    COST.append(min(255, round(256 * c)))
OFFS, COSC = gt.column_offsets()
VIDX = [0, 1, 3, 2]
NEGCOS = [0, 1, 1, 0]
NEGSIN = [0, 0, 1, 1]


def cast(mapdata, px, py, ang, col, dopen=None, dkind=None):
    """px, py, ang as 16-bit 8.8 / 10 bit ints. Returns dict with hh, side, cell, hu, steps."""
    ra = (ang + OFFS[col]) & 1023
    rah, ral = ra >> 8, ra & 255
    if rah & 1:
        ixx, iyy = 255 - ral, ral
    else:
        ixx, iyy = ral, 255 - ral
    dx, dy = INV[ixx], INV[iyy]
    pxl, pyl = px & 255, py & 255
    pxh, pyh = px >> 8, py >> 8
    fx = pxl if NEGCOS[rah] else 255 - pxl
    fy = pyl if NEGSIN[rah] else 255 - pyl
    sdx = fmul(fx, dx)
    sdy = fmul(fy, dy)
    sx = -1 if NEGCOS[rah] else 1
    sy = -1 if NEGSIN[rah] else 1
    mx, my = pxh, pyh
    steps = 0
    while True:
        steps += 1
        if sdx < sdy:
            sdx += dx
            mx += sx
            side = 0
            t = sdx - dx
        else:
            sdy += dy
            my += sy
            side = 1
            t = sdy - dy
        cell = mapdata[my * 32 + mx]
        if cell == 0:
            continue
        th, tl = t >> 8, t & 255
        if side == 0:
            s = COST[iyy]
            neg = NEGSIN[rah]
            base = pyl
        else:
            s = COST[ixx]
            neg = NEGCOS[rah]
            base = pxl
        delta = (th * s + ((tl * s) >> 8)) & 255
        hu = (base - delta) & 255 if neg else (base + delta) & 255
        if cell >= 0x20:
            idx = cell & 0x1F
            if hu < (dopen[idx] if dopen else 0):
                continue
            cell = dkind[idx] if dkind else 16
        p = fmul(COSC[col], t)
        ph, pl = p >> 8, p & 255
        if ph >= 32:
            hh = 2
        elif ph >= 8:
            hh = gt.hh_far(((ph << 3) | (pl >> 5)) & 255)
        else:
            hh = gt.hh_near(((ph << 5) | (pl >> 3)) & 255)
        return dict(hh=hh, side=side, cell=cell, hu=hu, steps=steps, t=t, p=p)


def load_testmap(path):
    return open(path, "rb").read()


if __name__ == "__main__":
    import sys
    m = load_testmap(sys.argv[1])
    px, py, ang = 5 * 256 + 128, 6 * 256 + 128, 0
    tot = 0
    hhs = []
    for c in range(40):
        r = cast(m, px, py, ang, c)
        tot += r["steps"]
        hhs.append(r["hh"])
    print(hhs)
    print("avg steps", tot / 40)

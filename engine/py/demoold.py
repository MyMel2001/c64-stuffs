"""The hand written real time demos (the ones that replace the old BASIC demos).

    python3 demoold.py              write every one into ../../demos/
    python3 demoold.py name ...     only those

Each demo is an effect file engine/asm/d_<effect>.s plus the tables made here.
"""
import math
import os
import random
import sys

import demofx
import music
import carols
import fonts
from demofx import Demo, byt, bytes_hex, scr, write_demo, ROOT


# ---------------------------------------------------------------- shared tables

def sin256(amp=127):
    """signed sine, 320 entries: 256 and the first 64 again, so that sin256+64,y is the cosine"""
    return [int(round(math.sin(i * math.pi / 128) * amp)) & 255 for i in range(320)]


def bmp_tables():
    """lookup tables for the hires bitmap routines in d_lib.s (x is 0-255, shown at columns 4-35)"""
    ytl, yth = [], []
    for y in range(200):
        a = 0x6000 + (y >> 3) * 320 + (y & 7)
        ytl.append(a & 255)
        yth.append(a >> 8)
    xol, xoh, xm, xcol = [], [], [], []
    for x in range(256):
        xx = x + 32
        off = (xx >> 3) * 8
        xol.append(off & 255)
        xoh.append(off >> 8)
        xm.append(0x80 >> (xx & 7))
        xcol.append(xx >> 3)
    cyl = [(r * 40) & 255 for r in range(25)]
    cyh = [(r * 40) >> 8 for r in range(25)]
    o = []
    for lab, v in (('ytl', ytl), ('yth', yth), ('xol', xol), ('xoh', xoh), ('xm', xm), ('xcol', xcol), ('cyl', cyl), ('cyh', cyh)):
        o.append(bytes_hex(v, label=lab))
    return ''.join(o)


def strz(text):
    v = [str(c) for c in scr(text)] + ['0']
    return '\n .byt '.join(','.join(v[i:i + 48]) for i in range(0, len(v), 48))


def song_for(seed, **kw):
    return music.compose(seed, **kw)


def skeleton(title, defs, effect_files, data, irq=None):
    """the whole <name>.s - defines, core, the interrupt chain, the effect files, data, music"""
    out = ['; %s - C64 demo by CLAUDE+MEL, machine code' % title.upper(), '']
    out += defs
    if irq is None:
        irq = [(250, 'h_bot', 0)]
    out.append('irq_cnt = %d' % len(irq))
    out.append('#include "defs.s"')
    out.append('#include "core.s"')
    out.append('irq_ln .byt ' + ','.join(str(l & 255) for l, h, b in irq))
    out.append('irq_hb .byt ' + ','.join(str(b) for l, h, b in irq))
    out.append('irq_al .byt ' + ','.join('<' + h for l, h, b in irq))
    out.append('irq_ah .byt ' + ','.join('>' + h for l, h, b in irq))
    out.append('irq_vl .byt ' + ','.join('<irq_entry' for _ in irq))
    out.append('irq_vh .byt ' + ','.join('>irq_entry' for _ in irq))
    for f in effect_files:
        out.append('#include "%s"' % f)
    out.append(data)
    out.append('#include "music.s"')
    out.append('#include "ftab.s"')
    out.append('#include "song.s"')
    out.append('mus_vars')
    return '\n'.join(out) + '\n'


# ---------------------------------------------------------------- chaos triangle

def poly(n, cy, rad, rot=-90, cx=128):
    pts = []
    for i in range(n):
        a = math.radians(rot + 360 * i / n)
        pts.append((int(round(cx + rad * math.cos(a))), int(round(cy + rad * math.sin(a)))))
    return pts


def d_chaos():
    modes = []
    tri = poly(3, 108, 100)
    modes.append(('SIERPINSKI TRIANGLE: HALFWAY', tri, 128, [10, 13, 14], 0))
    sq = [(24, 8), (232, 8), (232, 184), (24, 184)]
    modes.append(('SQUARE: NEVER THE SAME CORNER TWICE', sq, 128, [7, 13, 14, 10], 1))
    car = sq + [(128, 8), (232, 96), (128, 184), (24, 96)]
    modes.append(('SIERPINSKI CARPET: 8 POINTS', car, 171, [7, 13, 14, 10, 3, 5, 2, 8], 0))
    pen = poly(5, 100, 92)
    modes.append(('PENTAGON: THE GOLDEN RATIO', pen, 158, [2, 7, 5, 14, 10], 0))
    modes.append(('SQUARE: NOT THE NEXT CORNER', sq, 128, [3, 5, 7, 10], 2))
    hexa = poly(6, 96, 92, rot=0)
    modes.append(('SIERPINSKI HEXAGON', hexa, 171, [3, 13, 7, 10, 14, 5], 0))
    modes.append(('PENTAGON: NEVER THE SAME TWICE', pen, 158, [14, 7, 13, 10, 3], 1))
    vic = [(24, 8), (232, 8), (232, 184), (24, 184), (128, 96)]
    modes.append(('VICSEK CROSS: 4 CORNERS + CENTRE', vic, 171, [14, 7, 5, 10, 3], 0))
    hep = poly(7, 100, 92)
    modes.append(('HEPTAGON DUST', hep, 150, [2, 8, 7, 13, 5, 14, 10], 0))
    xs, ys, cs, ns, ks, rs = [], [], [], [], [], []
    for t, pts, k, cols, rule in modes:
        ns.append(len(pts))
        ks.append(k)
        rs.append(rule)
        assert len(t) <= 36, t
        for i in range(8):
            if i < len(pts):
                xs.append(max(0, min(255, pts[i][0])))
                ys.append(max(0, min(199, pts[i][1])))
                cs.append(cols[i % len(cols)])
            else:
                xs.append(128)
                ys.append(96)
                cs.append(1)
    data = [bmp_tables(), byt(ns, label='ch_n'), byt(ks, label='ch_k'), byt(rs, label='ch_r'), byt(xs, label='ch_x'), byt(ys, label='ch_y'), byt(cs, label='ch_c')]
    data.append('ch_tl .byt ' + ','.join('<ch_t%d' % i for i in range(len(modes))))
    data.append('ch_th .byt ' + ','.join('>ch_t%d' % i for i in range(len(modes))))
    for i, m in enumerate(modes):
        data.append('ch_t%d .byt %s' % (i, strz(m[0])))
    defs = ['CH_MODES = %d' % len(modes), 'PPF = 40', 'CH_FRAMES = 500']
    src = skeleton('Chaos Triangle', defs, ['d_lib.s', 'd_chaos.s'], '\n'.join(data))
    song = song_for(7, scale='minor', tempo=6, style='arp')
    return Demo('chaos-triangle', 'Chaos Triangle',
                'The chaos game in real time: a point jumps a fixed fraction of the way towards a random corner, over and over, and a Sierpinski triangle appears out of the noise. Then come a carpet, a pentagon, a hexagon, a cross and a heptagon, and games with rules about which corner may be picked next. Every cell takes the colour of the corner that last painted it.',
                'real time chaos game in a hires bitmap: plot, colour cell and an 8 by 8 bit multiply in 6502 machine code, SID music',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)


def cell_rows(cols):
    """24 row colours (foreground) as screen bytes"""
    return [(c << 4) for c in cols]


def gradient(stops, n=24):
    """n colours picked along a list of colour stops"""
    out = []
    for i in range(n):
        out.append(stops[min(len(stops) - 1, i * len(stops) // n)])
    return out


# ---------------------------------------------------------------- lissajous scope

def d_scope():
    N = 200
    modes = [(3, 2, 200, 'GREEN'), (5, 4, 150, 'AMBER'), (3, 4, 220, 'ICE'), (1, 2, 120, 'ROSE'),
             (5, 6, 170, 'GREEN'), (4, 3, 190, 'AMBER'), (5, 3, 130, 'ICE'), (7, 6, 210, 'ROSE'), (1, 3, 160, 'GREEN'),
             (2, 3, 180, 'AMBER')]
    themes = {'GREEN': [5, 5, 13, 13, 1, 13, 13, 5, 5, 5],
              'AMBER': [9, 8, 8, 7, 7, 1, 7, 7, 8, 8, 9],
              'ICE': [6, 14, 14, 3, 3, 1, 3, 3, 14, 14, 6],
              'ROSE': [4, 10, 10, 15, 1, 15, 10, 10, 4]}
    al, ah, bl, bh, ps = [], [], [], [], []
    data = [bmp_tables(), bytes_hex(sin256(), label='sin256'), '\n']
    for a, b, p, th in modes:
        sa = int(round(a * 65536 / N)) & 0xffff
        sb = int(round(b * 65536 / N)) & 0xffff
        al.append(sa & 255); ah.append(sa >> 8); bl.append(sb & 255); bh.append(sb >> 8); ps.append(p)
    data += [byt(al, label='sc_al'), byt(ah, label='sc_ah'), byt(bl, label='sc_bl'), byt(bh, label='sc_bh'), byt(ps, label='sc_ps')]
    data.append('sc_tl .byt ' + ','.join('<sc_t%d' % i for i in range(len(modes))))
    data.append('sc_th .byt ' + ','.join('>sc_t%d' % i for i in range(len(modes))))
    data.append('sc_cl .byt ' + ','.join('<sc_c%d' % i for i in range(len(modes))))
    data.append('sc_ch .byt ' + ','.join('>sc_c%d' % i for i in range(len(modes))))
    for i, (a, b, p, th) in enumerate(modes):
        data.append('sc_t%d .byt %s' % (i, strz('LISSAJOUS SCOPE  X:Y = %d:%d' % (a, b))))
        data.append(byt(cell_rows(gradient(themes[th])), label='sc_c%d' % i))
    defs = ['SC_N = %d' % N, 'SC_MODES = %d' % len(modes), 'SC_FRAMES = 330']
    src = skeleton('Lissajous Scope', defs, ['d_lib.s', 'd_scope.s'], '\n'.join(data))
    song = song_for(11, scale='dorian', tempo=6, style='pluck')
    return Demo('lissajous-scope', 'Lissajous Scope',
                'An oscilloscope that never stops: 200 dots trace a Lissajous curve whose phase turns every frame while the ratio of the two frequencies changes from 3:2 to 5:4, 7:6 and more. The old dots are erased by plotting them again, and the cells are coloured in phosphor gradients.',
                'real time XOR plotting in a hires bitmap with a sine table driven by 16 bit phase accumulators, SID music',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)


# ---------------------------------------------------------------- string art (qix)

def d_qix():
    QN = 18
    rainbow = [2, 10, 8, 7, 13, 5, 3, 14, 6, 4]
    qx = []
    for i in range(64):
        qx.append(rainbow[(i * len(rainbow)) // 64])
    data = [bmp_tables(), byt(qx, label='qx_col'), 'q_title .byt %s' % strz('STRING ART - A LINE AND ITS MIRROR')]
    defs = ['QN = %d' % QN]
    src = skeleton('String Art', defs, ['d_lib.s', 'd_qix.s'], '\n'.join(data))
    song = song_for(23, scale='lydian', tempo=6, style='lead')
    return Demo('string-art', 'String Art',
                'Curve stitching that moves: the line between two bouncing points is drawn again and again, the last 18 lines stay on screen, and everything is mirrored left to right. The colours flow through the web as the cell colours rotate.',
                'real time line drawing in a hires bitmap: a Bresenham line routine with XOR plotting and a ring buffer of lines, SID music',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)


# ---------------------------------------------------------------- spiral galaxy

def d_galaxy():
    GN = 110
    r = random.Random(64)
    rs, ang, wl, wh = [], [], [], []
    for i in range(GN):
        u = r.random()
        rad = 8 + 238 * u ** 1.6
        arm = i % 2
        a0 = arm * 128 + rad * 0.55 + r.uniform(-14, 14)
        w = int(7600 / (rad + 30))
        rs.append(int(rad))
        ang.append(int(a0) & 255)
        wl.append(w & 255)
        wh.append(w >> 8)
    cols = []
    for cy in range(25):
        for cx in range(40):
            dx = cx * 8 + 4 - 160
            dy = (cy * 8 + 4 - 92) / 0.63
            d = math.hypot(dx, dy)
            for lim, c in ((14, 1), (30, 7), (52, 8), (78, 10), (100, 4), (125, 14)):
                if d < lim:
                    break
            else:
                c = 6
            cols.append(c << 4)
    data = [bmp_tables(), bytes_hex(sin256(), label='sin256'), byt(rs, label='gx_r'), byt(ang, label='gx_a'),
            byt(wl, label='gx_wl'), byt(wh, label='gx_wh'), bytes_hex(cols, label='gal_col'),
            'g_title .byt %s' % strz('SPIRAL GALAXY - 110 STARS, 2 ARMS')]
    defs = ['GN = %d' % GN]
    src = skeleton('Spiral Galaxy', defs, ['d_lib.s', 'd_galaxy.s'], '\n'.join(data))
    song = song_for(31, scale='phrygian', tempo=7, style='tri')
    return Demo('spiral-galaxy', 'Spiral Galaxy',
                'A galaxy seen at an angle: 110 stars on two logarithmic spiral arms, each star turning at its own speed so that the core races ahead of the rim. The stars are projected with real multiplications every frame; colours run from a white core through yellow and orange to blue.',
                'real time star projection (signed 8 bit multiplies) with XOR plotting in a hires bitmap, SID music',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)


# ---------------------------------------------------------------- warp speed

def d_warp():
    WN = 72
    inv = [255] + [min(255, int(round(4000 / z))) for z in range(1, 256)]
    colt = []
    for z in range(256):
        colt.append(1 if z < 40 else 15 if z < 80 else 3 if z < 130 else 14 if z < 190 else 6)
    data = [bmp_tables(), bytes_hex(sin256(), label='sin256'), byt(inv, label='wp_inv'), byt(colt, label='wp_colt'),
            'w_title .byt %s' % strz('WARP SPEED - ENGAGE')]
    defs = ['WN = %d' % WN]
    src = skeleton('Warp Speed', defs, ['d_lib.s', 'd_warp.s'], '\n'.join(data))
    song = song_for(41, scale='minor', tempo=5, style='saw', drum='dnb')
    return Demo('warp-speed', 'Warp Speed',
                'A real 3D starfield: 72 stars fly towards you, each projected as x times the reciprocal of its distance. Near stars are big and white, far ones small and blue, and the speed swells and ebbs like an engine.',
                'real time perspective projection with a reciprocal table and signed multiplies, hires bitmap, SID music',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)



# ---------------------------------------------------------------- iterated function systems

IFS = [
    ('BARNSLEY FERN - 4 AFFINE MAPS', [
        (0, 0, 0, .16, 0, 0, .01, 9), (.85, .04, -.04, .85, 0, 1.6, .85, 5),
        (.2, -.26, .23, .22, 0, 1.6, .07, 13), (-.15, .28, .26, .24, 0, .44, .07, 7)]),
    ('MAPLE LEAF - 4 MAPS', [
        (.14, .01, 0, .51, -.08, -1.31, .10, 9), (.43, .52, -.45, .50, 1.49, -.75, .35, 2),
        (.45, -.49, .47, .47, -1.62, -.74, .35, 7), (.49, 0, 0, .51, .02, 1.62, .20, 10)]),
    ('HEIGHWAY DRAGON - 2 MAPS', [
        (.5, -.5, .5, .5, 0, 0, .5, 14), (-.5, -.5, .5, -.5, 1, 0, .5, 3)]),
    ('LEVY C CURVE - 2 MAPS', [
        (.5, .5, -.5, .5, 0, 0, .5, 10), (.5, -.5, .5, .5, .5, .5, .5, 7)]),
    ('KOCH CURVE - 4 MAPS', [
        (1 / 3, 0, 0, 1 / 3, 0, 0, .25, 3), (1 / 6, -math.sqrt(3) / 6, math.sqrt(3) / 6, 1 / 6, 1 / 3, 0, .25, 14),
        (1 / 6, math.sqrt(3) / 6, -math.sqrt(3) / 6, 1 / 6, .5, math.sqrt(3) / 6, .25, 1), (1 / 3, 0, 0, 1 / 3, 2 / 3, 0, .25, 6)]),
]


def ifs_fit(maps):
    rr = random.Random(5)
    x = y = 0.0
    xs, ys = [], []
    cum = []
    t = 0
    for m in maps:
        t += m[6]
        cum.append(t)
    for i in range(30000):
        u = rr.random() * t
        k = next(j for j, c in enumerate(cum) if u <= c)
        a, b, c, d, e, f = maps[k][:6]
        x, y = a * x + b * y + e, c * x + d * y + f
        if i > 20:
            xs.append(x)
            ys.append(y)
    return min(xs), max(xs), min(ys), max(ys)


def d_fern():
    recs, ths, ns, ttl = [], [], [], []
    data = []
    for si, (title, maps) in enumerate(IFS):
        x0, x1, y0, y1 = ifs_fit(maps)
        S = min(224 / (x1 - x0), 178 / (y1 - y0))
        X0 = S * (x0 + x1) / 2
        Y0 = S * (y0 + y1) / 2
        bytes_ = []
        for (a, b, c, d, e, f, p, col) in maps:
            q = [max(-127, min(127, int(round(v * 128)))) for v in (a, b, c, d)]
            ep = a * X0 + b * Y0 + S * e - X0
            fp = c * X0 + d * Y0 + S * f - Y0
            bytes_ += [v & 255 for v in q] + [int(round(ep)) & 255, int(round(fp)) & 255, col, 0]
        data.append(byt(bytes_, label='fn_m%d' % si))
        cum, t = [], 0
        for m in maps:
            t += m[6]
            cum.append(min(255, int(round(t * 256))))
        cum[-1] = 255
        cum += [255] * (4 - len(cum))
        ths += cum
        data.append(byt(cum, label='fn_t%d' % si))
        ns.append(len(maps))
        assert len(title) <= 36
        data.append('fn_s%d .byt %s' % (si, strz(title)))
    n = len(IFS)
    data.append('fn_ml .byt ' + ','.join('<fn_m%d' % i for i in range(n)))
    data.append('fn_mh .byt ' + ','.join('>fn_m%d' % i for i in range(n)))
    data.append('fn_tl .byt ' + ','.join('<fn_t%d' % i for i in range(n)))
    data.append('fn_th .byt ' + ','.join('>fn_t%d' % i for i in range(n)))
    data.append('fn_ttl .byt ' + ','.join('<fn_s%d' % i for i in range(n)))
    data.append('fn_tth .byt ' + ','.join('>fn_s%d' % i for i in range(n)))
    data.append(byt(ns, label='fn_n'))
    defs = ['FN_SETS = %d' % n, 'FN_FRAMES = 650', 'PPF = 26', 'FX_OX = 128', 'FX_OY = 96']
    src = skeleton('IFS Fern', defs, ['d_lib.s', 'd_fern.s'], bmp_tables() + '\n'.join(data))
    song = song_for(53, scale='mixolydian', tempo=6, style='pluck')
    return Demo('ifs-fern', 'IFS Fern',
                'Barnsley\'s fern and four more fractals grown by iterated function systems: a point is moved by one of a few affine maps picked at random, thousands of times, and a leaf, a maple leaf, a dragon, a Levy curve and a Koch curve appear dot by dot. The maths is done in real time with signed 7 bit fractions.',
                'real time iterated function systems in a hires bitmap: four signed multiplies per point, random map choice by thresholds, SID music',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)



# ---------------------------------------------------------------- generative garden

def d_garden():
    r = random.Random(17)
    skies = {
        'dusk': [6, 6, 6, 6, 6, 4, 4, 4, 4, 2, 2, 2, 10, 10, 8, 8, 8, 7, 7, 7, 1, 1],
        'night': [0, 0, 0, 0, 0, 0, 6, 6, 6, 6, 6, 6, 6, 6, 14, 14, 14, 14, 6, 6, 6, 6],
        'day': [14, 14, 14, 14, 14, 14, 14, 14, 14, 3, 3, 3, 3, 3, 3, 3, 1, 1, 1, 1, 1, 1],
        'dawn': [4, 4, 4, 4, 4, 10, 10, 10, 10, 15, 15, 15, 15, 7, 7, 7, 7, 1, 1, 1, 1, 1],
    }
    scenes = [('dusk', 215, 40, 7, 10), ('night', 60, 36, 1, 7), ('day', 200, 34, 7, 4), ('dawn', 70, 60, 7, 1)]
    xs, lens, shr, spr, maxd = [], [], [], [], []
    for s_ in scenes:
        for base in (56, 128, 198):
            xs.append(base + r.randint(-10, 10))
            lens.append(r.randint(66, 82))
            shr.append(r.randint(172, 186))
            spr.append(r.randint(12, 19))
            maxd.append(r.choice([6, 7, 7]))
    hw = [int(round(math.sqrt(max(0, 121 - (i - 11) ** 2)))) for i in range(23)]
    grass = [r.choice([0x00, 0x22, 0x44, 0x88, 0x24, 0x91, 0xa5, 0x5a, 0x49]) for _ in range(256)]
    data = [bmp_tables(), bytes_hex(sin256(), label='sin256'), byt(xs, label='gt_x'), byt(lens, label='gt_len'),
            byt(shr, label='gt_shr'), byt(spr, label='gt_spr'), byt(maxd, label='gt_maxd'),
            byt(hw, label='gd_hw'), byt([9, 9, 8, 8, 5, 5, 13, 13, 13, 13], label='gd_col'), bytes_hex(grass, label='gd_grass')]
    for i, (n, mx, my, mc, bl) in enumerate(scenes):
        data.append(byt(skies[n], label='gs_sky%d' % i))
    data.append('gs_skl .byt ' + ','.join('<gs_sky%d' % i for i in range(len(scenes))))
    data.append('gs_skh .byt ' + ','.join('>gs_sky%d' % i for i in range(len(scenes))))
    data.append(byt([s_[1] for s_ in scenes], label='gs_mx'))
    data.append(byt([s_[2] for s_ in scenes], label='gs_my'))
    data.append(byt([s_[3] for s_ in scenes], label='gs_mc'))
    data.append(byt([s_[4] for s_ in scenes], label='gs_bl'))
    defs = ['GT_SCENES = %d' % len(scenes), 'JPF = 3']
    src = skeleton('Generative Garden', defs, ['d_lib.s', 'd_garden.s'], '\n'.join(data))
    song = song_for(61, scale='major', tempo=7, style='pluck')
    return Demo('generative-garden', 'Generative Garden',
                'Trees grow branch by branch under a dusk, night, day and dawn sky. Every branch is drawn by a stack of jobs: it forks into two shorter ones at a slightly random angle until the twigs bloom. No two trees are the same.',
                'real time recursive tree growth: a job stack, sine and cosine tables, signed multiplies, an OR line routine and per cell colours in a hires bitmap, SID music',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)



# ---------------------------------------------------------------- analog clock

def d_clock():
    def pt(i, r):
        a = math.radians(i * 6)
        return int(round(128 + r * math.sin(a))), int(round(96 - r * math.cos(a)))
    tabs = {}
    def put(name, r_of):
        xs, ys = [], []
        for i in range(60):
            x, y = pt(i, r_of(i))
            xs.append(x)
            ys.append(y)
        tabs[name + 'x'] = xs
        tabs[name + 'y'] = ys
    put('ck_o', lambda i: 94)
    put('ck_i', lambda i: 82 if i % 5 == 0 else 89)
    put('ck_s', lambda i: 70)
    put('ck_m', lambda i: 62)
    put('ck_n', lambda i: 40)
    put('ck_d', lambda i: 75)
    cols = []
    for cy in range(25):
        for cx in range(40):
            d = math.hypot(cx * 8 + 4 - 160, cy * 8 + 4 - 96)
            bg = 6 if d < 100 else 0
            fg = 1 if d < 30 else 15 if d < 66 else 14 if d < 80 else 7
            if cy == 24:
                fg, bg = 15, 0
            cols.append((fg << 4) | bg)
    data = [bmp_tables()]
    for k in ('ck_ox', 'ck_oy', 'ck_ix', 'ck_iy', 'ck_sx', 'ck_sy', 'ck_mx', 'ck_my', 'ck_nx', 'ck_ny', 'ck_dx', 'ck_dy'):
        data.append(byt(tabs[k], label=k))
    data.append(bytes_hex(cols, label='ck_col'))
    # numerals: 12 3 6 9 in the dial
    nums = [('12', 19, 2), ('3', 28, 11), ('6', 20, 20), ('9', 11, 11)]
    data.append(byt([n[1] for n in nums], label='ck_nc'))
    data.append(byt([n[2] for n in nums], label='ck_nr'))
    data.append('ck_nl .byt ' + ','.join('<ck_t%d' % i for i in range(4)))
    data.append('ck_nh .byt ' + ','.join('>ck_t%d' % i for i in range(4)))
    for i, n in enumerate(nums):
        data.append('ck_t%d .byt %s' % (i, strz(n[0])))
    src = skeleton('Block Clock', [], ['d_lib.s', 'd_clock.s'], '\n'.join(data))
    song = song_for(71, scale='major', tempo=8, style='tri')
    return Demo('block-clock', 'Block Clock',
                'An analog clock that runs on the raster interrupt: a dial with sixty ticks, hour, minute and second hands drawn as XOR lines, a ring of dots that fills with the seconds, and a digital readout. It starts at ten past ten, as clocks in the shops do.',
                'real time line drawing in a hires bitmap with sine tables from Python, a software clock counted in the raster interrupt, SID music',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)



# ---------------------------------------------------------------- sprites and backdrops

def sphere_sprite(r=5.5, light=(-0.5, -0.6, 0.62)):
    """a multicolour sprite ball: 01 shadow, 10 own colour, 11 highlight (63 bytes)"""
    rows = []
    for y in range(21):
        byte3 = []
        px = []
        for x in range(12):
            nx = (x + 0.5 - 6) / 6.0
            ny = (y - 10) / 10.5
            d = nx * nx + ny * ny
            if d > 1:
                px.append(0)
                continue
            nz = math.sqrt(1 - d)
            lum = nx * light[0] + ny * light[1] + nz * light[2]
            px.append(3 if lum > 0.82 else 2 if lum > 0.32 else 1)
        for k in range(3):
            b = 0
            for j in range(4):
                b |= px[k * 4 + j] << (6 - 2 * j)
            byte3.append(b)
        rows += byte3
    return rows


def pad64(sprite):
    return sprite + [0] * (64 - len(sprite))


def glyph_sprite(ch):
    """a letter from the ROM font, 8 x 7 pixels each drawn 3 times wide and tall (hires sprite, 63 bytes)"""
    import fonts
    g = fonts.rom_glyph(demofx.scr(ch)[0])
    rows = []
    for y in range(7):
        bits = []
        for x in range(8):
            bits += [g[y][x]] * 3
        for _ in range(3):
            for k in range(3):
                b = 0
                for j in range(8):
                    b = (b << 1) | bits[k * 8 + j]
                rows.append(b)
    return rows


def backdrop(level, fg, text=None, scrolltext=None):
    """(screen bytes, colour bytes) - ramp characters by level(row, col) 0-95 plus rows of text {row: (text, colour)}"""
    scr_, col = [], []
    for r in range(25):
        for c in range(40):
            scr_.append(128 + max(0, min(95, int(level(r, c)))))
            col.append(8 + fg)
    for r, (t, colr) in (text or {}).items():
        codes = demofx.scr(t)
        start = (40 - len(codes)) // 2
        for c in range(40):
            scr_[r * 40 + c] = 32 if c < start or c >= start + len(codes) else codes[c - start]
            col[r * 40 + c] = colr
    for c in range(40):
        scr_[24 * 40 + c] = 32
        col[24 * 40 + c] = 1
    return scr_, col


def sprite_demo_src(title, defs, effect, data, scrmsg, irq=None):
    defs = defs + ['SCRROW = 24', 'SCRNORM = $18', 'SCRSPD = 2']
    irq = irq or [(242, 'scr_h1', 0), (252, 'h_bot', 0)]
    return skeleton(title, defs, ['d_math.s', 'scroll.s', 'ramp.s', 'd_spr.s', effect], data + '\nscr_msg .byt %s\nscr_col .byt %s\n' % (
        strz(scrmsg), ','.join(str(c) for c in [1, 1, 15, 12, 15, 1, 7, 1, 15, 12, 11, 12, 15, 1, 1, 15, 3, 1, 3, 15, 1, 7, 15, 12, 15, 1, 5, 13, 1, 13, 5, 1])), irq=irq)



# ---------------------------------------------------------------- vector balls

def d_vball():
    cube = [(sx, sy, sz) for sz in (-46, 46) for sy in (-46, 46) for sx in (-46, 46)]
    ring = [(int(round(70 * math.cos(i * math.pi / 4))), int(round(70 * math.sin(i * math.pi / 4))), 0) for i in range(8)]
    helix = [(int(round(58 * math.cos(i * math.pi / 2.2))), -72 + 20 * i, int(round(58 * math.sin(i * math.pi / 2.2)))) for i in range(8)]
    octa = [(70, 0, 0), (-70, 0, 0), (0, 70, 0), (0, -70, 0), (0, 0, 70), (0, 0, -70), (0, 0, 24), (0, 0, -24)]
    anti = [(50, -40, 50), (-50, -40, 50), (-50, -40, -50), (50, -40, -50), (70, 40, 0), (0, 40, 70), (-70, 40, 0), (0, 40, -70)]
    wave = [(-77 + 22 * i, int(round(46 * math.sin(i * 0.95))), int(round(46 * math.cos(i * 0.95)))) for i in range(8)]
    shapes = [cube, ring, helix, octa, anti, wave]
    flat = []
    for sh in shapes:
        flat += [p[0] & 255 for p in sh] + [p[1] & 255 for p in sh] + [p[2] & 255 for p in sh]
    def level(r, c):
        base = 95 * (r / 24.0) ** 2.2 * 0.7
        if r >= 12:
            t = (c - 20) * (r - 10)
            if t % 24 in (0, 1, 23) or r in (13, 15, 18, 22):
                base = min(95, base + 34)
        return base
    scr_, col = backdrop(level, 3, {1: ('VECTOR BALLS', 1), 2: ('8 SPRITES - 6 SHAPES - 3D', 3)})
    sp = pad64(sphere_sprite())
    data = [bytes_hex(sin256(), label='sin256'), byt(flat, label='vb_shape'),
            byt([2, 8, 7, 5, 3, 14, 4, 10], label='vb_col'), byt(sp, label='sp_data'),
            byt(scr_, label='bd_scr', per=40), byt(col, label='bd_colr', per=40), byt([0, 6, 14], label='bd_theme')]
    defs = ['SP_LEN = 64', 'BD_CHARS = 0', 'VB_SHAPES = %d' % len(shapes), 'VB_FRAMES = 360']
    src = sprite_demo_src('Vector Balls', defs, 'd_vball.s', '\n'.join(data),
                          '   v e c t o r   b a l l s   ...   eight sprites on the corners of a 3d shape   ...   every ball is turned about two axes with signed multiplies, the nearest gets sprite 0 and the near ones are doubled   ...   cube, ring, helix, octahedron, antiprism and wave morph into each other   ...   press space to leave      ')
    song = song_for(83, scale='dorian', tempo=6, style='arp')
    return Demo('vector-balls', 'Vector Balls',
                'The classic vector balls: eight sprite balls sit on the corners of a 3D shape that turns about two axes and morphs from a cube into a ring, a helix, an octahedron, an antiprism and a wave. The nearest ball is always in front and the near half are doubled in size.',
                'real time 3D rotation of eight sprite balls with signed multiplies, depth ranking for the sprite priority, sprite expansion for depth, a ramp font backdrop with a perspective grid, SID music and a scroller',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)



# ---------------------------------------------------------------- ball collider

def d_bounce():
    r = random.Random(9)
    xs = [4, 7, 10, 13, 5, 8, 11, 15]
    ys = [6, 8, 10, 7, 11, 6, 9, 11]
    vx = [r.randint(-40, 40) & 255 for _ in range(8)]
    vy = [r.randint(-40, 40) & 255 for _ in range(8)]
    def level(row, c):
        if row in (4, 22) and 3 <= c <= 36 or c in (3, 36) and 4 <= row <= 22:
            return 95
        if 4 < row < 22 and 3 < c < 36:
            return 8 + ((row + c) % 2) * 3 + (row * 2)
        return max(0, 14 - abs(row - 13))
    scr_, col = backdrop(level, 1, {1: ('BALL COLLIDER', 1), 2: ('8 BALLS - TURNING GRAVITY', 3)})
    data = [bytes_hex(sin256(), label='sin256'), byt(xs, label='bn_x0'), byt(ys, label='bn_y0'), byt(vx, label='bn_vx'),
            byt(vy, label='bn_vy'), byt([2, 8, 7, 5, 3, 14, 4, 10], label='bn_col'), byt([0, 2, 0, 254], label='gdx'),
            byt([2, 0, 254, 0], label='gdy'), byt(pad64(sphere_sprite()), label='sp_data'),
            byt(scr_, label='bd_scr', per=40), byt(col, label='bd_colr', per=40), byt([0, 6, 14], label='bd_theme')]
    defs = ['SP_LEN = 64', 'BD_CHARS = 0', 'GFRAMES = 420']
    src = sprite_demo_src('Ball Collider', defs, 'd_bounce.s', '\n'.join(data),
                          '   b a l l   c o l l i d e r   ...   eight sprite balls in a box   ...   gravity turns a quarter every few seconds and gives everybody a kick   ...   when two balls touch they swap their speed on the axis of impact and flash white, because the vic-ii sprite collision register says so   ...   press space to leave      ')
    song = song_for(97, scale='mixolydian', tempo=6, style='lead', drum='break')
    return Demo('ball-collider', 'Ball Collider',
                'Eight sprite balls bounce in a box with gravity that turns a quarter every few seconds. Balls that touch swap their speed on the axis of impact and flash white: the VIC-II sprite collision register says when, and a software test says how hard.',
                'real time physics on eight sprites (16 bit positions, velocities, wall losses, pair tests with a signed compare), the sprite collision register, a ramp font backdrop, SID music and a scroller',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)



# ---------------------------------------------------------------- bobbing letters

def d_bobble():
    alpha = ' ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-!.'
    msgs = ['RETRO 64 ', 'C64 DEMO', 'SID  VIC', '6510 CPU', 'MUSIC!!!', 'ENJOY IT', 'KEEP ON!', 'HACK ALL']
    msgs = [m[:8].ljust(8) for m in msgs]
    sp = []
    for ch in alpha:
        sp += pad64([0] * 63 if ch == ' ' else glyph_sprite(ch))
    blocks = []
    for m in msgs:
        blocks += [64 + alpha.index(c) for c in m]
    bx = [40 + 36 * i for i in range(8)]
    r = random.Random(3)
    def level(row, c):
        return 95 * (row / 24.0) ** 1.4
    scr_, col = backdrop(level, 7, {1: ('BOBBING LETTERS', 1), 2: ('8 SPRITES ON SINE WAVES', 5)})
    ph = [(i * 32) & 255 for i in range(8)]
    ph2 = [(i * 28) & 255 for i in range(8)]
    ph3 = [(i * 40) & 255 for i in range(8)]
    fy = [60 + ((i * 53) % 150) for i in range(8)]
    cols = [2, 8, 7, 13, 5, 3, 14, 4, 10, 2, 8, 7, 13, 5, 3, 14]
    data = [bytes_hex(sin256(), label='sin256'), byt(blocks, label='bl_msg'), byt([b & 255 for b in bx], label='bl_bxl'),
            byt([b >> 8 for b in bx], label='bl_bxh'), byt(ph, label='bl_ph'), byt(ph2, label='bl_ph2'), byt(ph3, label='bl_ph3'),
            byt(fy, label='bl_fy'), byt(cols, label='bl_col'), byt(sp, label='sp_data', per=16),
            byt(scr_, label='bd_scr', per=40), byt(col, label='bd_colr', per=40), byt([0, 4, 2], label='bd_theme')]
    defs = ['SP_LEN = %d' % len(sp), 'BD_CHARS = 0', 'BL_MSGS = %d' % len(msgs), 'BL_HOLD = 420']
    src = sprite_demo_src('Bobbing Letters', defs, 'd_bobble.s', '\n'.join(data),
                          '   b o b b i n g   l e t t e r s   ...   eight double size sprites with glyphs copied from the character rom   ...   each letter rides two sine waves and a third one moves it sideways   ...   when the message changes the letters fly out to the right, get their new shapes and ease back in   ...   press space to leave      ')
    song = song_for(101, scale='major', tempo=6, style='arp', drum='house')
    return Demo('bobbing-letters', 'Bobbing Letters',
                'Eight double size sprite letters ride three sine waves in front of a sunset, change colour as they go, and swap messages: the letters fly off to the right, take their new shapes and glide back in with an ease-out.',
                'sprite letters drawn from the ROM font, X and Y expansion, 16 bit eased positions, sine waves, the sprite X MSB register, a ramp font backdrop, SID music and a scroller',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)



# ---------------------------------------------------------------- snowfall

def pine_tiles(w=24, h=40):
    """a pine tree drawn as pixels, cut into 8x8 tiles: (tile grid of indices, list of tile byte lists)"""
    g = [[0] * w for _ in range(h)]
    tiers = [(0, 15, 3, 10), (11, 27, 3, 12), (22, 38, 2, 12)]   # top y, bottom y, top half width, bottom half width
    for y0, y1, w0, w1 in tiers:
        for y in range(y0, y1 + 1):
            hw = w0 + (w1 - w0) * (y - y0) / max(1, y1 - y0)
            hw = hw if y > y0 else 1
            for x in range(w):
                if abs(x + 0.5 - w / 2) <= hw:
                    g[y][x] = 1
    for y in range(h - 3, h):
        for x in range(w // 2 - 1, w // 2 + 1):
            g[y][x] = 1
    tiles, grid = [], []
    for ty in range(h // 8):
        row = []
        for tx in range(w // 8):
            t = []
            for y in range(8):
                b = 0
                for x in range(8):
                    b = (b << 1) | g[ty * 8 + y][tx * 8 + x]
                t.append(b)
            if t not in tiles:
                tiles.append(t)
            row.append(tiles.index(t))
        grid.append(row)
    return grid, tiles


def flake_sprite(r):
    """a snowflake with arms of length r, centred in a 24 x 21 sprite (hires)"""
    px = [[0] * 24 for _ in range(21)]
    cx, cy = 12, 10
    for d in range(-r, r + 1):
        for (dx, dy) in ((1, 0), (0, 1), (1, 1), (1, -1)):
            x, y = cx + d * dx, cy + d * dy
            if 0 <= x < 24 and 0 <= y < 21:
                px[y][x] = 1
    for (x, y) in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
        px[y][x] = 1
    if r >= 5:
        for d in (-r + 2, r - 2):
            for k in (-2, -1, 1, 2):
                for (x, y) in ((cx + d, cy + k), (cx + k, cy + d)):
                    if 0 <= x < 24 and 0 <= y < 21:
                        px[y][x] = 1
    out = []
    for y in range(21):
        for k in range(3):
            b = 0
            for j in range(8):
                b = (b << 1) | px[y][k * 8 + j]
            out.append(b)
    return out


def d_snow():
    r = random.Random(12)
    grid, tiles = pine_tiles()
    first = 224
    trees = [(1, 17), (5, 18), (10, 17), (26, 18), (31, 17), (36, 18)]
    moon = (4, 32)
    def level(row, c):
        v = 2 + max(0, row - 8) * 2.2
        return v
    scr_, col = backdrop(level, 1, {1: ('SNOWFALL', 1), 2: ('16 FLAKES ON 8 SPRITES', 3)})
    # stars
    for _ in range(26):
        rr, cc = r.randint(4, 13), r.randint(0, 39)
        if scr_[rr * 40 + cc] >= 128:
            scr_[rr * 40 + cc] = 46
            col[rr * 40 + cc] = 1
    # the moon
    for dr in (0, 1):
        for dc in (0, 1):
            scr_[(moon[0] + dr) * 40 + moon[1] + dc] = 128 + 95
            col[(moon[0] + dr) * 40 + moon[1] + dc] = 8 + 7
    # the trees (colour 5 = green) with bases above the snow
    for tc, tr_ in trees:
        for ty in range(5):
            for tx in range(3):
                rr, cc = tr_ - 4 + ty, tc + tx
                if cc < 40:
                    code = first + grid[ty][tx]
                    scr_[rr * 40 + cc] = code
                    col[rr * 40 + cc] = 5
    # snow on the ground
    for c in range(40):
        for rr in (22, 23):
            scr_[rr * 40 + c] = 128 + (95 if rr == 23 else r.choice([95, 95, 92, 88]))
            col[rr * 40 + c] = 8 + 1
    fl = 16
    xs = [r.randint(2, 19) for _ in range(fl)]
    ys = [40 + i * 12 + r.randint(0, 6) for i in range(fl)]
    sh = [i % 3 for i in range(fl)]
    r.shuffle(sh)
    phs = [r.randint(0, 255) for _ in range(fl)]
    sp = pad64(flake_sprite(3)) + pad64(flake_sprite(5)) + pad64(flake_sprite(8))
    chars = []
    for t in tiles:
        chars += t
    data = [bytes_hex(sin256(), label='sin256'), byt(xs, label='fl_x0'), byt(ys, label='fl_y0'), byt(sh, label='fl_sh'),
            byt(phs, label='fl_ph'), byt([12, 20, 30], label='fl_spd'), byt([15, 1, 1], label='fl_col'),
            byt(sp, label='sp_data', per=16), byt(chars, label='bd_chars'),
            byt(scr_, label='bd_scr', per=40), byt(col, label='bd_colr', per=40), byt([0, 6, 14], label='bd_theme')]
    defs = ['SP_LEN = %d' % len(sp), 'BD_CHARS = %d' % len(tiles), 'BD_FIRST = %d' % first]
    irq = [(60 + 10 * k, 'mux_irq', 0) for k in range(8)] + [(242, 'scr_h1', 0), (252, 'h_bot', 0)]
    src = sprite_demo_src('Snowfall', defs, 'd_snow.s', '\n'.join(data),
                          '   s n o w f a l l   ...   merry christmas and a happy new year   ...   sixteen snowflakes of three sizes share eight hardware sprites: a multiplexer sorts them by height and a raster interrupt hands every sprite its next flake as soon as it has finished the last   ...   the carol is jingle bells   ...   press space to leave      ',
                          irq=irq)
    song = carols.jingle_bells()
    return Demo('snowfall', 'Snowfall',
                'Sixteen snowflakes of three sizes and speeds drift past pine trees and a moon, on only eight hardware sprites: a sprite multiplexer sorts the flakes by height and a chain of raster interrupts hands every sprite its second flake as soon as the first has finished. Jingle Bells plays on the SID.',
                'a sprite multiplexer (insertion sort by y, eight raster interrupts with lines worked out every frame), custom pine tree characters, a ramp font night sky, SID music (Jingle Bells, traditional) and a scroller',
                src, {'song.s': song.asm()}, notes='Music: Jingle Bells (traditional), arranged for the three SID voices.')



# ---------------------------------------------------------------- text mode demos

SCRCOLS = [1, 1, 15, 12, 15, 1, 7, 1, 15, 12, 11, 12, 15, 1, 1, 15, 3, 1, 3, 15, 1, 7, 15, 12, 15, 1, 5, 13, 1, 13, 5, 1]


def txt_demo_src(title, defs, effect, data, scrmsg, ramp=True, theme=(0, 0, 0, 0, 1), scrcols=None):
    """a text mode demo: d_txt.s set up, double buffered (the effect sets tready), scroller on row 24"""
    defs = defs + ['SCRROW = 24', 'SCRSPD = 2', 'TX_RAMP = %d' % (1 if ramp else 0), 'TXV = %s' % ('$18' if ramp else '$08'),
                   'SCRNORM = %s' % ('$18' if ramp else '$08')]
    files = ['d_math.s', 'scroll.s'] + (['ramp.s'] if ramp else []) + ['d_txt.s', effect]
    data = data + '\ntx_theme .byt %s\nscr_msg .byt %s\nscr_col .byt %s\n' % (
        ','.join(str(t) for t in theme), strz(scrmsg), ','.join(str(c) for c in (scrcols or SCRCOLS)))
    return skeleton(title, defs, files, data, irq=[(242, 'scr_h1', 0), (252, 'h_bot', 0)])


def row_tables():
    return [byt([(r * 40) & 255 for r in range(25)], label='ro_l_'), byt([(r * 40) >> 8 for r in range(25)], label='ro_h_')]


# ---------------------------------------------------------------- matrix rain

def mx_glyphs():
    r = random.Random(1999)
    out = []
    for _ in range(64):
        while True:
            g = [[0] * 8 for _ in range(8)]
            for _ in range(r.randint(2, 4)):
                t = r.choice('hhvvdd.')
                if t == 'h':
                    y = r.randint(1, 6)
                    x0 = r.randint(0, 3)
                    for x in range(x0, min(7, x0 + r.randint(3, 6))):
                        g[y][x] = 1
                elif t == 'v':
                    x = r.randint(1, 6)
                    y0 = r.randint(0, 3)
                    for y in range(y0, min(7, y0 + r.randint(3, 6))):
                        g[y][x] = 1
                elif t == 'd':
                    x, y = r.randint(0, 4), r.randint(0, 3)
                    dx = r.choice((1, -1))
                    if dx < 0:
                        x += 3
                    for k in range(r.randint(3, 5)):
                        if 0 <= x + dx * k < 8 and y + k < 8:
                            g[y + k][x + dx * k] = 1
                else:
                    g[r.randint(1, 6)][r.randint(1, 6)] = 1
            if sum(map(sum, g)) >= 12:
                break
        out += [sum(g[y][x] << (7 - x) for x in range(8)) for y in range(8)]
    return out


def d_matrix():
    msgs = [(10, 'WAKE UP, NEO...'), (12, 'THE MATRIX HAS YOU')]
    ml, mh, mc = [], [], []
    for row, t in msgs:
        codes = scr(t)
        c0 = (40 - len(codes)) // 2
        for i, c in enumerate(codes):
            if c != 32:
                off = row * 40 + c0 + i
                ml.append(off & 255)
                mh.append(off >> 8)
                mc.append(c)
    cols = [1, 13, 13, 5, 5, 5, 5, 5, 5, 11, 11, 11, 0, 0, 0, 0]
    data = [byt(mx_glyphs(), label='mx_glyph'), byt(cols, label='mx_col'), byt([1, 2, 2, 3], label='mx_spd'),
            byt([(r * 40) & 255 for r in range(25)], label='mx_ro_l'), byt([(r * 40) >> 8 for r in range(25)], label='mx_ro_h'),
            byt(ml, label='mx_mo_l'), byt(mh, label='mx_mo_h'), byt(mc, label='mx_mc'), byt([len(ml)], label='mx_mn'),
            byt([0, 1, 0, 0], label='mx_win')]
    src = txt_demo_src('Matrix Rain', [], 'd_matrix.s', '\n'.join(data),
                       '   m a t r i x   r a i n   ...   forty columns of falling code in hires text mode: every column has a head, a speed and a pause, and every cell remembers how old it is and fades through white, green and grey   ...   the glyphs are 64 made up characters drawn by a script   ...   now and then the rain parts to leave a message   ...   press space to leave      ',
                       ramp=False, theme=(0, 0, 0, 0, 0), scrcols=[1, 13, 13, 5, 5, 5, 11, 11, 5, 5, 13, 13, 1, 13, 5, 5, 13, 1, 13, 5, 11, 5, 13, 1, 13, 13, 5, 5, 11, 5, 5, 13])
    song = song_for(1999, scale='phrygian', tempo=7, style='arp', drum='break')
    return Demo('matrix-rain', 'Matrix Rain',
                'Forty columns of falling code in the original green: bright heads, fading trails of made up glyphs, columns of different speeds that pause and restart, and now and then the rain parts to leave a message.',
                'hires text mode with a custom 64 glyph character set, per cell ageing through a colour table, per column state, a shimmering trail, SID music and a scroller',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)



# ---------------------------------------------------------------- rotozoom

def d_roto():
    tex = []
    for y in range(16):
        for x in range(16):
            a = 2 * math.pi * x / 16
            b = 2 * math.pi * y / 16
            v = math.tanh(2.6 * math.sin(a) * math.sin(b)) * 0.8 + 0.25 * math.cos(2 * a + 2 * b)
            tex.append(128 + max(0, min(95, int(48 + 47 * v))))
    pals = [(0, 6, 14, 1), (0, 9, 8, 7), (0, 2, 10, 1), (0, 11, 5, 13), (6, 14, 3, 1), (0, 4, 14, 3)]
    data = [bytes_hex(sin256(), label='sin256'), byt(tex, label='rz_tex'), byt([c for p in pals for c in p], label='rz_pals')]
    src = txt_demo_src('Rotozoom', ['RZ_PALS = %d' % len(pals)], 'd_roto.s', '\n'.join(data),
                       '   r o t o z o o m   ...   a sixteen by sixteen texture of ramp font levels, rotated and zoomed over the whole screen in real time   ...   every sample steps through the texture by cosine and sine times the zoom, the zoom and the centre follow sine waves and the palette changes now and then   ...   press space to leave      ',
                       theme=(0, 6, 14, 0, 9))
    song = song_for(64, scale='dorian', tempo=6, style='lead', drum='house')
    return Demo('rotozoom', 'Rotozoom',
                'A real time rotozoomer: a small texture of dithered gradients is rotated and zoomed over the whole text screen while the centre drifts and the palette changes. It replaces the old kaleidoscope, which the newer mirror demos made redundant.',
                'per sample 8.8 fixed point texture stepping (20 x 24 samples, two cells each), signed 8 bit multiplies for the rotation, double buffered multicolour ramp font text, palette changes, SID music and a scroller',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)



# ---------------------------------------------------------------- falling sand

def d_sand():
    walls = set()
    for row, off in ((5, 0), (7, 4), (9, 0), (11, 4), (13, 0)):
        for c in range(3 + off, 38, 8):
            walls.add((row, c))
    for i in range(0, 14):          # the two funnels (4-connected, or the grains slip through)
        r = 15 + i * 7 // 13
        for c in (i, i + 1):
            walls.add((r, c))
            walls.add((r, 39 - c))
    walls = sorted(walls)
    walls = [(r, c) for r, c in walls if r < 22]
    cols = [0, 7, 8, 10, 13, 14]
    h1, h2 = 14, 25
    data = [bytes_hex(sin256(), label='sin256'), byt(cols, label='sand_col'), byt([r for r, c in walls], label='fs_wr'),
            byt([c for r, c in walls], label='fs_wc'), byt([(r * 40) & 255 for r in range(26)], label='mulrow_l'),
            byt([(r * 40) >> 8 for r in range(26)], label='mulrow_h'), byt([0, 85, 170], label='fs_ph'), byt([8, 20, 31], label='fs_base')]
    src = txt_demo_src('Falling Sand', ['FS_WALLS = %d' % len(walls), 'FS_H1 = %d' % (h1 + 1), 'FS_H2 = %d' % (h2 + 1)], 'd_sand.s', '\n'.join(data),
                       '   f a l l i n g   s a n d   ...   a cellular automaton: every grain falls if it can and slips sideways if it cannot   ...   three spouts pour colours over a field of pegs onto two funnels, and now and then a trap door opens in the floor so the pile drains and the cycle starts again   ...   only the cells that change are redrawn   ...   press space to leave      ',
                       ramp=False, theme=(0, 0, 0, 0, 11))
    song = song_for(1982, scale='minor', tempo=7, style='arp', drum='break')
    return Demo('falling-sand', 'Falling Sand',
                'A falling sand simulation in text mode: three spouts pour coloured grains over a field of pegs onto two funnels, the grains pile up and slide down the slopes like real sand, and now and then a trap door opens in the floor so that the heap drains away. It replaces the old dither tunnel, which the newer tunnel demos had made redundant.',
                'a cellular automaton on a 64 byte stride grid with indirect indexed addressing, bottom up scanning with alternating slide directions, incremental screen updates, SID music and a scroller',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)



# ---------------------------------------------------------------- life bloom

def d_life():
    hdec = [max(0, h - (h >> 2) - 1) for h in range(256)]
    offs = [-65, -64, -63, -1, 0, 1, 63, 64, 65]
    surv = [0, 0, 1, 1, 0, 0, 0, 0, 0]
    birth = [0, 0, 0, 1, 0, 0, 0, 0, 0]
    data = [byt([2, 8, 7, 5, 3, 14, 4, 10], label='life_pal'), byt(hdec, label='hdec'), byt(surv, label='surv'), byt(birth, label='birth'),
            byt([o & 255 for o in offs], label='off_l'), byt([(o >> 8) & 255 for o in offs], label='off_h'),
            byt([(r * 40) & 255 for r in range(25)], label='mulrow_l'), byt([(r * 40) >> 8 for r in range(25)], label='mulrow_h')]
    src = txt_demo_src('Life Bloom', [], 'd_life.s', '\n'.join(data),
                       '   l i f e   b l o o m   ...   conway\'s game of life on a torus of forty by twenty four cells   ...   a cell is born in a colour that depends on its row and the generation, and when it dies it fades away over a dozen generations   ...   when little is happening for a while a new random soup is seeded   ...   press space to leave      ',
                       theme=(0, 6, 14, 0, 1))
    song = song_for(2025, scale='lydian', tempo=7, style='lead', drum='sparse')
    return Demo('life-bloom', 'Life Bloom',
                "Conway's Game of Life with glowing trails: every cell is born in a colour of its own and fades away over a dozen generations after it dies, so gliders leave comets and oscillators bloom. When the world settles down a fresh random soup is seeded. It replaces the old Mandelbrot demo, which the many newer fractal demos had made redundant.",
                'a 40 x 24 toroidal automaton with edge copies, nine row pointers and indirect indexed summing, rule tables, per cell fade levels on the ramp font, incremental screen updates, SID music and a scroller',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)



# ---------------------------------------------------------------- lava lamp

def d_lava():
    sq = [min(255, v * v * 2) for v in range(64)] + [min(255, v * v * 5) for v in range(64)]
    inv = [max(0, int(90 / (1 + (d / 55.0) ** 2)) - 4) for d in range(256)]
    def smooth(t):
        t = max(0.0, min(1.0, t))
        return t * t * (3 - 2 * t)
    lut = [128 + int(95 * smooth((a - 4) / 112.0)) for a in range(256)]
    pals = [(0, 2, 8, 7), (0, 6, 4, 13), (0, 9, 8, 1), (0, 11, 5, 13)]
    r = random.Random(77)
    data = [bytes_hex(sin256(), label='sin256'), byt(sq, label='sqtab'), byt(inv, label='inv'), byt(lut, label='lut'),
            byt([0, 0, 64, 64, 64], label='lv_kind'), byt([1, 2, 1, 3, 2], label='lv_fx'), byt([2, 1, 3, 1, 2], label='lv_fy'),
            byt([14, 17, 12, 18, 9], label='lv_ax'), byt([10, 11, 9, 11, 10], label='lv_ay'),
            byt([r.randint(0, 255) for _ in range(5)], label='lv_px'), byt([r.randint(0, 255) for _ in range(5)], label='lv_py'),
            byt([c for p in pals for c in p], label='lv_pals')]
    src = txt_demo_src('Lava Lamp', ['LV_PALS = %d' % len(pals)], 'd_lava.s', '\n'.join(data),
                       '   l a v a   l a m p   ...   five metaballs in real time: every point of a twenty by twelve grid adds up one over distance squared for all five balls, and the sum is turned into a level of the dithered ramp font   ...   the balls drift on sine waves of their own and merge and part again   ...   the palette changes now and then   ...   press space to leave      ',
                       theme=(0, 2, 8, 0, 7))
    song = song_for(1963, scale='dorian', tempo=7, style='tri', drum='half')
    return Demo('lava-lamp', 'Lava Lamp',
                'Five metaballs drift, merge and part in real time: the field is summed from one over distance squared for every ball on a 20 x 12 grid and shown through the dithered ramp font, with a glow around every blob and a palette that changes now and then.',
                'real time metaballs with table lookups (squares and inverse squares), unrolled per ball code, signed multiplies for the sine paths, double buffered multicolour ramp font text, SID music and a scroller',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)



# ---------------------------------------------------------------- screen melt

def _blank():
    return [[0] * 40 for _ in range(24)], [[1] * 40 for _ in range(24)]


def pic_title():
    lv, fg = _blank()
    for r in range(24):
        for c in range(40):
            d = math.hypot((c - 20) / 20.0, (r - 11.5) / 12.0)
            lv[r][c] = max(0, int(34 * (1 - d)))
    word = 'MELT'
    px = set()
    for i, ch in enumerate(word):
        g = fonts.rom_glyph(scr(ch)[0])
        for y in range(8):
            for x in range(8):
                if g[y][x]:
                    for dy in (0, 1):
                        px.add((3 + 2 * y + dy, 4 + 8 * i + x))
    cols = [7, 7, 7, 8, 8, 8, 10, 10, 2, 2, 2, 2, 10, 10, 8, 8]
    for (r, c) in px:
        lv[r][c] = 95
        fg[r][c] = cols[r - 3]
    for (r, c) in list(px):
        for dr, dc in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            rr, cc = r + dr, c + dc
            if 0 <= rr < 24 and 0 <= cc < 40 and (rr, cc) not in px:
                lv[rr][cc] = max(lv[rr][cc], 52)
                fg[rr][cc] = 2
    # a line under the word
    for c in range(6, 34):
        lv[20][c] = 70
        fg[20][c] = 7 if c % 2 else 8
    return lv, fg


def pic_sunset():
    lv, fg = _blank()
    for r in range(24):
        for c in range(40):
            if r < 14:
                lv[r][c] = int(6 + 62 * (r / 13.0) ** 1.6)
                fg[r][c] = 7
            else:
                lv[r][c] = 0
    sun = (20, 11.0)
    for r in range(14):
        for c in range(40):
            d = math.hypot((c - sun[0]) / 1.0, (r - sun[1]) / 0.85)
            if d < 7.5:
                if r >= 9 and (r % 2 == 1 or r > 11):
                    continue
                lv[r][c] = 95
                fg[r][c] = 7 if r < 10 else 8
            elif d < 10:
                lv[r][c] = max(lv[r][c], int(72 - (d - 7.5) * 14))
                fg[r][c] = 8
    for c in range(40):                       # mountains
        h = int(2 + 2 * math.sin(c * 0.5) + 1.5 * math.sin(c * 1.3 + 2))
        for r in range(14 - h, 14):
            lv[r][c] = 0
    for r in (15, 17, 20):                    # the grid
        for c in range(40):
            lv[r][c] = 76
            fg[r][c] = 4
    for k in range(-10, 11):
        for r in range(14, 24):
            c = int(round(20 + k * (r - 13) * 0.55))
            if 0 <= c < 40:
                lv[r][c] = 76
                fg[r][c] = 4
    return lv, fg


def pic_planet():
    lv, fg = _blank()
    rr = random.Random(5)
    for _ in range(36):
        lv[rr.randint(0, 23)][rr.randint(0, 39)] = rr.randint(30, 95)
    cx, cy, rad = 15.0, 11.5, 9.5
    light = (-0.55, -0.5, 0.67)
    for r in range(24):
        for c in range(40):
            x, y = (c + 0.5 - cx) / rad, (r + 0.5 - cy) / rad
            if x * x + y * y < 1:
                z = math.sqrt(1 - x * x - y * y)
                l = max(0.0, x * light[0] + y * light[1] + z * light[2])
                lv[r][c] = int(10 + 82 * l)
                band = int((y + 1) * 5) % 3
                fg[r][c] = (3, 14, 13)[band]
    for r in range(24):                        # the ring
        for c in range(40):
            x, y = (c + 0.5 - cx) / 17.0, (r + 0.5 - cy) / 3.4
            q = x * x + y * y
            if 0.78 < q < 1.06:
                front = r + 0.5 > cy
                inside = ((c + 0.5 - cx) / rad) ** 2 + ((r + 0.5 - cy) / rad) ** 2 < 1
                if front or not inside:
                    lv[r][c] = 84 if q < 0.95 else 62
                    fg[r][c] = 7 if q < 0.95 else 8
    return lv, fg


def pic_vortex():
    lv, fg = _blank()
    pal = [2, 8, 7, 5, 3, 14, 4, 10]
    for r in range(24):
        for c in range(40):
            dx, dy = c + 0.5 - 20, r + 0.5 - 12
            d = math.hypot(dx, dy)
            a = math.atan2(dy, dx)
            lv[r][c] = max(0, min(95, int(46 + 48 * math.sin(d * 0.8 - a * 3))))
            fg[r][c] = pal[int((a + math.pi) / (2 * math.pi) * 8) % 8]
    return lv, fg


def d_melt():
    pics = [pic_title(), pic_sunset(), pic_planet(), pic_vortex()]
    blob = []
    for lv, fg in pics:
        for c in range(40):
            for r in range(24):
                blob += [128 + lv[r][c], 8 + fg[r][c]]
    data = [byt([(1920 * p + 0) & 255 for p in range(4)], label='pb_l_'), byt(blob, label='pic', per=48),
            byt([(x * 48) & 255 for x in range(40)], label='x48_l'), byt([(x * 48) >> 8 for x in range(40)], label='x48_h')]
    # the picture bases need the address of pic: written as expressions
    pbl = ' .byt ' + ','.join('<(pic+%d)' % (1920 * p) for p in range(4))
    pbh = ' .byt ' + ','.join('>(pic+%d)' % (1920 * p) for p in range(4))
    data[0] = 'pb_l\n' + pbl + '\npb_h\n' + pbh + '\n'
    src = txt_demo_src('Screen Melt', [], 'd_melt.s', '\n'.join(data),
                       '   s c r e e n   m e l t   ...   four pictures built from the dithered ramp font melt into each other column by column: every column waits for a random delay, which is a random walk across the screen like in the famous wipe, and then falls faster and faster   ...   only the columns that move are redrawn   ...   press space to leave      ',
                       theme=(0, 6, 2, 0, 1))
    song = song_for(1993, scale='harmonic', tempo=6, style='saw', drum='dnb')
    return Demo('screen-melt', 'Screen Melt',
                'Four pictures built from the dithered ramp font - a title, an outrun sunset, a ringed planet and a vortex - melt into each other column by column, with a random walk of start delays and a fall that accelerates, like the classic shooter wipe.',
                'column major picture storage, indexed indirect (zp,x) writes with a stride of 40, a random walk of delays, accelerating columns, redraw only of moving columns, SID music and a scroller',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)



# ---------------------------------------------------------------- chip jam

def d_chip():
    rowof = [max(0, min(19, 19 - (n - 24) * 19 // 72)) for n in range(128)]
    data = [byt(rowof, label='rowof'), byt([7, 3, 10], label='vcol'), byt([(r * 40) & 255 for r in range(26)], label='mulrow_l'),
            byt([(r * 40) >> 8 for r in range(26)], label='mulrow_h'), byt([0, 6, 14, 3, 1], label='flashcols'),
            byt([min(60, c) for c in range(40)], label='vgrad')]
    src = txt_demo_src('Chip Jam', [], 'd_chip.s', '\n'.join(data),
                       '   c h i p   j a m   ...   a look inside the player: the cursor sweeps across the screen and every sounding voice leaves a dot at the height of its note, which glows away behind it   ...   the three bars underneath fill with every new note, and the drum voice flashes the border   ...   all of it read straight from the variables of the sid player   ...   press space to leave      ',
                       theme=(0, 6, 14, 0, 1))
    song = song_for(808, scale='minor', tempo=6, style='pluck', drum='fill')
    return Demo('chip-jam', 'Chip Jam',
                'A look inside the music player: a cursor sweeps across the screen and every sounding SID voice leaves a glowing dot at the height of its note, three bars fill with every new note, and the drum voice flashes the border. All of it is read from the variables of the player itself.',
                'reading the player state (note, gate counter, on flag) from an interrupt driven music engine, a decaying piano roll on the ramp font, peak bars, SID music and a scroller',
                src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)



# ---------------------------------------------------------------- christmas tree

import c64gfx

XM_PAL = [[2, 7, 14, 1, 4, 3, 10, 13],       # the lights
          [1, 1, 15, 12, 15, 1, 7, 1],        # sky stars
          [7, 1, 7, 1, 7, 15, 7, 1]]          # the star on top


def xmas_picture():
    W, H = 160, 176
    px = [[(0, None) for _ in range(W)] for _ in range(H)]

    def put(x, y, c, blink=None):
        if 0 <= x < W and 0 <= y < H:
            px[y][x] = (c, blink)

    def rect(x0, y0, x1, y1, c):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                put(x, y, c)

    rr = random.Random(1982)
    # the moon - a crescent (a pixel is twice as wide as it is high)
    for y in range(H):
        for x in range(W):
            if math.hypot((x - 136) * 2, y - 28) < 11 and math.hypot((x - 133) * 2, y - 26) >= 9.5:
                put(x, y, 7)
    # sky stars (twinkle)
    stars = 0
    while stars < 26:
        x, y = rr.randint(2, 157), rr.randint(2, 90)
        if abs(x - 134) < 16 and y < 44 or abs(x - 80) < 16 and y < 26:
            continue
        put(x, y, 1, ('s', rr.randint(0, 7)))
        stars += 1
    # distant pines (dark blue)
    def pine(cx, base, h, w, c):
        for y in range(base - h, base):
            hw = w * (y - (base - h)) / h
            for x in range(int(cx - hw), int(cx + hw) + 1):
                put(x, y, c)
    for cx, h in ((12, 40), (26, 56), (40, 34), (122, 36), (136, 52), (150, 42)):
        pine(cx, 158, h, h * 0.30, 6)
    # the ground
    for y in range(152, H):
        for x in range(W):
            edge = 152 + int(2.5 * math.sin(x * 0.11) + 1.6 * math.sin(x * 0.27 + 1))
            if y >= edge:
                put(x, y, 1 if (y - edge) < 3 or (x + y) % 5 else 15)
    # the trunk
    rect(75, 138, 84, 158, 9)
    rect(77, 138, 79, 158, 8)
    # the tree: three tiers (y0, y1, half width at the top, half width at the bottom)
    tiers = [(20, 62, 3, 25), (46, 104, 6, 38), (86, 142, 10, 52)]
    def half(y):
        h = -1
        for y0, y1, w0, w1 in tiers:
            if y0 <= y <= y1:
                h = max(h, w0 + (w1 - w0) * (y - y0) / (y1 - y0))
        return h
    for y in range(20, 143):
        h = half(y)
        if h < 0:
            continue
        for x in range(int(80 - h), int(80 + h) + 1):
            c = 5
            if (x + y * 2) % 7 == 0 or (x - y) % 11 == 0:
                c = 13
            if abs(x - 80) > h - 2 and (x + y) % 5 == 0:
                c = 1                                # snow on the branches
            put(x, y, c)
    # the lights, along zig zags down each tier
    li = 0
    for y0, y1, w0, w1 in tiers:
        n = 0
        y = y0 + 7
        while y < y1 - 3:
            h = w0 + (w1 - w0) * (y - y0) / (y1 - y0)
            side = -1 if n % 2 == 0 else 1
            for f in (0.35, 0.8, -0.1):
                x = int(80 + side * f * h) & ~1
                if abs(x - 80) < h - 3:
                    li += 1
                    for dx in (0, 1):
                        for dy in (0, 1, 2):
                            put(x + dx, y + dy, 2, ('l', li % 8))
                    side = -side
            n += 1
            y += 7
    # some baubles
    for (x, y, c) in ((76, 40, 2), (86, 58, 7), (70, 70, 14), (92, 84, 2), (60, 96, 7), (101, 106, 14), (72, 118, 2), (50, 128, 7), (108, 130, 2)):
        for dx in range(-1, 2):
            for dy in range(-1, 2):
                if abs(dx) + abs(dy) < 3:
                    put(x + dx, y + dy, c)
    # the star on top
    for dy in range(-7, 8):
        put(80, 12 + dy, 7, ('t', 0))
        put(81, 12 + dy, 7, ('t', 0))
    for dx in range(-6, 8):
        put(80 + dx, 12, 7, ('t', 0))
    for k in range(1, 5):
        put(80 - k, 12 - k, 7, ('t', 0))
        put(81 + k, 12 - k, 7, ('t', 0))
        put(80 - k, 12 + k, 7, ('t', 0))
        put(81 + k, 12 + k, 7, ('t', 0))
    # the presents
    def gift(x0, y0, w, h, box, ribbon):
        rect(x0, y0, x0 + w - 1, y0 + h - 1, box)
        rect(x0 + w // 2 - 1, y0, x0 + w // 2, y0 + h - 1, ribbon)
        rect(x0, y0 + h // 2 - 1, x0 + w - 1, y0 + h // 2, ribbon)
        rect(x0 + w // 2 - 3, y0 - 3, x0 + w // 2 + 2, y0 - 1, ribbon)
    gift(24, 150, 22, 18, 2, 1)
    gift(52, 156, 16, 14, 14, 7)
    gift(96, 154, 18, 16, 4, 3)
    gift(120, 148, 22, 20, 13, 2)
    gift(34, 142, 12, 8, 3, 2)
    # to cells
    bitmap = bytearray(8000)
    screen = bytearray(1000)
    color = bytearray(1000)
    blinks = []
    PAL = c64gfx.PAL
    def dist(a, b):
        return c64gfx._dist(PAL[a], PAL[b])
    for cy in range(22):
        for cx in range(40):
            cell = [[px[cy * 8 + y][cx * 4 + x] for x in range(4)] for y in range(8)]
            flat = [p for row in cell for p in row]
            bl = {}
            for c, b in flat:
                if b:
                    bl[b] = bl.get(b, 0) + 1
            blink = max(bl, key=lambda k: bl[k]) if bl else None
            cnt = {}
            for c, b in flat:
                if c != 0 and not (b and b == blink):
                    cnt[c] = cnt.get(c, 0) + 1
            order = sorted(cnt, key=lambda k: -cnt[k])
            if blink:
                pick = order[:2]
                while len(pick) < 2:
                    pick.append(pick[0] if pick else 0)
                slot3 = None
            else:
                pick = order[:3]
                while len(pick) < 3:
                    pick.append(pick[0] if pick else 0)
            c01, c10 = pick[0], pick[1]
            c11 = None
            if blink:
                cls = {'l': 0, 's': 1, 't': 2}[blink[0]]
                c11 = XM_PAL[cls][blink[1] % 8]
            else:
                c11 = pick[2]
            slots = {1: c01, 2: c10, 3: c11}
            for y in range(8):
                byte = 0
                for x in range(4):
                    c, b = cell[y][x]
                    if c == 0:
                        v = 0
                    elif blink and b == blink:
                        v = 3
                    else:
                        cands = [1, 2] if blink else [1, 2, 3]
                        v = min(cands, key=lambda s: dist(c, slots[s]))
                    byte |= v << (6 - 2 * x)
                bitmap[(cy * 40 + cx) * 8 + y] = byte
            screen[cy * 40 + cx] = (c01 << 4) | c10
            color[cy * 40 + cx] = c11
            if blink:
                blinks.append((cy * 40 + cx, cls, blink[1] % 8))
    return bytes(bitmap), bytes(screen), bytes(color), 0, blinks


def d_xmas():
    bitmap, screen, color, bg, blinks = xmas_picture()
    art = bitmap + screen + color + bytes([bg])
    # snow sprites: small flakes
    fl = pad64(flake_sprite(4))
    r = random.Random(24)
    xs = [40 + i * 38 + r.randint(-8, 8) for i in range(8)]
    ys = [40 + r.randint(0, 160) for _ in range(8)]
    data = [bytes_hex(sin256(), label='sin256'), byt([x & 255 for x in xs], label='fl_xl'), byt([x >> 8 for x in xs], label='fl_xh'),
            byt(ys, label='fl_y'), byt([r.randint(90, 200) for _ in range(8)], label='fl_spd'), byt([r.randint(0, 255) for _ in range(8)], label='fl_ph'),
            byt([b[0] & 255 for b in blinks], label='xm_ol'), byt([b[0] >> 8 for b in blinks], label='xm_oh'),
            byt([b[1] * 8 for b in blinks], label='xm_cls'), byt([b[2] for b in blinks], label='xm_ph'),
            byt([c for p in XM_PAL for c in p], label='xm_pal'), byt(fl, label='sp_data', per=16)]
    title = 'MERRY CHRISTMAS'
    sub = 'FROM YOUR COMMODORE 64'
    msg = ('   m e r r y   c h r i s t m a s   a n d   a   h a p p y   n e w   y e a r   ...   a tree of lights and stars in multicolour bitmap mode: '
           'the bright dots are the pixels that take their colour from colour ram, so they blink by changing one nibble per cell   ...   '
           'eight sprites for the snow   ...   the carol is we wish you a merry christmas   ...   press space to leave      ')
    lines = ['; MERRY CHRISTMAS - C64 demo by CLAUDE+MEL, machine code', '',
             'XM_N = %d' % len(blinks), 'XM_RATE = 9', 'SCRROW = 24', 'SCRNORM = $08', 'SCRSPD = 2', 'irq_cnt = 3',
             '#include "defs.s"', '#include "core.s"',
             'irq_ln .byt 226,242,252', 'irq_hb .byt 0,0,0', 'irq_al .byt <h_split,<scr_h1,<h_bot', 'irq_ah .byt >h_split,>scr_h1,>h_bot',
             'irq_vl .byt <irq_entry,<irq_entry,<irq_entry', 'irq_vh .byt >irq_entry,>irq_entry,>irq_entry',
             '#include "scroll.s"', '#include "d_xmas.s"', '\n'.join(data),
             'art_title .byt ' + ','.join(str(c) for c in scr(title)) + ',0', 'art_sub .byt ' + ','.join(str(c) for c in scr(sub)) + ',0',
             'scr_msg .byt ' + strz(msg), 'scr_col .byt ' + ','.join(str(c) for c in [2, 1, 5, 1, 2, 1, 5, 1, 7, 1, 7, 1, 2, 1, 5, 13, 1, 13, 5, 1, 2, 7, 1, 7, 2, 1, 5, 1, 2, 1, 7, 1]),
             '#include "music.s"', '#include "ftab.s"', '#include "song.s"', 'mus_vars', 'art_data .bin 0,0,"art.bin"']
    src = '\n'.join(lines) + '\n'
    song = carols.merry_christmas()
    return Demo('xmas-tree', 'Christmas Tree',
                'A Christmas tree in multicolour bitmap mode, in the spirit of the first festive programs on the Commodore 64: strings of lights that blink in turn, twinkling stars, a bright star on top, presents, a crescent moon and eight sprites of falling snow, while We Wish You a Merry Christmas plays on the SID. It replaces the old Fire Sparks demo, a plain fire that the new fire demos had made redundant.',
                'a multicolour bitmap drawn by a script with per cell colour limits solved, blinking by rewriting colour RAM nibbles (the colour that the %11 pixels take), sprite snow with a sine sway, a text strip with a split raster, SID music (We Wish You a Merry Christmas, traditional) and a scroller',
                src, {'song.s': song.asm(), 'art.bin': art}, notes='Music: We Wish You a Merry Christmas (traditional), arranged for the three SID voices.')


BUILDERS = {
    'xmas-tree': d_xmas,
    'chip-jam': d_chip,
    'screen-melt': d_melt,
    'lava-lamp': d_lava,
    'life-bloom': d_life,
    'falling-sand': d_sand,
    'rotozoom': d_roto,
    'matrix-rain': d_matrix,
    'snowfall': d_snow,
    'bobbing-letters': d_bobble,
    'ball-collider': d_bounce,
    'vector-balls': d_vball,
    'block-clock': d_clock,
    'generative-garden': d_garden,
    'ifs-fern': d_fern,
    'chaos-triangle': d_chaos,
    'lissajous-scope': d_scope,
    'string-art': d_qix,
    'spiral-galaxy': d_galaxy,
    'warp-speed': d_warp,
}


def main():
    names = sys.argv[1:] or list(BUILDERS)
    base = os.path.join(ROOT, 'demos')
    for n in names:
        d = BUILDERS[n]()
        write_demo(d, base)
        old = os.path.join(base, n, n + '.bas')
        if os.path.exists(old):
            os.remove(old)
        print('wrote', n)


if __name__ == '__main__':
    main()

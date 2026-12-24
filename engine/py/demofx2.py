"""More demo families: fire."""
import math
import random

import demofx
from demofx import (Demo, header, scr, byt, bytes_hex, scroll_text, ROOT)
import music
import chain as chainmod
import tabgen

# a 3 x 5 font, rows top to bottom, bit 2 = left
F35 = {
    'A': '010101111101101', 'B': '110101110101110', 'C': '011100100100011', 'D': '110101101101110',
    'E': '111100110100111', 'F': '111100110100100', 'G': '011100101101011', 'H': '101101111101101',
    'I': '111010010010111', 'J': '001001001101010', 'K': '101101110101101', 'L': '100100100100111',
    'M': '101111111101101', 'N': '110101101101101', 'O': '010101101101010', 'P': '110101110100100',
    'Q': '010101101110011', 'R': '110101110101101', 'S': '011100010001110', 'T': '111010010010010',
    'U': '101101101101111', 'V': '101101101101010', 'W': '101101111111101', 'X': '101101010101101',
    'Y': '101101010010010', 'Z': '111001010100111', '0': '111101101101111', '1': '010110010010111',
    '2': '110001010100111', '3': '110001010001110', '4': '101101111001001', '5': '111100110001110',
    '6': '011100111101111', '7': '111001001010010', '8': '111101111101111', '9': '111101111001110',
    ' ': '000000000000000', '!': '010010010000010', '-': '000000111000000', '.': '000000000000010',
}


def text35(title, cols=40):
    """cell mask rows (5 rows of `cols` 0/1) for the title in the 3 x 5 font"""
    t = title.upper()[:10]
    w = len(t) * 4 - 1
    x0 = (cols - w) // 2
    rows = [[0] * cols for _ in range(5)]
    for i, ch in enumerate(t):
        g = F35.get(ch, F35[' '])
        for y in range(5):
            for x in range(3):
                if g[y * 3 + x] == '1':
                    rows[y][x0 + i * 4 + x] = 1
    return rows


def src_pattern(kind, r):
    n = 40
    if kind == 'flat':
        return [255] * n
    if kind == 'low':
        return [215] * n
    if kind == 'torches':
        k = r.choice([3, 4, 5, 6])
        v = [60] * n
        for j in range(k):
            c = int((j + 0.5) * n / k)
            for d in range(-2, 3):
                if 0 <= c + d < n:
                    v[c + d] = max(v[c + d], 255 - abs(d) * 45)
        return v
    if kind == 'wave':
        ph = r.random() * 6
        return [int(150 + 105 * math.sin(i * 0.35 + ph)) for i in range(n)]
    if kind == 'ridge':
        return [255 if (i // 3) % 2 == 0 else 90 for i in range(n)]
    if kind == 'slope':
        return [int(40 + 215 * i / (n - 1)) for i in range(n)]
    if kind == 'edges':
        return [int(255 * (abs(i - 19.5) / 19.5) ** 1.5) for i in range(n)]
    if kind == 'centre':
        return [int(255 * max(0, 1 - abs(i - 19.5) / 12.0)) for i in range(n)]
    if kind == 'sparse':
        return [255 if r.random() < 0.3 else 30 for i in range(n)]
    raise ValueError(kind)


def flut(gamma, gain, floor):
    out = []
    for h in range(256):
        v = (h / 255.0) ** gamma * 95 * gain
        out.append(128 + max(0, min(95, int(round(v)))) if h > floor else 128)
    return out


def fam_fire(spec):
    name, title = spec['name'], spec['title']
    r = random.Random(spec.get('seed', 1) * 6151 + 29)
    song = music.compose(spec.get('song', 1))
    theme = spec.get('theme', 'fire')
    bg, c1, c2, fg = tabgen.THEMES[theme]
    wind = spec.get('wind', 0)
    pin = spec.get('burn', False)
    pinh = 5 if pin else 0
    pinrow = spec.get('pinrow', 8)
    src = src_pattern(spec.get('src', 'flat'), r)
    seedmask = spec.get('fuel_noise', 63)
    noise = spec.get('noise', 11)
    nz = [r.randrange(0, noise + 1) for _ in range(256)]
    lut = flut(spec.get('gamma', 0.9), spec.get('gain', 1.0), spec.get('floor', 4))
    msg = scroll_text(r, title, spec.get('extra', ()))
    out = []
    o = out.append
    o(header(name, title))
    o('FWIND = %d' % wind)
    o('FSEED = %d' % seedmask)
    o('PINH = %d' % pinh)
    o('PINROW = %d' % pinrow)
    o('FBG = %d' % bg)
    o('FC1 = %d' % c1)
    o('FC2 = %d' % c2)
    o('FFG = %d' % fg)
    o('SCRROW = 24')
    o('SCRNORM = $18')
    o('SCRSPD = %d' % spec.get('speed', 2))
    ch = chainmod.Chain()
    ch.add(242, 'scr_h1')
    ch.add(252, 'h_bot')
    o(ch.head())
    o('#include "defs.s"')
    o('#include "core.s"')
    o(ch.tables())
    o('#include "fx_fire.s"')
    o('#include "scroll.s"')
    o('#include "ramp.s"')
    o('scr_msg .byt ' + ','.join(str(c) for c in scr(msg)) + ',0')
    o('scr_col .byt ' + ','.join(str(c) for c in spec.get('scrcol', [1, 1, 15, 12, 15, 1, 7, 1, 15, 12, 11, 12, 15, 1, 1, 15, 3, 1, 3, 15, 1, 7, 15, 12, 15, 1, 5, 13, 1, 13, 5, 1])))
    o(bytes_hex(src, 20, 'fsrc'))
    if pin:
        rows = text35(title)
        o('fpin')
        for rw in rows:
            o(' .byt ' + ','.join('230' if v else '0' for v in rw))
    o(bytes_hex(lut, 32, 'flut'))
    o(' .dsb (256-(*&255))&255,0')
    o('fnoise')
    o(byt(nz + nz, 32))
    o('#include "music.s"')
    o('#include "ftab.s"')
    o('#include "song.s"')
    o('mus_vars')
    o('fheat .dsb 1280,0')
    s = '\n'.join(out) + '\n'
    tech = 'a fire simulation on a 40 by 26 heat grid drawn with the ramp font in multicolour text mode (%s palette%s), double buffered, SID music and a smooth scroller' % (
        theme, ', burning letters' if pin else '')
    return Demo(name, title, spec['desc'], tech, s, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)

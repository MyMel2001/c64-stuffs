"""Writes the machine code demos: one folder per demo with <name>.s, song.s, data files,
README.md and build-and-run.sh, in the same form as the rest of the repository.

Each family function takes a spec dict and returns a Demo (source text and extra files).
"""
import math
import os
import random

import music
import chain as chainmod
import c64gfx
import artgen
import fonts
import tabgen

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


# ---------------------------------------------------------------- text helpers

def scr(text):
    """ASCII to screen codes (upper case set); lower case letters show as the same capitals"""
    out = []
    for ch in text:
        c = ord(ch)
        if 97 <= c <= 122:
            out.append(c - 96)
        elif 65 <= c <= 90:
            out.append(c - 64)
        elif ch == '@':
            out.append(0)
        elif ch == '[':
            out.append(27)
        elif ch == ']':
            out.append(29)
        elif 32 <= c <= 63:
            out.append(c)
        else:
            out.append(32)
    return out


def byt(values, per=16, label=None):
    lines = []
    if label:
        lines.append(label)
    for i in range(0, len(values), per):
        lines.append(' .byt ' + ','.join(str(v) for v in values[i:i + per]))
    return '\n'.join(lines) + '\n'


def bytes_hex(values, per=16, label=None):
    lines = []
    if label:
        lines.append(label)
    for i in range(0, len(values), per):
        lines.append(' .byt ' + ','.join('$%02x' % v for v in values[i:i + per]))
    return '\n'.join(lines) + '\n'


FACTS = [
    'the c64 has 64 kilobytes of ram and a sid chip with three voices',
    'the vic-ii draws sprites over the border if you ask it nicely',
    'this demo is written in pure 6502 machine code',
    'the stable raster here uses the double interrupt trick',
    'the music was composed by a program that never gets tired',
    'one frame on a pal c64 is 19656 cycles',
    'every raster line takes exactly 63 cycles',
    'the sid filter is analog and every chip sounds a little different',
    'a bad line steals 43 cycles from the cpu',
    'the 6510 runs at just under one megahertz',
    'sprites are 24 by 21 pixels and there are only eight of them',
    'a multicolour pixel is two hires pixels wide',
    'the whole screen is built from 1000 characters',
    'colour ram is 4 bits wide and lives at d800',
    'the border colour is a single register that costs nothing to change',
]
GREETS = [
    'greetings to everybody who still loves 8 bit machines',
    'hello to all the tape and disk collectors out there',
    'shouts to the keyboard warriors of the scene',
    'a big wave to all sid composers',
    'hi to everyone who typed in listings from magazines',
    'respect to the people who keep the old machines alive',
    'love to every demo coder past and present',
]
TAILS = [
    'press space to leave', 'now go and write your own', 'enjoy the show', 'turn it up',
    'this scroller wraps around so wait for it', 'more demos in the same folder', 'thanks for watching',
]


def scroll_text(r, title, extra=()):
    parts = ['   ' + title + '   ', r.choice(FACTS), r.choice(GREETS)] + list(extra) + [r.choice(FACTS), r.choice(TAILS)]
    return '   ...   '.join(parts) + '   ...      '


# ---------------------------------------------------------------- demo object

class Demo:
    def __init__(self, name, title, desc, technique, source, files, notes='', size_hint=0):
        self.name, self.title, self.desc, self.technique = name, title, desc, technique
        self.source, self.files, self.notes = source, files, notes


def readme(d):
    return '''# %(title)s

%(desc)s

- Technique: %(tech)s.
%(notes)s
Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh %(name)s` and mount `../build/%(name)s/%(name)s.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
''' % dict(title=d.title, desc=d.desc, tech=d.technique, name=d.name, notes=d.notes + ('\n' if d.notes else ''))


def run_script(name):
    return '''#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o %(n)s.prg %(n)s.s
c1541 -format "%(n)s,01" d64 work.d64 -attach work.d64 -write %(n)s.prg "%(n)s"
x64sc -autostart "work.d64:%(n)s"
''' % dict(n=name)


def write_demo(d, base):
    folder = os.path.join(base, d.name)
    os.makedirs(folder, exist_ok=True)
    open(os.path.join(folder, d.name + '.s'), 'w').write(d.source)
    for fname, data in d.files.items():
        mode = 'wb' if isinstance(data, (bytes, bytearray)) else 'w'
        with open(os.path.join(folder, fname), mode) as f:
            f.write(data)
    open(os.path.join(folder, 'README.md'), 'w').write(readme(d))
    sh = os.path.join(folder, 'build-and-run.sh')
    open(sh, 'w').write(run_script(d.name))
    os.chmod(sh, 0o755)
    return folder


def header(d_name, title, extra=''):
    return '; %s - C64 demo by CLAUDE+MEL, machine code\n%s' % (title.upper(), extra)


# ---------------------------------------------------------------- family: art

def fam_art(spec):
    """a procedural multicolour picture with optional strip, wobble and border bars"""
    name, title = spec['name'], spec['title']
    r = random.Random(spec.get('seed', 1) * 7919 + 13)
    strip = spec.get('strip', True)
    wob = spec.get('wobble', 0)           # amplitude 0-7 (0 = none)
    bars = spec.get('bars', 0)            # 0 none, 1 border, 2 background
    h = 176 if strip else 200
    img = artgen.ART[spec['art']](spec.get('art_seed', 1), 160, h) if True else None
    if len(img) < 200:
        img = img + [[(0, 0, 0)] * 160 for _ in range(200 - len(img))]
    bitmap, screen, color, bg = c64gfx.to_multicolor(img, 160, 200)
    art = bitmap + screen + color + bytes([bg])
    song = music.compose(spec.get('song', 1))
    msg = scroll_text(r, title, spec.get('extra', ()))
    kf, kl = (51, 226) if strip else (51, 250)
    if bars:
        kf = 28
    use_kernel = bool(wob or bars)
    n = kl - kf + 1
    ch = chainmod.Chain()
    out = []
    o = out.append
    o(header(name, title))
    o('#define ART_STRIP %d' % (1 if strip else 0))
    o('#define ART_WOB %d' % (1 if wob else 0))
    o('#define ART_BAR %d' % bars)
    o('SCRROW = 24')
    o('SCRNORM = $08')
    o('SCRSPD = %d' % spec.get('speed', 2))
    if bars:
        o('BARN = %d' % n)
        o('BARG = %d' % len(spec_grad(spec)))
        o('NBARS = %d' % spec.get('nbars', 4))
        o('BARBG = %d' % spec.get('barbg', 0))
    if wob:
        o('WOBN = %d' % n)
        o('WOBF = %d' % spec.get('wobf', 5))
    if use_kernel:
        o('STABX = 8')
    # the chain: kernel start (raw), text strip, top of frame
    if use_kernel:
        ch.add_stab(kf)
    if strip and not use_kernel:
        ch.add(226, 'h_split')
    if strip:
        ch.add(242, 'scr_h1')
    ch.add(252, 'h_bot')
    o(ch.head())
    o('#include "defs.s"')
    o('#include "core.s"')
    o(ch.tables())
    o('#include "fx_art.s"')
    if strip:
        o('#include "scroll.s"')
        o('art_title .byt ' + ','.join(str(c) for c in scr(title)[:38]) + ',0')
        o('art_sub .byt ' + ','.join(str(c) for c in scr(spec.get('sub', 'a c64 demo by claude and mel'))[:38]) + ',0')
        o('scr_msg .byt ' + ','.join(str(c) for c in scr(msg)) + ',0')
        o('scr_col .byt ' + ','.join(str(c) for c in spec.get('scrcol', [6, 14, 3, 1, 3, 14, 6, 11, 2, 10, 7, 1, 7, 10, 2, 11, 5, 13, 1, 13, 5, 11, 4, 10, 1, 10, 4, 11, 9, 8, 7, 8])))
    if use_kernel:
        o('#include "stable.s"')
        o('stab_dummy rts')
        o('stab_go')
        o(chainmod.pad(40))
        writes = []
        if wob:
            writes.append(('$d016', 'wob_tab'))
        if bars:
            writes.append(('$d020' if bars == 1 else '$d021', 'bar_buf'))
        tail = None
        if strip:
            tail = ([' ldx #$1b', ' ldy #$12', ' lda #0', ' sta $d021', ' lda #$08'], 12, [' stx $d011', ' sty $d018', ' sta $d016'])
        o(chainmod.line_kernel(kf, n, writes, tail=tail, label='kernel'))
        o(' rts')
        if bars:
            o('#include "bars.s"')
        if wob:
            o(bytes_hex(wob_table(wob), label='wob_sin'))
            o('wob_ph .byt 0')
            o('wob_tab .dsb %d,$10' % n)
        if bars:
            gr, goff, sinv, ph0, sp, grn = bar_tables(spec, n)
            o('bar_buf .dsb %d,0' % n)
            o(bytes_hex(sinv, label='bar_sin'))
            o(byt(gr, label='bar_grad'))
            o(byt(goff, label='bar_goff'))
            o(byt(ph0, label='bar_ph0'))
            o(byt(sp, label='bar_sp'))
            o(byt(grn, label='bar_gr'))
            o('bar_ph .dsb %d,0' % spec.get('nbars', 4))
    o('#include "music.s"')
    o('#include "ftab.s"')
    o('#include "song.s"')
    o('mus_vars')
    o('art_data .bin 0,0,"art.bin"')
    src = '\n'.join(out) + '\n'
    tech = 'a procedurally rendered multicolour bitmap (%s)%s%s, SID music and a smooth scroller' % (
        spec['art'], ', per-line sideways wobble on a stable raster' if wob else '',
        ', raster bars in the %s' % ('border' if bars == 1 else 'background') if bars else '')
    d = Demo(name, title, spec['desc'], tech, src, {'song.s': song.asm(), 'art.bin': art},
             notes='Music: %s.' % song.desc)
    return d


def spec_grad(spec):
    return GRADS[spec.get('grad', 0) % len(GRADS)][0]


GRADS = [
    ([0, 6, 14, 3, 1, 3, 14, 6, 0], 'blue'),
    ([0, 9, 8, 2, 10, 7, 1, 7, 10, 2, 8, 9, 0], 'fire'),
    ([0, 11, 5, 13, 7, 13, 5, 11, 0], 'green'),
    ([0, 6, 4, 10, 15, 1, 15, 10, 4, 6, 0], 'violet'),
    ([0, 11, 12, 15, 1, 15, 12, 11, 0], 'grey'),
    ([0, 2, 10, 7, 1, 7, 10, 2, 0], 'sunset'),
]


def wob_table(amp):
    return [0x10 + int(round((math.sin(i / 256.0 * 2 * math.pi) * 0.5 + 0.5) * amp)) for i in range(256)]


def bar_tables(spec, n):
    nb = spec.get('nbars', 4)
    r = random.Random(spec.get('seed', 1) * 31 + 7)
    glen = len(spec_grad(spec))
    grads = []
    goff = []
    off = 0
    gset = spec.get('grads') or [spec.get('grad', 0)]
    for gi in gset:
        g = GRADS[gi % len(GRADS)][0]
        goff.append(off)
        grads += g + [0] * (glen - len(g)) if len(g) < glen else g[:glen]
        off += glen
    sinv = [int(round((math.sin(i / 256.0 * 2 * math.pi) * 0.5 + 0.5) * (n - glen - 1))) for i in range(256)]
    ph0 = [int(i * 256 / nb) & 255 for i in range(nb)]
    sp = [spec.get('speed_base', 2) + (i % 3) for i in range(nb)]
    grn = [i % len(gset) for i in range(nb)]
    return grads, goff, sinv, ph0, sp, grn


# ---------------------------------------------------------------- family: table effects

FG_GROUPS = {}
import tabgen
for _n, _t in tabgen.THEMES.items():
    FG_GROUPS.setdefault(_t[3], []).append(_n)


def fam_tab(spec):
    name, title = spec['name'], spec['title']
    r = random.Random(spec.get('seed', 1) * 104729 + 5)
    eff = tabgen.EFFECTS[spec['effect']](random.Random(spec.get('eseed', 1) * 977 + 3))
    t0 = spec.get('theme') or r.choice(tabgen.THEME_NAMES)
    fg = tabgen.THEMES[t0][3]
    group = [n for n in FG_GROUPS[fg]]
    themes = [t0] + ([n for n in r.sample(group, min(len(group), spec.get('themes', 2))) if n != t0][:spec.get('themes', 2) - 1])
    song = music.compose(spec.get('song', 1))
    msg = scroll_text(r, title, spec.get('extra', ()))
    has_c = eff.get('c') is not None
    tables = ''
    tables += bytes_hex(eff['a'], 32, 'tab_a') + bytes_hex(eff['b'], 32, 'tab_b')
    if has_c:
        tables += bytes_hex(eff['c'], 32, 'tab_c')
    tables += bytes_hex(eff['l1'], 32, 'tab_l1') + bytes_hex(eff['l2'], 32, 'tab_l2')
    tables += bytes_hex([128 + v for v in eff['l3']], 32, 'tab_l3')
    ch = chainmod.Chain()
    ch.add(242, 'scr_h1')
    ch.add(252, 'h_bot')
    out = []
    o = out.append
    o(header(name, title))
    o('#define TAB_C %d' % (1 if has_c else 0))
    o('#define TAB_OP %s' % ('clc:adc l2r,y' if eff['op'] == 'add' else 'eor l2r,y'))
    o('#define TAB_PAL %d' % len(themes))
    o('TAB_FG = %d' % fg)
    o('SPA = %d' % (eff['pa'] & 255))
    o('SPB = %d' % (eff['pb'] & 255))
    o('SCRROW = 24')
    o('SCRNORM = $18')
    o('SCRSPD = %d' % spec.get('speed', 2))
    o(ch.head())
    o('#include "defs.s"')
    o('#include "core.s"')
    o(ch.tables())
    o('#include "fx_tab.s"')
    o('#include "scroll.s"')
    o('#include "ramp.s"')
    o('scr_msg .byt ' + ','.join(str(c) for c in scr(msg)) + ',0')
    o('scr_col .byt ' + ','.join(str(c) for c in spec.get('scrcol', [1, 1, 15, 12, 15, 1, 7, 1, 15, 12, 11, 12, 15, 1, 1, 15, 3, 1, 3, 15, 1, 7, 15, 12, 15, 1, 5, 13, 1, 13, 5, 1])))
    tt = []
    for n in themes:
        t = tabgen.THEMES[n]
        tt += [t[0], t[1], t[2], t[3]]
    o(byt(tt, label='tab_theme_tab'))
    o('#include "tables.s"')
    o('#include "music.s"')
    o('#include "ftab.s"')
    o('#include "song.s"')
    o('mus_vars')
    src = '\n'.join(out) + '\n'
    tech = 'table driven effect "%s" in multicolour text mode (%s), double buffered, SID music and a smooth scroller' % (spec['effect'], ' + '.join(themes))
    return Demo(name, title, spec['desc'], tech, src, {'song.s': song.asm(), 'tables.s': tables}, notes='Music: %s.' % song.desc)


# ---------------------------------------------------------------- family: bars

BAR_COLS = {
    'blue': (6, 14, 14, 3), 'fire': (9, 8, 2, 7), 'green': (11, 5, 13, 13), 'violet': (6, 4, 10, 15), 'grey': (11, 12, 12, 15),
    'cyan': (6, 14, 3, 3), 'red': (2, 2, 10, 15), 'gold': (9, 8, 7, 7), 'pink': (4, 10, 10, 15), 'lime': (5, 13, 13, 7),
    'ice': (6, 14, 3, 15), 'ember': (2, 8, 8, 7),
}
BAR_NAMES = list(BAR_COLS)


def bar_grad(name):
    a, b, c, dd = BAR_COLS[name]
    return [0, a, b, c, dd, 1, dd, c, b, a, 0]


def bar_shape(kind, n, glen):
    amp = n - glen - 1
    out = []
    for i in range(256):
        t = i / 256.0 * 2 * math.pi
        if kind == 'sine':
            v = math.sin(t) * 0.5 + 0.5
        elif kind == 'tri':
            v = 1 - abs((i / 128.0) - 1)
        elif kind == 'sine2':
            v = (math.sin(t) * 0.35 + math.sin(2 * t + 1) * 0.15) + 0.5
        elif kind == 'bounce':
            v = abs(math.sin(t * 0.5))
        else:
            v = math.sin(t) * 0.5 + 0.5
        out.append(max(0, min(amp, int(round(v * amp)))))
    return out


def fam_bars(spec):
    name, title = spec['name'], spec['title']
    r = random.Random(spec.get('seed', 1) * 2711 + 17)
    song = music.compose(spec.get('song', 1))
    two = spec.get('border_bars', False)
    nb = spec.get('nbars', 6)
    kf, kl = (64, 224) if two else (42, 230)
    n = kl - kf + 1
    glen = 11
    cols = spec.get('cols') or r.sample(BAR_NAMES, 3)
    grads = []
    goff = []
    for c in cols:
        goff.append(len(grads))
        grads += bar_grad(c)
    sinv = bar_shape(spec.get('shape', 'sine'), n, glen)
    def mk(seed_off, base):
        rr = random.Random(spec.get('seed', 1) * 131 + seed_off)
        mode = spec.get('spread', 'even')
        if mode == 'even':
            ph0 = [(i * 256 // nb) & 255 for i in range(nb)]
        elif mode == 'pairs':
            ph0 = [((i // 2) * 256 // max(1, nb // 2) + (i % 2) * 14) & 255 for i in range(nb)]
        else:
            ph0 = [rr.randrange(256) for _ in range(nb)]
        sp = [base + (i % 3 if spec.get('varspeed', True) else 0) for i in range(nb)]
        gr = [(i + seed_off) % len(cols) for i in range(nb)]
        return ph0, sp, gr
    ph0, sp, grn = mk(0, spec.get('speed_base', 2))
    ph0b, spb, grb = mk(5, spec.get('speed_base2', 3))
    big, top, bot = fonts.big_text(title.upper()[:19])
    bigw = len(top)
    col = (40 - bigw) // 2
    sub = scr(spec.get('sub', 'raster bars on a stable raster'))[:38]
    sub = [32] * ((40 - len(sub)) // 2) + sub
    msg = scroll_text(r, title, spec.get('extra', ()))
    ch = chainmod.Chain()
    ch.add_stab(kf)
    ch.add(242, 'scr_h1')
    ch.add(252, 'h_bot')
    out = []
    o = out.append
    o(header(name, title))
    o('#define BAR2 %d' % (1 if two else 0))
    o('BARN = %d' % n)
    o('BARG = %d' % glen)
    o('NBARS = %d' % nb)
    o('BARBG = %d' % spec.get('barbg', 0))
    o('BIGLEN = %d' % len(big))
    o('BIGW = %d' % bigw)
    o('TITLEROW = %d' % spec.get('row', 9))
    o('TITLECOL = %d' % col)
    o('SUBROW = %d' % (spec.get('row', 9) + 3))
    o('SCRROW = 24')
    o('SCRNORM = $08')
    o('SCRSPD = %d' % spec.get('speed', 2))
    o('STABX = 8')
    o(ch.head())
    o('#include "defs.s"')
    o('#include "core.s"')
    o(ch.tables())
    o('#include "fx_bars.s"')
    o('#include "scroll.s"')
    o('#include "stable.s"')
    o('stab_dummy rts')
    o('stab_go')
    o(chainmod.pad(40))
    writes = [('$d021', 'bar_buf'), ('$d020', 'bar2_buf' if two else 'bar_buf')]
    o(chainmod.line_kernel(kf, n, writes, label='kernel_run'))
    o(' rts')
    o('kernel jmp kernel_run')
    o('#include "bars.s"')
    if two:
        o(open(os.path.join(ROOT, 'engine', 'asm', 'bars.s')).read().replace('bar_', 'bar2_'))
    o('bar_buf .dsb %d,0' % n)
    o(bytes_hex(sinv, label='bar_sin'))
    o(byt(grads, label='bar_grad'))
    o(byt(goff, label='bar_goff'))
    o(byt(ph0, label='bar_ph0'))
    o(byt(sp, label='bar_sp'))
    o(byt(grn, label='bar_gr'))
    o('bar_ph .dsb %d,0' % nb)
    if two:
        o('bar2_buf .dsb %d,0' % n)
        o(bytes_hex(sinv[::-1] if spec.get('mirror', True) else sinv, label='bar2_sin'))
        o('bar2_grad = bar_grad')
        o('bar2_goff = bar_goff')
        o(byt(ph0b, label='bar2_ph0'))
        o(byt(spb, label='bar2_sp'))
        o(byt(grb, label='bar2_gr'))
        o('bar2_ph .dsb %d,0' % nb)
    o(byt(big[i] for i in range(len(big))) if False else bytes_hex(list(big), label='big_font'))
    o(byt(top, label='big_top'))
    o(byt(bot, label='big_bot'))
    o(byt(sub, label='bar_sub').rstrip('\n') + '\n .byt 0')
    o('scr_msg .byt ' + ','.join(str(c) for c in scr(msg)) + ',0')
    o('scr_col .byt ' + ','.join(str(c) for c in spec.get('scrcol', [1, 1, 15, 12, 15, 1, 7, 1, 15, 12, 11, 12, 15, 1, 1, 15, 3, 1, 3, 15, 1, 7, 15, 12, 15, 1, 5, 13, 1, 13, 5, 1])))
    o('#include "music.s"')
    o('#include "ftab.s"')
    o('#include "song.s"')
    o('mus_vars')
    src = '\n'.join(out) + '\n'
    tech = 'rasterbars on a stable double-interrupt raster, written cycle exact on every line including the bad lines (%d bars%s), big 2x2 title, SID music and a scroller' % (nb, ', second set in the border' if two else '')
    return Demo(name, title, spec['desc'], tech, src, {'song.s': song.asm()}, notes='Music: %s.' % song.desc)

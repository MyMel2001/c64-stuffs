"""Writes the machine code games: one folder per game with <name>.s, song.s, chars.bin, sprites.bin,
README.md and build-and-run.sh, in the same form as the demos.

A game is a Game object made by an engine module (ge_*.py): it names the engine assembly file,
the palette, the tiles and sprites, the equates, and the data the engine needs.
"""
import os
import random

import fonts
import music

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
GAMES = os.path.join(ROOT, 'games')

# (background, multicolour 1, multicolour 2, border): the playfield colours
PALETTES = {
    'night': (0, 6, 14, 6), 'forest': (0, 5, 13, 11), 'lava': (0, 2, 8, 9), 'ice': (0, 14, 3, 6), 'gold': (0, 9, 8, 9),
    'violet': (0, 4, 10, 4), 'mono': (0, 11, 12, 11), 'sea': (6, 14, 3, 14), 'dusk': (0, 2, 10, 4), 'toxic': (0, 11, 5, 5),
    'desert': (9, 8, 7, 8), 'rose': (0, 4, 10, 2), 'sky': (14, 6, 3, 6), 'coal': (11, 12, 15, 11), 'mint': (0, 3, 13, 3),
    'ember': (0, 9, 2, 2), 'plum': (6, 4, 14, 4), 'moss': (0, 11, 13, 5), 'steel': (0, 11, 3, 12), 'candy': (0, 10, 13, 10),
}
PAL_NAMES = list(PALETTES)

# sprite multicolour pairs that look right with the palettes
SPR_MC = {'night': (14, 1), 'forest': (13, 7), 'lava': (7, 1), 'ice': (3, 1), 'gold': (7, 1), 'violet': (10, 1), 'mono': (15, 1),
          'sea': (3, 1), 'dusk': (7, 10), 'toxic': (13, 7), 'desert': (7, 1), 'rose': (10, 1), 'sky': (1, 3), 'coal': (1, 7),
          'mint': (1, 13), 'ember': (7, 1), 'plum': (14, 1), 'moss': (13, 1), 'steel': (1, 3), 'candy': (1, 10)}


def scr(text):
    out = []
    for ch in text:
        c = ord(ch)
        if 97 <= c <= 122:
            out.append(c - 96)
        elif 65 <= c <= 90:
            out.append(c - 64)
        elif ch == '@':
            out.append(0)
        elif 32 <= c <= 63:
            out.append(c)
        else:
            out.append(32)
    return out


def byt(values, per=16):
    lines = []
    for i in range(0, len(values), per):
        lines.append(' .byt ' + ','.join(str(v) for v in values[i:i + per]))
    return '\n'.join(lines) + '\n'


# ---------------------------------------------------------------- characters (tiles)

class Tiles:
    """Tiles live at screen codes 64-191. Multicolour: 8 rows of 4 pixels: . = background, a = multicolour 1,
    b = multicolour 2, c = the tile colour (0-7). Hires: 8 rows of 8 characters (# = tile colour)."""

    def __init__(self):
        self.glyphs = []   # (rows, mc, colour)
        self.names = {}

    def add(self, name, rows, colour, mc=True):
        assert len(rows) == 8, name
        for r in rows:
            assert len(r) == (4 if mc else 8), (name, r)
        if name in self.names:
            raise KeyError(name)
        self.names[name] = 64 + len(self.glyphs)
        assert len(self.glyphs) < 128, 'too many tiles'
        self.glyphs.append((rows, mc, colour))
        return self.names[name]

    def code(self, name):
        return self.names[name]

    def build(self, font, title_font):
        cg = fonts.chargen()
        chars = bytearray(cg[:512])           # codes 0-63: letters, digits and signs of the ROM set
        cols = [1] * 64
        for rows, mc, colour in self.glyphs:
            g = bytearray()
            for r in rows:
                if mc:
                    v = 0
                    for ch in r:
                        v = v * 4 + {'.': 0, 'a': 1, 'b': 2, 'c': 3}[ch]
                    g.append(v)
                else:
                    g.append(sum((1 if ch == '#' else 0) << (7 - i) for i, ch in enumerate(r)))
            chars += g
            cols.append((8 if mc else 0) | (colour & 7))
        cols += [1] * (256 - len(cols))
        chars += bytes(8 * (192 - len(chars) // 8))
        chars += title_font
        chars += bytes(2048 - len(chars))
        assert len(chars) == 2048
        return bytes(chars), bytes(cols)


# ---------------------------------------------------------------- sprites

def sprite_mc(rows):
    """21 rows of 12 pixels: . transparent, a = multicolour 1, b = the sprite colour, c = multicolour 2"""
    assert len(rows) == 21, len(rows)
    out = bytearray()
    for r in rows:
        assert len(r) == 12, r
        for i in range(0, 12, 4):
            v = 0
            for ch in r[i:i + 4]:
                v = v * 4 + {'.': 0, 'a': 1, 'b': 2, 'c': 3}[ch]
            out.append(v)
    return bytes(out) + b'\0'


def sprite_hi(rows):
    assert len(rows) == 21, len(rows)
    out = bytearray()
    for r in rows:
        assert len(r) == 24, r
        for i in range(0, 24, 8):
            out.append(sum((1 if ch == '#' else 0) << (7 - j) for j, ch in enumerate(r[i:i + 8])))
    return bytes(out) + b'\0'


class Sprites:
    def __init__(self):
        self.data = []
        self.names = {}

    def add(self, name, block):
        assert len(block) == 64
        assert name not in self.names, name
        self.names[name] = 64 + len(self.data)
        self.data.append(block)
        return self.names[name]

    def ptr(self, name):
        return self.names[name]

    def blob(self):
        return b''.join(self.data)


# ---------------------------------------------------------------- the game description

class Game:
    def __init__(self, name, title, tagline, controls, engine, desc):
        self.name = name
        self.title = title
        self.tagline = tagline
        self.controls = controls            # up to three lines of text for the title screen
        self.engine = engine                # file name in engine/asm, e.g. 'ge_snake.s'
        self.desc = desc                    # one or two sentences for the README
        self.pal = 'night'
        self.border = None
        self.tiles = Tiles()
        self.sprites = Sprites()
        self.equ = {}                       # equates written at the top
        self.defines = []                   # extra #define lines
        self.data = ''                      # extra assembly written after the engine
        self.files = {}                     # extra files for the folder
        self.lives = 3
        self.song = {'seed': 1}
        self.title_row = 4
        self.how = []                       # lines for the How to play section of the README
        self.tech = ''
        self.two = False

    def source(self):
        bg, m1, m2, bord = PALETTES[self.pal]
        if self.border is not None:
            bord = self.border
        s1, s2 = SPR_MC[self.pal]
        o = []
        o.append('; %s - C64 game by CLAUDE+MEL, machine code' % self.title.upper())
        o.append('BORDERCOL = %d' % bord)
        o.append('BGCOLOR0 = %d' % bg)
        o.append('BGCOLOR1 = %d' % m1)
        o.append('BGCOLOR2 = %d' % m2)
        o.append('SPRMC1 = %d' % s1)
        o.append('SPRMC2 = %d' % s2)
        o.append('GAME_LIVES = %d' % self.lives)
        if self.two:
            o.append('#define TWO_PLAYERS 1')
        fnt, top, bot = fonts.big_text(self.title, 192)
        assert len(fnt) <= 64 * 8, 'title needs too many different letters: ' + self.title
        o.append('TTL_LEN = %d' % len(top))
        o.append('TTL_COL = %d' % ((40 - len(top)) // 2))
        o.append('TTL_ROW = %d' % self.title_row)
        for k, v in self.equ.items():
            o.append('%s = %s' % (k, v))
        for d in self.defines:
            o.append(d)
        self._chars, self._cols = self.tiles.build(None, fnt)
        o.append('SPRBYTES = %d' % max(64, len(self.sprites.blob())))
        o.append('#include "g_core.s"')
        o.append('#include "%s"' % self.engine)
        o.append(self.data)
        o.append('title_top\n' + byt(top))
        o.append('title_bot\n' + byt(bot))
        o.append('s_tag\n' + byt(scr(self.tagline[:38]) + [255]))
        ctl = (list(self.controls) + ['', '', ''])[:3]
        for i, c in enumerate(ctl):
            o.append('s_ctl%d\n' % (i + 1) + byt(scr(c[:38]) + [255]))
        o.append('tilecol\n' + byt(list(self._cols)))
        o.append('#include "music.s"')
        o.append('#include "ftab.s"')
        o.append('#include "song.s"')
        o.append('mus_vars')
        o.append('charset_data .bin 0,0,"chars.bin"')
        o.append('sprite_data .bin 0,0,"sprites.bin"')
        return '\n'.join(o) + '\n'

    def all_files(self):
        src = self.source()
        files = {self.name + '.s': src, 'chars.bin': self._chars, 'sprites.bin': self.sprites.blob() or bytes(64)}
        song = music.compose(**self.song)
        files['song.s'] = song.asm()
        self.song_desc = song.desc
        files.update(self.files)
        return files


def readme(g):
    how = ''
    if g.how:
        how = '\n'.join(g.how) + '\n\n'
    return '''# %(title)s

%(tagline)s

%(desc)s

A Commodore 64 machine code game with %(lives)d lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
%(ctl)s
```

%(how)sKeys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: %(song)s.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh %(name)s` and mount `../build/%(name)s/%(name)s.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
''' % dict(title=g.title, tagline=g.tagline, desc=g.desc, lives=g.lives, ctl='\n'.join(c.upper() for c in g.controls),
           how=how, song=g.song_desc, name=g.name)


def run_script(name):
    return '''#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v c1541 >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
xa -XCA65 -I ../../engine/asm -o %(n)s.prg %(n)s.s
c1541 -format "%(n)s,01" d64 work.d64 -attach work.d64 -write %(n)s.prg "%(n)s"
x64sc -autostart "work.d64:%(n)s"
''' % dict(n=name)


def write_game(g, base=None):
    base = base or GAMES
    folder = os.path.join(base, g.name)
    os.makedirs(folder, exist_ok=True)
    files = g.all_files()
    for fname, data in files.items():
        mode = 'wb' if isinstance(data, (bytes, bytearray)) else 'w'
        with open(os.path.join(folder, fname), mode) as f:
            f.write(data)
    open(os.path.join(folder, 'README.md'), 'w').write(readme(g))
    sh = os.path.join(folder, 'build-and-run.sh')
    open(sh, 'w').write(run_script(g.name))
    os.chmod(sh, 0o755)
    return folder

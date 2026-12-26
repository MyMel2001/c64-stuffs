"""Run while building the image, for GNOME Web: makes a web font from the terminal's
8x8 font, and toolbar icons from the desktop's font. c64desk.py knows both fonts, so
it reads web pages and buttons exactly instead of guessing."""
import gzip
import io
import os
import struct
import sys
import unicodedata

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont
from fontTools.ttLib.tables.DefaultTable import DefaultTable
from PIL import PcfFontFile

MISC = "/usr/share/fonts/X11/misc/"


def glyphs(name):
    with gzip.open(MISC + name) as f:
        return PcfFontFile.PcfFontFile(io.BytesIO(f.read())).glyph


def ascii_for(code):
    """The ASCII character to show for another one, as a C64 has nothing else."""
    char = chr(code)
    same = {"‘": "'", "’": "'", "‚": ",", "‛": "'", "“": '"', "”": '"', "„": '"', "«": '"', "»": '"',
            "‹": "<", "›": ">", "‐": "-", "‑": "-", "‒": "-", "–": "-", "—": "-", "―": "-", "−": "-",
            "•": "*", "·": ".", "●": "*", "▪": "*", "■": "*", "□": "*", "○": "o", "◦": "o", "★": "*",
            "☆": "*", "×": "x", "✕": "x", "✖": "x", "✗": "x", "✓": "v", "✔": "v", "÷": "/", "←": "<",
            "→": ">", "↑": "^", "↓": "v", "▲": "^", "△": "^", "▼": "v", "▽": "v", "▾": "v", "▸": ">",
            "►": ">", "▶": ">", "◀": "<", "◄": "<", "≡": "=", "☰": "=", "⋮": ":", "…": ".", "′": "'",
            "″": '"', "¦": "|", "©": "c", "®": "r", "€": "E", "£": "L", "¥": "Y", "§": "S", "°": "o",
            "ß": "s", "æ": "a", "Æ": "A", "œ": "o", "Œ": "O", "ø": "o", "Ø": "O", "đ": "d", "ð": "d",
            "Ð": "D", "þ": "p", "Þ": "P", "ł": "l", "Ł": "L", "ı": "i", "¿": "?", "¡": "!", "\u00ad": "-"}
    if char in same:
        return same[char]
    if unicodedata.category(char) == "Zs":
        return " "
    base = unicodedata.normalize("NFKD", char)[:1]
    return base if base and " " < base <= "~" else None


def font(path):
    """A font of pixels, without outlines. Browsers place outlines between pixels and
    smooth them, but these always land on whole ones."""
    names, rows, cmap = [".notdef"], [bytes(8)], {}
    source = glyphs("clR8x8.pcf.gz")
    for code in range(32, 127):
        _, (left, top, _, _), _, image = source[code]
        cell = [0] * 8
        for y in range(image.size[1]):
            for x in range(image.size[0]):
                if image.getpixel((x, y)):
                    cell[top + 7 + y] |= 0x80 >> (left + x)
        names.append(f"c{code}")
        rows.append(bytes(cell))
        cmap[code] = f"c{code}"
    for code in [*range(0xA0, 0x250), *range(0x1E00, 0x1F00), *range(0x2000, 0x2800), *range(0xFF01, 0xFF5F)]:
        char = ascii_for(code)
        if char:
            cmap[code] = f"c{ord(char)}"
    build = FontBuilder(1024, isTTF=True)
    build.setupGlyphOrder(names)
    build.setupCharacterMap(cmap)
    build.setupGlyf({n: TTGlyphPen(None).glyph() for n in names})
    build.setupHorizontalMetrics({n: (1024, 0) for n in names})
    build.setupHorizontalHeader(ascent=896, descent=-128)
    build.setupNameTable({"familyName": "C64 Web", "styleName": "Regular"})
    build.setupOS2(sTypoAscender=896, sTypoDescender=-128, usWinAscent=896, usWinDescent=128)
    build.setupPost(isFixedPitch=1)
    # One size, 8 pixels, with 8 bytes for each character (OpenType EBLC and EBDT)
    last = len(names) - 1
    line = struct.pack(">bbBbbbbbbbbb", 7, -1, 8, 1, 0, 0, 0, 0, 7, -1, 0, 0)
    index = struct.pack(">HHI", 0, last, 8) + struct.pack(">HHII", 2, 5, 4, 8) + struct.pack(
        ">BBbbBbbB", 8, 8, 0, 7, 8, -4, 0, 8)
    tables = {"EBLC": struct.pack(">II", 0x20000, 1) + struct.pack(">IIII", 56, len(index), 1, 0) + line + line
              + struct.pack(">HHBBBb", 0, last, 8, 8, 1, 1) + index,
              "EBDT": struct.pack(">I", 0x20000) + b"".join(rows)}
    for tag, data in tables.items():
        build.font[tag] = DefaultTable(tag)
        build.font[tag].data = data
    build.save(path)
    # Reopen it to drop the empty outlines, or it would count as an outline font
    with TTFont(path) as made:
        for tag in ("glyf", "loca"):
            del made[tag]
        made.save(path)


ICONS = {
    "go-previous": "<", "go-next": ">", "go-up": "^", "go-down": "v", "go-home": "Hm", "user-home": "Hm", "go-jump": ">", "pan-down": "v",
    "pan-up": "^", "pan-end": ">", "pan-start": "<", "open-menu": "=", "view-more": "=", "view-more-horizontal": "=",
    "view-refresh": "Re", "process-stop": "x", "window-close": "x", "edit-clear": "x", "edit-delete": "x",
    "user-trash": "x", "list-add": "+", "tab-new": "+", "list-remove": "-", "edit-find": "?", "system-search": "?",
    "edit-copy": "Cp", "view-grid": "Tb", "ephy-non-starred": "+", "ephy-starred": "*", "user-bookmarks": "Bm", "library": "Bm", "ephy-library": "Bm",
    "ephy-bookmark-tag": "#", "ephy-reader-mode": "Rd", "view-reader": "Rd", "ephy-download": "DL",
    "ephy-download-done": "DL", "folder": "/", "folder-open": "/", "channel-secure": "", "channel-insecure": "!",
    "dialog-warning": "!", "network-error": "!", "computer-fail": "!", "object-select": "*",
    "ephy-webpage": "", "adw-tab-icon-missing": "", "ephy-audio-playing": "", "ephy-audio-muted": "",
    "zoom-in": "+", "zoom-out": "-", "zoom-original": "=", "view-fullscreen": "Fu", "view-restore": "Fu",
    "printer": "Pr", "document-print": "Pr", "document-save": "Sv", "window-new": "Nw", "window": "",
    "view-sidebar-end": "", "system-run": "", "changes-prevent": "", "dialog-password": "Pw",
    "view-reveal": "Sh", "view-conceal": "Hd", "ephy-open-link": ">", "ephy-shield-safe": "",
    "adw-tab-counter": "", "image-missing": "",
}


def icons(folder):
    os.makedirs(folder + "/16x16/actions")
    with open(folder + "/index.theme", "w") as out:
        out.write("[Icon Theme]\nName=C64\nComment=Letters as icons\nInherits=hicolor\nDirectories=16x16/actions\n\n"
                  "[16x16/actions]\nSize=16\nType=Fixed\nContext=Actions\n")
    source = glyphs("ter-u16b_iso-8859-1.pcf.gz")
    for name, text in ICONS.items():
        shape = ""
        for i, char in enumerate(text):
            _, (x0, y0, _, _), _, image = source[ord(char)]
            left = 8 * i + (4 if len(text) == 1 else 0) + x0
            for y in range(image.size[1]):
                for x in range(image.size[0]):
                    if image.getpixel((x, y)):
                        shape += f"M{left + x} {12 + y0 + y}h1v1h-1z"
        for kind in ("", "-symbolic"):         # the file manager uses the plain ones
            out = open(f"{folder}/16x16/actions/{name}{kind}.svg", "w")
            out.write('<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16">'
                      f'<path fill="#000" shape-rendering="crispEdges" d="{shape or "M0 0"}"/></svg>\n')
            out.close()


os.makedirs(sys.argv[1], exist_ok=True)
font(sys.argv[1] + "/c64web.otb")
icons(sys.argv[2])

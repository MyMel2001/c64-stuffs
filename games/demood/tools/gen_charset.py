"""The DEMOOD character set: wall slices for the 3D view plus a few HUD graphics.

Screen codes 0..63 are left empty here: the game copies the C64's own ROM font
(letters, digits, punctuation) into them at start up.

View characters are multicolor: pixel pair 00 = ceiling ($d021), 01 = floor
($d022), 10 = dark wall ($d023), 11 = wall colour (colour RAM).
"""

CH_CEIL = 64
CH_FLOOR = 65
CH_BLOCK0 = 66
NLEVELS = 6        # shade levels (0 near .. 5 far)
NSTYLES = 2
BLK = 15           # chars per (style, level): full + 7 top edges + 7 bottom edges
CH_FULL = 246      # hires block graphics for the title and the HUD
CH_UPPER = 247
CH_LOWER = 248
CH_LINE_B = 249
CH_LINE_T = 250
CH_LEFT = 251
CH_RIGHT = 252
CH_DITHER = 253
CH_DOT = 254
CH_ARROW = 255

BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
NDARK = [0, 3, 6, 9, 12, 16]


def block_base(style, level):
    return CH_BLOCK0 + (style * NLEVELS + level) * BLK


def wall_pixel(style, level, x, y):
    """3 = bright (colour RAM), 2 = dark ($d023)."""
    dark = BAYER[y & 3][x] < NDARK[level]
    if style == 1 and level <= 3 and (y & 3) == 3:
        dark = True
    return 2 if dark else 3


def pack(pix):
    return (pix[0] << 6) | (pix[1] << 4) | (pix[2] << 2) | pix[3]


def build_charset():
    cs = bytearray(2048)
    # ceiling and floor
    for y in range(8):
        cs[CH_CEIL * 8 + y] = 0x00
        cs[CH_FLOOR * 8 + y] = 0x55
    for style in range(NSTYLES):
        for level in range(NLEVELS):
            base = block_base(style, level)
            for y in range(8):
                cs[base * 8 + y] = pack([wall_pixel(style, level, x, y) for x in range(4)])
            for k in range(1, 8):
                for y in range(8):
                    top = [0 if y < k else wall_pixel(style, level, x, y) for x in range(4)]
                    cs[(base + k) * 8 + y] = pack(top)
                    bot = [1 if y >= 8 - k else wall_pixel(style, level, x, y) for x in range(4)]
                    cs[(base + 7 + k) * 8 + y] = pack(bot)
    # hires graphics
    def put(ch, rows):
        for y in range(8):
            cs[ch * 8 + y] = rows[y]
    put(CH_FULL, [0xFF] * 8)
    put(CH_UPPER, [0xFF] * 4 + [0] * 4)
    put(CH_LOWER, [0] * 4 + [0xFF] * 4)
    put(CH_LINE_B, [0, 0, 0, 0, 0, 0, 0xFF, 0xFF])
    put(CH_LINE_T, [0xFF, 0xFF, 0, 0, 0, 0, 0, 0])
    put(CH_LEFT, [0xC0] * 8)
    put(CH_RIGHT, [0x03] * 8)
    put(CH_DITHER, [0xAA, 0x55] * 4)
    put(CH_DOT, [0, 0, 0, 0x18, 0x18, 0, 0, 0])
    put(CH_ARROW, [0x10, 0x18, 0x1C, 0x1E, 0x1C, 0x18, 0x10, 0])
    return cs


def preview(path, bright=1, dark=11, ceil=0, floor=12):
    from pngw import write_indexed
    cs = build_charset()
    pal = [ceil, floor, dark, bright]
    cols = 15
    rows = (NSTYLES * NLEVELS) + 1
    grid = []
    for r in range(rows):
        for y in range(8):
            line = []
            for c in range(cols):
                if r == 0:
                    ch = CH_CEIL if c == 0 else (CH_FLOOR if c == 1 else 0)
                else:
                    style, level = divmod(r - 1, NLEVELS)
                    ch = block_base(style, level) + c
                b = cs[ch * 8 + y]
                for x in range(4):
                    v = pal[(b >> (6 - 2 * x)) & 3]
                    line += [v, v]
                line += [0]
            grid.append(line)
        grid.append([0] * len(grid[-1]))
    write_indexed(path, grid, scale=3)


if __name__ == "__main__":
    import sys
    preview(sys.argv[1] if len(sys.argv) > 1 else "charset.png")

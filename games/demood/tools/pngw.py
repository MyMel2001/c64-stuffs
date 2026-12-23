"""Tiny pure-Python PNG writer and the C64 palette, for previews and tests."""
import struct
import zlib

# Colodore-ish C64 palette (index -> RGB)
PALETTE = [
    (0x00, 0x00, 0x00), (0xFF, 0xFF, 0xFF), (0x81, 0x33, 0x38), (0x75, 0xCE, 0xC8),
    (0x8E, 0x3C, 0x97), (0x56, 0xAC, 0x4D), (0x2E, 0x2C, 0x9B), (0xED, 0xF1, 0x71),
    (0x8E, 0x50, 0x29), (0x55, 0x38, 0x00), (0xC4, 0x6C, 0x71), (0x4A, 0x4A, 0x4A),
    (0x7B, 0x7B, 0x7B), (0xA9, 0xFF, 0x9F), (0x70, 0x6D, 0xEB), (0xB2, 0xB2, 0xB2),
]


def write_png(path, width, height, rows):
    """rows: list of height lists of (r,g,b) tuples."""
    raw = bytearray()
    for row in rows:
        raw.append(0)
        for (r, g, b) in row:
            raw += bytes((r, g, b))

    def chunk(tag, data):
        c = struct.pack(">I", len(data)) + tag + data
        return c + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(bytes(raw), 9))
    png += chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)


def write_indexed(path, grid, scale=1, palette=PALETTE):
    """grid: list of rows of palette indices."""
    rows = []
    for row in grid:
        out = []
        for v in row:
            out.extend([palette[v]] * scale)
        for _ in range(scale):
            rows.append(list(out))
    write_png(path, len(grid[0]) * scale, len(grid) * scale, rows)


def read_png(path):
    """Decode an 8-bit PNG (types 0, 2, 3, 4, 6; no interlace). Returns (w, h, rows of (r,g,b))."""
    data = open(path, "rb").read()
    pos = 8
    idat = b""
    pal = None
    while pos < len(data):
        ln = struct.unpack(">I", data[pos:pos + 4])[0]
        tag = data[pos + 4:pos + 8]
        body = data[pos + 8:pos + 8 + ln]
        pos += 12 + ln
        if tag == b"IHDR":
            w, h, depth, ctype = struct.unpack(">IIBB", body[:10])
        elif tag == b"PLTE":
            pal = [tuple(body[i:i + 3]) for i in range(0, len(body), 3)]
        elif tag == b"IDAT":
            idat += body
    raw = zlib.decompress(idat)
    bpp = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[ctype]
    stride = w * bpp
    rows = []
    prev = bytearray(stride)
    i = 0
    for _ in range(h):
        f = raw[i]
        line = bytearray(raw[i + 1:i + 1 + stride])
        i += 1 + stride
        for x in range(stride):
            a = line[x - bpp] if x >= bpp else 0
            b = prev[x]
            c = prev[x - bpp] if x >= bpp else 0
            if f == 1:
                line[x] = (line[x] + a) & 255
            elif f == 2:
                line[x] = (line[x] + b) & 255
            elif f == 3:
                line[x] = (line[x] + ((a + b) >> 1)) & 255
            elif f == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pr = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                line[x] = (line[x] + pr) & 255
        prev = line
        if ctype == 3:
            rows.append([pal[line[x]] for x in range(w)])
        elif ctype == 0:
            rows.append([(line[x],) * 3 for x in range(w)])
        else:
            rows.append([tuple(line[x * bpp:x * bpp + 3]) for x in range(w)])
    return w, h, rows


def crop_scale(src, dst, x0, y0, x1, y1, scale=3):
    w, h, rows = read_png(src)
    out = []
    for y in range(y0, y1):
        line = []
        for x in range(x0, x1):
            line.extend([rows[y][x]] * scale)
        for _ in range(scale):
            out.append(list(line))
    write_png(dst, (x1 - x0) * scale, (y1 - y0) * scale, out)

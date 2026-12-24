"""Tiny PNG reader (no libraries): returns (width, height, rows of (r,g,b) tuples)."""
import struct, zlib


def read_png(path):
    d = open(path, 'rb').read()
    assert d[:8] == b'\x89PNG\r\n\x1a\n'
    pos, idat, plte = 8, b'', None
    while pos < len(d):
        n, t = struct.unpack('>I4s', d[pos:pos + 8])
        c = d[pos + 8:pos + 8 + n]
        pos += 12 + n
        if t == b'IHDR':
            w, h, depth, ctype = struct.unpack('>IIBB', c[:10])
        elif t == b'PLTE':
            plte = [tuple(c[i:i + 3]) for i in range(0, len(c), 3)]
        elif t == b'IDAT':
            idat += c
    raw = zlib.decompress(idat)
    bpp = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[ctype] * (depth // 8 if depth >= 8 else 1)
    stride = (w * {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[ctype] * depth + 7) // 8
    rows, prev, p = [], bytearray(stride), 0
    for _ in range(h):
        f = raw[p]
        line = bytearray(raw[p + 1:p + 1 + stride])
        p += 1 + stride
        for i in range(stride):
            a = line[i - bpp] if i >= bpp else 0
            b = prev[i]
            c2 = prev[i - bpp] if i >= bpp else 0
            if f == 1: line[i] = (line[i] + a) & 255
            elif f == 2: line[i] = (line[i] + b) & 255
            elif f == 3: line[i] = (line[i] + ((a + b) >> 1)) & 255
            elif f == 4:
                pa, pb, pc = abs(b - c2), abs(a - c2), abs(a + b - 2 * c2)
                pr = a if pa <= pb and pa <= pc else (b if pb <= pc else c2)
                line[i] = (line[i] + pr) & 255
        rows.append(line)
        prev = line
    out = []
    for line in rows:
        if ctype == 3:
            if depth == 8:
                out.append([plte[x] for x in line])
            else:
                per = 8 // depth
                out.append([plte[(line[i // per] >> (8 - depth * (i % per + 1))) & ((1 << depth) - 1)] for i in range(w)])
        elif ctype == 2:
            out.append([tuple(line[i * 3:i * 3 + 3]) for i in range(w)])
        elif ctype == 6:
            out.append([tuple(line[i * 4:i * 4 + 3]) for i in range(w)])
        else:
            out.append([(x, x, x) for x in line])
    return w, h, out

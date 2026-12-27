#!/usr/bin/env python3
"""Drive a VNC desktop from a Commodore 64 terminal.

ncat runs this once per caller, with the connection on stdin and stdout. It logs
in to the VNC server, turns the picture into 40x25 PETSCII, reads the text on it
with OCR so it can be drawn as real characters, and turns C64 keys into mouse
and keyboard events.

No telnet negotiation is ever sent: UltimateTerm (the C64 Ultimate's terminal)
stays in plain PETSCII mode as long as the first byte it receives is not IAC.
"""
import hmac
import io
import os
import select
import socket
import struct
import subprocess
import sys
import threading
import time

COLS, ROWS = 39, 24          # picture area. Column 40 is never written: the C64
STATUS_ROW = 24              # would wrap and link lines. Row 25 is the status bar.

# ------------------------------------------------------------------ PETSCII
CLR, HOME, CR = 0x93, 0x13, 0x0D
DOWN, UP, RIGHT, LEFT = 0x11, 0x91, 0x1D, 0x9D
RVS_ON, RVS_OFF = 0x12, 0x92
COLOUR_CODES = [0x90, 0x05, 0x1C, 0x9F, 0x9C, 0x1E, 0x1F, 0x9E,
                0x81, 0x95, 0x96, 0x97, 0x98, 0x99, 0x9A, 0x9B]
BLACK, WHITE, RED, CYAN, PURPLE, GREEN, BLUE, YELLOW = range(8)
ORANGE, BROWN, LRED, DGREY, GREY, LGREEN, LBLUE, LGREY = range(8, 16)
PALETTE = [(0, 0, 0), (255, 255, 255), (136, 57, 50), (103, 182, 189),
           (139, 63, 150), (85, 160, 73), (64, 49, 141), (191, 206, 114),
           (139, 84, 41), (87, 66, 0), (184, 105, 98), (80, 80, 80),
           (120, 120, 120), (148, 224, 137), (120, 105, 196), (159, 159, 159)]
SPACE = (0x20, 0, WHITE)     # a cell is (PETSCII code, reversed, colour)


def petscii(text):
    """ASCII -> PETSCII codes for the lower/upper character set."""
    special = {"_": 0xA4, "|": 0xDD, "~": 0x2D, "{": 0x28, "}": 0x29,
               "`": 0x27, "\\": 0x5C, "\u2190": 0x5F}
    subst = {"\u2018": "'", "\u2019": "'", "\u201c": '"', "\u201d": '"',
             "\u2014": "-", "\u2013": "-", "\u00a9": "c", "\u2022": "*"}
    out = []
    for ch in text:
        ch = subst.get(ch, ch)
        b = ord(ch)
        if ch in special:
            out.append(special[ch])
        elif "a" <= ch <= "z":
            out.append(b - 32)
        elif "A" <= ch <= "Z":
            out.append(b + 128)
        elif 32 <= b < 96:
            out.append(b)
        else:
            out.append(0x3F)
    return out


class Screen:
    """The C64's screen: what it shows now, what it should show, and the bytes
    that turn one into the other."""

    def __init__(self, rate):
        self.rate = rate                       # bytes per second
        self.tokens, self.stamp = 0.0, time.monotonic()
        self.want = [[SPACE] * COLS for _ in range(ROWS + 1)]
        self.reset()

    def reset(self):
        """Forget what the terminal shows, and clear it on the next flush."""
        self.have = [[SPACE] * COLS for _ in range(ROWS + 1)]
        self.pos, self.rev, self.colour = (0, 0), 0, None
        self.prefix = [0x0E, 0x08, CLR]        # lower case set, locked; clear

    def text(self, row, col, text, colour=WHITE, rev=0):
        for i, code in enumerate(petscii(text)):
            if 0 <= col + i < COLS:
                self.want[row][col + i] = (code, rev, colour)

    def blank(self):
        self.want = [[SPACE] * COLS for _ in range(ROWS + 1)]

    def _move(self, r, c):
        r0, c0 = self.pos
        if (r, c) == (r0, c0):
            return []
        dr, dc = r - r0, c - c0
        ways = [[DOWN if dr > 0 else UP] * abs(dr) + [RIGHT if dc > 0 else LEFT] * abs(dc),
                [HOME] + [DOWN] * r + [RIGHT] * c]
        if dr > 0:                             # a CR also ends reverse video
            ways.append([CR] + [DOWN] * (dr - 1) + [RIGHT] * c)
        best = min(ways, key=len)
        if best[0] == CR:
            self.rev = 0
        self.pos = (r, c)
        return best

    def _cell(self, r, c, cell):
        code, rev, colour = cell
        out = self._move(r, c)
        if code != 0x20 or rev:                # an empty space has no colour
            if colour != self.colour:
                out.append(COLOUR_CODES[colour])
                self.colour = colour
        if rev != self.rev:
            out.append(RVS_ON if rev else RVS_OFF)
            self.rev = rev
        out.append(code)
        self.have[r][c] = cell
        self.pos = (r, c + 1)
        return out

    def pending(self):
        return bool(self.prefix) or self.want != self.have

    def flush(self, park):
        """Send as many changes as the rate allows, nearest the pointer first,
        so moving it stays quick while a large redraw is still under way."""
        now = time.monotonic()
        self.tokens = min(self.rate * 0.25, self.tokens + (now - self.stamp) * self.rate)
        self.stamp = now
        if self.tokens < 40:
            return
        out, self.prefix = self.prefix, []
        rows = sorted(range(ROWS + 1), key=lambda r: (abs(r - park[0]) > 1 and r != STATUS_ROW, r))
        for r in rows:
            if self.want[r] == self.have[r]:
                continue
            for c in range(COLS):
                if self.want[r][c] != self.have[r][c]:
                    out += self._cell(r, c, self.want[r][c])
            if len(out) >= self.tokens:
                break
        if out:
            out += self._move(*park)           # the blinking cursor marks the pointer
            self.tokens -= len(out)
            write_all(bytes(out))


def write_all(data):
    while data:
        data = data[os.write(1, data):]


# ------------------------------------------------------------------ keyboard in
class Hangup(Exception):
    pass


class Keys:
    """Bytes from the caller, with any telnet commands removed."""

    def __init__(self):
        self.state = 0

    def read(self, timeout):
        if not select.select([0], [], [], max(0, timeout))[0]:
            return b""
        data = os.read(0, 256)
        if not data:
            raise Hangup
        out = bytearray()
        for b in data:
            if self.state == 0:
                if b == 255:
                    self.state = 1
                else:
                    out.append(b)
            elif self.state == 1:              # IAC x
                self.state = 2 if 251 <= b <= 254 else 3 if b == 250 else 0
            elif self.state == 2:              # IAC WILL x
                self.state = 0
            elif self.state == 3:              # IAC SB ... IAC SE
                self.state = 4 if b == 255 else 3
            else:
                self.state = 0 if b == 240 else 3
        return bytes(out)


def letter(b):
    """The letter a PETSCII key code stands for, or ''. Capitals mean shifted."""
    if 0x41 <= b <= 0x5A:
        return chr(b + 32)
    if 0xC1 <= b <= 0xDA:
        return chr(b - 128)
    if 0x61 <= b <= 0x7A:                      # the same keys, older code range
        return chr(b - 32)
    return ""


# X11 key symbols
K_BACKSPACE, K_TAB, K_RETURN, K_ESCAPE, K_DELETE = 0xFF08, 0xFF09, 0xFF0D, 0xFF1B, 0xFFFF
K_HOME, K_LEFT, K_UP, K_RIGHT, K_DOWN, K_END = 0xFF50, 0xFF51, 0xFF52, 0xFF53, 0xFF54, 0xFF57
K_CTRL, K_SHIFT, K_SUPER, K_F1 = 0xFFE3, 0xFFE1, 0xFFEB, 0xFFBE

# C= and a letter sends a graphics character. Here that means CTRL and the letter,
# because the C64's own CTRL-H, M, Q, S and T are the same codes as other keys.
CBM_LETTERS = {0xB0: "a", 0xBF: "b", 0xBC: "c", 0xAC: "d", 0xB1: "e", 0xBB: "f",
               0xA5: "g", 0xB4: "h", 0xA2: "i", 0xB5: "j", 0xA1: "k", 0xB6: "l",
               0xA7: "m", 0xAA: "n", 0xB9: "o", 0xAF: "p", 0xAB: "q", 0xB2: "r",
               0xAE: "s", 0xA3: "t", 0xB8: "u", 0xBE: "v", 0xB3: "w", 0xBD: "x",
               0xB7: "y", 0xAD: "z"}
TYPE_KEYS = {
    CR: [K_RETURN], 0x8D: [K_SHIFT, K_RETURN], 0x14: [K_BACKSPACE], 0x94: [K_DELETE],
    UP: [K_UP], DOWN: [K_DOWN], LEFT: [K_LEFT], RIGHT: [K_RIGHT],
    HOME: [K_HOME], CLR: [K_END], 0xA0: [0x20], 0x03: [K_CTRL, ord("c")],
    0x89: [K_ESCAPE], 0x8A: [K_TAB],                    # F2, F4
    0x09: [K_TAB], 0xA6: [K_TAB],                       # CTRL-I, C= +
    0xA9: [K_SHIFT, K_TAB],                             # shift-pound: Tab backwards
    0x5C: [ord("\\")], 0x5E: [ord("^")],                # pound, up arrow
    0xDB: [ord("{")], 0xDD: [ord("|")], 0xDC: [ord("}")],   # shift +, shift -, C= -
    0xA4: [ord("_")], 0xBA: [ord("`")], 0xDE: [ord("~")],   # C= @, shift @, pi
}
TYPE_KEYS.update({code: [K_CTRL, ord(ch)] for code, ch in CBM_LETTERS.items()})
for _i, _code in enumerate([0x81, 0x95, 0x96, 0x97, 0x98, 0x99, 0x9A, 0x9B]):
    TYPE_KEYS[_code] = [K_F1 + _i]                      # C= 1 to C= 8: F1 to F8


def type_key(b):
    """X11 key symbols to press together for a PETSCII key, or None."""
    if b in TYPE_KEYS:
        return TYPE_KEYS[b]
    if letter(b):
        return [ord(letter(b))]
    if 0x20 <= b <= 0x5D:
        return [b]
    if 1 <= b <= 26:
        return [K_CTRL, b + 96]
    return None


# ------------------------------------------------------------------ VNC client
class Vnc:
    """A small RFB 3.8 client. A thread keeps self.fb up to date."""

    def __init__(self, host, port, password):
        import numpy
        self.np = numpy
        self.sock = socket.create_connection((host, port), timeout=10)
        self.sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
        self.stream = self.sock.makefile("rb")
        self.send_lock = threading.Lock()
        self._handshake(password)
        self.sock.settimeout(None)
        self.lock = threading.Lock()           # guards fb, serial and damage
        self.fb = numpy.zeros((self.h, self.w, 3), numpy.uint8)
        self.serial = 0
        self.damage = []
        self.dead = False
        self.ready = threading.Event()
        # 32-bit little endian, blue in the lowest byte
        self._send(struct.pack(">B3xBBBBHHHBBB3x", 0, 32, 24, 0, 1, 255, 255, 255, 16, 8, 0))
        # CopyRect, Raw, DesktopSize; Cursor keeps the arrow out of the picture
        self._send(struct.pack(">BxH4i", 2, 4, 1, 0, -223, -239))
        # Once a caller moves the pointer, the server stops drawing the arrow for it
        self.pointer(0, 0, 0)
        self.pointer(self.w // 2, self.h // 2, 0)
        self._request(0)
        threading.Thread(target=self._reader, daemon=True).start()

    def _read(self, n):
        data = self.stream.read(n)
        if data is None or len(data) < n:
            raise ConnectionError("VNC server closed the connection")
        return data

    def _send(self, data):
        with self.send_lock:
            self.sock.sendall(data)

    def _handshake(self, password):
        self._read(12)
        self._send(b"RFB 003.008\n")
        count = self._read(1)[0]
        if not count:
            raise ConnectionError(self._reason())
        kinds = self._read(count)
        if 2 in kinds:
            from Cryptodome.Cipher import DES
            self._send(b"\x02")
            # VNC uses each password byte with its bits in reverse order
            key = bytes(int(f"{b:08b}"[::-1], 2)
                        for b in password.encode("latin-1")[:8].ljust(8, b"\0"))
            self._send(DES.new(key, DES.MODE_ECB).encrypt(self._read(16)))
        elif 1 in kinds:
            self._send(b"\x01")
        else:
            raise ConnectionError("no supported VNC security type")
        if struct.unpack(">I", self._read(4))[0]:
            raise ConnectionError(self._reason())
        self._send(b"\x01")                    # share the desktop
        self.w, self.h = struct.unpack(">HH", self._read(4))
        self._read(16)
        self._read(struct.unpack(">I", self._read(4))[0])

    def _reason(self):
        return self._read(struct.unpack(">I", self._read(4))[0]).decode("latin-1")

    def _request(self, incremental):
        self._send(struct.pack(">BBHHHH", 3, incremental, 0, 0, self.w, self.h))

    def _reader(self):
        try:
            while True:
                kind = self._read(1)[0]
                if kind == 0:
                    self._update()
                elif kind == 1:                # colour map: not used
                    _, _, n = struct.unpack(">BHH", self._read(5))
                    self._read(6 * n)
                elif kind == 3:                # clipboard
                    self._read(struct.unpack(">3xI", self._read(7))[0])
                elif kind != 2:                # 2 is the bell
                    raise ConnectionError("unknown VNC message")
        except (OSError, ValueError, struct.error):
            self.dead = True
            self.ready.set()

    def _update(self):
        np = self.np
        resized = False
        for _ in range(struct.unpack(">xH", self._read(3))[0]):
            x, y, w, h, enc = struct.unpack(">HHHHi", self._read(12))
            if enc == 0:
                raw = np.frombuffer(self._read(w * h * 4), np.uint8).reshape(h, w, 4)
                with self.lock:
                    self.fb[y:y + h, x:x + w] = raw[:, :, 2::-1]
            elif enc == 1:
                sx, sy = struct.unpack(">HH", self._read(4))
                with self.lock:
                    self.fb[y:y + h, x:x + w] = self.fb[sy:sy + h, sx:sx + w].copy()
            elif enc == -223:
                with self.lock:
                    self.w, self.h = w, h
                    self.fb = np.zeros((h, w, 3), np.uint8)
                resized = True
                continue
            elif enc == -239:
                self._read(w * h * 4 + (w + 7) // 8 * h)
                continue
            else:
                raise ConnectionError("unknown VNC encoding")
            with self.lock:
                self.serial += 1
                self.damage = self.damage[-50:] + [(x, y, w, h)]
        self.ready.set()
        self._request(0 if resized else 1)

    def snapshot(self):
        with self.lock:
            damage, self.damage = self.damage, []
            return self.fb.copy(), self.serial, damage

    def pointer(self, x, y, buttons):
        self._send(struct.pack(">BBHH", 5, buttons, x, y))

    def keys(self, syms):
        for down, order in ((1, syms), (0, syms[::-1])):
            for sym in order:
                self._send(struct.pack(">BBxxI", 4, down, sym))


# ------------------------------------------------------------------ picture
class Picture:
    """Finds the PETSCII graphics character and colour closest to each 8x8 block."""

    def __init__(self, np):
        self.np = np
        y, x = np.mgrid[0:8, 0:8]
        t, b, l, r = y < 4, y >= 4, x < 4, x >= 4
        hor, ver = (y == 3) | (y == 4), (x == 3) | (x == 4)
        shapes = {
            0xA1: l, 0xA2: b, 0xBE: t & l, 0xBC: t & r, 0xBB: b & l, 0xAC: b & r,
            0xBF: (t & l) | (b & r),
            0xA3: y < 1, 0xB7: y < 2, 0xB8: y < 3, 0xA4: y > 6, 0xAF: y > 5, 0xB9: y > 4,
            0xB4: x < 2, 0xB5: x < 3, 0xAA: x > 5, 0xB6: x > 4,
            0xC0: hor, 0xDD: ver, 0xDB: hor | ver,
            0xAB: ver | (hor & (x > 2)), 0xB3: ver | (hor & (x < 5)),
            0xB1: hor | (ver & (y < 5)), 0xB2: hor | (ver & (y > 2)),
            0xAD: (ver & (y < 5)) | (hor & (x > 2)), 0xBD: (ver & (y < 5)) | (hor & (x < 5)),
            0xB0: (ver & (y > 2)) | (hor & (x > 2)), 0xAE: (ver & (y > 2)) | (hor & (x < 5)),
        }
        self.codes = [(0x20, 0), (0x20, 1)]
        masks = [np.zeros((8, 8)), np.ones((8, 8))]
        for code, shape in shapes.items():
            self.codes += [(code, 0), (code, 1)]
            masks += [shape * 1.0, 1.0 - shape]
        self.masks = np.array(masks, np.float32).reshape(-1, 64)
        self.cover = (self.masks ** 2).sum(1)
        self.weight = np.sqrt(np.array([0.30, 0.55, 0.15], np.float32))
        self.colours = np.array(PALETTE, np.float32)[1:] * self.weight
        self.power = (self.colours ** 2).sum(1)

        # Photos get solid shapes and checkers instead of thin lines. From some
        # distance, a checker is an even shade at about this part of the brightness.
        half = 0.73
        solid = [i for i, (code, _) in enumerate(self.codes)
                 if code in (0x20, 0xA1, 0xA2, 0xBE, 0xBC, 0xBB, 0xAC, 0xBF, 0xB8, 0xB9, 0xB5, 0xB6)]
        self.photo_codes = [self.codes[i] for i in solid] + [
            (0xA6, 0), (0xA8, 0), (0xA8, 1), (0xDC, 0), (0xDC, 1)]
        shades = [np.full((8, 8), half), b * half, t + b * half, l * half, r + l * half]
        self.photo_masks = np.concatenate([self.masks[solid], np.array(shades, np.float32).reshape(-1, 64)])
        # A checker is coarse, and restless in bright colours: it has to be worth it
        self.photo_cover = (self.photo_masks ** 2 + 0.25 * (self.photo_masks % 1 > 0)).sum(1)
        # Brightness, and two axes of colour
        self.see = np.array([[0.30, 0.55, 0.15], [0.50, -0.40, -0.10], [-0.14, -0.27, 0.41]], np.float32)

    def photos(self, image):
        """Which cells are part of a photo: (ROWS, COLS) booleans. Those have many
        different colours, and everything else on a desktop only a few."""
        np = self.np
        rgb = image.astype(np.uint32)
        rgb = (rgb[:, :, 0] << 16 | rgb[:, :, 1] << 8 | rgb[:, :, 2]).reshape(ROWS, 8, COLS, 8)
        rgb = np.sort(rgb.transpose(0, 2, 1, 3).reshape(ROWS, COLS, 64), axis=2)
        many = np.pad((rgb[:, :, 1:] != rgb[:, :, :-1]).sum(2) > 10, 1)

        def around(cells):                     # how many of the 9 cells around each
            return sum(np.roll(cells, (y, x), (0, 1)).astype(int) for y in (-1, 0, 1) for x in (-1, 0, 1))

        # At least 3x3 cells: anything smaller is an icon
        return (around(around(many) >= 7) > 0)[1:-1, 1:-1]

    def photo(self, image, where):
        """Cells for the photos in the image, as {(row, col): cell}"""
        np = self.np
        rows, cols = np.nonzero(where)
        px = image.reshape(ROWS, 8, COLS, 8, 3).transpose(0, 2, 1, 3, 4)[rows, cols]
        px = px.reshape(-1, 64, 3).astype(np.float32)
        # Use the whole range from black to white, and stronger colours: there are
        # only 15, and most photos would come out grey
        light = px @ self.see[0]
        low, high = np.percentile(light, (2, 98))
        gain = min(1.3, 250 / max(1.0, high - low))
        low = min(low, 60)
        px = (light[:, :, None] - low) * gain + (px - light[:, :, None]) * gain * 1.5
        px = np.clip(px, 0, 255) @ self.see.T
        colours = np.array(PALETTE, np.float32)[1:] @ self.see.T
        lit = np.einsum("sp,cpk->csk", self.photo_masks, px, optimize=True)
        err = (self.photo_cover[None, :, None] * (colours ** 2).sum(1)
               - 2 * (lit @ colours.T))
        shape, colour = np.divmod(err.reshape(len(px), -1).argmin(1), len(colours))
        return {(int(r), int(c)): (*self.photo_codes[s], int(k) + 1) if self.photo_codes[s] != (0x20, 0) else SPACE
                for r, c, s, k in zip(rows, cols, shape, colour)}

    def cells(self, image):
        """image: (ROWS*8, COLS*8, 3) -> rows of cells"""
        np = self.np
        px = (image.astype(np.float32) * self.weight).reshape(ROWS, 8, COLS, 8, 3)
        px = px.transpose(0, 2, 1, 3, 4).reshape(ROWS * COLS, 64, 3)
        lit = np.einsum("sp,cpk->csk", self.masks, px, optimize=True)
        # squared error of (shape, colour) on black, without the constant part
        err = self.cover[None, :, None] * self.power - 2 * (lit @ self.colours.T)
        best = err.reshape(ROWS * COLS, -1).argmin(1)
        shape, colour = np.divmod(best, len(self.power))
        out = [(*self.codes[s], int(c) + 1) if s else SPACE for s, c in zip(shape, colour)]
        where = self.photos(image)
        if where.any():
            for (r, c), cell in self.photo(image, where).items():
                out[r * COLS + c] = cell
        return [out[r * COLS:(r + 1) * COLS] for r in range(ROWS)]

    def nearest(self, rgb):
        """The closest colour to rgb that is not black."""
        d = self.np.asarray(rgb, self.np.float32) * self.weight - self.colours
        return int((d ** 2).sum(1).argmin()) + 1


class Fonts:
    """Reads text exactly. The terminal uses an 8x8 bitmap font and the desktop an
    8x16 one, without smoothing. So a character is one of a few hundred known
    patterns in two colours, wherever on the screen it is."""

    DIR = "/usr/share/fonts/X11/misc/"
    TERMINAL = ["clR8x8.pcf.gz"]
    DESKTOP = ["ter-u16n_iso-8859-1.pcf.gz", "ter-u16b_iso-8859-1.pcf.gz"]

    def __init__(self, np):
        self.np = np
        # The rows of a character to compare. In the desktop's font, bars and boxes
        # often cut off the empty ones; and links have a line below the letters, so
        # they are also compared without the rows that hang below.
        self.fonts = [self.load(self.DESKTOP, 1, 15), self.load(self.DESKTOP, 1, 12),
                      self.load(self.TERMINAL, 0, 8)]
        self.load_smeared()
        self.last = None                       # what was read last, and what it said

    def load(self, files, first, last):
        import gzip
        from PIL import PcfFontFile
        np, table = self.np, {}
        height = last - first
        ink = np.zeros((height, 8), bool)
        for name in files:
            with gzip.open(self.DIR + name) as f:
                glyphs = PcfFontFile.PcfFontFile(io.BytesIO(f.read())).glyph
            top = min(g[1][1] for g in glyphs[33:127] if g)
            for code in range(33, 127):
                _, (x0, y0, x1, y1), _, image = glyphs[code]
                cell = np.zeros((16, 8), bool)
                cell[y0 - top:y1 - top, x0:x1] = np.array(image, bool)
                hangs = bool(cell[last:].any())
                cell = cell[first:last]
                ink |= cell
                key = int(self.hash(cell.reshape(1, height * 8))[0])
                if key and (key not in table or not hangs):    # u, not y, if cut off
                    table[key] = (code, int(cell.sum()), cell)
        known = np.array(sorted(table), np.uint64)
        codes = np.array([table[int(k)][0] for k in known], np.uint8)
        solid = np.array([table[int(k)][1] for k in known])      # pixels of ink
        self.small = [table[int(k)][2] for k in known]           # of the last font loaded
        # some of the pixels that no character uses, to rule out most places quickly
        empty = np.argwhere(~ink)
        empty = empty[np.linspace(0, len(empty) - 1, 10).astype(int)].tolist()
        return first, height, known, codes, solid, empty

    def hash(self, bits):
        """(n, up to 128) booleans -> n numbers. An empty cell gives 0."""
        np = self.np
        bits = np.pad(bits, ((0, 0), (0, -bits.shape[1] % 64)))
        words = np.packbits(bits, axis=1).view(">u8").astype(np.uint64)
        return words[:, 0] if words.shape[1] == 1 else words[:, 0] * np.uint64(0x9E3779B97F4A7C15) + words[:, 1]

    def read(self, fb, box):
        np = self.np
        x0, y0, x1, y1 = box
        crop = fb[y0:y1, x0:x1]
        if self.last and self.last[0] == box and np.array_equal(self.last[1], crop):
            return self.last[2]
        same, crop = crop.copy(), crop.astype(np.uint32)
        rgb = crop[:, :, 0] << 16 | crop[:, :, 1] << 8 | crop[:, :, 2]
        found = []
        for first, height, *font in self.fonts:
            if rgb.shape[0] >= height and rgb.shape[1] >= 8:
                found += [(first, *run) for run in self.scan(rgb, height, *font)]
        if min(rgb.shape) >= 8:
            found += [(0, *run) for run in self.scan_smeared(rgb)]
        # Part of a large letter can look like a small one, and two lines of small
        # text like a large letter. The reading that explains the most ink wins.
        words, taken = [], np.zeros(rgb.shape, bool)
        for first, _, a, b, d, text in sorted(found, key=lambda f: -f[1]):
            for i, ch in enumerate(text):
                x = a + 8 * i
                if not taken[b:d, x:x + 8].any():
                    taken[b:d, x:x + 8] = True
                    # with the desktop's font, also cover the parts not compared
                    words.append((b - first, x, 16 if first else 8, ch))
        # Join characters that touch into words
        joined = []
        for y, x, h, ch in sorted(words):
            if joined and joined[-1][0] == y and joined[-1][1] + 8 * len(joined[-1][3]) == x:
                joined[-1][3] += ch
            else:
                joined.append([y, x, h, ch])
        out = []
        for y, x, h, text in joined:
            a, b, c, d = x0 + x, y0 + max(0, y), x0 + x + 8 * len(text), min(y1, y0 + y + h)
            out.append((a, b, c, d, text, same[b - y0:d - y0, a - x0:c - x0]))
        self.last = box, same, out
        return out

    def load_smeared(self):
        """The 8x8 font as a web browser draws it at a quarter, half or three quarters
        of a pixel: each column of a letter is mixed with the one before it. From
        half a pixel on, a letter starts one pixel later, and its last column is whole."""
        np = self.np
        _, _, _, codes, solid, _ = self.fonts[-1]
        self.mix = np.random.default_rng(64).integers(1, 2 ** 63, 64, np.uint64) | np.uint64(1)
        self.smeared = []
        for parts in ((1,), (2, 3)):           # quarters
            table, used = {}, np.zeros((8, 8), bool)
            for code, ink, cell in zip(codes, solid, self.small):
                wide = np.pad(cell, ((0, 0), (1, 0))).astype(np.uint64)
                for part in parts:
                    levels = wide[:, 1:] * (4 - part) + wide[:, :-1] * part
                    if part > 1:
                        levels = np.concatenate([levels[:, 1:], wide[:, 8:] * 4], 1)
                    used |= levels > 0
                    table[int((levels.reshape(64) * self.mix).sum())] = (int(code), int(ink))
            known = np.array(sorted(table), np.uint64)
            self.smeared.append((known, np.array([table[int(k)][0] for k in known], np.uint8),
                                 np.array([table[int(k)][1] for k in known]), np.argwhere(~used).tolist()))

    def scan_smeared(self, rgb):
        """scan(), for smeared letters: once for each pair of colours"""
        np = self.np
        colours, where, counts = np.unique(rgb, return_inverse=True, return_counts=True)
        where = where.reshape(rgb.shape)
        table = np.stack([colours >> 16, colours >> 8 & 255, colours & 255], 1).astype(np.float32)
        common = [i for i in counts.argsort()[::-1][:10] if counts[i] >= 12]
        out, doubtful = [], []
        for i in common[:4]:
            if counts[i] < rgb.size // 50:
                continue
            away = table - table[i]
            for j in common:
                way = away[j]
                if np.abs(way).max() < 60:
                    continue
                level = np.rint(away @ (4 * way / (way @ way)))    # 0 is the background, 4 is ink
                fits = (np.abs(away - level[:, None] * way / 4).max(1) < 2.5) & (level >= 0) & (level <= 4)
                level = np.where(fits, level, 9).astype(np.uint8)
                mixed = (level > 0) & (level < 4)
                # Letters have a few such colours, many times over; photos have many
                if not (counts[mixed] >= 8).any() or counts[mixed].sum() < 20:
                    continue
                # only the part of the picture with such pixels
                ys, xs = np.nonzero(mixed[where])
                y0, x0 = max(0, ys.min() - 8), max(0, xs.min() - 80)
                for known, some in zip((out, doubtful), self.scan_levels(
                        level[where[y0:ys.max() + 9, x0:xs.max() + 81]])):
                    known += [(ink, x + x0, y + y0, end + y0, text) for ink, x, y, end, text in some]
        # a full stop after a word in another colour, such as a link
        ends = {(y, x + 8 * len(text)) for _, x, y, _, text in out}
        return out + [run for run in doubtful if (run[2], run[1]) in ends]

    def scan_levels(self, level):
        np, out, doubtful = self.np, [], []
        if min(level.shape) < 8:
            return out, doubtful
        win = np.lib.stride_tricks.sliding_window_view(level, (8, 8))
        rows, cols = win.shape[:2]

        def windows(cells):                    # how many of them are in each window
            total = np.pad(cells.cumsum(0, np.int32).cumsum(1), ((1, 0), (1, 0)))
            return total[8:, 8:] - total[:-8, 8:] - total[8:, :-8] + total[:-8, :-8]

        inked = (windows((level > 0) & (level < 4)) > 0) & (windows(level > 4) == 0)
        if not inked.any():
            return out, doubtful
        blank = windows(level > 0) == 0
        for known, codes, solid, empty in self.smeared:
            maybe = inked.copy()
            for y, x in empty:
                maybe &= level[y:y + rows, x:x + cols] == 0
            ys, xs = np.nonzero(maybe)
            value = (win[ys, xs].reshape(-1, 64).astype(np.uint64) * self.mix).sum(1)
            at = np.minimum(np.searchsorted(known, value), len(known) - 1)
            good = known[at] == value
            ys, xs, at = ys[good], xs[good], at[good]
            sure, rest = self.runs(ys, xs, codes[at], solid[at], blank, 8)
            out += sure
            doubtful += rest
        return out, doubtful

    def scan(self, rgb, height, known, codes, solid, empty):
        np = self.np
        win = np.lib.stride_tricks.sliding_window_view(rgb, (height, 8))
        rows, cols = win.shape[:2]
        # The top left pixel is empty in every character, so it is the background
        back = rgb[:rows, :cols]
        maybe = np.ones((rows, cols), bool)
        for y, x in empty:
            maybe &= rgb[y:y + rows, x:x + cols] == back
        # Blocks of a single colour are common, and quick to find with running sums
        edges = np.zeros((rgb.shape[0] + 1, cols), np.int32)
        across = np.zeros((rgb.shape[0], rgb.shape[1]), np.int32)
        across[:, 1:] = (rgb[:, 1:] != rgb[:, :-1]).cumsum(1)
        edges[1:] = (across[:, 7:] - across[:, :cols]).cumsum(0)
        down = np.zeros((rgb.shape[0], cols), np.int32)
        down[1:] = (rgb[1:, :cols] != rgb[:-1, :cols]).cumsum(0)
        blank = (edges[height:] == edges[:rows]) & (down[height - 1:] == down[:rows])
        ys, xs = np.nonzero(maybe & ~blank)
        part = win[ys, xs].reshape(-1, height * 8)
        value = np.zeros((rows, cols), np.uint64)
        value[ys, xs] = self.hash(part != part[:, :1])
        at = np.minimum(np.searchsorted(known, value), len(known) - 1)
        match = known[at] == value
        ys, xs = np.nonzero(match)
        at = at[ys, xs]
        return self.runs(ys, xs, codes[at], solid[at], blank, height)[0]

    def runs(self, ys, xs, codes, solid, blank, height):
        """Joins characters side by side: [(ink, x, y, end of y, text), ...]
        and a second list of what may just look like characters"""
        cols = blank.shape[1]
        plain = blank.copy()                   # a character, or empty
        plain[ys, xs] = True
        found = sorted(zip(ys.tolist(), xs.tolist(), codes.tolist(), solid.tolist()))
        taken = {(y, x): (code, ink) for y, x, code, ink in found}
        out, doubtful = [], []
        for y, x, _, _ in found:
            if (y, x - 8) in taken or (y, x) not in taken:
                continue
            run, end = [], x
            while (y, end) in taken:
                run.append(taken[y, end])
                end += 8
            # A line or a corner of something can pass for a "-" or a dot. Without
            # a real letter, both sides must look like text or empty space as well
            sides = ((x < 8 or plain[y, x - 8]) and (end >= cols or plain[y, end]))
            real = sum(ink >= height * 5 // 4 for _, ink in run)
            sure = ((real and (sides or len(run) > (1 if height > 8 else 2)))
                    or (sides and self.near(taken, y, x, end, height * 5 // 4)))
            (out if sure else doubtful).append((sum(ink for _, ink in run), x, y, y + height,
                                                "".join(chr(c) for c, _ in run)))
        return out, doubtful

    @staticmethod
    def near(taken, y, x, end, ink):
        """Is there a real letter on the same line, a few characters away at most?"""
        return any(taken.get((y, at), (0, 0))[1] >= ink
                   for at in [*range(x - 64, x, 8), *range(end, end + 64, 8)])


class Reader:
    """Reads all other text on screen with Tesseract, in a thread. self.words holds
    (x0, y0, x1, y1, text, pixels) in desktop coordinates; a word is dropped as
    soon as the pixels under it change."""

    def __init__(self, np):
        import tesserocr
        from PIL import Image
        self.np, self.Image, self.lib = np, Image, tesserocr
        path = os.environ.get("TESSDATA_PREFIX", "/usr/share/tesseract-ocr/5/tessdata")
        self.api = tesserocr.PyTessBaseAPI(path=path, lang="eng", psm=tesserocr.PSM.SPARSE_TEXT)
        self.words, self.version = [], 0
        self.job, self.wake = None, threading.Condition()
        threading.Thread(target=self._run, daemon=True).start()

    def submit(self, fb, box, known):
        """known: words that were read exactly; they are left out."""
        original, fb = fb, fb.copy()
        for x0, y0, x1, y1, _, px in known:
            fb[y0:y1, x0:x1] = px[0, 0]
        with self.wake:
            self.job = (fb, original, box)     # only the newest one matters
            self.wake.notify()

    def _run(self):
        while True:
            with self.wake:
                while self.job is None:
                    self.wake.wait()
                (fb, original, box), self.job = self.job, None
            try:
                found = [w + (original[w[1]:w[3], w[0]:w[2]].copy(),) for w in self._read(fb, box)]
            except Exception as e:             # the picture still works without it
                print("OCR failed:", e, file=sys.stderr)
                continue
            x0, y0, x1, y1 = box
            keep = [w for w in self.words
                    if w[2] <= x0 or w[0] >= x1 or w[3] <= y0 or w[1] >= y1]
            self.words = keep + found
            self.version += 1

    def _read(self, fb, box):
        np = self.np
        x0, y0, x1, y1 = box
        crop = fb[y0:y1, x0:x1]
        grey = crop @ np.array([0.30, 0.55, 0.15], np.float32)
        h, w = grey.shape
        # Dark text on white everywhere: the difference from the local background,
        # which is the most common shade in each 16x16 block around a pixel.
        flat = np.empty_like(grey)
        for by in range(0, h, 8):
            for bx in range(0, w, 8):
                part = grey[max(0, by - 4):by + 12, max(0, bx - 4):bx + 12].astype(np.uint8)
                flat[by:by + 8, bx:bx + 8] = np.bincount(part.ravel()).argmax()
        diff = np.abs(grey - flat)
        ink = 255 - np.clip(diff * 1.6, 0, 255)
        scale = 3
        image = self.Image.fromarray(ink.astype(np.uint8)).resize(
            (w * scale, h * scale), self.Image.BICUBIC)
        self.api.SetImage(image)
        self.api.SetSourceResolution(96 * scale)
        self.api.Recognize()
        words, level = [], self.lib.RIL.WORD
        it = self.api.GetIterator()
        for item in self.lib.iterate_level(it, level) if it else ():
            if item.Empty(level) or item.Confidence(level) < 70:
                continue
            text = (item.GetUTF8Text(level) or "").strip()
            a, b, c, d = (v // scale for v in item.BoundingBox(level))
            c, d = min(w, c + 1), min(h, d + 1)
            # single characters are mostly bits of icons
            if len(text) < 2 or not any(ch.isalnum() for ch in text):
                continue
            if not text or d - b < 3 or d - b > 40 or c - a < 1:
                continue
            words.append((x0 + a, y0 + b, x0 + c, y0 + d, text))
        return words

    def current(self, fb):
        eq = self.np.array_equal
        return [w for w in self.words if eq(fb[w[1]:w[3], w[0]:w[2]], w[5])]


# ------------------------------------------------------------------ session
HELP = """\
\x01MOUSE MODE\x02
cursor keys, W A S D  move the pointer
 with shift: W A S D  move it faster
I J K L               move a little
RETURN, space         click
2 double click    R   right click
H hold/drop       M   middle click
U N  scroll up, down   , .  left, right
Z zoom in         X   zoom out
T text on/off     P   sound on/off
F draw again
O programs menu   V   next window
B close window    G   maximise window
Q hang up
\x01TYPING MODE\x02
The left arrow key (above CTRL) swaps
the two modes.
F2 is ESC, F4 is TAB (or C=+, CTRL I).
C= and a letter is CTRL and the letter.
C= and 1-8 is F1-F8.
pound \\  shift+ {  C=- }  shift- |
C=@ _    pi ~      shift@ `

\x01Press any key\x02""".split("\n")


class Sound:
    """Runs c64sid.py, which plays the desktop's sound on the C64's SID chip."""

    def __init__(self, address):
        self.address, self.child = address, None
        self.message, self.until = "", 0.0

    def say(self, text):
        self.message, self.until = text if text.startswith("no C64") else "sound: " + text, time.monotonic() + 4

    def toggle(self):
        if self.child:
            self.stop()
            self.say("off")
        else:
            self.start()
            self.say("on")

    def start(self):
        env = {k: v for k, v in os.environ.items() if k != "DESKTOP_PASSWORD"}
        self.child = subprocess.Popen(
            [sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), "c64sid.py"), self.address],
            stdin=subprocess.PIPE, stdout=subprocess.PIPE, env=env)

    def stop(self):
        if self.child:
            self.child.stdin.close()           # it silences the SID and ends
            try:
                self.child.wait(3)
            except subprocess.TimeoutExpired:
                self.child.kill()
                self.child.wait()
            self.child.stdout.close()
            self.child = None

    def check(self):
        """Pick up what the player has to say."""
        if self.child and select.select([self.child.stdout], [], [], 0)[0]:
            line = os.read(self.child.stdout.fileno(), 200).decode().strip().split("\n")[-1]
            if line and line != "ok":
                self.say(line)
            elif not line:
                self.stop()


class Session:
    def __init__(self, vnc, screen, keys, sound=None):
        self.vnc, self.screen, self.keys, self.sound = vnc, screen, keys, sound
        self.picture = Picture(vnc.np)
        self.fonts = Fonts(vnc.np)
        self.reader = Reader(vnc.np)
        from PIL import Image
        self.Image = Image
        self.typing = self.held = self.help = self.quitting = False
        self.text = True
        # Start unscaled at the top left, where every window opens
        self.zoom = 1
        self.x, self.y = min(vnc.w, COLS * 8) // 2, min(vnc.h, ROWS * 8) // 2
        self.vx = self.vy = 0
        self.drawn = self.read = None          # what the last redraw / OCR was for
        self.changed = 0.0
        self.typed = self.tabbed = 0.0
        self.base = None
        self.moves = []                        # large changes lately, as (time, box)
        self.read_moving = 0.0

    # ---- view
    def cell(self):
        """Desktop pixels per character: the whole desktop, then 8, then 4."""
        fit = max(-(-self.vnc.w // COLS), -(-self.vnc.h // ROWS), 8)
        sizes = [fit, 8, 4] if fit > 8 else [8, 4]
        self.zoom = min(self.zoom, len(sizes) - 1)
        return sizes[self.zoom]

    def follow(self, x, y):
        """Move the view if (x, y) is outside it. It jumps by half a screen,
        since every move of the view redraws the whole C64 screen."""
        cell = self.cell()

        def axis(view, pos, span, size):
            if not view <= pos < view + span:
                view = (pos - span // 2) // cell * cell
            return max(0, min(view, max(0, -(-(size - span) // cell) * cell)))

        self.vx = axis(self.vx, x, COLS * cell, self.vnc.w)
        self.vy = axis(self.vy, y, ROWS * cell, self.vnc.h)

    def set_zoom(self, zoom):
        self.zoom = max(0, zoom)
        cell = self.cell()
        self.vx = (self.x - COLS * cell // 2) // cell * cell
        self.vy = (self.y - ROWS * cell // 2) // cell * cell
        self.follow(self.x, self.y)

    # ---- input
    def move(self, dx, dy):
        self.x = max(0, min(self.vnc.w - 1, self.x + dx))
        self.y = max(0, min(self.vnc.h - 1, self.y + dy))
        self.vnc.pointer(self.x, self.y, int(self.held))
        self.follow(self.x, self.y)

    def click(self, mask, times=1):
        self.held = False
        for _ in range(times):
            self.vnc.pointer(self.x, self.y, mask)
            time.sleep(0.03)
            self.vnc.pointer(self.x, self.y, 0)
            time.sleep(0.03)

    def key(self, b):
        """Handle one key. Returns False to hang up."""
        if self.help:
            self.help = False
            return True
        if self.quitting:
            self.quitting = False
            return letter(b).lower() != "y"
        if b == 0x5F:                          # left arrow
            self.typing = not self.typing
        elif b == 0x8C:                        # F8
            self.set_zoom(self.zoom - 1 if self.zoom else 2)
        elif self.typing or b in (0x89, 0x8A, 0xA6, 0xA9):     # Esc and Tab in both modes
            syms = type_key(b)
            if syms:
                self.vnc.keys(syms)
                self.typed = time.monotonic()
                self.tabbed = self.typed if K_TAB in syms else 0.0
        else:
            self.mouse_key(b)
        return True

    def mouse_key(self, b):
        ch, cell = letter(b), self.cell()
        steps = {UP: (0, -1), DOWN: (0, 1), LEFT: (-1, 0), RIGHT: (1, 0),
                 "w": (0, -1), "s": (0, 1), "a": (-1, 0), "d": (1, 0),
                 "W": (0, -5), "S": (0, 5), "A": (-5, 0), "D": (5, 0)}
        fine = {"i": (0, -2), "k": (0, 2), "j": (-2, 0), "l": (2, 0)}
        low = ch.lower()
        if b in steps or ch in steps:
            dx, dy = steps.get(b) or steps[ch]
            self.move(dx * cell, dy * cell)
        elif low in fine:
            self.move(*fine[low])
        elif b in (CR, 0x20, 0xA0):
            self.click(1)
        elif b == 0x32:
            self.click(1, 2)
        elif low == "r":
            self.click(4)
        elif low == "m":
            self.click(2)
        elif low == "u":
            self.click(8)
        elif low == "n":
            self.click(16)
        elif b in (0x2C, 0x3C):                # , and <: wheel to the left
            self.click(32)
        elif b in (0x2E, 0x3E):                # . and >: wheel to the right
            self.click(64)
        elif low == "h":
            self.held = not self.held
            self.vnc.pointer(self.x, self.y, int(self.held))
        elif b == HOME:
            self.move(self.vnc.w // 2 - self.x, self.vnc.h // 2 - self.y)
        elif low == "z" or b == 0x2B:
            self.set_zoom(self.zoom + 1)
        elif low == "x" or b == 0x2D:
            self.set_zoom(self.zoom - 1)
        elif low == "t":
            self.text = not self.text
            self.drawn = None
        elif low == "p" and self.sound:
            self.sound.toggle()
        elif low == "f":
            self.screen.reset()
        elif low == "o":
            self.vnc.keys([K_SUPER, 0x20])
        elif low == "v":
            self.vnc.keys([K_SUPER, K_TAB])
        elif low == "b":
            self.vnc.keys([K_SUPER, ord("q")])
        elif low == "g":
            self.vnc.keys([K_SUPER, ord("m")])
        elif low == "q":
            self.quitting = True
        elif b in (0x3F, 0x2F):
            self.help = True

    # ---- drawing
    def crop(self, fb):
        np, cell = self.vnc.np, self.cell()
        w, h = COLS * cell, ROWS * cell
        part = fb[self.vy:self.vy + h, self.vx:self.vx + w]
        if part.shape[:2] != (h, w):           # a view larger than the desktop
            full = np.zeros((h, w, 3), np.uint8)
            full[:part.shape[0], :part.shape[1]] = part
            part = full
        if cell != 8:
            part = np.asarray(self.Image.fromarray(part).resize(
                (COLS * 8, ROWS * 8), self.Image.BOX))
        return part

    def box(self):
        """The part of the desktop in view."""
        cell = self.cell()
        return (self.vx, self.vy, min(self.vnc.w, self.vx + COLS * cell),
                min(self.vnc.h, self.vy + ROWS * cell))

    def render(self, fb):
        """The view as rows of cells: the picture, with the text drawn over it."""
        if not self.text:
            return self.picture.cells(self.crop(fb))
        np, cell = self.vnc.np, self.cell()
        light = np.array([0.30, 0.55, 0.15], np.float32)
        exact = self.fonts.read(fb, self.box())
        guessed = [w for w in self.reader.current(fb)
                   if not any(w[0] < e[2] and e[0] < w[2] and w[1] < e[3] and e[1] < w[3]
                              for e in exact)]
        # Take the words out of the picture first, so what is behind stays whole
        clean, words = fb.copy(), []
        for i, (x0, y0, x1, y1, text, px) in enumerate(exact + guessed):
            row = ((y0 + y1) // 2 - self.vy) // cell
            if not (0 <= row < ROWS and x1 > self.vx and x0 < self.vx + COLS * cell):
                continue
            if i >= len(exact) and self.cut(fb[max(0, y0 - 1):y1 + 1, x0:x1], px):
                continue
            flat = px.reshape(-1, 3)
            packed = flat[:, 0].astype(int) << 16 | flat[:, 1].astype(int) << 8 | flat[:, 2]
            values, counts = np.unique(packed, return_counts=True)
            if i >= len(exact) and counts.max() < 0.3 * len(packed):
                continue                       # no even background: part of a photo
            # The first pixel of the terminal's 8x8 font is always empty, unless smeared
            back = int(packed[0] if i < len(exact) and y1 - y0 <= 8 and len(values) < 3
                       else values[counts.argmax()])
            back = np.array([back >> 16, back >> 8 & 255, back & 255], np.float32)
            far = flat[np.abs(flat.astype(np.float32) - back).sum(1).argmax()]
            if i < len(exact):                 # leave lines and bars at the edges alone
                # a word can have several colours, such as (link), but a letter has one
                ink = np.zeros(px.shape[:2], bool)
                for x in range(0, x1 - x0, 8):
                    part = px[:, x:x + 8].astype(np.float32)
                    away = np.abs(part - back).sum(2)
                    if y1 - y0 > 8:
                        away[0] = away[15:] = 0
                    if away.max() > 0:
                        own = part.reshape(-1, 3)[away.argmax()]
                        # the small font has nothing but the letter in its place
                        ink[:, x:x + 8] = (np.abs(part - own) < 8).all(2) if y1 - y0 > 8 else away > 0
                if y1 - y0 > 8:
                    ink[0] = ink[15:] = False
                clean[y0:y1, x0:x1][ink] = back
            else:
                clean[max(0, y0 - 1):y1 + 1, max(0, x0 - 1):x1 + 1] = back
            words.append((row, (x0 - self.vx) / cell, x0, y0, x1, y1, text,
                          int(back @ light > 90), back, far))
        self.tidy(clean, words)
        cells = self.picture.cells(self.crop(clean))
        for row, line in self.lines(words):
            end = 0
            for n, part in enumerate(line):
                # Text wider than its place moves the next text along a little, and
                # is cut off beyond that, or where the window or button it is in ends
                col, x1, back = part[0][1], part[-1][4], part[-1][8]
                start = max(round(col), end)
                y = min(len(clean) - 1, (part[-1][3] + part[-1][5]) // 2)
                same = (clean[y, x1:] == back.astype(np.uint8)).all(1)
                x1 += len(same) if same.all() else int(same.argmin())
                stop = min(COLS, max(-(-(x1 - self.vx) // cell), start + 1))
                if len(part) == 1 and len(part[0][6]) <= 8:
                    stop = min(COLS, start + 8)        # a short label is better whole
                if n + 1 < len(line):
                    stop = min(stop, round(line[n + 1][0][1]) + 2)
                out = []
                for _, col, x0, _, x1, _, text, rev, back, far in part:
                    colour = self.picture.nearest(back if rev else far)
                    if not rev and colour in (DGREY, BLUE, BROWN):
                        colour = LBLUE if colour == BLUE else GREY      # too dark to read
                    codes = petscii(text)
                    if col < 0:                # cut off by the left edge
                        codes = codes[round(-col * len(codes) / max(1, (x1 - x0) / cell)):]
                    if out:
                        out.append((0x20, rev, colour) if rev else SPACE)
                    out += [(code, rev, colour) for code in codes]
                out = out[:max(0, stop - start)]
                cells[row][start:start + len(out)] = out
                end = start + len(out) + 1 if out else end
        return cells

    def cut(self, around, px):
        """Does an edge go through a guessed word? Then it is half of some letters."""
        np = self.vnc.np
        even = around[(around == around[:, :1]).all((1, 2))][:, 0]     # rows of one colour
        return len(np.unique(even, axis=0)) > 1 and len(px) < 24

    def between(self, px, back, ink):
        """Which pixels are the background, the ink, or a mix of the two"""
        np = self.vnc.np
        way = ink.astype(np.float32) - back
        away = px.astype(np.float32) - back
        part = np.clip(away @ way / max(1.0, float(way @ way)), 0, 1)
        return (np.abs(away - part[..., None] * way) < 14).all(-1)

    @staticmethod
    def lines(words):
        """[(row, [words that belong together, ...])]"""
        out = []
        for word in sorted(words, key=lambda w: w[:2]):
            row, _, x0, y0, _, y1 = word[:6]
            if not out or out[-1][0] != row:
                out.append((row, [[word]]))
                continue
            line = out[-1][1]
            last = line[-1][-1]
            first = line[0][0]
            if abs(y0 + y1 - first[3] - first[5]) > 12:
                continue                       # two lines of text in one row: the first one
            if x0 - last[4] <= 12 and word[7] == last[7]:
                line[-1].append(word)
            else:
                line.append([word])
        return out

    def tidy(self, image, words):
        """Remove lines of text that a window's edge cuts through. They can't be read,
        and would become a row of stray blocks."""
        np = self.vnc.np
        packed = image.astype(np.uint32)
        packed = packed[:, :, 0] << 16 | packed[:, :, 1] << 8 | packed[:, :, 2]
        number = lambda rgb: int(rgb[0]) << 16 | int(rgb[1]) << 8 | int(rgb[2])
        for _, _, x0, y0, x1, y1, _, _, back, far in words:
            for rows in (range(y1, min(len(image), y1 + 16)), range(y0 - 1, max(-1, y0 - 17), -1)):
                strip = 0                      # rows up to an edge of another colour
                for y in rows:
                    edge = packed[y, x0:x1]
                    if (edge == edge[0]).all() and edge[0] not in (number(back), number(far)):
                        break
                    strip += 1
                else:
                    continue
                if strip < 2:
                    continue
                a, b = sorted((rows[0], rows[strip - 1]))
                if (packed[a:b + 1, x0:x1] == number(back)).all():
                    continue
                plain = self.between(image[a:b + 1], back, far).all(0)
                if plain[x0:x1].all():
                    left = x0 - int(np.argmin(np.append(plain[:x0][::-1], False)))
                    right = x1 + int(np.argmin(np.append(plain[x1:], False)))
                    image[a:b + 1, left:right] = back
                    packed[a:b + 1, left:right] = number(back)

    def status(self):
        left = "TYPING" if self.typing else "DRAG" if self.held else "MOUSE"
        colour = YELLOW if self.typing else LRED if self.held else LGREEN
        hint = "\u2190 mouse  F2 esc  F4 tab" if self.typing else "\u2190 type  O menu  ? help"
        if self.base and all(cell == SPACE for row in self.base for cell in row):
            hint = ("empty here! " + ("F8" if self.typing else "X") + " zooms out"
                    if self.zoom else "\u2190 then O: programs" if self.typing else "O: programs")
        if self.sound and time.monotonic() < self.sound.until:
            hint = self.sound.message[:25]
        if self.quitting:
            left, hint, colour = "Hang up? Y/N", "", LRED
        self.screen.text(STATUS_ROW, 0, f" {left}  {hint}".ljust(33) + f"{self.cell():>2}px  "[:6],
                         colour, 1)

    def draw(self):
        screen = self.screen
        now = time.monotonic()
        fb, serial, damage = self.vnc.snapshot()
        if any(d[2] > 200 and d[3] > 40 for d in damage):
            self.typed = 0.0                   # a window opened: that was not typing
        if self.typing and now - self.typed < 0.6:
            # Keep the place being typed at in view: small changes just after a key
            # (the taskbar, at the bottom, changes when a key opens or closes a window)
            small = [d for d in damage if d[2] <= 64 and d[3] <= 40 and d[1] < self.vnc.h - 16]
            if small:
                x, y, w, h = small[-1]
                self.follow(x + w // 2, y + h // 2)
        if now - self.tabbed < 0.6:
            # Tab may choose a button or a link that is out of view
            x0, y0, x1, y1 = self.box()
            for x, y, w, h in damage:
                if w <= 320 and h <= 40 and y < self.vnc.h - 16 and (
                        x + w // 2 >= x1 or x + w // 2 < x0 or y + h // 2 >= y1 or y + h // 2 < y0):
                    self.follow(x + w // 2, y + h // 2)
                    break
        view = (serial, self.vx, self.vy, self.zoom)
        moving = self.moving(damage, now)
        if self.help:
            screen.blank()
            colour = WHITE
            for r, line in enumerate(HELP):
                colour = YELLOW if line.startswith("\x01") else LGREY
                screen.text(r, 0, line.strip("\x01\x02"), colour)
            self.drawn = None
            return STATUS_ROW, 0
        if self.text and moving:
            # Reading a video would keep the processor busy for nothing; read around it
            if now - self.read_moving > 5:
                self.read_moving, still = now, fb.copy()
                x0, y0, x1, y1 = moving
                still[y0:y1, x0:x1] = 0
                self.reader.submit(still, self.box(), self.fonts.read(still, self.box()))
        elif self.text and view != self.read and self.changed_view(view, now):
            self.reader.submit(fb, self.box(), self.fonts.read(fb, self.box()))
            self.read = view
        state = (view, self.reader.version)
        # In a video, send one whole picture before taking the next. Otherwise the C64
        # would show strips of several, since it can't draw them all.
        wait = moving and self.drawn and self.drawn[0][1:] == view[1:] and screen.pending()
        if state != self.drawn and not wait:
            self.drawn = state
            self.base = self.render(fb)
        screen.want = [list(row) for row in self.base] + [screen.want[STATUS_ROW]]
        self.status()
        cell = self.cell()
        row = max(0, min(ROWS - 1, (self.y - self.vy) // cell))
        col = max(0, min(COLS - 1, (self.x - self.vx) // cell))
        inside = (0 <= self.x - self.vx < COLS * cell and 0 <= self.y - self.vy < ROWS * cell)
        if inside:
            screen.want[row][col] = (0x2B, 1, LRED if self.held else YELLOW)
        return row, col

    def moving(self, damage, now):
        """The box (x0, y0, x1, y1) of a video in view: a large part of the view that
        changes again and again. None if there is none."""
        x0, y0, x1, y1 = self.box()
        seen = [(max(x, x0), max(y, y0), min(x + w, x1), min(y + h, y1)) for x, y, w, h in damage]
        seen = [b for b in seen if b[0] < b[2] and b[1] < b[3]]
        self.moves = [m for m in self.moves if now - m[0] < 2]
        if sum((b[2] - b[0]) * (b[3] - b[1]) for b in seen) > (x1 - x0) * (y1 - y0) / 5:
            self.moves.append((now, [f(b[i] for b in seen) for i, f in enumerate((min, min, max, max))]))
        if len(self.moves) < 5:
            return None
        return [f(m[1][i] for m in self.moves) for i, f in enumerate((min, min, max, max))]

    def changed_view(self, view, now):
        """True once the view has been still for a moment, or for 2 s at most."""
        if view != getattr(self, "last_view", None):
            if not self.changed:
                self.changed = now
            self.last_view, self.still = view, now
        if now - self.still < 0.12 and now - self.changed < 2:
            return False
        self.changed = 0.0
        return True

    def run(self, idle):
        last = time.monotonic()
        self.move(0, 0)
        self.set_zoom(self.zoom)
        try:
            while not self.vnc.dead:
                if self.sound:
                    self.sound.check()
                park = self.draw()
                self.screen.flush(park)
                for b in self.keys.read(0.04 if self.screen.pending() else 0.08):
                    last = time.monotonic()
                    if not self.key(b):
                        return
                if idle and time.monotonic() - last > idle:
                    return
        finally:
            if self.sound:
                self.sound.stop()
            if not self.vnc.dead:
                self.vnc.pointer(self.x, self.y, 0)    # never leave a button down


def login(keys, password):
    """Ask for the password. Upper and lower case count as the same."""
    write_all(bytes([0x0E, 0x08, CLR, COLOUR_CODES[LGREEN]] + petscii("C64 telnet desktop") + [CR, CR]))
    for _ in range(3):
        write_all(bytes([COLOUR_CODES[WHITE]] + petscii("Password: ")))
        typed, deadline = "", time.monotonic() + 60
        while True:
            left = deadline - time.monotonic()
            if left <= 0:
                return False
            done = False
            for b in keys.read(left):
                if b in (CR, 0x8D):
                    done = True
                    break
                if b in (0x14, 0x08, 0x7F):
                    if typed:
                        typed = typed[:-1]
                        write_all(bytes([LEFT, 0x20, LEFT]))
                elif letter(b) or 0x20 <= b < 0x40:
                    if len(typed) < 20:
                        typed += letter(b).lower() or chr(b)
                        write_all(b"*")
            if done:
                break
        write_all(bytes([CR]))
        if hmac.compare_digest(typed.encode(), password.lower().encode()):
            return True
        time.sleep(2)
        write_all(bytes([COLOUR_CODES[LRED]] + petscii("That is not right.") + [CR]))
    return False


def main():
    password = os.environ["DESKTOP_PASSWORD"]
    who = os.environ.get("NCAT_REMOTE_ADDR", "?")
    say = lambda what: print(time.strftime("%F %T"), who, what, file=sys.stderr, flush=True)
    keys = Keys()
    try:
        if not login(keys, password):
            say("login failed")
            return
        say("logged in")
        write_all(bytes([CR] + petscii("Starting...")))
        vnc = Vnc(os.environ.get("VNC_HOST", "127.0.0.1"), int(os.environ.get("VNC_PORT", 5900)), password)
        vnc.ready.wait(10)
        screen = Screen(max(200, int(os.environ.get("BYTES_PER_SEC", 2500))))
        # The SID is reached at the caller's address, unless something in between
        # hides that; then it has to be set
        sound = Sound(os.environ.get("C64_ADDRESS") or who)
        if os.environ.get("SOUND") != "off":
            sound.start()
        Session(vnc, screen, keys, sound).run(60 * int(os.environ.get("IDLE_MINUTES", 30)))
        write_all(bytes([0x09, RVS_OFF, CLR, COLOUR_CODES[WHITE]] + petscii("Goodbye!") + [CR]))
        say("left")
    except (Hangup, BrokenPipeError, ConnectionResetError):
        say("hung up")
    except OSError as e:
        say(f"no desktop: {e}")
        write_all(bytes([CR] + petscii("The desktop is not answering.") + [CR]))


if __name__ == "__main__":
    main()
    os._exit(0)                                # without waiting for the threads

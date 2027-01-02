#!/usr/bin/env python3
"""
c64-airmouse - use a Commodore 64 as a keyboard + mouse for this computer.

    pip install pynput
    python c64remote.py --push 192.168.1.64     # start AIRMOUSE on an Ultimate
    python c64remote.py                 # random PIN, port 6400
    python c64remote.py --pin 1234 --port 6464
    python c64remote.py --dry-run       # print actions, control nothing

Run airmouse.prg on the C64. It sends every key press and release, so keys can
be held and combined as on a PC keyboard:

  CTRL        Ctrl              C=          Meta (Windows / Command)
  CTRL + C=   Alt; once both have been down, one of them is enough
  SHIFT       Shift             SHIFT LOCK  Shift, until unlocked

"<-" below is the C64's left-arrow key, top left of the keyboard. Hold it with
the other key, or tap it first.

  <- <-   switch between MOUSE and KEYBOARD mode          <- Q    disconnect

MOUSE MODE
  W A S D / cursor keys   move (Q E Z C = diagonals); hold to go faster
  1-9     speed           SPACE  left button    R  right button
  F       double click    M      middle button  H  keep left button down (drag)
  U / N   scroll up/down  RETURN Enter key
  CTRL, C= or Alt with a letter or digit goes to the computer as a key

KEYBOARD MODE: keys type what is printed on them, plus
  RUN/STOP  Escape        CLR    End             pound  backslash
  <- C A S G   lock Ctrl / Alt / Shift / Meta down; again lets go
  <- E T       Escape / Tab
  <- up/down   Page Up / Page Down       <- DEL   forward delete
  <- 1..9 0    F1..F10     <- +  F11     <- *  F12
  <- ( ) ! ' - ^   types   { } | ` _ ~   (not on a C64 keyboard)

ANY OTHER TERMINAL PROGRAM works too:   ATDT 192.168.1.50:6400
It only sends characters, so nothing can be held, and:
  C= and a letter is Meta. CTRL and a letter is Ctrl, except C M Q S T, which
  are the same codes as STOP, RETURN, down, HOME and DEL: use <- C for those.
  <- C A S G   for the next key; twice locks it, a third time lets go
  <- SPACE     taps Meta by itself (start menu); so does C= and @, because C=
               alone sends nothing
  <- ?         help

LINUX TEXT CONSOLES (Ctrl+Alt+F3) AND WAYLAND need uinput: once, run
    sudo sh setup-uinput.sh
From then on it is used by itself; --input desktop goes back to the old way.

SECURITY: telnet is not encrypted, so the PIN and everything you type cross
the network in the clear. Use it on a home LAN; never port-forward it.
"""
import argparse
import hmac
import ipaddress
import os
import secrets
import socket
import struct
import sys
import threading
import time
import urllib.error
import urllib.request

PREFIX = "PREFIX"
SPEEDS = [0.5, 1.5, 3, 6, 10, 17.5, 30, 50, 100]
TAP = 0.03        # seconds a tapped key stays down; apps miss faster taps
LOGIN_TIMEOUT = 60
MAX_FAILS, LOCKOUT = 5, 60
PRG = os.path.join(os.path.dirname(os.path.abspath(__file__)), "airmouse.prg")

# ---------------------------------------------------------------- key tables
# Tokens are either one character ("a", "?") or a multi-character key name.
PETSCII_KEYS = {
    0x03: "esc", 0x83: "esc", 0x0D: "enter", 0x8D: "enter",
    0x14: "backspace", 0x94: "insert", 0x13: "home", 0x93: "end",
    0x11: "down", 0x91: "up", 0x1D: "right", 0x9D: "left",
    0x85: "f1", 0x89: "f2", 0x86: "f3", 0x8A: "f4",
    0x87: "f5", 0x8B: "f6", 0x88: "f7", 0x8C: "f8",
    0x5F: PREFIX, 0xA0: " ",
}
ANSI_KEYS = {
    "A": "up", "B": "down", "C": "right", "D": "left", "H": "home",
    "F": "end", "1~": "home", "2~": "insert", "3~": "delete", "4~": "end",
    "5~": "page_up", "6~": "page_down",
}
PREFIX_MODS = {"c": "ctrl", "a": "alt", "s": "shift", "g": "cmd"}
PREFIX_KEYS = {
    "e": "esc", "t": "tab", "up": "page_up", "down": "page_down",
    "backspace": "delete", "+": "f11", "*": "f12", "0": "f10",
    "(": "{", ")": "}", "!": "|", "'": "`", "-": "_", "^": "~",
    **{str(n): f"f{n}" for n in range(1, 10)},
}
# Commodore key + letter, from the KERNAL's keyboard table.
CBM_LETTERS = {
    0xB0: "a", 0xBF: "b", 0xBC: "c", 0xAC: "d", 0xB1: "e", 0xBB: "f",
    0xA5: "g", 0xB4: "h", 0xA2: "i", 0xB5: "j", 0xA1: "k", 0xB6: "l",
    0xA7: "m", 0xAA: "n", 0xB9: "o", 0xAF: "p", 0xAB: "q", 0xB2: "r",
    0xAE: "s", 0xA3: "t", 0xB8: "u", 0xBE: "v", 0xB3: "w", 0xBD: "x",
    0xB7: "y", 0xAD: "z",
}
MOVES = {
    "w": (0, -1), "s": (0, 1), "a": (-1, 0), "d": (1, 0),
    "q": (-1, -1), "e": (1, -1), "z": (-1, 1), "c": (1, 1),
    "up": (0, -1), "down": (0, 1), "left": (-1, 0), "right": (1, 0),
}
CLICKS = {" ": ("left", 1), "r": ("right", 1), "m": ("middle", 1),
          "f": ("left", 2)}


# The keyboard matrix as airmouse.prg numbers it: column * 8 + row.
MATRIX = """
    backspace enter right f7 f1 f3 f5 down
    3 w a 4 z s e lshift
    5 r d 6 c f t x
    7 y g 8 b h u v
    9 i j 0 m k o n
    + p l - . : @ ,
    \\ * ; home rshift = ^ /
    1 PREFIX ctrl 2 space cbm q esc
""".split()
SHIFTED = {
    "right": "left", "down": "up", "f1": "f2", "f3": "f4", "f5": "f6",
    "f7": "f8", "home": "end", "backspace": "insert",
    "1": "!", "2": '"', "3": "#", "4": "$", "5": "%", "6": "&", "7": "'",
    "8": "(", "9": ")", ":": "[", ";": "]", ",": "<", ".": ">", "/": "?",
}
US_SHIFTED = '~!@#$%^&*()_+{}|:"<>?'

HELP = """
←← mouse/keyboard  ←? help  ←Q quit

MOUSE: WASD/cursor move, QEZC diagonal
 1-9 speed   SPACE click   R right
 F double    M middle      H hold/drag
 U/N scroll  RETURN enter

KEYS: CTRL+letter ctrl   C=+letter meta
 ←C ctrl  ←A alt  ←S shift  ←G meta
   (once: next key, twice: lock)
 ←SPACE or C=+@  tap meta alone
 ←E esc  ←T tab  ←1-0 F1-F10  ←+ F11
 ←* F12  ←DEL fwd del  ←up/dn pg
 ←( {  ←) }  ←! |  ←' `  ←- _  ←^ ~
"""


# ------------------------------------------------------------------ backends
# Keys are single characters, or names from pynput's Key ("enter", "ctrl").
class DryRun:
    """Prints what would happen."""
    repeats = True

    def shift_for(self, char):
        return None if char.isalpha() else char in US_SHIFTED

    def key(self, name, down):
        print("key  ", "down" if down else "up  ", name, flush=True)

    def move(self, dx, dy):
        print("move ", dx, dy, flush=True)

    def button(self, name, down):
        print("mouse", "down" if down else "up  ", name, flush=True)

    def scroll(self, dy):
        print("scroll", dy, flush=True)


class Pynput:
    """Drives the real keyboard and mouse."""
    def __init__(self):
        from pynput import keyboard, mouse
        self.K, self.B = keyboard.Key, mouse.Button
        self.code = keyboard.KeyCode
        self.kb, self.ms = keyboard.Controller(), mouse.Controller()
        self.x11 = None
        # X11 repeats a key that is held down; elsewhere we have to.
        self.repeats = sys.platform.startswith("linux")
        if self.repeats:
            from Xlib import display
            from Xlib.ext import xtest       # installed along with pynput
            self.x11, self.xtest = display.Display(), xtest

    def _x11_code(self, char):
        """(shifted, keycode) of a character, or None if not on the layout."""
        # For ASCII, the X keysym is the character code. Index 1 = shifted.
        return min(((index, code) for code, index
                    in self.x11.keysym_to_keycodes(ord(char))
                    if index in (0, 1)), default=None)

    def _win_code(self, char):
        """(shifted, virtual key), or None if it takes more than Shift."""
        import ctypes
        found = ctypes.windll.user32.VkKeyScanW(ord(char)) & 0xFFFF
        return (found >> 8, found & 0xFF) if found >> 8 in (0, 1) else None

    def shift_for(self, char):
        """Whether Shift must be down to type char. None: leave Shift alone."""
        if char.isalpha():
            return None
        if self.x11 or sys.platform == "win32":
            found = (self._x11_code if self.x11 else self._win_code)(char)
            return bool(found[0]) if found else False
        return char in US_SHIFTED

    def _find(self, name):
        if len(name) > 1:
            return getattr(self.K, name, None)   # e.g. no Insert on macOS
        if sys.platform == "win32":
            found = self._win_code(name)
            if found:
                return self.code.from_vk(found[1])
        return self.code.from_char(name)

    def key(self, name, down):
        if self.x11:
            # Through XTEST: pynput sends characters on X11 as synthetic
            # events, which xterm and window-manager shortcuts ignore.
            if len(name) == 1:
                code = (self._x11_code(name) or (0, 0))[1]
            else:
                key = getattr(self.K, name, None)
                code = key and self.x11.keysym_to_keycode(key.value.vk)
            if code:
                self.xtest.fake_input(self.x11, 2 if down else 3, code)
                self.x11.sync()
                return
        key = self._find(name)
        if key is not None:
            (self.kb.press if down else self.kb.release)(key)

    def move(self, dx, dy):
        self.ms.move(dx, dy)

    def button(self, name, down):
        (self.ms.press if down else self.ms.release)(getattr(self.B, name))

    def scroll(self, dy):
        self.ms.scroll(0, dy)


class Uinput:
    """A virtual keyboard and mouse in the Linux kernel. Unlike Pynput it also
    works in text consoles and on Wayland, but needs access to /dev/uinput."""
    repeats = True                           # the kernel or the desktop does it
    # Linux key codes: each string is a run of neighbouring keys (US layout).
    ROWS = ((2, "1234567890-=", "!@#$%^&*()_+"),
            (16, "qwertyuiop[]", "QWERTYUIOP{}"),
            (30, "asdfghjkl;'`", 'ASDFGHJKL:"~'),
            (43, "\\zxcvbnm,./", "|ZXCVBNM<>?"))
    CHARS = {char: (shifted, first + i) for first, *rows in ROWS
             for shifted, row in enumerate(rows) for i, char in enumerate(row)}
    KEYS = {"esc": 1, "backspace": 14, "tab": 15, "enter": 28, "ctrl": 29,
            "shift": 42, "alt": 56, "space": 57, "f11": 87, "f12": 88,
            "home": 102, "up": 103, "page_up": 104, "left": 105, "right": 106,
            "end": 107, "down": 108, "page_down": 109, "insert": 110,
            "delete": 111, "cmd": 125,
            **{f"f{n}": 58 + n for n in range(1, 11)}}
    BUTTONS = {"left": 0x110, "right": 0x111, "middle": 0x112}
    KEY, REL, REP = 1, 2, 20                 # event types
    X, Y, WHEEL = 0, 1, 8
    SET_TYPE, SET_KEY, SET_REL = 0x40045564, 0x40045565, 0x40045566
    SETUP, CREATE = 0x405C5503, 0x5501

    def __init__(self):
        from fcntl import ioctl              # not on Windows
        self.fd = os.open("/dev/uinput", os.O_WRONLY | os.O_NONBLOCK)
        for kind in (self.KEY, self.REL, self.REP):
            ioctl(self.fd, self.SET_TYPE, kind)
        for code in {*range(1, 89), *self.KEYS.values(),
                     *self.BUTTONS.values()}:
            ioctl(self.fd, self.SET_KEY, code)
        for code in (self.X, self.Y, self.WHEEL):
            ioctl(self.fd, self.SET_REL, code)
        ioctl(self.fd, self.SETUP, struct.pack(     # bus: virtual
            "HHHH80sI", 6, 0xC64, 0xC64, 1, b"C64 AIRMOUSE", 0))
        ioctl(self.fd, self.CREATE)
        try:                                 # ask the desktop for its layout
            from Xlib import display
            self.x11 = display.Display()
        except Exception:
            self.x11 = None

    def _find(self, char):
        """(shifted, key code) of a character, or None."""
        usual = {code for _, code in self.CHARS.values()}
        # Skip keypad keys and the like; 86 is < > on European keyboards.
        found = [(code - 8 == 86, index, code - 8)      # X counts from 8
                 for code, index in (self.x11.keysym_to_keycodes(ord(char))
                                     if self.x11 else ())
                 if index in (0, 1) and code - 8 in usual | {86}]
        return min(found)[1:] if found else self.CHARS.get(char)

    def shift_for(self, char):
        if char.isalpha():
            return None
        return bool((self._find(char) or (0,))[0])

    def _send(self, *events):
        for event in (*events, (0, 0, 0)):   # ends with a SYN
            os.write(self.fd, struct.pack("llHHi", 0, 0, *event))

    def key(self, name, down):
        code = (self.KEYS.get(name) if len(name) > 1
                else (self._find(name) or (0, None))[1])
        if code:
            self._send((self.KEY, code, int(down)))

    def move(self, dx, dy):
        self._send((self.REL, self.X, dx), (self.REL, self.Y, dy))

    def button(self, name, down):
        self._send((self.KEY, self.BUTTONS[name], int(down)))

    def scroll(self, dy):
        self._send((self.REL, self.WHEEL, dy))


class Keyboard:
    """Keeps track of what is held down on this computer."""
    def __init__(self, backend):
        self.out = backend
        self.mods = set()                    # modifiers that should be down
        self.real = set()                    # modifiers that are down
        self.held = {}                       # who holds it -> key name
        self.shift, self.shift_owner = None, None

    def sync(self):
        """Press and release modifiers until they are as they should be."""
        want = set(self.mods)
        if self.shift is not None:           # a character that needs its own
            want.discard("shift")
            if self.shift:
                want.add("shift")
        # New ones first: letting go of a lone Meta opens the start menu.
        for mod in sorted(want - self.real):
            self.out.key(mod, True)
        for mod in sorted(self.real - want):
            self.out.key(mod, False)
        self.real = want

    def press(self, owner, name, shift=None):
        """shift: whether Shift has to be down for this key; None = as it is."""
        self.release(owner)
        if len(name) == 1 and shift is None:
            shift = self.out.shift_for(name)
        self.shift, self.shift_owner = shift, owner
        self.sync()
        self.held[owner] = name
        self.out.key(name, True)

    def release(self, owner):
        name = self.held.pop(owner, None)
        if name is not None:
            self.out.key(name, False)
        if self.shift_owner == owner:
            self.shift = self.shift_owner = None
            self.sync()

    def tap(self, name, shift=None):
        self.press("tap", name, shift)
        time.sleep(TAP)
        self.release("tap")

    def release_all(self):
        for owner in list(self.held):
            self.release(owner)
        self.mods, self.shift = set(), None
        self.sync()


# --------------------------------------------------------------- connection
class Terminal:
    """Turns bytes from the C64 into tokens, and text into PETSCII/ASCII."""
    def __init__(self, sock):
        self.sock, self.petscii, self.buf = sock, False, bytearray()
        self.last_cr = False

    def _raw(self, timeout=None):
        if not self.buf:
            self.sock.settimeout(timeout)
            data = self.sock.recv(256)
            if not data:
                raise ConnectionError("hung up")
            self.buf += data
        return self.buf.pop(0)

    def byte(self, timeout=None):
        """Next data byte, with telnet negotiation removed."""
        while True:
            b = self._raw(timeout)
            if b != 0xFF:
                return b
            cmd = self._raw(timeout)
            if cmd < 240:                    # a bare 0xFF: the C64's pi key
                return cmd
            if cmd == 250:                   # subnegotiation, ends IAC SE
                prev = 0
                while True:
                    cur = self._raw(timeout)
                    if prev == 0xFF and cur == 240:
                        break
                    prev = cur
            elif 251 <= cmd <= 254:          # WILL / WONT / DO / DONT
                self._raw(timeout)

    def token(self):
        while True:
            b = self.byte()
            tok = self._petscii(b) if self.petscii else self._ascii(b)
            if tok:
                return tok

    @staticmethod
    def _petscii(b):
        if b in PETSCII_KEYS:
            return PETSCII_KEYS[b]
        if 0x41 <= b <= 0x5A:
            return chr(b + 32)               # unshifted = lowercase
        if 0x61 <= b <= 0x7A:
            return chr(b - 32)
        if 0xC1 <= b <= 0xDA:
            return chr(b - 128)
        if b == 0xA4:                        # Commodore key + @
            return "cmd"
        if b in CBM_LETTERS:                 # Commodore key + letter = Meta
            return "meta:" + CBM_LETTERS[b]
        if 0x20 <= b <= 0x5E:                # 0x5C, pound, becomes backslash
            return chr(b)
        if 1 <= b <= 26:
            return "ctrl:" + chr(b + 96)
        return None                          # colours, graphics, etc.

    def _ascii(self, b):
        after_cr, self.last_cr = self.last_cr, b == 0x0D
        if b == 0x0D or (b == 0x0A and not after_cr):
            return "enter"
        if b == 0x1B:
            return self._escape()
        if b in (0x08, 0x7F, 0x14):
            return "backspace"
        if b == 0x09:
            return "tab"
        if b == 0x5F:
            return PREFIX
        if 0x20 <= b < 0x7F:
            return chr(b)
        if 1 <= b <= 26 and b != 0x0A:
            return "ctrl:" + chr(b + 96)
        return None

    def _escape(self):
        try:
            if self.byte(0.2) not in b"[O":
                return "esc"
            seq = ""
            while len(seq) < 8:
                seq += chr(self.byte(0.2))
                if "@" <= seq[-1] <= "~":
                    return ANSI_KEYS.get(seq)
            return None
        except socket.timeout:
            return "esc"

    def send(self, text):
        out = bytearray()
        for ch in text:
            if ch == "\n":
                out += b"\r" if self.petscii else b"\r\n"
            elif ch == "←":
                out.append(0x5F)
            elif self.petscii and "a" <= ch <= "z":
                out.append(ord(ch) - 32)
            elif self.petscii and "A" <= ch <= "Z":
                out.append(ord(ch) + 128)
            else:
                out += ch.encode("ascii", "replace")
        self.sock.sendall(out)


class Session:
    """A terminal program: characters come in, nothing is known about keys."""
    def __init__(self, term, backend):
        self.term, self.out = term, backend
        self.kb = Keyboard(backend)
        self.mouse, self.speed = True, 5
        self.mods, self.holding = {}, False  # modifier -> locked?
        self.last_move, self.last_time, self.streak = None, 0.0, 0

    def run(self):
        self.term.send(HELP + "\n[MOUSE]\n")
        try:
            while self.handle(self.term.token()):
                pass
        finally:                             # never leave anything stuck down
            if self.holding:
                self.out.button("left", False)
            self.kb.release_all()

    def handle(self, tok):
        if tok == PREFIX:
            return self.command(self.term.token())
        if tok.startswith("ctrl:"):
            self.press(tok[5:], "ctrl")
        elif tok.startswith("meta:"):
            self.press(tok[5:], "cmd")
        elif tok == "cmd":
            self.tap_meta()
        elif self.mouse:
            self.mouse_key(tok)
        else:
            self.press(tok)
        return True

    def command(self, tok):
        k = tok.lower() if len(tok) == 1 else tok
        if k == PREFIX:
            self.mouse = not self.mouse
            self.term.send("\n[MOUSE]\n" if self.mouse else "\n[KEYBOARD]\n")
        elif k == "q":
            self.term.send("\nBye!\n")
            return False
        elif k == "?":
            self.term.send(HELP)
        elif k in (" ", "cmd"):
            self.tap_meta()
        elif k in PREFIX_MODS:
            mod = PREFIX_MODS[k]
            if mod not in self.mods:
                self.mods[mod] = False       # for the next key
            elif not self.mods[mod]:
                self.mods[mod] = True        # locked
            else:
                del self.mods[mod]
            self.sync_locked()
            self.show_mods()
        elif k in PREFIX_KEYS:
            self.press(PREFIX_KEYS[k])
        return True

    def tap_meta(self):
        self.mods.pop("cmd", None)           # it can't be tapped while down
        self.sync_locked()
        self.press("cmd")

    def show_mods(self):
        self.term.send("[%s]" % ("+".join(
            m + (" lock" if locked else "") for m, locked in self.mods.items())
            or "no mods"))

    def sync_locked(self):
        self.kb.mods = {m for m, locked in self.mods.items() if locked}
        self.kb.sync()

    def with_mods(self, action, *extra):
        self.kb.mods = {*self.mods, *extra}
        self.kb.sync()
        action()
        self.mods = {m: True for m, locked in self.mods.items() if locked}
        self.sync_locked()

    def press(self, tok, *extra):
        if len(tok) == 1 and tok.isupper():
            tok, extra = tok.lower(), (*extra, "shift")
        self.with_mods(lambda: self.kb.tap("space" if tok == " " else tok),
                       *extra)

    def mouse_key(self, tok):
        k = tok.lower() if len(tok) == 1 else tok
        if k in MOVES:
            now = time.monotonic()
            repeat = k == self.last_move and now - self.last_time < 0.15
            self.streak = self.streak + 1 if repeat else 0
            self.last_move, self.last_time = k, now
            step = max(1, round(SPEEDS[self.speed - 1]
                               * min(1 + self.streak / 5, 4)))
            dx, dy = MOVES[k]
            self.out.move(dx * step, dy * step)
        elif k in CLICKS:
            if self.holding:
                self.toggle_hold()
            self.with_mods(lambda: click(self.out, *CLICKS[k]))
        elif k == "h":
            self.toggle_hold()
        elif k in ("u", "n"):
            self.out.scroll(2 if k == "u" else -2)
        elif len(k) == 1 and k in "123456789":
            self.speed = int(k)
        elif k == "enter" or k == "esc" or (k[0] == "f" and k[1:].isdigit()):
            self.press(k)

    def toggle_hold(self):
        self.holding = not self.holding
        self.out.button("left", self.holding)
        self.term.send("[hold]" if self.holding else "[release]")


def click(out, button, count):
    for _ in range(count):
        out.button(button, True)
        time.sleep(TAP)
        out.button(button, False)
        time.sleep(TAP)


class KeySession:
    """airmouse.prg: every key press and release of the C64 comes in."""
    SETTLE = 0.12         # wait this long for the other half of CTRL + C=
    SILENCE, GONE = 2.5, 15
    BUTTONS = {"space": "left", "r": "right", "m": "middle"}

    def __init__(self, sock, backend, clock=time.monotonic):
        self.sock, self.out, self.clock = sock, backend, clock
        self.kb = Keyboard(backend)
        self.mouse, self.speed = True, 5
        self.down = {}                       # C64 key -> time it went down
        self.locked = set()                  # modifiers locked with <- C A S G
        self.alt = False
        self.meta_used = True                # no lone tap of C= to pass on
        self.fn = self.fn_used = False       # the left-arrow key
        self.buttons, self.drag = {}, False  # C64 key -> mouse button
        self.moving, self.move_start = {}, 0.0
        self.move_last, self.rest = 0.0, [0.0, 0.0]
        self.scrolling = None                # (key, amount, time of next)
        self.repeat = None                   # (key, time of next)
        self.quit = False

    # ------------------------------------------------------------ main loop
    def run(self):
        heard = told = self.clock()
        shown = None
        try:
            while not self.quit:
                self.sock.settimeout(0.01 if self.busy() else 0.1)
                try:
                    data = self.sock.recv(256)
                    if not data:
                        return
                    heard = self.clock()
                    self.feed(data)
                except socket.timeout:
                    pass
                self.tick()
                now = self.clock()
                if now - heard > self.GONE:
                    raise socket.timeout()
                if now - heard > self.SILENCE and self.down:
                    self.release_all()       # the network or the C64 hangs
                if self.status() != shown or now - told > 0.5:
                    shown, told = self.status(), now
                    self.sock.settimeout(5)
                    self.sock.sendall(bytes([shown]))
            self.sock.sendall(b"q")
        finally:
            self.release_all()

    def status(self):
        mods = self.logical_mods()
        return 0x80 | self.mouse | sum(
            bit for bit, on in ((2, "ctrl" in mods), (4, "alt" in mods),
                                (8, "shift" in mods), (16, "cmd" in mods)) if on)

    def busy(self):
        return bool(self.moving or self.scrolling or self.repeat
                    or not self.meta_used
                    or self.logical_mods() != self.kb.mods)

    def feed(self, data):
        for b in data:
            if 0x80 <= b <= 0xBF:
                self.key_down(b & 63)
            elif 0x40 <= b <= 0x7F:
                self.key_up(b & 63)

    # ------------------------------------------------------------ modifiers
    def is_down(self, name):
        return MATRIX.index(name) in self.down

    def shifted(self):
        # SHIFT LOCK is the left SHIFT's contact: it stays down until unlocked.
        return self.is_down("lshift") or self.is_down("rshift")

    def logical_mods(self):
        mods = set(self.locked)
        ctrl, cbm = self.is_down("ctrl"), self.is_down("cbm")
        if self.alt:
            mods.add("alt")
        elif ctrl:
            mods.add("ctrl")
        elif cbm:
            mods.add("cmd")
        if self.shifted():
            mods.add("shift")
        return mods

    def apply_mods(self):
        self.kb.mods = self.logical_mods()
        if "cmd" in self.kb.mods:
            self.meta_used = True            # its release ends the tap for us
        self.kb.sync()

    def mod_changed(self, name, down):
        ctrl, cbm = self.is_down("ctrl"), self.is_down("cbm")
        if ctrl and cbm:
            self.alt = True
            self.meta_used = True
        elif not ctrl and not cbm:
            self.alt = False
        if name == "cbm" and down and not self.alt:
            self.meta_used = False
        if name == "cbm" and not down and not self.meta_used:
            self.meta_used = True            # tapped: open the start menu
            self.kb.tap("cmd")
        # CTRL and C= rarely go down at the same moment: tick() applies one
        # that stays alone, and the next key press applies it at once.
        if name in ("ctrl", "cbm") and down and not self.alt:
            return
        self.apply_mods()

    # ------------------------------------------------------------ keys
    def key_down(self, i):
        self.down[i] = self.clock()
        name = MATRIX[i]
        if name in ("ctrl", "cbm", "lshift", "rshift"):
            return self.mod_changed(name, True)
        if name == PREFIX:
            if self.fn:                      # tapped twice
                self.fn, self.fn_used = False, True
                self.let_go()
                self.mouse = not self.mouse
            else:
                self.fn, self.fn_used = True, False
            return
        if self.fn:
            self.fn_used = True
            if not self.is_down(PREFIX):
                self.fn = False
            return self.command(i, name)
        self.apply_mods()
        mods = self.kb.mods - {"shift"}
        if not self.mouse:
            self.type(i, name)
        elif mods and len(name) == 1 and name.isalnum():
            self.type(i, name)               # a shortcut such as Ctrl+C
        else:
            self.mouse_down(i, name)

    def key_up(self, i):
        if self.down.pop(i, None) is None:
            return                           # was down before we connected
        name = MATRIX[i]
        if name in ("ctrl", "cbm", "lshift", "rshift"):
            return self.mod_changed(name, False)
        if name == PREFIX:
            if self.fn_used:                 # was held together with a key
                self.fn = False
            return
        if self.repeat and self.repeat[0] == i:
            self.repeat = None
        self.kb.release(i)
        self.moving.pop(i, None)
        if self.scrolling and self.scrolling[0] == i:
            self.scrolling = None
        button = self.buttons.pop(i, None)
        if button:
            self.out.button(button, False)

    def press(self, i, name, shift=None):
        self.kb.press(i, name, shift)
        if not self.out.repeats:
            self.repeat = (i, self.clock() + 0.45)

    def type(self, i, name):
        shifted = self.shifted()
        if name in SHIFTED:
            # Shift picks the C64 key's other half, so it is used up by that.
            name = SHIFTED[name] if shifted else name
            if len(name) > 1:
                return self.press(i, name, "shift" in self.locked)
        self.press(i, name)

    def command(self, i, name):
        if self.shifted():
            name = SHIFTED.get(name, name)
        if name == "q":
            self.quit = True
        elif name in PREFIX_MODS:
            self.locked ^= {PREFIX_MODS[name]}
            self.apply_mods()
        elif name in PREFIX_KEYS:
            name = PREFIX_KEYS[name]
            self.apply_mods()
            # SHIFT was needed to reach ! ( ) ', so it is not meant for these.
            self.press(i, name)

    # ------------------------------------------------------------ mouse
    def mouse_down(self, i, name):
        if name in ("right", "down") and self.shifted():
            name = SHIFTED[name]
        now = self.clock()
        if name in MOVES:
            if not self.moving:
                self.move_start, self.rest = now, [0.0, 0.0]
                self.move_last = now + 0.15
            self.moving[i] = MOVES[name]
            step = max(1, int(SPEEDS[self.speed - 1] / 4))
            self.out.move(*(d * step for d in MOVES[name]))
        elif name in self.BUTTONS:
            if self.drag:
                self.set_drag(False)
            self.buttons[i] = self.BUTTONS[name]
            self.out.button(self.buttons[i], True)
        elif name == "f":
            click(self.out, "left", 2)
        elif name == "h":
            self.set_drag(not self.drag)
        elif name in ("u", "n"):
            amount = 1 if name == "u" else -1
            self.out.scroll(amount)
            self.scrolling = (i, amount, now + 0.3)
        elif name in "123456789":
            self.speed = int(name)
        elif name in ("enter", "esc", "f1", "f3", "f5", "f7"):
            self.type(i, name)

    def set_drag(self, on):
        self.drag = on
        self.out.button("left", on)

    # ------------------------------------------------------------ time
    def tick(self):
        now = self.clock()
        if self.logical_mods() != self.kb.mods and all(
                now - self.down[i] >= self.SETTLE for i in self.down
                if MATRIX[i] in ("ctrl", "cbm")):
            self.apply_mods()
        if self.moving and now - self.move_start > 0.15:
            ramp = 1 + min(now - self.move_start - 0.15, 1.5) * 2
            pixels = SPEEDS[self.speed - 1] * 12 * ramp * (now - self.move_last)
            steps = []
            for axis in (0, 1):
                way = sum(move[axis] for move in self.moving.values())
                self.rest[axis] += max(-1, min(1, way)) * pixels
                steps.append(int(self.rest[axis]))
                self.rest[axis] -= steps[axis]
            if any(steps):
                self.out.move(*steps)
            self.move_last = now
        if self.scrolling and now >= self.scrolling[2]:
            i, amount, _ = self.scrolling
            self.out.scroll(amount)
            self.scrolling = (i, amount, now + 0.06)
        if self.repeat and now >= self.repeat[1]:
            self.out.key(self.kb.held[self.repeat[0]], True)
            self.repeat = (self.repeat[0], now + 0.035)

    def let_go(self):
        """Release keys and buttons, but keep the modifiers."""
        self.moving, self.scrolling, self.repeat = {}, None, None
        for i in list(self.kb.held):
            self.kb.release(i)
        for button in self.buttons.values():
            self.out.button(button, False)
        self.buttons = {}
        if self.drag:
            self.set_drag(False)

    def release_all(self):
        self.let_go()
        self.down, self.locked = {}, set()
        self.alt = self.fn = False
        self.meta_used = True
        self.kb.release_all()


# ------------------------------------------------------------------- server
class Server:
    def __init__(self, args, backend):
        self.args, self.backend = args, backend
        self.guard = threading.Lock()        # protects the fields below
        self.control = threading.Lock()      # held by the active session
        self.active = None
        self.fails, self.locked_until = 0, 0.0

    def login(self, term):
        """The session class to use, or None."""
        if self.args.telnet:                 # WILL ECHO, WILL SUPPRESS-GA
            term.sock.sendall(b"\xff\xfb\x01\xff\xfb\x03")
        # Capitals and digits read correctly in both character sets.
        term.sock.sendall(b"\r\nC64 REMOTE\r\nPRESS DEL (BACKSPACE): ")
        deadline = time.monotonic() + LOGIN_TIMEOUT

        def key():
            left = deadline - time.monotonic()
            if left <= 0:
                raise socket.timeout()
            return term.byte(left)

        while (b := key()) not in (0x14, 0x08, 0x7F, 0x02):
            pass
        if b == 0x02:                        # airmouse.prg
            pin = ""
            while (b := key()) != 0x0D and len(pin) < 32:
                pin += chr(b)
            good = self.check(pin) is None
            term.sock.sendall(b"\x06" if good else b"\x15")
            return KeySession if good else None
        term.petscii = b == 0x14
        if term.petscii:
            term.sock.sendall(b"\x0e\x93")   # lowercase charset, clear screen
        term.send(("PETSCII" if term.petscii else "ASCII") + " mode\nPIN: ")

        pin = ""
        while (b := key()) not in (0x0D, 0x0A):
            if b in (0x14, 0x08, 0x7F):
                if pin:
                    pin = pin[:-1]
                    term.sock.sendall(b"\x14" if term.petscii else b"\b \b")
            elif 0x30 <= b <= 0x39 and len(pin) < 32:
                pin += chr(b)
                term.send("*")
        term.last_cr = b == 0x0D

        verdict = self.check(pin)
        if verdict is None:
            return Session
        term.send(verdict)
        return None

    def check(self, pin):
        """None if the PIN is right, else what to say about it."""
        with self.guard:
            if time.monotonic() < self.locked_until:
                return "\nLocked. Try again in a minute.\n"
            if hmac.compare_digest(pin.encode(), self.args.pin.encode()):
                self.fails = 0
                return None
            self.fails += 1
            if self.fails >= MAX_FAILS:
                self.fails = 0
                self.locked_until = time.monotonic() + LOCKOUT
            return "\nWrong PIN.\n"

    def client(self, sock, addr):
        try:
            sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
            sock.setsockopt(socket.SOL_SOCKET, socket.SO_KEEPALIVE, 1)
            term = Terminal(sock)
            session = self.login(term)
            if not session:
                print(f"{addr}: login failed", flush=True)
                return
            # The newest login wins, so a crashed C64 can always reconnect.
            with self.guard:
                old, self.active = self.active, sock
            if old:
                try:
                    old.shutdown(socket.SHUT_RDWR)
                except OSError:
                    pass
            with self.control:
                print(f"{addr}: in control", flush=True)
                if session is KeySession:
                    KeySession(sock, self.backend).run()
                else:
                    session(term, self.backend).run()
        except OSError:                      # hang-ups and timeouts
            pass
        finally:
            with self.guard:
                if self.active is sock:
                    self.active = None
            sock.close()
            print(f"{addr}: disconnected", flush=True)

    def serve(self):
        with socket.create_server((self.args.host, self.args.port)) as srv:
            srv.settimeout(1)                # keeps Ctrl+C working on Windows
            if self.args.push:
                push(self.args)
            while True:
                try:
                    sock, (addr, _) = srv.accept()
                except socket.timeout:
                    continue
                if not (self.args.allow_public
                        or ipaddress.ip_address(addr).is_private):
                    print(f"{addr}: refused, not a local address", flush=True)
                    sock.close()
                    continue
                print(f"{addr}: connected", flush=True)
                threading.Thread(target=self.client, args=(sock, addr),
                                 daemon=True).start()


def push(args):
    """Load airmouse.prg into an Ultimate and run it, ready to connect."""
    try:
        with open(PRG, "rb") as f:
            prg = bytearray(f.read())
        at = prg.index(b"AIRMOUSE") + 8
        host = lan_ip(args.push) if args.host == "0.0.0.0" else args.host
        for text, size in ((host, 64), (str(args.port), 6), (args.pin, 33)):
            prg[at:at + size] = text.encode().ljust(size, b"\0")
            at += size
        request = urllib.request.Request(
            f"http://{args.push}/v1/runners:run_prg", bytes(prg),
            {"Content-Type": "application/octet-stream"})
        if args.push_password:
            request.add_header("X-Password", args.push_password)
        with urllib.request.urlopen(request, timeout=15):
            print(f"Started AIRMOUSE on the C64 at {args.push}.", flush=True)
    except (OSError, ValueError) as e:
        why = ("wrong or missing --push-password"
               if getattr(e, "code", None) == 403 else e)
        print(f"Couldn't start AIRMOUSE on {args.push}: {why}\nCopy "
              "airmouse.prg to the C64 and run it there instead.", flush=True)


def lan_ip(towards="192.0.2.1"):
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
        try:
            s.connect((towards, 9))          # picks a route; sends nothing
            return s.getsockname()[0]
        except OSError:
            return "<this computer's IP>"


def main():
    p = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    p.add_argument("--host", default="0.0.0.0", help="address to listen on")
    p.add_argument("--port", type=int, default=6400)
    p.add_argument("--pin", help="digits only, 4 or more (default: random)")
    p.add_argument("--push", metavar="C64-ADDRESS",
                   help="start airmouse.prg on this C64 Ultimate / Ultimate 64"
                        " (restarts the C64)")
    p.add_argument("--push-password", metavar="PASSWORD",
                   help="the Ultimate's network password, if it has one")
    p.add_argument("--telnet", action="store_true",
                   help="negotiate character mode, for real telnet clients")
    p.add_argument("--dry-run", action="store_true",
                   help="print actions instead of doing them")
    p.add_argument("--input", choices=("auto", "uinput", "desktop"),
                   default="auto",
                   help="how to press keys. uinput: Linux, also works in text"
                        " consoles and\non Wayland. auto: uinput if it is set"
                        " up, else desktop")
    p.add_argument("--allow-public", action="store_true",
                   help="accept non-LAN addresses (not recommended)")
    args = p.parse_args()

    if args.pin is None:
        args.pin = f"{secrets.randbelow(10**6):06d}"
    if not (args.pin.isascii() and args.pin.isdigit()
            and 4 <= len(args.pin) <= 32):
        p.error("--pin must be 4 to 32 digits")

    backend = DryRun() if args.dry_run else None
    if not backend and args.input != "desktop":
        try:
            backend = Uinput()
            print("Using uinput: text consoles and Wayland work too.")
        except (ImportError, OSError) as e:
            if args.input == "uinput":
                sys.exit(f"Can't use uinput: {e}\n"
                         "Try: sudo sh setup-uinput.sh   (Linux only)")
    if not backend:
        try:
            backend = Pynput()
        except Exception as e:
            sys.exit(f"Can't control this computer: {e}\n"
                     "Try: pip install pynput   (and run it from a desktop "
                     "session, not over SSH)")
        if os.environ.get("XDG_SESSION_TYPE") == "wayland":
            print("Warning: this is a Wayland session. Control will be "
                  "patchy or absent.\nTry: sudo sh setup-uinput.sh")

    host = lan_ip() if args.host == "0.0.0.0" else args.host
    print(f"On the C64:  run airmouse.prg, or ATDT {host}:{args.port}\n"
          f"PC address:  {host}   Port: {args.port}   PIN: {args.pin}\n"
          "Ctrl+C here to stop.", flush=True)
    try:
        Server(args, backend).serve()
    except KeyboardInterrupt:
        print("\nStopped.")


if __name__ == "__main__":
    main()

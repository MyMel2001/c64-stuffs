#!/usr/bin/env python3
"""
c64-airmouse - use a Commodore 64 as a keyboard + mouse for this computer.

    pip install pynput
    python c64remote.py                 # random PIN, port 6400
    python c64remote.py --pin 1234 --port 6464
    python c64remote.py --dry-run       # print actions, control nothing

On the C64, dial it from your terminal program:   ATDT 192.168.1.50:6400

Works with PETSCII and ASCII terminals (it asks you to press DEL to find out).
"<-" below is the C64's left-arrow key, top left of the keyboard.

  <- <-   switch between MOUSE and KEYBOARD mode
  <- ?    help          <- Q    disconnect

MOUSE MODE
  W A S D / cursor keys   move (Q E Z C = diagonals; repeats accelerate)
  1-9     speed           SPACE  left click      R  right click
  F       double click    M      middle click    H  hold/release (drag)
  U / N   scroll up/down  RETURN Enter key

KEYBOARD MODE: keys type as themselves, plus
  RUN/STOP  Escape        CLR    End             pound  backslash
  <- C A S G   Ctrl / Alt / Shift / GUI (Win/Cmd) for the next key; stackable
  <- E T       Escape / Tab
  <- up/down   Page Up / Page Down       <- DEL   forward delete
  <- 1..9 0    F1..F10     <- +  F11     <- *  F12
  <- ( ) ! ' - ^   types   { } | ` _ ~   (not on a C64 keyboard)

SECURITY: telnet is not encrypted, so the PIN and everything you type cross
the network in the clear. Use it on a home LAN; never port-forward it.
"""
import argparse
import hmac
import ipaddress
import os
import secrets
import socket
import sys
import threading
import time

PREFIX = "PREFIX"
SPEEDS = [1, 3, 6, 12, 20, 35, 60, 100, 200]
LOGIN_TIMEOUT = 60
MAX_FAILS, LOCKOUT = 5, 60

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
MOVES = {
    "w": (0, -1), "s": (0, 1), "a": (-1, 0), "d": (1, 0),
    "q": (-1, -1), "e": (1, -1), "z": (-1, 1), "c": (1, 1),
    "up": (0, -1), "down": (0, 1), "left": (-1, 0), "right": (1, 0),
}
CLICKS = {" ": ("left", 1), "r": ("right", 1), "m": ("middle", 1),
          "f": ("left", 2)}

HELP = """
←← mouse/keyboard  ←? help  ←Q quit

MOUSE: WASD/cursor move, QEZC diagonal
 1-9 speed   SPACE click   R right
 F double    M middle      H hold/drag
 U/N scroll  RETURN enter

KEYS: ←C ctrl  ←A alt  ←S shift  ←G gui
 ←E esc  ←T tab  ←1-0 F1-F10  ←+ F11
 ←* F12  ←DEL fwd del  ←up/dn pg
 ←( {  ←) }  ←! |  ←' `  ←- _  ←^ ~
"""


# ------------------------------------------------------------------ backends
class DryRun:
    """Prints what would happen."""
    def key(self, name, mods=()):
        print("key  ", "+".join([*mods, repr(name)]), flush=True)

    def move(self, dx, dy):
        print("move ", dx, dy, flush=True)

    def click(self, button, count, mods=()):
        print("click", "+".join([*mods, button]), f"x{count}", flush=True)

    def button(self, down):
        print("hold " if down else "release", "left", flush=True)

    def scroll(self, dy):
        print("scroll", dy, flush=True)


class Pynput:
    """Drives the real keyboard and mouse."""
    def __init__(self):
        from pynput import keyboard, mouse
        self.K, self.B = keyboard.Key, mouse.Button
        self.kb, self.ms = keyboard.Controller(), mouse.Controller()
        self.x11 = None
        if sys.platform.startswith("linux"):
            from Xlib import display
            from Xlib.ext import xtest       # installed along with pynput
            self.x11, self.xtest = display.Display(), xtest

    def _with_mods(self, mods, action):
        held = []
        try:
            for mod in mods:
                key = getattr(self.K, mod)
                self.kb.press(key)
                held.append(key)
            action()
        finally:
            for key in reversed(held):
                self.kb.release(key)

    def _x11_char(self, char, mods):
        """Type via XTEST. On X11 pynput sends characters as synthetic
        events, which xterm and window-manager shortcuts ignore."""
        # For ASCII, the X keysym is the character code. Index 1 = shifted.
        found = [(index, code) for code, index
                 in self.x11.keysym_to_keycodes(ord(char)) if index in (0, 1)]
        if not found:
            return False                     # not on this keyboard layout
        index, code = min(found)
        if index == 1 and "shift" not in mods:
            mods = [*mods, "shift"]

        def tap():
            self.xtest.fake_input(self.x11, 2, code)     # KeyPress
            self.xtest.fake_input(self.x11, 3, code)     # KeyRelease
            self.x11.sync()
        self._with_mods(mods, tap)
        return True

    def key(self, name, mods=()):
        if self.x11 and len(name) == 1 and self._x11_char(name, mods):
            return
        key = name if len(name) == 1 else getattr(self.K, name, None)
        if key is None:                      # e.g. no Insert key on macOS
            return
        self._with_mods(mods, lambda: self.kb.tap(key))

    def move(self, dx, dy):
        self.ms.move(dx, dy)

    def click(self, button, count, mods=()):
        self._with_mods(
            mods, lambda: self.ms.click(getattr(self.B, button), count))

    def button(self, down):
        (self.ms.press if down else self.ms.release)(self.B.left)

    def scroll(self, dy):
        self.ms.scroll(0, dy)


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
        if 0x20 <= b <= 0x5E:                # 0x5C, pound, becomes backslash
            return chr(b)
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
    def __init__(self, term, backend):
        self.term, self.out = term, backend
        self.mouse, self.speed = True, 5
        self.mods, self.holding = [], False
        self.last_move, self.last_time, self.streak = None, 0.0, 0

    def run(self):
        self.term.send(HELP + "\n[MOUSE]\n")
        try:
            while self.handle(self.term.token()):
                pass
        finally:
            if self.holding:                 # never leave a button stuck down
                self.out.button(False)

    def handle(self, tok):
        if tok == PREFIX:
            return self.command(self.term.token())
        if tok.startswith("ctrl:"):
            self.press(tok[5:], extra="ctrl")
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
        elif k in PREFIX_MODS:
            mod = PREFIX_MODS[k]
            if mod in self.mods:             # press again to cancel
                self.mods.remove(mod)
            else:
                self.mods.append(mod)
            self.term.send(f"[{'+'.join(self.mods) or 'no mods'}]")
        elif k in PREFIX_KEYS:
            self.press(PREFIX_KEYS[k])
        return True

    def take_mods(self):
        mods, self.mods = self.mods, []
        return mods

    def press(self, tok, extra=None):
        mods = self.take_mods()
        if extra and extra not in mods:
            mods.append(extra)
        if mods and len(tok) == 1 and tok.isupper():
            tok = tok.lower()                # Ctrl+C typed with shift held
            if "shift" not in mods:
                mods.append("shift")
        elif mods == ["shift"] and tok.isalpha() and len(tok) == 1:
            tok, mods = tok.upper(), []
        self.out.key(tok, mods)

    def mouse_key(self, tok):
        k = tok.lower() if len(tok) == 1 else tok
        if k in MOVES:
            now = time.monotonic()
            repeat = k == self.last_move and now - self.last_time < 0.15
            self.streak = self.streak + 1 if repeat else 0
            self.last_move, self.last_time = k, now
            step = round(SPEEDS[self.speed - 1] * min(1 + self.streak / 5, 4))
            dx, dy = MOVES[k]
            self.out.move(dx * step, dy * step)
        elif k in CLICKS:
            if self.holding:
                self.toggle_hold()
            self.out.click(*CLICKS[k], self.take_mods())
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
        self.out.button(self.holding)
        self.term.send("[hold]" if self.holding else "[release]")


# ------------------------------------------------------------------- server
class Server:
    def __init__(self, args, backend):
        self.args, self.backend = args, backend
        self.guard = threading.Lock()        # protects the fields below
        self.control = threading.Lock()      # held by the active session
        self.active = None
        self.fails, self.locked_until = 0, 0.0

    def login(self, term):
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

        while (b := key()) not in (0x14, 0x08, 0x7F):
            pass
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

        with self.guard:
            if time.monotonic() < self.locked_until:
                verdict = "\nLocked. Try again in a minute.\n"
            elif hmac.compare_digest(pin, self.args.pin):
                self.fails = 0
                return True
            else:
                self.fails += 1
                if self.fails >= MAX_FAILS:
                    self.fails = 0
                    self.locked_until = time.monotonic() + LOCKOUT
                verdict = "\nWrong PIN.\n"
        term.send(verdict)
        return False

    def client(self, sock, addr):
        try:
            sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
            sock.setsockopt(socket.SOL_SOCKET, socket.SO_KEEPALIVE, 1)
            term = Terminal(sock)
            if not self.login(term):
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
                Session(term, self.backend).run()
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


def lan_ip():
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
        try:
            s.connect(("192.0.2.1", 9))      # picks a route; sends nothing
            return s.getsockname()[0]
        except OSError:
            return "<this computer's IP>"


def main():
    p = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    p.add_argument("--host", default="0.0.0.0", help="address to listen on")
    p.add_argument("--port", type=int, default=6400)
    p.add_argument("--pin", help="digits only, 4 or more (default: random)")
    p.add_argument("--telnet", action="store_true",
                   help="negotiate character mode, for real telnet clients")
    p.add_argument("--dry-run", action="store_true",
                   help="print actions instead of doing them")
    p.add_argument("--allow-public", action="store_true",
                   help="accept non-LAN addresses (not recommended)")
    args = p.parse_args()

    if args.pin is None:
        args.pin = f"{secrets.randbelow(10**6):06d}"
    if not (args.pin.isascii() and args.pin.isdigit()
            and 4 <= len(args.pin) <= 32):
        p.error("--pin must be 4 to 32 digits")

    if args.dry_run:
        backend = DryRun()
    else:
        try:
            backend = Pynput()
        except Exception as e:
            sys.exit(f"Can't control this computer: {e}\n"
                     "Try: pip install pynput   (and run it from a desktop "
                     "session, not over SSH)")
        if os.environ.get("XDG_SESSION_TYPE") == "wayland":
            print("Warning: this is a Wayland session. Control will be "
                  "patchy or absent; log in with X11/Xorg instead.")

    host = lan_ip() if args.host == "0.0.0.0" else args.host
    print(f"On the C64:  ATDT {host}:{args.port}\nPIN:         {args.pin}\n"
          "Ctrl+C here to stop.", flush=True)
    try:
        Server(args, backend).serve()
    except KeyboardInterrupt:
        print("\nStopped.")


if __name__ == "__main__":
    main()

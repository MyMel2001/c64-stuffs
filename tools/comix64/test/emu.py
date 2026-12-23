#!/usr/bin/env python3
"""Drive comix64 in VICE through the remote monitor.

emu.py start [disk]      boot a copy of the disk headless, in warp
emu.py type "ls" [...]   type each argument followed by RETURN, then show screen
emu.py keys "\\x0fabc"    type raw keys (python escapes), no RETURN
emu.py screen            show the screen
emu.py wait TEXT [secs]  wait until TEXT is on screen
emu.py stop
"""
import codecs, json, os, re, shutil, signal, socket, subprocess, sys, tempfile, threading, time

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VICE = os.environ.get("VICE_BIN", "/Applications/vice-arm64-gtk3-3.10/bin")
STATE = os.path.join(tempfile.gettempdir(), "comix64-emu")
PORT = 6511
SOCK = STATE + ".sock"
conn = None

def direct(*cmds):
    """VICE only takes one monitor connection, so the daemon owns it"""
    global conn
    if conn is None:
        conn = socket.create_connection(("127.0.0.1", PORT), timeout=10)
    out = []
    for c in cmds:
        conn.setblocking(False)         # drop anything left from the last resume
        try:
            while conn.recv(65536): pass
        except BlockingIOError:
            pass
        conn.settimeout(10)
        conn.sendall(c.encode() + b"\n")
        want = b">C:" + c.split()[1].encode() if c.startswith("m ") else b"(C:"
        buf = b""
        while want not in buf or not re.search(rb"\(C:\$[0-9a-f]{4}\) $", buf):
            d = conn.recv(65536)
            if not d: raise OSError("monitor closed")
            buf += d
        out.append(buf[buf.index(want):].decode("latin1"))
    conn.sendall(b"x\n")
    time.sleep(0.05)
    return out

def monitor(*cmds):
    c = socket.socket(socket.AF_UNIX)
    c.settimeout(30)
    c.connect(SOCK)
    c.sendall(json.dumps(cmds).encode())
    c.shutdown(socket.SHUT_WR)
    buf = b""
    while True:
        d = c.recv(65536)
        if not d: break
        buf += d
    c.close()
    return json.loads(buf)

def drain(fd):
    """keep VICE's terminal from filling up"""
    try:
        while os.read(fd, 65536): pass
    except OSError:
        pass

def serve(tty=None):
    if tty: threading.Thread(target=drain, args=(int(tty),), daemon=True).start()
    for _ in range(60):
        time.sleep(0.5)
        try:
            direct("r")
            break
        except OSError:
            globals()["conn"] = None
    srv = socket.socket(socket.AF_UNIX)
    if os.path.exists(SOCK): os.unlink(SOCK)
    srv.bind(SOCK)
    srv.listen(4)
    while True:
        c, _ = srv.accept()
        buf = b""
        while True:
            d = c.recv(65536)
            if not d: break
            buf += d
        c.sendall(json.dumps(direct(*json.loads(buf))).encode())
        c.close()

def glyph(c):
    c &= 127
    if c == 0: return "@"
    if 1 <= c <= 26: return chr(96 + c)
    if 65 <= c <= 90: return chr(c)
    if 32 <= c < 64: return chr(c)
    return {27: "[", 28: "\\", 29: "]", 30: "^", 93: "|", 100: "_", 115: "{", 107: "}"}.get(c, "#")

def screen():
    data = []
    for line in monitor("m 0400 07e7")[0].splitlines():
        m = re.search(r">C:[0-9a-f]{4}  (.*)", line)
        if m: data += [int(x, 16) for x in m.group(1)[:50].split()]     # not the ascii column
    rows = ["".join(glyph(c) for c in data[i:i + 40]).rstrip() for i in range(0, 1000, 40)]
    while rows and not rows[-1]: rows.pop()
    return "\n".join(rows)

def pet(ch):
    o = ord(ch)
    if "a" <= ch <= "z": return o - 32
    if "A" <= ch <= "Z": return o + 128
    if ch == "\n": return 13
    return {"{": 133, "}": 134, "|": 221, "_": 164, "\\": 92}.get(ch, o)

def keys(text):
    codes = [pet(c) for c in text]
    for i in range(0, len(codes), 60):
        monitor("keybuf " + "".join("\\x%02x" % c for c in codes[i:i + 60]))
        time.sleep(0.15)

def wait(text, secs=60):
    end = time.time() + secs
    while time.time() < end:
        s = screen()
        if text in s: return True
        time.sleep(0.4)
    return False

def settle(secs=90):
    """wait until the shell prompt (with its cursor) is the last line"""
    end = time.time() + secs
    last = None
    while time.time() < end:
        time.sleep(0.5)
        s = screen()
        if s == last and re.search(r"root@c64:[^$]*\$ *#?$", s): return s
        last = s
    return screen()

def stop():
    try:
        pids = open(STATE + ".pid").read().split()
    except OSError:
        return
    for pid in pids:
        try:
            os.killpg(int(pid), signal.SIGKILL)
        except (OSError, ValueError):
            pass
    os.unlink(STATE + ".pid")
    if os.path.exists(SOCK): os.unlink(SOCK)

def start(disk=None, extra=()):
    stop()
    copy = STATE + ".d64"
    shutil.copy(disk or os.path.join(HERE, "comix64.d64"), copy)
    log = open(STATE + ".log", "w")
    env = dict(os.environ)
    if sys.platform != "darwin":        # the SDL build needs these to run without a window
        env.setdefault("SDL_VIDEODRIVER", "dummy")
        env.setdefault("SDL_AUDIODRIVER", "dummy")
    master, tty = os.openpty()          # VICE 3.10 on Linux crashes if its output is not a terminal
    p = subprocess.Popen([os.path.join(VICE, "x64sc"), "-default", "-console", "-warp",
                          "-sounddev", "dummy", "+confirmonexit",
                          "-remotemonitor", "-remotemonitoraddress", "ip4://127.0.0.1:%d" % PORT,
                          *extra, "-autostart", copy],
                         stdout=tty, stderr=tty, stdin=subprocess.DEVNULL, start_new_session=True, env=env)
    os.close(tty)
    d = subprocess.Popen([sys.executable, os.path.abspath(__file__), "serve", str(master)], stdout=log, stderr=log,
                         stdin=subprocess.DEVNULL, start_new_session=True, pass_fds=(master,))
    os.close(master)
    open(STATE + ".pid", "w").write("%d %d" % (p.pid, d.pid))
    for _ in range(60):
        time.sleep(0.5)
        try:
            monitor("r")
            return
        except (OSError, ValueError):
            if p.poll() is not None: break
    sys.exit("VICE did not start, see " + STATE + ".log")

if __name__ == "__main__":
    cmd, args = sys.argv[1], sys.argv[2:]
    if cmd == "start":
        start(*args)
        print(settle(120))
    elif cmd == "type":
        for a in args:
            keys(a + "\n")
            print("=== " + a)
            print(settle())
    elif cmd == "keys":
        keys(codecs.decode(args[0], "unicode_escape"))
        time.sleep(1.5)
        print(screen())
    elif cmd == "screen":
        print(screen())
    elif cmd == "wait":
        ok = wait(args[0], float(args[1]) if len(args) > 1 else 60)
        print(screen())
        sys.exit(0 if ok else 1)
    elif cmd == "serve":
        serve(*args)
    elif cmd == "stop":
        stop()

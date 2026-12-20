#!/usr/bin/env python3
"""A fake Hayes modem + telnet host with YMODEM, for testing telnet in VICE."""
import socket, sys, time

def crc16(data):
    c = 0
    for b in data:
        c ^= b << 8
        for _ in range(8):
            c = ((c << 1) ^ 0x1021 if c & 0x8000 else c << 1) & 0xffff
    return c

def log(*a):
    print(*a, flush=True)

srv = socket.socket()
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("127.0.0.1", 25232)); srv.listen(1)
log("listening")
first = b""
while not first:                # the C64 toggles DTR at reset: skip empty calls
    conn, _ = srv.accept()
    first = conn.recv(1)

def get(n=1, timeout=300):
    global first
    conn.settimeout(timeout)
    out, first = first, b""
    while len(out) < n:
        d = conn.recv(1)
        if not d: raise EOFError
        out += d
    return out

def send(b, escape=True):
    conn.sendall(b.replace(b"\xff", b"\xff\xff") if escape else b)

def line():
    s = b""
    while True:
        c = get()
        if c == b"\xff":
            log("iac reply", get(2)); continue
        if c == b"\r": return s
        if c != b"\n": s += c

def expect(*want):
    while True:
        c = get()
        if c in want: return c
        log("ignored", c)

def block(seq, data, size):
    head = (b"\x02" if size == 1024 else b"\x01") + bytes([seq & 255, 255 - (seq & 255)])
    data = data.ljust(size, b"\x1a" if seq else b"\0")
    return head + data + crc16(data).to_bytes(2, "big")

def sb(name, data, size):
    expect(b"C")
    send(block(0, name + b"\0" + str(len(data)).encode(), 128)); expect(b"\x06"); expect(b"C")
    for i in range(0, len(data), size):
        for attempt in range(3):
            send(block(i // size + 1, data[i:i + size], size))
            r = expect(b"\x06", b"\x15")
            log("block", i // size + 1, "ack" if r == b"\x06" else "NAK")
            if r == b"\x06": break
    send(b"\x04"); expect(b"\x15"); send(b"\x04"); expect(b"\x06"); expect(b"C")
    send(block(0, b"", 128)); expect(b"\x06")
    log("sb done")

def rb():
    def packet():
        h = get()
        while h in (b"\n", b"\r"): h = get()
        if h == b"\x04": return None
        assert h in (b"\x01", b"\x02"), h
        n = 128 if h == b"\x01" else 1024
        def raw(k):
            out = b""
            while len(out) < k:
                c = get()
                if c == b"\xff": get()      # telnet doubles 255
                out += c
            return out
        p = raw(n + 4)
        assert crc16(p[2:-2]) == int.from_bytes(p[-2:], "big"), "bad crc"
        return p[2:-2]
    while True:                         # like rb: keep asking until the sender starts
        send(b"C")
        conn.settimeout(1)
        try:
            h = conn.recv(1, socket.MSG_PEEK)
        except socket.timeout:
            continue
        if h in (b"\n", b"\r"): conn.recv(1); continue
        break
    head = packet()
    name, rest = head.split(b"\0", 1)
    size = int(rest.split(b"\0")[0].split()[0])
    send(b"\x06"); send(b"C")
    data = b""
    while True:
        p = packet()
        if p is None: break
        data += p; send(b"\x06")
    send(b"\x06"); send(b"C"); packet(); send(b"\x06")
    log("rb got", name, size, data[:size])

log("dial", line())
send(b"CONNECT\r\n\xff\xfd\x18\xff\xfb\x01", escape=False)
send(b"\x1b[2J\x1b[1;32mHello from the Test Host\x1b[0m\r\nlogin: ")
while True:
    cmd = line()
    log("command", cmd)
    send(b"\r\n")
    if cmd == b"sb":
        send(b"sending...\r\n")
        sb(b"Remote.txt", b"Line One from afar\r\nLine Two\r\n" * 3, 128)
    elif cmd == b"sbk":
        sb(b"big.bin", bytes(range(256)) * 4 + b"tail", 1024)
    elif cmd == b"rb":
        rb()
    elif cmd == b"flood":               # more than the C64's buffer in one go
        send(b"".join(b"%03d " % i for i in range(150)) + b"END\r\n")
    elif cmd == b"bye":
        break
    else:
        send(b"you said " + cmd + b"\r\n$ ")
log("closed")

#!/usr/bin/env python3
"""Headless VICE test harness for DEMOOD.

Runs a PRG in x64sc until the program reaches a hook label, then takes a
screenshot and/or saves memory ranges, and stops the emulator.  Initial state
(player position, test scripts, ...) is injected by patching bytes of the PRG
at label addresses, so no emulator scripting beyond one checkpoint is needed.

  from vtest import run, Labels
"""
import os
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)


class Labels(dict):
    def __init__(self, path):
        super().__init__()
        with open(path) as f:
            for line in f:
                parts = [p.strip() for p in line.split(",")]
                if len(parts) >= 2 and parts[1].startswith("0x"):
                    self[parts[0]] = int(parts[1], 16)


def run(prg, labels, hook, shot=None, dumps=(), patches=None, timeout=60, extra=()):
    """dumps: list of (label_or_addr, length, outfile). patches: {label_or_addr: bytes}.
    Returns a dict of outfile -> bytes (without the 2 byte address header)."""
    env = dict(os.environ)
    env.setdefault("SDL_VIDEODRIVER", "x11")
    env["SDL_AUDIODRIVER"] = "dummy"

    def addr(x):
        return labels[x] if isinstance(x, str) else x

    data = bytearray(open(prg, "rb").read())
    load = data[0] | (data[1] << 8)
    for key, val in (patches or {}).items():
        a = addr(key) - load + 2
        data[a:a + len(val)] = bytes(val)
    work = tempfile.mkdtemp(prefix="vtest")
    prgp = os.path.join(work, "t.prg")
    with open(prgp, "wb") as f:
        f.write(data)
    cmds = []
    outs = []
    n = 0

    def add(cmd):
        nonlocal n
        n += 1
        cmds.append("break %04x" % addr(hook))
        cmds.append('command %d "%s"' % (n, cmd))

    if shot:
        add('screenshot \\"%s\\" 2' % shot)
        outs.append(shot)
    dumpfiles = []
    for (a, ln, out) in dumps:
        a = addr(a)
        add('save \\"%s\\" 0 %04x %04x' % (out, a, a + ln - 1))
        outs.append(out)
        dumpfiles.append(out)
    mon = os.path.join(work, "mon.txt")
    with open(mon, "w") as f:
        f.write("\n".join(cmds) + "\n")
    for o in outs:
        if os.path.exists(o):
            os.remove(o)
    args = ["x64sc", "+logcolorize", "-warp", "+sound", "-moncommands", mon,
            "-autostartprgmode", "1", "-autostart", prgp] + list(extra)
    p = subprocess.Popen(args, env=env, stdin=subprocess.DEVNULL,
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    t0 = time.time()
    ok = False
    try:
        while time.time() - t0 < timeout:
            if all(os.path.exists(o) for o in outs):
                time.sleep(0.6)
                ok = True
                break
            if p.poll() is not None:
                break
            time.sleep(0.2)
    finally:
        if p.poll() is None:
            p.terminate()
            try:
                p.wait(5)
            except subprocess.TimeoutExpired:
                p.kill()
    if not ok:
        raise RuntimeError("vtest: hook never reached (timeout) for %s" % hook)
    res = {}
    for o in dumpfiles:
        res[o] = open(o, "rb").read()[2:]
    return res


if __name__ == "__main__":
    lab = Labels(os.path.join(ROOT, "gen", "labels.txt"))
    out = sys.argv[1] if len(sys.argv) > 1 else "/tmp/demood.png"
    r = run(os.path.join(ROOT, "gen", "demood.prg"), lab, "testhook", shot=out,
            dumps=[("ZHH", 40, out + ".zhh")] if "ZHH" in lab else [])
    print("ok", out)


def stopwatch(prg, labels, hook, patches=None, timeout=40):
    """Cycle counter (monitor stopwatch) when the hook is reached."""
    env = dict(os.environ)
    env.setdefault("SDL_VIDEODRIVER", "x11")
    env["SDL_AUDIODRIVER"] = "dummy"
    a = labels[hook] if isinstance(hook, str) else hook
    data = bytearray(open(prg, "rb").read())
    load = data[0] | (data[1] << 8)
    for key, val in (patches or {}).items():
        k = labels[key] if isinstance(key, str) else key
        data[k - load + 2:k - load + 2 + len(val)] = bytes(val)
    work = tempfile.mkdtemp(prefix="vtest")
    prgp = os.path.join(work, "t.prg")
    open(prgp, "wb").write(data)
    mon = os.path.join(work, "mon.txt")
    open(mon, "w").write('break %04x\ncommand 1 "registers"\n' % a)
    log = os.path.join(work, "mon.log")
    p = subprocess.Popen(["x64sc", "+logcolorize", "-warp", "+sound", "-moncommands", mon,
                          "-monlog", "-monlogname", log, "-autostartprgmode", "1",
                          "-autostart", prgp], env=env, stdin=subprocess.DEVNULL,
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    time.sleep(4.0)
    p.terminate()
    try:
        p.wait(5)
    except subprocess.TimeoutExpired:
        p.kill()
    val = None
    if os.path.exists(log):
        for line in open(log).read().splitlines():
            if line.startswith(".;%04x" % a):
                val = int(line.split()[-1])
    if val is None:
        raise RuntimeError("stopwatch: hook not reached")
    return val

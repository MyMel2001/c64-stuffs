#!/usr/bin/env python3
"""Run DEMOOD headless with a scripted input and grab a screenshot at the end.

  python3 tools/play.py out.png "30:f" "10:r" ...   (frames:keys)  keys: f b l r q e s(fire) u(use)
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from vtest import run, Labels

KEYS = {"f": 1, "b": 2, "l": 4, "r": 8, "q": 16, "e": 32, "s": 64, "u": 128}


def script(items):
    out = bytearray()
    for it in items:
        n, _, k = it.partition(":")
        v = 0
        w = 0
        for ch in k:
            if ch.isdigit():
                w = int(ch)
            else:
                v |= KEYS[ch]
        out += bytes((int(n), v, w))
    out.append(0)
    return bytes(out)


def play(out, items, level=0, skill=3, pos=None, dumps=(), prg=None, hook="testhook", extra_patches=None, timeout=90):
    lab = Labels(os.path.join(ROOT, "gen", "labels.txt"))
    patches = {"tsdata": script(items), "testflag": b"\x01", "devlevel": bytes([level]),
               "devskill": bytes([skill])}
    if pos:
        patches["devx"] = bytes([pos[0] * 2 + 1])
        patches["devy"] = bytes([pos[1] * 2 + 1])
        a = pos[2] * 256 if len(pos) == 3 and pos[2] < 4 else (pos[2] if len(pos) == 3 else 0)
        patches["devang"] = bytes([a & 255, a >> 8])
    patches.update(extra_patches or {})
    return run(prg or os.path.join(ROOT, "gen", "demood.prg"), lab, hook, shot=out, dumps=list(dumps),
               patches=patches, timeout=timeout)


if __name__ == "__main__":
    play(sys.argv[1], sys.argv[2:])
    print("ok", sys.argv[1])


def lab(name):
    return Labels(os.path.join(ROOT, "gen", "labels.txt"))[name]


def inspect(items, level=0, skill=3, pos=None, extra_patches=None, shot="/tmp/claude-1000/s/781053193644/scratchpad/i.png", extra_dumps=()):
    L = Labels(os.path.join(ROOT, "gen", "labels.txt"))
    dumps = [(0xEC20, 40, shot + ".spr"), (0xED00, 48 * 18, shot + ".ent")] + list(extra_dumps)
    res = play(shot, items, level=level, skill=skill, pos=pos, dumps=dumps, extra_patches=extra_patches)
    spr = res[shot + ".spr"]
    ent = res[shot + ".ent"]
    print("SPX", list(spr[0:8]), "SPY", list(spr[8:16]), "SPP", list(spr[16:24]), "SPC", list(spr[24:32]))
    print("MSB %02x EN %02x XE %02x YE %02x PRI %02x" % tuple(spr[32:37]))
    names = ["ET", "EXL", "EXH", "EYL", "EYH", "EHP", "EST", "ETM", "EVX", "EVY", "EFR", "EAU", "EFL", "EFH", "ERL", "ERH", "ECOL", "EHH"]
    arrs = {n: ent[i * 48:(i + 1) * 48] for i, n in enumerate(names)}
    return res, arrs

#!/usr/bin/env python3
"""DEMOOD sprite art, drawn procedurally.

Sprites are hardware multicolour sprites: 12 x 21 pixels per block (each pixel is
2 screen pixels wide).  Pixel values:  0 transparent, 1 body (the sprite's own colour),
2 shared colour A (dark outline / shadow), 3 shared colour B (highlight, yellow).

"Tall" families (people, demons) are drawn on a 12 x 42 canvas.  For each frame
three blocks are produced:  [S] a 12 x 21 reduction, [top] and [bottom] halves of the
full canvas.  "Small" families are a single 12 x 21 block per frame.
"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
GEN = os.path.join(os.path.dirname(HERE), "gen")

import spec

FIRSTBLK = 48          # sprite block of $4C00 (VIC bank 1)
SHARED_A = 11          # dark grey
SHARED_B = 7           # yellow


class Canvas:
    def __init__(self, h):
        self.w = 12
        self.h = h
        self.p = [[0] * 12 for _ in range(h)]

    def put(self, mx, y, c):
        if 0 <= mx < 12 and 0 <= y < self.h:
            self.p[y][mx] = c

    def ell(self, cx, cy, rx, ry, c, hl=True):
        """Ellipse in screen-pixel x (0..24) and line y coordinates."""
        for y in range(self.h):
            for mx in range(12):
                sx = 2 * mx + 1
                nx = (sx - cx) / rx
                ny = (y + 0.5 - cy) / ry
                d = nx * nx + ny * ny
                if d <= 1.0:
                    v = c
                    if hl and c == 1:
                        k = nx * 0.7 + ny * 0.7
                        if k < -0.55 and (mx + y) % 2 == 0:
                            v = 3
                        elif k > 0.5 and (mx + y) % 2 == 0:
                            v = 2
                    self.p[y][mx] = v

    def rect(self, x0, y0, x1, y1, c):
        """Screen-pixel x range [x0,x1), line range [y0,y1)."""
        for y in range(int(y0), int(y1)):
            for mx in range(12):
                sx = 2 * mx + 1
                if x0 <= sx < x1:
                    self.put(mx, y, c)

    def line(self, x0, y0, x1, y1, c, w=1.2):
        n = int(max(abs(x1 - x0) / 2, abs(y1 - y0), 1) * 3)
        for i in range(n + 1):
            t = i / n
            x = x0 + (x1 - x0) * t
            y = y0 + (y1 - y0) * t
            for yy in range(self.h):
                for mx in range(12):
                    sx = 2 * mx + 1
                    if abs(sx - x) < w * 1.2 and abs(yy + 0.5 - y) < w * 0.7:
                        self.p[yy][mx] = c

    def dots(self, pts, c):
        for (mx, y) in pts:
            self.put(mx, y, c)

    def outline(self):
        src = [r[:] for r in self.p]
        for y in range(self.h):
            for mx in range(12):
                if src[y][mx] == 0:
                    for (dx, dy) in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        yy, xx = y + dy, mx + dx
                        if 0 <= yy < self.h and 0 <= xx < 12 and src[yy][xx] not in (0,):
                            self.p[y][mx] = 2
                            break

    def mirror_check(self):
        return self.p


# ----------------------------------------------------------------------------
# tall families
# ----------------------------------------------------------------------------
def human(cv, fr):
    """Soldier-like husk: helmet, body, gun."""
    lean = {3: 2, 4: 6}.get(fr, 0)
    step = 3 if fr == 1 else 0
    if fr == 5:
        cv.ell(12, 38.5, 11, 3.2, 1)
        cv.ell(18, 37.5, 3, 2.4, 3)
        cv.rect(2, 40, 22, 42, 2)
        return
    if fr == 4:
        cv.ell(10, 32, 5, 5, 1)
        cv.ell(14, 37, 10, 4, 1)
        cv.rect(6, 33, 14, 40, 1)
        cv.dots([(4, 30), (5, 31)], 3)
        return
    # legs
    lx = 8 - (step if fr == 1 else 0)
    rx = 16 + (step if fr == 1 else 0)
    cv.rect(lx - 3, 28, lx + 3, 40, 1)
    cv.rect(rx - 3, 28, rx + 3, 40, 1)
    cv.rect(lx - 4, 38, lx + 3, 42, 2)
    cv.rect(rx - 3, 38, rx + 4, 42, 2)
    # torso
    cv.ell(12 + lean, 21, 8, 8.5, 1)
    cv.rect(8 + lean, 16, 16 + lean, 19, 3)
    # head + helmet
    cv.ell(12 + lean, 8, 5, 5.5, 1)
    cv.rect(7 + lean, 4, 17 + lean, 8, 2)
    cv.rect(9 + lean, 9, 15 + lean, 11, 3)
    # arms and gun
    if fr == 2:
        cv.line(17, 17, 21, 10, 1, 1.4)
        cv.rect(19, 4, 23, 12, 2)
        cv.rect(20, 1, 22, 5, 3)
    else:
        cv.line(17, 17, 20, 25, 1, 1.4)
        cv.rect(18, 21, 23, 29, 2)
    cv.line(7, 17, 5, 26, 1, 1.4)


def cinder(cv, fr):
    """Spiny imp."""
    lean = {3: 2, 4: 6}.get(fr, 0)
    if fr == 5:
        cv.ell(12, 38.5, 10, 3.2, 1)
        cv.dots([(3, 36), (6, 35), (8, 36)], 3)
        cv.rect(2, 40, 22, 42, 2)
        return
    if fr == 4:
        cv.ell(10, 31, 5, 5, 1)
        cv.ell(15, 37, 9, 4, 1)
        cv.dots([(3, 28), (4, 33)], 3)
        return
    step = 2 if fr == 1 else 0
    cv.rect(7 - step, 30, 11 - step, 41, 1)
    cv.rect(13 + step, 30, 17 + step, 41, 1)
    cv.rect(5 - step, 40, 11 - step, 42, 2)
    cv.rect(13 + step, 40, 19 + step, 42, 2)
    cv.ell(12 + lean, 22, 7, 8, 1)
    # spikes on the shoulders
    cv.rect(3 + lean, 12, 7 + lean, 18, 2)
    cv.rect(17 + lean, 12, 21 + lean, 18, 2)
    cv.ell(12 + lean, 11, 4.5, 4.5, 1)
    cv.rect(6 + lean, 4, 9 + lean, 9, 2)      # horns
    cv.rect(15 + lean, 4, 18 + lean, 9, 2)
    cv.rect(9 + lean, 9, 11 + lean, 11, 3)    # eyes
    cv.rect(13 + lean, 9, 15 + lean, 11, 3)
    if fr == 2:
        cv.line(17, 17, 22, 9, 1, 1.4)
        cv.ell(22, 7, 3, 3, 3, hl=False)
        cv.line(7, 17, 3, 11, 1, 1.4)
    else:
        cv.line(17, 17, 21, 27, 1, 1.4)
        cv.line(7, 17, 3, 27, 1, 1.4)
        cv.rect(20, 26, 23, 30, 3)
        cv.rect(2, 26, 5, 30, 3)


def hog(cv, fr):
    """Bulky biter."""
    lean = {3: 2, 4: 6}.get(fr, 0)
    if fr == 5:
        cv.ell(12, 38, 11, 3.6, 1)
        cv.rect(15, 36, 22, 38, 3)
        cv.rect(2, 40, 22, 42, 2)
        return
    if fr == 4:
        cv.ell(9, 32, 6, 6, 1)
        cv.ell(15, 37, 9, 5, 1)
        cv.dots([(2, 30), (3, 32)], 3)
        return
    step = 3 if fr == 1 else 0
    cv.rect(5 - step, 32, 11 - step, 41, 1)
    cv.rect(13 + step, 32, 19 + step, 41, 1)
    cv.rect(3 - step, 40, 11 - step, 42, 2)
    cv.rect(13 + step, 40, 21 + step, 42, 2)
    cv.ell(12 + lean, 24, 11, 9.5, 1)
    cv.ell(12 + lean, 12, 8, 7.5, 1)
    cv.rect(3 + lean, 4, 7 + lean, 8, 2)
    cv.rect(17 + lean, 4, 21 + lean, 8, 2)
    cv.rect(7 + lean, 8, 10 + lean, 10, 3)
    cv.rect(14 + lean, 8, 17 + lean, 10, 3)
    jaw = 3 if fr == 2 else 1
    cv.rect(7 + lean, 14, 17 + lean, 14 + jaw + 2, 2)
    cv.dots([(4 + lean // 2, 15), (6 + lean // 2, 15), (8 + lean // 2, 15)], 3)
    cv.dots([(4 + lean // 2, 17 + jaw - 1), (7 + lean // 2, 17 + jaw - 1)], 3)
    if fr == 2:
        cv.line(2, 22, 0, 30, 1, 1.6)
        cv.line(22, 22, 24, 30, 1, 1.6)


def warden(cv, fr):
    """Gate Warden: big horned knight."""
    lean = {3: 2, 4: 6}.get(fr, 0)
    if fr == 5:
        cv.ell(12, 38, 11.5, 3.6, 1)
        cv.rect(2, 40, 22, 42, 2)
        cv.dots([(2, 36), (9, 35)], 3)
        return
    if fr == 4:
        cv.ell(9, 31, 6, 6, 1)
        cv.ell(15, 37, 9, 5, 1)
        return
    step = 3 if fr == 1 else 0
    cv.rect(5 - step, 31, 11 - step, 41, 2)
    cv.rect(13 + step, 31, 19 + step, 41, 2)
    cv.rect(4 - step, 40, 11 - step, 42, 1)
    cv.rect(13 + step, 40, 20 + step, 42, 1)
    cv.ell(12 + lean, 22, 10, 10, 1)
    cv.rect(10 + lean, 16, 14 + lean, 30, 3)
    cv.ell(12 + lean, 8.5, 5.5, 5.5, 1)
    cv.line(7 + lean, 6, 2 + lean, 1, 3, 1.4)       # horns
    cv.line(17 + lean, 6, 22 + lean, 1, 3, 1.4)
    cv.rect(8 + lean, 7, 11 + lean, 9, 3)
    cv.rect(13 + lean, 7, 16 + lean, 9, 3)
    cv.rect(10 + lean, 11, 14 + lean, 13, 2)
    if fr == 2:
        cv.line(19, 18, 23, 8, 1, 1.8)
        cv.ell(22, 6, 3.4, 3.4, 3, hl=False)
        cv.line(5, 18, 1, 26, 1, 1.8)
    else:
        cv.line(19, 18, 23, 28, 1, 1.8)
        cv.line(5, 18, 1, 28, 1, 1.8)
        cv.rect(0, 27, 4, 31, 2)
        cv.rect(20, 27, 24, 31, 2)


def icon(cv, fr):
    """The Icon of Sin: a towering horned face with an open, glowing brain case."""
    if fr == 2:
        cv.rect(0, 30, 24, 42, 2)
        cv.ell(12, 38, 11, 4, 1)
        return
    cv.rect(0, 26, 24, 42, 1)
    cv.rect(0, 26, 24, 29, 2)
    cv.ell(12, 20, 11.5, 14, 1)
    # horns / crown
    cv.line(3, 12, 0, 1, 3, 1.6)
    cv.line(21, 12, 24, 1, 3, 1.6)
    cv.line(7, 8, 6, 0, 3, 1.3)
    cv.line(17, 8, 18, 0, 3, 1.3)
    # the brain case: dark socket with a bright core
    cv.ell(12, 8, 5, 5, 2, hl=False)
    cv.ell(12, 8, 3, 3, 3 if fr == 1 else 1, hl=False)
    # eyes and mouth
    cv.rect(5, 17, 10, 21, 3)
    cv.rect(14, 17, 19, 21, 3)
    cv.rect(6, 18, 9, 20, 2)
    cv.rect(15, 18, 18, 20, 2)
    cv.rect(7, 28, 17, 33, 2)
    for x in (8, 10, 12, 14, 16):
        cv.rect(x, 28, x + 1, 31, 3)


TALL = {"human": human, "cinder": cinder, "hog": hog, "warden": warden, "icon": icon}
TALL_FRAMES = {"human": 6, "cinder": 6, "hog": 6, "warden": 6, "icon": 3}


# ----------------------------------------------------------------------------
# small families (12 x 21)
# ----------------------------------------------------------------------------
def wisp(cv, fr):
    if fr == 2:
        cv.ell(12, 17, 7, 3, 1)
        cv.dots([(3, 15), (5, 16)], 3)
        return
    j = 1 if fr == 1 else 0
    cv.ell(12, 10, 7.5, 7.5, 1)
    cv.rect(7, 7, 11, 11, 2)
    cv.rect(13, 7, 17, 11, 2)
    cv.dots([(4, 8 - j), (7, 8 - j)], 3)
    cv.rect(8, 14, 16, 16, 2)
    cv.dots([(4, 15), (5, 15), (6, 15), (3, 1 + j), (8, 0 + j), (5, 2)], 3)


def glare(cv, fr):
    if fr == 3:
        cv.ell(12, 17, 10, 4, 1)
        cv.dots([(4, 16)], 3)
        return
    cv.ell(12, 10.5, 11.5, 10, 1)
    cv.ell(12, 9, 5, 4.5, 3, hl=False)
    cv.ell(12, 9, 2.4, 3, 2, hl=False)
    if fr == 1:
        cv.rect(5, 14, 19, 19, 2)
        cv.dots([(3, 15), (5, 15), (7, 15), (4, 17), (6, 17)], 3)
    else:
        cv.rect(7, 15, 17, 17, 2)
        cv.dots([(4, 15), (6, 15)], 3)
    cv.rect(10, 0, 14, 3, 2)


def claude(cv, fr):
    """Claude: an orange crab with expressive eyes on stalks and big claws."""
    cv.ell(12, 14, 8.5, 4.8, 1)
    cv.rect(2, 17, 22, 19, 2)
    for x in (3, 7, 15, 19):
        cv.rect(x, 17, x + 2, 21, 1)
    up = fr == 1
    # claws
    if up:
        cv.line(5, 12, 2, 3, 1, 1.5)
        cv.line(19, 12, 22, 3, 1, 1.5)
        cv.ell(2, 3, 2.6, 2.6, 3, hl=False)
        cv.ell(22, 3, 2.6, 2.6, 3, hl=False)
    else:
        cv.line(4, 12, 1, 10, 1, 1.5)
        cv.line(20, 12, 23, 10, 1, 1.5)
        cv.ell(2, 9, 2.8, 2.8, 1, hl=False)
        cv.ell(22, 9, 2.8, 2.8, 1, hl=False)
        cv.dots([(1, 8), (10, 8)], 2)
    # eye stalks
    cv.rect(8, 5, 10, 11, 1)
    cv.rect(14, 5, 16, 11, 1)
    cv.ell(9, 4, 2.4, 2.4, 3, hl=False)
    cv.ell(15, 4, 2.4, 2.4, 3, hl=False)
    cv.dots([(4, 4), (7, 4)], 2)
    cv.dots([(5, 14), (6, 14), (7, 14)], 3)   # tiny smile


def barrel(cv, fr):
    if fr == 1:
        cv.ell(12, 12, 10, 8, 3, hl=False)
        cv.ell(12, 12, 6, 5, 1, hl=False)
        return
    cv.rect(5, 2, 19, 20, 1)
    cv.rect(5, 2, 19, 4, 2)
    cv.rect(5, 8, 19, 10, 2)
    cv.rect(5, 15, 19, 17, 2)
    cv.rect(7, 5, 11, 7, 3)
    cv.dots([(3, 12), (3, 13), (4, 12)], 3)


# ---- items --------------------------------------------------------------
def box(cv, c=1, mark=3, h=11):
    cv.rect(3, 21 - h, 21, 21, c)
    cv.rect(3, 21 - h, 21, 22 - h, 2)
    cv.rect(3, 20, 21, 21, 2)
    cv.rect(11, 22 - h + 2, 13, 19, mark)
    cv.rect(7, 21 - h // 2 - 1, 17, 21 - h // 2 + 1, mark)


def medkit(cv, fr):
    box(cv, 1, 3, 12)


def stim(cv, fr):
    cv.rect(10, 7, 14, 11, 2)
    cv.rect(8, 11, 16, 20, 1)
    cv.rect(10, 13, 14, 18, 3)
    cv.rect(11, 3, 13, 8, 3)


def armor(cv, fr):
    cv.ell(12, 12, 9, 8, 1)
    cv.rect(8, 5, 16, 8, 2)
    cv.rect(11, 8, 13, 18, 3)
    cv.rect(6, 12, 18, 14, 3)


def clip(cv, fr):
    for x in (6, 11, 16):
        cv.rect(x, 12, x + 3, 20, 3)
        cv.rect(x, 12, x + 3, 14, 1)
    cv.rect(5, 19, 20, 21, 2)


def bulbox(cv, fr):
    cv.rect(3, 9, 21, 21, 1)
    for x in (5, 9, 13, 17):
        cv.rect(x, 5, x + 3, 10, 3)
    cv.rect(3, 12, 21, 14, 2)


def shell(cv, fr):
    for x in (5, 11, 17):
        cv.rect(x, 12, x + 4, 20, 1)
        cv.rect(x, 12, x + 4, 15, 3)
    cv.rect(4, 19, 22, 21, 2)


def shelbox(cv, fr):
    cv.rect(3, 9, 21, 21, 1)
    for x in (5, 10, 15):
        cv.rect(x, 4, x + 4, 10, 3)
    cv.rect(3, 12, 21, 14, 2)


def rocket(cv, fr):
    cv.rect(10, 3, 14, 6, 3)
    cv.rect(8, 6, 16, 18, 1)
    cv.rect(5, 15, 19, 20, 2)
    cv.rect(10, 8, 14, 10, 3)


def rockbox(cv, fr):
    cv.rect(2, 11, 22, 21, 1)
    for x in (5, 11, 17):
        cv.rect(x, 4, x + 3, 12, 3)
        cv.rect(x - 1, 8, x + 4, 11, 1)
    cv.rect(2, 14, 22, 16, 2)


def cell(cv, fr):
    cv.rect(7, 4, 17, 20, 1)
    cv.rect(9, 6, 15, 18, 3)
    cv.rect(10, 2, 14, 5, 2)
    cv.rect(10, 8, 14, 16, 1)


def cellpack(cv, fr):
    cv.rect(3, 5, 21, 21, 1)
    cv.rect(6, 7, 18, 19, 3)
    cv.rect(10, 8, 14, 18, 1)
    cv.rect(3, 5, 21, 7, 2)


def key(cv, fr):
    cv.ell(12, 6, 6, 5, 1)
    cv.ell(12, 6, 2.5, 2, 0, hl=False)
    cv.rect(11, 10, 13, 20, 1)
    cv.rect(13, 14, 17, 16, 1)
    cv.rect(13, 18, 17, 20, 1)
    cv.dots([(4, 3)], 3)


def gun_pickup(cv, c_len):
    cv.rect(2, 11, 22, 14, 2)
    cv.rect(2, 11, 22, 13, 1)
    cv.rect(4, 14, 8, 20, 1)
    cv.rect(c_len, 9, 22, 11, 3)


def wshot(cv, fr):
    gun_pickup(cv, 10)
    cv.rect(2, 14, 22, 15, 3)


def wchain(cv, fr):
    gun_pickup(cv, 4)
    cv.rect(10, 14, 20, 18, 2)
    cv.rect(2, 8, 22, 9, 3)


def wlob(cv, fr):
    cv.rect(1, 9, 23, 16, 1)
    cv.rect(1, 9, 23, 11, 3)
    cv.rect(0, 8, 3, 17, 2)
    cv.rect(7, 16, 10, 21, 2)


def warc(cv, fr):
    cv.ell(12, 12, 10, 6, 1)
    cv.rect(18, 8, 24, 16, 3)
    cv.ell(12, 12, 4, 3, 3, hl=False)
    cv.rect(5, 17, 9, 21, 2)


def super_(cv, fr):
    cv.ell(12, 11, 8, 8.5, 3, hl=False)
    cv.ell(12, 11, 5, 5.5, 1, hl=False)
    cv.rect(10, 7, 14, 15, 3)
    cv.rect(7, 10, 17, 12, 3)


# ---- projectiles and effects ------------------------------------------------
def fireball(cv, fr):
    j = 1 if fr == 1 else 0
    cv.ell(12, 10, 7 + j, 7 + j, 1)
    cv.ell(12, 10, 4, 4, 3, hl=False)
    cv.dots([(2, 4 + j), (9, 3), (3, 16)], 3)


def rocketp(cv, fr):
    cv.rect(10, 4, 14, 14, 1)
    cv.rect(10, 2, 14, 5, 3)
    cv.rect(8, 12, 16, 16, 2)
    cv.rect(10, 15, 14, 20, 3)


def plasma(cv, fr):
    j = 1 if fr == 1 else 0
    cv.ell(12, 10, 6 + j, 6 + j, 1, hl=False)
    cv.ell(12, 10, 3.2, 3.2, 3, hl=False)


def explo(cv, fr):
    r = (5, 8, 10)[fr]
    cv.ell(12, 11, r + 1.5, r, 1, hl=False)
    cv.ell(12, 11, r * 0.65 + 1, r * 0.65, 3, hl=False)
    if fr == 2:
        cv.dots([(1, 2), (10, 3), (0, 17), (11, 18), (5, 0)], 3)
        cv.ell(12, 11, r * 0.3, r * 0.3, 2, hl=False)


def puff(cv, fr):
    cv.ell(12, 14, 4, 4, 1, hl=False)
    cv.dots([(5, 11), (7, 12)], 3)


# ---- first person weapons (frame 0 idle, 1 firing) -------------------------------
def hands(cv, y0):
    cv.ell(6, y0 + 4, 5, 4.5, 1)
    cv.ell(18, y0 + 4, 5, 4.5, 1)


def w_knuckles(cv, fr):
    if fr == 0:
        cv.ell(7, 15, 6, 5.5, 1)
        cv.ell(17, 17, 6, 5, 1)
        cv.rect(3, 11, 11, 13, 3)
        cv.rect(13, 13, 21, 15, 3)
    else:
        cv.ell(12, 8, 7, 7, 1)
        cv.rect(7, 2, 17, 4, 3)
        cv.ell(18, 17, 5, 4.5, 1)
        cv.rect(3, 12, 21, 14, 2)


def w_sidearm(cv, fr):
    if fr == 1:
        cv.ell(12, 2, 4, 3, 3, hl=False)
        cv.ell(12, 3, 2, 2, 1, hl=False)
    cv.rect(9, 5, 15, 13, 1)
    cv.rect(9, 5, 11, 13, 3)
    cv.rect(8, 12, 16, 21, 2)
    cv.rect(10, 13, 14, 21, 1)


def w_pump(cv, fr):
    if fr == 1:
        cv.ell(12, 2, 5, 3, 3, hl=False)
    cv.rect(7, 4, 11, 21, 1)
    cv.rect(13, 4, 17, 21, 1)
    cv.rect(7, 4, 9, 21, 3)
    cv.rect(13, 4, 15, 21, 3)
    cv.rect(5, 13, 19, 17, 2)
    cv.rect(6, 18, 18, 21, 2)


def w_rattler(cv, fr):
    if fr == 1:
        cv.ell(12, 2, 5, 3, 3, hl=False)
    cv.rect(6, 5, 18, 21, 1)
    for x in (7, 10, 13, 16):
        cv.rect(x, 5, x + 2, 21, 2 if (x // 3) % 2 else 3)
    cv.rect(4, 15, 20, 17, 2)
    cv.rect(8, 6, 16, 8, 2)


def w_lobber(cv, fr):
    if fr == 1:
        cv.ell(12, 2, 6, 3, 3, hl=False)
    cv.rect(3, 4, 21, 15, 1)
    cv.rect(3, 4, 21, 7, 2)
    cv.rect(7, 8, 17, 11, 0)
    cv.rect(7, 8, 17, 9, 3)
    cv.rect(2, 14, 22, 21, 2)
    cv.rect(10, 15, 14, 21, 1)


def w_arc(cv, fr):
    if fr == 1:
        cv.ell(12, 2, 6, 4, 3, hl=False)
    cv.ell(12, 8, 7, 6, 1)
    cv.rect(10, 0, 14, 6, 2)
    cv.ell(12, 8, 3.5, 3, 3 if fr == 1 else 2, hl=False)
    cv.rect(7, 13, 17, 21, 2)
    cv.rect(10, 14, 14, 21, 1)


# ---- faces --------------------------------------------------------------------
def face(cv, fr):
    """Hero face: 0..4 healthy..battered, 5 dead, 6 grin."""
    cv.ell(12, 11, 9.5, 9.5, 1, hl=False)
    cv.rect(4, 0, 20, 5, 2)           # hair / helmet
    cv.ell(12, 3, 9, 3.5, 2, hl=False)
    cv.rect(6, 8, 10, 11, 2)          # eyes
    cv.rect(14, 8, 18, 11, 2)
    if fr == 5:
        cv.rect(6, 8, 10, 11, 3)
        cv.rect(14, 8, 18, 11, 3)
        cv.rect(7, 9, 9, 10, 2)
        cv.rect(15, 9, 17, 10, 2)
        cv.rect(8, 15, 16, 17, 2)
        return
    cv.rect(7, 9, 9, 10, 3)
    cv.rect(15, 9, 17, 10, 3)
    if fr == 6:
        cv.rect(7, 14, 17, 18, 2)
        cv.rect(8, 14, 16, 15, 3)
    elif fr >= 3:
        cv.rect(8, 16, 16, 18, 2)
    else:
        cv.rect(8, 15, 16, 17, 2)
    if fr >= 1:
        cv.dots([(2, 6), (3, 7)], 3)
    if fr >= 2:
        cv.dots([(9, 12), (9, 13), (10, 12)], 3)
        cv.dots([(2, 14), (3, 15)], 2)
    if fr >= 3:
        cv.rect(14, 12, 18, 14, 3)
        cv.dots([(4, 12), (4, 13)], 3)
    if fr >= 4:
        cv.rect(6, 4, 9, 7, 3)
        cv.dots([(10, 15), (10, 16)], 3)


SMALL = [
    ("wisp", wisp, 3), ("glare", glare, 4), ("claude", claude, 2), ("barrel", barrel, 2),
    ("medkit", medkit, 1), ("stim", stim, 1), ("armor", armor, 1), ("clip", clip, 1),
    ("bulbox", bulbox, 1), ("shell", shell, 1), ("shelbox", shelbox, 1), ("rocket", rocket, 1),
    ("rockbox", rockbox, 1), ("cell", cell, 1), ("cellpack", cellpack, 1), ("key", key, 1),
    ("wshot", wshot, 1), ("wchain", wchain, 1), ("wlob", wlob, 1), ("warc", warc, 1),
    ("super", super_, 1), ("fireball", fireball, 2), ("rocketp", rocketp, 1),
    ("plasma", plasma, 2), ("explo", explo, 3), ("puff", puff, 1),
    ("w_knuckles", w_knuckles, 2), ("w_sidearm", w_sidearm, 2), ("w_pump", w_pump, 2),
    ("w_rattler", w_rattler, 2), ("w_lobber", w_lobber, 2), ("w_arc", w_arc, 2),
    ("face", face, 7),
]
TALL_ORDER = ["human", "cinder", "hog", "warden", "icon"]


# ----------------------------------------------------------------------------
def encode(rows):
    """21 rows of 12 pixel values -> 64 bytes."""
    out = bytearray()
    code = {0: 0, 1: 2, 2: 1, 3: 3}      # my value -> sprite bit pair
    for r in rows:
        for b in range(3):
            v = 0
            for k in range(4):
                v = (v << 2) | code[r[b * 4 + k]]
            out.append(v)
    out.append(0)
    return bytes(out)


def reduce_half(cv):
    rows = []
    for y in range(21):
        a, b = cv.p[2 * y], cv.p[2 * y + 1]
        row = []
        for mx in range(12):
            u, v = a[mx], b[mx]
            if u == v:
                row.append(u)
            elif u == 0:
                row.append(v)
            elif v == 0:
                row.append(u)
            else:
                row.append(u if u != 2 else v)
        rows.append(row)
    return rows


def build():
    blocks = []          # list of 64-byte blocks
    preview = []         # (rows) for the preview sheet, 21 rows each (or 42 for tall)
    base = {}            # family -> first block index (absolute pointer value)
    for fam in TALL_ORDER:
        base[fam] = FIRSTBLK + len(blocks)
        for fr in range(TALL_FRAMES[fam]):
            cv = Canvas(42)
            TALL[fam](cv, fr)
            cv.outline()
            blocks.append(encode(reduce_half(cv)))
            blocks.append(encode(cv.p[:21]))
            blocks.append(encode(cv.p[21:]))
            preview.append((fam, fr, cv.p))
    for (fam, fn, nfr) in SMALL:
        base[fam] = FIRSTBLK + len(blocks)
        for fr in range(nfr):
            cv = Canvas(21)
            fn(cv, fr)
            if not fam.startswith("w_") and fam != "face":
                cv.outline()
            blocks.append(encode(cv.p))
            preview.append((fam, fr, cv.p))
    return blocks, base, preview


def asm_tables(base):
    out = ["; generated by tools/gen_sprites.py - do not edit"]
    for fam, b in base.items():
        out.append("SPB_%s = %d" % (fam.upper(), b))
    # per type tables
    out.append("tfam")
    out.append(" .byt " + ",".join(str(base.get(spec.INFO[n][4], 0)) for n in spec.TYPES))
    out.append("ttall")
    out.append(" .byt " + ",".join("1" if spec.INFO[n][4] in spec.TALL else "0" for n in spec.TYPES))
    return "\n".join(out) + "\n"


def sheet(preview, path):
    from pngw import write_indexed
    cols = 16
    cell_w, cell_h = 14, 44
    n = len(preview)
    rows_n = (n + cols - 1) // cols
    W, H = cols * cell_w * 2, rows_n * cell_h
    grid = [[6] * W for _ in range(H)]
    # preview palette: 0 dark bg, body, A, B   -> map to C64 palette indices
    pal = {0: 6, 1: 10, 2: 11, 3: 7}
    for i, (fam, fr, p) in enumerate(preview):
        ox = (i % cols) * cell_w * 2 + 2
        oy = (i // cols) * cell_h + 1
        for y, r in enumerate(p):
            for x, v in enumerate(r):
                grid[oy + y][ox + 2 * x] = pal[v]
                grid[oy + y][ox + 2 * x + 1] = pal[v]
    write_indexed(path, grid, scale=3)


def main():
    blocks, base, preview = build()
    os.makedirs(GEN, exist_ok=True)
    data = b"".join(blocks)
    with open(os.path.join(GEN, "sprites.bin"), "wb") as f:
        f.write(data)
    with open(os.path.join(GEN, "sprtab.s"), "w") as f:
        f.write(asm_tables(base))
    print("sprite blocks: %d (%d bytes) from block %d to %d" %
          (len(blocks), len(data), FIRSTBLK, FIRSTBLK + len(blocks) - 1))
    if len(blocks) + FIRSTBLK > 256:
        raise SystemExit("too many sprite blocks!")
    return preview


if __name__ == "__main__":
    pv = main()
    if len(sys.argv) > 1:
        sheet(pv, sys.argv[1])

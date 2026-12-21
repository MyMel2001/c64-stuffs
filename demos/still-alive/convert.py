#!/usr/bin/env python3
"""Converts the QBASIC "Still Alive" demo (by Hudson Green) into a C64 BASIC program.

    python3 convert.py STILLALIVE.BAS [-o still-alive.prg] [--bas still-alive.bas]

The converter reads the original QBASIC listing and builds the C64 program from it:
the PLAY strings become SID music, the TEXT$/FASTTEXT calls become the on-screen
text, and the logo SUBs and the CRARRAY credits are carried across. Nothing about the
song (words, melody or credits) is stored in this repository: it all comes from the
file you give it.

The output is a .prg: the BASIC program (screen, text, credits) followed by a small
machine-code music driver that plays the song from the IRQ, so the timing does not
depend on how slow BASIC is. The driver is engine.asm, assembled by asm6502.py.
The BASIC alone can be saved with --bas.

The C64 screen is only 40 columns wide, so the layout is rearranged:

    rows  0-1   form header (typed slowly)
    rows  2-15  the logo (the original's right-hand ASCII art)
    row   16    the credits, one name at a time
    rows 17-24  the lyrics (pages are re-flowed so a verse stays together)

The final page (the PS lines) uses the whole screen.
"""
import math
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TICKS = 60.0            # DATA times are in 1/60 s (the player rescales for PAL)
BEAT = 17               # ticks per quarter note: the driver's accompaniment step and the song's tempo.
UNIT_470 = BEAT / TICKS # seconds per quarter note at T470; 17 ticks makes the song about as long as the recording
CAP = 8                 # lyric rows on a normal page
HEADER_ROWS = {2: 0, 3: 1}
LOGO_COLORS = {'APLABS': 14, 'ATOM': 5, 'BHEART': 10, 'BLKMESA': 7, 'CAKE': 8,
               'CHECK': 13, 'EXPLODE': 2, 'FIRE': 8, 'GLADOS': 15, 'RADIATION': 7}
SPARE_COLORS = [14, 5, 10, 7, 8, 13, 2, 15, 3, 9]
KEY_PC = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}
DIATONIC = {(2, 0), (4, 1), (6, 1), (7, 0), (9, 0), (11, 1)}      # D major


def clean(s):
    return s.replace('\\', '/').replace('"', "'")


def split_statements(line):
    """Split a QBASIC line on ':' and drop ' comments, ignoring quoted text."""
    out, cur, q = [], '', False
    for ch in line:
        if ch == '"':
            q = not q
        if not q and ch == "'":
            break
        if not q and ch == ':':
            out.append(cur)
            cur = ''
            continue
        cur += ch
    out.append(cur)
    return [s.strip() for s in out if s.strip()]


def read_source(path):
    with open(path, 'rb') as f:
        raw = f.read().decode('cp437', errors='replace')
    return raw.replace('\r', '').split('\n')


def parse_subs(lines):
    """Return {NAME: [(row, text), ...]} for every SUB that draws with LOCATE/PRINT."""
    subs, name, row = {}, None, None
    for ln in lines:
        s = ln.strip()
        m = re.match(r'(?i)^SUB\s+(\w+)', s)
        if m:
            name, row = m.group(1).upper(), None
            subs[name] = []
            continue
        if re.match(r'(?i)^END\s+SUB', s):
            name = None
            continue
        if name is None:
            continue
        m = re.match(r'(?i)^LOCATE\s+(\d+)\s*,\s*(\d+)', s)
        if m:
            row = (int(m.group(1)), int(m.group(2)))
            continue
        m = re.match(r'(?i)^PRINT\s+"(.*)"\s*$', s)
        if m and row:
            subs[name].append((row[0], row[1], m.group(1)))
            row = None
    return subs


def parse_credits(lines):
    cred = {}
    for ln in lines:
        m = re.match(r'(?i)^\s*CRARRAY\((\d+)\)\s*=\s*"(.*)"\s*$', ln)
        if m:
            cred[int(m.group(1))] = clean(m.group(2))
    return [cred[i] for i in sorted(cred)]


def parse_play(s, st):
    """Parse a PLAY string. st holds octave/tempo/length. Returns [('n'|'r', midi, units)]."""
    items = []
    for m in re.finditer(r'([A-G])([#+\-]?)(\d*)(\.*)|O(\d+)|T(\d+)|L(\d+)|P(\d+)(\.*)|<|>|N(\d+)|M[BFLNS]',
                         s.upper().replace(' ', '')):
        t = m.group(0)
        if m.group(1):
            pc = KEY_PC[m.group(1)] + (1 if m.group(2) in '#+' and m.group(2) else 0) \
                - (1 if m.group(2) == '-' else 0)
            n = int(m.group(3)) if m.group(3) else st['L']
            units = 4.0 / n * (1.5 if m.group(4) else 1.0)
            items.append(('n', 12 * (st['O'] + 2) + pc, units))
        elif m.group(5):
            st['O'] = int(m.group(5))
        elif m.group(6):
            st['T'] = int(m.group(6))
        elif m.group(7):
            st['L'] = int(m.group(7))
        elif m.group(8):
            units = 4.0 / int(m.group(8)) * (1.5 if m.group(9) else 1.0)
            items.append(('r', 0, units))
        elif t == '<':
            st['O'] -= 1
        elif t == '>':
            st['O'] += 1
        elif m.group(10):
            k = int(m.group(10))
            if k > 0:
                items.append(('n', k + 23, 4.0 / st['L']))
    return items


class Song:
    def __init__(self, lines, logo_names):
        self.ev = []            # dicts: kind, t, prio, seq, ...
        self.logo_names = logo_names
        self.pages = 0
        self.build(lines)

    def add(self, kind, t, **kw):
        e = dict(kind=kind, t=t, seq=len(self.ev), page=self.pages, **kw)
        self.ev.append(e)
        return e

    def build(self, lines):
        st = {'O': 4, 'T': 120, 'L': 4}
        now, target, posy, pending = 0.0, None, 0, None
        started = False
        self.add('page', 0.0)
        texts = {}
        text = ''
        for raw in lines:
            if re.match(r'(?i)^\s*SUB\s+\w+', raw) and not re.match(r'(?i)^\s*DECLARE', raw):
                break
            for stt in split_statements(raw):
                u = stt.upper()
                if re.match(r'^REM\b', u):
                    break
                m = re.match(r'(?i)^TEXT\$\s*=\s*"(.*)"$', stt)
                if m:
                    text = clean(m.group(1))
                    continue
                m = re.match(r'(?i)^POSY\s*=\s*(\d+)$', stt)
                if m:
                    posy = int(m.group(1))
                    if pending is not None:
                        pending['row'] = posy
                        pending = None
                    else:
                        self.add('nl', now, row=posy, credit=False)
                    continue
                if u in ('FASTTEXT', 'SLOWTEXT', 'SLOWERTEXT'):
                    unit = UNIT_470 * 470.0 / st['T']
                    if u == 'FASTTEXT':
                        tgt = self.ev[target] if target is not None else None
                        if tgt is not None and tgt['kind'] == 'note' and not tgt['text']:
                            tgt['text'] = text
                            tgt['row'] = posy
                        else:
                            self.add('text', tgt['t'] if tgt else now, text=text, row=posy, delay=0)
                    else:
                        per = 4.0 / (26 if u == 'SLOWTEXT' else 10) * unit
                        self.add('text', now, text=text, row=posy,
                                 delay=round(per * TICKS, 2))   # fractional: the BASIC loop paces typing on an absolute clock
                        now += per * len(text)
                    continue
                m = re.match(r'(?i)^PLAY\s+"(.*)"$', stt)
                if m:
                    started = True
                    target = None
                    unit_of = lambda: UNIT_470 * 470.0 / st['T']
                    for kind, midi, units in parse_play(m.group(1), st):
                        if kind == 'n':
                            e = self.add('note', now, midi=midi, length=units * unit_of(), text='', row=posy)
                            if target is None:
                                target = e['seq']
                        now += units * unit_of()
                    continue
                if u == 'CLRCARET':
                    pending = self.add('nl', now, row=None, credit=True)
                    continue
                if u == 'CREDITS':
                    self.add('credit', now)
                    continue
                if u == 'CLRTEXT':
                    self.pages += 1
                    self.add('page', now)
                    target = None
                    continue
                if u in self.logo_names:
                    self.add('logo', now, name=u)
                    continue
                if u == 'CLS' and started:
                    self.end = now
                    return
        self.end = now


def choose_chords(song):
    """Pick a triad for each ~bar of melody; adds 'chord' events."""
    notes = [e for e in song.ev if e['kind'] == 'note']
    starts = sorted(e['t'] for e in song.ev if e['kind'] in ('nl', 'page'))
    windows, cur, wstart = [], [], None
    for n in notes:
        newline = any(wstart is not None and wstart < s <= n['t'] + 1e-6 for s in starts)
        if cur and (n['t'] - wstart >= 0.78 or newline):
            windows.append((wstart, cur))
            cur, wstart = [], None
        if not cur:
            wstart = n['t']
        cur.append(n)
    if cur:
        windows.append((wstart, cur))
    prev = None
    for ws, ns in windows:
        total = sum(max(n['length'], .05) for n in ns)
        best, bs = None, -1e9
        for root in range(12):
            for minor in (0, 1):
                third = 3 if minor else 4
                sc = 0.0
                for n in ns:
                    w = max(n['length'], .05)
                    rel = (n['midi'] - root) % 12
                    if rel == 0:
                        sc += 1.2 * w
                    elif rel == third:
                        sc += 1.0 * w
                    elif rel == 7:
                        sc += 0.9 * w
                    elif rel in (2, 9, 10, 11):
                        sc -= 0.3 * w
                    else:
                        sc -= 0.9 * w
                if (root, minor) in DIATONIC:
                    sc += 0.25 * total
                if prev == (root, minor):
                    sc += 0.15 * total
                if sc > bs + 1e-9:
                    best, bs = (root, minor), sc
        if best != prev:
            song.add('chord', ws, pc=best[0], minor=best[1])
            prev = best


def layout_pages(song, warn):
    """Assign C64 rows/regions to every page; returns {page: layout_kind}."""
    kinds = {}
    for p in range(song.pages + 1):
        evs = [e for e in song.ev if e['page'] == p]
        hdr = any(e['kind'] == 'text' and e['delay'] and e['row'] in HEADER_ROWS for e in evs)
        kinds[p] = 1 if hdr else 4
        page = [e for e in song.ev if e['kind'] == 'page' and e['page'] == p][0]
        page['layout'] = kinds[p]
        if kinds[p] == 4:
            for e in evs:
                if e['kind'] == 'nl':
                    e['crow'] = e['row']
            continue
        nls = [e for e in evs if e['kind'] == 'nl']
        for e in nls:
            if e['row'] in HEADER_ROWS:
                e['header'] = True
        lines = [e for e in nls if not e.get('header')]
        # paragraphs: runs of consecutive original rows
        paras, last = [], None
        for e in lines:
            if last is not None and e['row'] == last + 1:
                paras[-1].append(e)
            else:
                paras.append([e])
            last = e['row']
        regions, cur, used = [], [], 0      # cur: list of (event, row offset)

        def flush():
            nonlocal cur, used
            if cur:
                regions.append(cur)
            cur, used = [], 0

        def balanced(n):
            k = math.ceil(n / CAP)
            base, extra = divmod(n, k)
            return [base + (1 if i < extra else 0) for i in range(k)]

        def place(chunk):
            nonlocal used
            if cur:
                used += 1                      # blank row between paragraphs
            for e in chunk:
                cur.append((e, used))
                used += 1

        for para in paras:
            rest = list(para)
            while rest:
                gap = 1 if cur else 0
                rem = CAP - used - gap
                if len(rest) <= rem:
                    place(rest)
                    rest = []
                elif cur and rem >= 4:
                    place(rest[:rem])
                    rest = rest[rem:]
                    flush()
                else:
                    flush()
                    take = len(rest) if len(rest) <= CAP else balanced(len(rest))[0]
                    place(rest[:take])
                    rest = rest[take:]
                    if rest:
                        flush()
        flush()
        for ri, reg in enumerate(regions):
            if ri:
                reg[0][0]['clear'] = True
            for e, off in reg:
                e['crow'] = 17 + off
    return kinds


def fmt_str(s):
    return '"' + s + '"'


def build_data(song, kinds, credits_in):
    ev = []
    for e in song.ev:
        k = e['kind']
        prio = {'page': 0, 'clearnl': 1, 'nl': 2, 'chord': 3, 'credit': 8,
                'note': 5, 'text': 6, 'logo': 7, 'end': 9}[k if k != 'nl' else 'nl']
        e['prio'] = prio
    # expand nl events into clear / nl / credit
    out = []
    for e in song.ev:
        k = e['kind']
        if k == 'nl':
            kind = kinds[e['page']]
            if e.get('header'):
                if e['credit']:
                    out.append(dict(e, kind='credit', prio=8))     # after the lyrics of the same tick: the ticker is best effort
                continue
            if e.get('clear'):
                out.append(dict(e, kind='clear', prio=1))
            out.append(dict(e, kind='nl', prio=2))
        else:
            out.append(e)
    last = max([e['t'] for e in out] + [song.end])
    out.append(dict(kind='accoff', t=last, prio=8, seq=10 ** 6, page=0))
    out.append(dict(kind='end', t=last + 0.01, prio=9, seq=10 ** 6 + 1, page=0))
    out.sort(key=lambda e: (int(round(e['t'] * TICKS)), e['prio'], e['seq']))
    recs, prev_tick, credits, long_lines = [], 0, 0, []
    music = []
    logo_ids = {n: i for i, n in enumerate(sorted(song.logo_names))}
    for e in out:
        tick = int(round(e['t'] * TICKS))
        dt = tick - prev_tick
        prev_tick = tick
        k = e['kind']
        if k == 'page':
            recs.append(f'9,{dt},{e["layout"]}')
        elif k == 'clear':
            recs.append(f'6,{dt},17,24')
        elif k == 'nl':
            row = e['crow']
            recs.append(f'5,{dt},{row},{1 if e["credit"] else 0}')
            credits += 1 if e['credit'] else 0
        elif k == 'credit':
            recs.append(f'3,{dt}')
            credits += 1
        elif k == 'chord':
            music.append((tick, 2, [e['pc'], 3 if e['minor'] else 4]))
            prev_tick -= dt
        elif k == 'note':
            ln = min(255, max(1, int(round(e['length'] * TICKS * 0.875))))
            txt = e['text']
            if len(txt) > 36:
                long_lines.append(txt)
            music.append((tick, 1, [e['midi'], ln]))
            if txt:
                recs.append(f'1,{dt},{fmt_str(txt)}')
            else:
                prev_tick -= dt
        elif k == 'text':
            if e['delay'] and e['row'] in HEADER_ROWS and kinds[e['page']] == 1:
                recs.append(f'7,{dt},{HEADER_ROWS[e["row"]]},1,{fmt_str(e["text"])},{e["delay"]}')
            else:
                recs.append(f'2,{dt},{fmt_str(e["text"])},{e["delay"]}')
        elif k == 'logo':
            recs.append(f'4,{dt},{logo_ids[e["name"]]}')
        elif k == 'accoff':
            music.append((tick, 3, []))
            prev_tick -= dt
        elif k == 'end':
            music.append((tick, 0, []))
            recs.append(f'0,{dt}')
    # Credit steps and newlines carry the ticks until the next event that is not a credit step,
    # so BASIC can skip drawing a name that would make a lyric late.
    for i, r in enumerate(recs):
        f = r.split(',')
        if f[0] in ('3', '5'):
            gap, j = 0, i + 1
            while j < len(recs):
                gap += int(recs[j].split(',')[1])
                if recs[j].split(',')[0] != '3':
                    break
                j += 1
            else:
                gap = 99
            recs[i] = r + ',' + str(min(gap, 99))
    return recs, credits, music


def minor_fix(recs):
    return recs


def pack_data(recs, start=3100, step=10, width=76):
    lines, cur, n = [], '', start
    for r in recs:
        if cur and len(cur) + len(r) + 1 > width:
            lines.append(f'{n} DATA {cur}')
            n += step
            cur = r
        else:
            cur = r if not cur else cur + ',' + r
    if cur:
        lines.append(f'{n} DATA {cur}')
    return lines


def lower_outside_strings(line):
    out, q = [], False
    for ch in line:
        if ch == '"':
            q = not q
            out.append(ch)
        else:
            out.append(ch if q else ch.lower())
    return ''.join(out)


def build_stream(music):
    """music: [(tick, op, args)] sorted; returns the driver's byte stream."""
    music = sorted(music, key=lambda m: m[0])
    out = bytearray()
    first = music[0][0]
    out.append(min(first, 255))
    extra = first - 255
    t = first
    for i, (tick, op, args) in enumerate(music):
        rec = [op] + args
        out += bytes(rec)
        nxt = music[i + 1][0] if i + 1 < len(music) else tick
        d = nxt - tick
        while d > 255:
            out.append(255)
            out.append(4)          # NOP record
            d -= 255
        out.append(d)
    return bytes(out)


def find_petcat():
    import glob
    import shutil
    p = shutil.which('petcat')
    if p:
        return p
    for g in sorted(glob.glob('/Applications/vice-*/bin/petcat'))[::-1]:
        return g
    sys.exit('convert.py: petcat not found (install VICE)')


def main():
    import subprocess
    import tempfile
    import asm6502
    args = sys.argv[1:]
    out_path = os.path.join(HERE, 'still-alive.prg')
    if '-o' in args:
        i = args.index('-o')
        out_path = args[i + 1]
        del args[i:i + 2]
    keep_bas = None
    if '--bas' in args:
        i = args.index('--bas')
        keep_bas = args[i + 1]
        del args[i:i + 2]
    if len(args) != 1:
        print(__doc__)
        sys.exit(2)
    lines = read_source(args[0])
    subs = parse_subs(lines)
    logos = {n: v for n, v in subs.items()
             if len(v) >= 10 and all(c == 40 for _, c, _ in v)}
    credits = parse_credits(lines)
    if not logos or not credits:
        sys.exit('convert.py: no logo SUBs or CRARRAY credits found - is this the Still Alive source?')
    names = sorted(logos)
    song = Song(lines, set(names))
    choose_chords(song)
    kinds = layout_pages(song, None)
    recs, ncred, music = build_data(song, kinds, credits)
    stream = build_stream(music)

    art = []
    ln = 2000
    for i, n in enumerate(names):
        rows = sorted(logos[n])[:14]
        texts = [clean(t) for _, _, t in rows]
        texts += [''] * (14 - len(texts))
        for r, t in enumerate(texts):
            t = (t + ' ' * 40)[:40]
            art.append(f'{ln} A$({i},{r})="{t}"')
            ln += 1
    cl = []
    ln = 2300
    cur = ''
    for i, c in enumerate(credits[:200], 1):
        piece = f'C$({i})="{c}"'
        if cur and len(cur) + len(piece) + 1 > 200:
            cl.append(f'{ln} {cur}')
            ln += 1
            cur = piece
        else:
            cur = piece if not cur else cur + ':' + piece
    if cur:
        cl.append(f'{ln} {cur}')
        ln += 1
    cl.append(f'{ln} GOTO 1500')
    colors = [LOGO_COLORS.get(n, SPARE_COLORS[i % 10]) for i, n in enumerate(names)]
    colors += [14] * (10 - len(colors))
    data = ['3020 DATA ' + ','.join(str(c) for c in colors[:10])]
    data += pack_data(recs)
    with open(os.path.join(HERE, 'template.bas')) as f:
        tpl = f.read()
    with open(os.path.join(HERE, 'engine.asm')) as f:
        engine = f.read().replace('{{BEAT}}', str(BEAT))
    code0, _ = asm6502.assemble(engine, 0)
    plen = len(code0) + len(stream)
    nnames = len(credits[:200])
    skip = max(0, ncred - nnames)          # leading credit calls that show nothing, so the last call shows the last name
    body = (tpl.replace('{{ART}}', '\n'.join(art)).replace('{{CREDITS}}', '\n'.join(cl))
            .replace('{{DATA}}', '\n'.join(data)).replace('{{PN}}', str(plen))
            .replace('{{SK}}', str(skip)).replace('{{NC}}', str(skip + nnames)))
    body = '\n'.join(lower_outside_strings(l) for l in body.split('\n'))
    if keep_bas:
        with open(keep_bas, 'w', newline='\n') as f:
            f.write(body + '\n')
    with tempfile.TemporaryDirectory() as td:
        bas = os.path.join(td, 'x.bas')
        prg = os.path.join(td, 'x.prg')
        with open(bas, 'w', newline='\n') as f:
            f.write(body + '\n')
        subprocess.run([find_petcat(), '-w2', '-o', prg, '--', bas], check=True,
                       stdout=subprocess.DEVNULL)
        with open(prg, 'rb') as f:
            basic = f.read()
    org = 0x0801 + len(basic) - 2
    code, labels = asm6502.assemble(engine, org)
    assert labels['stream'] - org == len(code0) and len(code) == len(code0)
    if org + plen > 0x9000:
        sys.exit('convert.py: the program is too big for memory')
    with open(out_path, 'wb') as f:
        f.write(basic + code + stream)
    print(f'{out_path}: {len(names)} logos, {len(credits)} credit lines, {len(recs)} screen events, '
          f'{len(music)} music events ({len(stream)} bytes of music), '
          f'{ncred} credit calls for {nnames} names')


if __name__ == '__main__':
    main()

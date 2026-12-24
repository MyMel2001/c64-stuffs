"""Generates the BASIC V2 tools: the same program frame as the other tools in tools/ (inputs 1-9,
S saves a password, L loads one, Q quits) around a calculation that a spec provides.

A spec (Tool) holds
  name, title, desc (lines of text), inputs (list of Inp), and either
  outs   - [(label, basic expression, python function, kind)]  printed as  LABEL: value
           kind r2 (rounded to 2 decimals), r4, int, or raw
  pre    - BASIC statements run before the outputs, one string per line
  calc   - the whole calculation as BASIC lines (replaces pre/outs), then give expect = function(values) ->
           list of strings that must appear on the screen
  keys   - extra keys: [(key, 'BASIC statements', 'help')] in the key hook (line 800)
  tests  - extra test cases, each a list of values for the inputs (the first case is always the defaults)
Python functions get the input values in order and return the number the BASIC code should print.
"""
import json
import math
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
FRAME = {int(k): v for k, v in json.load(open(os.path.join(HERE, 'toolframe.json'))).items()}


class Inp:
    def __init__(self, label, default, lo=None, hi=None, integer=False, text=False, maxlen=20):
        self.label, self.default, self.lo, self.hi = label.upper(), default, lo, hi
        self.integer, self.text, self.maxlen = integer, text, maxlen
        if not text:
            if lo is None:
                self.lo = -1e9
            if hi is None:
                self.hi = 1e9


def N(label, default, lo=None, hi=None):
    return Inp(label, default, lo, hi)


def I(label, default, lo=None, hi=None):
    return Inp(label, default, lo, hi, integer=True)


def T(label, default, maxlen=20):
    return Inp(label, default, text=True, maxlen=maxlen)


class Tool:
    def __init__(self, name, title, desc, inputs, outs=None, pre=None, calc=None, expect=None, keys=None,
                 tests=None, cat='Misc', seed=None, notes=None, guard=None, init=None, hint=None):
        self.name, self.title, self.desc, self.inputs = name, title, desc, inputs
        self.outs, self.pre, self.calc, self.expect = outs or [], pre or [], calc, expect
        self.keys, self.tests, self.cat, self.seed = keys or [], tests or [], cat, seed
        self.notes, self.guard, self.init, self.hint = notes or [], guard, init, hint


# ---------------------------------------------------------------- BASIC number printing (for the tests)

def bnum(x):
    """what PRINT shows for a number, without the surrounding spaces"""
    if x == 0:
        return '0'
    s = '%.9e' % x
    mant, ex = s.split('e')
    ex = int(ex)
    # 9 significant digits
    digits = mant.replace('.', '').replace('-', '')
    neg = x < 0
    if abs(x) >= 1e9 or abs(x) < 0.01:
        m = mant.rstrip('0').rstrip('.')
        out = '%sE%s%02d' % (m, '-' if ex < 0 else '+', abs(ex))
        return out
    t = ('%.9g' % x)
    if 'e' in t:
        t = repr(float(t))
    if '.' in t:
        t = t.rstrip('0').rstrip('.')
    if t.startswith('0.'):
        t = t[1:]
    elif t.startswith('-0.'):
        t = '-' + t[2:]
    return t


def rnd(x, d):
    f = 10 ** d
    return math.floor(x * f + 0.5) / f


def shown(v, kind):
    if isinstance(v, str):
        return v
    if kind == 'r2':
        return bnum(rnd(v, 2))
    if kind == 'r4':
        return bnum(rnd(v, 4))
    if kind == 'int':
        return bnum(math.floor(v))
    return bnum(v)


def norm(s):
    return ' '.join(s.split())


# ---------------------------------------------------------------- rendering

def q(s):
    return s.replace('"', "'").upper() if False else s.replace('"', "'")


def render(t):
    out = {}
    out[1] = 'REM %s - C64 BASIC V2' % t.title.upper()
    out[2] = 'ZI=%d:GOTO 2000' % (t.seed or 1)
    # the calculation
    n = 100
    if t.calc:
        for ln in t.calc:
            out[n] = ln
            n += 10
        assert n <= 790, t.name
        labels = {}
        for k in sorted(out):
            m_ = re.match(r'@(\w+) (.*)', out[k])
            if m_:
                labels[m_.group(1)] = k
                out[k] = m_.group(2)
        for k in sorted(out):
            if k < 800:
                out[k] = re.sub(r'(GOTO|THEN|GOSUB) @(\w+)', lambda m_: '%s %d' % (m_.group(1), labels[m_.group(2)]), out[k])
    else:
        guards = t.guard or []
        for cond, msg in guards:
            out[n] = 'IF %s THEN PRINT "%s":RETURN' % (cond, msg)
            n += 10
        for p in t.pre:
            out[n] = p
            n += 10
        for label, expr, fn, kind in t.outs:
            if kind == 'r2':
                e = 'FNR(%s)' % expr
            elif kind == 'r4':
                e = 'FNQ(%s)' % expr
            elif kind == 'int':
                e = 'INT(%s)' % expr
            else:
                e = expr
            out[n] = 'PRINT "%s: ";%s' % (label, e)
            n += 10
        out[n] = 'RETURN'
        assert n < 790, t.name
    keys = t.keys
    if keys:
        n = 800
        for key, stmts, help_ in keys:
            out[n] = 'IF K$="%s" THEN %s:RETURN' % (key, stmts) if False else 'IF K$<>"%s" THEN %d' % (key, n + 10)
            out[n + 1] = stmts + ':RETURN'
            n += 10
        out[n] = 'RETURN'
        # the numbers are fixed (800,801, 810,811, ... up to 890)
        assert n < 890, t.name
    else:
        out[800] = 'RETURN'
    if t.init:
        init = t.init if isinstance(t.init, list) else [t.init]
        for j, ln_ in enumerate(init):
            out[900 + 10 * j] = ln_
        assert 900 + 10 * len(init) < 1290, t.name
    else:
        out[900] = 'RETURN'
    for k, v in FRAME.items():
        if k >= 1300:
            out[k] = v
    for k in (2000, 2010, 2094, 2095, 2180, 2190, 2192, 2200, 2202, 2204, 2206, 2208, 2230, 2250, 2260, 2270, 2280, 2290, 2300):
        out[k] = FRAME[k]
    out[2240] = FRAME[2240]
    if getattr(t, 'rndwait', False):
        out[2240] = 'GET K$:IF K$="" THEN ZD=RND(1):GOTO 2240'
    ni = len(t.inputs)
    assert 1 <= ni <= 9, t.name
    out[2020] = 'ZN=%d:DIM V(20),S$(20),ZL$(20),ZT(20),ZA(20),ZB(20),ZF(20),ZS(260),Z2(24)' % ni
    out[2030] = FRAME[2030]
    ln = 2040
    for i, inp in enumerate(t.inputs, 1):
        if inp.text:
            out[ln] = 'ZL$(%d)="%s":ZT(%d)=2:S$(%d)="%s":ZB(%d)=%d' % (i, inp.label, i, i, q(inp.default), i, inp.maxlen)
        else:
            out[ln] = 'ZL$(%d)="%s":ZT(%d)=1:V(%d)=%s:ZA(%d)=%s:ZB(%d)=%s:ZF(%d)=%d' % (
                i, inp.label, i, i, num(inp.default), i, num(inp.lo), i, num(inp.hi), i, 1 if inp.integer else 0)
        ln += 2
    assert ln <= 2094
    out[2100] = 'PRINT CHR$(147);CHR$(18);" %s ";CHR$(146)' % t.title.upper()
    for j, d in enumerate(t.desc):
        out[2110 + 2 * j] = 'PRINT "%s"' % q(d)
    assert 2110 + 2 * len(t.desc) <= 2180
    if t.keys or t.hint:
        hint = t.hint or '  '.join('%s=%s' % (k, h) for k, s, h in t.keys)
        out[2210] = 'ZX=0:ZY=22:GOSUB 1300:PRINT "%s";' % hint
    out[2220] = 'ZX=0:ZY=23:GOSUB 1300:PRINT "%s";' % (
        ('S=SAVE L=LOAD Q=QUIT') if (t.keys or t.hint) else '1-%d=EDIT S=SAVE L=LOAD Q=QUIT' % ni)
    if (t.keys or t.hint) and ni:
        out[2220] = 'ZX=0:ZY=23:GOSUB 1300:PRINT "1-%d=EDIT S=SAVE L=LOAD Q=QUIT";' % ni
    lines = ['%d %s' % (k, out[k]) for k in sorted(out)]
    return '\n'.join(lines) + '\n'


def num(x):
    if isinstance(x, float) and x == int(x) and abs(x) < 1e9:
        return str(int(x))
    return bnum(x) if abs(x) >= 1e9 or (x != 0 and abs(x) < 0.01) else repr(x).replace('0.', '.', 1) if repr(x).startswith('0.') else repr(x)


def readme(t):
    rows = '\n'.join('| %d | %s |' % (i, inp.label) for i, inp in enumerate(t.inputs, 1))
    extra = ''
    if t.keys:
        extra = '\nOther keys:\n\n| Key | Action |\n|---|---|\n' + '\n'.join('| %s | %s |' % (k, h) for k, s, h in t.keys) + '\n'
    notes = ('\n' + '\n'.join(t.notes) + '\n') if t.notes else ''
    return '''# %(title)s

%(desc)s

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
%(rows)s
%(extra)s%(notes)s
`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
''' % dict(title=t.title, desc=' '.join(t.desc), rows=rows, extra=extra, notes=notes)


def run_script(name):
    return '''#!/bin/sh
# builds this tool and starts it in VICE; files you save stay on its disk
set -e
cd "$(dirname "$0")"
../build.sh %(n)s
command -v x64sc >/dev/null || PATH="$PATH:$(ls -d /Applications/vice-*/bin 2>/dev/null | tail -1)"
x64sc -autostart "../build/%(n)s/%(n)s.d64:%(n)s"
''' % dict(n=name)


def write_tool(t, base):
    folder = os.path.join(base, t.name)
    os.makedirs(folder, exist_ok=True)
    open(os.path.join(folder, t.name + '.bas'), 'w').write(render(t))
    open(os.path.join(folder, 'README.md'), 'w').write(readme(t))
    sh = os.path.join(folder, 'build-and-run.sh')
    open(sh, 'w').write(run_script(t.name))
    os.chmod(sh, 0o755)
    return folder


# ---------------------------------------------------------------- tests

def cases(t):
    """[(values, [expected strings])] the defaults first, then one case per entry of t.tests"""
    sets = [[i.default for i in t.inputs]] + [list(c) for c in t.tests]
    out = []
    for vals in sets:
        exp = []
        if t.calc:
            exp = list(t.expect(*vals))
        else:
            skip = False
            for cond, msg in (t.guard or []):
                pass
            for label, expr, fn, kind in t.outs:
                try:
                    v = fn(*vals)
                except (ZeroDivisionError, ValueError, OverflowError):
                    v = None
                if v is None:
                    continue
                exp.append('%s: %s' % (label, shown(v, kind)))
        out.append((vals, exp))
    return out


def test_plan(tools):
    plan = []
    for t in tools:
        cs = cases(t)
        plan.append(dict(name=t.name, inputs=[dict(text=i.text, default=i.default, label=i.label) for i in t.inputs],
                         cases=[dict(values=v, expect=[norm(e) for e in e_]) for v, e_ in cs]))
    return plan

"""Collects every tool spec and runs the commands:

    python3 toolspecs.py write              write the tool folders into ../../tools/
    python3 toolspecs.py plan out.json      the test plan for engine/js/toolcheck.js
    python3 toolspecs.py build outdir       build disks into outdir (for the tests, same as tools/build.sh)
    python3 toolspecs.py list               names
"""
import json
import os
import subprocess
import sys

import toolgen

MODULES = ['tools_math', 'tools_sci', 'tools_money', 'tools_life', 'tools_dates', 'tools_text', 'tools_retro']


def all_tools():
    out = []
    for m in MODULES:
        try:
            mod = __import__(m)
        except ImportError as e:
            if m in str(e):
                continue
            raise
        out += mod.TOOLS
    seen = set()
    for i, t in enumerate(out):
        assert t.name not in seen, 'duplicate ' + t.name
        seen.add(t.name)
        if t.seed is None:
            t.seed = 1 + (i * 37 + 11) % 250
    return out


def build(tools, outdir):
    for t in tools:
        d = os.path.join(outdir, t.name)
        os.makedirs(d, exist_ok=True)
        src = toolgen.render(t).lower().replace('\r', '')
        open(os.path.join(d, t.name + '.lower.bas'), 'w').write(src)
        prg = os.path.join(d, t.name + '.prg')
        subprocess.run(['petcat', '-w2', '-o', prg, '--', os.path.join(d, t.name + '.lower.bas')], check=True, capture_output=True)
        d64 = os.path.join(d, t.name + '.d64')
        if os.path.exists(d64):
            os.remove(d64)
        subprocess.run(['c1541', '-format', t.name[:16].rstrip('-') + ',01', 'd64', d64, '-attach', d64, '-write', prg, t.name[:16].rstrip('-')],
                       check=True, capture_output=True)


if __name__ == '__main__':
    cmd = sys.argv[1]
    tools = all_tools()
    names = sys.argv[3:]
    if names:
        tools = [t for t in tools if t.name in names]
    if cmd == 'write':
        base = os.path.join(toolgen.HERE, '..', '..', 'tools')
        existing = set(os.listdir(base))
        for t in tools:
            if t.name in existing:
                raise SystemExit('tools/%s already exists' % t.name)
            toolgen.write_tool(t, base)
        print('wrote', len(tools))
    elif cmd == 'plan':
        json.dump(toolgen.test_plan(tools), open(sys.argv[2], 'w'), indent=0)
        print('plan for', len(tools))
    elif cmd == 'build':
        build(tools, sys.argv[2])
        print('built', len(tools))
    elif cmd == 'list':
        for t in tools:
            print(t.name)

    elif cmd == 'index':
        import collections
        cats = collections.OrderedDict()
        for t in tools:
            cats.setdefault(t.cat, []).append(t)
        for k, v in cats.items():
            print('### ' + k + '\n')
            print(' · '.join('[%s](%s/README.md)' % (t.title, t.name) for t in v) + '\n')

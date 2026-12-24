"""Assemble a machine code program with xa and put it on a D64 disk (needs xa and VICE's c1541)."""
import os, shutil, subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
ASM = os.path.join(os.path.dirname(HERE), 'asm')


def tool(name):
    p = shutil.which(name)
    if p:
        return p
    import glob
    for d in sorted(glob.glob('/Applications/vice-*/bin'), reverse=True):
        if os.path.exists(os.path.join(d, name)):
            return os.path.join(d, name)
    raise SystemExit('%s not found (install it)' % name)


def assemble(src, prg, extra_inc=()):
    """xa the source file into prg; returns (size, label file text or '')"""
    os.makedirs(os.path.dirname(prg) or '.', exist_ok=True)
    cmd = ['xa', '-XCA65', '-I', ASM, '-l', os.path.abspath(prg) + '.lab', '-o', os.path.abspath(prg), os.path.abspath(src)]
    for i in extra_inc:
        cmd[1:1] = ['-I', i]
    r = subprocess.run(cmd, capture_output=True, text=True, cwd=os.path.dirname(os.path.abspath(src)) or '.')
    if r.returncode:
        raise SystemExit('xa failed for %s:\n%s%s' % (src, r.stdout, r.stderr))
    return os.path.getsize(prg)


def labels(prg):
    d = {}
    try:
        for line in open(prg + '.lab'):
            p = line.strip().split(',')
            if len(p) >= 3:
                d[p[0]] = int(p[1], 16) if all(c in '0123456789abcdefABCDEF' for c in p[1]) else 0
    except OSError:
        pass
    return d


def make_d64(prg, name, d64, keep=True):
    c1541 = tool('c1541')
    if keep and os.path.exists(d64):
        subprocess.run([c1541, '-attach', d64, '-delete', name], capture_output=True)
    else:
        if os.path.exists(d64):
            os.remove(d64)
        subprocess.run([c1541, '-format', name + ',01', 'd64', d64], capture_output=True, check=True)
    subprocess.run([c1541, '-attach', d64, '-write', prg, name], capture_output=True, check=True)

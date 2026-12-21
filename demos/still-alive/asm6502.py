"""A tiny two-pass 6502 assembler, just enough for engine.asm.

Syntax: 'label:', '.org N' (set by assemble()), '.byte a,b,..', '.res N', and the
usual mnemonics. Operands: #imm  #<label  #>label  abs  abs,x  abs,y  (zp),y  a
Expressions: numbers ($hex or decimal), labels, label+N / label-N.
"""
import re

OPS = {
    'lda': dict(imm=0xA9, zp=0xA5, abs=0xAD, absx=0xBD, absy=0xB9, indy=0xB1),
    'sta': dict(zp=0x85, abs=0x8D, absx=0x9D, absy=0x99, indy=0x91),
    'ldx': dict(imm=0xA2, abs=0xAE), 'ldy': dict(imm=0xA0, abs=0xAC),
    'adc': dict(imm=0x69, abs=0x6D), 'sbc': dict(imm=0xE9, abs=0xED),
    'and': dict(imm=0x29), 'ora': dict(imm=0x09, abs=0x0D),
    'cmp': dict(imm=0xC9, abs=0xCD),
    'inc': dict(abs=0xEE, zp=0xE6), 'dec': dict(abs=0xCE),
    'lsr': dict(acc=0x4A, abs=0x4E), 'asl': dict(acc=0x0A), 'ror': dict(acc=0x6A, abs=0x6E),
    'jmp': dict(abs=0x4C), 'jsr': dict(abs=0x20),
    'tax': dict(imp=0xAA), 'tay': dict(imp=0xA8), 'txa': dict(imp=0x8A), 'tya': dict(imp=0x98),
    'inx': dict(imp=0xE8), 'iny': dict(imp=0xC8), 'dex': dict(imp=0xCA), 'dey': dict(imp=0x88),
    'clc': dict(imp=0x18), 'sec': dict(imp=0x38), 'sei': dict(imp=0x78), 'cli': dict(imp=0x58),
    'rts': dict(imp=0x60), 'pha': dict(imp=0x48), 'pla': dict(imp=0x68),
}
BRANCH = {'beq': 0xF0, 'bne': 0xD0, 'bcc': 0x90, 'bcs': 0xB0, 'bpl': 0x10, 'bmi': 0x30}


def num(tok, labels):
    tok = tok.strip()
    m = re.match(r'^([<>]?)(.+?)\s*([+-]\s*\d+|)$', tok)
    pre, base, off = m.group(1), m.group(2), m.group(3).replace(' ', '')
    if base.startswith('$'):
        v = int(base[1:], 16)
    elif base.isdigit():
        v = int(base)
    else:
        v = labels[base]
    if off:
        v += int(off)
    if pre == '<':
        v &= 0xFF
    elif pre == '>':
        v = (v >> 8) & 0xFF
    return v


def parse_operand(op):
    op = op.strip()
    if op == '':
        return 'imp', None
    if op.lower() == 'a':
        return 'acc', None
    if op.startswith('#'):
        return 'imm', op[1:]
    m = re.match(r'^\((.+)\)\s*,\s*y$', op, re.I)
    if m:
        return 'indy', m.group(1)
    m = re.match(r'^(.+),\s*([xy])$', op, re.I)
    if m:
        return 'abs' + m.group(2).lower(), m.group(1)
    return 'abs', op


def assemble(src, org):
    lines = []
    for raw in src.split('\n'):
        s = raw.split(';')[0].strip()
        if s:
            lines.append(s)
    labels = {}
    for pas in (1, 2):
        out = bytearray()
        pc = org
        for s in lines:
            while True:
                m = re.match(r'^([A-Za-z_]\w*):\s*(.*)$', s)
                if not m:
                    break
                labels[m.group(1)] = pc
                s = m.group(2)
            if not s:
                continue
            parts = s.split(None, 1)
            mn = parts[0].lower()
            arg = parts[1] if len(parts) > 1 else ''
            if mn == '.byte':
                for t in arg.split(','):
                    v = num(t, labels) if pas == 2 else 0
                    out.append(v & 0xFF)
                    pc += 1
            elif mn == '.res':
                n = int(arg)
                out += bytes(n)
                pc += n
            elif mn in BRANCH:
                out.append(BRANCH[mn])
                if pas == 2:
                    d = num(arg, labels) - (pc + 2)
                    assert -128 <= d <= 127, f'branch out of range: {s}'
                    out.append(d & 0xFF)
                else:
                    out.append(0)
                pc += 2
            else:
                mode, a = parse_operand(arg)
                table = OPS[mn]
                if mode == 'abs' and 'abs' not in table and 'zp' in table:
                    mode = 'zp'
                if mode == 'abs' and pas == 2 and 'zp' in table and num(a, labels) < 256:
                    mode = 'zp'
                if mode == 'abs' and pas == 1 and 'zp' in table:
                    # decide zero page only for literal small numbers
                    try:
                        if num(a, {}) < 256:
                            mode = 'zp'
                    except KeyError:
                        pass
                if mode == 'indy':
                    mode = 'indy'
                code = table[mode]
                out.append(code)
                if mode in ('imp', 'acc'):
                    pc += 1
                    continue
                v = num(a, labels) if pas == 2 else 0
                if mode in ('imm', 'zp', 'indy'):
                    out.append(v & 0xFF)
                    pc += 2
                else:
                    out += bytes([v & 0xFF, (v >> 8) & 0xFF])
                    pc += 3
    return bytes(out), labels

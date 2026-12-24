"""Helpers that write the assembly for the IRQ chain tables and per-line raster kernels."""


class Chain:
    def __init__(self):
        self.items = []   # (line, handler, vector)

    def add(self, line, handler, vector='irq_entry'):
        self.items.append((line, handler, vector))

    def add_stab(self, first, yscroll=3):
        """the stabilising IRQ for a kernel whose first line is `first` (raster interrupts on a bad line come
        too late and the double IRQ falls through)"""
        n = first - 3
        if is_bad(n, yscroll) or is_bad(n + 1, yscroll):
            raise ValueError('kernel start %d puts the stabiliser on a bad line' % first)
        self.add(n, 'stab_dummy', 'stab1')

    def head(self):
        return 'irq_cnt = %d\n' % len(self.items)

    def tables(self):
        it = self.items
        o = []
        o.append('irq_ln .byt ' + ','.join(str(l & 255) for l, h, v in it))
        o.append('irq_hb .byt ' + ','.join('$80' if l > 255 else '0' for l, h, v in it))
        o.append('irq_al .byt ' + ','.join('<' + h for l, h, v in it))
        o.append('irq_ah .byt ' + ','.join('>' + h for l, h, v in it))
        o.append('irq_vl .byt ' + ','.join('<' + v for l, h, v in it))
        o.append('irq_vh .byt ' + ','.join('>' + v for l, h, v in it))
        return '\n'.join(o) + '\n'


def is_bad(line, yscroll=3):
    return 48 <= line <= 247 and (line & 7) == yscroll


def pad(cycles):
    """instructions that take exactly this many cycles (>= 0, not 1)"""
    out = []
    if cycles == 1:
        raise ValueError('cannot pad 1 cycle')
    if cycles % 2:
        out.append(' bit $ea')
        cycles -= 3
    out += [' nop'] * (cycles // 2)
    return '\n'.join(out)


def bar_kernel(first, count, buf20, buf21, normal=63, bad=23, yscroll=3, label='kernel'):
    """Per-line colour kernel. Iteration i sets the colours for line first+i.
    buf20/buf21 are the label of a colour per line table for $d020 and $d021 (None to skip)."""
    out = [label]
    for i in range(count):
        line = first + i
        body = []
        used = 0
        if buf21:
            body.append(' lda %s+%d' % (buf21, i))
            body.append(' sta $d021')
            used += 8
        if buf20:
            if buf20 != buf21:
                body.append(' lda %s+%d' % (buf20, i))
                used += 4
            body.append(' sta $d020')
            used += 4
        total = bad if is_bad(line, yscroll) else normal
        out.extend(body)
        out.append(pad(total - used))
    return '\n'.join(out) + '\n'


def line_kernel(first, count, writes, tail=None, label='kernel', normal=63, bad=20, yscroll=3):
    """Per line register writes on a stable raster. writes = [(register, table label), ...]
    Iteration i sets the registers for raster line first+i from table[i] (two different tables
    at most on bad lines). tail = (pre lines, pre cycles, post lines): pre runs at the end of
    the last iteration, post right after it (at the start of the next line)."""
    by_tab = {}
    for reg, tab in writes:
        by_tab.setdefault(tab, []).append(reg)
    out = [label]
    for i in range(count):
        line = first + i
        budget = bad if is_bad(line, yscroll) else normal
        body, used = [], 0
        for tab, regs in by_tab.items():
            body.append(' lda %s+%d' % (tab, i))
            used += 4
            for reg in regs:
                body.append(' sta %s' % reg)
                used += 4
        pre = []
        if tail and i == count - 1:
            pre = tail[0]
            used += tail[1]
        left = budget - used
        if left < 0 or left == 1:
            raise ValueError('kernel line %d does not fit (budget %d, used %d)' % (line, budget, used))
        out += body
        if left:
            out.append(pad(left))
        out += pre
    if tail:
        out += tail[2]
    return '\n'.join(out) + '\n'

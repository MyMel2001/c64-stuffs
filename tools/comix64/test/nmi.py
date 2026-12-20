#!/usr/bin/env python3
"""Run telnet's NMI driver against a model of the C64 Ultimate's ACIA.

The model follows fpga/io/acia/vhdl_source/acia6551.vhd in GideonZ/1541ultimate,
with the modem defaults (RTS handshake on, Rx pushback off): RTS stops the next
byte, an unread byte is silently overwritten, the interrupt line stays up until
status is read, and a byte that lands while the interrupt is off raises none.

usage: nmi.py [telnet.bas]
"""
import os, random, sys

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "src", "telnet.bas")
CODE = [int(n) for line in open(SRC) if line.startswith("data ") for n in line[5:].split(",")]
ORG, BUF, HEAD, TAIL = 828, 0xCF00, 679, 680

class Machine:
    def __init__(self, data, byte_cycles, read_cycles, seed):
        self.mem = bytearray(65536)
        self.mem[ORG:ORG + len(CODE)] = bytes(CODE)
        self.fifo = list(data)
        self.byte_cycles, self.read_cycles = byte_cycles, read_cycles
        self.cmd, self.irq, self.full, self.data = 9, False, False, 0
        self.wait = 0               # cycles until the next byte may move
        self.line = False           # NMI line, to find edges
        self.pending = False
        self.got = []
        self.rand = random.Random(seed)

    def tick(self, n):
        for _ in range(n):
            if self.wait:
                if self.cmd & 12: self.wait -= 1        # held while RTS is dropped
            elif self.fifo and self.cmd & 1 and self.cmd & 12:
                self.data, self.full = self.fifo.pop(0), True
                if not self.cmd & 2: self.irq = True
                self.wait = self.byte_cycles
            level = self.irq and self.cmd & 1
            if level and not self.line: self.pending = True
            self.line = bool(level)

    def read(self, a):
        if a == 0xDE00:
            self.full = False
            return self.data
        if a == 0xDE01:
            v = (0x80 if self.irq else 0) | (8 if self.full else 0) | 16
            self.irq = False
            return v
        return self.mem[a]

    def write(self, a, v):
        if a == 0xDE02: self.cmd = v
        else: self.mem[a] = v

    def nmi(self):
        pc, a, x, y, z, c, stack = ORG, 0, 0, 0, False, False, []
        def word():
            return self.mem[pc] | self.mem[pc + 1] << 8
        while True:
            op = self.mem[pc]; pc += 1
            self.tick(4)
            if op == 0x48: stack.append(a)
            elif op == 0x68: a = stack.pop()
            elif op == 0x8A: a = x
            elif op == 0x98: a = y
            elif op == 0xAA: x = a
            elif op == 0xA8: y = a
            elif op == 0xA9: a = self.mem[pc]; pc += 1
            elif op == 0x29: a &= self.mem[pc]; z = a == 0; pc += 1
            elif op == 0xC9: c = a >= self.mem[pc]; z = a == self.mem[pc]; pc += 1
            elif op in (0xD0, 0xF0, 0x90):
                off = self.mem[pc]; pc += 1
                if {0xD0: not z, 0xF0: z, 0x90: not c}[op]:
                    pc += off - 256 if off > 127 else off
            elif op == 0xAD: a = self.read(word()); pc += 2
            elif op == 0xAE: x = self.read(word()); pc += 2
            elif op == 0x8D: self.write(word(), a); pc += 2
            elif op == 0x8E: self.write(word(), x); pc += 2
            elif op == 0x9D: self.write(word() + x, a); pc += 2
            elif op == 0xE8: x = (x + 1) & 255; z = x == 0
            elif op == 0xEC: v = self.read(word()); c = x >= v; z = x == v; pc += 2
            elif op == 0x38: c = True
            elif op == 0xED: a = (a - self.read(word()) - (not c)) & 255; pc += 2
            elif op == 0x4C: return                     # handed on to the kernal
            elif op == 0x40: return
            else: raise ValueError("opcode %02x" % op)

    def run(self, total):
        next_read, idle = 0, 0
        clock = 0
        while len(self.got) < total and idle < 2000:
            if self.pending:
                self.pending = False
                self.nmi()
            step = self.rand.randint(1, 7)
            self.tick(step)
            clock += step
            if clock >= next_read:                      # telnet.bas @rxs
                next_read = clock + self.rand.randint(1, self.read_cycles)
                t = self.mem[TAIL]
                if t == self.mem[HEAD]:
                    self.cmd = 9
                    idle += 1
                else:
                    self.got.append(self.mem[BUF + t])
                    self.mem[TAIL] = (t + 1) & 255
                    idle = 0
        return self.got

def main():
    data = bytes(random.Random(1).randrange(256) for _ in range(700))
    failed = 0
    # cycles per byte at 1 MHz: 260 is 38400 baud. the driver itself needs about 100
    for byte_cycles in (260, 520, 2000):
        for read_cycles in (50, 600, 5000):
            for seed in range(2):
                got = Machine(data, byte_cycles, read_cycles, seed).run(len(data))
                if bytes(got) != data:
                    failed += 1
                    print("FAIL byte=%d read=%d seed=%d: got %d of %d" %
                          (byte_cycles, read_cycles, seed, len(got), len(data)))
    print("%d of 18 cases lost data" % failed)
    sys.exit(1 if failed else 0)

if __name__ == "__main__":
    main()

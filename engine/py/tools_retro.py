"""C64 programmer's tools."""
import math
from toolgen import Tool, N, I, T, bnum, rnd

TOOLS = []


def add(*a, **k):
    t = Tool(*a, **k)
    t.cat = 'C64 utilities'
    TOOLS.append(t)
    return t


# BASIC subroutines: @hx V (0-65535) to the four hex digits H$ ; @bn V (0-255) to the eight bits B$
HEX_INIT = 'DIM HP(3):HP(0)=1:HP(1)=16:HP(2)=256:HP(3)=4096'
HEX_SUB = ['@hx H$="":FOR K=3 TO 0 STEP -1:Q=INT(V/HP(K)):V=V-Q*HP(K):H$=H$+MID$("0123456789ABCDEF",Q+1,1):NEXT K:RETURN']
BIN_SUB = ['@bn B$="":FOR K=7 TO 0 STEP -1:Q=INT(V/BP(K)):V=V-Q*BP(K):B$=B$+MID$("01",Q+1,1):NEXT K:RETURN']


def hx(v, n=4):
    return ('%0' + str(n) + 'X') % v


# ---------------------------------------------------------------- SID frequency

PAL, NTSC = 985248.0, 1022730.0

add('sid-frequency', 'SID Frequency',
    ['The SID frequency register value for a', 'pitch in Hz, with the two bytes to POKE.'],
    [N('FREQUENCY HZ', 440, 1, 3900), I('CHIP 1=PAL 2=NTSC', 1, 1, 2)],
    pre=['I=985248:IF B=2 THEN I=1022730', 'J=INT(A*16777216/I+.5)', 'K=INT(J/256)'],
    outs=[('REGISTER VALUE', 'J', lambda hz, c: math.floor(hz * 16777216 / (PAL if c == 1 else NTSC) + .5), 'raw'),
          ('HIGH BYTE', 'K', lambda hz, c: math.floor(hz * 16777216 / (PAL if c == 1 else NTSC) + .5) // 256, 'raw'),
          ('LOW BYTE', 'J-256*K', lambda hz, c: math.floor(hz * 16777216 / (PAL if c == 1 else NTSC) + .5) % 256, 'raw'),
          ('ACTUAL HZ', 'J*I/16777216', lambda hz, c: math.floor(hz * 16777216 / (PAL if c == 1 else NTSC) + .5) * (PAL if c == 1 else NTSC) / 16777216, 'r2')],
    notes=['POKE 54273,high and POKE 54272,low for voice 1.'],
    tests=[[261.63, 1], [1000, 2], [27.5, 1], [3520, 1]])

# ---------------------------------------------------------------- ADSR

ATT = [2, 8, 16, 24, 38, 56, 68, 80, 100, 250, 500, 800, 1000, 3000, 5000, 8000]
DEC = [6, 24, 48, 72, 114, 168, 204, 240, 300, 750, 1500, 2400, 3000, 9000, 15000, 24000]

add('adsr-calc', 'SID Envelope',
    ['The two ADSR register bytes and the real', 'times from the four envelope numbers.'],
    [I('ATTACK 0-15', 2, 0, 15), I('DECAY 0-15', 9, 0, 15), I('SUSTAIN 0-15', 8, 0, 15), I('RELEASE 0-15', 4, 0, 15)],
    init=['DIM AT(15),DC(15):FOR I=0 TO 15:READ AT(I):NEXT I:FOR I=0 TO 15:READ DC(I):NEXT I:RETURN',
          'DATA 2,8,16,24,38,56,68,80,100,250,500,800,1000,3000,5000,8000',
          'DATA 6,24,48,72,114,168,204,240,300,750,1500,2400,3000,9000,15000,24000'],
    pre=[],
    outs=[('AD BYTE', 'A*16+B', lambda a, d, s, r: a * 16 + d, 'raw'),
          ('SR BYTE', 'C*16+D', lambda a, d, s, r: s * 16 + r, 'raw'),
          ('ATTACK MS', 'AT(A)', lambda a, d, s, r: ATT[a], 'raw'),
          ('DECAY MS', 'DC(B)', lambda a, d, s, r: DEC[d], 'raw'),
          ('RELEASE MS', 'DC(D)', lambda a, d, s, r: DEC[r], 'raw'),
          ('SUSTAIN PERCENT', 'INT(C*100/15+.5)', lambda a, d, s, r: math.floor(s * 100 / 15 + .5), 'raw')],
    notes=['POKE 54277,AD and POKE 54278,SR for voice 1.'],
    tests=[[0, 0, 15, 0], [15, 15, 0, 15], [5, 7, 10, 12]])

# ---------------------------------------------------------------- VIC layout

add('vic-layout', 'VIC Memory Layout',
    ['Addresses and register values for a VIC', 'bank with a screen and character set.'],
    [I('VIC BANK 0-3', 1, 0, 3), I('SCREEN BLOCK 0-15', 1, 0, 15), I('CHAR BLOCK 0-7', 2, 0, 7)],
    init=[HEX_INIT + ':RETURN'],
    calc=['G=A*16384:V=G:GOSUB @hx:PRINT "BANK AT: $";H$;" (";G;")"',
          'V=G+B*1024:S=V:GOSUB @hx:PRINT "SCREEN: $";H$;" (";S;")"',
          'V=G+C*2048:S=V:GOSUB @hx:PRINT "CHARSET: $";H$;" (";S;")"',
          'V=B*16+C*2:S=V:GOSUB @hx:PRINT "D018 VALUE: $";RIGHT$(H$,2);" (";S;")"',
          'PRINT "DD00 BITS 0-1: ";3-A',
          'V=G+B*1024+1016:S=V:GOSUB @hx:PRINT "SPRITE POINTERS: $";H$',
          'IF A=0 OR A=2 THEN IF C=2 OR C=3 THEN PRINT "NOTE: THE ROM FONT SHOWS HERE"',
          'RETURN'] + HEX_SUB,
    expect=lambda a, b, c: ['BANK AT: $%s (%d)' % (hx(a * 16384), a * 16384),
                            'SCREEN: $%s (%d)' % (hx(a * 16384 + b * 1024), a * 16384 + b * 1024),
                            'CHARSET: $%s (%d)' % (hx(a * 16384 + c * 2048), a * 16384 + c * 2048),
                            'D018 VALUE: $%s (%d)' % (hx(b * 16 + c * 2, 2), b * 16 + c * 2),
                            'DD00 BITS 0-1: %d' % (3 - a), 'SPRITE POINTERS: $%s' % hx(a * 16384 + b * 1024 + 1016)],
    tests=[[0, 1, 2], [3, 15, 7], [2, 4, 0]])

# ---------------------------------------------------------------- sprite coordinates

add('sprite-coords', 'Sprite Coordinates',
    ['The VIC registers that place a sprite at', 'a spot on the screen, and the matching', 'text row and column.'],
    [I('X (24-343 SHOWN)', 160, 0, 511), I('Y (50-249 SHOWN)', 120, 0, 255)],
    calc=['H=0:IF A>255 THEN H=1',
          'PRINT "X LOW BYTE (53248+2N): ";A-256*H',
          'PRINT "X HIGH BIT (53264): ";H',
          'PRINT "Y BYTE (53249+2N): ";B',
          'PRINT "TEXT COLUMN: ";INT((A-24)/8)',
          'PRINT "TEXT ROW: ";INT((B-50)/8)',
          'IF A<24 OR A>343 OR B<50 OR B>249 THEN PRINT "OUTSIDE THE VISIBLE SCREEN"',
          'RETURN'],
    expect=lambda x, y: ['X LOW BYTE (53248+2N): %d' % (x % 256), 'X HIGH BIT (53264): %d' % (x // 256), 'Y BYTE (53249+2N): %d' % y,
                         'TEXT COLUMN: %d' % math.floor((x - 24) / 8), 'TEXT ROW: %d' % math.floor((y - 50) / 8)] +
                        (['OUTSIDE THE VISIBLE SCREEN'] if x < 24 or x > 343 or y < 50 or y > 249 else []),
    tests=[[24, 50], [343, 249], [300, 200], [5, 10]])

# ---------------------------------------------------------------- twos complement


def tc(v):
    u16 = v & 0xFFFF
    return u16


add('twos-complement', "Two's Complement",
    ['How a signed number is stored in 8 and', '16 bits, in hex and binary.'],
    [I('DECIMAL VALUE', -100, -32768, 32767)],
    init=[HEX_INIT + ':DIM BP(7):FOR I=0 TO 7:BP(I)=2^I:NEXT I:RETURN'.replace('2^I', 'INT(2^I+.5)')],
    calc=['W=A:IF W<0 THEN W=W+65536',
          'V=W:GOSUB @hx:PRINT "16 BIT HEX: $";H$',
          'V=W-256*INT(W/256):L=V:GOSUB @bn:PRINT "LOW BYTE BINARY: ";B$',
          'V=INT(W/256):GOSUB @bn:PRINT "HIGH BYTE BINARY: ";B$',
          'PRINT "UNSIGNED 16 BIT: ";W',
          'IF A<-128 OR A>127 THEN PRINT "DOES NOT FIT IN 8 BITS":RETURN',
          'V=A:IF V<0 THEN V=V+256',
          'PRINT "8 BIT UNSIGNED: ";V',
          'RETURN'] + HEX_SUB + BIN_SUB,
    expect=lambda a: ['16 BIT HEX: $%s' % hx(a & 0xFFFF), 'LOW BYTE BINARY: %s' % format(a & 0xFF, '08b'),
                      'HIGH BYTE BINARY: %s' % format((a & 0xFFFF) >> 8, '08b'), 'UNSIGNED 16 BIT: %d' % (a & 0xFFFF)] +
                     (['8 BIT UNSIGNED: %d' % (a & 0xFF)] if -128 <= a <= 127 else ['DOES NOT FIT IN 8 BITS']),
    tests=[[1], [-1], [127], [-128], [300], [-32768], [32767], [0]])

# ---------------------------------------------------------------- bit logic

add('bit-logic', 'Bit Logic',
    ['AND, OR, EOR and NOT of two bytes, with', 'the bits and the shifts.'],
    [I('BYTE A', 202, 0, 255), I('BYTE B', 60, 0, 255)],
    init=['DIM BP(7):FOR I=0 TO 7:BP(I)=INT(2^I+.5):NEXT I:RETURN'],
    calc=['V=A:GOSUB @bn:PRINT "A     ";B$',
          'V=B:GOSUB @bn:PRINT "B     ";B$',
          'V=A AND B:GOSUB @bn:PRINT "AND   ";B$;" ";A AND B',
          'V=A OR B:GOSUB @bn:PRINT "OR    ";B$;" ";A OR B',
          'E=(A OR B)-(A AND B):V=E:GOSUB @bn:PRINT "EOR   ";B$;" ";E',
          'E=255-A:V=E:GOSUB @bn:PRINT "NOT A ";B$;" ";E',
          'E=A*2-256*INT(A*2/256):V=E:GOSUB @bn:PRINT "ASL A ";B$;" ";E',
          'E=INT(A/2):V=E:GOSUB @bn:PRINT "LSR A ";B$;" ";E',
          'RETURN'] + BIN_SUB,
    expect=lambda a, b: ['A %s' % format(a, '08b'), 'B %s' % format(b, '08b'), 'AND %s %d' % (format(a & b, '08b'), a & b),
                         'OR %s %d' % (format(a | b, '08b'), a | b), 'EOR %s %d' % (format(a ^ b, '08b'), a ^ b),
                         'NOT A %s %d' % (format(255 - a, '08b'), 255 - a), 'ASL A %s %d' % (format((a * 2) & 255, '08b'), (a * 2) & 255),
                         'LSR A %s %d' % (format(a // 2, '08b'), a // 2)],
    tests=[[255, 0], [170, 85], [1, 128]])

# ---------------------------------------------------------------- branch offset

add('branch-calc', 'Branch Offset',
    ['The relative offset byte for a 6502', 'branch instruction, from its address to', 'the target.'],
    [I('BRANCH ADDRESS', 2064, 0, 65535), I('TARGET ADDRESS', 2050, 0, 65535)],
    init=[HEX_INIT + ':RETURN'],
    calc=['D=B-(A+2)',
          'PRINT "OFFSET: ";D',
          'IF D<-128 OR D>127 THEN PRINT "OUT OF RANGE (-128 TO 127)":RETURN',
          'V=D:IF V<0 THEN V=V+256',
          'GOSUB @hx:PRINT "OFFSET BYTE: $";RIGHT$(H$,2)',
          'V=A:GOSUB @hx:PRINT "BRANCH AT: $";H$',
          'V=B:GOSUB @hx:PRINT "TARGET AT: $";H$',
          'RETURN'] + HEX_SUB,
    expect=lambda a, b: (lambda d: ['OFFSET: %d' % d] + (['OUT OF RANGE (-128 TO 127)'] if d < -128 or d > 127 else
                                                        ['OFFSET BYTE: $%s' % hx(d & 255, 2), 'BRANCH AT: $%s' % hx(a), 'TARGET AT: $%s' % hx(b)]))(b - (a + 2)),
    tests=[[2064, 2100], [49152, 49152], [3000, 2800], [4096, 4226]])

# ---------------------------------------------------------------- memory region

REG = [(255, 'ZERO PAGE'), (511, 'STACK'), (1023, 'KERNAL AND BASIC WORKSPACE'), (2039, 'SCREEN RAM (DEFAULT)'),
       (2047, 'SPRITE POINTERS (DEFAULT)'), (40959, 'BASIC PROGRAM AND VARIABLES'), (49151, 'BASIC ROM OR RAM'),
       (53247, 'FREE RAM (SYS AREA)'), (53294, 'VIC-II REGISTERS'), (54271, 'VIC-II REGISTER MIRRORS'), (54300, 'SID REGISTERS'),
       (55295, 'SID MIRRORS'), (56319, 'COLOUR RAM'), (56335, 'CIA 1'), (56575, 'CIA 1 MIRRORS'), (56591, 'CIA 2'),
       (57343, 'CIA 2 MIRRORS AND I/O AREAS'), (65535, 'KERNAL ROM OR RAM')]


def _region(a):
    for hi, nm in REG:
        if a <= hi:
            return nm


add('memory-region', 'Memory Region',
    ['What lives at a C64 address: RAM, ROM,', 'or a chip.'],
    [I('ADDRESS', 54272, 0, 65535)],
    init=['DIM RH(17),RN$(17):FOR I=0 TO 17:READ RH(I),RN$(I):NEXT I:' + HEX_INIT + ':RETURN',
          'DATA 255,ZERO PAGE,511,STACK,1023,KERNAL AND BASIC WORKSPACE,2039,SCREEN RAM (DEFAULT),2047,SPRITE POINTERS (DEFAULT)',
          'DATA 40959,BASIC PROGRAM AND VARIABLES,49151,BASIC ROM OR RAM,53247,FREE RAM (SYS AREA),53294,VIC-II REGISTERS',
          'DATA 54271,VIC-II REGISTER MIRRORS,54300,SID REGISTERS,55295,SID MIRRORS,56319,COLOUR RAM,56335,CIA 1',
          'DATA 56575,CIA 1 MIRRORS,56591,CIA 2,57343,CIA 2 MIRRORS AND I/O AREAS,65535,KERNAL ROM OR RAM'],
    calc=['V=A:GOSUB @hx:PRINT "HEX: $";H$',
          'FOR I=0 TO 17:IF A<=RH(I) THEN PRINT RN$(I):GOTO @nx',
          'NEXT I',
          '@nx PRINT "PAGE: ";INT(A/256)',
          'RETURN'] + HEX_SUB,
    expect=lambda a: ['HEX: $%s' % hx(a), _region(a), 'PAGE: %d' % (a // 256)],
    tests=[[0], [53280], [1024], [49152], [55296], [65534], [2048], [56320]])

# ---------------------------------------------------------------- disk blocks

add('disk-blocks', 'Disk Blocks',
    ['How many blocks of a 1541 disk a file of', 'some size takes up (254 bytes a block).'],
    [I('FILE BYTES', 20000, 0, 1000000), I('FILES OF THAT SIZE', 5, 1, 1000)],
    pre=['I=INT((A+253)/254):IF I<1 THEN I=1', 'J=I*B'],
    outs=[('BLOCKS EACH', 'I', lambda s, n: max(1, math.ceil(s / 254)), 'raw'),
          ('BLOCKS TOTAL', 'J', lambda s, n: max(1, math.ceil(s / 254)) * n, 'raw'),
          ('FREE ON A DISK', '664-J', lambda s, n: 664 - max(1, math.ceil(s / 254)) * n, 'raw'),
          ('FILES THAT FIT', 'INT(664/I)', lambda s, n: 664 // max(1, math.ceil(s / 254)), 'raw'),
          ('DISK SIDES NEEDED', 'INT((J+663)/664)', lambda s, n: math.ceil(max(1, math.ceil(s / 254)) * n / 664), 'raw')],
    notes=['A 1541 disk holds 664 free blocks. The calculation ignores the 144 directory entries limit.'],
    tests=[[254, 1], [255, 3], [100000, 4], [0, 2]])

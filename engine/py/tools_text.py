"""Text, cipher and code-check tools."""
import math
from toolgen import Tool, N, I, T, bnum

TOOLS = []


def add(*a, **k):
    t = Tool(*a, **k)
    t.cat = 'Text and codes'
    TOOLS.append(t)
    return t


# ---------------------------------------------------------------- rail fence

def _rails(n, l):
    cyc = 2 * (n - 1)
    return [(i % cyc) if (i % cyc) < n else cyc - (i % cyc) for i in range(l)]


def rail(text, n, mode):
    l = len(text)
    r = _rails(n, l)
    order = [i for k in range(n) for i in range(l) if r[i] == k]
    if mode == 1:
        return ''.join(text[i] for i in order)
    out = [''] * l
    for pos, i in enumerate(order):
        out[i] = text[pos]
    return ''.join(out)


add('rail-fence', 'Rail Fence Cipher',
    ['Writes a message in a zigzag over some', 'rails and reads it off row by row.'],
    [T('MESSAGE', 'WE ARE DISCOVERED', 30), I('RAILS 2-6', 3, 2, 6), I('MODE 1=ENCODE 2=DECODE', 1, 1, 2)],
    init=['DIM XX(60),CC$(60):RETURN'],
    calc=['L=LEN(A$):IF L=0 THEN PRINT "TYPE A MESSAGE":RETURN',
          'Q=2*(B-1):N=0',
          'FOR R=0 TO B-1:FOR I=0 TO L-1:K=I-Q*INT(I/Q):IF K>=B THEN K=Q-K',
          'IF K=R THEN XX(N)=I:N=N+1',
          'NEXT I:NEXT R',
          'T$=""',
          'FOR I=0 TO L-1:CC$(I)="":NEXT I',
          'FOR I=0 TO L-1:IF C=1 THEN T$=T$+MID$(A$,XX(I)+1,1)',
          'IF C=2 THEN CC$(XX(I))=MID$(A$,I+1,1)',
          'NEXT I',
          'IF C=2 THEN FOR I=0 TO L-1:T$=T$+CC$(I):NEXT I',
          'PRINT "RESULT:":PRINT T$',
          'RETURN'],
    expect=lambda a, n, m: ['RESULT:', rail(a, n, m)],
    tests=[['HELLO WORLD', 2, 1], ['WEAREDISCOVERED', 3, 1], ['WECRLTEERDSOEEFEAOCAIVDEN', 3, 2], ['THE QUICK BROWN FOX', 5, 1]])
TOOLS[-1].calc[7] = 'FOR I=0 TO L-1:IF C=1 THEN T$=T$+MID$(A$,XX(I)+1,1)'

# ---------------------------------------------------------------- affine


def affine(text, a, b, mode):
    out = ''
    inv = next((x for x in range(1, 26) if (a * x) % 26 == 1), 0)
    for ch in text:
        if 'A' <= ch <= 'Z':
            x = ord(ch) - 65
            y = (a * x + b) % 26 if mode == 1 else (inv * (x - b)) % 26
            out += chr(65 + y)
        else:
            out += ch
    return out


add('affine-cipher', 'Affine Cipher',
    ['Each letter X becomes (A*X + B) mod 26.', 'A must have no factor 2 or 13.'],
    [T('MESSAGE', 'AFFINE CIPHER', 30), I('KEY A', 5, 1, 25), I('KEY B', 8, 0, 25), I('MODE 1=ENCODE 2=DECODE', 1, 1, 2)],
    calc=['IF B-2*INT(B/2)=0 OR B-13*INT(B/13)=0 THEN PRINT "A MUST BE ODD AND NOT 13":RETURN',
          'M=0:FOR I=1 TO 25:IF (B*I)-26*INT(B*I/26)=1 THEN M=I',
          'NEXT I',
          'T$="":FOR I=1 TO LEN(A$):X=ASC(MID$(A$,I,1)):IF X<65 OR X>90 THEN T$=T$+CHR$(X):GOTO @nx',
          'X=X-65:IF D=1 THEN Y=(B*X+C)',
          'IF D=2 THEN Y=M*(X-C)+26*100',
          'Y=Y-26*INT(Y/26):T$=T$+CHR$(Y+65)',
          '@nx NEXT I',
          'PRINT "RESULT:":PRINT T$',
          'RETURN'],
    expect=lambda a, ka, kb, m: ['RESULT:', affine(a, ka, kb, m)],
    tests=[['HELLO', 5, 8, 1], ['MJQQT', 5, 21, 2], ['THE EAGLE HAS LANDED', 9, 3, 1], ['A MUST', 15, 0, 1]])
TOOLS[-1].tests = [['HELLO', 5, 8, 1], ['IFMMP', 7, 0, 2], ['THE EAGLE HAS LANDED', 9, 3, 1], ['LOOK AT ME', 15, 4, 1]]
TOOLS[-1].calc[2] = 'NEXT I'

# ---------------------------------------------------------------- polybius

SQ = 'ABCDEFGHIKLMNOPQRSTUVWXYZ'


def polybius(text, mode):
    if mode == 1:
        out = []
        for ch in text:
            if 'A' <= ch <= 'Z':
                c = 'I' if ch == 'J' else ch
                k = SQ.index(c)
                out.append('%d%d' % (k // 5 + 1, k % 5 + 1))
            elif ch == ' ':
                out.append('/')
        return ' '.join(out)
    return ''


add('polybius-square', 'Polybius Square',
    ['Letters as row and column numbers in a', '5 by 5 square (I and J share a place).'],
    [T('MESSAGE', 'HELLO WORLD', 30)],
    calc=['T$="":FOR I=1 TO LEN(A$):C$=MID$(A$,I,1)',
          'IF C$=" " THEN T$=T$+"/ ":GOTO @nx',
          'IF C$<"A" OR C$>"Z" THEN @nx',
          'IF C$="J" THEN C$="I"',
          'X=ASC(C$)-65:IF X>9 THEN X=X-1',
          'T$=T$+MID$(STR$(INT(X/5)+1),2)+MID$(STR$(X-5*INT(X/5)+1),2)+" "',
          '@nx NEXT I',
          'PRINT "RESULT:":PRINT T$',
          'RETURN'],
    expect=lambda a: ['RESULT:', polybius(a, 1).replace('/', '/')],
    tests=[['A'], ['THE QUICK JUMP'], ['ZEBRA']])

# ---------------------------------------------------------------- letter numbers


def numerology(text):
    letters = [ord(c) - 64 for c in text if 'A' <= c <= 'Z']
    s = sum(letters)
    p = sum((x - 1) % 9 + 1 for x in letters)
    r = p
    while r > 9:
        r = sum(int(c) for c in str(r))
    return letters, s, p, r


add('letter-numbers', 'Letter Numbers',
    ['A=1 ... Z=26 for a name or word, the total', 'and its numerology root (A=1 ... I=9, J=1).'],
    [T('NAME OR WORD', 'COMMODORE', 20)],
    calc=['S=0:P=0:T$=""',
          'FOR I=1 TO LEN(A$):X=ASC(MID$(A$,I,1))-64:IF X<1 OR X>26 THEN @nx',
          'S=S+X:P=P+X-9*INT((X-1)/9)',
          'T$=T$+MID$(STR$(X),2)+" "',
          '@nx NEXT I',
          'R=P:IF R<10 THEN @ok',
          '@lp R=INT(R/10)+R-10*INT(R/10):IF R>=10 THEN @lp',
          '@ok PRINT "NUMBERS: ";T$',
          'PRINT "TOTAL: ";S',
          'PRINT "DIGIT TOTAL: ";P',
          'PRINT "ROOT NUMBER: ";R',
          'RETURN'],
    expect=lambda a: (lambda r: ['NUMBERS: ' + ' '.join(map(str, r[0])), 'TOTAL: %d' % r[1], 'DIGIT TOTAL: %d' % r[2], 'ROOT NUMBER: %d' % r[3]])(numerology(a)),
    tests=[['C64'], ['ABC'], ['THE QUICK BROWN FOX']])
TOOLS[-1].tests = [['ABC'], ['SID CHIP'], ['THE QUICK BROWN FOX']]

# ---------------------------------------------------------------- scrabble

SCR = {}
for pts, letters in [(1, 'EAIONRTLSU'), (2, 'DG'), (3, 'BCMP'), (4, 'FHVWY'), (5, 'K'), (8, 'JX'), (10, 'QZ')]:
    for ch in letters:
        SCR[ch] = pts


def scrabble(word, mult):
    s = sum(SCR.get(c, 0) for c in word) * (1, 2, 3)[mult - 1]
    return s


add('scrabble-score', 'Scrabble Score',
    ['The tile points of a word in English', 'Scrabble, with a word multiplier.'],
    [T('WORD', 'QUIZZICAL', 15), I('WORD MULTIPLIER 1-3', 1, 1, 3)],
    init=['DIM LV(26):FOR I=1 TO 26:READ LV(I):NEXT I:RETURN',
          'DATA 1,3,3,2,1,4,2,4,1,8,5,1,3,1,1,3,10,1,1,1,1,4,4,8,4,10'],
    calc=['S=0:FOR I=1 TO LEN(A$):X=ASC(MID$(A$,I,1))-64:IF X>=1 AND X<=26 THEN S=S+LV(X)',
          'NEXT I',
          'PRINT "LETTERS: ";LEN(A$)',
          'PRINT "TILE POINTS: ";S',
          'PRINT "WITH MULTIPLIER: ";S*B',
          'IF LEN(A$)>=7 THEN PRINT "SEVEN TILES: ADD 50 FOR A BINGO"',
          'RETURN'],
    expect=lambda w, m: ['LETTERS: %d' % len(w), 'TILE POINTS: %d' % scrabble(w, 1), 'WITH MULTIPLIER: %d' % scrabble(w, m)],
    tests=[['CAT', 3], ['JAZZ', 2], ['SIDE', 1]])

# ---------------------------------------------------------------- luhn


def luhn_ok(s):
    d = [int(c) for c in s[::-1]]
    tot = 0
    for i, x in enumerate(d):
        if i % 2:
            x *= 2
            if x > 9:
                x -= 9
        tot += x
    return tot % 10 == 0, tot


def luhn_check_digit(body):
    for c in range(10):
        if luhn_ok(body + str(c))[0]:
            return c


add('luhn-check', 'Luhn Check',
    ['Checks the check digit of card, IMEI and', 'similar numbers, and works out the digit', 'to add to a number.'],
    [T('NUMBER', '4539578763621486', 19)],
    calc=['L=LEN(A$):IF L<2 THEN PRINT "TYPE THE DIGITS":RETURN',
          'S=0:FOR I=1 TO L:X=VAL(MID$(A$,L-I+1,1)):IF I-2*INT(I/2)=0 THEN X=X*2:IF X>9 THEN X=X-9',
          'S=S+X:NEXT I',
          'PRINT "DIGITS: ";L',
          'IF S-10*INT(S/10)=0 THEN PRINT "VALID":GOTO @nx',
          'PRINT "NOT VALID"',
          '@nx S=0:FOR I=1 TO L:X=VAL(MID$(A$,L-I+1,1)):IF I-2*INT(I/2)=1 THEN X=X*2:IF X>9 THEN X=X-9',
          'S=S+X:NEXT I',
          'PRINT "CHECK DIGIT TO ADD: ";(10-(S-10*INT(S/10)))-10*INT((10-(S-10*INT(S/10)))/10)',
          'RETURN'],
    expect=lambda a: ['DIGITS: %d' % len(a), 'VALID' if luhn_ok(a)[0] else 'NOT VALID', 'CHECK DIGIT TO ADD: %d' % luhn_check_digit(a)],
    tests=[['79927398713'], ['79927398710'], ['49927398716'], ['1234567812345670']])
TOOLS[-1].calc[1] = 'S=0:FOR I=1 TO L:X=VAL(MID$(A$,L-I+1,1)):IF I-2*INT(I/2)=0 THEN X=X*2:IF X>9 THEN X=X-9'

# ---------------------------------------------------------------- isbn


def isbn_info(s):
    if len(s) == 10:
        tot = sum((10 - i) * (10 if c == 'X' else int(c)) for i, c in enumerate(s))
        ok = tot % 11 == 0
        body = '978' + s[:9]
        chk = (10 - sum(int(c) * (1 if i % 2 == 0 else 3) for i, c in enumerate(body)) % 10) % 10
        return ok, body + str(chk)
    tot = sum(int(c) * (1 if i % 2 == 0 else 3) for i, c in enumerate(s))
    ok = tot % 10 == 0
    return ok, None


add('isbn-check', 'ISBN Check',
    ['Checks an ISBN-10 or ISBN-13 and turns a', 'ten digit one into thirteen digits.'],
    [T('ISBN (NO DASHES)', '0306406152', 13)],
    calc=['L=LEN(A$):IF L<>10 AND L<>13 THEN PRINT "NEEDS 10 OR 13 CHARACTERS":RETURN',
          'S=0:IF L=13 THEN @t13',
          'FOR I=1 TO 10:C$=MID$(A$,I,1):X=VAL(C$):IF C$="X" THEN X=10',
          'S=S+(11-I)*X:NEXT I',
          'IF S-11*INT(S/11)=0 THEN PRINT "VALID ISBN-10":GOTO @cv',
          'PRINT "NOT VALID":GOTO @cv',
          '@t13 FOR I=1 TO 13:S=S+VAL(MID$(A$,I,1))*(1+2*(I-2*INT(I/2)=0)*-1):NEXT I',
          'IF S-10*INT(S/10)=0 THEN PRINT "VALID ISBN-13":RETURN',
          'PRINT "NOT VALID":RETURN',
          '@cv T$="978"+LEFT$(A$,9):S=0:FOR I=1 TO 12:S=S+VAL(MID$(T$,I,1))*(1-2*(I-2*INT(I/2)=0)):NEXT I',
          'PRINT "ISBN-13: ";T$+MID$(STR$((10-S+10*INT(S/10)) - 10*INT((10-S+10*INT(S/10))/10)),2)',
          'RETURN'],
    expect=lambda a: (['VALID ISBN-10' if isbn_info(a)[0] else 'NOT VALID'] + (['ISBN-13: ' + isbn_info(a)[1]] if len(a) == 10 else [])) if len(a) == 10 else (['VALID ISBN-13' if isbn_info(a)[0] else 'NOT VALID']),
    tests=[['0306406152'], ['080442957X'], ['9780306406157'], ['0306406153']])
# the check digit line: 3*odd positions - fix the arithmetic with clear steps
TOOLS[-1].calc = ['L=LEN(A$):IF L<>10 AND L<>13 THEN PRINT "NEEDS 10 OR 13 CHARACTERS":RETURN',
                  'S=0:IF L=13 THEN @t13',
                  'FOR I=1 TO 10:C$=MID$(A$,I,1):X=VAL(C$):IF C$="X" THEN X=10',
                  'S=S+(11-I)*X:NEXT I',
                  'IF S-11*INT(S/11)=0 THEN PRINT "VALID ISBN-10":GOTO @cv',
                  'PRINT "NOT VALID":GOTO @cv',
                  '@t13 FOR I=1 TO 13:W=1:IF I-2*INT(I/2)=0 THEN W=3',
                  'S=S+VAL(MID$(A$,I,1))*W:NEXT I',
                  'IF S-10*INT(S/10)=0 THEN PRINT "VALID ISBN-13":RETURN',
                  'PRINT "NOT VALID":RETURN',
                  '@cv T$="978"+LEFT$(A$,9):S=0:FOR I=1 TO 12:W=1:IF I-2*INT(I/2)=0 THEN W=3',
                  'S=S+VAL(MID$(T$,I,1))*W:NEXT I',
                  'X=10-(S-10*INT(S/10)):IF X=10 THEN X=0',
                  'PRINT "ISBN-13: ";T$+MID$(STR$(X),2)',
                  'RETURN']

# ---------------------------------------------------------------- barcodes


def barcode_digit(body):
    n = len(body)
    s = 0
    for i, c in enumerate(reversed(body)):
        s += int(c) * (3 if i % 2 == 0 else 1)
    return (10 - s % 10) % 10


add('barcode-check', 'Barcode Check Digit',
    ['The last digit of an EAN-8, UPC-A or', 'EAN-13 barcode from the digits before it.'],
    [T('DIGITS WITHOUT CHECK', '501234567890', 12)],
    calc=['L=LEN(A$):IF L<>7 AND L<>11 AND L<>12 THEN PRINT "NEEDS 7, 11 OR 12 DIGITS":RETURN',
          'S=0:FOR I=1 TO L:W=1:IF (L-I)-2*INT((L-I)/2)=0 THEN W=3',
          'S=S+VAL(MID$(A$,I,1))*W:NEXT I',
          'X=10-(S-10*INT(S/10)):IF X=10 THEN X=0',
          'PRINT "CHECK DIGIT: ";X',
          'PRINT "WHOLE CODE: ";A$+MID$(STR$(X),2)',
          'PRINT "TYPE: ";MID$("EAN-8 UPC-A EAN-13",1+(L=11)*-6+(L=12)*-12,6)',
          'RETURN'],
    expect=lambda a: ['CHECK DIGIT: %d' % barcode_digit(a), 'WHOLE CODE: ' + a + str(barcode_digit(a)), 'TYPE: ' + {7: 'EAN-8', 11: 'UPC-A', 12: 'EAN-13'}[len(a)]],
    tests=[['9638507'], ['03600029145'], ['400638133393'], ['501234567890']])
TOOLS[-1].calc[6] = 'PRINT "TYPE: ";MID$("EAN-8 UPC-A EAN-13",1-(L=11)*6-(L=12)*12,6)'
# (-1)*(L=11) is +1 in BASIC: true is -1, so 1-(L=11)*6 would be 7 - use the real signs
TOOLS[-1].calc[6] = 'PRINT "TYPE: ";MID$("EAN-8 UPC-A EAN-13",1-(L=11)*6-(L=12)*12,6)'

# ---------------------------------------------------------------- text twister


def twist(t):
    rev = t[::-1]
    wrev = ' '.join(w[::-1] for w in t.split(' '))
    nov = ''.join(c for c in t if c not in 'AEIOU')
    alt = t[::2]
    return rev, wrev, nov, alt


add('text-twister', 'Text Twister',
    ['Reverses a line, reverses each word,', 'drops the vowels and takes every other', 'letter.'],
    [T('TEXT', 'COMMODORE SIXTY FOUR', 30)],
    calc=['R$="":W$="":V$="":E$="":Z$=""',
          'FOR I=1 TO LEN(A$):C$=MID$(A$,I,1)',
          'R$=C$+R$:IF C$=" " THEN Z$=Z$+W$+" ":W$="":GOTO @nx',
          'W$=C$+W$',
          '@nx IF C$<>"A" AND C$<>"E" AND C$<>"I" AND C$<>"O" AND C$<>"U" THEN V$=V$+C$',
          'IF I-2*INT(I/2)=1 THEN E$=E$+C$',
          'NEXT I:Z$=Z$+W$',
          'PRINT "BACKWARDS:":PRINT R$',
          'PRINT "EACH WORD BACKWARDS:":PRINT Z$',
          'PRINT "NO VOWELS:":PRINT V$',
          'PRINT "EVERY OTHER LETTER:":PRINT E$',
          'RETURN'],
    expect=lambda a: ['BACKWARDS:', twist(a)[0], 'EACH WORD BACKWARDS:', twist(a)[1], 'NO VOWELS:', twist(a)[2], 'EVERY OTHER LETTER:', twist(a)[3]],
    tests=[['HELLO WORLD'], ['A MAN A PLAN']])

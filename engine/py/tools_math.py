"""Maths tools."""
import math
from toolgen import Tool, N, I, T

TOOLS = []


def add(*a, **k):
    t = Tool(*a, **k)
    t.cat = 'Maths'
    TOOLS.append(t)
    return t


# ------------------------------------------------------------------ helpers for the checks

def _fib(n):
    i, j, s = 0, 1, 0
    for _ in range(n):
        i, j = j, i + j
        s += i
    return i, j, s


def _egcd(a, b):
    x0, y0, x1, y1 = 1, 0, 0, 1
    while b:
        q = a // b
        a, b = b, a - q * b
        x0, x1 = x1, x0 - q * x1
        y0, y1 = y1, y0 - q * y1
    return a, x0, y0


def _collatz(n):
    s, p = 0, n
    while n != 1:
        n = n // 2 if n % 2 == 0 else 3 * n + 1
        s += 1
        p = max(p, n)
    return s, p


def _divs(n):
    c = s = 0
    for d in range(1, n + 1):
        if n % d == 0:
            c += 1
            s += d
    return c, s


def _kind(n):
    s = _divs(n)[1] - n
    return 'PERFECT' if s == n else ('ABUNDANT' if s > n else 'DEFICIENT')


def _digits(n):
    s = sum(int(c) for c in str(n))
    r = s
    while r > 9:
        r = sum(int(c) for c in str(r))
    return s, r, int(str(n)[::-1])


# ------------------------------------------------------------------ the tools

add('sequence-sum', 'Sequence Sum',
    ['Arithmetic and geometric series: the last', 'term and the sum of the first N terms.'],
    [N('FIRST TERM', 3), N('DIFFERENCE', 4), N('RATIO', 2), I('TERMS', 10, 1, 1000)],
    pre=['I=A*D:IF C<>1 THEN I=A*(C^D-1)/(C-1)'],
    outs=[('ARITH LAST', 'A+(D-1)*B', lambda a, b, c, d: a + (d - 1) * b, 'r2'),
          ('ARITH SUM', 'D*(2*A+(D-1)*B)/2', lambda a, b, c, d: d * (2 * a + (d - 1) * b) / 2, 'r2'),
          ('GEOM LAST', 'A*C^(D-1)', lambda a, b, c, d: a * c ** (d - 1), 'r2'),
          ('GEOM SUM', 'I', lambda a, b, c, d: a * d if c == 1 else a * (c ** d - 1) / (c - 1), 'r2')],
    tests=[[1, 1, 1, 5], [100, -7, 0.5, 8], [2, 0.5, 3, 12]],
    notes=['Terms up to 1000. Big geometric sums overflow at about 1E38.'])

add('fibonacci', 'Fibonacci',
    ['The Nth Fibonacci number and the sum of', 'the first N, up to N=39.'],
    [I('N', 20, 1, 39)],
    pre=['I=0:J=1:S=0:FOR K=1 TO A:T=I+J:I=J:J=T:S=S+I:NEXT K'],
    outs=[('F(N)', 'I', lambda n: _fib(n)[0], 'raw'), ('F(N+1)', 'J', lambda n: _fib(n)[1], 'raw'),
          ('SUM F(1..N)', 'S', lambda n: _fib(n)[2], 'raw'),
          ('RATIO', 'J/I', lambda n: _fib(n)[1] / _fib(n)[0], 'r4')],
    tests=[[1], [39], [12]])

add('factorial', 'Factorial',
    ['N factorial, how many digits it has and', 'its natural logarithm.'],
    [I('N', 10, 0, 33)],
    pre=['I=1:IF A>1 THEN FOR K=2 TO A:I=I*K:NEXT K'],
    outs=[('N!', 'I', lambda n: math.factorial(n), 'raw'),
          ('DIGITS', 'INT(LOG(I)/LOG(10))+1', lambda n: math.floor(math.log10(math.factorial(n))) + 1, 'raw'),
          ('LN N!', 'LOG(I)', lambda n: math.log(math.factorial(n)), 'r4')],
    tests=[[0], [5], [12]])

add('modular-power', 'Modular Power',
    ['A to the power B modulo M, by repeated', 'squaring. M up to 30000.'],
    [I('BASE', 7, 0, 30000), I('EXPONENT', 128, 0, 1000000), I('MODULUS', 13, 2, 30000)],
    calc=['I=1:J=A-C*INT(A/C):K=B',
          '@lp IF K=0 THEN @dn',
          'IF K-2*INT(K/2)=1 THEN I=I*J:I=I-C*INT(I/C)',
          'J=J*J:J=J-C*INT(J/C):K=INT(K/2):GOTO @lp',
          '@dn PRINT "A^B MOD M: ";I',
          'IF I=1 THEN PRINT "ONE: PRIME MODULI FOLLOW FERMAT"',
          'RETURN'],
    expect=lambda a, b, c: ['A^B MOD M: %d' % pow(a, b, c)],
    tests=[[2, 10, 1000], [3, 200, 29999], [10, 0, 7]])

add('extended-gcd', 'Extended GCD',
    ['The greatest common divisor and X, Y so', 'that A*X + B*Y is the divisor. Also the', 'modular inverse of A.'],
    [I('A', 240, 1, 1000000), I('B', 46, 1, 1000000)],
    calc=['I=A:J=B:X=1:Y=0:U=0:V=1',
          '@lp IF J=0 THEN @dn',
          'Q=INT(I/J):R=I-Q*J:I=J:J=R:R=X-Q*U:X=U:U=R:R=Y-Q*V:Y=V:V=R:GOTO @lp',
          '@dn PRINT "GCD: ";I:PRINT "X: ";X:PRINT "Y: ";Y',
          'PRINT "A*X+B*Y: ";A*X+B*Y',
          'IF I=1 THEN PRINT "INVERSE OF A MOD B: ";X-B*INT(X/B)',
          'IF I<>1 THEN PRINT "NO INVERSE (GCD NOT 1)"',
          'RETURN'],
    expect=lambda a, b: ['GCD: %d' % _egcd(a, b)[0], 'X: %d' % _egcd(a, b)[1], 'Y: %d' % _egcd(a, b)[2]],
    tests=[[17, 3120], [35, 15], [1071, 462]])

add('collatz', 'Collatz Steps',
    ['Halve if even, triple plus one if odd,', 'until you reach 1. Counts the steps.'],
    [I('START', 27, 1, 1000000)],
    calc=['I=A:S=0:P=A',
          '@lp IF I=1 THEN @dn',
          'IF I-2*INT(I/2)=0 THEN I=I/2:GOTO @nx',
          'I=3*I+1',
          '@nx S=S+1:IF I>P THEN P=I',
          'GOTO @lp',
          '@dn PRINT "STEPS: ";S:PRINT "HIGHEST VALUE: ";P',
          'RETURN'],
    expect=lambda n: ['STEPS: %d' % _collatz(n)[0], 'HIGHEST VALUE: %d' % _collatz(n)[1]],
    tests=[[1], [7], [97], [871]])

add('divisors', 'Divisors',
    ['How many divisors a number has, their sum', 'and whether it is perfect, abundant or', 'deficient.'],
    [I('NUMBER', 28, 1, 30000)],
    calc=['C=0:S=0:I=1',
          '@lp IF A/I=INT(A/I) THEN C=C+1:S=S+I:IF I*I<A THEN C=C+1:S=S+A/I',
          'I=I+1:IF I*I<=A THEN @lp',
          'PRINT "DIVISORS: ";C:PRINT "SUM: ";S',
          'T=S-A:PRINT "PROPER SUM: ";T',
          'IF T=A THEN PRINT "PERFECT":RETURN',
          'IF T>A THEN PRINT "ABUNDANT":RETURN',
          'PRINT "DEFICIENT":RETURN'],
    expect=lambda n: ['DIVISORS: %d' % _divs(n)[0], 'SUM: %d' % _divs(n)[1], _kind(n)],
    tests=[[12], [97], [496], [10000], [1]])

add('digit-tools', 'Digit Tools',
    ['Digit sum, digital root and the number', 'written backwards.'],
    [I('NUMBER', 987654, 0, 999999999)],
    calc=['S=0:I=A',
          '@a IF I=0 THEN @b',
          'S=S+I-10*INT(I/10):I=INT(I/10):GOTO @a',
          '@b R=S',
          '@c IF R<10 THEN @f',
          'T=0:I=R',
          '@d IF I=0 THEN @e',
          'T=T+I-10*INT(I/10):I=INT(I/10):GOTO @d',
          '@e R=T:GOTO @c',
          '@f I=A:B=0',
          '@g IF I=0 THEN @h',
          'B=B*10+I-10*INT(I/10):I=INT(I/10):GOTO @g',
          '@h PRINT "DIGIT SUM: ";S:PRINT "DIGITAL ROOT: ";R:PRINT "REVERSED: ";B',
          'IF B=A THEN PRINT "A PALINDROME"',
          'RETURN'],
    expect=lambda n: ['DIGIT SUM: %d' % _digits(n)[0], 'DIGITAL ROOT: %d' % _digits(n)[1], 'REVERSED: %d' % _digits(n)[2]],
    tests=[[12321], [999999999], [10], [7]])

# ---- number to words

ONES = ['ZERO', 'ONE', 'TWO', 'THREE', 'FOUR', 'FIVE', 'SIX', 'SEVEN', 'EIGHT', 'NINE', 'TEN', 'ELEVEN', 'TWELVE',
        'THIRTEEN', 'FOURTEEN', 'FIFTEEN', 'SIXTEEN', 'SEVENTEEN', 'EIGHTEEN', 'NINETEEN']
TENS = ['', '', 'TWENTY', 'THIRTY', 'FORTY', 'FIFTY', 'SIXTY', 'SEVENTY', 'EIGHTY', 'NINETY']


def _below(k):
    parts = []
    if k >= 100:
        parts.append(ONES[k // 100] + ' HUNDRED')
        k %= 100
    if k >= 20:
        parts.append(TENS[k // 10] + ('-' + ONES[k % 10] if k % 10 else ''))
    elif k > 0:
        parts.append(ONES[k])
    return ' '.join(parts)


def words(n):
    if n == 0:
        return 'ZERO'
    out = []
    if n >= 1000:
        out.append(_below(n // 1000) + ' THOUSAND')
    if n % 1000:
        out.append(_below(n % 1000))
    return ' '.join(out)


add('number-words', 'Number Words',
    ['Writes a number from 0 to 999999 in', 'English, as on a cheque.'],
    [I('NUMBER', 12345, 0, 999999)],
    init=['DIM W$(19),Y$(9):FOR I=0 TO 19:READ W$(I):NEXT I:FOR I=2 TO 9:READ Y$(I):NEXT I:RETURN',
          'DATA ZERO,ONE,TWO,THREE,FOUR,FIVE,SIX,SEVEN,EIGHT,NINE,TEN,ELEVEN,TWELVE,THIRTEEN,FOURTEEN,FIFTEEN,SIXTEEN',
          'DATA SEVENTEEN,EIGHTEEN,NINETEEN,TWENTY,THIRTY,FORTY,FIFTY,SIXTY,SEVENTY,EIGHTY,NINETY'],
    calc=['I=A:IF I=0 THEN PRINT "ZERO":RETURN',
          'T$="":J=INT(I/1000):IF J=0 THEN @lo',
          'K=J:GOSUB @sub:T$=T$+R$+" THOUSAND":IF I-J*1000>0 THEN T$=T$+" "',
          '@lo K=I-J*1000:IF K>0 THEN GOSUB @sub:T$=T$+R$',
          'PRINT T$:RETURN',
          '@sub R$="":L=INT(K/100):K=K-L*100:IF L>0 THEN R$=W$(L)+" HUNDRED":IF K>0 THEN R$=R$+" "',
          'IF K>=20 THEN M=INT(K/10):R$=R$+Y$(M):K=K-M*10:IF K>0 THEN R$=R$+"-"+W$(K):K=0',
          'IF K>0 THEN R$=R$+W$(K)',
          'RETURN'],
    expect=lambda n: [words(n)],
    tests=[[0], [7], [19], [20], [100], [101], [999999], [1000], [40007], [123456], [10010]])

add('pascal-row', 'Pascal Row',
    ["One row of Pascal's triangle: the", 'coefficients of (a+b)^n.'],
    [I('ROW N', 8, 0, 14)],
    init=['DIM P(14):RETURN'],
    calc=['FOR I=0 TO 14:P(I)=0:NEXT I:P(0)=1',
          'FOR I=1 TO A:FOR J=I TO 1 STEP -1:P(J)=P(J)+P(J-1):NEXT J:NEXT I',
          'T$="":FOR I=0 TO A:T$=T$+MID$(STR$(P(I)),2)+" ":NEXT I',
          'PRINT "ROW: ";T$:PRINT "SUM: ";2^A',
          'RETURN'],
    expect=lambda n: ['ROW: ' + ' '.join(str(math.comb(n, k)) for k in range(n + 1)), 'SUM: %d' % 2 ** n],
    tests=[[0], [1], [5], [14]])

PI = 3.14159265


def _arg(a, b):
    return math.degrees(math.atan2(b, a))


add('complex-math', 'Complex Numbers',
    ['Adds, multiplies and divides two complex', 'numbers (A+Bi and C+Di), with the size', 'and angle of the first.'],
    [N('A (REAL 1)', 3), N('B (IMAG 1)', 4), N('C (REAL 2)', 1), N('D (IMAG 2)', -2)],
    guard=[('C=0 AND D=0', 'THE SECOND NUMBER IS ZERO')],
    pre=['I=C*C+D*D:J=0:IF A<>0 THEN J=ATN(B/A)*180/3.14159265',
         'IF A=0 AND B>0 THEN J=90', 'IF A=0 AND B<0 THEN J=-90',
         'IF A<0 AND B>=0 THEN J=J+180', 'IF A<0 AND B<0 THEN J=J-180'],
    outs=[('SUM', 'A+C', lambda a, b, c, d: a + c, 'r2'), ('SUM I', 'B+D', lambda a, b, c, d: b + d, 'r2'),
          ('PRODUCT', 'A*C-B*D', lambda a, b, c, d: a * c - b * d, 'r2'), ('PRODUCT I', 'A*D+B*C', lambda a, b, c, d: a * d + b * c, 'r2'),
          ('QUOTIENT', '(A*C+B*D)/I', lambda a, b, c, d: (a * c + b * d) / (c * c + d * d), 'r4'),
          ('QUOTIENT I', '(B*C-A*D)/I', lambda a, b, c, d: (b * c - a * d) / (c * c + d * d), 'r4'),
          ('SIZE', 'SQR(A*A+B*B)', lambda a, b, c, d: math.hypot(a, b), 'r4'),
          ('ANGLE', 'J', lambda a, b, c, d: _arg(a, b), 'r2')],
    tests=[[-3, 4, 2, 2], [-1, -1, 1, 0], [0, 5, 0, 1]])

_vec_expect = lambda a, b, c, d, e, f: [
    'DOT: %s' % _b(a * d + b * e + c * f), 'CROSS X: %s' % _b(b * f - c * e),
    'CROSS Y: %s' % _b(c * d - a * f), 'CROSS Z: %s' % _b(a * e - b * d)]


def _b(x):
    from toolgen import bnum
    return bnum(x)


add('vector-3d', 'Vector Maths 3D',
    ['Dot and cross product, lengths and the', 'angle between two 3D vectors.'],
    [N('AX', 1), N('AY', 2), N('AZ', 3), N('BX', 4), N('BY', -5), N('BZ', 6)],
    guard=[('A=0 AND B=0 AND C=0', 'VECTOR A IS ZERO'), ('D=0 AND E=0 AND F=0', 'VECTOR B IS ZERO')],
    pre=['I=SQR(A*A+B*B+C*C):J=SQR(D*D+E*E+F*F):K=(A*D+B*E+C*F)/(I*J):IF K>1 THEN K=1', 'IF K<-1 THEN K=-1',
         'L=90:IF K>=1 THEN L=0', 'IF K<=-1 THEN L=180', 'IF K>-1 AND K<1 AND K<>0 THEN L=90-ATN(K/SQR(1-K*K))*180/3.14159265'],
    outs=[('DOT', 'A*D+B*E+C*F', lambda a, b, c, d, e, f: a * d + b * e + c * f, 'r2'),
          ('CROSS X', 'B*F-C*E', lambda a, b, c, d, e, f: b * f - c * e, 'r2'),
          ('CROSS Y', 'C*D-A*F', lambda a, b, c, d, e, f: c * d - a * f, 'r2'),
          ('CROSS Z', 'A*E-B*D', lambda a, b, c, d, e, f: a * e - b * d, 'r2'),
          ('LENGTH A', 'I', lambda a, b, c, d, e, f: math.sqrt(a * a + b * b + c * c), 'r4'),
          ('LENGTH B', 'J', lambda a, b, c, d, e, f: math.sqrt(d * d + e * e + f * f), 'r4'),
          ('ANGLE', 'L', lambda a, b, c, d, e, f: math.degrees(math.acos(max(-1, min(1, (a * d + b * e + c * f) / (math.sqrt(a * a + b * b + c * c) * math.sqrt(d * d + e * e + f * f)))))), 'r2')],
    tests=[[1, 0, 0, 0, 1, 0], [1, 1, 0, -1, -1, 0], [2, 2, 2, 2, 2, 2], [3, -2, 1, 1, 4, -2]])


def _eig(a, b, c, d):
    tr, det = a + d, a * d - b * c
    disc = tr * tr / 4 - det
    return tr, det, disc


add('matrix-2x2', 'Matrix 2x2',
    ['Determinant, trace, inverse and the', 'eigenvalues of [A B / C D].'],
    [N('A', 4), N('B', 1), N('C', 2), N('D', 3)],
    calc=['I=A*D-B*C:T=A+D:PRINT "DET: ";FNR(I):PRINT "TRACE: ";FNR(T)',
          'IF I=0 THEN PRINT "NO INVERSE (DET IS 0)":GOTO @ev',
          'PRINT "INV: ";FNQ(D/I);FNQ(-B/I)',
          'PRINT "     ";FNQ(-C/I);FNQ(A/I)',
          '@ev U=T*T/4-I:IF U<0 THEN @cx',
          'PRINT "EIGEN 1: ";FNQ(T/2+SQR(U)):PRINT "EIGEN 2: ";FNQ(T/2-SQR(U)):RETURN',
          '@cx PRINT "EIGEN: ";FNQ(T/2);"+-";FNQ(SQR(-U));"I"',
          'RETURN'],
    expect=lambda a, b, c, d: (['DET: %s' % _b(rnd2(a * d - b * c)), 'TRACE: %s' % _b(rnd2(a + d))] +
                               (['INV: %s %s' % (_b(rnd4(d / (a * d - b * c))), _b(rnd4(-b / (a * d - b * c))))] if a * d - b * c else ['NO INVERSE']) +
                               (['EIGEN 1: %s' % _b(rnd4(_eig(a, b, c, d)[0] / 2 + math.sqrt(_eig(a, b, c, d)[2]))),
                                 'EIGEN 2: %s' % _b(rnd4(_eig(a, b, c, d)[0] / 2 - math.sqrt(_eig(a, b, c, d)[2])))] if _eig(a, b, c, d)[2] >= 0 else
                                ['EIGEN: %s' % _b(rnd4(_eig(a, b, c, d)[0] / 2))])),
    tests=[[1, 2, 2, 4], [0, -1, 1, 0], [2, 0, 0, 2]])


def rnd2(x):
    from toolgen import rnd
    return rnd(x, 2)


def rnd4(x):
    from toolgen import rnd
    return rnd(x, 4)


add('regular-polygon', 'Regular Polygon',
    ['Area, perimeter, angles and radii of a', 'regular polygon from the side length.'],
    [I('SIDES', 6, 3, 100), N('SIDE LENGTH', 10, 0.0001, 1000000)],
    pre=['I=3.14159265/A'],
    outs=[('PERIMETER', 'A*B', lambda n, s: n * s, 'r2'),
          ('AREA', 'A*B*B/(4*TAN(I))', lambda n, s: n * s * s / (4 * math.tan(math.pi / n)), 'r2'),
          ('APOTHEM', 'B/(2*TAN(I))', lambda n, s: s / (2 * math.tan(math.pi / n)), 'r4'),
          ('CIRCUMRADIUS', 'B/(2*SIN(I))', lambda n, s: s / (2 * math.sin(math.pi / n)), 'r4'),
          ('INTERIOR ANGLE', '(A-2)*180/A', lambda n, s: (n - 2) * 180 / n, 'r2')],
    tests=[[3, 5], [4, 2.5], [8, 7], [12, 1]])

add('ellipse', 'Ellipse',
    ['Area, perimeter (Ramanujan) and the', 'shape of an ellipse from its two radii.'],
    [N('RADIUS 1', 5, 0.0001, 1000000), N('RADIUS 2', 3, 0.0001, 1000000)],
    pre=['I=A:J=B:IF J>I THEN I=B:J=A'],
    outs=[('AREA', '3.14159265*I*J', lambda a, b: math.pi * a * b, 'r2'),
          ('PERIMETER', '3.14159265*(3*(I+J)-SQR((3*I+J)*(I+3*J)))', lambda a, b: math.pi * (3 * (max(a, b) + min(a, b)) - math.sqrt((3 * max(a, b) + min(a, b)) * (max(a, b) + 3 * min(a, b)))), 'r2'),
          ('ECCENTRICITY', 'SQR(1-J*J/(I*I))', lambda a, b: math.sqrt(1 - (min(a, b) / max(a, b)) ** 2), 'r4'),
          ('FOCUS DISTANCE', 'SQR(I*I-J*J)', lambda a, b: math.sqrt(max(a, b) ** 2 - min(a, b) ** 2), 'r4')],
    tests=[[3, 5], [10, 10], [1, 0.5]])

add('distance-3d', 'Distance 3D',
    ['Distance and midpoint of two points in', 'space.'],
    [N('X1', 0), N('Y1', 0), N('Z1', 0), N('X2', 3), N('Y2', 4), N('Z2', 12)],
    outs=[('DISTANCE', 'SQR((D-A)^2+(E-B)^2+(F-C)^2)', lambda a, b, c, d, e, f: math.sqrt((d - a) ** 2 + (e - b) ** 2 + (f - c) ** 2), 'r4'),
          ('FLAT DISTANCE', 'SQR((D-A)^2+(E-B)^2)', lambda a, b, c, d, e, f: math.hypot(d - a, e - b), 'r4'),
          ('MID X', '(A+D)/2', lambda a, b, c, d, e, f: (a + d) / 2, 'r2'),
          ('MID Y', '(B+E)/2', lambda a, b, c, d, e, f: (b + e) / 2, 'r2'),
          ('MID Z', '(C+F)/2', lambda a, b, c, d, e, f: (c + f) / 2, 'r2')],
    tests=[[1, 2, 3, -4, 6, 8], [-5, -5, -5, 5, 5, 5]])


def _phi(z):
    t = 1 / (1 + 0.2316419 * abs(z))
    d = 0.3989423 * math.exp(-z * z / 2)
    p = d * t * (0.3193815 + t * (-0.3565638 + t * (1.781478 + t * (-1.821256 + t * 1.330274))))
    return 1 - p if z >= 0 else p


add('normal-dist', 'Normal Distribution',
    ['The z-score of a value and how much of', 'a normal distribution lies below it.'],
    [N('MEAN', 100), N('STD DEVIATION', 15, 0.0001, 1000000), N('VALUE', 130)],
    pre=['I=(C-A)/B:J=ABS(I):T=1/(1+.2316419*J):D=.3989423*EXP(-I*I/2)',
         'P=D*T*(.3193815+T*(-.3565638+T*(1.781478+T*(-1.821256+T*1.330274))))', 'IF I>=0 THEN P=1-P'],
    outs=[('Z SCORE', 'I', lambda m, s, x: (x - m) / s, 'r4'),
          ('BELOW PERCENT', '100*P', lambda m, s, x: 100 * _phi((x - m) / s), 'r2'),
          ('ABOVE PERCENT', '100*(1-P)', lambda m, s, x: 100 * (1 - _phi((x - m) / s)), 'r2')],
    tests=[[0, 1, 1], [50, 10, 35], [70, 5, 70.5], [100, 15, 100]])


def _binom(n, k, p):
    pk = math.comb(n, k) * p ** k * (1 - p) ** (n - k)
    cum = sum(math.comb(n, i) * p ** i * (1 - p) ** (n - i) for i in range(k + 1))
    return pk, cum


add('binomial-prob', 'Binomial Odds',
    ['Chance of exactly K successes in N tries', 'when each succeeds with probability P.'],
    [I('TRIES N', 10, 1, 25), I('SUCCESSES K', 3, 0, 25), N('PROBABILITY P', 0.3, 0.05, 0.95)],
    guard=[('B>A', 'K CANNOT BE MORE THAN N')],
    pre=['I=1:J=0:FOR K=0 TO B:Q=I*C^K*(1-C)^(A-K):J=J+Q:IF K<B THEN I=I*(A-K)/(K+1)', 'NEXT K'],
    outs=[('EXACTLY K', 'Q', lambda n, k, p: _binom(n, k, p)[0], 'r4'),
          ('K OR FEWER', 'J', lambda n, k, p: _binom(n, k, p)[1], 'r4'),
          ('K OR MORE', '1-J+Q', lambda n, k, p: 1 - _binom(n, k, p)[1] + _binom(n, k, p)[0], 'r4'),
          ('MEAN', 'A*C', lambda n, k, p: n * p, 'r4'),
          ('STD DEVIATION', 'SQR(A*C*(1-C))', lambda n, k, p: math.sqrt(n * p * (1 - p)), 'r4')],
    tests=[[5, 5, 0.5], [20, 8, 0.4], [12, 0, 0.1]])


def _poi(l, k):
    pk = math.exp(-l) * l ** k / math.factorial(k)
    cum = sum(math.exp(-l) * l ** i / math.factorial(i) for i in range(k + 1))
    return pk, cum


add('poisson-prob', 'Poisson Odds',
    ['Chance of K events when they come at an', 'average rate of L per interval.'],
    [N('AVERAGE L', 4, 0.1, 30), I('EVENTS K', 6, 0, 60)],
    pre=['I=EXP(-A):J=I:Q=I:IF B>0 THEN FOR K=1 TO B:Q=Q*A/K:J=J+Q:NEXT K'],
    outs=[('EXACTLY K', 'Q', lambda l, k: _poi(l, k)[0], 'r4'),
          ('K OR FEWER', 'J', lambda l, k: _poi(l, k)[1], 'r4'),
          ('MORE THAN K', '1-J', lambda l, k: 1 - _poi(l, k)[1], 'r4')],
    tests=[[1, 0], [2.5, 3], [10, 15]])

add('bayes', 'Bayes Test Odds',
    ['How likely is it that you really have', 'the thing when the test says yes (or no)?'],
    [N('PREVALENCE %', 1, 0.001, 99.999), N('SENSITIVITY %', 90, 0.001, 100), N('SPECIFICITY %', 95, 0.001, 100)],
    pre=['I=A/100:J=B/100:K=C/100:P=J*I/(J*I+(1-K)*(1-I)):Q=(1-J)*I/((1-J)*I+K*(1-I))'],
    outs=[('YES MEANS REAL %', '100*P', lambda a, b, c: 100 * (b / 100 * a / 100) / (b / 100 * a / 100 + (1 - c / 100) * (1 - a / 100)), 'r2'),
          ('NO STILL REAL %', '100*Q', lambda a, b, c: 100 * ((1 - b / 100) * a / 100) / ((1 - b / 100) * a / 100 + c / 100 * (1 - a / 100)), 'r2')],
    tests=[[10, 99, 99], [0.1, 80, 90], [50, 70, 70]])

add('logarithms', 'Logarithms',
    ['Logarithm of X in any base, plus the', 'common ones.'],
    [N('X', 1000, 0.000001, 1000000000), N('BASE', 10, 0.000001, 1000000)],
    guard=[('B=1', 'BASE CANNOT BE 1')],
    outs=[('LOG BASE B', 'LOG(A)/LOG(B)', lambda x, b: math.log(x) / math.log(b), 'r4'),
          ('LN', 'LOG(A)', lambda x, b: math.log(x), 'r4'),
          ('LOG10', 'LOG(A)/LOG(10)', lambda x, b: math.log10(x), 'r4'),
          ('LOG2', 'LOG(A)/LOG(2)', lambda x, b: math.log2(x), 'r4')],
    tests=[[8, 2], [2.718281828, 2.718281828], [0.5, 10], [123456, 7]])

add('trig-values', 'Trig Values',
    ['Sine, cosine and tangent of an angle in', 'degrees, with the radians.'],
    [N('DEGREES', 30)],
    outs=[('RADIANS', 'A*3.14159265/180', lambda a: a * math.pi / 180, 'r4'),
          ('SIN', 'SIN(A*3.14159265/180)', lambda a: math.sin(a * math.pi / 180), 'r4'),
          ('COS', 'COS(A*3.14159265/180)', lambda a: math.cos(a * math.pi / 180), 'r4'),
          ('TAN', 'TAN(A*3.14159265/180)', lambda a: math.tan(a * math.pi / 180), 'r4')],
    tests=[[45], [-60], [200], [1]])

add('rounder', 'Rounder',
    ['Rounds, floors, ceilings and truncates a', 'number to some decimal places.'],
    [N('NUMBER', 3.14159), I('PLACES', 2, 0, 6)],
    pre=['I=10^B'],
    outs=[('ROUNDED', 'INT(A*I+.5)/I', lambda a, b: math.floor(a * 10 ** b + .5) / 10 ** b, 'raw'),
          ('FLOOR', 'INT(A*I)/I', lambda a, b: math.floor(a * 10 ** b) / 10 ** b, 'raw'),
          ('CEILING', '-INT(-A*I)/I', lambda a, b: -math.floor(-a * 10 ** b) / 10 ** b, 'raw'),
          ('TRUNCATED', 'SGN(A)*INT(ABS(A)*I)/I', lambda a, b: (1 if a > 0 else -1 if a < 0 else 0) * math.floor(abs(a) * 10 ** b) / 10 ** b, 'raw')],
    tests=[[2.71828, 3], [-7.5, 0], [1234.5678, 1]])

add('ratio-split', 'Ratio Split',
    ['Shares out an amount in a ratio of up to', 'three parts, such as 2:3:5.'],
    [N('AMOUNT', 1000, 0), N('PART 1', 2, 0), N('PART 2', 3, 0), N('PART 3', 5, 0)],
    guard=[('B+C+D=0', 'ENTER AT LEAST ONE PART')],
    pre=['I=B+C+D'],
    outs=[('SHARE 1', 'A*B/I', lambda a, b, c, d: a * b / (b + c + d), 'r2'),
          ('SHARE 2', 'A*C/I', lambda a, b, c, d: a * c / (b + c + d), 'r2'),
          ('SHARE 3', 'A*D/I', lambda a, b, c, d: a * d / (b + c + d), 'r2'),
          ('PERCENT 1', '100*B/I', lambda a, b, c, d: 100 * b / (b + c + d), 'r2')],
    tests=[[100, 1, 1, 1], [5000, 7, 0, 3], [250.5, 1, 2, 0]])

add('means', 'Means',
    ['Arithmetic, geometric, harmonic and', 'quadratic mean of four positive numbers.'],
    [N('NUMBER 1', 2, 0.0001), N('NUMBER 2', 4, 0.0001), N('NUMBER 3', 8, 0.0001), N('NUMBER 4', 16, 0.0001)],
    outs=[('ARITHMETIC', '(A+B+C+D)/4', lambda a, b, c, d: (a + b + c + d) / 4, 'r4'),
          ('GEOMETRIC', '(A*B*C*D)^.25', lambda a, b, c, d: (a * b * c * d) ** .25, 'r4'),
          ('HARMONIC', '4/(1/A+1/B+1/C+1/D)', lambda a, b, c, d: 4 / (1 / a + 1 / b + 1 / c + 1 / d), 'r4'),
          ('QUADRATIC', 'SQR((A*A+B*B+C*C+D*D)/4)', lambda a, b, c, d: math.sqrt((a * a + b * b + c * c + d * d) / 4), 'r4')],
    tests=[[1, 1, 1, 1], [10, 20, 30, 40], [0.5, 3, 9, 2]])

add('weighted-grade', 'Weighted Grade',
    ['Your overall grade from four scores and', 'the weight of each.'],
    [N('SCORE 1', 85, 0, 1000), N('SCORE 2', 72, 0, 1000), N('SCORE 3', 90, 0, 1000), N('SCORE 4', 64, 0, 1000),
     N('WEIGHT 1', 20, 0, 1000), N('WEIGHT 2', 30, 0, 1000), N('WEIGHT 3', 30, 0, 1000), N('WEIGHT 4', 20, 0, 1000)],
    guard=[('E+F+G+H=0', 'ENTER SOME WEIGHTS')],
    pre=['I=E+F+G+H:J=(A*E+B*F+C*G+D*H)/I'],
    outs=[('WEIGHTED AVERAGE', 'J', lambda a, b, c, d, e, f, g, h: (a * e + b * f + c * g + d * h) / (e + f + g + h), 'r2'),
          ('TOTAL WEIGHT', 'I', lambda a, b, c, d, e, f, g, h: e + f + g + h, 'r2'),
          ('PLAIN AVERAGE', '(A+B+C+D)/4', lambda a, b, c, d, e, f, g, h: (a + b + c + d) / 4, 'r2')],
    tests=[[100, 100, 100, 100, 1, 1, 1, 1], [50, 60, 70, 80, 10, 0, 0, 90]])


def _primes(limit):
    ps = [p for p in range(2, limit + 1) if all(p % d for d in range(2, int(p ** .5) + 1))]
    return ps


add('prime-counter', 'Prime Counter',
    ['How many primes there are up to a limit,', 'the largest one, and the Nth prime.'],
    [I('LIMIT', 100, 2, 1000), I('NTH PRIME', 25, 1, 168)],
    init=['DIM S(1000):RETURN'],
    calc=['FOR I=0 TO A:S(I)=0:NEXT I:C=0:L=0:Q=0',
          'FOR I=2 TO A:IF S(I)=1 THEN @nx',
          'C=C+1:L=I:IF C=B THEN Q=I',
          'IF I*I<=A THEN FOR J=I*I TO A STEP I:S(J)=1:NEXT J',
          '@nx NEXT I',
          'PRINT "PRIMES UP TO LIMIT: ";C:PRINT "LARGEST: ";L',
          'IF Q>0 THEN PRINT "PRIME NUMBER N: ";Q',
          'IF Q=0 THEN PRINT "N IS BEYOND THE LIMIT"',
          'RETURN'],
    expect=lambda a, b: ['PRIMES UP TO LIMIT: %d' % len(_primes(a)), 'LARGEST: %d' % _primes(a)[-1]] +
    (['PRIME NUMBER N: %d' % _primes(a)[b - 1]] if b <= len(_primes(a)) else ['N IS BEYOND THE LIMIT']),
    tests=[[10, 4], [30, 25], [500, 95]])

add('sci-notation', 'Scientific Notation',
    ['A number as a mantissa times a power of', 'ten, and in engineering form.'],
    [N('NUMBER', 123456, -1000000000000, 1000000000000)],
    guard=[('A=0', 'ZERO IS 0 X 10^0')],
    pre=['I=INT(LOG(ABS(A))/LOG(10)):J=A/10^I:IF ABS(J)>=10 THEN J=J/10:I=I+1', 'IF ABS(J)<1 THEN J=J*10:I=I-1', 'K=3*INT(I/3):L=A/10^K'],
    outs=[('MANTISSA', 'J', lambda a: a / 10 ** math.floor(math.log10(abs(a))), 'r4'),
          ('EXPONENT', 'I', lambda a: math.floor(math.log10(abs(a))), 'raw'),
          ('ENGINEERING', 'L', lambda a: a / 10 ** (3 * math.floor(math.floor(math.log10(abs(a))) / 3)), 'r4'),
          ('ENG EXPONENT', 'K', lambda a: 3 * math.floor(math.floor(math.log10(abs(a))) / 3), 'raw')],
    tests=[[0.00456], [-98765432], [5], [999999]])

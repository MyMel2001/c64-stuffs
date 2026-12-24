"""Money and business tools."""
import math
from toolgen import Tool, N, I, T, bnum, rnd

TOOLS = []


def add(*a, **k):
    t = Tool(*a, **k)
    t.cat = 'Money'
    TOOLS.append(t)
    return t


def _amort(loan, rate, years, extra):
    r = rate / 1200
    n = years * 12
    pay = loan * r / (1 - (1 + r) ** -n) if r else loan / n
    bal, months, interest = loan, 0, 0
    while bal > 0.5 and months < 1000:
        i = bal * r
        interest += i
        bal = bal + i - pay - extra
        months += 1
    return pay, months, interest


add('mortgage-extra', 'Mortgage Extra',
    ['How much sooner a loan is paid off, and', 'how much interest you save, by paying a', 'little extra each month.'],
    [N('LOAN AMOUNT', 200000, 1), N('RATE PERCENT', 6, 0.01, 40), I('YEARS', 30, 1, 40), N('EXTRA PER MONTH', 200, 0)],
    calc=['R=B/1200:N=C*12:P=A*R/(1-(1+R)^(-N)):L=A:M=0:T=0',
          '@a I=L*R:T=T+I:L=L+I-P-D:M=M+1:IF L>.5 AND M<1000 THEN @a',
          'L=A:K=0:U=0',
          '@b I=L*R:U=U+I:L=L+I-P:K=K+1:IF L>.5 AND K<1000 THEN @b',
          'PRINT "PAYMENT: ";FNR(P)',
          'PRINT "MONTHS WITH EXTRA: ";M',
          'PRINT "MONTHS SAVED: ";K-M',
          'PRINT "INTEREST SAVED: ";INT(U-T)',
          'RETURN'],
    expect=lambda a, b, c, d: ['PAYMENT: %s' % bnum(rnd(_amort(a, b, c, 0)[0], 2)),
                               'MONTHS WITH EXTRA: %d' % _amort(a, b, c, d)[1],
                               'MONTHS SAVED: %d' % (_amort(a, b, c, 0)[1] - _amort(a, b, c, d)[1]),
                               'INTEREST SAVED: %d' % math.floor(_amort(a, b, c, 0)[2] - _amort(a, b, c, d)[2])],
    tests=[[100000, 5, 15, 100], [250000, 7.5, 30, 0]])

add('doubling-time', 'Doubling Time',
    ['How long money takes to double (or triple)', 'at a steady rate, and the rule of 72.'],
    [N('RATE PERCENT', 7, 0.01, 200), N('GROWTH FACTOR', 2, 1.01, 1000)],
    outs=[('YEARS EXACT', 'LOG(B)/LOG(1+A/100)', lambda r, f: math.log(f) / math.log(1 + r / 100), 'r2'),
          ('RULE OF 72 YEARS', '72/A', lambda r, f: 72 / r, 'r2'),
          ('MONTHS EXACT', '12*LOG(B)/LOG(1+A/100)', lambda r, f: 12 * math.log(f) / math.log(1 + r / 100), 'r1'.replace('r1', 'r2'))],
    tests=[[10, 2], [3.5, 3], [1, 2]])

add('inflation', 'Inflation',
    ['What a price will be, or what money will', 'be worth, after years of inflation.'],
    [N('AMOUNT NOW', 100, 0), N('INFLATION PERCENT', 3, -20, 200), I('YEARS', 20, 0, 200)],
    pre=['I=(1+B/100)^C'],
    outs=[('FUTURE PRICE', 'A*I', lambda a, r, y: a * (1 + r / 100) ** y, 'r2'),
          ('BUYING POWER LEFT', 'A/I', lambda a, r, y: a / (1 + r / 100) ** y, 'r2'),
          ('LOST PERCENT', '100*(1-1/I)', lambda a, r, y: 100 * (1 - 1 / (1 + r / 100) ** y), 'r2')],
    tests=[[1000, 2, 5], [50, 8, 30]])


def _fv(s, m, r, y):
    i = r / 1200
    n = y * 12
    if i == 0:
        return s + m * n
    return s * (1 + i) ** n + m * ((1 + i) ** n - 1) / i


add('retirement', 'Retirement Nest Egg',
    ['What regular saving grows into, and the', 'monthly income at a 4 percent a year', 'withdrawal.'],
    [N('SAVED SO FAR', 10000, 0), N('SAVE PER MONTH', 500, 0), N('RETURN PERCENT', 6, 0, 50), I('YEARS', 30, 1, 70)],
    pre=['I=C/1200:N=D*12:F=A+B*N:IF I>0 THEN F=A*(1+I)^N+B*((1+I)^N-1)/I'],
    outs=[('NEST EGG', 'F', lambda s, m, r, y: _fv(s, m, r, y), 'int'),
          ('PUT IN', 'A+B*N', lambda s, m, r, y: s + m * y * 12, 'int'),
          ('GROWTH', 'F-A-B*N', lambda s, m, r, y: _fv(s, m, r, y) - s - m * y * 12, 'int'),
          ('INCOME PER MONTH', 'F*.04/12', lambda s, m, r, y: _fv(s, m, r, y) * .04 / 12, 'int')],
    tests=[[0, 100, 0, 10], [5000, 250, 8, 25]])

add('roi-cagr', 'ROI And CAGR',
    ['Return on an investment and the growth', 'rate per year that it comes to.'],
    [N('PUT IN', 5000, 0.01), N('GOT OUT', 8200, 0), N('YEARS', 4.5, 0.01)],
    outs=[('PROFIT', 'B-A', lambda a, b, y: b - a, 'r2'),
          ('ROI PERCENT', '100*(B-A)/A', lambda a, b, y: 100 * (b - a) / a, 'r2'),
          ('PER YEAR PERCENT', '100*((B/A)^(1/C)-1)', lambda a, b, y: 100 * ((b / a) ** (1 / y) - 1), 'r2')],
    guard=[('B<=0', 'GOT OUT MUST BE ABOVE ZERO')],
    tests=[[1000, 2000, 10], [250, 200, 2]])

add('trade-profit', 'Trade Profit',
    ['Profit or loss on a trade after fees, and', 'the sell price to break even.'],
    [N('BUY PRICE', 25.5, 0.0001), N('SELL PRICE', 28.75, 0), N('SHARES', 200, 0), N('FEE PER TRADE', 4.95, 0)],
    pre=['I=(B-A)*C-2*D'],
    outs=[('NET PROFIT', 'I', lambda a, b, c, d: (b - a) * c - 2 * d, 'r2'),
          ('RETURN PERCENT', '100*I/(A*C+D)', lambda a, b, c, d: 100 * ((b - a) * c - 2 * d) / (a * c + d), 'r2'),
          ('BREAK EVEN PRICE', 'A+2*D/C', lambda a, b, c, d: a + 2 * d / c, 'r4'),
          ('COST', 'A*C+D', lambda a, b, c, d: a * c + d, 'r2')],
    tests=[[10, 9, 100, 1], [100, 110.5, 15, 0]])

add('dividend-yield', 'Dividend Yield',
    ['Yield and income from a dividend stock,', 'and what reinvesting it adds up to.'],
    [N('SHARE PRICE', 48.2, 0.0001), N('DIVIDEND PER YEAR', 1.9, 0), N('SHARES', 150, 0), N('YEARS', 10, 0, 100)],
    pre=['I=B/A'],
    outs=[('YIELD PERCENT', '100*I', lambda p, d, s, y: 100 * d / p, 'r2'),
          ('INCOME PER YEAR', 'B*C', lambda p, d, s, y: d * s, 'r2'),
          ('VALUE', 'A*C', lambda p, d, s, y: p * s, 'r2'),
          ('SHARES AFTER YEARS', 'C*(1+I)^D', lambda p, d, s, y: s * (1 + d / p) ** y, 'r2')],
    notes=['The last line assumes the price stays the same and every dividend is reinvested.'],
    tests=[[100, 4, 10, 5], [20, 0, 1000, 20]])


def _tax(inc, l1, l2, r1, r2, r3):
    t = min(inc, l1) * r1
    if inc > l1:
        t += (min(inc, l2) - l1) * r2
    if inc > l2:
        t += (inc - l2) * r3
    return t


add('tax-brackets', 'Tax Brackets',
    ['Income tax with three brackets: how much', 'tax, and the effective and marginal rate.'],
    [N('INCOME', 85000, 0), N('BRACKET 1 TOP', 20000, 0), N('BRACKET 2 TOP', 60000, 0),
     N('RATE 1 PERCENT', 10, 0, 100), N('RATE 2 PERCENT', 22, 0, 100), N('RATE 3 PERCENT', 35, 0, 100)],
    pre=['I=A:J=B:K=C:IF J>I THEN J=I', 'T=J*D/100:IF A>B THEN L=K:IF L>A THEN L=A', 'IF A>B THEN T=T+(L-B)*E/100',
         'IF A>C THEN T=T+(A-C)*F/100', 'M=D:IF A>B THEN M=E', 'IF A>C THEN M=F'],
    outs=[('TAX', 'T', lambda a, b, c, d, e, f: _tax(a, b, c, d / 100, e / 100, f / 100), 'r2'),
          ('TAKE HOME', 'A-T', lambda a, b, c, d, e, f: a - _tax(a, b, c, d / 100, e / 100, f / 100), 'r2'),
          ('EFFECTIVE PERCENT', '100*T/A', lambda a, b, c, d, e, f: 100 * _tax(a, b, c, d / 100, e / 100, f / 100) / a, 'r2'),
          ('MARGINAL PERCENT', 'M', lambda a, b, c, d, e, f: d if a <= b else (e if a <= c else f), 'raw')],
    guard=[('A<=0', 'INCOME MUST BE ABOVE ZERO')],
    tests=[[15000, 20000, 60000, 10, 22, 35], [60000, 20000, 60000, 10, 22, 35], [250000, 11000, 44000, 12, 24, 37]])

add('rent-split', 'Rent Split',
    ['Splits the rent between three rooms in', 'proportion to their size, with a bonus', 'for a private bathroom.'],
    [N('TOTAL RENT', 2400, 0), N('ROOM 1 SQ M', 20, 1), N('ROOM 2 SQ M', 14, 1), N('ROOM 3 SQ M', 12, 1), N('BATH BONUS PERCENT', 10, 0, 100), I('ROOM WITH BATH', 1, 1, 3)],
    pre=['W(1)=B:W(2)=C:W(3)=D:W(F)=W(F)*(1+E/100):S=W(1)+W(2)+W(3)'],
    init=['DIM W(3):RETURN'],
    outs=[('ROOM 1', 'A*W(1)/S', None, 'r2'), ('ROOM 2', 'A*W(2)/S', None, 'r2'), ('ROOM 3', 'A*W(3)/S', None, 'r2')],
    tests=[[1800, 10, 10, 10, 0, 2], [3000, 30, 20, 10, 25, 3]])


def _rent(a, b, c, d, e, f):
    w = [b, c, d]
    w[f - 1] *= 1 + e / 100
    s = sum(w)
    return [a * x / s for x in w]


t = TOOLS[-1]
t.outs = [('ROOM %d' % (i + 1), 'A*W(%d)/S' % (i + 1), (lambda i: lambda a, b, c, d, e, f: _rent(a, b, c, d, e, f)[i])(i), 'r2') for i in range(3)]

add('apr-apy', 'APR To APY',
    ['The real yearly rate you get or pay when', 'interest is added several times a year.'],
    [N('NOMINAL RATE PERCENT', 19.9, 0, 500), I('TIMES PER YEAR', 12, 1, 365)],
    pre=['I=(1+A/100/B)^B-1'],
    outs=[('APY PERCENT', '100*I', lambda r, n: 100 * ((1 + r / 100 / n) ** n - 1), 'r2'),
          ('EXTRA PERCENT', '100*I-A', lambda r, n: 100 * ((1 + r / 100 / n) ** n - 1) - r, 'r2'),
          ('CONTINUOUS APY', '100*(EXP(A/100)-1)', lambda r, n: 100 * (math.exp(r / 100) - 1), 'r2')],
    tests=[[5, 1], [5, 365], [24, 4]])

add('loan-afford', 'Loan Affordability',
    ['The largest loan a monthly payment can', 'carry, and what you pay in all.'],
    [N('PAYMENT PER MONTH', 450, 0), N('RATE PERCENT', 7.5, 0, 50), I('YEARS', 5, 1, 50)],
    pre=['R=B/1200:N=C*12:L=A*N:IF R>0 THEN L=A*(1-(1+R)^(-N))/R'],
    outs=[('LOAN AMOUNT', 'L', lambda p, r, y: p * (1 - (1 + r / 1200) ** (-y * 12)) / (r / 1200) if r else p * y * 12, 'int'),
          ('TOTAL PAID', 'A*N', lambda p, r, y: p * y * 12, 'r2'),
          ('TOTAL INTEREST', 'A*N-L', lambda p, r, y: p * y * 12 - (p * (1 - (1 + r / 1200) ** (-y * 12)) / (r / 1200) if r else p * y * 12), 'int')],
    tests=[[1000, 0, 2], [300, 12, 3], [1200, 4.5, 30]])

add('coupon-stack', 'Coupon Stack',
    ['What you pay after two percentage', 'discounts and a money-off coupon.'],
    [N('PRICE', 129.99, 0), N('DISCOUNT 1 PERCENT', 20, 0, 100), N('DISCOUNT 2 PERCENT', 10, 0, 100), N('COUPON OFF', 15, 0)],
    pre=['I=A*(1-B/100)*(1-C/100)-D:IF I<0 THEN I=0'],
    outs=[('YOU PAY', 'I', lambda p, a, b, c: max(0, p * (1 - a / 100) * (1 - b / 100) - c), 'r2'),
          ('YOU SAVE', 'A-I', lambda p, a, b, c: p - max(0, p * (1 - a / 100) * (1 - b / 100) - c), 'r2'),
          ('REAL DISCOUNT PERCENT', '100*(1-I/A)', lambda p, a, b, c: 100 * (1 - max(0, p * (1 - a / 100) * (1 - b / 100) - c) / p), 'r2')],
    guard=[('A<=0', 'PRICE MUST BE ABOVE ZERO')],
    notes=['Two percentage discounts stack one after the other, so 20 and 10 is 28 off, not 30.'],
    tests=[[50, 50, 50, 0], [20, 10, 0, 25], [89.5, 5, 15, 3]])

add('depreciation', 'Depreciation',
    ['What an asset is worth after some years,', 'by straight line and by declining balance.'],
    [N('COST', 25000, 0.01), N('SALVAGE VALUE', 3000, 0), I('LIFE YEARS', 8, 1, 100), I('AFTER YEAR', 3, 0, 100)],
    guard=[('D>C', 'THE YEAR IS PAST THE LIFE')],
    pre=['I=(A-B)/C:J=2/C:K=A*(1-J)^D:IF K<B THEN K=B'],
    outs=[('STRAIGHT PER YEAR', 'I', lambda c, s, l, y: (c - s) / l, 'r2'),
          ('STRAIGHT VALUE', 'A-I*D', lambda c, s, l, y: c - (c - s) / l * y, 'r2'),
          ('DOUBLE DECLINING', 'K', lambda c, s, l, y: max(s, c * (1 - 2 / l) ** y), 'r2')],
    tests=[[1000, 0, 5, 5], [12000, 2000, 4, 0], [80000, 10000, 10, 7]])

add('paycheck-net', 'Paycheck Net',
    ['Take-home pay from the gross, with taxes,', 'a retirement share and other deductions.'],
    [N('GROSS PAY', 3250, 0), N('TAX PERCENT', 22, 0, 100), N('RETIREMENT PERCENT', 5, 0, 100), N('OTHER DEDUCTIONS', 120, 0), I('PAYS PER YEAR', 24, 1, 365)],
    pre=['I=A*B/100:J=A*C/100:K=A-I-J-D'],
    outs=[('TAX', 'I', lambda g, t, r, o, n: g * t / 100, 'r2'),
          ('RETIREMENT', 'J', lambda g, t, r, o, n: g * r / 100, 'r2'),
          ('TAKE HOME', 'K', lambda g, t, r, o, n: g - g * t / 100 - g * r / 100 - o, 'r2'),
          ('TAKE HOME PER YEAR', 'K*E', lambda g, t, r, o, n: (g - g * t / 100 - g * r / 100 - o) * n, 'r2'),
          ('KEPT PERCENT', '100*K/A', lambda g, t, r, o, n: 100 * (g - g * t / 100 - g * r / 100 - o) / g, 'r2')],
    guard=[('A<=0', 'GROSS PAY MUST BE ABOVE ZERO')],
    tests=[[1000, 0, 0, 0, 12], [4800, 30, 10, 250, 26]])

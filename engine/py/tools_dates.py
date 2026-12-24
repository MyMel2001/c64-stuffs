"""Calendar and date tools.

BASIC subroutines used by these (labels are resolved by toolgen):
  @jd   date (Y month, M month, P day) to the day number U      (Y year)
  @dt   the day number U back to Y, M, P
The weekday of U is (U+1) mod 7 with 0 = Sunday.
"""
import math
from toolgen import Tool, N, I, T, bnum

TOOLS = []


def add(*a, **k):
    t = Tool(*a, **k)
    t.cat = 'Time and dates'
    TOOLS.append(t)
    return t


JD_SUB = ['@jd I=INT((14-M)/12):J=Y+4800-I:K=M+12*I-3',
          'U=P+INT((153*K+2)/5)+365*J+INT(J/4)-INT(J/100)+INT(J/400)-32045:RETURN']
DT_SUB = ['@dt L=U+68569:N=INT(4*L/146097):L=L-INT((146097*N+3)/4):I=INT(4000*(L+1)/1461001)',
          'L=L-INT(1461*I/4)+31:J=INT(80*L/2447):P=L-INT(2447*J/80):L=INT(J/11):M=J+2-12*L:Y=100*(N-49)+I+L:RETURN']
WD_INIT = ['DIM W$(6):FOR I=0 TO 6:READ W$(I):NEXT I:RETURN',
           'DATA SUNDAY,MONDAY,TUESDAY,WEDNESDAY,THURSDAY,FRIDAY,SATURDAY']
DAYS = ['SUNDAY', 'MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY']
DATESTR = 'MID$(STR$(Y),2);"-";MID$(STR$(100+M),3);"-";MID$(STR$(100+P),3)'


def jdn(y, m, d):
    a = (14 - m) // 12
    y2 = y + 4800 - a
    m2 = m + 12 * a - 3
    return d + (153 * m2 + 2) // 5 + 365 * y2 + y2 // 4 - y2 // 100 + y2 // 400 - 32045


def from_jdn(u):
    l = u + 68569
    n = 4 * l // 146097
    l -= (146097 * n + 3) // 4
    i = 4000 * (l + 1) // 1461001
    l = l - 1461 * i // 4 + 31
    j = 80 * l // 2447
    d = l - 2447 * j // 80
    l = j // 11
    return 100 * (n - 49) + i + l, j + 2 - 12 * l, d


def ds(y, m, d):
    return '%d-%02d-%02d' % (y, m, d)


def leap(y):
    return y % 4 == 0 and (y % 100 != 0 or y % 400 == 0)


# ---------------------------------------------------------------- add days

add('add-days', 'Add Days',
    ['The date that is some days before or', 'after another, and its weekday.'],
    [I('YEAR', 2026, 1600, 3000), I('MONTH', 12, 1, 12), I('DAY', 24, 1, 31), I('DAYS TO ADD', 100, -100000, 100000)],
    init=WD_INIT,
    calc=['Y=A:M=B:P=C:GOSUB @jd:U=U+D:GOSUB @dt',
          'PRINT "RESULT: ";' + DATESTR,
          'Q=U+1:Q=Q-7*INT(Q/7):PRINT "WEEKDAY: ";W$(Q)',
          'RETURN'] + JD_SUB + DT_SUB,
    expect=lambda a, b, c, n: ['RESULT: ' + ds(*from_jdn(jdn(a, b, c) + n)), 'WEEKDAY: ' + DAYS[(jdn(a, b, c) + n + 1) % 7]],
    tests=[[2026, 12, 24, 7], [2000, 2, 28, 1], [2024, 3, 1, -1], [1999, 12, 31, 366], [2026, 1, 1, -100000]])


# ---------------------------------------------------------------- ISO week

def isoweek(y, m, d):
    u = jdn(y, m, d)
    q = u % 7
    th = u - q + 3
    yy, _, _ = from_jdn(th)
    return (th - jdn(yy, 1, 1)) // 7 + 1, yy, q + 1


add('week-number', 'ISO Week Number',
    ['The ISO week number and weekday number', 'of a date (Monday is 1).'],
    [I('YEAR', 2026, 1600, 3000), I('MONTH', 12, 1, 12), I('DAY', 24, 1, 31)],
    calc=['Y=A:M=B:P=C:GOSUB @jd:Q=U-7*INT(U/7):V=U-Q+3',
          'U=V:GOSUB @dt',
          'M=1:P=1:GOSUB @jd',
          'PRINT "WEEK: ";INT((V-U)/7)+1',
          'PRINT "WEEK YEAR: ";Y',
          'PRINT "WEEKDAY NUMBER: ";Q+1',
          'RETURN'] + JD_SUB + DT_SUB,
    expect=lambda a, b, c: ['WEEK: %d' % isoweek(a, b, c)[0], 'WEEK YEAR: %d' % isoweek(a, b, c)[1],
                            'WEEKDAY NUMBER: %d' % isoweek(a, b, c)[2]],
    tests=[[2026, 1, 1], [2024, 12, 30], [2021, 1, 3], [2020, 12, 31], [2015, 6, 15]])


# ---------------------------------------------------------------- business days

def _bd(u1, u2):
    days = u2 - u1
    c = sum(1 for k in range(days) if (u1 + k) % 7 < 5)
    return days, c


add('business-days', 'Business Days',
    ['Weekdays between two dates (the start', 'counts, the end does not).'],
    [I('START YEAR', 2026, 1600, 3000), I('START MONTH', 12, 1, 12), I('START DAY', 1, 1, 31),
     I('END YEAR', 2027, 1600, 3000), I('END MONTH', 1, 1, 12), I('END DAY', 15, 1, 31)],
    calc=['Y=A:M=B:P=C:GOSUB @jd:S=U:Y=D:M=E:P=F:GOSUB @jd:T=U',
          'IF T<S THEN PRINT "THE END IS BEFORE THE START":RETURN',
          'X=T-S:R=INT(X/7):C=R*5:B0=X-R*7',
          'IF B0=0 THEN @ok',
          'FOR K=0 TO B0-1:V=S+R*7+K:IF V-7*INT(V/7)<5 THEN C=C+1',
          'NEXT K',
          '@ok PRINT "CALENDAR DAYS: ";X',
          'PRINT "WEEKDAYS: ";C',
          'PRINT "WEEKEND DAYS: ";X-C',
          'RETURN'] + JD_SUB,
    expect=lambda a, b, c, d, e, f: (lambda x: ['CALENDAR DAYS: %d' % x[0], 'WEEKDAYS: %d' % x[1],
                                                'WEEKEND DAYS: %d' % (x[0] - x[1])])(_bd(jdn(a, b, c), jdn(d, e, f))),
    tests=[[2026, 12, 24, 2026, 12, 25], [2024, 2, 1, 2024, 3, 1], [2025, 1, 1, 2026, 1, 1], [2026, 6, 6, 2026, 6, 13]])


# ---------------------------------------------------------------- leap years

def _next_leap(y):
    return next(k for k in range(y + 1, y + 10) if leap(k))


add('leap-years', 'Leap Years',
    ['Is it a leap year? Plus the next one and', 'how many there have been.'],
    [I('YEAR', 2100, 1, 9999)],
    calc=['I=0:IF A-4*INT(A/4)=0 THEN IF A-100*INT(A/100)<>0 OR A-400*INT(A/400)=0 THEN I=1',
          'PRINT "LEAP YEAR: ";MID$("NO YES",I*3+1,3)',
          'PRINT "DAYS IN YEAR: ";365+I',
          'J=A+1',
          '@lp IF J-4*INT(J/4)<>0 THEN @nx',
          'IF J-100*INT(J/100)<>0 OR J-400*INT(J/400)=0 THEN @fd',
          '@nx J=J+1:GOTO @lp',
          '@fd PRINT "NEXT LEAP YEAR: ";J',
          'PRINT "LEAP YEARS SINCE YEAR 1: ";INT(A/4)-INT(A/100)+INT(A/400)',
          'RETURN'],
    expect=lambda y: ['LEAP YEAR: ' + ('YES' if leap(y) else 'NO'), 'DAYS IN YEAR: %d' % (366 if leap(y) else 365),
                      'NEXT LEAP YEAR: %d' % _next_leap(y), 'LEAP YEARS SINCE YEAR 1: %d' % (y // 4 - y // 100 + y // 400)],
    tests=[[2000], [2024], [1900], [2026], [2096]])


# ---------------------------------------------------------------- julian day

add('julian-day', 'Julian Day',
    ['The Julian day number of a date, the', 'modified Julian date and the day of', 'the year.'],
    [I('YEAR', 2026, -4000, 9999), I('MONTH', 12, 1, 12), I('DAY', 24, 1, 31)],
    calc=['Y=A:M=B:P=C:GOSUB @jd',
          'PRINT "JULIAN DAY NUMBER: ";U',
          'PRINT "MODIFIED JULIAN: ";U-2400001',
          'PRINT "DAYS SINCE 1970: ";U-2440588',
          'S=U:M=1:P=1:GOSUB @jd',
          'PRINT "DAY OF THE YEAR: ";S-U+1',
          'RETURN'] + JD_SUB,
    expect=lambda a, b, c: ['JULIAN DAY NUMBER: %d' % jdn(a, b, c), 'MODIFIED JULIAN: %d' % (jdn(a, b, c) - 2400001),
                            'DAYS SINCE 1970: %d' % (jdn(a, b, c) - 2440588), 'DAY OF THE YEAR: %d' % (jdn(a, b, c) - jdn(a, 1, 1) + 1)],
    tests=[[2000, 1, 1], [1970, 1, 1], [2024, 12, 31], [1600, 3, 1]])


# ---------------------------------------------------------------- unix time

add('unix-time', 'Unix Time',
    ['Seconds since 1 January 1970 (UTC) for a', 'date and time of day.'],
    [I('YEAR', 2026, 1970, 2100), I('MONTH', 12, 1, 12), I('DAY', 24, 1, 31), I('HOUR', 12, 0, 23), I('MINUTE', 30, 0, 59), I('SECOND', 15, 0, 59)],
    calc=['Y=A:M=B:P=C:GOSUB @jd:S=(U-2440588)*86400+D*3600+E*60+F',
          'H=INT(S/100000):L=S-H*100000',
          'IF H>0 THEN PRINT "UNIX SECONDS: ";MID$(STR$(H),2);RIGHT$("0000"+MID$(STR$(L),2),5):GOTO @dd',
          'PRINT "UNIX SECONDS: ";L',
          '@dd PRINT "DAYS: ";U-2440588',
          'PRINT "WEEKDAY NUMBER: ";(U+1)-7*INT((U+1)/7)',
          'RETURN'] + JD_SUB,
    expect=lambda a, b, c, d, e, f: ['UNIX SECONDS: %d' % ((jdn(a, b, c) - 2440588) * 86400 + d * 3600 + e * 60 + f),
                                     'DAYS: %d' % (jdn(a, b, c) - 2440588), 'WEEKDAY NUMBER: %d' % ((jdn(a, b, c) + 1) % 7)],
    notes=['Weekday number 0 is Sunday.'],
    tests=[[1970, 1, 1, 0, 0, 0], [2000, 1, 1, 0, 0, 1], [2038, 1, 19, 3, 14, 7], [2001, 9, 9, 1, 46, 40]])


# ---------------------------------------------------------------- timesheet

def _ts(sh, sm, eh, em, br, days):
    mins = (eh * 60 + em) - (sh * 60 + sm)
    if mins < 0:
        mins += 1440
    mins -= br
    return mins


add('timesheet-hours', 'Timesheet Hours',
    ['Hours worked in a shift, even past', 'midnight, and for the week.'],
    [I('START HOUR', 8, 0, 23), I('START MINUTE', 45, 0, 59), I('END HOUR', 17, 0, 23), I('END MINUTE', 15, 0, 59), I('BREAK MINUTES', 30, 0, 600), I('DAYS A WEEK', 5, 1, 7)],
    calc=['I=(C*60+D)-(A*60+B):IF I<0 THEN I=I+1440',
          'I=I-E:IF I<0 THEN I=0',
          'PRINT "MINUTES WORKED: ";I',
          'PRINT "HOURS: ";FNR(I/60)',
          'PRINT "H:MM: ";MID$(STR$(INT(I/60)),2);":";MID$(STR$(100+I-INT(I/60)*60),3)',
          'PRINT "HOURS PER WEEK: ";FNR(I*F/60)',
          'RETURN'],
    expect=lambda a, b, c, d, e, f: (lambda m: ['MINUTES WORKED: %d' % max(0, m), 'HOURS: %s' % bnum(math.floor(max(0, m) / 60 * 100 + .5) / 100),
                                                'H:MM: %d:%02d' % divmod(max(0, m), 60),
                                                'HOURS PER WEEK: %s' % bnum(math.floor(max(0, m) * f / 60 * 100 + .5) / 100)])(_ts(a, b, c, d, e, f)),
    tests=[[22, 0, 6, 30, 45, 4], [9, 0, 9, 0, 0, 5], [7, 10, 15, 55, 20, 6]])


# ---------------------------------------------------------------- month calendar

def _calrows(y, m):
    first = (jdn(y, m, 1) + 1) % 7
    dim = jdn(y + (m == 12), m % 12 + 1, 1) - jdn(y, m, 1)
    rows, cur = [], [''] * first
    for d in range(1, dim + 1):
        cur.append(str(d))
        if len(cur) == 7:
            rows.append(' '.join(x for x in cur if x))
            cur = []
    if cur:
        rows.append(' '.join(x for x in cur if x))
    return rows


add('calendar-month', 'Month Calendar',
    ['A month of any year laid out as a', 'calendar, Sunday first.'],
    [I('YEAR', 2026, 1600, 3000), I('MONTH', 12, 1, 12)],
    calc=['Y=A:M=B:P=1:GOSUB @jd:Q=U+1:Q=Q-7*INT(Q/7)',
          'D=VAL(MID$("312831303130313130313031",M*2-1,2)):IF M=2 THEN IF A-4*INT(A/4)=0 THEN IF A-100*INT(A/100)<>0 OR A-400*INT(A/400)=0 THEN D=29',
          'PRINT:PRINT "SU MO TU WE TH FR SA"',
          'T$="":IF Q>0 THEN FOR K=1 TO Q:T$=T$+"   ":NEXT K',
          'C=Q:FOR P=1 TO D:T$=T$+RIGHT$(" "+MID$(STR$(P),2),2)+" ":C=C+1:IF C=7 THEN PRINT T$:T$="":C=0',
          'NEXT P:IF C>0 THEN PRINT T$',
          'RETURN'] + JD_SUB,
    expect=lambda y, m: ['SU MO TU WE TH FR SA'] + _calrows(y, m),
    tests=[[2026, 2], [2024, 2], [2026, 11], [1999, 12]])


# ---------------------------------------------------------------- zodiac

SIGNS = [(1, 20, 'AQUARIUS'), (2, 19, 'PISCES'), (3, 21, 'ARIES'), (4, 20, 'TAURUS'), (5, 21, 'GEMINI'), (6, 21, 'CANCER'),
         (7, 23, 'LEO'), (8, 23, 'VIRGO'), (9, 23, 'LIBRA'), (10, 23, 'SCORPIO'), (11, 22, 'SAGITTARIUS'), (12, 22, 'CAPRICORN')]


def _sign(m, d):
    name = 'CAPRICORN'
    for sm, sd, nm in SIGNS:
        if (m, d) >= (sm, sd):
            name = nm
    return name


ANIMALS = ['RAT', 'OX', 'TIGER', 'RABBIT', 'DRAGON', 'SNAKE', 'HORSE', 'GOAT', 'MONKEY', 'ROOSTER', 'DOG', 'PIG']
ELEMENTS = ['WOOD', 'FIRE', 'EARTH', 'METAL', 'WATER']


add('zodiac', 'Zodiac Signs',
    ['The western sun sign for a birthday and', 'the Chinese animal and element of the', 'year.'],
    [I('YEAR', 1990, 1, 3000), I('MONTH', 6, 1, 12), I('DAY', 15, 1, 31)],
    init=['DIM SG$(12),AN$(11),EL$(4):FOR I=1 TO 12:READ SG$(I):NEXT I:FOR I=0 TO 11:READ AN$(I):NEXT I:FOR I=0 TO 4:READ EL$(I):NEXT I:RETURN',
          'DATA AQUARIUS,PISCES,ARIES,TAURUS,GEMINI,CANCER,LEO,VIRGO,LIBRA,SCORPIO,SAGITTARIUS,CAPRICORN',
          'DATA RAT,OX,TIGER,RABBIT,DRAGON,SNAKE,HORSE,GOAT,MONKEY,ROOSTER,DOG,PIG',
          'DATA WOOD,FIRE,EARTH,METAL,WATER'],
    calc=['I=B:IF C<VAL(MID$("201921202121232323232222",B*2-1,2)) THEN I=B-1',
          'IF I=0 THEN I=12',
          'PRINT "SUN SIGN: ";SG$(I)',
          'J=A-4:J=J-12*INT(J/12):K=A-4:K=K-10*INT(K/10)',
          'PRINT "CHINESE YEAR: ";AN$(J)',
          'PRINT "ELEMENT: ";EL$(INT(K/2))',
          'RETURN'],
    expect=lambda y, m, d: ['SUN SIGN: ' + _sign(m, d), 'CHINESE YEAR: ' + ANIMALS[(y - 4) % 12], 'ELEMENT: ' + ELEMENTS[((y - 4) % 10) // 2]],
    notes=['The Chinese year really starts at the new year in January or February, which this ignores.'],
    tests=[[2000, 1, 19], [2000, 1, 20], [1984, 12, 22], [2026, 3, 21], [1964, 8, 23]])



# ---------------------------------------------------------------- nth weekday

def _nth(y, m, wd, n):
    first = (jdn(y, m, 1) + 1) % 7
    dim = jdn(y + (m == 12), m % 12 + 1, 1) - jdn(y, m, 1)
    d = 1 + (wd - first) % 7
    if n == 5:
        while d + 7 <= dim:
            d += 7
    else:
        d += 7 * (n - 1)
    return d, dim


add('nth-weekday', 'Nth Weekday',
    ['The date of, say, the third Thursday of', 'a month. N of 5 means the last one.'],
    [I('YEAR', 2026, 1600, 3000), I('MONTH', 11, 1, 12), I('WEEKDAY 0=SUN 6=SAT', 4, 0, 6), I('N (1-5, 5=LAST)', 4, 1, 5)],
    init=WD_INIT,
    calc=['Y=A:M=B:P=1:GOSUB @jd:Q=U+1:Q=Q-7*INT(Q/7)',
          'Y=A:M=B+1:IF M>12 THEN M=1:Y=Y+1',
          'S=U:GOSUB @jd:X=U-S',
          'P=1+C-Q:IF P<1 THEN P=P+7',
          'IF D<5 THEN P=P+7*(D-1):GOTO @ok',
          '@lp IF P+7<=X THEN P=P+7:GOTO @lp',
          '@ok Y=A:M=B',
          'PRINT "DATE: ";' + DATESTR,
          'PRINT "WEEKDAY: ";W$(C)',
          'PRINT "DAYS IN MONTH: ";X',
          'IF P>X THEN PRINT "THERE IS NO SUCH DAY THIS MONTH"',
          'RETURN'] + JD_SUB,
    expect=lambda y, m, wd, n: (lambda r: ['DATE: ' + ds(y, m, r[0]), 'WEEKDAY: ' + DAYS[wd], 'DAYS IN MONTH: %d' % r[1]])(_nth(y, m, wd, n)),
    tests=[[2026, 11, 4, 1], [2026, 5, 1, 5], [2024, 2, 6, 5], [2025, 9, 1, 1], [2026, 3, 0, 2]])

"""Science, electronics, weather and sky tools."""
import math
from toolgen import Tool, N, I, T, bnum, rnd

TOOLS = []
PI = math.pi


def add(*a, **k):
    t = Tool(*a, **k)
    t.cat = 'Science'
    TOOLS.append(t)
    return t


G = 9.80665

add('kinematics', 'Kinematics',
    ['Constant acceleration: the speed and the', 'distance after some time.'],
    [N('START SPEED M/S', 0), N('ACCELERATION M/S2', 9.81), N('TIME S', 5, 0)],
    outs=[('FINAL SPEED', 'A+B*C', lambda u, a, t: u + a * t, 'r2'),
          ('DISTANCE', 'A*C+B*C*C/2', lambda u, a, t: u * t + a * t * t / 2, 'r2'),
          ('AVERAGE SPEED', 'A+B*C/2', lambda u, a, t: u + a * t / 2, 'r2'),
          ('SPEED KM/H', '3.6*(A+B*C)', lambda u, a, t: 3.6 * (u + a * t), 'r2')],
    tests=[[20, -4, 3], [10, 0, 60], [0, 2.5, 12]])

add('projectile', 'Projectile',
    ['Range, flight time and top height of a', 'thrown object with no air resistance.'],
    [N('SPEED M/S', 30, 0, 10000), N('ANGLE DEGREES', 45, 0, 90), N('START HEIGHT M', 0, 0, 100000)],
    pre=['I=A*SIN(B*3.14159265/180):J=A*COS(B*3.14159265/180):K=(I+SQR(I*I+2*9.80665*C))/9.80665'],
    outs=[('FLIGHT TIME', 'K', lambda v, a, h: (v * math.sin(math.radians(a)) + math.sqrt((v * math.sin(math.radians(a))) ** 2 + 2 * G * h)) / G, 'r2'),
          ('RANGE', 'J*K', lambda v, a, h: v * math.cos(math.radians(a)) * (v * math.sin(math.radians(a)) + math.sqrt((v * math.sin(math.radians(a))) ** 2 + 2 * G * h)) / G, 'r2'),
          ('TOP HEIGHT', 'C+I*I/(2*9.80665)', lambda v, a, h: h + (v * math.sin(math.radians(a))) ** 2 / (2 * G), 'r2')],
    tests=[[20, 30, 2], [100, 60, 0], [15, 90, 10]])

add('free-fall', 'Free Fall',
    ['How long something takes to fall from a', 'height, and how fast it is going.'],
    [N('HEIGHT M', 50, 0, 100000)],
    pre=['I=SQR(2*A/9.80665)'],
    outs=[('FALL TIME S', 'I', lambda h: math.sqrt(2 * h / G), 'r2'),
          ('IMPACT M/S', '9.80665*I', lambda h: G * math.sqrt(2 * h / G), 'r2'),
          ('IMPACT KM/H', '3.6*9.80665*I', lambda h: 3.6 * G * math.sqrt(2 * h / G), 'r2'),
          ('G FORCE IF STOPPED IN 1M', 'A/1+1', lambda h: h + 1, 'r2')],
    tests=[[1], [300], [4.9]])
TOOLS[-1].outs[3] = ('G FORCE STOP IN 1M', 'A+1', lambda h: h + 1, 'r2')

add('ideal-gas', 'Ideal Gas',
    ['Pressure of a gas from the amount, the', 'temperature and the volume (PV=nRT).'],
    [N('MOLES', 1, 0.0001), N('TEMPERATURE C', 20, -273), N('VOLUME LITRES', 24, 0.0001)],
    pre=['I=A*8.314462*(B+273.15)/C'],
    outs=[('KPA', 'I', lambda n, t, v: n * 8.314462 * (t + 273.15) / v, 'r2'),
          ('ATMOSPHERES', 'I/101.325', lambda n, t, v: n * 8.314462 * (t + 273.15) / v / 101.325, 'r4'),
          ('BAR', 'I/100', lambda n, t, v: n * 8.314462 * (t + 273.15) / v / 100, 'r4')],
    tests=[[2, 0, 44.8], [0.5, 100, 10], [3, -50, 2]])

add('buoyancy', 'Buoyancy',
    ['Will it float? Weight against the push of', 'the fluid it displaces.'],
    [N('MASS KG', 80, 0.0001), N('VOLUME LITRES', 85, 0.0001), N('FLUID KG PER LITRE', 1, 0.0001)],
    pre=['I=A/B:J=B*C-A'],
    outs=[('DENSITY KG/L', 'I', lambda m, v, d: m / v, 'r4'),
          ('SPARE LIFT KG', 'J', lambda m, v, d: v * d - m, 'r2'),
          ('PERCENT UNDER', 'INT(100*A/(B*C))', lambda m, v, d: min(100, math.floor(100 * m / (v * d))) if v * d > m else 100, 'raw')],
    tests=[[1, 10, 1], [50, 100, 1.025], [90, 100, 0.8]])
TOOLS[-1].outs[2] = ('PERCENT UNDER', 'INT(100*A/(B*C))', lambda m, v, d: math.floor(100 * m / (v * d)), 'raw')
TOOLS[-1].desc = ['Will it float? Weight against the push of', 'the fluid it displaces.', 'Over 100 percent under means it sinks.']

add('planet-gravity', 'Planet Gravity',
    ['Surface gravity and escape speed from a', 'world mass and radius (Earth = 1).'],
    [N('MASS (EARTHS)', 0.107, 0.00001, 100000), N('RADIUS (EARTHS)', 0.532, 0.00001, 1000)],
    outs=[('SURFACE G M/S2', '9.80665*A/(B*B)', lambda m, r: G * m / (r * r), 'r2'),
          ('G RELATIVE', 'A/(B*B)', lambda m, r: m / (r * r), 'r4'),
          ('ESCAPE KM/S', '11.186*SQR(A/B)', lambda m, r: 11.186 * math.sqrt(m / r), 'r2'),
          ('ORBIT KM/S', '7.909*SQR(A/B)', lambda m, r: 7.909 * math.sqrt(m / r), 'r2')],
    notes=['The defaults are Mars.'],
    tests=[[1, 1], [317.8, 11.2], [0.0123, 0.2727]])

add('kepler', 'Kepler Orbits',
    ["Orbit time from Kepler's third law, with", 'the speed of a circular orbit.'],
    [N('DISTANCE AU', 1.524, 0.00001, 100000), N('STAR MASS (SUNS)', 1, 0.001, 1000)],
    pre=['I=SQR(A^3/B)'],
    outs=[('PERIOD YEARS', 'I', lambda a, m: math.sqrt(a ** 3 / m), 'r4'),
          ('PERIOD DAYS', '365.25*I', lambda a, m: 365.25 * math.sqrt(a ** 3 / m), 'r2'),
          ('SPEED KM/S', '29.78*SQR(B/A)', lambda a, m: 29.78 * math.sqrt(m / a), 'r2')],
    notes=['The defaults are Mars. Earth is 1 AU.'],
    tests=[[1, 1], [5.2, 1], [0.387, 1], [0.05, 0.1]])

add('light-time', 'Light Travel Time',
    ['How long light, or a radio signal, takes', 'to cross a distance.'],
    [N('DISTANCE MILLION KM', 384.4, 0)],
    pre=['I=A*1000000/299792.458'],
    outs=[('SECONDS', 'I', lambda d: d * 1e6 / 299792.458, 'r2'),
          ('MINUTES', 'I/60', lambda d: d * 1e6 / 299792.458 / 60, 'r2'),
          ('HOURS', 'I/3600', lambda d: d * 1e6 / 299792.458 / 3600, 'r4'),
          ('AU', 'A/149.5978707', lambda d: d / 149.5978707, 'r4')],
    notes=['The default is the Moon: 0.3844 million km, but the units are millions, so 384.4 is 1000 times as far.'],
    tests=[[0.3844], [149.6], [227.9], [4300]])
TOOLS[-1].inputs[0].default = 149.6
TOOLS[-1].notes = ['The default is the Sun: 149.6 million km is one AU. The Moon is 0.3844.']

add('doppler', 'Doppler Shift',
    ['The pitch you hear from a moving source', 'of sound, in air at 20 C.'],
    [N('SOURCE HZ', 440, 1), N('SOURCE M/S', 30), N('LISTENER M/S', 0)],
    guard=[('B>=343.2', 'SUPERSONIC SOURCE')],
    outs=[('HEARD APPROACHING', 'A*(343.2+C)/(343.2-B)', lambda f, s, l: f * (343.2 + l) / (343.2 - s), 'r2'),
          ('HEARD RECEDING', 'A*(343.2-C)/(343.2+B)', lambda f, s, l: f * (343.2 - l) / (343.2 + s), 'r2'),
          ('SHIFT PERCENT', '100*(A*(343.2+C)/(343.2-B)/A-1)', lambda f, s, l: 100 * ((343.2 + l) / (343.2 - s) - 1), 'r2')],
    notes=['Speeds count as positive when source and listener move towards each other.'],
    tests=[[1000, 20, 10], [220, 0, 15], [500, 100, 0]])

add('pendulum', 'Pendulum',
    ['Period and frequency of a pendulum, and', 'the length for a chosen period.'],
    [N('LENGTH M', 1, 0.001), N('GRAVITY M/S2', 9.80665, 0.1), N('WANTED PERIOD S', 2, 0.01)],
    pre=['I=2*3.14159265*SQR(A/B)'],
    outs=[('PERIOD S', 'I', lambda l, g, w: 2 * PI * math.sqrt(l / g), 'r4'),
          ('FREQUENCY HZ', '1/I', lambda l, g, w: 1 / (2 * PI * math.sqrt(l / g)), 'r4'),
          ('LENGTH FOR WANTED', 'B*(C/(2*3.14159265))^2', lambda l, g, w: g * (w / (2 * PI)) ** 2, 'r4'),
          ('SWINGS PER MINUTE', '60/I', lambda l, g, w: 60 / (2 * PI * math.sqrt(l / g)), 'r2')],
    tests=[[0.25, 9.80665, 1], [10, 1.62, 3]])

add('spring-mass', 'Spring Mass',
    ['A mass on a spring: how fast it bounces', 'and how much energy it holds.'],
    [N('SPRING N/M', 200, 0.001), N('MASS KG', 0.5, 0.0001), N('STRETCH CM', 4, 0)],
    pre=['I=SQR(A/B)'],
    outs=[('ANGULAR RAD/S', 'I', lambda k, m, x: math.sqrt(k / m), 'r4'),
          ('PERIOD S', '2*3.14159265/I', lambda k, m, x: 2 * PI / math.sqrt(k / m), 'r4'),
          ('FREQUENCY HZ', 'I/(2*3.14159265)', lambda k, m, x: math.sqrt(k / m) / (2 * PI), 'r4'),
          ('ENERGY MILLIJOULES', '500*A*(C/100)^2', lambda k, m, x: 500 * k * (x / 100) ** 2, 'r2'),
          ('MAX SPEED M/S', 'I*C/100', lambda k, m, x: math.sqrt(k / m) * x / 100, 'r4')],
    tests=[[50, 2, 10], [1000, 0.1, 1]])

add('thin-lens', 'Thin Lens',
    ['Where a lens makes the image, and how big', 'it is. Focal length is positive for a', 'converging lens.'],
    [N('FOCAL LENGTH CM', 10), N('OBJECT DISTANCE CM', 25, 0.0001)],
    guard=[('A=B', 'OBJECT AT THE FOCUS: NO IMAGE')],
    pre=['I=1/(1/A-1/B):J=-I/B'],
    outs=[('IMAGE DISTANCE CM', 'I', lambda f, o: 1 / (1 / f - 1 / o), 'r2'),
          ('MAGNIFICATION', 'J', lambda f, o: -(1 / (1 / f - 1 / o)) / o, 'r4'),
          ('POWER DIOPTRES', '100/A', lambda f, o: 100 / f, 'r2')],
    notes=['A negative image distance means a virtual image on the same side as the object.'],
    tests=[[10, 5], [-15, 30], [5, 100]])

add('snell', "Snell's Law",
    ['Light bending between two materials, and', 'the critical angle.'],
    [N('INDEX 1 (AIR=1)', 1, 0.1, 10), N('INDEX 2 (WATER 1.33)', 1.33, 0.1, 10), N('INCIDENT ANGLE', 40, 0, 89.99)],
    pre=['I=A/B*SIN(C*3.14159265/180)', 'J=0:IF I<1 THEN J=ATN(I/SQR(1-I*I))*180/3.14159265',
         'K=0:IF A>B THEN K=B/A:K=ATN(K/SQR(1-K*K))*180/3.14159265'],
    outs=[('SIN OF REFRACTED', 'I', lambda a, b, c: a / b * math.sin(math.radians(c)), 'r4'),
          ('REFRACTED ANGLE', 'J', lambda a, b, c: math.degrees(math.asin(a / b * math.sin(math.radians(c)))) if a / b * math.sin(math.radians(c)) < 1 else 0, 'r2'),
          ('CRITICAL ANGLE', 'K', lambda a, b, c: math.degrees(math.asin(b / a)) if a > b else 0, 'r2')],
    notes=['A sine of 1 or more means total internal reflection; the refracted angle shows 0.'],
    tests=[[1.5, 1, 30], [1.5, 1, 60], [1, 2.42, 10]])

add('half-life', 'Half Life',
    ['How much is left of something that', 'decays, after some time.'],
    [N('START AMOUNT', 100, 0), N('HALF LIFE', 5730, 0.000001), N('ELAPSED TIME', 10000, 0)],
    pre=['I=A*.5^(C/B)'],
    outs=[('REMAINING', 'I', lambda a, h, t: a * .5 ** (t / h), 'r4'),
          ('PERCENT LEFT', '100*I/A', lambda a, h, t: 100 * .5 ** (t / h), 'r2'),
          ('HALF LIVES', 'C/B', lambda a, h, t: t / h, 'r4'),
          ('DECAY RATE PER UNIT', 'LOG(2)/B', lambda a, h, t: math.log(2) / h, 'raw')],
    tests=[[50, 10, 10], [1000, 3, 7.5]])
TOOLS[-1].outs[3] = ('DECAY CONST X1000', '1000*LOG(2)/B', lambda a, h, t: 1000 * math.log(2) / h, 'r4')

add('molarity', 'Molarity',
    ['Moles and concentration of a solution from', 'the mass of solute and its molar mass.'],
    [N('MASS G', 58.44, 0), N('MOLAR MASS G/MOL', 58.44, 0.001), N('VOLUME LITRES', 0.5, 0.0001)],
    pre=['I=A/B'],
    outs=[('MOLES', 'I', lambda m, mm, v: m / mm, 'r4'),
          ('MOLARITY M', 'I/C', lambda m, mm, v: m / mm / v, 'r4'),
          ('GRAMS PER LITRE', 'A/C', lambda m, mm, v: m / v, 'r2')],
    notes=['The defaults are a half litre of table salt.'],
    tests=[[180.16, 180.16, 1], [4, 40, 0.25], [10, 98.08, 2]])

add('dilution', 'Dilution',
    ['How much stock solution and water to mix', 'for a weaker solution (C1 V1 = C2 V2).'],
    [N('STOCK STRENGTH', 12, 0.0001), N('WANTED STRENGTH', 1, 0.0001), N('WANTED VOLUME', 250, 0)],
    guard=[('B>A', 'WANTED IS STRONGER THAN THE STOCK')],
    pre=['I=B*C/A'],
    outs=[('STOCK TO USE', 'I', lambda c1, c2, v: c2 * v / c1, 'r2'),
          ('WATER TO ADD', 'C-I', lambda c1, c2, v: v - c2 * v / c1, 'r2'),
          ('DILUTION FACTOR', 'A/B', lambda c1, c2, v: c1 / c2, 'r2')],
    tests=[[37, 5, 1000], [70, 10, 500]])

add('wire-gauge', 'Wire Gauge',
    ['Diameter, area and resistance of copper', 'wire for an American Wire Gauge number.'],
    [I('AWG GAUGE', 22, 0, 40), N('LENGTH M', 10, 0)],
    pre=['I=.127*92^((36-A)/39):J=3.14159265/4*I*I:K=.0000172/(J/1000000)'],
    outs=[('DIAMETER MM', 'I', lambda g, l: .127 * 92 ** ((36 - g) / 39), 'r4'),
          ('AREA MM2', 'J', lambda g, l: PI / 4 * (.127 * 92 ** ((36 - g) / 39)) ** 2, 'r4'),
          ('OHMS PER M', 'K', lambda g, l: .0000172 / (PI / 4 * (.127 * 92 ** ((36 - g) / 39)) ** 2 / 1e6), 'r4'),
          ('OHMS FOR LENGTH', 'K*B', lambda g, l: l * .0000172 / (PI / 4 * (.127 * 92 ** ((36 - g) / 39)) ** 2 / 1e6), 'r4')],
    tests=[[10, 50], [30, 1], [0, 100]])

add('transformer', 'Transformer',
    ['Output voltage and current of an ideal', 'transformer from its turns.'],
    [N('PRIMARY VOLTS', 230, 0), I('PRIMARY TURNS', 1000, 1, 100000), I('SECONDARY TURNS', 52, 1, 100000), N('LOAD AMPS', 2, 0)],
    pre=['I=A*C/B'],
    outs=[('SECONDARY VOLTS', 'I', lambda v, p, s, a: v * s / p, 'r2'),
          ('TURNS RATIO', 'B/C', lambda v, p, s, a: p / s, 'r4'),
          ('PRIMARY AMPS', 'D*C/B', lambda v, p, s, a: a * s / p, 'r4'),
          ('POWER WATTS', 'I*D', lambda v, p, s, a: v * s / p * a, 'r2')],
    tests=[[120, 500, 100, 10], [12, 60, 600, 0.1]])

add('capacitor-charge', 'Capacitor Charge',
    ['Energy and charge in a capacitor and the', 'time constant of its charging resistor.'],
    [N('CAPACITANCE UF', 1000, 0.000001), N('VOLTS', 12, 0), N('RESISTOR OHMS', 470, 0)],
    outs=[('CHARGE MC', 'A*B/1000', lambda c, v, r: c * v / 1000, 'r4'),
          ('ENERGY MJ', 'A*B*B/2000', lambda c, v, r: c * v * v / 2000, 'r4'),
          ('TIME CONSTANT MS', 'A*C/1000', lambda c, v, r: c * r / 1000, 'r2'),
          ('99 PERCENT CHARGED MS', '4.605*A*C/1000', lambda c, v, r: 4.605 * c * r / 1000, 'r2')],
    tests=[[10, 5, 10000], [4700, 25, 100]])

add('opamp-gain', 'Op Amp Gain',
    ['Gain of an inverting and a non-inverting', 'op amp stage, in times and in decibels.'],
    [N('FEEDBACK KOHM', 100, 0.001), N('INPUT KOHM', 10, 0.001)],
    outs=[('INVERTING GAIN', '-A/B', lambda rf, ri: -rf / ri, 'r2'),
          ('NON INVERTING', '1+A/B', lambda rf, ri: 1 + rf / ri, 'r2'),
          ('INVERTING DB', '20*LOG(A/B)/LOG(10)', lambda rf, ri: 20 * math.log10(rf / ri), 'r2'),
          ('NON INV DB', '20*LOG(1+A/B)/LOG(10)', lambda rf, ri: 20 * math.log10(1 + rf / ri), 'r2')],
    tests=[[22, 22], [47, 1], [1, 100]])


def jdn(y, m, d):
    a = (14 - m) // 12
    y2 = y + 4800 - a
    m2 = m + 12 * a - 3
    return d + (153 * m2 + 2) // 5 + 365 * y2 + y2 // 4 - y2 // 100 + y2 // 400 - 32045


def _moon(y, m, d):
    age = (jdn(y, m, d) - 2451550.1) % 29.530588853
    illum = (1 - math.cos(2 * PI * age / 29.530588853)) / 2 * 100
    return age, illum


add('moon-phase', 'Moon Phase',
    ['The age and lit part of the Moon for any', 'date, and the next full moon.'],
    [I('YEAR', 2026, 1800, 2200), I('MONTH', 12, 1, 12), I('DAY', 24, 1, 31)],
    calc=['A=INT((14-B)/12):Y=A0+4800-A',
          'RETURN'],
    expect=lambda y, m, d: [])
t = TOOLS[-1]
t.calc = ['I=INT((14-B)/12):J=A+4800-I:K=B+12*I-3',
          'L=C+INT((153*K+2)/5)+365*J+INT(J/4)-INT(J/100)+INT(J/400)-32045',
          'P=L-2451550.1:P=P-29.530588853*INT(P/29.530588853)',
          'Q=(1-COS(2*3.14159265*P/29.530588853))/2*100',
          'PRINT "AGE DAYS: ";INT(P)',
          'PRINT "LIT PERCENT: ";INT(Q)',
          'PRINT "DAYS TO FULL: ";INT(29.530588853/2-P-(P>14.765294)*29.530588853)',
          'IF P<1.85 THEN PRINT "NEW MOON":RETURN',
          'IF P<7.38 THEN PRINT "WAXING CRESCENT":RETURN',
          'IF P<9.23 THEN PRINT "FIRST QUARTER":RETURN',
          'IF P<14.77 THEN PRINT "WAXING GIBBOUS":RETURN',
          'IF P<16.61 THEN PRINT "FULL MOON":RETURN',
          'IF P<22.15 THEN PRINT "WANING GIBBOUS":RETURN',
          'IF P<23.99 THEN PRINT "LAST QUARTER":RETURN',
          'IF P<27.68 THEN PRINT "WANING CRESCENT":RETURN',
          'PRINT "NEW MOON":RETURN']


def _phase(age):
    for lim, nm in [(1.85, 'NEW MOON'), (7.38, 'WAXING CRESCENT'), (9.23, 'FIRST QUARTER'), (14.77, 'WAXING GIBBOUS'),
                    (16.61, 'FULL MOON'), (22.15, 'WANING GIBBOUS'), (23.99, 'LAST QUARTER'), (27.68, 'WANING CRESCENT')]:
        if age < lim:
            return nm
    return 'NEW MOON'


def _mexp(y, m, d):
    age, ill = _moon(y, m, d)
    syn = 29.530588853
    tofull = math.floor(syn / 2 - age + (syn if age > 14.765294 else 0))
    return ['AGE DAYS: %d' % math.floor(age), 'LIT PERCENT: %d' % math.floor(ill), 'DAYS TO FULL: %d' % tofull, _phase(age)]


t.expect = _mexp
t.tests = [[2000, 1, 6], [2024, 4, 8], [2025, 1, 13], [2026, 3, 3], [2026, 12, 24]]

add('telescope', 'Telescope',
    ['Magnification, resolving power and light', 'gathering of a telescope and eyepiece.'],
    [N('APERTURE MM', 114, 1), N('FOCAL LENGTH MM', 900, 1), N('EYEPIECE MM', 10, 0.1)],
    outs=[('MAGNIFICATION', 'B/C', lambda a, f, e: f / e, 'r2'),
          ('FOCAL RATIO', 'B/A', lambda a, f, e: f / a, 'r2'),
          ('RESOLUTION ARCSEC', '116/A', lambda a, f, e: 116 / a, 'r2'),
          ('LIMITING MAG', '7.5+5*LOG(A/7)/LOG(10)', lambda a, f, e: 7.5 + 5 * math.log10(a / 7), 'r2'),
          ('LIGHT VS EYE X', '(A/7)^2', lambda a, f, e: (a / 7) ** 2, 'r2'),
          ('MAX USEFUL MAG', '2*A', lambda a, f, e: 2 * a, 'r2')],
    tests=[[200, 1200, 25], [60, 700, 4]])

add('wind-chill', 'Wind Chill',
    ['What the cold feels like with a wind', '(Environment Canada formula, metric).'],
    [N('AIR TEMP C', -5, -50, 5), N('WIND KM/H', 30, 5, 150)],
    pre=['I=13.12+.6215*A-11.37*B^.16+.3965*A*B^.16'],
    outs=[('FEELS LIKE C', 'I', lambda t, v: 13.12 + .6215 * t - 11.37 * v ** .16 + .3965 * t * v ** .16, 'r1'.replace('r1', 'r2')),
          ('DIFFERENCE', 'I-A', lambda t, v: 13.12 + .6215 * t - 11.37 * v ** .16 + .3965 * t * v ** .16 - t, 'r2')],
    notes=['Valid for temperatures at or below 5 C and winds above 5 km/h.'],
    tests=[[-20, 50], [0, 10], [-40, 80]])

add('dew-point', 'Dew Point',
    ['The temperature where moisture turns to', 'dew, from air temperature and humidity.'],
    [N('AIR TEMP C', 22, -40, 60), N('HUMIDITY PERCENT', 60, 1, 100)],
    pre=['I=LOG(B/100)+17.62*A/(243.12+A):J=243.12*I/(17.62-I)'],
    outs=[('DEW POINT C', 'J', lambda t, h: 243.12 * (math.log(h / 100) + 17.62 * t / (243.12 + t)) / (17.62 - (math.log(h / 100) + 17.62 * t / (243.12 + t))), 'r2'),
          ('SPREAD C', 'A-J', lambda t, h: t - 243.12 * (math.log(h / 100) + 17.62 * t / (243.12 + t)) / (17.62 - (math.log(h / 100) + 17.62 * t / (243.12 + t))), 'r2')],
    tests=[[30, 80], [5, 95], [-10, 40]])

add('altitude-air', 'Altitude Air',
    ['Pressure, temperature and air density at', 'a height above sea level (standard air).'],
    [N('ALTITUDE M', 3000, -400, 11000)],
    pre=['I=1013.25*(1-.0000225577*A)^5.25588:J=15-.0065*A:K=I*100/(287.05*(J+273.15))'],
    outs=[('PRESSURE HPA', 'I', lambda h: 1013.25 * (1 - .0000225577 * h) ** 5.25588, 'r2'),
          ('TEMPERATURE C', 'J', lambda h: 15 - .0065 * h, 'r2'),
          ('DENSITY KG/M3', 'K', lambda h: 1013.25 * (1 - .0000225577 * h) ** 5.25588 * 100 / (287.05 * (15 - .0065 * h + 273.15)), 'r4'),
          ('PERCENT OF SEA LEVEL', 'I/10.1325', lambda h: 1013.25 * (1 - .0000225577 * h) ** 5.25588 / 10.1325, 'r2')],
    tests=[[0], [8848], [-100], [1600]])

add('thunder-distance', 'Thunder Distance',
    ['How far away was the lightning? Count', 'the seconds between flash and bang.'],
    [N('SECONDS', 8, 0), N('AIR TEMP C', 20, -40, 50)],
    pre=['I=331.3+.606*B:J=A*I'],
    outs=[('SOUND SPEED M/S', 'I', lambda s, t: 331.3 + .606 * t, 'r2'),
          ('DISTANCE M', 'J', lambda s, t: s * (331.3 + .606 * t), 'r2'),
          ('KILOMETRES', 'J/1000', lambda s, t: s * (331.3 + .606 * t) / 1000, 'r2'),
          ('MILES', 'J/1609.344', lambda s, t: s * (331.3 + .606 * t) / 1609.344, 'r2')],
    tests=[[3, 10], [15, 30], [1, 0]])
